# Installation Guide

This guide covers prerequisites, installation modes, what the installer changes, and the first login.

## 1. Supported systems

Nuroneko's installer targets:

| Distribution | Init system | Service manager |
| :--- | :--- | :--- |
| Arch Linux | `systemd` | `systemctl` |
| Artix Linux | `dinit` | `dinitctl` |
| Artix Linux | `OpenRC` | `rc-service` / `rc-update` |
| Artix Linux | `runit` | `sv` and the runit service directory |

Other distributions, package managers, and init systems are not currently supported by the installer.

## 2. Requirements

Before starting, make sure the system has:

- An installed Arch Linux or Artix Linux base system using `pacman`.
- A regular user account with permission to run `sudo` or `doas`.
- `bash`, `git`, and standard system utilities (`grep`, `sed`, `find`, `readlink`, `install`, and related core tools).
- A working network connection for cloning the repository and retrieving packages.
- Enough free disk space for the desktop packages, assets, and Rust build output.

The installer checks for its core commands and refuses to run as `root`. The package stage installs the packages listed in the project manifests, including Rust for the bundled utilities. The Rust crate specifies `rust-version = "1.82"`.

### AUR support

The current AUR manifest is `packages/common-aur.txt`. The installer uses the first available option:

1. `paru`, when installed.
2. `yay`, when `paru` is unavailable.
3. A direct `makepkg -si` fallback when neither helper is installed.

Review AUR package build files and sources according to your own security requirements. AUR packages are community-maintained and are not official Arch repository packages.

## 3. Get the source

Clone the repository into a directory outside `~/.config` so that the repository itself does not conflict with deployed application configurations:

```bash
git clone https://github.com/AikoAii/nuroneko.git ~/Nuroneko
cd ~/Nuroneko
```

## 4. Preview before installation

Run the simulation mode first:

```bash
./install.sh --dry-run
```

This sets the installer's dry-run mode. It prints simulated operations instead of applying them. The interactive selection menu is still available unless you also choose non-interactive mode.

Review the package manifests before selecting the full setup:

- [`packages/common-repo.txt`](../packages/common-repo.txt)
- [`packages/common-aur.txt`](../packages/common-aur.txt)
- [`packages/nonsystemd-common.txt`](../packages/nonsystemd-common.txt)
- [`packages/init/`](../packages/init/)

## 5. Run the installer

```bash
./install.sh
```

The installer detects the distribution and init system, then presents these choices:

| Option | Stages |
| :--- | :--- |
| **Full Setup** | Packages, user configurations, assets, system integration, and services |
| **Configs & Assets Only** | User configurations and assets; the configuration stage also attempts to build the Rust helpers and install Tmux plugins |
| **Custom** | Choose package, configuration, asset, system, and service stages individually |
| **Exit** | Cancel without proceeding |

### Command-line options

```bash
./install.sh --dry-run          # Simulate actions without applying changes
./install.sh --symlink          # Deploy configuration and assets as symlinks
./install.sh --non-interactive  # Run all setup stages without prompts
./install.sh doctor             # Run environment and deployment diagnostics
./install.sh --help             # Show usage
```

`--non-interactive` enables all installation stages. Use it only after you have reviewed the package manifests and installation plan.

## 6. What gets changed

The installer uses the repository's configuration and package manifests to deploy the desktop environment.

### User-level files

- `config/*` is deployed under `${XDG_CONFIG_HOME:-$HOME/.config}/`.
- An allowlist of scripts from `local/bin/` is deployed to `~/.local/bin/`.
- The shared shell library is deployed to `~/.local/lib/nuroneko/`.
- Cursor themes are deployed to `${XDG_DATA_HOME:-$HOME/.local/share}/icons/`.
- Wallpapers are deployed to `${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers/`.
- The Rust utilities are built from source and installed to `~/.local/bin/` when Cargo is available.

### System-level integration

When the system integration stage is selected, `scripts/system.sh` installs or updates:

- `/etc/sddm.conf.d/nuroneko.conf`
- `/usr/share/sddm/themes/NuroPix/`
- `/usr/share/icons/default/index.theme` and the `Shiroko` cursor directory
- `/usr/share/wayland-sessions/hyprland.desktop`
- `/usr/local/bin/nuroneko-hyprland-session` on non-`systemd` systems

The system stage may replace the existing `NuroPix` theme directory. Review the script and make a system-level backup when these paths contain custom changes.

## 7. Backup and rollback behavior

Before deploying user configuration targets, the installer moves matching existing targets from the configuration directory, `~/.local/bin/`, and `~/.local/lib/nuroneko/` into a timestamped backup directory:

```text
${XDG_DATA_HOME:-$HOME/.local/share}/nuroneko/backups/<timestamp>/
```

A `RESTORE_PATHS.txt` file records the original locations. If the installer encounters an error after creating the backup, it attempts to restore those user-level targets.

> [!NOTE]
> This backup mechanism does not mean every system file, package, service, cursor, or wallpaper is fully snapshotted. Back up important personal and system configuration before a major installation.

## 8. After installation

1. Read the installation summary and address any warnings.
2. Log out or reboot when system-level session or display-manager changes were applied.
3. At SDDM, choose the **Hyprland** session.
4. Once the desktop appears, press `SUPER + /` to open the keybinding reference.
5. Run diagnostics if something is missing:

   ```bash
   cd ~/Nuroneko
   ./install.sh doctor
   ```

## 9. Installation modes for development

Use symlink mode when actively editing the repository and wanting deployed configuration files to reflect changes in the checkout:

```bash
./install.sh --symlink
```

Keep the repository in a stable location when using symlinks. Moving or deleting the checkout can break deployed links. See [Maintenance](./maintenance.md) for update and recovery notes.

## Next steps

- [Configure the desktop](./configuration.md)
- [Learn the shortcuts and utilities](./usage.md)
- [Review dependencies](./dependencies.md)
- [Troubleshoot installation issues](./troubleshooting.md)
