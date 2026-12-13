use std::{
    env, fs,
    path::{Path, PathBuf},
    thread,
    time::Duration,
};

const CPU_SAMPLE_INTERVAL: Duration = Duration::from_millis(200);
const CPU_ICON: &str = "";
const RAM_ICON: &str = "";
const TEMP_ICON: &str = "";

#[derive(Clone, Copy, Default)]
struct MemoryInfo {
    used_gib: f64,
    total_gib: f64,
    used_percent: u8,
}

fn cpu_totals() -> Option<(u64, u64)> {
    let stat = fs::read_to_string("/proc/stat").ok()?;
    let line = stat.lines().find(|line| line.starts_with("cpu "))?;

    let values: Vec<u64> = line
        .split_whitespace()
        .skip(1)
        .take(8)
        .map(str::parse)
        .collect::<Result<_, _>>()
        .ok()?;

    if values.len() < 4 {
        return None;
    }

    // Linux CPU counters: user, nice, system, idle, iowait, irq, softirq, steal.
    let total = values
        .iter()
        .fold(0_u64, |sum, value| sum.saturating_add(*value));
    let idle = values[3].saturating_add(*values.get(4).unwrap_or(&0));

    Some((total, idle))
}

fn cpu_usage() -> u8 {
    let Some((total_before, idle_before)) = cpu_totals() else {
        return 0;
    };

    thread::sleep(CPU_SAMPLE_INTERVAL);

    let Some((total_after, idle_after)) = cpu_totals() else {
        return 0;
    };

    let total_delta = total_after.saturating_sub(total_before);
    if total_delta == 0 {
        return 0;
    }

    let idle_delta = idle_after.saturating_sub(idle_before);
    let busy_delta = total_delta.saturating_sub(idle_delta);

    ((busy_delta as u128 * 100) / total_delta as u128).min(100) as u8
}

fn memory_info() -> Option<MemoryInfo> {
    let contents = fs::read_to_string("/proc/meminfo").ok()?;
    let mut total_kib = None;
    let mut available_kib = None;
    let mut free_kib = 0_u64;

    for line in contents.lines() {
        let Some((key, value)) = line.split_once(':') else {
            continue;
        };
        let Some(number) = value.split_whitespace().next() else {
            continue;
        };
        let Ok(kib) = number.parse::<u64>() else {
            continue;
        };

        match key {
            "MemTotal" => total_kib = Some(kib),
            "MemAvailable" => available_kib = Some(kib),
            "MemFree" => free_kib = kib,
            _ => {}
        }
    }

    let total = total_kib?;
    if total == 0 {
        return None;
    }

    // MemAvailable is preferred; MemFree is a fallback for older kernels.
    let available = available_kib.unwrap_or(free_kib).min(total);
    let used = total - available;

    Some(MemoryInfo {
        used_gib: used as f64 / 1_048_576.0,
        total_gib: total as f64 / 1_048_576.0,
        used_percent: ((used as u128 * 100) / total as u128) as u8,
    })
}

fn is_cpu_sensor(name: &str) -> bool {
    let name = name.trim().to_ascii_lowercase();
    name == "coretemp"
        || name == "k10temp"
        || name == "zenpower"
        || name.contains("cpu")
}

fn read_temperature(path: &Path) -> Option<i64> {
    fs::read_to_string(path).ok()?.trim().parse().ok()
}

fn hwmon_temperature() -> Option<i64> {
    let entries = fs::read_dir("/sys/class/hwmon").ok()?;
    let mut devices: Vec<PathBuf> = entries
        .filter_map(Result::ok)
        .map(|entry| entry.path())
        .collect();
    devices.sort();

    let mut fallback = None;

    for device in devices {
        let Ok(name) = fs::read_to_string(device.join("name")) else {
            continue;
        };
        if !is_cpu_sensor(&name) {
            continue;
        }

        let entries = match fs::read_dir(&device) {
            Ok(entries) => entries,
            Err(_) => continue,
        };
        let mut sensors: Vec<PathBuf> = entries
            .filter_map(Result::ok)
            .map(|entry| entry.path())
            .filter(|path| {
                path.file_name()
                    .and_then(|name| name.to_str())
                    .is_some_and(|name| name.starts_with("temp") && name.ends_with("_input"))
            })
            .collect();
        sensors.sort();

        for sensor in sensors {
            let Some(value) = read_temperature(&sensor) else {
                continue;
            };

            let file_name = sensor
                .file_name()
                .and_then(|name| name.to_str())
                .unwrap_or("");
            let label_path = sensor.with_file_name(file_name.replace("_input", "_label"));
            let label = fs::read_to_string(label_path)
                .unwrap_or_default()
                .trim()
                .to_ascii_lowercase();

            // Prefer package/Tctl/Tdie readings over generic CPU sensor values.
            if label.contains("tctl")
                || label.contains("tdie")
                || label.contains("package")
                || label.contains("cpu")
            {
                return Some(value);
            }

            fallback.get_or_insert(value);
        }
    }

    fallback
}

