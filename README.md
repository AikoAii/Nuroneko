<p align="center">
  <img src="assets/previews/logo.svg" width="110%" alt="Nuroneko logo">
</p>

<h1 align="center">Nuroneko</h1>

<p align="center">
  <strong>A modular Hyprland desktop environment for Arch Linux and Artix Linux.</strong><br>
  One integrated Wayland workflow, backed by a modular installer and multi-init support.
</p>

<p align="center">
  <a href="https://github.com/AikoAii/nuroneko/commits"><img src="https://img.shields.io/github/last-commit/AikoAii/nuroneko?style=flat-square" alt="Last commit"></a>
  <a href="https://github.com/AikoAii/nuroneko/stargazers"><img src="https://img.shields.io/github/stars/AikoAii/nuroneko?style=flat-square" alt="GitHub stars"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/AikoAii/nuroneko?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/version-v2.0.0-5e81ac?style=flat-square" alt="Version 2.0.0">
</p>

<p align="center">
  <a href="#overview">Overview</a> ·
  <a href="#features">Features</a> ·
  <a href="#platforms">Platforms</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#documentation">Documentation</a>
</p>

---

## Overview

**Nuroneko** is a modular desktop environment built around **Hyprland 0.57.x**. It brings together the compositor, status bar, launcher, notifications, wallpaper and color synchronization, screenshot/OCR tools, clipboard, shell utilities, and desktop integration.

Rather than maintaining each application as an unrelated dotfile, Nuroneko organizes configuration, runtime scripts, package manifests, and installer modules into one project. Its installer targets Arch Linux and Artix Linux, including `systemd`, `dinit`, `OpenRC`, and `runit` setups.

## Preview

<p align="center">
  <a href="https://youtu.be/w_LmZ3DnkMw?si=jRVfj1dQAXsSO_lg">
    <img src="assets/previews/thumbnail.png" width="100%" alt="Watch the Nuroneko desktop showcase">
  </a>
</p>

<p align="center">
  <img src="assets/previews/desktop.png" width="32%" alt="Desktop">
  <img src="assets/previews/launcher.png" width="32%" alt="Application launcher">
  <img src="assets/previews/wallpaper.png" width="32%" alt="Wallpaper theming">
</p>

## Features

- **Modular Hyprland Lua configuration** — separate modules for input, monitors, layout, appearance, keybindings, rules, environment, and startup.
- **Integrated desktop workflow** — Waybar, Rofi, Mako/SwayNC, Wlogout, clipboard history, screenshots, region OCR, wallpaper selection, and power controls.
- **Dynamic wallpaper theming** — synchronizes generated colors across Waybar, Mako, and Cava.
- **Multi-init installer** — detects the distribution and init system, selects package manifests, deploys configurations, and manages supported services.
- **Rust desktop utilities** — locally built `wallpaper-theme`, `sysinfo`, and `media-title` helpers.
- **Shell and TUI environment** — Fish, Starship, Kitty, Neovim, Tmux, Yazi, Btop, Cava, and Fastfetch.

## Platforms

| Distribution | Init system | Session integration |
| :--- | :--- | :--- |
| Arch Linux | `systemd` | Native `start-hyprland` entry point |
| Artix Linux | `dinit` | `nuroneko-hyprland-session` |
| Artix Linux | `OpenRC` | `nuroneko-hyprland-session` |
| Artix Linux | `runit` | `nuroneko-hyprland-session` |

Other distributions and package managers are not currently supported by the installer.

## Installation

> [!IMPORTANT]
> Run the installer as a **regular user**, not as `root`. It uses `sudo` or `doas` only for tasks that require elevated privileges. Back up important data and review the plan before proceeding.

```bash
git clone --depth 1 https://github.com/AikoAii/nuroneko.git ~/Nuroneko
cd ~/Nuroneko

# Preview planned actions first
./install.sh --dry-run

# Start the interactive installer
./install.sh
```

The installer offers full setup, configurations and assets only, or a custom selection of installation stages. See the [Installation Guide](./docs/installation.md) for prerequisites, options, backups, and post-install steps.

## Documentation

| Guide | Contents |
| :--- | :--- |
| [Documentation Index](./docs/README.md) | All guides and where to start |
| [Installation](./docs/installation.md) | Requirements, setup modes, installer flags, backup behavior |
| [Configuration](./docs/configuration.md) | Change Hyprland, monitor, input, theme, application, and Waybar settings |
| [Desktop Usage](./docs/usage.md) | Keybindings and common desktop workflows |
| [Components](./docs/components.md) | Desktop components and bundled Rust utilities |
| [Dependencies](./docs/dependencies.md) | Package groups, AUR packages, and init-specific dependencies |
| [Troubleshooting](./docs/troubleshooting.md) | Common problems, diagnostics, and fixes |
| [Maintenance](./docs/maintenance.md) | Update, backup, development mode, and removal notes |
| [Architecture](./docs/architecture.md) | Repository layout and installer design |
| [FAQ](./docs/faq.md) | Common installation and customization questions |
| [Contributing](./docs/contributing.md) | Development checks and contribution guidelines |

For a quick in-session shortcut reference, press **`SUPER + /`**.

## Project Structure

```text
Nuroneko/
├── install.sh       # Main installer
├── config/          # User application configurations
├── local/           # Runtime scripts and shared shell library
├── packages/        # Package manifests and Rust utility source
├── scripts/         # Installer modules, init adapters, and helpers
├── system/          # SDDM theme, session files, and system integration
├── assets/          # Wallpapers and cursor themes
└── docs/            # Project documentation
```

## Contributing

Issues, bug reports, documentation improvements, and pull requests are welcome. Please keep changes modular, avoid machine-specific paths, and preserve compatibility with the supported init systems. See the [Contributing Guide](./docs/contributing.md).

## Support

<p align="left">
  <a href="https://trakteer.id/aikoaii" target="_blank">
    <img src="https://cdn.trakteer.id/images/embed/trbtn-red-1.png" height="40" alt="Trakteer"/>
  </a>

  <a href="https://ko-fi.com/aikoai" target="_blank">
    <img src="https://ko-fi.com/img/githubbutton_sm.svg" height="40" alt="Ko-fi"/>
  </a>
</p>

## License

Nuroneko is licensed under the [MIT License](./LICENSE).
