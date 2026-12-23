#!/usr/bin/env bash
# Enable system services using the active init adapter (PLAN-08).
# Core service failures return non-zero; competing DM migration requires explicit approval.

migrate_display_manager() {
  local old_dm="$1"
  [[ -n "$old_dm" && "$old_dm" != "sddm" && "$old_dm" != "none" ]] || return 0
  if [[ "${DM_MIGRATION_APPROVED:-false}" != "true" ]]; then
    error "Competing display manager '$old_dm' requires explicit migration approval before enabling sddm."
    return 1
  fi
  load_init_backend || return 1
  info "Disabling competing display manager: $old_dm"
  disable_service "$old_dm"
}

enable_services() {
  step "Enabling system services (${INIT_SYSTEM:-unknown})"
  load_init_backend || return 1

  local core_failed=0
  local logical actual
  for logical in dbus elogind networkmanager bluetooth sddm; do
    actual=$(resolve_service_name "$logical")
    [[ -n "$actual" ]] || continue

    if ! service_exists "$actual"; then
      warn "Core service '$actual' not found on $INIT_SYSTEM"
      ((++core_failed))
      continue
    fi

    if enable_service "$actual"; then
      ((++ENABLED_SERVICES))
      ok "Enabled service: $actual"
    else
      error "Failed to enable core service: $actual"
      ((++core_failed))
    fi
  done

  (( core_failed == 0 ))
}
