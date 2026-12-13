#!/usr/bin/env bash
# Enable system services using the active init adapter.

enable_services() {
  step "Enabling system services (${INIT_SYSTEM:-unknown})"
  load_init_backend || return 1

  local logical actual
  for logical in dbus elogind networkmanager bluetooth sddm; do
    actual=$(resolve_service_name "$logical")
    [[ -n "$actual" ]] || continue

    if ! service_exists "$actual"; then
      warn "Service '$actual' not found on $INIT_SYSTEM (skipping)"
      continue
    fi

    if enable_service "$actual"; then
      ((ENABLED_SERVICES++)) || true
      ok "Enabled service: $actual"
    else
      warn "Could not enable service: $actual"
    fi
  done
}
