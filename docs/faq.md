# Frequently Asked Questions

## Is Nuroneko a Linux distribution?

No. Nuroneko is a Hyprland desktop configuration and installation framework. It is installed on top of an existing Arch Linux or Artix Linux system.

## Which distributions are supported?

The installer targets Arch Linux with `systemd` and Artix Linux with `dinit`, `OpenRC`, or `runit`. Other distributions and package managers are not currently supported.

## Do I need to install every application manually?

No. The package stage reads the project's package manifests and installs the selected package set. You can inspect the manifests before starting the installer. See [Dependencies](./dependencies.md).

## Can I run the installer with sudo?

No. Run `./install.sh` as your regular user. The installer refuses to run as `root` and uses `sudo` or `doas` internally when elevated privileges are required.

## Does the installer replace my existing dotfiles?

The configuration stage backs up matching user targets before deploying Nuroneko's files. However, not every system file, package, service, or asset is included in that backup. Make your own backup before a major installation. See [Installation](./installation.md#7-backup-and-rollback-behavior).

## Can I use SwayNC instead of Mako?

Yes. SwayNC is included as an alternative notification backend. Select it in `config/hypr/lua/autostart.lua` by changing `NOTIFY_DAEMON` to `swaync`.

## Can I choose a different terminal, browser, or file manager?

Yes. Application commands are resolved automatically from installed candidates. You can force a preferred command in the `OVERRIDES` table in `config/hypr/lua/variables.lua`. See [Configuration](./configuration.md#7-select-preferred-applications).

## Why does Nuroneko include Rust tools?

The project includes three small helpers for wallpaper palette synchronization, system metrics, and MPRIS media metadata. The installer builds them locally from source. The crate requires Rust/Cargo `1.82` or newer.

## Is there an automatic uninstaller?

Not currently. There is no dedicated `uninstall.sh`. Review the backup records, user deployment paths, system integration paths, services, and package manifests before removing anything. See [Maintenance](./maintenance.md#7-removing-nuroneko).

## Where can I find the keyboard shortcuts?

Press `SUPER + /` inside the Hyprland session. The underlying bindings are defined in `config/hypr/lua/keybindings.lua`.

## Where should I report a problem?

Open a GitHub issue with the distribution, init system, Hyprland version, relevant error output, and steps to reproduce. Run `./install.sh doctor` first for installation or service problems. Redact personal or sensitive information from logs.
