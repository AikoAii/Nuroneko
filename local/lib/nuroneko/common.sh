
#!/usr/bin/env bash

[[ -n "${_NURONEKO_COMMON_LOADED:-}" ]] && return 0
readonly _NURONEKO_COMMON_LOADED=1

# Environment
export PATH="${XDG_BIN_HOME:-$HOME/.local/bin}:/usr/local/bin:/usr/bin:/bin:$PATH"

readonly NURONEKO_CONFIG="${NURONEKO_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/nuroneko/config}"
if [[ -r "$NURONEKO_CONFIG" && -O "$NURONEKO_CONFIG" ]]; then
    # shellcheck source=/dev/null
    source "$NURONEKO_CONFIG"
fi

# Waybar signals
readonly SIG_BRI=1
readonly SIG_VOL=2
readonly SIG_MIC=3
readonly SIG_DND=4
readonly SIG_POWER=6
readonly SIG_UPDATES=8

# Notifications
notify_waybar() {
    local sig="${1:-}"
    [[ "$sig" =~ ^[1-9][0-9]*$ ]] || return 1
    pkill -RTMIN+"$sig" -x waybar 2>/dev/null || true
}

notify() {
    local title="$1" message="$2" icon="${3:-}"

    if command -v notify-send >/dev/null 2>&1; then
        if [[ -n "$icon" ]]; then
            notify-send -a "System" -i "$icon" "$title" "$message" >/dev/null 2>&1 || true
        else
            notify-send -a "System" "$title" "$message" >/dev/null 2>&1 || true
        fi
    else
        printf '%s: %s\n' "$title" "$message" >&2
    fi
}

# String formatting
strip_ansi() {
    local esc=$'\e'
    sed -E "s/${esc}\[[0-9;?]*[ -/]*[@-~]//g" <<< "$1"
}

json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    s="${s//$'\b'/\\b}"
    s="${s//$'\f'/\\f}"
    s="${s//[[:cntrl:]]/}"
    printf '%s' "$s"
}

emit() {
    printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' \
        "$(json_escape "$1")" \
        "$(json_escape "$2")" \
        "$(json_escape "$3")"
}

# Dependencies
check_cmds() {
    local title="$1" cmd
    shift

    for cmd in "$@"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            notify "$title" "Missing dependency: $cmd"
            return 1
        fi
    done
}

check_cmds_icon() {
    local title="$1" icon="$2" cmd
    shift 2

    for cmd in "$@"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            notify "$title" "Missing dependency: $cmd" "$icon"
            return 1
        fi
    done
}

require_cmds() {
    check_cmds "$@" || exit 127
}

require_cmds_icon() {
    check_cmds_icon "$@" || exit 127
}

# Runtime directory
get_runtime_dir() {
    local dir="${XDG_RUNTIME_DIR:-}"

    if [[ "$dir" == /* && -d "$dir" && -w "$dir" && -O "$dir" ]]; then
        printf '%s\n' "$dir"
        return 0
    fi

    dir="/tmp/system-runtime-${UID}"
    mkdir -p -m 700 -- "$dir" 2>/dev/null || return 1
    chmod 700 "$dir" 2>/dev/null || return 1

    [[ -d "$dir" && -w "$dir" && -O "$dir" ]] || return 1
    printf '%s\n' "$dir"
}

# Command execution
run_timed() {
    local seconds="${1:-}"
    shift || return 2

    [[ "$seconds" =~ ^[1-9][0-9]*$ ]] || return 2
    (( $# > 0 )) || return 2

    command -v timeout >/dev/null 2>&1 || return 127
    timeout --signal=TERM --kill-after=2 "${seconds}s" "$@" 2>/dev/null
}

# Log maintenance
rotate_log_if_needed() {
    local path="$1" max_bytes="${2:-65536}"
    [[ -f "$path" ]] || return 0
    [[ "$max_bytes" =~ ^[0-9]+$ ]] || return 2

    local size tmp
    size=$(stat -c '%s' "$path" 2>/dev/null) || return 1
    (( size > max_bytes )) || return 0

    tmp=$(mktemp "${path}.XXXXXX") || return 1

    if tail -n 300 "$path" > "$tmp" && mv -f -- "$tmp" "$path"; then
        return 0
    fi

    rm -f -- "$tmp"
    return 1
}
