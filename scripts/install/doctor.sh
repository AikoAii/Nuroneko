#!/usr/bin/env bash
# Standalone system & Nuroneko V2 diagnostics.

run_doctor() {
  step "Nuroneko V2 Doctor"

  detect_distro || true
  detect_init || true
  info "Init system: ${INIT_SYSTEM:-unknown}"
  info "Distro     : ${DISTRO_NAME:-unknown}"

  local cmd
  for cmd in bash git pacman hyprland waybar rofi fish nvim tmux; do
    if command -v "$cmd" >/dev/null 2>&1; then
      ok "Command: $cmd"
    else
      warn "Missing command: $cmd"
    fi
  done

  if command -v paru >/dev/null 2>&1; then
    ok "AUR helper: paru"
  elif command -v yay >/dev/null 2>&1; then
    ok "AUR helper: yay"
  else
    warn "No AUR helper (paru/yay); makepkg fallback will be used"
  fi

  validate_installation

  if load_init_backend 2>/dev/null; then
    local logical actual
    for logical in dbus elogind networkmanager bluetooth sddm; do
      actual=$(resolve_service_name "$logical")
      [[ -n "$actual" ]] || continue
      if service_exists "$actual"; then
        if service_active "$actual"; then
          ok "Service active: $actual"
        else
          info "Service present (inactive): $actual"
        fi
      else
        warn "Service missing: $actual"
      fi
    done
  fi
}
