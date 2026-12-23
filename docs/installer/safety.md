# Nuroneko Installer — Safety & Rules

- **Non-root execution:** Never run the installer as `root`. User configurations are never deployed as `root`.
- **SDDM mandatory:** Only one display manager may be enabled. Existing competing DMs require explicit migration approval.
- **GNOME Polkit only:** `polkit-gnome` is the only supported authentication agent.
- **Backups:** Existing user configuration files are backed up before overwriting.
- **No silent changes:** Third-party repositories and GPU drivers are never modified silently.
- **No automatic reboot:** Reboot manually after reviewing the completion summary.
