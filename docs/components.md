# Components

Nuroneko combines upstream desktop applications with project-specific scripts and Rust utilities. This page explains the role of each layer; for exact package names, see [Dependencies](./dependencies.md) and the package manifests under `packages/`.

## 1. Compositor and Wayland session

| Component | Role |
| :--- | :--- |
| **Hyprland 0.57.x** | Wayland compositor and window manager, configured with Lua modules |
| **Hypridle** | Idle detection and idle-triggered actions |
| **Hyprlock** | Session lock screen |
| **Hyprpicker** | Wayland color picker |
| **XDG Desktop Portal** | Desktop portal interfaces used by screen sharing, file selection, and application integration |
| **Hyprland session wrapper** | Starts the Hyprland session with conditional D-Bus handling on non-`systemd` targets |

## 2. Panel, launcher, notifications, and power menu

| Component | Role |
| :--- | :--- |
| **Waybar** | Status bar, workspaces, system metrics, media information, network, audio, power, and device controls |
| **Rofi** | Application launcher, quick menu, clipboard selector, emoji picker, keybinding reference, and wallpaper selector |
| **Mako** | Default notification daemon |
| **SwayNC** | Alternative notification daemon and notification center |
| **Wlogout** | Logout, lock, suspend, reboot, shutdown, and hibernate menu |

Only one notification daemon should normally own notification delivery. Choose the backend in `config/hypr/lua/autostart.lua`.

## 3. Wallpaper, screenshot, and clipboard

| Component | Role |
| :--- | :--- |
| **awww** | Wallpaper daemon and animated wallpaper transitions |
| **ImageMagick** | Generates wallpaper thumbnails and reads wallpaper pixels for palette extraction |
| **grim** | Captures Wayland screen content |
| **slurp** | Interactive region selection |
| **satty** | Screenshot annotation interface |
| **Tesseract** | OCR engine; the default language set is Indonesian and English (`ind+eng`) |
| **cliphist** | Clipboard history storage |
| **wl-clipboard** | Wayland clipboard read/write and watcher commands |

## 4. Shell, terminal, editor, and TUI

| Component | Role |
| :--- | :--- |
| **Fish** | Interactive shell |
| **Fisher** | Fish plugin manager and plugin setup |
| **Starship** | Shell prompt |
| **Kitty** | Default terminal candidate |
| **Neovim / LazyVim** | Terminal-based editor configuration |
| **Tmux** | Terminal multiplexer; project setup script installs its configured plugins idempotently |
| **Yazi** | Terminal file manager |
| **ouch** | Archive listing, extraction, and compression helper used with Yazi |
| **Btop** | System resource monitor |
| **Cava** | Audio visualizer |
| **Fastfetch** | System information display |

## 5. Audio, network, Bluetooth, and desktop integration

| Component | Role |
| :--- | :--- |
| **PipeWire + pipewire-pulse + WirePlumber** | Audio server, PulseAudio compatibility, and session policy |
| **playerctl** | Reads and controls MPRIS-compatible media players |
| **pwvucontrol** | Audio volume control GUI |
| **NetworkManager + nm-applet** | Network connection management and tray control |
| **BlueZ + Blueman** | Bluetooth stack and graphical controls |
| **Polkit-GNOME** | Graphical privilege authentication agent |
| **GNOME Keyring** | Secret storage integration |
| **Udiskie** | Removable-device automount and tray integration |
| **SDDM + NuroPix** | Display manager and custom login theme |
| **Shiroko** | Included cursor theme and configured global cursor selection |

## 6. Nuroneko Rust utilities

The source is under `packages/nuroneko-desktop/`. The installer builds release binaries locally when Cargo is available and installs them to `~/.local/bin/`.

| Binary | Responsibility |
| :--- | :--- |
| `wallpaper-theme` | Extracts a palette from the active wallpaper and synchronizes generated Waybar CSS, Mako colors, a palette JSON file, and Cava gradient settings |
| `sysinfo` | Reads CPU usage from `/proc/stat`, memory from `/proc/meminfo`, and CPU temperature from supported `/sys` sensor paths; emits JSON for Waybar |
| `media-title` | Watches MPRIS metadata through `playerctl` and emits the current media title/artist for Waybar |

The bundled Rust crate declares no third-party crate dependencies. It requires Rust/Cargo `1.82` or newer as declared in `Cargo.toml`.

## 7. Display manager and system files

The system integration stage installs the NuroPix SDDM theme, session entry, global default cursor configuration, and—on non-`systemd` systems—the `nuroneko-hyprland-session` wrapper. These files are installed outside the user configuration directory and therefore require elevated privileges.

## Related guides

- [Dependencies](./dependencies.md)
- [Desktop Usage](./usage.md)
- [Configuration](./configuration.md)
