#!/usr/bin/env bash
# Artix OpenRC service adapter

service_exists() {
  local svc="$1"
  [[ -f "/etc/init.d/$svc" ]] ||
    (command -v rc-service >/dev/null 2>&1 && rc-service -l 2>/dev/null | grep -qw "$svc")
}

service_enabled() {
  local svc="$1"
  rc-update show default 2>/dev/null | grep -qw "$svc" ||
    rc-update show boot 2>/dev/null | grep -qw "$svc"
}

service_active() {
  local svc="$1"
  rc-service "$svc" status >/dev/null 2>&1
}

enable_service() {
  local svc="$1" priv runlevel="default"
  priv=$(init_priv_cmd) || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s rc-update add %s %s && rc-service %s start\n' "${priv:-root}" "$svc" "$runlevel" "$svc"
    return 0
  fi

  ${priv:+$priv} rc-update add "$svc" "$runlevel" >/dev/null 2>&1 || return 1
  ${priv:+$priv} rc-service "$svc" start >/dev/null 2>&1 || true
}

disable_service() {
  local svc="$1" priv runlevel="default"
  priv=$(init_priv_cmd) || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s rc-update del %s %s && rc-service %s stop\n' "${priv:-root}" "$svc" "$runlevel" "$svc"
    return 0
  fi

  ${priv:+$priv} rc-update del "$svc" "$runlevel" >/dev/null 2>&1 || true
  ${priv:+$priv} rc-service "$svc" stop >/dev/null 2>&1 || true
}
