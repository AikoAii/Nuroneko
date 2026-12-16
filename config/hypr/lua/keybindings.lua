--  ██╗  ██╗███████╗██╗   ██╗██████╗ ██╗███╗   ██╗██████╗ ███████╗
--  ██║ ██╔╝██╔════╝╚██╗ ██╔╝██╔══██╗██║████╗  ██║██╔══██╗██╔════╝
--  █████╔╝ █████╗   ╚████╔╝ ██████╔╝██║██╔██╗ ██║██║  ██║███████╗
--  ██╔═██╗ ██╔══╝    ╚██╔╝  ██╔══██╗██║██║╚██╗██║██║  ██║╚════██║
--  ██║  ██╗███████╗   ██║   ██████╔╝██║██║ ╚████║██████╔╝███████║
--  ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═════╝ ╚═╝╚═╝  ╚═══╝╚═════╝ ╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  K E Y B I N D I N G S
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

local v    = require("lua.variables")
local mod  = v.mod
local bind = hl.bind

local function exec(keys, cmd, opts)
if opts then
	bind(keys, hl.dsp.exec_cmd(cmd), opts)
	else
		bind(keys, hl.dsp.exec_cmd(cmd))
		end
		end

		-- =============================================================================
		-- WINDOW MANAGEMENT
		-- =============================================================================

		local function toggle_floating()
		local win = hl.get_active_window()
		if not win then return end

			if win.floating then
				hl.dispatch(hl.dsp.window.float({ action = "unset" }))
				return
				end

				local monitor = win.monitor
				if not monitor then return end

					hl.dispatch(hl.dsp.window.float({ action = "set" }))
					hl.dispatch(hl.dsp.window.resize({
						x        = math.floor(monitor.width * 0.55),
													 y        = math.floor(monitor.height * 0.55),
													 relative = false,
					}))
					hl.dispatch(hl.dsp.window.center())
					end

					bind(mod .. " + Q",         hl.dsp.window.close())
					bind(mod .. " + SHIFT + Q", hl.dsp.window.kill())
					bind(mod .. " + SPACE",     toggle_floating)
					bind("ALT + RETURN",        hl.dsp.window.fullscreen())
					bind(mod .. " + P",         hl.dsp.window.pseudo())
					bind(mod .. " + J",         hl.dsp.layout("togglesplit"))
					bind(mod .. " + G",         hl.dsp.group.toggle())
					bind(mod .. " + U",         hl.dsp.focus({ urgent_or_last = true }))
					bind(mod .. " + SHIFT + P", hl.dsp.window.pin({ action = "toggle" }))
					bind(mod .. " + SHIFT + C", hl.dsp.window.center())

					-- Window & Group Cycling
					bind("ALT + TAB",                    hl.dsp.window.cycle_next())
					bind("ALT + SHIFT + TAB",            hl.dsp.window.cycle_next({ next = false }))
					bind(mod .. " + CTRL + TAB",         hl.dsp.group.next())
					bind(mod .. " + CTRL + SHIFT + TAB", hl.dsp.group.prev())

					-- Focus, Move & Resize
					local directions = {
						left  = { dir = "l", x = -30, y = 0 },
						right = { dir = "r", x = 30,  y = 0 },
						up    = { dir = "u", x = 0,   y = -30 },
						down  = { dir = "d", x = 0,   y = 30 },
					}

					for key, d in pairs(directions) do
						bind(mod .. " + " .. key,                hl.dsp.focus({ direction = d.dir }))
						bind(mod .. " + CTRL + SHIFT + " .. key, hl.dsp.window.move({ direction = d.dir }))
						bind(mod .. " + SHIFT + " .. key,        hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }), { repeating = true })
						end

						-- =============================================================================
						-- APPLICATIONS & UTILITIES
						-- =============================================================================

						exec(mod .. " + RETURN",      v.terminal)
						exec(mod .. " + D",           v.menu)
						exec(mod .. " + SHIFT + D",   v.quickMenu)
						exec(mod .. " + B",           v.browser)
						exec(mod .. " + E",           v.fileManager)
						exec(mod .. " + SHIFT + E",   v.terminalFm)
						exec(mod .. " + C",           v.editor)
						exec(mod .. " + SHIFT + N",   v.notes)
						exec(mod .. " + SHIFT + A",   v.audio or "pwvucontrol")
						exec(mod .. " + ALT + B",     v.bluetooth)
						exec(mod .. " + ALT + W",     v.wifi)
						exec(mod .. " + EQUAL",       v.calculator)
						exec("CTRL + SHIFT + ESCAPE", v.systemMonitor)

						exec(mod .. " + PERIOD",      v.rofimoji)
						exec(mod .. " + SLASH",       v.keybinds)
						exec(mod .. " + K",           "hyprpicker -a")

						-- Clipboard
						exec(mod .. " + V",           v.clipboard)
						exec(mod .. " + SHIFT + V",   v.clipboardcl)

						-- Screenshots & OCR
						exec("PRINT",                 v.screenshot .. " full")
						exec("SHIFT + PRINT",         v.screenshot .. " region")
						exec("CTRL + PRINT",          v.screenshot .. " active")
						exec(mod .. " + O",           v.screenshot .. " ocr")

						-- Wallpapers & Notifications
						exec(mod .. " + W",                v.wallpaper .. " select")
						exec(mod .. " + SHIFT + W",        v.wallpaper .. " random")
						exec(mod .. " + N",                v.dndPanel)
						exec(mod .. " + CTRL + N",         v.dndDismiss)
						exec(mod .. " + CTRL + SHIFT + N", v.dndToggle)

						-- =============================================================================
						-- SYSTEM & SESSION
						-- =============================================================================

						bind(mod .. " + CTRL + R",         hl.dsp.reload_config())
						exec(mod .. " + ESCAPE",           v.powermenu)
						exec(mod .. " + SHIFT + B",        "pkill -x waybar || waybar")
						exec(mod .. " + SHIFT + L",        v.lock)
						exec(mod .. " + CTRL + SHIFT + E", v.logout)
						exec(mod .. " + CTRL + SHIFT + P", v.suspend)
						exec(mod .. " + CTRL + SHIFT + R", v.reboot)
						exec(mod .. " + CTRL + SHIFT + S", v.shutdown)
						exec(mod .. " + CTRL + SHIFT + Q", "hyprshutdown")

						-- =============================================================================
						-- WORKSPACES & SCRATCHPAD
						-- =============================================================================

						bind(mod .. " + TAB",          hl.dsp.focus({ workspace = "previous" }))
						bind(mod .. " + CTRL + RIGHT", hl.dsp.focus({ workspace = "r+1" }))
						bind(mod .. " + CTRL + LEFT",  hl.dsp.focus({ workspace = "r-1" }))
						bind(mod .. " + CTRL + DOWN",  hl.dsp.focus({ workspace = "empty" }))

						local workspace_keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }
						for index, key in ipairs(workspace_keys) do
							local target = tostring(index)
							bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = target }))
							bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = target }))
							end

							-- Special Workspace (Magic)
							bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
							bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
							exec(mod .. " + T",         v.terminalScratchpad)
							exec(mod .. " + M",         v.message)
							exec(mod .. " + SHIFT + M", v.music)

							-- =============================================================================
							-- MOUSE & HARDWARE KEYS
							-- =============================================================================

							bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
							bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
							bind(mod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
							bind(mod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

							-- Volume & Brightness
							exec("XF86AudioRaiseVolume",  v.sysLevel .. " vol-up",   { locked = true, repeating = true })
							exec("XF86AudioLowerVolume",  v.sysLevel .. " vol-down", { locked = true, repeating = true })
							exec("XF86AudioMute",         v.sysLevel .. " vol-mute", { locked = true })
							exec("XF86AudioMicMute",      v.sysLevel .. " mic-mute", { locked = true })
							exec("XF86MonBrightnessUp",   v.sysLevel .. " bri-up",   { locked = true, repeating = true })
							exec("XF86MonBrightnessDown", v.sysLevel .. " bri-down", { locked = true, repeating = true })

							-- Media Player
							exec("XF86AudioNext",  "playerctl next",       { locked = true })
							exec("XF86AudioPrev",  "playerctl previous",   { locked = true })
							exec("XF86AudioPlay",  "playerctl play-pause", { locked = true })
							exec("XF86AudioPause", "playerctl play-pause", { locked = true })

							-- Hyprshade
							exec(mod .. " + F9",          "hyprshade on blue-light-filter")
							exec(mod .. " + F10",         "hyprshade on vibrance")
							exec(mod .. " + SHIFT + F10", "hyprshade off")
