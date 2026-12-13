
#!/usr/bin/env bash
#
# cavbar.sh - Waybar audio visualizer using cava.
#
# Environment:
#   NURONEKO_COMMON       Shared helper library path
#   CAVA_CONFIG           Cava configuration path
#   CAVA_ASCII_MAX_RANGE  Maximum cava value (default: 7)
#   CAVA_PAUSE_TIMEOUT    Pause display timeout (default: 30)

set -uo pipefail

# Configuration
NURONEKO_COMMON="${NURONEKO_COMMON:-$HOME/.local/lib/nuroneko/common.sh}"
[[ -r "$NURONEKO_COMMON" ]] || { printf 'cavbar.sh: missing %s\n' "$NURONEKO_COMMON" >&2; exit 127; }
# shellcheck source=/dev/null
source "$NURONEKO_COMMON"

readonly CONFIG="${NURONEKO_CAVA_CONFIG:-${CAVA_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/cava/config-waybar}}"
readonly MAX_RANGE_RAW="${CAVA_ASCII_MAX_RANGE:-7}"
readonly PAUSE_TIMEOUT_RAW="${CAVA_PAUSE_TIMEOUT:-30}"

readonly bars=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")
readonly BAR_MAX=$((${#bars[@]} - 1))

if [[ ! "$MAX_RANGE_RAW" =~ ^[0-9]+$ ]] || (( 10#$MAX_RANGE_RAW <= 0 )); then
    printf '{"text":"","class":"hidden"}\n'
    exit 1
fi
readonly MAX_RANGE=$((10#$MAX_RANGE_RAW))

if [[ "$PAUSE_TIMEOUT_RAW" =~ ^[0-9]+$ ]]; then
    readonly PAUSE_TIMEOUT=$((10#$PAUSE_TIMEOUT_RAW))
else
    readonly PAUSE_TIMEOUT=30
fi

if ! command -v cava >/dev/null 2>&1 || [[ ! -r "$CONFIG" ]]; then
    printf '{"text":"","class":"hidden"}\n'
    exit 1
fi

HAS_PLAYERCTL=false
command -v playerctl >/dev/null 2>&1 && HAS_PLAYERCTL=true

# Player state
PLAYER_STATE="Stopped"
last_mode=""
paused_output=""
cava_pid=""
cava_fd=""

update_player_state() {
    PLAYER_STATE="Stopped"
    [[ "$HAS_PLAYERCTL" == true ]] || return

    local statuses line found_paused=false
    statuses=$(run_timed 1 playerctl --all-players status || true)

    while IFS= read -r line; do
        case "$line" in
            Playing)
                PLAYER_STATE="Playing"
                return
                ;;
            Paused)
                found_paused=true
                ;;
        esac
    done <<< "$statuses"

    [[ "$found_paused" == true ]] && PLAYER_STATE="Paused"
}

init_paused_output() {
    local values=() val
    paused_output=""
    IFS=';' read -r -a values <<< "$1"
    for val in "${values[@]}"; do
        [[ "$val" =~ ^[0-9]+$ ]] && paused_output+="${bars[0]}"
    done
}

emit_hidden() {
    if [[ "$last_mode" != "hidden" ]]; then
        printf '{"text":"","class":"hidden"}\n' 2>/dev/null || return 1
        last_mode="hidden"
    fi
}

cleanup() {
    if [[ -n "$cava_fd" ]]; then
        exec {cava_fd}<&- 2>/dev/null || true
        cava_fd=""
    fi
    if [[ -n "$cava_pid" ]]; then
        kill "$cava_pid" 2>/dev/null || true
        wait "$cava_pid" 2>/dev/null || true
        cava_pid=""
    fi
    emit_hidden || true
}

trap cleanup EXIT
trap 'exit 0' INT TERM

# Audio stream
cava_cmd=(cava -p "$CONFIG")
command -v stdbuf >/dev/null 2>&1 && cava_cmd=(stdbuf -oL "${cava_cmd[@]}")

exec {cava_fd}< <(exec "${cava_cmd[@]}")
cava_pid=$!

last_check=-1
paused_since=0

while IFS= read -r -u "$cava_fd" line || [[ -n "$line" ]]; do
    [[ -z "$line" ]] && continue

    now=$SECONDS
    if (( last_check < 0 || now - last_check >= 1 )); then
        prev_state="$PLAYER_STATE"
        update_player_state
        if [[ "$PLAYER_STATE" == "Paused" && "$prev_state" != "Paused" ]]; then
            paused_since=$now
        fi
        last_check=$now
    fi

    if [[ "$PLAYER_STATE" == "Paused" ]]; then
        if (( now - paused_since >= PAUSE_TIMEOUT )); then
            emit_hidden || exit 0
            continue
        fi

        if [[ "$last_mode" != "paused" ]]; then
            [[ -z "$paused_output" ]] && init_paused_output "$line"
            if [[ -n "$paused_output" ]]; then
                printf '{"text":"%s","class":"paused"}\n' "$paused_output" 2>/dev/null || exit 0
                last_mode="paused"
            fi
        fi
        continue
    fi

    output=""
    paused_buf=""
    has_signal=false
    IFS=';' read -r -a values <<< "$line"

    for value in "${values[@]}"; do
        [[ "$value" =~ ^[0-9]+$ ]] || continue
        val=$((10#$value))
        (( val > 0 )) && has_signal=true
        (( val > MAX_RANGE )) && val=$MAX_RANGE
        output+="${bars[$((val * BAR_MAX / MAX_RANGE))]}"
        [[ -z "$paused_output" ]] && paused_buf+="${bars[0]}"
    done

    [[ -z "$output" ]] && continue
    [[ -z "$paused_output" && -n "$paused_buf" ]] && paused_output="$paused_buf"

    if [[ "$PLAYER_STATE" == "Playing" || "$has_signal" == true ]]; then
        printf '{"text":"%s","class":"active"}\n' "$output" 2>/dev/null || exit 0
        last_mode="active"
    else
        emit_hidden || exit 0
    fi
done
