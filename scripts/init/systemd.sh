#!/usr/bin/env bash
# systemd service adapter

service_exists() {
  local svc="$1"
  systemctl list-unit-files "${svc}.service" >/dev/null 2>&1 ||
    systemctl list-unit-files "${svc}" >/dev/null 2>&1
}

service_enabled() {
  local svc="$1"
  systemctl is-enabled "$svc" >/dev/null 2>&1
}

service_active() {
  local svc="$1"
  systemctl is-active "$svc" >/dev/null 2>&1
}

enable_service() {
  local svc="$1" priv
  priv=$(init_priv_cmd) || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s systemctl enable --now %s\n' "${priv:-root}" "$svc"
    return 0
  fi

  ${priv:+$priv} systemctl enable --now "$svc" >/dev/null 2>&1
}

disable_service() {
  local svc="$1" priv
  priv=$(init_priv_cmd) || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s systemctl disable --now %s\n' "${priv:-root}" "$svc"
    return 0
  fi

  ${priv:+$priv} systemctl disable --now "$svc" >/dev/null 2>&1
}
