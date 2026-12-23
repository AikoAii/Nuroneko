#!/usr/bin/env bash
# Nuroneko Installer — Unified Gum TUI & CLI Fallback layer (PLAN-03).
# Editorial, minimal, left-aligned, 80x24 TTY-safe, no Nerd Font dependency.

# Catppuccin Mocha palette (degrades gracefully on limited terminals)
export UI_HEX_LAVENDER="#b4befe"
export UI_HEX_TEXT="#cdd6f4"
export UI_HEX_SUBTEXT="#a6adc8"
export UI_HEX_RED="#f38ba8"
export UI_HEX_YELLOW="#f9e2af"
export UI_HEX_GREEN="#a6e3a1"

# Active UI mode: "gum" or "cli"
export UI_MODE="cli"

ui_supports_color() {
  [[ -t 1 && "${NO_COLOR:-}" == "" && "${TERM:-dumb}" != "dumb" ]]
}

ui_use_gum() {
  [[ "${UI_MODE:-cli}" == "gum" && "${NURONEKO_NO_GUM:-0}" != "1" ]] && command -v gum >/dev/null 2>&1
}

ui_init() {
  if [[ "${NURONEKO_NO_GUM:-0}" == "1" ]]; then
    UI_MODE="cli"
  elif command -v gum >/dev/null 2>&1 && [[ -t 0 && -t 1 ]]; then
    UI_MODE="gum"
  else
    UI_MODE="cli"
  fi
  export UI_MODE

  if ui_supports_color; then
    UI_C_ACCENT='\033[1;35m'
    UI_C_DIM='\033[2m'
    UI_C_OK='\033[32m'
    UI_C_WARN='\033[33m'
    UI_C_ERR='\033[31m'
    UI_C_NC='\033[0m'
  else
    UI_C_ACCENT=''
    UI_C_DIM=''
    UI_C_OK=''
    UI_C_WARN=''
    UI_C_ERR=''
    UI_C_NC=''
  fi
}

ui_restore_terminal() {
  if [[ -t 1 ]]; then
    tput cnorm >/dev/null 2>&1 || true
    stty echo >/dev/null 2>&1 || true
  fi
}

ui_install_traps() {
  trap 'ui_restore_terminal' EXIT
  trap 'ui_restore_terminal; printf "\nCancelled.\n"; exit "${EXIT_CANCELLED:-130}"' INT TERM
}

# Bootstrap prompt when gum is not installed.
# Options: 1) Install gum via pacman  2) Continue in basic CLI mode  3) Exit
ui_bootstrap_gum() {
  if [[ "${NURONEKO_NO_GUM:-0}" == "1" ]]; then
    UI_MODE="cli"
    return 0
  fi
  if command -v gum >/dev/null 2>&1; then
    UI_MODE="gum"
    return 0
  fi

  ui_header "Setup" "Interactive UI (gum) is not installed."
  printf '1) Install gum via pacman\n'
  printf '2) Continue in basic CLI mode\n'
  printf '3) Exit\n'

  local choice=""
  if ! read -r -p 'Choice [1-3]: ' choice; then
    UI_MODE="cli"
    return 0
  fi

  case "$choice" in
    1)
      if [[ "${DRY_RUN:-false}" == "true" ]]; then
        printf '[DRY-RUN] pacman -S --needed gum\n'
        UI_MODE="cli"
        return 0
      fi
      local priv=""
      if command -v init_priv_cmd >/dev/null 2>&1; then
        priv=$(init_priv_cmd) || { UI_MODE="cli"; return 0; }
      elif command -v sudo >/dev/null 2>&1; then
        priv="sudo"
      elif command -v doas >/dev/null 2>&1; then
        priv="doas"
      fi
      if ${priv:+$priv} pacman -S --needed gum; then
        UI_MODE="gum"
      else
        ui_notice "Could not install gum; continuing in basic CLI mode."
        UI_MODE="cli"
      fi
      ;;
    2)
      UI_MODE="cli"
      ;;
    *)
      printf 'Exited.\n'
      exit 0
      ;;
  esac
}

# Editorial left-aligned header, safe for 80x24 TTYs, no Nerd Fonts
ui_header() {
  local title="${1:-}" subtitle="${2:-}"
  printf '\n'
  if ui_use_gum; then
    gum style --foreground "$UI_HEX_LAVENDER" --bold "NURONEKO"
    gum style --foreground "$UI_HEX_SUBTEXT" "Linux Desktop Environment"
    gum style --foreground "$UI_HEX_SUBTEXT" --italic "A simple way to build your Linux desktop."
    printf '\n'
    [[ -n "$title" ]] && gum style --foreground "$UI_HEX_TEXT" --bold "$title"
    [[ -n "$subtitle" ]] && gum style --foreground "$UI_HEX_SUBTEXT" "$subtitle"
  else
    printf '%bNURONEKO%b\n' "$UI_C_ACCENT" "$UI_C_NC"
    printf '%bLinux Desktop Environment%b\n' "$UI_C_DIM" "$UI_C_NC"
    printf '%bA simple way to build your Linux desktop.%b\n' "$UI_C_DIM" "$UI_C_NC"
    printf '\n'
    [[ -n "$title" ]] && printf '%s\n' "$title"
    [[ -n "$subtitle" ]] && printf '%b%s%b\n' "$UI_C_DIM" "$subtitle" "$UI_C_NC"
  fi
  printf '\n'
}

