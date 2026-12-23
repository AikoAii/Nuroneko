#!/usr/bin/env bash
# Mock tests for PLAN-02: 4-init adapters + read-only system detection snapshot.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/init/detect.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/init/common.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/detect-system.sh"

# 1. Test all 4 init adapters + disable_service in DRY_RUN
for init in systemd dinit openrc runit; do
  INIT_SYSTEM="$init" DRY_RUN="true" bash -c '
    set -euo pipefail
    source "$1/scripts/init/common.sh"
    load_init_backend
    for svc in dbus elogind networkmanager bluetooth sddm; do
      resolve_service_name "$svc" >/dev/null
    done
    declare -F service_exists >/dev/null
    declare -F service_enabled >/dev/null
    declare -F service_active >/dev/null
    declare -F enable_service >/dev/null
    declare -F disable_service >/dev/null
    disable_service sddm >/dev/null
    echo "OK: init adapter $INIT_SYSTEM"
  ' _ "$ROOT_DIR"
done

# 2. Test snapshot detection with simulated conflicts and blockers
NURONEKO_SKIP_NET_CHECK=true \
NURONEKO_MOCK_EUID=0 \
NURONEKO_MOCK_DISK_MB=512 \
NURONEKO_MOCK_DMS="gdm,lightdm" \
NURONEKO_MOCK_POLKITS="hyprpolkitagent" \
  detect_system_snapshot

[[ "$(snapshot_get is_root)" == "true" ]]
[[ "$(snapshot_get competing_dms)" == "gdm,lightdm" ]]
[[ "$(snapshot_get competing_polkits)" == "hyprpolkitagent" ]]
[[ "$(snapshot_count_level blocker)" -ge 2 ]]
[[ "$(snapshot_count_level conflict)" -ge 2 ]]
echo "OK: blocker & conflict classification"

# 3. Test unsupported distro (e.g. Ubuntu) produces a distro blocker
tmp_os_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_os_dir"' EXIT

cat > "$tmp_os_dir/os-release-ubuntu" <<'EOF'
ID=ubuntu
ID_LIKE=debian
PRETTY_NAME="Ubuntu 24.04 LTS"
EOF

NURONEKO_OS_RELEASE_FILE="$tmp_os_dir/os-release-ubuntu" \
NURONEKO_SKIP_NET_CHECK=true \
NURONEKO_MOCK_EUID=1000 \
NURONEKO_MOCK_DISK_MB=10000 \
  detect_system_snapshot

[[ "$(snapshot_get distro)" == "ubuntu" ]]
[[ "$(snapshot_count_level blocker)" -ge 1 ]]
echo "OK: unsupported distro (ubuntu) produces blocker"

# 4. Test clean snapshot output on simulated Arch environment
cat > "$tmp_os_dir/os-release-arch" <<'EOF'
ID=arch
PRETTY_NAME="Arch Linux"
EOF

NURONEKO_OS_RELEASE_FILE="$tmp_os_dir/os-release-arch" \
NURONEKO_SKIP_NET_CHECK=true \
NURONEKO_MOCK_EUID=1000 \
NURONEKO_MOCK_DISK_MB=10000 \
  detect_system_snapshot

[[ "$(snapshot_get distro)" == "arch" ]]
[[ "$(snapshot_get is_root)" == "false" ]]
[[ "$(snapshot_count_level blocker)" -eq 0 ]]
echo "OK: clean snapshot (0 blockers on simulated Arch)"
echo "ALL PLAN-02 TESTS PASSED"
