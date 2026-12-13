# Nuroneko V2 — Package Manifests

Package lists are split by distribution, repository, and init system so Artix installations never pull `systemd` dependencies.

## Layout

| File | Description |
| :--- | :--- |
| `common-repo.txt` | Official repository packages shared by Arch and Artix |
| `common-aur.txt` | AUR packages compatible with Arch and Artix |
| `arch-repo.txt` | Arch-only official repository packages |
| `artix-repo.txt` | Artix-only official repository packages |
| `nonsystemd-common.txt` | Non-systemd core packages for all Artix variants (`dbus`, `elogind`) |
| `init/systemd.txt` | Arch `systemd`-specific packages |
| `init/dinit.txt` | Artix `dinit` service wrapper packages |
| `init/openrc.txt` | Artix `OpenRC` service wrapper packages |
| `init/runit.txt` | Artix `runit` service wrapper packages |

## Format

- One package name per line.
- Empty lines and lines starting with `#` are ignored.
- Optional packages are listed as `# <package-name>`.
