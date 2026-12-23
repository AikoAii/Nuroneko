#!/usr/bin/env bash
# Automated tests for PLAN-03: UI wrapper, CLI fallback, and 80x24 header safety.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/schemas.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/scripts/install/ui.sh"

# 1. Forced CLI fallback mode
NURONEKO_NO_GUM=1 ui_init
[[ "$UI_MODE" == "cli" ]]
echo "OK: NURONEKO_NO_GUM forces cli mode"

# 2. Header fits in 80 columns and contains required branding
header_out=$(NURONEKO_NO_GUM=1 ui_header "Welcome" "Select an action.")
grep -q "NURONEKO" <<< "$header_out"
grep -q "Linux Desktop Environment" <<< "$header_out"
grep -q "A simple way to build your Linux desktop." <<< "$header_out"
max_len=$(awk '{ if (length > m) m = length } END { print m+0 }' <<< "$header_out")
(( max_len <= 80 ))
echo "OK: Welcome header branding and <=80 col width ($max_len cols)"

# 3. Bootstrap in forced CLI mode succeeds without aborting
NURONEKO_NO_GUM=1 ui_bootstrap_gum
[[ "$UI_MODE" == "cli" ]]
echo "OK: bootstrap fallback"

# 4. CLI ui_choose returns expected selection
sel=$(printf '2\n' | NURONEKO_NO_GUM=1 ui_choose "Pick:" "Alpha" "Beta" "Gamma" 2>/dev/null)
[[ "$sel" == "Beta" ]]
echo "OK: CLI ui_choose"

# 5. CLI ui_multi_choose returns expected selections
multi=$(printf '1 3\n' | NURONEKO_NO_GUM=1 ui_multi_choose "Pick many:" "One" "Two" "Three" 2>/dev/null | paste -sd, -)
[[ "$multi" == "One,Three" ]]
echo "OK: CLI ui_multi_choose"

# 6. CLI ui_confirm handles y/n
printf 'y\n' | NURONEKO_NO_GUM=1 ui_confirm "Proceed?"
! (printf 'n\n' | NURONEKO_NO_GUM=1 ui_confirm "Proceed?")
echo "OK: CLI ui_confirm"

# 7. Terminal restoration runs cleanly
ui_restore_terminal
echo "OK: ui_restore_terminal"
echo "ALL PLAN-03 TESTS PASSED"
