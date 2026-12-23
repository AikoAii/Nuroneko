#!/usr/bin/env bash
# Nuroneko Installer — Resilient Execution, Progress & Recovery (PLAN-09).
# Keeps logs hidden by default, supports Retry/Skip(optional-only)/Abort,
# atomic journaling, state-verified resume, and graceful Ctrl+C handling.

exec_default_log_path() {
  printf '%s/nuroneko/install.log' "${XDG_STATE_HOME:-$HOME/.local/state}"
}

exec_init_logging() {
  local log_file="${1:-$(exec_default_log_path)}"
  local dir
  dir=$(dirname "$log_file")
  mkdir -p -- "$dir" || return 1
  touch -- "$log_file" || return 1
  export EXEC_LOG_FILE="$log_file"
  export EXEC_INTERRUPTED=0
}

exec_install_interrupt_trap() {
  trap 'EXEC_INTERRUPTED=1; printf "\nInterrupt received — finishing active step safely...\n" >&2' INT TERM
}

exec_view_logs() {
  local log_file="${EXEC_LOG_FILE:-$(exec_default_log_path)}"
  ui_pager "$log_file"
}

# Verify whether a previously "done" journal step is genuinely complete.
# Never blindly trusts saved done flags.
exec_should_skip_step() {
  local journal_file="$1" step_id="$2"
  shift 2 || true
  local status
  status=$(journal_get_step "$journal_file" "$step_id" 2>/dev/null || printf '')
  [[ "$status" == "done" ]] || return 1

  if (( $# > 0 )); then
    "$@" >/dev/null 2>&1
    return $?
  fi
  return 1
}

# Execute a single atomic step with hidden logging, Retry/Skip/Abort, and journal.
# Usage: exec_run_step <journal_file> <step_id> <core|recommended|optional> <description> <cmd...>
exec_run_step() {
  local journal_file="$1" step_id="$2" criticality="$3" desc="$4"
  shift 4
  local log_file="${EXEC_LOG_FILE:-$(exec_default_log_path)}"

  if [[ "${EXEC_INTERRUPTED:-0}" -eq 1 ]]; then
    journal_write_step "$journal_file" "$step_id" "interrupted" "$desc"
    return "${EXIT_CANCELLED:-130}"
  fi

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s: %s\n' "$step_id" "$desc" >> "$log_file"
    journal_write_step "$journal_file" "$step_id" "done" "dry-run"
    return 0
  fi

  while true; do
    printf '=== [%s] %s (%s) ===\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$step_id" "$desc" >> "$log_file"
    if "$@" >> "$log_file" 2>&1; then
      journal_write_step "$journal_file" "$step_id" "done" "$desc"
      return 0
    fi

    journal_write_step "$journal_file" "$step_id" "failed" "$desc"
    local action="${NURONEKO_MOCK_ERROR_ACTION:-}"

    if [[ -z "$action" ]]; then
      if [[ "$criticality" == "core" ]]; then
        action=$(ui_choose "Step failed (CORE): $desc" "Retry" "View Logs" "Abort" || printf 'Abort')
      else
        action=$(ui_choose "Step failed (optional): $desc" "Retry" "Skip" "View Logs" "Abort" || printf 'Abort')
      fi
    fi

    case "$action" in
      Retry|retry)
        continue
        ;;
      Skip|skip)
        if [[ "$criticality" == "core" ]]; then
          ui_error "Core step cannot be skipped: $step_id"
          return "${EXIT_ERROR:-1}"
        fi
        journal_write_step "$journal_file" "$step_id" "skipped" "$desc"
        return 0
        ;;
      "View Logs")
        exec_view_logs || true
        ;;
      *)
        journal_write_step "$journal_file" "$step_id" "aborted" "$desc"
        return "${EXIT_ERROR:-1}"
        ;;
    esac
  done
}
