#!/usr/bin/env bash
# Deploy cursor themes and wallpapers into XDG_DATA_HOME.

deploy_assets() {
  step "Deploying assets"

  local data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
  local icons_dest="$data_home/icons"
  local walls_dest="$data_home/wallpapers"
  ensure_dir "$icons_dest"
  ensure_dir "$walls_dest"

  local src name dst
  if [[ -d "$ROOT_DIR/assets/cursors" ]]; then
    for src in "$ROOT_DIR/assets/cursors"/*; do
      [[ -e "$src" ]] || continue
      name=$(basename "$src")
      dst="$icons_dest/$name"
      if [[ "${DEPLOY_MODE:-copy}" == "symlink" ]]; then
        safe_symlink "$src" "$dst" && ((DEPLOYED_ASSETS++)) || true
      elif [[ -e "$dst" || -L "$dst" ]]; then
        warn "Cursor theme exists, skipping: $name"
      else
        dry_cmd cp -r -- "$src" "$dst" && ((DEPLOYED_ASSETS++)) || true
      fi
    done
  fi

  if [[ -d "$ROOT_DIR/assets/wallpapers" ]]; then
    for src in "$ROOT_DIR/assets/wallpapers"/*; do
      [[ -e "$src" ]] || continue
      name=$(basename "$src")
      dst="$walls_dest/$name"
      if [[ "${DEPLOY_MODE:-copy}" == "symlink" ]]; then
        safe_symlink "$src" "$dst" && ((DEPLOYED_ASSETS++)) || true
      elif [[ -e "$dst" || -L "$dst" ]]; then
        warn "Wallpaper exists, skipping: $name"
      else
        dry_cmd cp -- "$src" "$dst" && ((DEPLOYED_ASSETS++)) || true
      fi
    done

    local default_wall="$walls_dest/7.png"
    local current_link="$walls_dest/current"
    if [[ ! -e "$current_link" && ! -L "$current_link" ]]; then
      if [[ "${DRY_RUN:-false}" == "true" ]]; then
        printf '[DRY-RUN] ln -sfn %s %s\n' "$default_wall" "$current_link"
      elif [[ -f "$default_wall" ]]; then
        ln -sfn -- "$default_wall" "$current_link"
        ok "Default wallpaper set: 1.png"
      fi
    else
      info "Existing wallpaper selection preserved: $current_link"
    fi
  fi

  ok "Deployed $DEPLOYED_ASSETS asset(s)"
}
