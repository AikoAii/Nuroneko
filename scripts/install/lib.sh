#!/usr/bin/env bash
# Shared logging, dry-run, and filesystem helpers for Nuroneko V2 installer.

if [[ -t 1 ]]; then
  RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
  BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
else
  RED=''; GREEN=''; YELLOW=''; BLUE=''; CYAN=''; BOLD=''; NC=''
fi

info()  { printf '%b[INFO]%b    %s\n' "$BLUE" "$NC" "$*"; }
ok()    { printf '%b[OK]%b      %s\n' "$GREEN" "$NC" "$*"; }
warn()  { ((INSTALL_WARNINGS++)) || true; printf '%b[WARN]%b    %s\n' "$YELLOW" "$NC" "$*" >&2; }
error() { printf '%b[ERROR]%b   %s\n' "$RED" "$NC" "$*" >&2; return 1; }
step()  { printf '\n%b==> %s%b\n' "${BOLD}${CYAN}" "$*" "$NC"; }

dry_cmd() {
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '%b[DRY-RUN]%b %s\n' "$CYAN" "$NC" "$*"
    return 0
  fi
  "$@"
}

ensure_dir() {
  local dir="$1"
  [[ -d "$dir" ]] && return 0
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '%b[DRY-RUN]%b mkdir -p %s\n' "$CYAN" "$NC" "$dir"
    return 0
  fi
  mkdir -p -- "$dir"
}

safe_symlink() {
  local src="$1" dst="$2"
  [[ -e "$src" || -L "$src" ]] || { error "Symlink source missing: $src"; return 1; }
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    warn "Target exists and is not a symlink, skipping: $dst"
    return 1
  fi
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    printf '%b[DRY-RUN]%b ln -sfn %s %s\n' "$CYAN" "$NC" "$src" "$dst"
    return 0
  fi
  ln -sfn -- "$src" "$dst"
}
