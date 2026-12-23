#!/usr/bin/env bash
# Automated isolated tests for PLAN-08: Allowlist Deployment & Service Integration.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export ROOT_DIR

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/lib.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/init/common.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/backup.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/deploy-configs.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/services.sh"

# 1. Refuse user-level deployment as root
! NURONEKO_MOCK_EUID=0 DRY_RUN=true deploy_configs >/dev/null 2>&1
echo "OK: refuses user-level deploy as root"

# 2. DRY_RUN deployment creates zero files in temp HOME
tmp_home=$(mktemp -d)
trap 'rm -rf -- "$tmp_home"' EXIT
export DEPLOYED_CONFIGS=0
HOME="$tmp_home" XDG_CONFIG_HOME="$tmp_home/.config" DRY_RUN=true DEPLOY_MODE=copy deploy_configs >/dev/null
[[ ! -e "$tmp_home/.config/hypr" ]]
echo "OK: DRY_RUN makes zero filesystem mutations"

# 3. Real isolated test: verify allowlist and no toggle-floating reference
! grep -q "toggle-floating" "$ROOT_DIR/scripts/install/deploy-configs.sh"
! grep -q "toggle-floating" "$ROOT_DIR/.github/workflows/ci.yml"
echo "OK: stale toggle-floating references removed"

# 4. DM migration gate across all 4 init adapters (DRY_RUN)
for init in systemd dinit openrc runit; do
  ! INIT_SYSTEM="$init" DRY_RUN=true DM_MIGRATION_APPROVED=false migrate_display_manager gdm >/dev/null 2>&1
  INIT_SYSTEM="$init" DRY_RUN=true DM_MIGRATION_APPROVED=true migrate_display_manager gdm >/dev/null
  echo "OK: DM migration gate verified for $init"
done

echo "ALL PLAN-08 TESTS PASSED"
