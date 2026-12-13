use std::{
    env,
    ffi::OsString,
    fs::{self, File, OpenOptions},
    io::{self, Write},
    os::unix::{
        fs::{MetadataExt, OpenOptionsExt, PermissionsExt},
        io::AsRawFd,
        process::CommandExt,
    },
    path::{Path, PathBuf},
    process::{Command, Stdio},
    time::{SystemTime, UNIX_EPOCH},
};

const VERSION: &str = env!("CARGO_PKG_VERSION");
const CACHE_SCHEMA: &str = "nuroneko-oklab-v2";
const LOCK_EX: i32 = 2;
const FILE_MODE: u32 = 0o644;

#[derive(Clone, Copy, Debug)]
struct Rgb {
    r: f64,
    g: f64,
    b: f64,
}

#[derive(Clone, Copy, Debug)]
struct Oklab {
    l: f64,
    a: f64,
    b: f64,
}

#[derive(Clone, Copy, Debug)]
struct HueBin {
    score: f64,
    l: f64,
    c: f64,
    cos: f64,
    sin: f64,
    weight: f64,
}

impl Default for HueBin {
    fn default() -> Self {
        Self {
            score: 0.0,
            l: 0.0,
            c: 0.0,
            cos: 0.0,
            sin: 0.0,
            weight: 0.0,
        }
    }
}

#[derive(Clone, Copy, Debug)]
struct Palette {
    surface: Rgb,
    surface_alt: Rgb,
    tile_bg: Rgb,
    tile_hover: Rgb,
    tooltip_bg: Rgb,
    primary: Rgb,
    primary_hover: Rgb,
}

struct Paths {
    current_wallpaper: PathBuf,
    cache_dir: PathBuf,
    palette_cache: PathBuf,
    dynamic_css: PathBuf,
    waybar_style: PathBuf,
    palette_json: PathBuf,
    mako_colors: PathBuf,
    cava_tui_config: PathBuf,
    magick: OsString,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum RunMode {
    Sync,
    Async,
    Worker,
}

struct Options {
    mode: RunMode,
    wallpaper: Option<PathBuf>,
    force: bool,
}

impl Rgb {
    fn from_u8(r: u8, g: u8, b: u8) -> Self {
        Self {
            r: r as f64,
            g: g as f64,
            b: b as f64,
        }
    }

    fn from_hex(hex: &str) -> Result<Self, String> {
        let value = hex.trim().trim_start_matches('#');
        if value.len() != 6 || !value.is_ascii() {
            return Err(format!("Invalid RGB color: {hex}"));
        }

        let parse = |start: usize| {
            u8::from_str_radix(&value[start..start + 2], 16)
                .map_err(|_| format!("Invalid RGB color: {hex}"))
        };

        Ok(Self {
            r: parse(0)? as f64,
            g: parse(2)? as f64,
            b: parse(4)? as f64,
        })
    }

    fn to_hex(self) -> String {
        format!(
            "#{:02X}{:02X}{:02X}",
            self.r.round().clamp(0.0, 255.0) as u8,
            self.g.round().clamp(0.0, 255.0) as u8,
            self.b.round().clamp(0.0, 255.0) as u8,
        )
    }

    fn to_lower_hex(self) -> String {
        self.to_hex().to_ascii_lowercase()
    }

    fn to_rgba(self, alpha: f64) -> String {
        format!(
            "rgba({}, {}, {}, {:.2})",
            self.r.round().clamp(0.0, 255.0) as u8,
            self.g.round().clamp(0.0, 255.0) as u8,
            self.b.round().clamp(0.0, 255.0) as u8,
            alpha.clamp(0.0, 1.0)
        )
    }

    fn mix(self, other: Self, amount: f64) -> Self {
        let amount = amount.clamp(0.0, 1.0);
        Self {
            r: self.r * (1.0 - amount) + other.r * amount,
            g: self.g * (1.0 - amount) + other.g * amount,
            b: self.b * (1.0 - amount) + other.b * amount,
        }
    }

