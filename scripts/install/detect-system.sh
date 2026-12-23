#!/usr/bin/env bash
# Read-only system detection & conflict classification (PLAN-02).
# Emits structured snapshot output compatible with scripts/install/schemas.sh.
# Never installs packages, modifies configs, or changes service states.

_detect_seat_backend() {
  if [[ -d /run/systemd/system ]]; then
    printf 'systemd-logind'
  elif pgrep -x elogind >/dev/null 2>&1 || [[ -e /run/elogind.pid ]] || command -v loginctl >/dev/null 2>&1; then
    printf 'elogind'
  elif pgrep -x seatd >/dev/null 2>&1 || [[ -S /run/seatd.sock ]]; then
    printf 'seatd'
  else
    printf 'unknown'
  fi
}

_detect_pkg_installed() {
  local pkg="$1"
  command -v pacman >/dev/null 2>&1 || return 1
  pacman -Qi "$pkg" >/dev/null 2>&1
}

_detect_disk_mb() {
  local path="${1:-/}"
  command -v df >/dev/null 2>&1 || { printf '0'; return 0; }
  df -Pm "$path" 2>/dev/null | awk 'NR==2 { print $4 }'
}

_detect_network() {
  if [[ "${NURONEKO_SKIP_NET_CHECK:-false}" == "true" ]]; then
    return 0
  fi
  if command -v ping >/dev/null 2>&1; then
    ping -c 1 -W 2 archlinux.org >/dev/null 2>&1 && return 0
  fi
  return 1
}

