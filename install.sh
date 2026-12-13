#!/usr/bin/env bash
# Nuroneko V2 — Modular Multi-Init Installer (Arch systemd, Artix dinit/OpenRC/runit)
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly ROOT_DIR
export ROOT_DIR

export DRY_RUN="${DRY_RUN:-false}"
export DEPLOY_MODE="${DEPLOY_MODE:-copy}"
export NON_INTERACTIVE="${NON_INTERACTIVE:-false}"

export INSTALLED_PACKAGES=0
export DEPLOYED_CONFIGS=0
export DEPLOYED_ASSETS=0
export BACKED_UP_ITEMS=0
export ENABLED_SERVICES=0
export INSTALL_WARNINGS=0
export BACKUP_LOCATION=""

RUN_DOCTOR=false
OPT_PACKAGES=false
OPT_CONFIGS=false
OPT_ASSETS=false
OPT_SYSTEM=false
OPT_SERVICES=false

show_help() {
  cat <<'EOF'
Nuroneko V2 Installer

Usage: ./install.sh [options] [doctor]

Commands:
  doctor             Run system & deployment diagnostics

Options:
  --dry-run          Simulate installation without modifying the system
  --symlink          Deploy configs and assets as symlinks
  --non-interactive  Run full installation without prompts
  -h, --help         Show this help message
EOF
}

for arg in "$@"; do
  case "$arg" in
    doctor)            RUN_DOCTOR=true ;;
    --dry-run)         export DRY_RUN=true ;;
    --symlink)         export DEPLOY_MODE="symlink" ;;
    --non-interactive) export NON_INTERACTIVE=true ;;
    -h|--help)         show_help; exit 0 ;;
    *)
      printf 'Unknown option: %s\n' "$arg" >&2
      show_help >&2
      exit 2
      ;;
  esac
done

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/lib.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/init/detect.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/init/common.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/checks.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/detect-distro.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/install-packages.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/backup.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/deploy-configs.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/build-tools.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/deploy-assets.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/services.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/validate.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/doctor.sh"

on_error() {
  local rc=$?
  printf '%b[ERROR]%b Installation failed (exit %d).\n' "$RED" "$NC" "$rc" >&2
  if [[ "${DRY_RUN:-false}" != "true" ]]; then
    rollback_backup || true
  fi
  exit "$rc"
}
trap on_error ERR

if [[ "$RUN_DOCTOR" == true ]]; then
  run_doctor
  exit 0
fi

run_checks
detect_distro
detect_init

if [[ "$NON_INTERACTIVE" == true ]]; then
  OPT_PACKAGES=true
  OPT_CONFIGS=true
  OPT_ASSETS=true
  OPT_SYSTEM=true
  OPT_SERVICES=true
else
  printf '\nTarget: %s (%s)\n' "${DISTRO_NAME:-Linux}" "${INIT_SYSTEM:-unknown}"
  printf '1) Full Setup (Packages + Configs + Assets + System/SDDM + Services)\n'
  printf '2) Configs & Assets Only\n'
  printf '3) Custom\n'
  printf '4) Exit\n'
  read -rp 'Choice [1-4]: ' choice
  case "$choice" in
    1) OPT_PACKAGES=true; OPT_CONFIGS=true; OPT_ASSETS=true; OPT_SYSTEM=true; OPT_SERVICES=true ;;
    2) OPT_CONFIGS=true; OPT_ASSETS=true ;;
    3)
      read -rp 'Install packages? [y/N]: ' p && [[ "$p" =~ ^[Yy]$ ]] && OPT_PACKAGES=true
      read -rp 'Deploy configs? [Y/n]: ' c && [[ ! "$c" =~ ^[Nn]$ ]] && OPT_CONFIGS=true
      read -rp 'Deploy assets? [Y/n]: ' a && [[ ! "$a" =~ ^[Nn]$ ]] && OPT_ASSETS=true
      read -rp 'Install SDDM/system files? [y/N]: ' s && [[ "$s" =~ ^[Yy]$ ]] && OPT_SYSTEM=true
      read -rp 'Enable system services? [y/N]: ' v && [[ "$v" =~ ^[Yy]$ ]] && OPT_SERVICES=true
      ;;
    *) info "Cancelled."; exit 0 ;;
  esac
fi

if [[ "$OPT_PACKAGES" == true ]]; then
  install_packages
fi
if [[ "$OPT_CONFIGS" == true ]]; then
  backup_configs
  deploy_configs
  build_rust_tools
  if [[ -x "$ROOT_DIR/scripts/tmux.sh" ]]; then
    DRY_RUN="$DRY_RUN" bash "$ROOT_DIR/scripts/tmux.sh"
  fi
fi
if [[ "$OPT_ASSETS" == true ]]; then
  deploy_assets
fi
if [[ "$OPT_SYSTEM" == true ]]; then
  DRY_RUN="$DRY_RUN" bash "$ROOT_DIR/scripts/system.sh"
fi
if [[ "$OPT_SERVICES" == true ]]; then
  enable_services
fi

validate_installation

step "Installation Summary"
printf '  Distro / Init    : %s / %s\n' "${DISTRO:-unknown}" "${INIT_SYSTEM:-unknown}"
printf '  Packages         : %d\n' "$INSTALLED_PACKAGES"
printf '  Backed up items  : %d\n' "$BACKED_UP_ITEMS"
printf '  Deployed configs : %d\n' "$DEPLOYED_CONFIGS"
printf '  Deployed assets  : %d\n' "$DEPLOYED_ASSETS"
printf '  Enabled services : %d\n' "$ENABLED_SERVICES"
printf '  Warnings         : %d\n' "$INSTALL_WARNINGS"
[[ -n "$BACKUP_LOCATION" ]] && printf '  Backup path      : %s\n' "$BACKUP_LOCATION"
ok "Done!"
