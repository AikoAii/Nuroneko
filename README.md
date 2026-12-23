<p align="center">
  <img src="assets/previews/logo.svg" width="100%" alt="Nuroneko logo">
</p>

<h1 align="center">Nuroneko</h1>

<p align="center">
  <strong>A modular Hyprland desktop environment for Arch Linux and Artix Linux.</strong><br>
  Desktop configuration, Rust utilities, and a multi-init installer project.
</p>

<p align="center">
  <a href="https://github.com/AikoAii/Nuroneko/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/AikoAii/Nuroneko/ci.yml?branch=main&style=flat-square&label=CI" alt="CI status"></a>
  <a href="https://github.com/AikoAii/Nuroneko/commits/main"><img src="https://img.shields.io/github/last-commit/AikoAii/Nuroneko/main?style=flat-square" alt="Last commit"></a>
  <a href="https://github.com/AikoAii/Nuroneko/stargazers"><img src="https://img.shields.io/github/stars/AikoAii/Nuroneko?style=flat-square" alt="GitHub stars"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/AikoAii/Nuroneko?style=flat-square" alt="License"></a>
</p>

<p align="center">
  <a href="#overview">Overview</a> ·
  <a href="#features">Features</a> ·
  <a href="#platforms">Platforms</a> ·
  <a href="#installer-v2-status">Installer v2</a> ·
  <a href="#development-and-testing">Development & Testing</a> ·
  <a href="#documentation">Documentation</a>
</p>

---

## Overview

**Nuroneko** is a modular desktop environment built around **Hyprland**. It brings together compositor configuration, desktop utilities, application setup, package manifests, and supporting Rust tools in one repository.

The project also contains a modular installer targeting Arch Linux and Artix Linux. Its design supports four init systems: `systemd`, `dinit`, `OpenRC`, and `runit`.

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

- **Modular Hyprland configuration** — organized Lua configuration for input, monitors, layout, appearance, keybindings, rules, environment, and startup.
- **Integrated Wayland workflow** — Waybar, Rofi, Mako, Wlogout, clipboard history, screenshots, OCR, wallpaper tools, and power controls.
- **Dynamic wallpaper theming** — synchronizes generated colors across supported desktop components.
- **Multi-init support** — shared service adapters for systemd, dinit, OpenRC, and runit.
- **Rust desktop utilities** — `wallpaper-theme`, `sysinfo`, and `media-title`.
- **Developer-friendly shell environment** — Fish, Starship, Kitty, Neovim, Tmux, Yazi, and other command-line tools.

## Platforms

| Distribution | Init system | Status |
| :--- | :--- | :--- |
| Arch Linux | `systemd` | Target platform; live VM validation pending |
| Artix Linux | `dinit` | Target platform; live VM validation pending |
| Artix Linux | `OpenRC` | Target platform; live VM validation pending |
| Artix Linux | `runit` | Target platform; live VM validation pending |

Other distributions and package managers are not currently supported by the installer.

## Installer v2 status

The repository contains the implementation modules and automated tests for the Installer v2 roadmap (`PLAN-00` through `PLAN-11`). The design uses one shared installation pipeline with four profiles:

- **Minimal Desktop**
- **Recommended Desktop**
- **Full Workstation**
- **Custom Setup**

The planned workflow includes read-only system detection, profile selection, package resolution, an installation review and confirmation step, execution with a persistent journal, final verification, and a manual reboot reminder.

### Current validation status

- Automated installer tests and repository CI checks are implemented.
- The Gum UI layer includes a basic Bash fallback for terminals without Gum.
- Live end-to-end installation tests on Arch and the four supported init configurations have **not** been completed.
- A manual interactive TTY walkthrough and remaining owner decisions are still tracked in the [release-readiness matrix](./docs/installer/release-readiness.md).

**Important:** the top-level `install.sh` currently retains the existing installer flow. The new Gum UI module can be smoke-tested independently as described below; that preview is not an end-to-end Installer v2 run. Do not use a production machine to validate the installer.

## Development and testing

Run these commands from the repository root.

### Check Gum availability

```bash
command -v gum
gum --version
```

Gum is optional for the UI layer. When it is unavailable, the interface falls back to a basic Bash prompt.

### Preview the UI without installing anything

Run this from an interactive terminal:

```bash
bash -c '
  source scripts/install/ui.sh
  ui_init
  ui_welcome_menu
'
```

This opens only the welcome menu. It does **not** invoke package installation, deploy configuration files, enable services, or modify the system.

To force the basic CLI fallback:

```bash
NURONEKO_NO_GUM=1 bash -c '
  source scripts/install/ui.sh
  ui_init
  ui_welcome_menu
'
```

### Run installer automated tests

```bash
for test in scripts/tests/test-plan*.sh; do
  bash "$test"
done
```

The tests cover system detection, UI wrappers and CLI fallback, offline documentation, profiles, catalog validation, package resolution, deployment safeguards, execution recovery, and final verification.

The CI workflow also runs shell syntax checks, ShellCheck, Lua and JSON validation, package-manifest checks, init-adapter checks, and Rust checks.

## Documentation

| Guide | Contents |
| :--- | :--- |
| [Documentation Index](./docs/README.md) | Existing desktop and project documentation |
| [Installer Overview](./docs/installer/overview.md) | Installer targets, requirements, and planned workflow |
| [Installer Architecture](./docs/installer/architecture.md) | Module boundaries, state machine, and data contracts |
| [Installation Profiles](./docs/installer/profiles.md) | Minimal, Recommended, Full, and Custom profiles |
| [Package Catalog](./docs/installer/packages.md) | Package metadata and catalog notes |
| [Recovery](./docs/installer/recovery.md) | Journal and interrupted-install recovery |
| [Safety](./docs/installer/safety.md) | Privilege boundaries and installation safeguards |
| [Release Readiness](./docs/installer/release-readiness.md) | Automated and live-test status |
| [Configuration](./docs/configuration.md) | Hyprland, monitor, input, theme, application, and Waybar settings |
| [Desktop Usage](./docs/usage.md) | Keybindings and common desktop workflows |
| [Components](./docs/components.md) | Desktop components and bundled Rust utilities |
| [Dependencies](./docs/dependencies.md) | Package groups and dependencies |
| [Troubleshooting](./docs/troubleshooting.md) | Common problems and diagnostics |
| [Contributing](./docs/contributing.md) | Development checks and contribution guidelines |

For a quick in-session shortcut reference, press **`SUPER + /`**.

## Project structure

```text
Nuroneko/
├── install.sh                 # Existing installer entry point
├── config/                    # User application configurations
├── local/                     # Runtime scripts and shared shell library
├── packages/                  # Package manifests, catalog, and Rust tools
├── scripts/
│   ├── init/                  # systemd, dinit, OpenRC, and runit adapters
│   ├── install/               # Installer modules, resolver, UI, and verifier
│   └── tests/                 # Installer automated tests
├── system/                    # SDDM theme, session files, and system integration
├── assets/                    # Wallpapers and visual assets
└── docs/                      # Project and installer documentation
```

## Contributing

Issues, bug reports, documentation improvements, and pull requests are welcome. Keep changes modular, avoid machine-specific paths, and preserve compatibility with the supported init systems. See the [Contributing Guide](./docs/contributing.md).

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
