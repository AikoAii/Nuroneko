# Nuroneko V2 — Package Manifests

Daftar paket dipisahkan berdasarkan distribusi, repositori, dan init system agar instalasi bersih tanpa menarik dependensi `systemd` di Artix Linux.

## Struktur

| File | Deskripsi |
| :--- | :--- |
| `common-repo.txt` | Paket repositori resmi yang tersedia di Arch dan Artix |
| `common-aur.txt` | Paket AUR yang kompatibel di Arch dan Artix |
| `arch-repo.txt` | Paket khusus repositori resmi Arch Linux |
| `artix-repo.txt` | Paket khusus repositori resmi Artix Linux |
| `nonsystemd-common.txt` | Paket inti non-systemd untuk seluruh varian Artix (`dbus`, `elogind`) |
| `init/systemd.txt` | Paket khusus init `systemd` (Arch) |
| `init/dinit.txt` | Paket service wrapper Artix `dinit` |
| `init/openrc.txt` | Paket service wrapper Artix `OpenRC` |
| `init/runit.txt` | Paket service wrapper Artix `runit` |

## Aturan Format

- Satu nama paket per baris.
- Baris kosong dan baris diawali `#` diabaikan oleh installer.
- Paket opsional ditulis sebagai komentar `# <nama-paket>`.
