#!/usr/bin/env bash
# Automated tests for PLAN-10: Final Verification, Report & Completion.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/ui.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/verify.sh"

tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT
NURONEKO_NO_GUM=1 ui_init

# 1. complete status
j_ok="$tmp_dir/ok.tsv"
journal_write_step "$j_ok" "s1" "done" "ok"
[[ "$(verify_compute_status "$j_ok")" == "complete" ]]
echo "OK: complete status"

# 2. complete_with_warnings status
j_warn="$tmp_dir/warn.tsv"
journal_write_step "$j_warn" "s1" "done" "ok"
journal_write_step "$j_warn" "s2" "skipped" "optional"
[[ "$(verify_compute_status "$j_warn")" == "complete_with_warnings" ]]
echo "OK: complete_with_warnings status"

# 3. incomplete status
j_inc="$tmp_dir/inc.tsv"
journal_write_step "$j_inc" "s1" "done" "ok"
journal_write_step "$j_inc" "s2" "failed" "core"
[[ "$(verify_compute_status "$j_inc")" == "incomplete" ]]
echo "OK: incomplete status"

# 4. Report generation + manual reboot reminder
rep="$tmp_dir/report.txt"
verify_write_report "$rep" "$j_ok" "recommended" "$tmp_dir/install.log" "none"
grep -q "Status     : complete" "$rep"
grep -qi "Reboot manually" "$rep"
echo "OK: report written with manual reboot guidance"

# 5. Completion screen renders in CLI fallback
out=$(NURONEKO_NO_GUM=1 show_completion_screen "complete" "$rep" "$tmp_dir/install.log" "none")
grep -q "Installation Complete" <<< "$out"
grep -qi "Reboot manually" <<< "$out"
echo "OK: completion screen rendered"
echo "ALL PLAN-10 TESTS PASSED"
