#!/usr/bin/env bash
# Deploy config/ and local/ into XDG_CONFIG_HOME and ~/.local.

deploy_item() {
  local src="$1" dst="$2" mode="${DEPLOY_MODE:-copy}"
  if [[ "$mode" == "symlink" ]]; then
    safe_symlink "$src" "$dst" && ((DEPLOYED_CONFIGS++)) || true
    return 0
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    warn "Target exists, skipping: $dst"
    return 0
  fi
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '[DRY-RUN] cp -r %s %s\n' "$src" "$dst"
  else
    cp -R -- "$src" "$dst" || { error "Failed to copy $src -> $dst"; return 1; }
  fi
  ((DEPLOYED_CONFIGS++)) || true
}

deploy_configs() {
  step "Deploying configurations (mode: ${DEPLOY_MODE:-copy})"

  if [[ "${NURONEKO_MOCK_EUID:-${EUID:-$(id -u)}}" -eq 0 ]]; then
    error "Refusing user-level configuration deployment as root."
    return 1
  fi

  local config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
  local bin_dir="$HOME/.local/bin"
  local lib_dir="$HOME/.local/lib"
  ensure_dir "$config_home"
  ensure_dir "$bin_dir"
  ensure_dir "$lib_dir"

  # Explicit allowlist prevents deploying gitignored local/runtime artifacts
  # (e.g. fish_variables, lua/local.lua, palette.json, nuroneko-dynamic.css, mako/colors, yazi/plugins/).
  local -a config_allowlist=(
    btop
    cava
    fastfetch
    fish
    hypr
    kitty
    mako
    nuroneko
    nvim
    rofi
    starship.toml
    swaync
    tmux
    waybar
    wlogout
    yazi
  )

  local src name
  for name in "${config_allowlist[@]}"; do
    src="$ROOT_DIR/config/$name"
    [[ -e "$src" ]] || continue
    deploy_item "$src" "$config_home/$name"
  done

  local -a bin_allowlist=(
    bar-info
    cavbar.sh
    net-ctl
    power-profile
    rofi-menu
    screenshot
    sys-level
    wallpaper
  )

  for name in "${bin_allowlist[@]}"; do
    src="$ROOT_DIR/local/bin/$name"
    [[ -f "$src" ]] || { warn "Missing allowlisted script: $name"; continue; }
    deploy_item "$src" "$bin_dir/$name"
    if [[ "${DRY_RUN:-false}" != "true" && -f "$bin_dir/$name" ]]; then
      chmod +x "$bin_dir/$name" || true
    fi
  done

  if [[ -f "$ROOT_DIR/scripts/helpers/safe-suspend" ]]; then
    deploy_item "$ROOT_DIR/scripts/helpers/safe-suspend" "$bin_dir/safe-suspend"
    if [[ "${DRY_RUN:-false}" != "true" && -f "$bin_dir/safe-suspend" ]]; then
      chmod +x "$bin_dir/safe-suspend" || true
    fi
  fi

  if [[ -d "$ROOT_DIR/local/lib/nuroneko" ]]; then
    deploy_item "$ROOT_DIR/local/lib/nuroneko" "$lib_dir/nuroneko"
  fi

  ok "Deployed $DEPLOYED_CONFIGS configuration item(s)"
}