    fn to_oklab(self) -> Oklab {
        let linearize = |channel: f64| {
            let value = channel / 255.0;
            if value <= 0.04045 {
                value / 12.92
            } else {
                ((value + 0.055) / 1.055).powf(2.4)
            }
        };

        let r = linearize(self.r);
        let g = linearize(self.g);
        let b = linearize(self.b);

        let l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b;
        let m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b;
        let s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b;

        let l = l.cbrt();
        let m = m.cbrt();
        let s = s.cbrt();

        Oklab {
            l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
        }
    }
}

impl Oklab {
    fn from_lch(l: f64, chroma: f64, hue: f64) -> Self {
        Self {
            l,
            a: chroma * hue.cos(),
            b: chroma * hue.sin(),
        }
    }

    fn chroma(self) -> f64 {
        (self.a * self.a + self.b * self.b).sqrt()
    }

    fn hue(self) -> f64 {
        self.b.atan2(self.a)
    }

    fn mix(self, other: Self, amount: f64) -> Self {
        let amount = amount.clamp(0.0, 1.0);
        Self {
            l: self.l * (1.0 - amount) + other.l * amount,
            a: self.a * (1.0 - amount) + other.a * amount,
            b: self.b * (1.0 - amount) + other.b * amount,
        }
    }

    fn to_rgb(self) -> Rgb {
        let l = self.l + 0.3963377774 * self.a + 0.2158037573 * self.b;
        let m = self.l - 0.1055613458 * self.a - 0.0638541728 * self.b;
        let s = self.l - 0.0894841775 * self.a - 1.2914855480 * self.b;

        let l = l * l * l;
        let m = m * m * m;
        let s = s * s * s;

        let convert = |value: f64| {
            let value = value.clamp(0.0, 1.0);
            let channel = if value <= 0.0031308 {
                12.92 * value
            } else {
                1.055 * value.powf(1.0 / 2.4) - 0.055
            };
            channel * 255.0
        };

        Rgb {
            r: convert(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
            g: convert(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
            b: convert(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
        }
    }
}

impl Palette {
    fn cache_text(self) -> String {
        [
            self.surface,
            self.surface_alt,
            self.tile_bg,
            self.tile_hover,
            self.tooltip_bg,
            self.primary,
            self.primary_hover,
        ]
        .iter()
        .map(|color| color.to_hex())
        .collect::<Vec<_>>()
        .join("\n")
            + "\n"
    }

    fn from_cache_text(input: &str) -> Option<Self> {
        let mut colors = input.lines().map(Rgb::from_hex);
        Some(Self {
            surface: colors.next()?.ok()?,
            surface_alt: colors.next()?.ok()?,
            tile_bg: colors.next()?.ok()?,
            tile_hover: colors.next()?.ok()?,
            tooltip_bg: colors.next()?.ok()?,
            primary: colors.next()?.ok()?,
            primary_hover: colors.next()?.ok()?,
        })
    }

    fn to_css(self) -> String {
        format!(
            "/* Generated by wallpaper-theme. Do not edit manually. */\n\
             @define-color nr-surface {};\n\
             @define-color nr-surface-alt {};\n\
             @define-color nr-tile-bg {};\n\
             @define-color nr-tile-hover {};\n\
             @define-color nr-tooltip-bg {};\n\
             @define-color nr-primary {};\n\
             @define-color nr-primary-hover {};\n\
             @define-color nr-primary-soft {};\n\
             @define-color nr-on-primary #081116;\n",
            self.surface.to_hex(),
            self.surface_alt.to_hex(),
            self.tile_bg.to_hex(),
            self.tile_hover.to_hex(),
            self.tooltip_bg.to_hex(),
            self.primary.to_hex(),
            self.primary_hover.to_hex(),
            self.primary.to_rgba(0.18),
        )
    }

    fn to_mako_colors(self) -> String {
        format!(
            "# Generated by wallpaper-theme. Do not edit manually.\n\
             background-color={}E6\n\
             text-color=#e6f1ecFF\n\
             border-color={}FF\n",
            self.surface.to_lower_hex(),
            self.primary.to_lower_hex(),
        )
    }

    fn cava_gradient(self) -> [Rgb; 4] {
        let white = Rgb::from_u8(255, 255, 255);
        [
            self.surface.mix(self.primary, 0.55),
            self.primary,
            self.primary_hover,
            self.primary.mix(white, 0.58),
        ]
    }

    fn to_json(self, wallpaper: &Path, cache_key: &str) -> String {
        let [cava_1, cava_2, cava_3, cava_4] = self.cava_gradient();
        format!(
            "{{\n\
             \t\"schema\": \"nuroneko-palette-v1\",\n\
             \t\"algorithm\": \"{}\",\n\
             \t\"cache_key\": \"{}\",\n\
             \t\"wallpaper\": \"{}\",\n\
             \t\"colors\": {{\n\
             \t\t\"surface\": \"{}\",\n\
             \t\t\"surface_alt\": \"{}\",\n\
             \t\t\"tile_bg\": \"{}\",\n\
             \t\t\"tile_hover\": \"{}\",\n\
             \t\t\"tooltip_bg\": \"{}\",\n\
             \t\t\"primary\": \"{}\",\n\
             \t\t\"primary_hover\": \"{}\",\n\
             \t\t\"primary_soft\": \"{}\",\n\
             \t\t\"on_primary\": \"#081116\",\n\
             \t\t\"foreground\": \"#E6F1EC\"\n\
             \t}},\n\
             \t\"cava\": {{\n\
             \t\t\"gradient_color_1\": \"{}\",\n\
             \t\t\"gradient_color_2\": \"{}\",\n\
             \t\t\"gradient_color_3\": \"{}\",\n\
             \t\t\"gradient_color_4\": \"{}\"\n\
             \t}}\n\
             }}\n",
            CACHE_SCHEMA,
            cache_key,
            json_escape(&wallpaper.to_string_lossy()),
            self.surface.to_hex(),
            self.surface_alt.to_hex(),
            self.tile_bg.to_hex(),
            self.tile_hover.to_hex(),
            self.tooltip_bg.to_hex(),
            self.primary.to_hex(),
            self.primary_hover.to_hex(),
            self.primary.to_rgba(0.18),
            cava_1.to_hex(),
            cava_2.to_hex(),
            cava_3.to_hex(),
            cava_4.to_hex(),
        )
    }

    fn to_cava_config(self, original: &str) -> String {
        let [c1, c2, c3, c4] = self.cava_gradient();
        let generated = format!(
            "[color]\n\
             gradient = 1\n\
             gradient_color_1 = '{}'\n\
             gradient_color_2 = '{}'\n\
             gradient_color_3 = '{}'\n\
             gradient_color_4 = '{}'\n",
            c1.to_lower_hex(),
            c2.to_lower_hex(),
            c3.to_lower_hex(),
            c4.to_lower_hex(),
        );
        replace_ini_section(original, "color", &generated)
    }
}

impl Paths {
    fn from_environment() -> Result<Self, String> {
        let home = env::var_os("HOME")
            .map(PathBuf::from)
            .ok_or_else(|| "HOME is not set".to_string())?;
        let config_home = env_path("XDG_CONFIG_HOME", home.join(".config"));
        let cache_home = env_path("XDG_CACHE_HOME", home.join(".cache"));
        let data_home = env_path("XDG_DATA_HOME", home.join(".local/share"));

        let waybar_dir = config_home.join("waybar");
        let mako_dir = config_home.join("mako");
        let cava_dir = config_home.join("cava");
        let cache_dir = env_path(
            "NURONEKO_THEME_CACHE_DIR",
            cache_home.join("nuroneko/wallpaper-theme"),
        );

        Ok(Self {
            current_wallpaper: env_path(
                "NURONEKO_WALL_CURRENT",
                data_home.join("wallpapers/current"),
            ),
            palette_cache: cache_dir.join("palettes"),
            cache_dir,
            dynamic_css: env_path(
                "NURONEKO_DYNAMIC_CSS",
                waybar_dir.join("themes/nuroneko-dynamic.css"),
            ),
            waybar_style: env_path("NURONEKO_WAYBAR_STYLE", waybar_dir.join("style.css")),
            palette_json: env_path(
                "NURONEKO_PALETTE_JSON",
                config_home.join("nuroneko/palette.json"),
            ),
            mako_colors: env_path("NURONEKO_MAKO_COLORS", mako_dir.join("colors")),
            cava_tui_config: env_path(
                "NURONEKO_CAVA_TUI_CONFIG",
                env_path("NURONEKO_CAVA_CONFIG", cava_dir.join("config")),
            ),
            magick: env::var_os("NURONEKO_MAGICK").unwrap_or_else(|| OsString::from("magick")),
        })
    }
}

fn env_path(name: &str, fallback: PathBuf) -> PathBuf {
    env::var_os(name)
        .filter(|value| !value.is_empty())
        .map(PathBuf::from)
        .unwrap_or(fallback)
}

fn json_escape(input: &str) -> String {
    let mut output = String::with_capacity(input.len() + 8);
    for character in input.chars() {
        match character {
            '"' => output.push_str("\\\""),
            '\\' => output.push_str("\\\\"),
            '\n' => output.push_str("\\n"),
            '\r' => output.push_str("\\r"),
            '\t' => output.push_str("\\t"),
            c if c.is_control() => {
                use std::fmt::Write as _;
                let _ = write!(output, "\\u{:04x}", c as u32);
            }
            c => output.push(c),
        }
    }
    output
}

fn extract_palette(path: &Path, magick: &OsString) -> Result<Palette, Box<dyn std::error::Error>> {
    let mut image_argument = path.as_os_str().to_os_string();
    image_argument.push("[0]");

    let output = Command::new(magick)
        .arg(image_argument)
        .args(["-auto-orient", "-sample", "128x128!", "-depth", "8", "rgb:-"])
        .stderr(Stdio::null())
        .output()?;

    if !output.status.success() || output.stdout.len() < 3 || output.stdout.len() % 3 != 0 {
        return Err("Failed to read wallpaper with ImageMagick (magick)".into());
    }

    let mut bins = [HueBin::default(); 360];
    let mut bg_a = 0.0;
    let mut bg_b = 0.0;
    let mut bg_weight = 0.0;

    for pixel in output.stdout.chunks_exact(3) {
        let lab = Rgb::from_u8(pixel[0], pixel[1], pixel[2]).to_oklab();
        let chroma = lab.chroma();

        if lab.l < 0.65 {
            let weight = (0.65 - lab.l) * (0.2 + chroma);
            bg_a += lab.a * weight;
            bg_b += lab.b * weight;
            bg_weight += weight;
        }

        if lab.l < 0.22 || lab.l > 0.92 || chroma < 0.035 {
            continue;
        }

        let hue = lab.hue();
        let mut degrees = hue.to_degrees();
        if degrees < 0.0 {
            degrees += 360.0;
        }

        let index = (degrees as usize) % 360;
        let weight = chroma.powf(2.2) * (1.4 - (lab.l - 0.62).abs().min(0.6));

        bins[index].score += weight;
        bins[index].l += lab.l * weight;
        bins[index].c += chroma * weight;
        bins[index].cos += hue.cos() * weight;
        bins[index].sin += hue.sin() * weight;
        bins[index].weight += weight;
    }

    let mut best_score = 0.0;
    let mut best_center = 0usize;

    for center in 0..360 {
        let score: f64 = (-7i32..=7)
            .map(|offset| {
                let index = (center as i32 + offset).rem_euclid(360) as usize;
                bins[index].score * (1.0 - offset.abs() as f64 / 8.0)
            })
            .sum();

        if score > best_score {
            best_score = score;
            best_center = center;
        }
    }

    let (primary, bg_hint) = if best_score > 0.0 {
        let mut total = HueBin::default();

        for offset in -7i32..=7 {
            let index = (best_center as i32 + offset).rem_euclid(360) as usize;
            let bin = bins[index];
            total.l += bin.l;
            total.c += bin.c;
            total.cos += bin.cos;
            total.sin += bin.sin;
            total.weight += bin.weight;
        }

        let hue = total.sin.atan2(total.cos);
        let chroma = (total.c / total.weight).clamp(0.085, 0.21);
        let lightness = (total.l / total.weight).clamp(0.74, 0.85);

        (
            Oklab::from_lch(lightness, chroma, hue),
            Oklab::from_lch(0.30, chroma * 0.35, hue),
        )
    } else {
        (
            Oklab {
                l: 0.82,
                a: 0.0,
                b: 0.0,
            },
            Oklab {
                l: 0.25,
                a: 0.0,
                b: 0.0,
            },
        )
    };

    let primary_hover = Oklab {
        l: (primary.l + 0.06).min(0.92),
        a: primary.a * 1.05,
        b: primary.b * 1.05,
    };

    let background = if bg_weight > 0.0 {
        Oklab {
            l: 0.26,
            a: (bg_a / bg_weight).clamp(-0.04, 0.04),
            b: (bg_b / bg_weight).clamp(-0.04, 0.04),
        }
    } else {
        bg_hint
    };

    let surface = Rgb::from_hex("#070B10")?.to_oklab().mix(background, 0.28).to_rgb();
    let surface_alt = Rgb::from_hex("#0C121A")?.to_oklab().mix(background, 0.32).to_rgb();
    let tile_bg = Rgb::from_hex("#101822")?.to_oklab().mix(background, 0.34).to_rgb();
    let tile_hover = Rgb::from_hex("#172331")?.to_oklab().mix(background, 0.38).to_rgb();
    let tooltip_bg = Rgb::from_hex("#05080C")?.to_oklab().mix(background, 0.22).to_rgb();

    Ok(Palette {
        surface,
        surface_alt,
        tile_bg,
        tile_hover,
        tooltip_bg,
        primary: primary.to_rgb(),
        primary_hover: primary_hover.to_rgb(),
    })
}

fn replace_ini_section(original: &str, section: &str, replacement: &str) -> String {
    let target = format!("[{section}]");
    let mut output = Vec::new();
    let mut inside_target = false;
    let mut inserted = false;

    for line in original.lines() {
        let trimmed = line.trim();
        let is_section = trimmed.starts_with('[') && trimmed.ends_with(']');

        if is_section {
            inside_target = false;
            if trimmed.eq_ignore_ascii_case(&target) {
                if !inserted {
                    output.extend(replacement.trim_end_matches('\n').lines().map(str::to_owned));
                    inserted = true;
                }
                inside_target = true;
                continue;
            }
        }

        if !inside_target {
            output.push(line.to_owned());
        }
    }

    if !inserted {
        if !output.is_empty() && !output.last().is_some_and(|line| line.is_empty()) {
            output.push(String::new());
        }
        output.extend(replacement.trim_end_matches('\n').lines().map(str::to_owned));
    }

    output.join("\n") + "\n"
}

fn hash(data: &str) -> String {
    let mut value: u64 = 0xcbf29ce484222325;
    for byte in data.bytes() {
        value ^= byte as u64;
        value = value.wrapping_mul(0x100000001b3);
    }
    format!("{value:016x}")
}

fn file_mtime_ns(metadata: &fs::Metadata) -> u128 {
    metadata
        .modified()
        .ok()
        .and_then(|time| time.duration_since(UNIX_EPOCH).ok())
        .map(|duration| duration.as_nanos())
        .unwrap_or_default()
}

fn atomic_write(path: &Path, data: &[u8], requested_mode: Option<u32>) -> io::Result<bool> {
    // Dotfile managers commonly symlink generated config paths into a repo.
    // Rename the symlink target, not the symlink itself.
    let destination = match fs::symlink_metadata(path) {
        Ok(metadata) if metadata.file_type().is_symlink() => fs::canonicalize(path)?,
        _ => path.to_path_buf(),
    };

    if fs::read(&destination).is_ok_and(|old| old == data) {
        return Ok(false);
    }

    let parent = destination
        .parent()
        .filter(|parent| !parent.as_os_str().is_empty())
        .unwrap_or(Path::new("."));
    fs::create_dir_all(parent)?;

    let mode = requested_mode.unwrap_or_else(|| {
        fs::metadata(&destination)
            .map(|metadata| metadata.permissions().mode() & 0o777)
            .unwrap_or(FILE_MODE)
    });
    let filename = destination
        .file_name()
        .unwrap_or_else(|| std::ffi::OsStr::new("output"))
        .to_string_lossy();
    let timestamp = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_nanos();
    let temporary = parent.join(format!(".{filename}.{}.{}.tmp", std::process::id(), timestamp));

    let result = (|| -> io::Result<()> {
        let mut file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .mode(mode)
            .open(&temporary)?;
        file.write_all(data)?;
        file.sync_all()?;
        fs::rename(&temporary, &destination)?;
        if let Ok(directory) = File::open(parent) {
            let _ = directory.sync_all();
        }
        Ok(())
    })();

    if result.is_err() {
        let _ = fs::remove_file(&temporary);
    }
    result?;
    Ok(true)
}

fn lock_exclusive(path: &Path) -> io::Result<File> {
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent)?;
    }

    let file = OpenOptions::new()
        .read(true)
        .write(true)
        .create(true)
        .mode(0o600)
        .open(path)?;

    unsafe extern "C" {
        fn flock(fd: i32, operation: i32) -> i32;
    }

    // The lock is released automatically when the file descriptor is dropped.
    if unsafe { flock(file.as_raw_fd(), LOCK_EX) } != 0 {
        return Err(io::Error::last_os_error());
    }
    Ok(file)
}

fn parse_options() -> Result<Options, String> {
    let mut args = env::args_os().skip(1);
    let mut mode = RunMode::Sync;
    let mut wallpaper: Option<PathBuf> = None;
    let mut force = false;

    while let Some(argument) = args.next() {
        let value = argument.to_string_lossy().into_owned();
        match value.as_str() {
            "-h" | "--help" => {
                print_help();
                std::process::exit(0);
            }
            "-V" | "--version" => {
                println!("wallpaper-theme {VERSION}");
                std::process::exit(0);
            }
            "--sync" => mode = RunMode::Sync,
            "--async" => mode = RunMode::Async,
            "--worker" => mode = RunMode::Worker,
            "--force" => force = true,
            "--" => {
                if let Some(path) = args.next() {
                    wallpaper = Some(PathBuf::from(path));
                }
                if args.next().is_some() {
                    return Err("Only one wallpaper path may be supplied".into());
                }
                break;
            }
            option if option.starts_with('-') => {
                return Err(format!("Unknown option: {option}"));
            }
            _ => {
                if wallpaper.is_some() {
                    return Err("Only one wallpaper path may be supplied".into());
                }
                wallpaper = Some(PathBuf::from(argument));
            }
        }
    }

    Ok(Options {
        mode,
        wallpaper,
        force,
    })
}

fn print_help() {
    println!(
        "wallpaper-theme {VERSION}\n\
         Generate one Nuroneko palette and synchronize desktop theme files.\n\n\
         USAGE:\n\
         wallpaper-theme [OPTIONS] [WALLPAPER]\n\n\
         OPTIONS:\n\
         --sync       Run synchronously (default)\n\
         --async      Spawn a detached refresh worker\n\
         --worker     Internal worker mode\n\
         --force      Re-extract the palette instead of using the palette cache\n\
         -h, --help   Print this help\n\
         -V, --version Print version\n\n\
         With no wallpaper argument, use NURONEKO_WALL_CURRENT or\n\
         $XDG_DATA_HOME/wallpapers/current.\n\n\
         Generated files:\n\
         - Waybar dynamic CSS\n\
         - Nuroneko palette.json\n\
         - Mako color snippet\n\
         - Cava terminal [color] section"
    );
}

fn spawn_async(
    image: Option<&Path>,
    force: bool,
    log_path: &Path,
) -> Result<(), Box<dyn std::error::Error>> {
    if let Some(parent) = log_path.parent() {
        fs::create_dir_all(parent)?;
    }
    let log = OpenOptions::new()
        .create(true)
        .append(true)
        .mode(0o600)
        .open(log_path)?;
    let log_error = log.try_clone()?;

    let mut command = Command::new(env::current_exe()?);
    command.arg("--worker");
    if force {
        command.arg("--force");
    }
    if let Some(path) = image {
        command.arg("--").arg(path);
    }
    command
        .stdin(Stdio::null())
        .stdout(Stdio::from(log))
        .stderr(Stdio::from(log_error));

    unsafe {
        command.pre_exec(|| {
            unsafe extern "C" {
                fn setsid() -> i32;
            }
            if setsid() < 0 {
                return Err(io::Error::last_os_error());
            }
            Ok(())
        });
    }

    command.spawn()?;
    println!("Wallpaper theme refresh queued.");
    Ok(())
}

fn run_sync(options: &Options, paths: &Paths) -> Result<(), Box<dyn std::error::Error>> {
    fs::create_dir_all(&paths.cache_dir)?;
    fs::create_dir_all(&paths.palette_cache)?;

    let _lock = lock_exclusive(&paths.cache_dir.join("refresh.lock"))?;

    let requested = options
        .wallpaper
        .as_ref()
        .unwrap_or(&paths.current_wallpaper);
    let wallpaper = fs::canonicalize(requested)
        .map_err(|_| format!("Wallpaper not found: {}", requested.display()))?;
    let metadata = fs::metadata(&wallpaper)?;

    let cache_key = hash(&format!(
        "{}|{}:{}:{}:{}:{}:{}|{}",
        wallpaper.display(),
        metadata.dev(),
        metadata.ino(),
        metadata.len(),
        file_mtime_ns(&metadata),
        metadata.ctime(),
        metadata.ctime_nsec(),
        CACHE_SCHEMA
    ));
    let cache_file = paths.palette_cache.join(format!("{cache_key}.palette"));

    let (palette, cache_hit) = if !options.force && cache_file.is_file() {
        match fs::read_to_string(&cache_file)
            .ok()
            .and_then(|contents| Palette::from_cache_text(&contents))
        {
            Some(palette) => (palette, true),
            None => (extract_palette(&wallpaper, &paths.magick)?, false),
        }
    } else {
        (extract_palette(&wallpaper, &paths.magick)?, false)
    };

    if !cache_hit {
        atomic_write(&cache_file, palette.cache_text().as_bytes(), Some(0o644))?;
    }

    // A no-argument invocation follows the current symlink. Avoid publishing
    // a stale palette if the wallpaper changed while extraction was running.
    let check_current = options.wallpaper.is_none()
        || env::var_os("NURONEKO_WALL_CHECK_CURRENT").is_some_and(|value| {
            value.as_os_str() == std::ffi::OsStr::new("1")
        });
    if check_current
        && fs::canonicalize(&paths.current_wallpaper).is_ok_and(|current| current != wallpaper)
    {
        println!("Wallpaper changed during extraction; skipped stale palette.");
        return Ok(());
    }

    // Prepare every output before touching any destination. This avoids a
    // partial theme update when an input config cannot be read or parsed.
    let css = palette.to_css();
    let json = palette.to_json(&wallpaper, &cache_key);
    let mako = palette.to_mako_colors();
    let cava_update = if paths.cava_tui_config.is_file() {
        let original = fs::read_to_string(&paths.cava_tui_config)?;
        let mode = fs::metadata(&paths.cava_tui_config)
            .map(|metadata| metadata.permissions().mode() & 0o777)
            .unwrap_or(FILE_MODE);
        Some((palette.to_cava_config(&original), mode))
    } else {
        None
    };

    let css_changed = atomic_write(&paths.dynamic_css, css.as_bytes(), Some(FILE_MODE))?;
    let json_changed = atomic_write(&paths.palette_json, json.as_bytes(), Some(FILE_MODE))?;
    let mako_changed = atomic_write(&paths.mako_colors, mako.as_bytes(), Some(FILE_MODE))?;
    let cava_changed = if let Some((updated, mode)) = cava_update {
        atomic_write(&paths.cava_tui_config, updated.as_bytes(), Some(mode))?
    } else {
        false
    };

    if css_changed && paths.waybar_style.is_file() {
        let file = OpenOptions::new().append(true).open(&paths.waybar_style)?;
        file.set_times(std::fs::FileTimes::new().set_modified(SystemTime::now()))?;
    }

    println!("Wallpaper: {}", wallpaper.display());
    println!("Palette: {}", paths.palette_json.display());
    println!("Cache: {cache_key} ({})", if cache_hit { "hit" } else { "miss" });
    println!(
        "Updated: CSS={} JSON={} Mako={} Cava={}",
        css_changed, json_changed, mako_changed, cava_changed
    );
    println!("Primary: {}", palette.primary.to_hex());

    Ok(())
}

fn main() {
    if let Err(error) = run() {
        eprintln!("wallpaper-theme: {error}");
        std::process::exit(1);
    }
}

fn run() -> Result<(), Box<dyn std::error::Error>> {
    let options = parse_options().map_err(|message| io::Error::new(io::ErrorKind::InvalidInput, message))?;
    let paths = Paths::from_environment()
        .map_err(|message| io::Error::new(io::ErrorKind::InvalidInput, message))?;

    if options.mode == RunMode::Async {
        return spawn_async(
            options.wallpaper.as_deref(),
            options.force,
            &paths.cache_dir.join("refresh.log"),
        );
    }

    run_sync(&options, &paths)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rgb_hex_round_trip() {
        let color = Rgb::from_hex("#85BD66").expect("valid hex");
        assert_eq!(color.to_hex(), "#85BD66");
        assert_eq!(color.to_lower_hex(), "#85bd66");
    }

    #[test]
    fn json_escape_handles_control_characters() {
        assert_eq!(json_escape("a\"b\\c\nd"), "a\\\"b\\\\c\\nd");
    }


    #[test]
    fn atomic_write_preserves_symlink() {
        use std::os::unix::fs::symlink;

        let nonce = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let root = env::temp_dir().join(format!("wallpaper-theme-test-{}-{nonce}", std::process::id()));
        fs::create_dir_all(&root).unwrap();
        let target = root.join("target.css");
        let link = root.join("linked.css");
        fs::write(&target, "old").unwrap();
        symlink(&target, &link).unwrap();

        assert!(atomic_write(&link, b"new", Some(0o644)).unwrap());
        assert!(fs::symlink_metadata(&link).unwrap().file_type().is_symlink());
        assert_eq!(fs::read_to_string(&target).unwrap(), "new");

        fs::remove_dir_all(root).unwrap();
    }

    #[test]
    fn cava_color_section_is_replaced_and_other_sections_survive() {
        let source = "[general]\nbars = 0\n\n[color]\ngradient = 0\n\n[input]\nmethod = pulse\n";
        let palette = Palette {
            surface: Rgb::from_hex("#101010").unwrap(),
            surface_alt: Rgb::from_hex("#111111").unwrap(),
            tile_bg: Rgb::from_hex("#121212").unwrap(),
            tile_hover: Rgb::from_hex("#131313").unwrap(),
            tooltip_bg: Rgb::from_hex("#141414").unwrap(),
            primary: Rgb::from_hex("#85BD66").unwrap(),
            primary_hover: Rgb::from_hex("#95D275").unwrap(),
        };
        let output = palette.to_cava_config(source);
        assert!(output.contains("[general]\nbars = 0"));
        assert!(output.contains("[color]\ngradient = 1"));
        assert!(output.contains("[input]\nmethod = pulse"));
        assert_eq!(output.matches("[color]").count(), 1);
    }
}
