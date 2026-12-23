# Nuroneko Installer — Recovery & Troubleshooting

- **Ctrl+C before installation:** Cleanly cancels without modifying the system.
- **Ctrl+C during installation:** Stops safely after the active atomic operation, closes logs, and saves the installation journal for resume.
- **Journal location:** `${XDG_STATE_HOME:-$HOME/.local/state}/nuroneko/install-journal.tsv`
- **Resume:** Re-verifies real system state before skipping completed steps.
- **Error handling:** `Retry`, `Skip` (optional components only; never for core failures), or `Abort`.
- **Diagnostics:** Run `./install.sh doctor` at any time for read-only health checks.
- **Rollback note:** Backed-up user configs can be restored, but package-manager changes cannot always be automatically rolled back.
