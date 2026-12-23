#!/usr/bin/env bash
# Automated tests for PLAN-04: System Information and Offline Documentation.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export ROOT_DIR

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/init/detect.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/detect-system.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/ui.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/system-info.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/docs-viewer.sh"

# 1. Verify read-only system info renders all required sections
info_out=$(NURONEKO_SKIP_NET_CHECK=true render_system_info)
for label in "Distribution" "Kernel" "Init system" "Session backend" "Active session" \
             "Display manager" "CPU" "RAM" "GPU" "Storage" "Network" "Privileges" \
             "Repo readiness" "Gaming readiness" "Audio / Portal"; do
  grep -q "$label" <<< "$info_out"
done
echo "OK: render_system_info includes all required fields"

# 2. Verify all 5 offline installer docs exist
for doc in overview.md profiles.md safety.md packages.md recovery.md; do
  [[ -r "$ROOT_DIR/docs/installer/$doc" ]]
done
echo "OK: all 5 offline docs exist"

# 3. Verify missing document fallback does not crash
NURONEKO_NO_GUM=1 ui_init
! NURONEKO_NO_GUM=1 open_installer_doc "nonexistent-doc.md" >/dev/null 2>&1
echo "OK: missing doc fallback handled safely"
echo "ALL PLAN-04 TESTS PASSED"
