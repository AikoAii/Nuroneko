#!/usr/bin/env bash
set -euo pipefail

# Idempotent Tmux plugin installer following XDG_CONFIG_HOME.
PLUGIN_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/tmux/plugins"
DRY_RUN="${DRY_RUN:-false}"

clone_plugin() {
  local name="$1" url="$2" branch="${3:-}"
  local dest="$PLUGIN_DIR/$name"

  if [[ -d "$dest" ]]; then
    return 0
  fi

  if [[ "$DRY_RUN" == "true" ]]; then
    printf '[DRY-RUN] git clone %s -> %s\n' "$url" "$dest"
    return 0
  fi

  mkdir -p -- "$(dirname -- "$dest")"
  if [[ -n "$branch" ]]; then
    git clone --depth 1 -b "$branch" "$url" "$dest" >/dev/null 2>&1 || {
      printf 'WARN: Failed to clone tmux plugin %s\n' "$name" >&2
      return 1
    }
  else
    git clone --depth 1 "$url" "$dest" >/dev/null 2>&1 || {
      printf 'WARN: Failed to clone tmux plugin %s\n' "$name" >&2
      return 1
    }
  fi
}

command -v git >/dev/null 2>&1 || {
  printf 'ERROR: git is required to install tmux plugins\n' >&2
  exit 1
}

clone_plugin "catppuccin/tmux" "https://github.com/catppuccin/tmux.git" "v2.1.3" || true
clone_plugin "tmux-cpu" "https://github.com/tmux-plugins/tmux-cpu.git" || true
clone_plugin "tmux-battery" "https://github.com/tmux-plugins/tmux-battery.git" || true
