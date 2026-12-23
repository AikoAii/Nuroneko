#!/usr/bin/env bash
# Artix runit service adapter

_runit_sv_dir() {
  if [[ -d /etc/runit/sv ]]; then
    printf '/etc/runit/sv'
  else
    printf '/etc/sv'
  fi
}

_runit_service_dir() {
  if [[ -d /run/runit/service ]]; then
    printf '/run/runit/service'
  else
    printf '/var/service'
  fi
}

service_exists() {
  local svc="$1"
  [[ -d "$(_runit_sv_dir)/$svc" ]]
}

service_enabled() {
  local svc="$1"
  [[ -L "$(_runit_service_dir)/$svc" ]]
}

service_active() {
  local svc="$1"
  sv status "$(_runit_service_dir)/$svc" >/dev/null 2>&1
}

enable_service() {
  local svc="$1" priv sv_dir service_dir
  priv=$(init_priv_cmd) || return 1
  sv_dir=$(_runit_sv_dir)
  service_dir=$(_runit_service_dir)

  [[ -d "$sv_dir/$svc" ]] || return 1

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s ln -sfn %s/%s %s/%s && sv start %s\n' "${priv:-root}" "$sv_dir" "$svc" "$service_dir" "$svc" "$svc"
    return 0
  fi

  ${priv:+$priv} ln -sfn "$sv_dir/$svc" "$service_dir/$svc" >/dev/null 2>&1 &&
    ${priv:+$priv} sv start "$svc" >/dev/null 2>&1
}

disable_service() {
  local svc="$1" priv service_dir
  priv=$(init_priv_cmd) || return 1
  service_dir=$(_runit_service_dir)

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] %s sv stop %s && rm -f %s/%s\n' "${priv:-root}" "$svc" "$service_dir" "$svc"
    return 0
  fi

  ${priv:+$priv} sv stop "$svc" >/dev/null 2>&1 || true
  ${priv:+$priv} rm -f "$service_dir/$svc" >/dev/null 2>&1
}
