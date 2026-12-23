#!/usr/bin/env bash
# Read-only System Information screen (PLAN-04).
# Never installs packages, edits configs, or modifies services.

_sysinfo_cpu() {
  if [[ -r /proc/cpuinfo ]]; then
    awk -F: '/model name/{sub(/^[ \t]+/, "", $2); print $2; exit}' /proc/cpuinfo
  else
    printf 'N/A'
  fi
}

_sysinfo_ram() {
  if [[ -r /proc/meminfo ]]; then
    awk '/MemTotal/{printf "%.1f GiB", $2/1048576}' /proc/meminfo
  else
    printf 'N/A'
  fi
}

_sysinfo_gpu() {
  if command -v lspci >/dev/null 2>&1; then
    local out
    out=$(lspci 2>/dev/null | awk -F': ' '/VGA|3D|Display/{print $2; exit}' || true)
    [[ -n "$out" ]] && printf '%s' "$out" || printf 'Unknown'
  else
    printf 'N/A (lspci missing)'
  fi
}

_sysinfo_repo_readiness() {
  local conf="/etc/pacman.conf"
  [[ -r "$conf" ]] || { printf 'N/A'; return 0; }
  if grep -Eq '^\[multilib\]' "$conf"; then
    printf 'pacman ready (multilib enabled)'
  elif grep -Eq '^\[lib32\]' "$conf"; then
    printf 'pacman ready (lib32 enabled)'
  else
    printf 'pacman ready (32-bit repo disabled)'
  fi
}

_sysinfo_gaming_readiness() {
  local vulkan="missing"
  command -v vulkaninfo >/dev/null 2>&1 && vulkan="present"
  local repo
  repo=$(_sysinfo_repo_readiness)
  if [[ "$repo" == *"enabled"* && "$vulkan" == "present" ]]; then
    printf 'Ready (32-bit repo + vulkaninfo)'
  else
    printf 'Partial (%s, vulkaninfo: %s)' "$repo" "$vulkan"
  fi
}

render_system_info() {
  NURONEKO_SKIP_NET_CHECK="${NURONEKO_SKIP_NET_CHECK:-false}" detect_system_snapshot

  local cpu ram gpu repo gaming session
  cpu=$(_sysinfo_cpu)
  ram=$(_sysinfo_ram)
  gpu=$(_sysinfo_gpu)
  repo=$(_sysinfo_repo_readiness)
  gaming=$(_sysinfo_gaming_readiness)
  session="${XDG_SESSION_TYPE:-tty}"

  printf 'Distribution       : %s (%s)\n' "$(snapshot_get distro_name)" "$(snapshot_get distro)"
  printf 'Kernel             : %s\n' "$(snapshot_get kernel)"
  printf 'Init system        : %s\n' "$(snapshot_get init_system)"
  printf 'Session backend    : %s\n' "$(snapshot_get seat_backend)"
  printf 'Active session     : %s\n' "$session"
  printf 'Display manager    : %s\n' "$(snapshot_get competing_dms none)"
  printf 'CPU                : %s\n' "${cpu:-N/A}"
  printf 'RAM                : %s\n' "${ram:-N/A}"
  printf 'GPU                : %s\n' "${gpu:-N/A}"
  printf 'Storage (free)     : %s MiB\n' "$(snapshot_get disk_avail_mb 0)"
  printf 'Network            : %s\n' "$(snapshot_get network)"
  printf 'Privileges         : %s (root=%s)\n' "$(snapshot_get priv_cmd)" "$(snapshot_get is_root)"
  printf 'Repo readiness     : %s\n' "$repo"
  printf 'Gaming readiness   : %s\n' "$gaming"
  printf 'Audio / Portal     : %s / %s\n' "$(snapshot_get audio_stack)" "$(snapshot_get xdg_portal)"
  printf 'Competing Polkit   : %s\n' "$(snapshot_get competing_polkits none)"
}

show_system_info_screen() {
  while true; do
    ui_header "System Information" "Read-only snapshot of your current environment."
    render_system_info
    printf '\n'
    local action=""
    action=$(ui_choose "Action:" "Refresh" "Back") || return 0
    [[ "$action" == "Refresh" ]] || return 0
  done
}
