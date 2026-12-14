# Nuroneko Documentation

This directory contains practical guides for installing, using, configuring, and maintaining Nuroneko.

## Start here

| Your goal | Read |
| :--- | :--- |
| Install Nuroneko for the first time | [Installation Guide](./installation.md) |
| Understand what is installed | [Components](./components.md) and [Dependencies](./dependencies.md) |
| Change appearance, monitor, input, apps, or keybindings | [Configuration Guide](./configuration.md) |
| Learn desktop shortcuts and utilities | [Desktop Usage](./usage.md) |
| Fix an installation or runtime problem | [Troubleshooting](./troubleshooting.md) |
| Update, back up, or remove parts of Nuroneko | [Maintenance](./maintenance.md) |
| Understand the project internals | [Architecture](./architecture.md) |
| Find quick answers | [FAQ](./faq.md) |
| Contribute changes | [Contributing](./contributing.md) |

## Documentation principles

- Commands are intended to be run as the logged-in user unless explicitly stated otherwise.
- The installer must **not** be launched as `root`; it invokes `sudo` or `doas` when elevation is needed.
- Package manifests under [`../packages/`](../packages/) are the source of truth for the package set. The guides summarize them but do not replace them.
- Nuroneko targets Hyprland `0.57.x`. Configuration APIs can change between Hyprland releases, so check the installed version before applying unrelated configuration examples.

For a quick shortcut list inside the desktop session, press `SUPER + /`.
