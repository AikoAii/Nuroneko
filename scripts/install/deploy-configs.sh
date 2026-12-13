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

  local config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
  local bin_dir="$HOME/.local/bin"
  local lib_dir="$HOME/.local/lib"
  ensure_dir "$config_home"
  ensure_dir "$bin_dir"
  ensure_dir "$lib_dir"

  local src name
  for src in "$ROOT_DIR/config"/*; do
    [[ -e "$src" ]] || continue
    name=$(basename "$src")
    deploy_item "$src" "$config_home/$name"
  done

  for src in "$ROOT_DIR/local/bin"/*; do
    [[ -e "$src" ]] || continue
    name=$(basename "$src")
    case "$name" in
      media-title|sysinfo|waybar-theme-refresh)
        warn "Excluded unverified ELF binary: $name"
        continue
        ;;
      bar-info|cavbar.sh|power-profile|sys-level|rofi-menu)
        warn "Excluded script with known upstream/shebang issues: $name"
        continue
        ;;
    esac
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
