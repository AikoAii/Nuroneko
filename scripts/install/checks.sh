#!/usr/bin/env bash
# Pre-flight environment and repository checks.

run_checks() {
  step "Pre-flight checks"

  if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    error "Do not run this installer as root (makepkg and user configs require non-root)."
    return 1
  fi
  [[ "$OSTYPE" == linux* ]] || { error "Unsupported OS: $OSTYPE"; return 1; }

  local cmd
  for cmd in bash git grep sed find ln mkdir chmod mv cp rm install readlink pacman; do
    command -v "$cmd" >/dev/null 2>&1 || { error "Missing required command: $cmd"; return 1; }
  done

  if ! command -v sudo >/dev/null 2>&1 && ! command -v doas >/dev/null 2>&1; then
    error "Neither sudo nor doas found."
    return 1
  fi

  local dir
  for dir in config local assets packages scripts system; do
    [[ -d "$ROOT_DIR/$dir" ]] || { error "Missing repository directory: $ROOT_DIR/$dir"; return 1; }
  done

  ok "Pre-flight checks passed"
}
