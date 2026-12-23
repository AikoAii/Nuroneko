#!/usr/bin/env bash
# Nuroneko Installer — Deterministic Package Resolver & Planner (PLAN-07).
# Read-only planning phase: never installs packages, edits repos, or changes drivers.

_resolver_is_installed() {
  local pkg="$1" source="$2"
  if [[ -n "${NURONEKO_MOCK_INSTALLED:-}" ]]; then
    grep -qxF "$pkg" <<< "${NURONEKO_MOCK_INSTALLED//,/$'\n'}"
    return $?
  fi
  case "$source" in
    repo|aur)
      command -v pacman >/dev/null 2>&1 && pacman -Qi "$pkg" >/dev/null 2>&1
      ;;
    flatpak)
      command -v flatpak >/dev/null 2>&1 && flatpak info "$pkg" >/dev/null 2>&1
      ;;
    *)
      return 1
      ;;
  esac
}

_resolver_has_32bit_repo() {
  if [[ -n "${NURONEKO_MOCK_32BIT_REPO:-}" ]]; then
    [[ "$NURONEKO_MOCK_32BIT_REPO" == "true" ]]
    return $?
  fi
  local conf="/etc/pacman.conf"
  [[ -r "$conf" ]] && grep -Eq '^\[(multilib|lib32)\]' "$conf"
}

# Build a deterministic TSV installation plan from logical app IDs.
# Usage: resolve_installation_plan <app_id...>
resolve_installation_plan() {
  local catalog="${CATALOG_FILE:-$(catalog_default_path)}"
  local -A seen=()
  local -a ordered_ids=()
  local id row deps dep

  # Expand dependencies & deduplicate
  _add_with_deps() {
    local cur="$1"
    [[ -n "$cur" && "$cur" != "none" ]] || return 0
    [[ -n "${seen[$cur]:-}" ]] && return 0
    seen["$cur"]=1

    row=$(catalog_get_row "$cur" "$catalog" 2>/dev/null || true)
    if [[ -n "$row" ]]; then
      deps=$(awk -F'\t' '{ print $10 }' <<< "$row")
      if [[ -n "$deps" && "$deps" != "none" ]]; then
        local IFS=','
        for dep in $deps; do
          _add_with_deps "$dep"
        done
      fi
    fi
    ordered_ids+=("$cur")
  }

  for id in "$@"; do
    _add_with_deps "$id"
  done

  # Sort deterministically by app_id while emitting plan rows
  local -a sorted_ids=()
  mapfile -t sorted_ids < <(printf '%s\n' "${ordered_ids[@]}" | sort -u)

  plan_emit_header
  local order=0
  local has_gaming=0
  local pkg source arch method avail crit integrity consent conflicts url risk action note

  for id in "${sorted_ids[@]}"; do
    [[ -n "$id" ]] || continue
    case "$id" in
      steam|heroic|lutris|bottles) has_gaming=1 ;;
    esac

    row=$(catalog_get_row "$id" "$catalog" 2>/dev/null || true)
    if [[ -z "$row" ]]; then
      ((++order))
      plan_emit_row "$order" "$id" "repo" "$id" "blocked" "optional" "missing-from-catalog"
      continue
    fi

    IFS=$'\t' read -r _ pkg source arch method avail crit integrity consent conflicts url risk <<< "$row"
    : "$arch" "$method" "$integrity" "$conflicts" "$url"

    action="install"
    note=""

    if _resolver_is_installed "$pkg" "$source"; then
      action="skip-installed"
      note="already-installed"
    elif [[ "$avail" == "pending" ]]; then
      note="pending-upstream-verification"
    fi

    if [[ "$consent" != "none" ]]; then
      note="${note:+$note;}consent:$consent"
    fi
    if [[ "$has_gaming" -eq 1 && "$id" == "steam" ]] && ! _resolver_has_32bit_repo; then
      note="${note:+$note;}requires-multilib-or-lib32"
    fi
    if [[ "$risk" != "none" && "$risk" == *"WARNING"* ]]; then
      note="${note:+$note;}third-party-warning"
    fi

    ((++order))
    plan_emit_row "$order" "$id" "$source" "$pkg" "$action" "$crit" "$note"
  done
}

render_plan_review() {
  local plan_tsv="$1"
  local total install_cnt skip_cnt blocked_cnt warn_cnt
  total=$(awk 'NR > 1 { c++ } END { print c+0 }' <<< "$plan_tsv")
  install_cnt=$(awk -F'\t' 'NR > 1 && $5 == "install" { c++ } END { print c+0 }' <<< "$plan_tsv")
  skip_cnt=$(awk -F'\t' 'NR > 1 && $5 == "skip-installed" { c++ } END { print c+0 }' <<< "$plan_tsv")
  blocked_cnt=$(awk -F'\t' 'NR > 1 && $5 == "blocked" { c++ } END { print c+0 }' <<< "$plan_tsv")
  warn_cnt=$(awk -F'\t' 'NR > 1 && ($7 ~ /consent:/ || $7 ~ /warning/ || $7 ~ /multilib/) { c++ } END { print c+0 }' <<< "$plan_tsv")

  printf 'Installation Plan Summary\n'
  printf '  Total items      : %d\n' "$total"
  printf '  To install       : %d\n' "$install_cnt"
  printf '  Already installed: %d\n' "$skip_cnt"
  printf '  Blocked          : %d\n' "$blocked_cnt"
  printf '  Warnings/Consents: %d\n' "$warn_cnt"
}