detect_system_snapshot() {
  local min_disk_mb="${NURONEKO_MIN_DISK_MB:-2048}"
  local journal_file
  journal_file=$(journal_default_path)

  snapshot_reset

  # 1. OS & Architecture
  local arch
  arch=$(uname -m 2>/dev/null || printf 'unknown')
  snapshot_set "arch" "$arch"
  snapshot_set "kernel" "$(uname -r 2>/dev/null || printf 'unknown')"

  if [[ "$arch" == "x86_64" ]]; then
    snapshot_add_check ok arch "Architecture: $arch"
  else
    snapshot_add_check warning arch "Non-x86_64 architecture: $arch" "Verify package availability manually."
  fi

  # 2. Distribution
  local os_id="unknown" os_like="" os_pretty="Linux"
  local os_release_file="${NURONEKO_OS_RELEASE_FILE:-/etc/os-release}"
  if [[ -r "$os_release_file" ]]; then
    # shellcheck source=/dev/null
    source "$os_release_file"
    os_id="${ID:-unknown}"
    os_like="${ID_LIKE:-}"
    os_pretty="${PRETTY_NAME:-Linux}"
  fi
  snapshot_set "distro_name" "$os_pretty"
  case "$os_id" in
    arch|artix)
      snapshot_set "distro" "$os_id"
      snapshot_add_check ok distro "Supported distribution: $os_pretty ($os_id)"
      ;;
    *)
      if [[ "$os_like" == *"arch"* ]]; then
        snapshot_set "distro" "$os_id"
        snapshot_add_check warning distro "Arch-like distribution: $os_pretty" "Proceed with caution; tested on Arch/Artix."
      else
        snapshot_set "distro" "$os_id"
        snapshot_add_check blocker distro "Unsupported distribution: $os_pretty" "Use Arch Linux or Artix Linux."
      fi
      ;;
  esac

  # 3. Init system & seat/session backend
  if detect_init >/dev/null 2>&1; then
    snapshot_set "init_system" "${INIT_SYSTEM:-unknown}"
    snapshot_add_check ok init_system "Detected init system: ${INIT_SYSTEM}"
  else
    snapshot_set "init_system" "unknown"
    snapshot_add_check blocker init_system "Unsupported or unrecognized init system" "Use systemd, dinit, OpenRC, or runit."
  fi

  local seat
  seat=$(_detect_seat_backend)
  snapshot_set "seat_backend" "$seat"
  if [[ "$seat" != "unknown" ]]; then
    snapshot_add_check ok seat_backend "Session/seat backend: $seat"
  else
    snapshot_add_check warning seat_backend "No active seat/session backend detected" "Ensure systemd-logind, elogind, or seatd is installed."
  fi

  # 4. Privileges (non-root user + sudo/doas)
  local euid_val="${NURONEKO_MOCK_EUID:-${EUID:-$(id -u)}}"
  if [[ "$euid_val" -eq 0 ]]; then
    snapshot_set "is_root" "true"
    snapshot_add_check blocker non_root "Installer must not run as root" "Re-run as a regular user with sudo or doas."
  else
    snapshot_set "is_root" "false"
    snapshot_add_check ok non_root "Running as non-root user"
  fi

  if command -v sudo >/dev/null 2>&1; then
    snapshot_set "priv_cmd" "sudo"
    snapshot_add_check ok priv_cmd "Privilege tool available: sudo"
  elif command -v doas >/dev/null 2>&1; then
    snapshot_set "priv_cmd" "doas"
    snapshot_add_check ok priv_cmd "Privilege tool available: doas"
  else
    snapshot_set "priv_cmd" "none"
    snapshot_add_check blocker priv_cmd "Neither sudo nor doas found" "Install and configure sudo or doas."
  fi

  # 5. Disk space
  local avail_mb
  avail_mb="${NURONEKO_MOCK_DISK_MB:-$(_detect_disk_mb "$HOME")}"
  snapshot_set "disk_avail_mb" "$avail_mb"
  if [[ "$avail_mb" -ge "$min_disk_mb" ]]; then
    snapshot_add_check ok disk_space "Available disk space: ${avail_mb} MiB"
  else
    snapshot_add_check blocker disk_space "Low disk space: ${avail_mb} MiB (need >= ${min_disk_mb} MiB)" "Free disk space before installing."
  fi

  # 6. Network
  if _detect_network; then
    snapshot_set "network" "online"
    snapshot_add_check ok network "Network reachable"
  else
    snapshot_set "network" "offline"
    snapshot_add_check warning network "Network unreachable" "Required for package installation."
  fi

  # 7. Competing Display Managers (SDDM is mandatory)
  local dm found_dms=""
  local -a check_dms=(gdm lightdm ly lxdm greetd)
  if [[ -n "${NURONEKO_MOCK_DMS:-}" ]]; then
    found_dms="$NURONEKO_MOCK_DMS"
  else
    for dm in "${check_dms[@]}"; do
      if _detect_pkg_installed "$dm" || command -v "$dm" >/dev/null 2>&1; then
        found_dms="${found_dms:+$found_dms,}$dm"
      fi
    done
  fi
  snapshot_set "competing_dms" "${found_dms:-none}"
  if [[ -n "$found_dms" ]]; then
    snapshot_add_check conflict display_manager "Competing display manager(s) detected: $found_dms" "Explicit approval required to disable before enabling sddm."
  else
    snapshot_add_check ok display_manager "No competing display manager detected"
  fi

  # 8. Polkit agents (GNOME Polkit only)
  local polkit found_polkit=""
  local -a check_polkits=(hyprpolkitagent lxpolkit mate-polkit polkit-kde-agent)
  if [[ -n "${NURONEKO_MOCK_POLKITS:-}" ]]; then
    found_polkit="$NURONEKO_MOCK_POLKITS"
  else
    for polkit in "${check_polkits[@]}"; do
      if _detect_pkg_installed "$polkit" || command -v "$polkit" >/dev/null 2>&1; then
        found_polkit="${found_polkit:+$found_polkit,}$polkit"
      fi
    done
  fi
  snapshot_set "competing_polkits" "${found_polkit:-none}"
  if [[ -n "$found_polkit" ]]; then
    snapshot_add_check conflict polkit_agent "Non-GNOME Polkit agent(s) detected: $found_polkit" "Nuroneko supports polkit-gnome only."
  else
    snapshot_add_check ok polkit_agent "No competing Polkit agent detected"
  fi

  # 9. Audio stack
  local audio="none"
  if _detect_pkg_installed pipewire || command -v pipewire >/dev/null 2>&1; then
    audio="pipewire"
  elif _detect_pkg_installed pulseaudio || command -v pulseaudio >/dev/null 2>&1; then
    audio="pulseaudio"
  fi
  snapshot_set "audio_stack" "$audio"
  if [[ "$audio" == "pulseaudio" ]]; then
    snapshot_add_check warning audio_stack "PulseAudio detected instead of PipeWire" "Nuroneko uses PipeWire + WirePlumber."
  else
    snapshot_add_check ok audio_stack "Audio stack: $audio"
  fi

  # 10. XDG Desktop Portals
  local portals="none"
  if _detect_pkg_installed xdg-desktop-portal-hyprland; then
    portals="hyprland"
  elif _detect_pkg_installed xdg-desktop-portal; then
    portals="generic"
  fi
  snapshot_set "xdg_portal" "$portals"
  snapshot_add_check ok xdg_portal "XDG portal state: $portals"

  # 11. Existing installer journal
  if [[ -f "$journal_file" ]]; then
    snapshot_set "existing_journal" "$journal_file"
    snapshot_add_check warning existing_journal "Previous installation journal found: $journal_file" "Resume will be offered in execution phase."
  else
    snapshot_set "existing_journal" "none"
  fi
}
