#!/usr/bin/env bash
# Common init & service adapter loader and logical service name mapper.

init_priv_cmd() {
  if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    printf ''
  elif command -v sudo >/dev/null 2>&1; then
    printf 'sudo'
  elif command -v doas >/dev/null 2>&1; then
    printf 'doas'
  else
    printf 'ERROR: neither sudo nor doas found\n' >&2
    return 1
  fi
}

load_init_backend() {
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

  if [[ -z "${INIT_SYSTEM:-}" ]]; then
    # shellcheck source=/dev/null
    source "$script_dir/detect.sh"
    detect_init || return 1
  fi

  local backend="$script_dir/${INIT_SYSTEM}.sh"
  [[ -f "$backend" ]] || {
    printf 'Init backend not found: %s\n' "$backend" >&2
    return 1
  }

  # shellcheck source=/dev/null
  source "$backend"
}

# Map logical service name -> init-specific service name.
# Prints empty string if the service is base-managed (no explicit enable needed).
resolve_service_name() {
  local logical="$1"
  case "${INIT_SYSTEM:-}" in
    systemd)
      case "$logical" in
        dbus|elogind)   printf '' ;;
        networkmanager) printf 'NetworkManager' ;;
        bluetooth)      printf 'bluetooth' ;;
        sddm)           printf 'sddm' ;;
        *)              printf '%s' "$logical" ;;
      esac
      ;;
    dinit|runit)
      case "$logical" in
        dbus)           printf 'dbus' ;;
        elogind)        printf 'elogind' ;;
        networkmanager) printf 'networkmanager' ;;
        bluetooth)      printf 'bluetoothd' ;;
        sddm)           printf 'sddm' ;;
        *)              printf '%s' "$logical" ;;
      esac
      ;;
    openrc)
      case "$logical" in
        dbus)           printf 'dbus' ;;
        elogind)        printf 'elogind' ;;
        networkmanager) printf 'NetworkManager' ;;
        bluetooth)      printf 'bluetoothd' ;;
        sddm)           printf 'sddm' ;;
        *)              printf '%s' "$logical" ;;
      esac
      ;;
    *)
      printf '%s' "$logical"
      ;;
  esac
}
