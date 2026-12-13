# Nuroneko Rust tools

Small, dependency-free Rust programs used by Nuroneko:

- `wallpaper-theme`: extracts a wallpaper palette and updates the shared CSS, Mako colors, palette JSON, and Cava terminal colors.
- `sysinfo`: reads CPU usage, RAM usage, and CPU temperature for Waybar.
- `media-title`: follows MPRIS metadata through `playerctl` and prints Waybar JSON.

## Build

Requires Rust/Cargo 1.82 or newer. From this directory:

```sh
cargo build --release --bins
```

The executables are written to `target/release/`. Install them into `~/.local/bin/` or another directory on `PATH`:

```sh
install -Dm755 target/release/wallpaper-theme "$HOME/.local/bin/wallpaper-theme"
install -Dm755 target/release/sysinfo         "$HOME/.local/bin/sysinfo"
install -Dm755 target/release/media-title     "$HOME/.local/bin/media-title"
```

## Runtime requirements

- `wallpaper-theme`: ImageMagick (`magick`).
- `media-title`: `playerctl` and an MPRIS-compatible media player.
- `sysinfo`: Linux `/proc` and `/sys`; no external command is required.

`wallpaper-theme` writes `nuroneko-dynamic.css`, which can be imported by both Waybar and SwayNC. It also writes the Mako color snippet, the palette JSON, and the Cava terminal `[color]` section.

Examples:

```sh
sysinfo cpu
sysinfo ram
sysinfo temp
sysinfo all
wallpaper-theme --sync
media-title
```

No compiled binaries are stored in this source package. Build them on the target machine, or publish separate prebuilt releases for supported Linux architectures.
