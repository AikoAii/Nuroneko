#!/bin/sh
set -u

# GTK color scheme (cursor theme/size are inherited from environment.lua)
cursor_theme="${XCURSOR_THEME:-}"
cursor_size="${XCURSOR_SIZE:-}"
color_scheme="prefer-dark" # "prefer-dark" | "prefer-light" | ""

has() {
  command -v "$1" >/dev/null 2>&1
}

run_once() {
  pattern="$1"
  shift
  has "$1" || return 0
  case "$pattern" in
  -f:*) pgrep -f "${pattern#-f:}" >/dev/null 2>&1 && return 0 ;;
  *) pgrep -x "$pattern" >/dev/null 2>&1 && return 0 ;;
  esac
  "$@" >/dev/null 2>&1 &
}

# Detect systemd via PID 1
is_systemd=0
if [ -r /proc/1/comm ]; then
  pid1=""
  IFS= read -r pid1 </proc/1/comm
  [ "$pid1" = "systemd" ] && is_systemd=1
fi

# Sync environment to D-Bus first
if has dbus-update-activation-environment; then
  if [ "$is_systemd" -eq 1 ]; then
    dbus-update-activation-environment --systemd \
      WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP >/dev/null 2>&1
  else
    dbus-update-activation-environment --all >/dev/null 2>&1
  fi
fi

# Audio stack (managed by user services on systemd)
if [ "$is_systemd" -eq 0 ]; then
  run_once pipewire pipewire
  run_once wireplumber wireplumber
  run_once pipewire-pulse pipewire-pulse

  # Wait up to 1s for PulseAudio socket so Waybar does not show N/A
  if [ -n "${XDG_RUNTIME_DIR:-}" ] && has pipewire-pulse; then
    i=0
    while [ ! -S "$XDG_RUNTIME_DIR/pulse/native" ] && [ "$i" -lt 20 ]; do
      sleep 0.05
      i=$((i + 1))
    done
  fi
fi

# Polkit agent & keyring
if has hyprpolkitagent; then
    run_once hyprpolkitagent hyprpolkitagent
elif [ -x /usr/lib/hyprpolkitagent ]; then
    run_once "-f:[h]yprpolkitagent" /usr/lib/hyprpolkitagent
elif [ -x /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 ]; then
    run_once "-f:[p]olkit-gnome-authentication-agent-1" \
        /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1
fi
run_once "-f:[g]nome-keyring-daemon" gnome-keyring-daemon --start --components=secrets

# Desktop portals (managed by user units / D-Bus on systemd)
if [ "$is_systemd" -eq 0 ]; then
  run_once "-f:[x]dg-desktop-portal-hyprland" /usr/lib/xdg-desktop-portal-hyprland
  run_once "-f:(^|/)[x]dg-desktop-portal( |$)" /usr/lib/xdg-desktop-portal
fi

# Core desktop UI
run_once waybar waybar
if has mako; then
  run_once mako mako
elif has swaync; then
  run_once swaync swaync
fi
run_once hypridle hypridle

# Wallpaper (script passed from Lua, fallback to awww-daemon)
wallpaper_cmd="${1:-wallpaper}"
if has "$wallpaper_cmd"; then
  "$wallpaper_cmd" restore >/dev/null 2>&1 &
elif has awww-daemon; then
  run_once awww-daemon awww-daemon --format xrgb
fi

# Clipboard history
if has wl-paste && has cliphist; then
  run_once "-f:[w]l-paste --type text" wl-paste --type text --watch cliphist store
  run_once "-f:[w]l-paste --type image" wl-paste --type image --watch cliphist store
fi

# Tray applets
run_once nm-applet nm-applet --indicator
run_once blueman-applet blueman-applet
run_once udiskie udiskie --tray

# GTK cursor & color scheme
if has gsettings; then
  [ -n "$cursor_theme" ] && gsettings set org.gnome.desktop.interface cursor-theme "$cursor_theme" >/dev/null 2>&1
  [ -n "$cursor_size" ] && gsettings set org.gnome.desktop.interface cursor-size "$cursor_size" >/dev/null 2>&1
  [ -n "$color_scheme" ] && gsettings set org.gnome.desktop.interface color-scheme "$color_scheme" >/dev/null 2>&1
fi
