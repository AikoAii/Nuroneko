# Architecture and Repository Layout

Nuroneko separates user configuration, runtime tools, package definitions, installation logic, and system-wide integration. This keeps the desktop environment understandable and allows the installer to select platform-specific behavior without duplicating the entire configuration.

## 1. High-level design

```text
                 +----------------------+
                 |      install.sh      |
                 |  entry point / CLI   |
                 +----------+-----------+
                            |
             +--------------+---------------+
             |              |               |
       Distribution     Init system    Preflight checks
         detection       detection       and selection
             |              |               |
             +--------------+---------------+
                            |
       +--------------------+--------------------+
       |                    |                    |
   Packages             User files          System setup
   manifests            and assets          and services
       |                    |                    |
       +--------------------+--------------------+
                            |
                  Validation / summary
```

The package stage combines common manifests with the matching distribution and init-specific manifests. The deployment stages copy or link user configuration, compile the Rust helpers, deploy assets, apply system integration, and enable services as selected by the user.

## 2. Repository layout

```text
Nuroneko/
├── install.sh
├── config/
│   ├── hypr/
│   │   ├── hyprland.lua
│   │   └── lua/
│   ├── waybar/
│   ├── rofi/
│   ├── mako/
│   ├── swaync/
│   ├── fish/
│   ├── kitty/
│   ├── nvim/
│   ├── tmux/
│   └── ...
├── local/
│   ├── bin/
│   └── lib/nuroneko/
├── packages/
│   ├── init/
│   └── nuroneko-desktop/
├── scripts/
│   ├── install/
│   ├── init/
│   ├── helpers/
│   ├── system.sh
│   └── tmux.sh
├── system/
├── assets/
└── docs/
```

### Directory responsibilities

| Path | Responsibility |
| :--- | :--- |
| `config/` | Application configuration deployed under the user's XDG config directory |
| `local/bin/` | Runtime commands and helper scripts deployed to `~/.local/bin/` through an explicit allowlist |
| `local/lib/nuroneko/` | Shared shell functions used by runtime scripts |
| `packages/` | Official/AUR package lists, init-specific package manifests, and the Rust utility crate |
| `scripts/install/` | Installer stages for checks, package installation, backup, deployment, build, validation, and diagnostics |
| `scripts/init/` | Init detection, service-name mapping, and adapters for supported init systems |
| `scripts/helpers/` | Shared helper commands used by system integration |
| `system/` | SDDM theme, session entry, cursor defaults, and non-`systemd` session wrapper sources |
| `assets/` | Wallpaper and cursor source assets |
| `docs/` | User and contributor documentation |

## 3. Installer flow

`install.sh` is the entry point. It sources the installer and init modules, then:

1. Checks that it is running on Linux as a non-root user and that required commands exist.
2. Detects the distribution and active init system.
3. Runs the interactive stage selector, or selects all stages when `--non-interactive` is used.
4. Installs packages from the relevant manifests when requested.
5. Backs up matching user targets and deploys configuration when requested.
6. Builds Rust utilities and installs configured Tmux plugins as part of the configuration stage.
7. Deploys cursor and wallpaper assets when requested.
8. Applies SDDM, cursor, and session integration when requested.
9. Enables supported system services when requested.
10. Validates the deployment and prints a summary.

If an error triggers the installer's error handler, it attempts to roll back the user targets saved by the backup stage. This is not a complete rollback of packages or all system-level changes.

## 4. Init adapters

The service adapter layer exposes common operations while keeping init-specific commands in separate files. `scripts/init/detect.sh` identifies the active init system; `scripts/init/common.sh` maps logical services such as D-Bus, Elogind, NetworkManager, Bluetooth, and SDDM to the corresponding service names.

The installer then loads the matching adapter from `scripts/init/` to check, enable, or inspect services. This prevents the user-facing installation stages from embedding one init system's commands everywhere.

## 5. User-level deployment

- `config/*` is deployed beneath `${XDG_CONFIG_HOME:-$HOME/.config}/`.
- Selected scripts from `local/bin/` are deployed to `~/.local/bin/`.
- The shared shell library is deployed to `~/.local/lib/nuroneko/`.
- Rust release binaries are built from `packages/nuroneko-desktop/` and installed to `~/.local/bin/`.
- Cursor and wallpaper assets are deployed under `${XDG_DATA_HOME:-$HOME/.local/share}/`.

## 6. System-level deployment

The system stage is implemented in `scripts/system.sh`. It installs the SDDM configuration and NuroPix theme, global cursor selection and cursor assets, and the Wayland session entry. On non-`systemd` systems, the session entry is redirected to the `nuroneko-hyprland-session` wrapper.

These paths require elevated privileges and are separate from the user's `~/.config` files.

## 7. Runtime integration

The Hyprland Lua entry point loads dedicated modules for environment variables, monitors, input, layout, window rules, appearance, keybindings, miscellaneous behavior, and session autostart. External helper scripts provide workflows such as screenshots, OCR, wallpapers, clipboard actions, and power controls.

The Rust helpers are intentionally small and focused:

- `wallpaper-theme` generates coordinated colors from the selected wallpaper.
- `sysinfo` reads Linux system metrics and emits Waybar-compatible JSON.
- `media-title` streams MPRIS metadata from `playerctl` to Waybar.

## Related guides

- [Configuration](./configuration.md)
- [Components](./components.md)
- [Installation](./installation.md)
