#!/usr/bin/env bash
# Install official repository and AUR packages from Nuroneko V2 manifests.

read_manifest() {
  local file="$1" line
  [[ -f "$file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -n "$line" ]] && printf '%s\n' "$line"
  done < "$file"
}

install_aur_with_makepkg() {
  local pkg="$1" tmp_dir
  [[ ${EUID:-$(id -u)} -ne 0 ]] || { warn "Refusing makepkg as root for $pkg"; return 1; }
  tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/nuroneko-aur.XXXXXX") || return 1

  if ! git clone --depth 1 "https://aur.archlinux.org/${pkg}.git" "$tmp_dir/$pkg" >/dev/null 2>&1; then
    rm -rf -- "$tmp_dir"
    return 1
  fi

  (cd "$tmp_dir/$pkg" && makepkg -si --needed --noconfirm)
  local rc=$?
  rm -rf -- "$tmp_dir"
  return "$rc"
}

install_packages() {
  step "Installing packages"
  local priv
  priv=$(init_priv_cmd) || return 1

  local -a manifests=("$ROOT_DIR/packages/common-repo.txt")
  if [[ "${DISTRO:-}" == "arch" ]]; then
    manifests+=("$ROOT_DIR/packages/arch-repo.txt")
  else
    manifests+=("$ROOT_DIR/packages/artix-repo.txt")
  fi
  if [[ "${INIT_SYSTEM:-}" != "systemd" ]]; then
    manifests+=("$ROOT_DIR/packages/nonsystemd-common.txt")
  fi
  manifests+=("$ROOT_DIR/packages/init/${INIT_SYSTEM}.txt")

  local -a repo_pkgs=()
  local m
  for m in "${manifests[@]}"; do
    while IFS= read -r pkg; do
      repo_pkgs+=("$pkg")
    done < <(read_manifest "$m")
  done

  if (( ${#repo_pkgs[@]} > 0 )); then
    info "Official packages (${#repo_pkgs[@]}): pacman -S --needed"
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
      printf '[DRY-RUN] %s pacman -S --needed --noconfirm (%d packages)\n' "${priv:-root}" "${#repo_pkgs[@]}"
    else
      ${priv:+$priv} pacman -S --needed --noconfirm "${repo_pkgs[@]}" || {
        error "Failed to install official packages"
        return 1
      }
    fi
    ((INSTALLED_PACKAGES += ${#repo_pkgs[@]})) || true
  fi

  local -a aur_pkgs=()
  while IFS= read -r pkg; do
    aur_pkgs+=("$pkg")
  done < <(read_manifest "$ROOT_DIR/packages/common-aur.txt")

  (( ${#aur_pkgs[@]} > 0 )) || return 0

  local helper=""
  if command -v paru >/dev/null 2>&1; then
    helper="paru"
  elif command -v yay >/dev/null 2>&1; then
    helper="yay"
  fi

  if [[ -n "$helper" ]]; then
    info "AUR packages (${#aur_pkgs[@]}) via $helper"
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
      printf '[DRY-RUN] %s -S --needed --noconfirm (%d packages)\n' "$helper" "${#aur_pkgs[@]}"
    else
      "$helper" -S --needed --noconfirm "${aur_pkgs[@]}" || warn "Some AUR packages failed"
    fi
    ((INSTALLED_PACKAGES += ${#aur_pkgs[@]})) || true
  else
    info "No AUR helper found; building ${#aur_pkgs[@]} AUR package(s) via makepkg"
    local pkg
    for pkg in "${aur_pkgs[@]}"; do
      if [[ "${DRY_RUN:-false}" == "true" ]]; then
        printf '[DRY-RUN] makepkg -si %s\n' "$pkg"
      else
        install_aur_with_makepkg "$pkg" || warn "makepkg failed for $pkg"
      fi
      ((INSTALLED_PACKAGES++)) || true
    done
  fi
}
