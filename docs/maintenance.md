# Maintenance and Recovery

This guide covers updating Nuroneko, using development symlinks, preserving local changes, and understanding how to recover or remove deployed files.

## 1. Before changing or updating

Before a major update:

1. Back up personal files and custom desktop configuration.
2. Review the repository changes and package manifests.
3. Run the installer in dry-run mode.
4. Keep a copy of any files that you changed locally.

The installer's automatic backup is useful, but it is not a complete system snapshot. It does not back up every package, service, system-level file, cursor, or wallpaper.

## 2. Update the repository

From the directory where you cloned Nuroneko:

```bash
cd ~/Nuroneko
git status --short
git pull --ff-only
./install.sh --dry-run
```

Review the changes and run the installer again:

```bash
./install.sh
```

Choose the installation stages you need. A full setup refreshes packages, configurations, assets, system integration, and services. If you only need updated user configuration, choose the relevant custom stages after reviewing the current installer behavior.

If you have modified files in your checkout, commit them or save a separate copy before pulling. Do not assume local edits will merge automatically.

## 3. Understand deployment modes

### Copy mode

The default deployment mode copies configuration and runtime files into the XDG user directories. During the configuration stage, matching user targets are backed up before the new files are deployed.

### Symlink mode

```bash
./install.sh --symlink
```

Symlink mode links deployed configuration and assets to the repository checkout. This is useful when developing or testing Nuroneko changes, but the checkout must stay in the same location. Moving or deleting it can break the deployed links.

## 4. Find installer backups

Backups are stored at:

```text
${XDG_DATA_HOME:-$HOME/.local/share}/nuroneko/backups/<timestamp>/
```

Each backup may contain `RESTORE_PATHS.txt`, which records the original target paths. Inspect the file before restoring anything:

```bash
find "${XDG_DATA_HOME:-$HOME/.local/share}/nuroneko/backups" -maxdepth 2 -type f -name RESTORE_PATHS.txt -print
```

Restore only the files you actually need. If the installer rolled back automatically after an error, verify that the restored configuration is the version you expect before running the installer again.

## 5. Asset behavior

The asset stage deploys cursor themes to `${XDG_DATA_HOME:-$HOME/.local/share}/icons/` and wallpapers to `${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers/`.

In copy mode, existing cursor and wallpaper destinations are skipped rather than overwritten. The `current` wallpaper symlink is preserved when it already exists. In symlink mode, asset destinations link to the repository.

## 6. System integration locations

The optional system stage writes files outside the user's home directory:

| Destination | Purpose |
| :--- | :--- |
| `/etc/sddm.conf.d/nuroneko.conf` | Nuroneko SDDM configuration |
| `/usr/share/sddm/themes/NuroPix/` | NuroPix SDDM theme |
| `/usr/share/icons/default/index.theme` | Global default cursor selection |
| `/usr/share/icons/Shiroko/` | Shiroko cursor theme |
| `/usr/share/wayland-sessions/hyprland.desktop` | Hyprland login session entry |
| `/usr/local/bin/nuroneko-hyprland-session` | Non-`systemd` session wrapper |

The system stage may remove and replace the existing `/usr/share/sddm/themes/NuroPix` directory before copying the project version. Back up local theme modifications before running that stage.

## 7. Removing Nuroneko

There is currently no dedicated `uninstall.sh` command. Avoid deleting broad directories such as `~/.config`, `~/.local`, `/usr/share/icons`, or `/usr/share/sddm/themes` because they may contain files belonging to other applications.

For a careful manual removal:

1. Inspect `RESTORE_PATHS.txt` in the backup directory and restore previous user configurations where appropriate.
2. Inspect the exact user-level files deployed by Nuroneko before removing them from `~/.config/`, `~/.local/bin/`, and `~/.local/lib/nuroneko/`.
3. Inspect the system integration paths listed above and remove only files that belong to Nuroneko and that you no longer need.
4. Disable Nuroneko-related services through the service manager for your init system, taking care not to disable shared services needed by other applications.
5. Review the package manifests and remove packages individually only when you know they are not used by another application.
6. Remove wallpapers, cursor themes, or symlinks only after checking whether you still use them.

Because the installer can update system-wide files and enable services, a generic recursive cleanup command would be unsafe. Verify every target before deleting it.

## 8. Maintenance checklist

- [ ] Keep a separate copy of personal configuration changes.
- [ ] Review `git status` before pulling updates.
- [ ] Read package manifest changes.
- [ ] Run `./install.sh --dry-run` before a major deployment.
- [ ] Run `./install.sh doctor` after installation.
- [ ] Verify SDDM, session startup, audio, network, and notifications after system-level changes.

## Related guides

- [Installation](./installation.md)
- [Architecture](./architecture.md)
- [Troubleshooting](./troubleshooting.md)
