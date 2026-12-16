--  ██╗   ██╗ █████╗ ██████╗ ██╗ █████╗ ██████╗ ██╗     ███████╗███████╗
--  ██║   ██║██╔══██╗██╔══██╗██║██╔══██╗██╔══██╗██║     ██╔════╝██╔════╝
--  ██║   ██║███████║██████╔╝██║███████║██████╔╝██║     █████╗  ███████╗
--  ╚██╗ ██╔╝██╔══██║██╔══██╗██║██╔══██╗██╔══██╗██║     ██╔══╝  ╚════██║
--   ╚████╔╝ ██║  ██║██║  ██║██║██║  ██║██████╔╝███████╗███████╗███████║
--    ╚═══╝  ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝ ╚══════╝╚══════╝╚══════╝
-- --------------------------------------------------------------------------------------------------
-- =============================================================================
-- N U R O N E K O  /  V A R I A B L E S
-- Target: Hyprland 0.57.x
-- =============================================================================

-- =============================================================================
-- USER OVERRIDES
-- =============================================================================

local OVERRIDES = {
	terminal               = nil,
	terminalScratchpadArgs = nil,
	fileManager            = nil,
	menu                   = nil,
	message                = nil,
	browser                = nil,
	editor                 = nil,
	music                  = nil,
	video                  = nil,
}

-- =============================================================================
-- HELPERS & EXECUTABLE RESOLVER
-- =============================================================================

local home = os.getenv("HOME") or ""
local bin  = os.getenv("XDG_BIN_HOME") or (home ~= "" and (home .. "/.local/bin") or nil)

