use std::io::{BufRead, BufReader, Write};
use std::process::{Command, Stdio};
use std::sync::{Arc, Condvar, Mutex};
use std::thread;
use std::time::Duration;

// Configuration
const WIDTH: usize = 18;
const SCROLL_INTERVAL: Duration = Duration::from_millis(500);
const RETRY_INTERVAL: Duration = Duration::from_secs(2);
const SEPARATOR: &str = "   •   ";
const DELIM: char = '\x1f';

// Media state
#[derive(Clone, Default, PartialEq)]
struct MediaState {
    title: String,
    artist: String,
    player: String,
    status: String,
    position: String,
    length: String,
}

type SharedState = Arc<(Mutex<MediaState>, Condvar)>;

// Parse playerctl output
fn parse_line(line: &str) -> MediaState {
    let parts: Vec<&str> = line.trim_end().splitn(6, DELIM).collect();

    MediaState {
        title: parts.first().unwrap_or(&"").trim().to_string(),
        artist: parts.get(1).unwrap_or(&"").trim().to_string(),
        player: parts.get(2).unwrap_or(&"").trim().to_string(),
        status: parts.get(3).unwrap_or(&"").trim().to_ascii_lowercase(),
        position: parts.get(4).unwrap_or(&"").trim().to_string(),
        length: parts.get(5).unwrap_or(&"").trim().to_string(),
    }
}

// Resolve player icon
fn resolve_icon(player: &str) -> &'static str {
    let name = player.to_ascii_lowercase();

    if name.contains("spotify") {
        "\u{f1bc}"
    } else if name.contains("mpv") {
        "\u{f36e}"
    } else if name.contains("firefox") || name.contains("zen") {
        "\u{f0239}"
    } else if name.contains("chromium") || name.contains("chrome") || name.contains("brave") {
        "\u{f268}"
    } else if name.contains("vlc") {
        "\u{f057c}"
    } else {
        "\u{f001}"
    }
}

// Escape Pango markup
fn html_escape(input: &str) -> String {
    let mut output = String::with_capacity(input.len());

    for ch in input.chars() {
        match ch {
            '&' => output.push_str("&amp;"),
            '<' => output.push_str("&lt;"),
            '>' => output.push_str("&gt;"),
            '"' => output.push_str("&quot;"),
            '\'' => output.push_str("&apos;"),
            _ => output.push(ch),
        }
    }

    output
}

// Escape JSON strings
fn json_escape(input: &str) -> String {
    use std::fmt::Write as FmtWrite;

    let mut output = String::with_capacity(input.len());

    for ch in input.chars() {
        match ch {
            '"' => output.push_str("\\\""),
            '\\' => output.push_str("\\\\"),
            '\n' => output.push_str("\\n"),
            '\r' => output.push_str("\\r"),
            '\t' => output.push_str("\\t"),
            c if c.is_control() => {
                let _ = write!(output, "\\u{:04x}", c as u32);
            }
            _ => output.push(ch),
        }
    }

    output
}

// Build Waybar JSON payload
fn build_payload(state: &MediaState, offset: usize) -> (String, bool, usize) {
    if state.title.is_empty() {
        return (
            r#"{"text":"","tooltip":"","class":"stopped"}"#.into(),
            false,
            0,
        );
    }

    let label = if state.artist.is_empty() {
        state.title.clone()
    } else {
        format!("{} — {}", state.title, state.artist)
    };

    let label_len = label.chars().count();
    let needs_scroll = label_len > WIDTH;

    let (visible, cycle_len) = if needs_scroll {
        let chars: Vec<char> = label.chars().chain(SEPARATOR.chars()).collect();

        let len = chars.len();
        let start = offset % len;

        let visible: String = chars.iter().cycle().skip(start).take(WIDTH).collect();

        (visible, len)
    } else {
        let mut visible = label.clone();
        visible.extend(std::iter::repeat_n(' ', WIDTH - label_len));

        (visible, 0)
    };

    let status = match state.status.as_str() {
        "playing" => "playing",
        "paused" => "paused",
        _ => "stopped",
    };

    let icon = resolve_icon(&state.player);
    let text = format!("{}  {}", icon, html_escape(&visible));

    let mut tooltip = if state.player.is_empty() {
        format!("{}\n{}", status, label)
    } else {
        format!("{} ({})\n{}", state.player, status, label)
    };

    if !state.position.is_empty() && !state.length.is_empty() {
        tooltip.push_str(&format!("\n[{}/{}]", state.position, state.length));
    }

    let payload = format!(
        r#"{{"text":"{}","tooltip":"{}","class":"{}"}}"#,
        json_escape(&text),
        json_escape(&html_escape(&tooltip)),
        status
    );

    (payload, needs_scroll, cycle_len)
}

