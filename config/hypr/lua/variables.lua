-- ██╗   ██╗ █████╗ ██████╗ ██╗ █████╗ ██████╗ ██╗     ███████╗███████╗
-- ██║   ██║██╔══██╗██╔══██╗██║██╔══██╗██╔══██╗██║     ██╔════╝██╔════╝
-- ██║   ██║███████║██████╔╝██║███████║██████╔╝██║     █████╗  ███████╗
-- ╚██╗ ██╔╝██╔══██╗██╔══██╗██║██╔══██╗██╔══██╗██║     ██╔══╝  ╚════██║
--  ╚████╔╝ ██║  ██║██║  ██║██║██║  ██║██████╔╝███████╗███████╗███████║
--   ╚═══╝  ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚═╝  ╚═╝╚═════╝ ╚══════╝╚══════╝╚══════╝

local home = os.getenv("HOME") or ""
local bin  = os.getenv("XDG_BIN_HOME")
if not bin or bin == "" then
    bin = home ~= "" and (home .. "/.local/bin") or nil
end

local path_parts = {}
if bin and bin ~= "" then path_parts[#path_parts + 1] = bin end
if home ~= "" then
    path_parts[#path_parts + 1] = home .. "/.local/bin"
    path_parts[#path_parts + 1] = home .. "/bin"
end
path_parts[#path_parts + 1] = os.getenv("PATH") or ""
local search_path = table.concat(path_parts, ":")
local exec_cache = {}

-- Helpers
local function quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function find_bin(name)
    if type(name) ~= "string" or name == "" then return nil end
    if exec_cache[name] ~= nil then
        return exec_cache[name] or nil
    end

    for dir in search_path:gmatch("[^:]+") do
        local full = dir .. "/" .. name
        local ok = os.execute("test -f " .. quote(full) .. " && test -x " .. quote(full))
        if ok == true or ok == 0 then
            exec_cache[name] = full
            return full
        end
    end

    exec_cache[name] = false
    return nil
end

local function pick_app(candidates)
    for _, entry in ipairs(candidates) do
        local bin_name, args = entry:match("^(%S+)(.*)$")
        local path = find_bin(bin_name)
        if path then
            return quote(path) .. args, bin_name
        end
    end
    local fallback = candidates[1]
    return fallback, fallback and fallback:match("^(%S+)")
end

local function script(name, ...)
    local args = { quote(find_bin(name) or name) }
    for i = 1, select("#", ...) do
        local arg = select(i, ...)
        if arg ~= nil then
            args[#args + 1] = quote(arg)
        end
    end
    return table.concat(args, " ")
end

-- Terminal & CLI tools
local terminal, term_name = pick_app({ "kitty", "foot", "alacritty", "xterm" })
local scratchpad_flags = {
    kitty     = "--class scratchpad",
    foot      = "--app-id=scratchpad",
    alacritty = "--class scratchpad",
    xterm     = "-class scratchpad",
}
local scratchpad_arg      = scratchpad_flags[term_name] or ""
local terminal_runner     = terminal .. " -e"
local terminal_scratchpad = scratchpad_arg ~= "" and (terminal .. " " .. scratchpad_arg) or terminal

local file_cli       = pick_app({ "yazi", "lf", "ranger" })
local system_monitor = pick_app({ "btop", "htop", "top" })

-- Lock & suspend (works with both systemd-logind and elogind)
local lock_path = find_bin("hyprlock") or find_bin("swaylock")
local lock      = lock_path and quote(lock_path) or "hyprlock"
local suspend_cmd

if lock_path then
    local lock_proc = lock_path:match("([^/]+)$") or lock_path
    suspend_cmd = "sh -c " .. quote(table.concat({
        "pgrep -x " .. quote(lock_proc) .. " >/dev/null 2>&1 || " .. quote(lock_path) .. " >/dev/null 2>&1 &",
        "sleep 0.8",
        "pgrep -x " .. quote(lock_proc) .. " >/dev/null 2>&1 || { echo 'Nuroneko: locker failed; suspend cancelled.' >&2; exit 1; }",
        "loginctl suspend",
    }, "\n"))
else
    suspend_cmd = "echo 'Nuroneko: no supported screen locker found.' >&2; exit 127"
end

return {
    -- Core
    mod = "SUPER",
    bin = bin,

    -- Terminal
    terminal           = terminal,
    terminalRunner     = terminal_runner,
    terminalFm         = terminal_runner .. " " .. file_cli,
    terminalScratchpad = terminal_scratchpad,

    -- Desktop apps (first entry = default priority)
    fileManager   = pick_app({ "nemo", "thunar", "nautilus", "dolphin", "pcmanfm" }),
    menu          = pick_app({ "rofi -show drun", "fuzzel", "wofi --show drun" }),
    browser       = pick_app({ "zen-browser", "firefox", "librewolf", "brave", "chromium" }),
    editor        = pick_app({ "zeditor", "code", "codium" }),
    message       = pick_app({ "serein.AppImage", "vesktop", "zapfast" }),
    notes         = pick_app({ "obsidian", "logseq" }),
    calculator    = pick_app({ "qalculate-qt", "qalculate-gtk", "gnome-calculator", "kcalc" }),
    systemMonitor = terminal_runner .. " " .. system_monitor,

    -- Media & system utilities
    music     = pick_app({ "ytm-rs", "spotify", "amberol", "vlc" }),
    video     = pick_app({ "mpv", "celluloid", "vlc" }),
    image     = pick_app({ "imv", "loupe", "feh" }),
    archive   = pick_app({ "file-roller", "ark", "xarchiver" }),
    audio     = pick_app({ "pwvucontrol", "pavucontrol" }),
    wifi      = pick_app({ "nm-connection-editor" }),
    bluetooth = pick_app({ "blueman-manager" }),
    record    = pick_app({ "wf-recorder", "wl-screenrec" }),

    -- Session & power
    lock      = lock,
    logout    = "hyprctl dispatch 'hl.dsp.exit()'",
    shutdown  = "loginctl poweroff",
    reboot    = "loginctl reboot",
    suspend   = suspend_cmd,
    powermenu = pick_app({ "wlogout -b 3 -c 16 -r 16 -T 240 -B 240 -L 420 -R 420" }),

    -- Custom scripts
    keybinds    = script("rofi-menu", "keybinds"),
    rofimoji    = script("rofi-menu", "emoji"),
    quickMenu   = script("rofi-menu", "menu"),
    clipboard   = script("rofi-menu", "clip"),
    clipboardcl = script("rofi-menu", "clip-clear"),
    screenshot  = script("screenshot"),
    wallpaper   = script("wallpaper"),
    sysLevel    = script("sys-level"),
    dndToggle   = script("bar-info", "dnd", "toggle"),
    dndPanel    = script("bar-info", "dnd", "panel"),
    dndDismiss  = "sh -c 'if pgrep -x mako >/dev/null; then makoctl dismiss -a; elif pgrep -x swaync >/dev/null; then swaync-client -C; fi'",
}
