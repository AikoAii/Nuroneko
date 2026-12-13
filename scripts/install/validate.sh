#!/usr/bin/env bash
# Post-install validation.

validate_installation() {
  step "Validating installation"

  local config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
  local data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
  local dir

  for dir in "$config_home" "$HOME/.local/bin" "$data_home/icons" "$data_home/wallpapers"; do
    [[ -d "$dir" ]] && ok "Exists: $dir" || warn "Missing: $dir"
  done

  local broken=0 link
  if [[ -d "$config_home" ]]; then
    while IFS= read -r -d '' link; do
      if [[ -L "$link" && ! -e "$link" ]]; then
        warn "Broken symlink: $link"
        ((broken++)) || true
      fi
    done < <(find "$config_home" -xtype l -print0 2>/dev/null)
  fi
  (( broken == 0 )) && ok "No broken symlinks in $config_home"

  if [[ -d "$HOME/.local/bin" ]]; then
    local f
    while IFS= read -r -d '' f; do
      [[ -x "$f" ]] || warn "Not executable: $f"
    done < <(find "$HOME/.local/bin" -maxdepth 1 -type f -print0 2>/dev/null)
  fi
}
