#!/usr/bin/env bash
# Automated validation tests for PLAN-06: Application Catalog & Package Metadata.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export ROOT_DIR

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/profiles.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/catalog.sh"

# 1. Validate catalog schema
catalog_validate
echo "OK: catalog schema valid (unique IDs, 13 columns, valid enums, no Signal)"

# 2. Verify every app emitted by all 4 profiles + Custom arrays resolves in catalog
missing=0
for app in $(
  {
    profile_minimal_apps
    profile_recommended_apps
    profile_full_apps
    printf '%s\n' "${CUSTOM_BROWSERS[@]}" "${CUSTOM_OFFLINE_MUSIC[@]}" "${CUSTOM_ONLINE_MUSIC[@]}" \
      "${CUSTOM_OFFICE[@]}" "${CUSTOM_NOTES[@]}" "${CUSTOM_DOWNLOAD[@]}" \
      "${CUSTOM_IDES[@]}" "${CUSTOM_CREATIVE[@]}" "${CUSTOM_GAMING[@]}" "${CUSTOM_COMM[@]}"
  } | awk '!seen[$0]++'
); do
  if ! catalog_get_row "$app" >/dev/null; then
    printf 'MISSING IN CATALOG: %s\n' "$app" >&2
    ((++missing))
  fi
done
(( missing == 0 ))
echo "OK: all profile and Custom app IDs exist in catalog"

# 3. Verify Serein warning and Steam consent metadata
serein_risk=$(catalog_get_field serein 13)
grep -qi "third-party" <<< "$serein_risk"
steam_consent=$(catalog_get_field steam 9)
[[ "$steam_consent" == "multilib_or_lib32" ]]
echo "OK: Serein third-party warning and Steam consent metadata verified"
echo "ALL PLAN-06 TESTS PASSED"
