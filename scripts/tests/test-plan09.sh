#!/usr/bin/env bash
# Fault-injection tests for PLAN-09: Execution, Progress & Recovery.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/ui.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/execute.sh"

tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT
journal="$tmp_dir/journal.tsv"
log="$tmp_dir/install.log"
exec_init_logging "$log"
NURONEKO_NO_GUM=1 ui_init

# 1. DRY_RUN records done without executing mutation
DRY_RUN=true exec_run_step "$journal" "s_dry" "core" "Dry run test" touch "$tmp_dir/should_not_exist"
[[ ! -e "$tmp_dir/should_not_exist" ]]
[[ "$(journal_get_step "$journal" s_dry)" == "done" ]]
echo "OK: DRY_RUN zero mutation + journaled"

# 2. Optional step failure allows Skip
NURONEKO_MOCK_ERROR_ACTION=Skip exec_run_step "$journal" "s_opt" "optional" "Optional fail" false
[[ "$(journal_get_step "$journal" s_opt)" == "skipped" ]]
echo "OK: optional step can be skipped"

# 3. Core step failure blocks Skip
! NURONEKO_MOCK_ERROR_ACTION=Skip exec_run_step "$journal" "s_core" "core" "Core fail" false
[[ "$(journal_get_step "$journal" s_core)" == "failed" ]]
echo "OK: core step blocks Skip"

# 4. State-verified resume rejects stale done flag when real state check fails
journal_write_step "$journal" "s_stale" "done" "stale"
! exec_should_skip_step "$journal" "s_stale" test -e "$tmp_dir/missing_artifact"
touch "$tmp_dir/present_artifact"
exec_should_skip_step "$journal" "s_stale" test -e "$tmp_dir/present_artifact"
echo "OK: state-verified resume never blindly trusts done flag"

# 5. Graceful interrupt saves interrupted state
EXEC_INTERRUPTED=1
! exec_run_step "$journal" "s_int" "core" "Interrupted step" true
[[ "$(journal_get_step "$journal" s_int)" == "interrupted" ]]
export EXEC_INTERRUPTED=0
echo "OK: graceful interrupt saves resumable journal state"

# 6. Detailed log captured cleanly
grep -q "s_opt" "$log"
grep -q "s_core" "$log"
echo "OK: hidden persistent log captured"
echo "ALL PLAN-09 TESTS PASSED"
