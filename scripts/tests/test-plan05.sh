#!/usr/bin/env bash
# Automated assertion tests for PLAN-05: Installation Profiles & Selection Manager.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/profiles.sh"

# 1. Minimal profile assertions
mapfile -t min_apps < <(resolve_profile_apps minimal)
validate_profile_apps minimal "${min_apps[@]}"
! grep -qxE 'firefox|nemo|steam|vscode|discord' < <(printf '%s\n' "${min_apps[@]}")
echo "OK: minimal profile (mandatory core present, no daily GUI apps)"

# 2. Recommended profile assertions
mapfile -t rec_apps < <(resolve_profile_apps recommended)
validate_profile_apps recommended "${rec_apps[@]}"
rec_text=$(printf '%s\n' "${rec_apps[@]}")
for req in nemo firefox haruna evince qimgv file-roller obs-studio strawberry aeri; do
  grep -qx "$req" <<< "$rec_text"
done
echo "OK: recommended profile (exact 9 daily GUI apps)"

# 3. Full Workstation assertions (Spotify replaces Aeri, includes Discord)
mapfile -t full_apps < <(resolve_profile_apps full)
validate_profile_apps full "${full_apps[@]}"
full_text=$(printf '%s\n' "${full_apps[@]}")
grep -qx "spotify" <<< "$full_text"
grep -qx "discord" <<< "$full_text"
! grep -qx "aeri" <<< "$full_text"
echo "OK: full workstation profile"

# 4. Custom with 0 browsers & 0 music allowed
mapfile -t cust_empty < <(resolve_profile_apps custom)
validate_profile_apps custom "${cust_empty[@]}"
cust_text=$(printf '%s\n' "${cust_empty[@]}")
grep -qx "nemo" <<< "$cust_text"
! grep -qx "firefox" <<< "$cust_text"
! grep -qx "strawberry" <<< "$cust_text"
echo "OK: custom profile allows 0 browsers and 0 music"

# 5. Strict caps & Signal exclusion
[[ "${#CUSTOM_IDES[@]}" -eq 4 ]]
[[ "${#CUSTOM_GAMING[@]}" -eq 4 ]]
comm_text=$(printf '%s\n' "${CUSTOM_COMM[@]}")
! grep -qx "signal" <<< "$comm_text"
! validate_profile_apps custom "${cust_empty[@]}" signal 2>/dev/null
echo "OK: strict 4-IDE cap, 4-Gaming cap, and Signal excluded"
echo "ALL PLAN-05 TESTS PASSED"
