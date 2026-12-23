# Nuroneko Installer — Overview

Nuroneko Installer is a modular interactive installer for the Nuroneko Hyprland desktop environment.

## Supported Platforms

- Arch Linux (`systemd`)
- Artix Linux (`dinit`, `OpenRC`, `runit`)

## Requirements

- Run as a **regular (non-root)** user with `sudo` or `doas`.
- Works in minimal `80x24` Linux TTY environments.
- Uses `gum` for interactive TUI when installed, with a pure-Bash CLI fallback (`NURONEKO_NO_GUM=1`).

## Ten-Step Flow

1. Welcome Screen
2. System Detection (read-only)
3. Installation Profile Selection
4. Profile Configuration (Custom only)
5. Package Resolution
6. Installation Review
7. Confirmation
8. Installation Progress
9. Final Verification
10. Completion (manual reboot reminder)