ui_notice() {
  local msg="$1"
  if ui_use_gum; then
    gum style --foreground "$UI_HEX_YELLOW" "Note: $msg"
  else
    printf '%bNote:%b %s\n' "$UI_C_WARN" "$UI_C_NC" "$msg"
  fi
}

ui_ok() {
  local msg="$1"
  if ui_use_gum; then
    gum style --foreground "$UI_HEX_GREEN" "OK: $msg"
  else
    printf '%bOK:%b %s\n' "$UI_C_OK" "$UI_C_NC" "$msg"
  fi
}

ui_error() {
  local msg="$1"
  if ui_use_gum; then
    gum style --foreground "$UI_HEX_RED" "Error: $msg" >&2
  else
    printf '%bError:%b %s\n' "$UI_C_ERR" "$UI_C_NC" "$msg" >&2
  fi
}

# Single-select menu: prints selected item to stdout; returns non-zero on Esc/cancel
ui_choose() {
  local prompt="$1"
  shift
  local -a options=("$@")
  (( ${#options[@]} > 0 )) || return 1

  if ui_use_gum; then
    gum choose --header "$prompt" \
      --cursor.foreground "$UI_HEX_LAVENDER" \
      --selected.foreground "$UI_HEX_LAVENDER" \
      "${options[@]}"
    return $?
  fi

  printf '%s\n' "$prompt" >&2
  local i=1 opt
  for opt in "${options[@]}"; do
    printf '  %d) %s\n' "$i" "$opt" >&2
    ((i++))
  done

  local reply=""
  read -r -p "Select [1-${#options[@]}] (q to cancel): " reply || return 1
  [[ "$reply" == "q" || "$reply" == "Q" || -z "$reply" ]] && return 1
  if [[ "$reply" =~ ^[0-9]+$ ]] && (( reply >= 1 && reply <= ${#options[@]} )); then
    printf '%s\n' "${options[$((reply - 1))]}"
    return 0
  fi
  return 1
}

# Multi-select menu: prints selected items one per line
ui_multi_choose() {
  local prompt="$1"
  shift
  local -a options=("$@")
  (( ${#options[@]} > 0 )) || return 0

  if ui_use_gum; then
    gum choose --no-limit --header "$prompt" \
      --cursor.foreground "$UI_HEX_LAVENDER" \
      --selected.foreground "$UI_HEX_LAVENDER" \
      "${options[@]}"
    return $?
  fi

  printf '%s\n' "$prompt" >&2
  local i=1 opt
  for opt in "${options[@]}"; do
    printf '  %d) %s\n' "$i" "$opt" >&2
    ((i++))
  done
  printf 'Enter numbers separated by spaces (or empty for none): ' >&2
  local line="" tok
  read -r line || return 1
  [[ -z "$line" ]] && return 0
  for tok in $line; do
    if [[ "$tok" =~ ^[0-9]+$ ]] && (( tok >= 1 && tok <= ${#options[@]} )); then
      printf '%s\n' "${options[$((tok - 1))]}"
    fi
  done
}

ui_confirm() {
  local prompt="$1"
  if ui_use_gum; then
    gum confirm "$prompt" \
      --selected.background "$UI_HEX_LAVENDER"
    return $?
  fi

  local reply=""
  read -r -p "$prompt [y/N]: " reply || return 1
  [[ "$reply" =~ ^[Yy]$ ]]
}

# Pager fallback chain: gum pager -> less -> more -> cat
ui_pager() {
  local file="$1"
  if [[ ! -r "$file" ]]; then
    ui_error "Document not found or unreadable: $file"
    return 1
  fi
  if ui_use_gum; then
    gum pager < "$file"
  elif command -v less >/dev/null 2>&1; then
    less "$file"
  elif command -v more >/dev/null 2>&1; then
    more "$file"
  else
    cat "$file"
  fi
}

ui_spinner() {
  local title="$1"
  shift
  if ui_use_gum; then
    gum spin --spinner dot --spinner.foreground "$UI_HEX_LAVENDER" --title "$title" -- "$@"
  else
    printf '%s...\n' "$title"
    "$@"
  fi
}

ui_welcome_menu() {
  ui_header "Welcome" "Select an action to continue."
  ui_choose "Menu:" \
    "Start Installation" \
    "System Information" \
    "Documentation" \
    "Exit"
}
