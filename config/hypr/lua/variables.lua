--  ██╗   ██╗ █████╗ ██████╗ ██╗ █████╗ ██████╗ ██╗     ███████╗███████╗
--  ██║   ██║██╔══██╗██╔══██╗██║██╔══██╗██╔══██╗██║     ██╔════╝██╔════╝
--  ██║   ██║███████║██████╔╝██║███████║██████╔╝██║     █████╗  ███████╗
--  ╚██╗ ██╔╝██╔══██║██╔══██╗██║██╔══██║██╔══██╗██║     ██╔══╝  ╚════██║
--   ╚████╔╝ ██║  ██║██║  ██║██║██║  ██║██████╔╝███████╗███████╗███████║
--    ╚═══╝  ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ ╚══════╝╚══════╝╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  V A R I A B L E S
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- =============================================================================
-- ENVIRONMENT
-- =============================================================================

local home = os.getenv("HOME") or ""
local bin  = os.getenv("XDG_BIN_HOME")

if not bin or bin == "" then
    bin = home ~= "" and (home .. "/.local/bin") or nil
    end

    local script_dirs = {}

    local function add_dir(path)
    if not path or path == "" then
        return
        end

        for _, dir in ipairs(script_dirs) do
            if dir == path then
                return
                end
                end

                script_dirs[#script_dirs + 1] = path
                end

                add_dir(bin)

                if home ~= "" then
                    add_dir(home .. "/.local/bin")
                    add_dir(home .. "/bin")
                    end

                    -- =============================================================================
                    -- EXECUTABLE RESOLVER (WITH CACHE)
                    -- =============================================================================

                    local exec_cache = {}

                    local function shell_quote(value)
                    return "'" .. value:gsub("'", "'\\''") .. "'"
                    end

                    local function is_executable(path)
                    local command = "test -f "
                    .. shell_quote(path)
                    .. " && test -x "
                    .. shell_quote(path)
                    .. " && printf 1"

                    local pipe = io.popen(command, "r")
                    if not pipe then
                        return false
                        end

                        local result = pipe:read("*a")
                        pipe:close()

                        return result == "1"
                        end

                        local function command_path(name)
                        local command = "command -v " .. shell_quote(name) .. " 2>/dev/null"
                        local pipe    = io.popen(command, "r")

                        if not pipe then
                            return nil
                            end

                            local path = pipe:read("*l")
                            pipe:close()

                            return path and path ~= "" and path or nil
                            end

                            local function find_executable(name)
                            if not name or name == "" then
                                return nil
                                end

                                if exec_cache[name] ~= nil then
                                    return exec_cache[name] or nil
                                    end

                                    -- Explicit path
                                    if name:find("/", 1, true) then
                                        local ok = is_executable(name)
                                        exec_cache[name] = ok and name or false
                                        return ok and name or nil
                                        end

                                        -- User scripts and custom binaries
                                        for _, dir in ipairs(script_dirs) do
                                            local path = dir .. "/" .. name
                                            if is_executable(path) then
                                                exec_cache[name] = path
                                                return path
                                                end
                                                end

                                                -- System PATH
                                                local resolved = command_path(name)
                                                exec_cache[name] = resolved or false
                                                return resolved
                                                end

                                                -- =============================================================================
                                                -- APPLICATION RESOLVER
                                                -- =============================================================================

                                                local function pick_app(candidates)
                                                for _, candidate in ipairs(candidates) do
                                                    local executable = candidate:match("^(%S+)")
                                                    local path       = find_executable(executable)

                                                    if path then
                                                        return path .. candidate:sub(#executable + 1)
                                                        end
                                                        end

                                                        return candidates[1]
                                                        end

                                                        local function local_script(name, args)
                                                        local target = find_executable(name) or name

                                                        if args and args ~= "" then
                                                            return target .. " " .. args
                                                            end

                                                            return target
                                                            end

                                                            -- =============================================================================
                                                            -- USER OVERRIDES
                                                            -- =============================================================================

                                                            local OVERRIDES = {
                                                                terminal    = nil,
                                                                fileManager = nil,
                                                                menu        = nil,
                                                                message     = nil,
                                                                browser     = nil,
                                                                editor      = nil,
                                                            }

                                                            local function override(name)
                                                            local value = OVERRIDES[name]
                                                            if type(value) == "string" and value ~= "" then
                                                                return value
                                                                end
                                                                return nil
                                                                end

                                                                -- =============================================================================
                                                                -- RESOLVED APPLICATIONS
                                                                -- =============================================================================

                                                                local terminal = override("terminal") or pick_app({
                                                                    "kitty",
                                                                    "foot",
                                                                    "alacritty",
                                                                    "xterm",
                                                                })

                                                                local editor_cli = pick_app({
                                                                    "nvim",
                                                                    "vim",
                                                                    "nano",
                                                                })

                                                                local file_cli = pick_app({
                                                                    "yazi",
                                                                    "lf",
                                                                    "ranger",
                                                                })

                                                                local system_monitor = pick_app({
                                                                    "btop",
                                                                    "htop",
                                                                    "top",
                                                                })

                                                                local file_manager = override("fileManager") or pick_app({
                                                                    "nemo",
                                                                    "thunar",
                                                                    "nautilus",
                                                                    "dolphin",
                                                                    "pcmanfm",
                                                                })

                                                                local menu = override("menu") or pick_app({
                                                                    "rofi -show drun",
                                                                    "fuzzel",
                                                                    "wofi --show drun",
                                                                })

                                                                local lock = pick_app({
                                                                    "hyprlock",
                                                                    "swaylock",
                                                                })

                                                                local lock_bin = lock:match("^(%S+)") or "hyprlock"

                                                                -- =============================================================================
                                                                -- EXPORTED VARIABLES
                                                                -- =============================================================================

                                                                local variables = {
                                                                    -- Core
                                                                    mod            = "SUPER",
                                                                    bin            = bin,

                                                                    -- Terminal
                                                                    terminal       = terminal,
                                                                    terminalRunner = terminal .. " -e",
                                                                    terminalFm     = terminal .. " -e " .. file_cli,

                                                                    -- Applications
                                                                    fileManager    = file_manager,
                                                                    menu           = menu,
                                                                    browser        = override("browser") or pick_app({
                                                                        "zen-browser",
                                                                        "zen",
                                                                        "firefox",
                                                                        "librewolf",
                                                                        "brave",
                                                                        "chromium",
                                                                    }),
                                                                    editor         = override("editor") or pick_app({
                                                                        "zeditor",
                                                                        "zed",
                                                                        "code",
                                                                        "codium",
                                                                    }),
                                                                    editorCli      = editor_cli,

                                                                    -- Session and power
                                                                    lock           = lock,
                                                                    logout         = "hyprctl dispatch exit",
                                                                    shutdown       = "loginctl poweroff",
                                                                    reboot         = "loginctl reboot",
                                                                    suspend        = "sh -c 'pgrep -x " .. lock_bin .. " >/dev/null || " .. lock .. " & sleep 0.5 && loginctl suspend'",
                                                                    powermenu      = pick_app({
                                                                        "wlogout -b 3 -c 16 -r 16 -T 240 -B 240 -L 420 -R 420",
                                                                    }),
                                                                    powerProfile   = local_script("power-profile"),

                                                                    -- Media and utilities
                                                                    music          = pick_app({
                                                                        "spotify",
                                                                        "amberol",
                                                                        "vlc",
                                                                    }),
                                                                    message        = override("message") or pick_app({
                                                                        "serein.AppImage",
                                                                        "vesktop",
                                                                        "zapfast",
                                                                    }),
                                                                    video          = pick_app({
                                                                        "mpv",
                                                                        "celluloid",
                                                                        "vlc",
                                                                    }),
                                                                    image          = pick_app({
                                                                        "imv",
                                                                        "loupe",
                                                                        "feh",
                                                                    }),
                                                                    archive        = pick_app({
                                                                        "file-roller",
                                                                        "ark",
                                                                        "xarchiver",
                                                                    }),
                                                                    calculator     = pick_app({
                                                                        "qalculate-qt",
                                                                        "qalculate-gtk",
                                                                        "gnome-calculator",
                                                                        "kcalc",
                                                                    }),
                                                                    notes          = pick_app({
                                                                        "obsidian",
                                                                        "logseq",
                                                                    }),
                                                                    systemMonitor  = terminal .. " -e " .. system_monitor,

                                                                    -- Custom scripts
                                                                    keybinds       = local_script("rofi-menu", "keybinds"),
                                                                    rofimoji       = local_script("rofi-menu", "emoji"),
                                                                    quickMenu      = local_script("rofi-menu", "menu"),
                                                                    toggleFloating = local_script("toggle-floating"),
                                                                    screenshot     = local_script("screenshot"),
                                                                    clipboard      = local_script("rofi-menu", "clip"),
                                                                    clipboardcl    = local_script("rofi-menu", "clip-clear"),
                                                                    wallpaper      = local_script("wallpaper"),
                                                                    sysLevel       = local_script("sys-level"),
                                                                    dndToggle      = local_script("bar-info", "dnd toggle"),
                                                                    dndPanel       = local_script("bar-info", "dnd panel"),
                                                                    dndDismiss     = "sh -c 'if pgrep -x mako >/dev/null; then makoctl dismiss -a; elif pgrep -x swaync >/dev/null; then swaync-client -C; fi'",

                                                                    -- Network
                                                                    wifi           = pick_app({
                                                                        "nm-connection-editor",
                                                                    }),
                                                                    bluetooth      = pick_app({
                                                                        "blueman-manager",
                                                                    }),

                                                                    -- Screen recording
                                                                    record         = pick_app({
                                                                        "wf-recorder",
                                                                        "wl-screenrec",
                                                                    }),
                                                                }

                                                                return variables
