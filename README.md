# Nuroneko V2

Modular Hyprland (`0.57.x` Lua) desktop environment and multi-init installation framework for Arch Linux and Artix Linux.

## Supported Platforms

| Distribution | Init System | Session |
| :--- | :--- | :--- |
| Arch Linux | `systemd` | Native `start-hyprland` |
| Artix Linux | `dinit` | `nuroneko-hyprland-session` (D-Bus wrapper) |
| Artix Linux | `OpenRC` | `nuroneko-hyprland-session` (D-Bus wrapper) |
| Artix Linux | `runit` | `nuroneko-hyprland-session` (D-Bus wrapper) |

## Features

- **Hyprland Lua configuration**: Modular `config/hypr/lua/` setup with Waybar, Rofi, Mako/SwayNC, Hypridle, Hyprlock, and Wlogout.
- **Multi-init service & package separation**: `packages/` separates common, non-systemd, and init-specific service wrappers (`dinit`, `openrc`, `runit`, `systemd`).
- **Rust desktop utilities**: Dependency-free tools in `packages/nuroneko-desktop/` (`wallpaper-theme`, `sysinfo`, `media-title`) built from source during installation.
- **Shell & TUI**: Fish, Starship, Neovim (LazyVim), Tmux (with idempotent plugin setup), Yazi, Btop, Cava, and Fastfetch.
- **Display manager & theming**: NuroPix SDDM theme, `Shiroko` default cursor, and `7.png` default wallpaper (preserving existing user selections on reinstall).

## Requirements

- Arch Linux or Artix Linux with `pacman`
- `sudo` or `doas` (do not run `./install.sh` as `root`)
- Base tools: `bash`, `git`, `rust` (`cargo` for building `packages/nuroneko-desktop/`)
- Optional AUR helper: `paru` or `yay` (falls back to non-root `makepkg -si`)

## Installation

```bash
git clone https://github.com/AikoAii/Nuroneko.git
cd Nuroneko
./install.sh
```

Options:

```bash
./install.sh --dry-run          # Simulate without modifying the system
./install.sh --symlink          # Symlink configs/assets instead of copying
./install.sh --non-interactive  # Run full setup without prompts
./install.sh doctor             # Run system and service diagnostics
```

Existing targets in `~/.config/` and `~/.local/` are backed up to `~/.local/share/nuroneko/backups/<timestamp>/` before deployment.

## Troubleshooting

- Run `./install.sh doctor` to check required commands, broken symlinks, and service status.
- **No audio or brightness control**: Ensure `pipewire`, `pipewire-pulse`, `wireplumber`, and `brightnessctl` are installed and your user is in the `video` group if needed.
- **D-Bus errors on Artix**: Verify `/usr/local/bin/nuroneko-hyprland-session` is executable and `dbus` is enabled for your init system.

## Known Limitations

- `Arch (systemd)`, `Artix (OpenRC)`, and `Artix (runit)` adapters are syntax-validated and mock-tested; full end-to-end VM testing is still pending.
- `packages/nuroneko-desktop/` requires `rust` (`cargo` >= 1.82) to compile `wallpaper-theme`, `sysinfo`, and `media-title`.

## Contributing

Contributions are welcome. Keep changes modular, avoid hardcoded user/hardware paths, and test with `shellcheck`, `bash -n`, `luac -p`, and `./install.sh --dry-run`.

## License

MIT License. See [LICENSE](./LICENSE).
