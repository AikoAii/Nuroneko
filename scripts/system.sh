#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DRY_RUN="${DRY_RUN:-false}"

# shellcheck source=/dev/null
source "$SCRIPT_DIR/init/detect.sh"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/init/common.sh"

detect_init
PRIV="$(init_priv_cmd)"

run_priv() {
  if [[ "$DRY_RUN" == "true" ]]; then
    printf '[DRY-RUN] %s\n' "$*"
    return 0
  fi
  ${PRIV:+$PRIV} "$@"
}

# SDDM configuration & NuroPix theme
run_priv install -Dm644 "$ROOT_DIR/system/etc/sddm.conf.d/nuroneko.conf" /etc/sddm.conf.d/nuroneko.conf
run_priv mkdir -p /usr/share/sddm/themes
run_priv rm -rf /usr/share/sddm/themes/NuroPix
run_priv cp -r "$ROOT_DIR/system/usr/share/sddm/themes/NuroPix" /usr/share/sddm/themes/NuroPix

# Global default cursor (Shiroko)
run_priv install -Dm644 "$ROOT_DIR/system/usr/share/icons/default/index.theme" /usr/share/icons/default/index.theme
if [[ -d "$ROOT_DIR/assets/cursors/Shiroko" ]]; then
  run_priv mkdir -p /usr/share/icons
  run_priv rm -rf /usr/share/icons/Shiroko
  run_priv cp -r "$ROOT_DIR/assets/cursors/Shiroko" /usr/share/icons/Shiroko
fi

# Hyprland Wayland session
run_priv install -Dm644 "$ROOT_DIR/system/usr/share/wayland-sessions/hyprland.desktop" /usr/share/wayland-sessions/hyprland.desktop
if [[ "$INIT_SYSTEM" != "systemd" ]]; then
  run_priv install -Dm755 "$ROOT_DIR/system/usr/local/bin/nuroneko-hyprland-session" /usr/local/bin/nuroneko-hyprland-session
  run_priv sed -i 's|^Exec=start-hyprland$|Exec=/usr/local/bin/nuroneko-hyprland-session|' /usr/share/wayland-sessions/hyprland.desktop
fi
