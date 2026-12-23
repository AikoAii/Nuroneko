#!/usr/bin/env bash
# Nuroneko Installer — Final Verification, Report & Completion (PLAN-10).
# Read-only verification: never starts/restarts SDDM and never auto-reboots.

verify_default_report_path() {
  printf '%s/nuroneko/install-report.txt' "${XDG_STATE_HOME:-$HOME/.local/state}"
}

# Compute overall status from journal file.
# Prints: complete | complete_with_warnings | incomplete
verify_compute_status() {
  local journal_file="$1"
  local failed_cnt=0 skipped_cnt=0 interrupted_cnt=0

  if [[ -f "$journal_file" ]]; then
    failed_cnt=$(awk -F'\t' '$2 == "failed" || $2 == "aborted" { c++ } END { print c+0 }' "$journal_file")
    interrupted_cnt=$(awk -F'\t' '$2 == "interrupted" { c++ } END { print c+0 }' "$journal_file")
    skipped_cnt=$(awk -F'\t' '$2 == "skipped" { c++ } END { print c+0 }' "$journal_file")
  fi

  if (( failed_cnt > 0 || interrupted_cnt > 0 )); then
    printf 'incomplete'
  elif (( skipped_cnt > 0 )); then
    printf 'complete_with_warnings'
  else
    printf 'complete'
  fi
}

verify_write_report() {
  local report_file="$1" journal_file="$2" profile="$3" log_file="$4" backup_dir="${5:-none}"
  local status dir
  status=$(verify_compute_status "$journal_file")
  dir=$(dirname "$report_file")
  mkdir -p -- "$dir" || return 1

  {
    printf 'Nuroneko Installation Report\n'
    printf 'Timestamp  : %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    printf 'Distro     : %s\n' "${DISTRO:-unknown}"
    printf 'Init       : %s\n' "${INIT_SYSTEM:-unknown}"
    printf 'Profile    : %s\n' "$profile"
    printf 'Status     : %s\n' "$status"
    printf 'Backup dir : %s\n' "$backup_dir"
    printf 'Log file   : %s\n' "$log_file"
    printf 'Journal    : %s\n' "$journal_file"
    printf 'Next step  : Reboot manually when ready (no automatic reboot is performed).\n'
  } > "$report_file"
}

show_completion_screen() {
  local status="$1" report_file="$2" log_file="$3" backup_dir="${4:-none}"
  ui_header "Installation Complete" "Status: $status"
  printf '  Report     : %s\n' "$report_file"
  printf '  Log file   : %s\n' "$log_file"
  printf '  Backup dir : %s\n' "$backup_dir"
  printf '\n'
  case "$status" in
    complete)
      ui_ok "All steps completed. Reboot manually when you are ready."
      ;;
    complete_with_warnings)
      ui_notice "Completed with skipped optional items. Review the report and reboot manually."
      ;;
    *)
      ui_error "Installation incomplete. Review the log/report and re-run to resume."
      ;;
  esac
}