local search_paths = {}
if bin then search_paths[#search_paths + 1] = bin end
	if home ~= "" then
		search_paths[#search_paths + 1] = home .. "/.local/bin"
		search_paths[#search_paths + 1] = home .. "/bin"
		end
		search_paths[#search_paths + 1] = os.getenv("PATH") or ""

		local FULL_PATH = table.concat(search_paths, ":")
		local exec_cache = {}

		local function shell_quote(value)
		return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
		end

		local function find_executable(name)
		if type(name) ~= "string" or name == "" then
			return nil
			end

			if exec_cache[name] ~= nil then
				return exec_cache[name] or nil
				end

				local cmd  = "PATH=" .. shell_quote(FULL_PATH) .. " command -v " .. shell_quote(name) .. " 2>/dev/null"
				local pipe = io.popen(cmd, "r")
				local path = pipe and pipe:read("*l") or nil
				if pipe then pipe:close() end

					local resolved = (path and path ~= "") and path or nil
					exec_cache[name] = resolved or false
					return resolved
					end

					local function pick_app(candidates, custom)
					local list = (type(custom) == "string" and custom ~= "") and { custom } or candidates

					for _, candidate in ipairs(list) do
						local bin_name, args = candidate:match("^(%S+)(.*)$")
						local path = bin_name and find_executable(bin_name)
						if path then
							return shell_quote(path) .. args, bin_name
							end
							end

							local fallback = list[1]
							return fallback, fallback and fallback:match("^(%S+)")
							end

							local function local_script(name, ...)
							local target = shell_quote(find_executable(name) or name)
							local args = { target }

							for i = 1, select("#", ...) do
								local arg = select(i, ...)
								if arg ~= nil then
									args[#args + 1] = shell_quote(arg)
									end
									end

									return table.concat(args, " ")
									end

									-- =============================================================================
									-- TERMINAL & CLI TOOLS
									-- =============================================================================

									local terminal, terminal_name = pick_app({ "kitty", "foot", "alacritty", "xterm" }, OVERRIDES.terminal)
									terminal = terminal or "kitty"

									local scratchpad_flags = {
										kitty     = "--class scratchpad",
										foot      = "--app-id=scratchpad",
										alacritty = "--class scratchpad",
										xterm     = "-class scratchpad",
									}

									local scratchpad_arg      = OVERRIDES.terminalScratchpadArgs or scratchpad_flags[terminal_name] or ""
									local terminal_runner     = terminal .. " -e"
									local terminal_scratchpad = scratchpad_arg ~= "" and (terminal .. " " .. scratchpad_arg) or terminal

									local file_cli       = pick_app({ "yazi", "lf", "ranger" })
									local system_monitor = pick_app({ "btop", "htop", "top" })

									-- =============================================================================
									-- LOCK & SUSPEND
									-- =============================================================================

									local lock_path = find_executable("hyprlock") or find_executable("swaylock")
									local lock      = lock_path and shell_quote(lock_path) or "hyprlock"
									local suspend_script

									if lock_path then
										local lock_proc = shell_quote(lock_path:match("([^/]+)$") or lock_path)
										local lock_exec = shell_quote(lock_path)
										suspend_script = table.concat({
											"pgrep -x " .. lock_proc .. " >/dev/null || " .. lock_exec .. " >/dev/null 2>&1 &",
											"sleep 0.5",
											"pgrep -x " .. lock_proc .. " >/dev/null || { echo 'Nuroneko: locker failed; suspend cancelled.' >&2; exit 1; }",
											"loginctl suspend",
										}, "\n")
										else
											suspend_script = "echo 'Nuroneko: no supported screen locker found.' >&2; exit 127"
											end

											-- =============================================================================
											-- EXPORTED VARIABLES
											-- =============================================================================

											return {
												-- Core
												mod = "SUPER",
												bin = bin,

												-- Terminal
												terminal           = terminal,
												terminalRunner     = terminal_runner,
												terminalFm         = terminal_runner .. " " .. file_cli,
												terminalScratchpad = terminal_scratchpad,

												-- Desktop Applications
												fileManager   = pick_app({ "nemo", "thunar", "nautilus", "dolphin", "pcmanfm" }, OVERRIDES.fileManager),
												menu          = pick_app({ "rofi -show drun", "fuzzel", "wofi --show drun" }, OVERRIDES.menu),
												browser       = pick_app({ "zen-browser", "firefox", "librewolf", "brave", "chromium" }, OVERRIDES.browser),
												editor        = pick_app({ "zeditor", "code", "codium" }, OVERRIDES.editor),
												message       = pick_app({ "serein.AppImage", "vesktop", "zapfast" }, OVERRIDES.message),
												notes         = pick_app({ "obsidian", "logseq" }),
												calculator    = pick_app({ "qalculate-qt", "qalculate-gtk", "gnome-calculator", "kcalc" }),
												systemMonitor = terminal_runner .. " " .. system_monitor,

												-- Media & System Utilities
												music     = pick_app({ "ytm-rs", "spotify", "amberol", "vlc" }, OVERRIDES.music),
												video     = pick_app({ "mpv", "celluloid", "vlc" }, OVERRIDES.video),
												image     = pick_app({ "imv", "loupe", "feh" }),
												archive   = pick_app({ "file-roller", "ark", "xarchiver" }),
												audio     = pick_app({ "pwvucontrol", "pavucontrol" }),
												wifi      = pick_app({ "nm-connection-editor" }),
												bluetooth = pick_app({ "blueman-manager" }),
												record    = pick_app({ "wf-recorder", "wl-screenrec" }),

												-- Session & Power
												lock      = lock,
												logout    = "hyprctl dispatch exit",
												shutdown  = "loginctl poweroff",
												reboot    = "loginctl reboot",
												suspend   = "sh -c " .. shell_quote(suspend_script),
												powermenu = pick_app({ "wlogout -b 3 -c 16 -r 16 -T 240 -B 240 -L 420 -R 420" }),

												-- Custom Scripts
												keybinds    = local_script("rofi-menu", "keybinds"),
												rofimoji    = local_script("rofi-menu", "emoji"),
												quickMenu   = local_script("rofi-menu", "menu"),
												clipboard   = local_script("rofi-menu", "clip"),
												clipboardcl = local_script("rofi-menu", "clip-clear"),
												screenshot  = local_script("screenshot"),
												wallpaper   = local_script("wallpaper"),
												sysLevel    = local_script("sys-level"),
												dndToggle   = local_script("bar-info", "dnd", "toggle"),
												dndPanel    = local_script("bar-info", "dnd", "panel"),
												dndDismiss  = "sh -c 'if pgrep -x mako >/dev/null; then makoctl dismiss -a; elif pgrep -x swaync >/dev/null; then swaync-client -C; fi'",
											}
