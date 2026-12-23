#!/usr/bin/env bash
# Artix dinit service adapter

service_exists() {
  local svc="$1"
  [[ -f "/etc/dinit.d/$svc" ]] ||
    (command -v dinitctl >/dev/null 2>&1 && dinitctl list 2>/dev/null | grep -qw "$svc")
}

service_enabled() {
  local svc="$1"
  [[ -L "/etc/dinit.d/boot.d/$svc" ]]
}

service_active() {
  local svc="$1"
  dinitctl is-started "$svc" >/dev/null 2>&1
}

enable_service() {
  local svc="$1" priv
  priv=$(init_priv_cmd) || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s dinitctl enable %s && dinitctl start %s\n' "${priv:-root}" "$svc" "$svc"
    return 0
  fi

  ${priv:+$priv} dinitctl enable "$svc" >/dev/null 2>&1 &&
    ${priv:+$priv} dinitctl start "$svc" >/dev/null 2>&1
}

disable_service() {
  local svc="$1" priv
  priv=$(init_priv_cmd) || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s dinitctl disable %s && dinitctl stop %s\n' "${priv:-root}" "$svc" "$svc"
    return 0
  fi

  ${priv:+$priv} dinitctl disable "$svc" >/dev/null 2>&1 &&
    ${priv:+$priv} dinitctl stop "$svc" >/dev/null 2>&1
}
