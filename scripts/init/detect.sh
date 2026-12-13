#!/usr/bin/env bash
# Detect active init system (systemd, dinit, openrc, runit).

detect_init() {
  if [[ -d /run/systemd/system ]]; then
    export INIT_SYSTEM="systemd"
    return 0
  fi

  local init_bin=""
  init_bin=$(readlink -f /sbin/init 2>/dev/null || readlink -f /proc/1/exe 2>/dev/null || true)

  if [[ "$init_bin" == *"systemd"* ]]; then
    export INIT_SYSTEM="systemd"
    return 0
  elif [[ "$init_bin" == *"dinit"* ]] || command -v dinitctl >/dev/null 2>&1; then
    export INIT_SYSTEM="dinit"
    return 0
  elif [[ "$init_bin" == *"openrc"* ]] || [[ -f /run/openrc/softlevel ]] || command -v rc-service >/dev/null 2>&1; then
    export INIT_SYSTEM="openrc"
    return 0
  elif [[ "$init_bin" == *"runit"* ]] || [[ -d /run/runit ]] || command -v sv >/dev/null 2>&1; then
    export INIT_SYSTEM="runit"
    return 0
  fi

  local comm=""
  comm=$(cat /proc/1/comm 2>/dev/null || true)

  case "$comm" in
    systemd) export INIT_SYSTEM="systemd" ;;
    dinit)   export INIT_SYSTEM="dinit" ;;
    openrc*) export INIT_SYSTEM="openrc" ;;
    runit*)  export INIT_SYSTEM="runit" ;;
    *)
      printf 'Unsupported init system: %s\n' "${comm:-unknown}" >&2
      return 1
      ;;
  esac
}
