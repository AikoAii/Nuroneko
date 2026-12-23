#!/usr/bin/env bash
# Nuroneko Installer — Data model & schema helpers (PLAN-01).
# Pure Bash (no jq/Python dependency) so it works on minimal Arch/Artix TTYs.

# Standardized exit codes (exported for sourced installer modules)
export EXIT_OK=0
export EXIT_ERROR=1
export EXIT_USAGE=2
export EXIT_BLOCKER=10
export EXIT_CONFLICT=11
export EXIT_CANCELLED=130
readonly EXIT_OK EXIT_ERROR EXIT_USAGE EXIT_BLOCKER EXIT_CONFLICT EXIT_CANCELLED

# Valid check classifications (PLAN-02)
is_valid_check_level() {
  case "${1:-}" in
    ok|warning|conflict|blocker) return 0 ;;
    *) return 1 ;;
  esac
}

# Valid installation profiles (PLAN-05)
is_valid_profile() {
  case "${1:-}" in
    minimal|recommended|full|custom) return 0 ;;
    *) return 1 ;;
  esac
}

# Valid package sources (PLAN-06 / PLAN-07)
is_valid_source() {
  case "${1:-}" in
    repo|aur|flatpak|appimage|github_release|vendor) return 0 ;;
    *) return 1 ;;
  esac
}

# Valid criticality levels (PLAN-06 / PLAN-09)
is_valid_criticality() {
  case "${1:-}" in
    core|recommended|optional) return 0 ;;
    *) return 1 ;;
  esac
}

# ---------------------------------------------------------------------------
# System Detection Snapshot (KEY=VALUE + CHECK\tLEVEL\tID\tMESSAGE\tREMEDIATION)
# ---------------------------------------------------------------------------
snapshot_reset() {
  declare -gA SNAPSHOT_FIELDS=()
  declare -ga SNAPSHOT_CHECKS=()
}

snapshot_set() {
  local key="$1" val="${2:-}"
  SNAPSHOT_FIELDS["$key"]="$val"
}

snapshot_get() {
  local key="$1" default="${2:-unknown}"
  printf '%s' "${SNAPSHOT_FIELDS[$key]:-$default}"
}

snapshot_add_check() {
  local level="$1" id="$2" message="$3" remediation="${4:-}"
  is_valid_check_level "$level" || return 1
  SNAPSHOT_CHECKS+=("${level}"$'\t'"${id}"$'\t'"${message}"$'\t'"${remediation}")
}

snapshot_count_level() {
  local target="$1" row level count=0
  for row in "${SNAPSHOT_CHECKS[@]:-}"; do
    [[ -n "$row" ]] || continue
    IFS=$'\t' read -r level _ <<< "$row"
    [[ "$level" == "$target" ]] && ((count++)) || true
  done
  printf '%d' "$count"
}

snapshot_emit() {
  local key
  while IFS= read -r key; do
    [[ -n "$key" ]] || continue
    printf '%s=%s\n' "$key" "${SNAPSHOT_FIELDS[$key]}"
  done < <(printf '%s\n' "${!SNAPSHOT_FIELDS[@]}" | sort)

  local row
  for row in "${SNAPSHOT_CHECKS[@]:-}"; do
    [[ -n "$row" ]] || continue
    printf 'CHECK\t%s\n' "$row"
  done
}

# ---------------------------------------------------------------------------
# Installation Plan Record (TSV: ORDER APP_ID SOURCE PKG ACTION CRIT NOTE)
# ---------------------------------------------------------------------------
plan_emit_header() {
  printf 'ORDER\tAPP_ID\tSOURCE\tPACKAGE\tACTION\tCRITICALITY\tNOTE\n'
}

plan_emit_row() {
  local order="$1" app_id="$2" source="$3" pkg="$4" action="$5" crit="$6" note="${7:-}"
  is_valid_source "$source" || return 1
  is_valid_criticality "$crit" || return 1
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$order" "$app_id" "$source" "$pkg" "$action" "$crit" "$note"
}

# ---------------------------------------------------------------------------
# Persistent Journal Helper (atomic temp-file + mv)
# ---------------------------------------------------------------------------
journal_default_path() {
  printf '%s/nuroneko/install-journal.tsv' "${XDG_STATE_HOME:-$HOME/.local/state}"
}

journal_write_step() {
  local journal_file="$1" step_id="$2" status="$3" detail="${4:-}"
  local dir tmp ts
  dir=$(dirname "$journal_file")
  mkdir -p -- "$dir" || return 1
  ts=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
  tmp=$(mktemp "${dir}/.journal.XXXXXX") || return 1

  if [[ -f "$journal_file" ]]; then
    grep -v "^${step_id}"$'\t' "$journal_file" > "$tmp" || true
  fi
  printf '%s\t%s\t%s\t%s\n' "$step_id" "$status" "$ts" "$detail" >> "$tmp"
  mv -- "$tmp" "$journal_file"
}

journal_get_step() {
  local journal_file="$1" step_id="$2"
  [[ -f "$journal_file" ]] || return 1
  awk -F'\t' -v id="$step_id" '$1 == id { print $2; found=1 } END { exit !found }' "$journal_file"
}