// Update shared media state
fn update_state(state: &Mutex<MediaState>, cvar: &Condvar, new_state: MediaState) {
    let mut current = state.lock().unwrap_or_else(|e| e.into_inner());

    if *current != new_state {
        *current = new_state;
        cvar.notify_all();
    }
}

// Watch playerctl metadata changes
fn spawn_watcher(shared: SharedState) {
    let format = [
        "{{title}}",
        "{{artist}}",
        "{{playerName}}",
        "{{status}}",
        "{{duration(position)}}",
        "{{duration(mpris:length)}}",
    ]
    .join(&DELIM.to_string());

    thread::spawn(move || {
        let (lock, cvar) = &*shared;

        loop {
            let result = Command::new("playerctl")
                .args(["--follow", "metadata", "--format", &format])
                .stdout(Stdio::piped())
                .stderr(Stdio::null())
                .spawn();

            match result {
                Ok(mut child) => {
                    if let Some(stdout) = child.stdout.take() {
                        let reader = BufReader::new(stdout);

                        for line in reader.lines() {
                            match line {
                                Ok(line) => {
                                    update_state(lock, cvar, parse_line(&line));
                                }
                                Err(_) => break,
                            }
                        }
                    }

                    let _ = child.wait();
                }
                Err(_) => {
                    thread::sleep(RETRY_INTERVAL);
                    continue;
                }
            }

            // Clear state when playerctl exits
            update_state(lock, cvar, MediaState::default());

            thread::sleep(RETRY_INTERVAL);
        }
    });
}

// Main
fn main() {
    let shared = Arc::new((Mutex::new(MediaState::default()), Condvar::new()));

    spawn_watcher(Arc::clone(&shared));

    let (lock, cvar) = &*shared;

    let stdout = std::io::stdout();
    let mut output = stdout.lock();

    let mut current = lock.lock().unwrap_or_else(|e| e.into_inner());

    let mut last_label = String::new();
    let mut last_payload = String::new();
    let mut offset = 0usize;

    loop {
        let state = current.clone();

        let label = if state.artist.is_empty() {
            state.title.clone()
        } else {
            format!("{} — {}", state.title, state.artist)
        };

        // Reset scrolling when track changes
        if label != last_label {
            last_label.clone_from(&label);
            offset = 0;
        }

        let (payload, needs_scroll, cycle_len) = build_payload(&state, offset);

        // Only emit changed output
        if payload != last_payload {
            if writeln!(output, "{}", payload).is_err() || output.flush().is_err() {
                break;
            }

            last_payload = payload;
        }

        // Scroll only while playing
        if state.status == "playing" && needs_scroll && cycle_len > 0 {
            let (guard, timeout) = cvar
                .wait_timeout(current, SCROLL_INTERVAL)
                .unwrap_or_else(|e| e.into_inner());

            current = guard;

            if timeout.timed_out() {
                offset = (offset + 1) % cycle_len;
            }
        } else {
            current = cvar.wait(current).unwrap_or_else(|e| e.into_inner());
        }
    }
}
