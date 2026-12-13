#!/usr/bin/env bash
# Backup existing user configurations and provide rollback on failure.

backup_configs() {
  step "Backing up existing configurations"

  local backup_base="${XDG_DATA_HOME:-$HOME/.local/share}/nuroneko/backups"
  local stamp
  stamp=$(date +%Y-%m-%d_%H-%M-%S)
  local backup_dir="$backup_base/$stamp"

  local -a targets=()
  local src name
  local config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

  if [[ -d "$ROOT_DIR/config" ]]; then
    for src in "$ROOT_DIR/config"/*; do
      [[ -e "$src" ]] || continue
      name=$(basename "$src")
      targets+=("$config_home/$name")
    done
  fi

  if [[ -d "$ROOT_DIR/local/bin" ]]; then
    for src in "$ROOT_DIR/local/bin"/*; do
      [[ -e "$src" ]] || continue
      name=$(basename "$src")
      targets+=("$HOME/.local/bin/$name")
    done
  fi

  [[ -d "$ROOT_DIR/local/lib/nuroneko" ]] && targets+=("$HOME/.local/lib/nuroneko")

  local count=0 target
  for target in "${targets[@]}"; do
    [[ -e "$target" || -L "$target" ]] || continue
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
      printf '[DRY-RUN] mv %s -> %s/\n' "$target" "$backup_dir"
      ((count++)) || true
      continue
    fi
    ensure_dir "$backup_dir"
    if mv -- "$target" "$backup_dir/"; then
      ((count++)) || true
      ((BACKED_UP_ITEMS++)) || true
      printf '%s\n' "$target" >> "$backup_dir/RESTORE_PATHS.txt"
    else
      error "Failed to backup $target"
      return 1
    fi
  done

  if (( count > 0 )) && [[ "${DRY_RUN:-false}" != "true" ]]; then
    export BACKUP_LOCATION="$backup_dir"
    ok "Backed up $count item(s) to $backup_dir"
  else
    export BACKUP_LOCATION=""
    info "No existing targets required backup ($count simulated)"
  fi
}

rollback_backup() {
  local backup_dir="${BACKUP_LOCATION:-}"
  [[ -n "$backup_dir" && -d "$backup_dir" && -r "$backup_dir/RESTORE_PATHS.txt" ]] || return 0
  [[ "${DRY_RUN:-false}" == "true" ]] && return 0

  warn "Rolling back from backup: $backup_dir"
  local orig base
  while IFS= read -r orig; do
    [[ -n "$orig" ]] || continue
    base=$(basename "$orig")
    if [[ -e "$backup_dir/$base" || -L "$backup_dir/$base" ]]; then
      rm -rf -- "$orig"
      mv -- "$backup_dir/$base" "$orig" || warn "Failed to restore $orig"
    fi
  done < "$backup_dir/RESTORE_PATHS.txt"
}
