#!/usr/bin/env bash
# Automated tests for PLAN-07: Deterministic Package Resolver & Planner.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export ROOT_DIR

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/profiles.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/catalog.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/resolve.sh"

# 1. Determinism test (identical input -> identical TSV output)
mapfile -t min_apps < <(resolve_profile_apps minimal)
plan_a=$(NURONEKO_MOCK_INSTALLED="hyprland,waybar" resolve_installation_plan "${min_apps[@]}")
plan_b=$(NURONEKO_MOCK_INSTALLED="hyprland,waybar" resolve_installation_plan "${min_apps[@]}")
[[ "$plan_a" == "$plan_b" ]]
echo "OK: deterministic plan output"

# 2. Already-installed detection
grep -q $'\thyprland\trepo\thyprland\tskip-installed\t' <<< "$plan_a"
grep -q $'\twaybar\trepo\twaybar\tskip-installed\t' <<< "$plan_a"
echo "OK: already-installed items marked skip-installed"

# 3. Steam without multilib/lib32 + Serein third-party warning
gaming_plan=$(NURONEKO_MOCK_INSTALLED="" NURONEKO_MOCK_32BIT_REPO="false" resolve_installation_plan steam serein)
grep -q "requires-multilib-or-lib32" <<< "$gaming_plan"
grep -q "consent:multilib_or_lib32" <<< "$gaming_plan"
grep -q "third-party-warning" <<< "$gaming_plan"
echo "OK: Steam multilib/lib32 check and Serein third-party warning"

# 4. Review summary renders cleanly
review_out=$(render_plan_review "$gaming_plan")
grep -q "Total items" <<< "$review_out"
grep -q "Warnings/Consents" <<< "$review_out"
echo "OK: plan review summary"
echo "ALL PLAN-07 TESTS PASSED"
