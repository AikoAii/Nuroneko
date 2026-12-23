#!/usr/bin/env bash
# Nuroneko Installer — Declarative Profiles & Selection Manager (PLAN-05).
# All four profiles emit logical application IDs consumed by one shared engine.

# ---------------------------------------------------------------------------
# Declarative Layered Profile Manifests (logical application IDs)
# ---------------------------------------------------------------------------
profile_minimal_apps() {
  printf '%s\n' \
    hyprland sddm waybar rofi mako wlogout hyprlock hypridle \
    polkit-gnome gnome-keyring xdg-desktop-portal xdg-desktop-portal-hyprland \
    udisks2 gvfs pipewire wireplumber pwvucontrol networkmanager \
    bluez blueman brightnessctl cava \
    kitty fish starship yazi fastfetch krabby zoxide fzf bat eza \
    grim slurp swappy wl-clipboard cliphist \
    nuroneko-theme papirus-dark arisu-cursor noto-sans jetbrains-mono-nerd noto-color-emoji \
    nwg-look kvantum qt5ct qt6ct awww
}

# Recommended daily apps excluding Browser & Music (fixed in Custom base)
profile_recommended_fixed_daily_apps() {
  printf '%s\n' nemo haruna evince qimgv file-roller obs-studio
}

profile_recommended_apps() {
  profile_minimal_apps
  profile_recommended_fixed_daily_apps
  printf '%s\n' firefox strawberry aeri
}

profile_full_apps() {
  profile_minimal_apps
  profile_recommended_fixed_daily_apps
  printf '%s\n' \
    firefox strawberry spotify \
    onlyoffice obsidian \
    gcc clang python nodejs bun rust \
    git gh cmake make ninja gdb lldb postgresql-client neovim vscode \
    docker docker-compose \
    artcraft-launcher \
    steam heroic \
    discord
}

# ---------------------------------------------------------------------------
# Custom Configurable Catalog Lists (strict caps enforced)
# ---------------------------------------------------------------------------
readonly -a CUSTOM_BROWSERS=(firefox zen-browser google-chrome brave)
readonly -a CUSTOM_OFFLINE_MUSIC=(strawberry deadbeef audacious cliamp)
readonly -a CUSTOM_ONLINE_MUSIC=(aeri spotify spicetify rustify)
readonly -a CUSTOM_OFFICE=(onlyoffice libreoffice)
readonly -a CUSTOM_NOTES=(obsidian)
readonly -a CUSTOM_DOWNLOAD=(mdm qbittorrent twindesk)
readonly -a CUSTOM_IDES=(vscode zed android-studio vscodium)
readonly -a CUSTOM_CREATIVE=(artcraft-launcher blender krita inkscape kdenlive)
readonly -a CUSTOM_GAMING=(steam heroic lutris bottles)
readonly -a CUSTOM_COMM=(serein telegram)

# Resolve final deduplicated application list for a profile
# Usage: resolve_profile_apps <minimal|recommended|full|custom> [custom_extra_ids...]
resolve_profile_apps() {
  local profile="$1"
  shift || true
  is_valid_profile "$profile" || return 1

  {
    case "$profile" in
      minimal)     profile_minimal_apps ;;
      recommended) profile_recommended_apps ;;
      full)        profile_full_apps ;;
      custom)
        profile_minimal_apps
        profile_recommended_fixed_daily_apps
        local item
        for item in "$@"; do
          [[ -n "$item" ]] && printf '%s\n' "$item"
        done
        ;;
    esac
  } | awk '!seen[$0]++'
}

# Validate mandatory components, exclusions, and strict caps
validate_profile_apps() {
  local profile="$1"
  shift || true
  local -a apps=("$@")
  local -A present=()
  local a req

  for a in "${apps[@]}"; do
    present["$a"]=1
  done

  # Mandatory across ALL profiles
  for req in sddm polkit-gnome bluez blueman swappy; do
    if [[ -z "${present[$req]:-}" ]]; then
      printf 'VALIDATION ERROR: mandatory component missing: %s\n' "$req" >&2
      return 1
    fi
  done

  # Signal is strictly excluded
  if [[ -n "${present[signal]:-}" ]]; then
    printf 'VALIDATION ERROR: excluded application present: signal\n' >&2
    return 1
  fi

  # Full Workstation replaces Aeri with Spotify
  if [[ "$profile" == "full" && -n "${present[aeri]:-}" ]]; then
    printf 'VALIDATION ERROR: full profile must use spotify instead of aeri\n' >&2
    return 1
  fi

  return 0
}

# ---------------------------------------------------------------------------
# Interactive Profile & Custom Selection Flow (steps 3-4)
# ---------------------------------------------------------------------------
show_profile_comparison() {
  printf '  Minimal     : Core Hyprland desktop + terminal + theming (no daily apps)\n'
  printf '  Recommended : Minimal + Nemo, Firefox, Haruna, Evince, qimgv, OBS, music\n'
  printf '  Full        : Workstation (dev, Docker, ArtCraft, Steam/Heroic, Discord)\n'
  printf '  Custom      : Recommended fixed base + configurable Browser/Music/Extras\n'
}

select_profile_flow() {
  ui_header "Installation Profile" "Choose a profile (all use one shared engine)."
  show_profile_comparison
  printf '\n'

  local pick=""
  pick=$(ui_choose "Profile:" \
    "Minimal Desktop" \
    "Recommended Desktop" \
    "Full Workstation" \
    "Custom Setup" \
    "Back") || return 1

  case "$pick" in
    "Minimal Desktop")     SELECTED_PROFILE="minimal" ;;
    "Recommended Desktop") SELECTED_PROFILE="recommended" ;;
    "Full Workstation")    SELECTED_PROFILE="full" ;;
    "Custom Setup")        SELECTED_PROFILE="custom" ;;
    *) return 1 ;;
  esac
  export SELECTED_PROFILE

  SELECTED_CUSTOM_APPS=()
  if [[ "$SELECTED_PROFILE" == "custom" ]]; then
    ui_header "Custom Setup" "Recommended core & daily apps are fixed."
    local b off on extra
    while IFS= read -r b; do [[ -n "$b" ]] && SELECTED_CUSTOM_APPS+=("$b"); done \
      < <(ui_multi_choose "Browser (optional, multi-select allowed):" "${CUSTOM_BROWSERS[@]}" || true)
    while IFS= read -r off; do [[ -n "$off" ]] && SELECTED_CUSTOM_APPS+=("$off"); done \
      < <(ui_multi_choose "Offline Music (optional):" "${CUSTOM_OFFLINE_MUSIC[@]}" || true)
    while IFS= read -r on; do [[ -n "$on" ]] && SELECTED_CUSTOM_APPS+=("$on"); done \
      < <(ui_multi_choose "Online Music (optional):" "${CUSTOM_ONLINE_MUSIC[@]}" || true)
    while IFS= read -r extra; do [[ -n "$extra" ]] && SELECTED_CUSTOM_APPS+=("$extra"); done \
      < <(ui_multi_choose "Additional Applications (optional):" \
        "${CUSTOM_OFFICE[@]}" "${CUSTOM_NOTES[@]}" "${CUSTOM_DOWNLOAD[@]}" \
        "${CUSTOM_IDES[@]}" "${CUSTOM_CREATIVE[@]}" "${CUSTOM_GAMING[@]}" \
        "${CUSTOM_COMM[@]}" || true)
  fi
  export SELECTED_CUSTOM_APPS
}
