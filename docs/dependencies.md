# Dependencies and Packages

The package manifests in `packages/` are the authoritative list used by the installer. This guide groups the dependencies by purpose; package names can change as the project evolves, so check the manifests before a fresh installation or package audit.

## 1. Installer requirements

The installer expects:

- Arch Linux or Artix Linux.
- `pacman` as the package manager.
- A regular user account; do not execute `install.sh` as `root`.
- Either `sudo` or `doas` for privileged operations.
- `bash`, `git`, and standard commands such as `grep`, `sed`, `find`, `readlink`, `install`, `cp`, `mv`, `ln`, and `pacman`.
- Network access for cloning repositories and downloading packages.

## 2. Main official-repository package groups

The current `packages/common-repo.txt` manifest includes these groups:

| Group | Representative packages |
| :--- | :--- |
| Core and script dependencies | `bash`, `coreutils`, `findutils`, `gawk`, `grep`, `jq`, `util-linux`, `iproute2`, `iw`, `pacman-contrib`, `rust` |
| Hyprland and Wayland | `hyprland`, `hyprlock`, `hypridle`, `hyprpicker`, `waybar`, `rofi`, `mako`, `swaync`, `awww`, `grim`, `slurp`, `satty`, `wl-clipboard`, `cliphist`, XDG portal packages |
| Audio and hardware controls | `pipewire`, `pipewire-pulse`, `wireplumber`, `libpulse`, `playerctl`, `brightnessctl` |
| Desktop integration | `polkit`, `polkit-gnome`, `gnome-keyring`, `libnotify`, `udiskie`, `networkmanager`, `network-manager-applet`, `bluez`, `bluez-utils`, `blueman`, `sddm` |
| Shell and terminal | `kitty`, `fish`, `starship`, `zoxide`, `fzf`, `fd`, `bat`, `eza`, `ripgrep`, `neovim`, `git`, `tmux`, `yazi`, `ouch`, `btop`, `cava`, `fastfetch` |
| OCR and image processing | `imagemagick`, `tesseract`, `tesseract-data-eng`, `tesseract-data-ind` |
| Fonts and icons | Papirus icons, JetBrains Mono Nerd Font, Nerd Font Symbols, Noto Fonts, Noto Emoji |
| Additional desktop utilities | `nemo`, `file-roller`, `qalculate-qt`, `mpv`, `imv`, `gping`, `curlie`, `ffmpeg` |

The table is a summary, not a substitute for the full manifest. Some packages in the manifest are supporting utilities rather than mandatory components of the compositor session.

## 3. AUR packages

`packages/common-aur.txt` currently lists:

- `wlogout`
- `pwvucontrol`
- `hyprshade`
- `ripdrag`
- `pokemon-colorscripts-git`
- `zen-browser-bin`

The installer prefers `paru`, then `yay`, then a direct `makepkg -si` fallback. AUR package availability and build requirements are outside the official repository guarantees. Inspect build files before installation.

## 4. Non-systemd common packages

`packages/nonsystemd-common.txt` adds the shared Artix/non-`systemd` packages:

- `dbus`
- `elogind`

## 5. Init-specific service packages

The installer selects the matching manifest under `packages/init/`:

| Init system | Current service packages |
| :--- | :--- |
| `systemd` | No extra init package list; systemd is part of the Arch base system |
| `dinit` | `dbus-dinit`, `elogind-dinit`, `networkmanager-dinit`, `bluez-dinit`, `sddm-dinit` |
| `OpenRC` | `dbus-openrc`, `elogind-openrc`, `networkmanager-openrc`, `bluez-openrc`, `sddm-openrc` |
| `runit` | `dbus-runit`, `elogind-runit`, `networkmanager-runit`, `bluez-runit`, `sddm-runit` |

Service names and package availability can differ by distribution and repository mirror. The installer uses an init adapter to resolve and enable the expected services.

## 6. Rust toolchain

The desktop helper crate declares:

```toml
[package]
rust-version = "1.82"
```

The package stage includes the `rust` package. During the configuration stage, the installer runs a release build and copies `wallpaper-theme`, `sysinfo`, and `media-title` into `~/.local/bin/`.

If Cargo is unavailable, the build stage warns and skips the helper binaries. Install a compatible Rust toolchain and rerun the configuration stage.

## 7. Optional or hardware-dependent behavior

Some functions need additional hardware or session support:

- Brightness control requires a supported backlight device and user permissions.
- CPU temperature reporting requires readable CPU sensor data under `/sys`; otherwise `sysinfo temp` reports `N/A`.
- Media information requires a player exposing MPRIS metadata and `playerctl`.
- OCR requires Tesseract plus the language data selected in `TESSERACT_LANG` (default `ind+eng`).
- Screen sharing and some desktop integrations rely on the appropriate XDG portal backend.

## 8. Package manifest reference

- [Common official packages](../packages/common-repo.txt)
- [Common AUR packages](../packages/common-aur.txt)
- [Non-systemd common packages](../packages/nonsystemd-common.txt)
- [Arch-specific packages](../packages/arch-repo.txt)
- [Artix-specific packages](../packages/artix-repo.txt)
- [systemd packages](../packages/init/systemd.txt)
- [dinit packages](../packages/init/dinit.txt)
- [OpenRC packages](../packages/init/openrc.txt)
- [runit packages](../packages/init/runit.txt)

## Related guides

- [Installation](./installation.md)
- [Components](./components.md)
- [Troubleshooting](./troubleshooting.md)