fn thermal_zone_temperature() -> Option<i64> {
    let entries = fs::read_dir("/sys/class/thermal").ok()?;
    let mut zones: Vec<PathBuf> = entries
        .filter_map(Result::ok)
        .map(|entry| entry.path())
        .filter(|path| {
            path.file_name()
                .and_then(|name| name.to_str())
                .is_some_and(|name| name.starts_with("thermal_zone"))
        })
        .collect();
    zones.sort();

    for zone in zones {
        let kind = fs::read_to_string(zone.join("type")).unwrap_or_default();
        let kind = kind.trim().to_ascii_lowercase();
        if kind.contains("cpu") || kind.contains("package") || kind.contains("x86_pkg_temp") {
            if let Some(value) = read_temperature(&zone.join("temp")) {
                return Some(value);
            }
        }
    }

    None
}

fn cpu_temperature() -> Option<i64> {
    hwmon_temperature().or_else(thermal_zone_temperature)
}

fn temperature_text() -> String {
    cpu_temperature()
        .map(|millidegrees| format!("{}°C", millidegrees / 1000))
        .unwrap_or_else(|| "N/A".to_string())
}

fn json_escape(value: &str) -> String {
    use std::fmt::Write as _;

    let mut escaped = String::with_capacity(value.len());
    for character in value.chars() {
        match character {
            '"' => escaped.push_str("\\\""),
            '\\' => escaped.push_str("\\\\"),
            '\n' => escaped.push_str("\\n"),
            '\r' => escaped.push_str("\\r"),
            '\t' => escaped.push_str("\\t"),
            character if character.is_control() => {
                let _ = write!(escaped, "\\u{:04x}", character as u32);
            }
            character => escaped.push(character),
        }
    }
    escaped
}

fn print_waybar(text: &str, tooltip: &str) {
    println!(
        "{{\"text\":\"{}\",\"tooltip\":\"{}\"}}",
        json_escape(text),
        json_escape(tooltip)
    );
}

fn show_cpu() {
    let usage = cpu_usage();
    print_waybar(
        &format!("{CPU_ICON} {usage}%"),
        &format!("CPU Usage: {usage}%"),
    );
}

fn show_ram() {
    let memory = memory_info().unwrap_or_default();
    print_waybar(
        &format!("{RAM_ICON} {:.1} GiB", memory.used_gib),
        &format!(
            "RAM: {:.1} / {:.1} GiB ({}% used)",
            memory.used_gib, memory.total_gib, memory.used_percent
        ),
    );
}

fn show_temperature() {
    let temperature = temperature_text();
    print_waybar(
        &format!("{TEMP_ICON} {temperature}"),
        &format!("CPU Temperature: {temperature}"),
    );
}

fn show_all() {
    let cpu = cpu_usage();
    let memory = memory_info().unwrap_or_default();
    let temperature = temperature_text();

    print_waybar(
        &format!(
            "{CPU_ICON} {cpu}%  {RAM_ICON} {:.1}G  {TEMP_ICON} {temperature}",
            memory.used_gib
        ),
        &format!(
            "CPU: {cpu}%\nRAM: {:.1} / {:.1} GiB ({}% used)\nCPU Temperature: {temperature}",
            memory.used_gib, memory.total_gib, memory.used_percent
        ),
    );
}

fn print_help() {
    println!(
        "sysinfo — Nuroneko system information for Waybar\n\n\
         USAGE:\n\
         sysinfo [cpu|ram|temp|all]\n\n\
         MODES:\n\
         cpu   Show CPU usage\n\
         ram   Show used and total memory\n\
         temp  Show CPU temperature (N/A when unavailable)\n\
         all   Show all values (default)"
    );
}

fn main() {
    let mut args = env::args().skip(1);
    let mode = args.next().unwrap_or_else(|| "all".to_string());

    if args.next().is_some() {
        eprintln!("Usage: sysinfo [cpu|ram|temp|all]");
        std::process::exit(2);
    }

    match mode.as_str() {
        "cpu" => show_cpu(),
        "ram" => show_ram(),
        "temp" => show_temperature(),
        "all" => show_all(),
        "-h" | "--help" => print_help(),
        _ => {
            eprintln!("Unknown mode: {mode}\nRun 'sysinfo --help' for usage.");
            std::process::exit(2);
        }
    }
}
