#!/usr/bin/env bash
# Detect Linux distribution via /etc/os-release.

detect_distro() {
  [[ -r /etc/os-release ]] || { error "/etc/os-release not found"; return 1; }

  local os_id="" os_like="" os_pretty="Linux"
  # shellcheck source=/dev/null
  source /etc/os-release
  os_id="${ID:-unknown}"
  os_like="${ID_LIKE:-}"
  os_pretty="${PRETTY_NAME:-Linux}"

  export DISTRO_NAME="$os_pretty"

  case "$os_id" in
    arch)
      export DISTRO="arch"
      ok "Distro: $os_pretty (arch)"
      ;;
    artix)
      export DISTRO="artix"
      ok "Distro: $os_pretty (artix)"
      ;;
    *)
      if [[ "$os_like" == *"arch"* ]]; then
        export DISTRO="$os_id"
        ok "Distro: $os_pretty (arch-like)"
      else
        error "Unsupported distribution: $os_pretty (Arch or Artix required)"
        return 1
      fi
      ;;
  esac
}
