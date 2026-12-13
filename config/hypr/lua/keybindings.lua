--  ██╗  ██╗███████╗██╗   ██╗██████╗ ██╗███╗   ██╗██████╗ ███████╗
--  ██║ ██╔╝██╔════╝╚██╗ ██╔╝██╔══██╗██║████╗  ██║██╔══██╗██╔════╝
--  █████╔╝ █████╗   ╚████╔╝ ██████╔╝██║██╔██╗ ██║██║  ██║███████╗
--  ██╔═██╗ ██╔══╝    ╚██╔╝  ██╔══██╗██║██║╚██╗██║██║  ██║╚════██║
--  ██║  ██╗███████╗   ██║   ██████╔╝██║██║ ╚████║██████╔╝███████║
--  ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═════╝ ╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  K E Y B I N D I N G S
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

local v = require("lua.variables")
local mod = v.mod

-- =============================================================================
-- WINDOW MANAGEMENT
-- =============================================================================

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mod .. " + SPACE", function()
local win = hl.get_active_window()
if not win then
	return
	end

	if win.floating then
		hl.dispatch(hl.dsp.window.float({ action = "unset" }))
		return
		end

		local monitor = win.monitor
		if not monitor then
			return
			end

			hl.dispatch(hl.dsp.window.float({ action = "set" }))

			hl.dispatch(hl.dsp.window.resize({
				x = math.floor(monitor.width * 0.55),
											 y = math.floor(monitor.height * 0.55),
											 exact = true,
			}))

			hl.dispatch(hl.dsp.window.center())
			end)
hl.bind("ALT + RETURN", hl.dsp.window.fullscreen())
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + G", hl.dsp.group.toggle())
hl.bind(mod .. " + U", hl.dsp.focus({ urgent_or_last = true }))

-- Focus, Resize & Move Window
local directions = {
	left = { dir = "l", x = -30, y = 0 },
	right = { dir = "r", x = 30, y = 0 },
	up = { dir = "u", x = 0, y = -30 },
	down = { dir = "d", x = 0, y = 30 },
}

for key, d in pairs(directions) do
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = d.dir }))
	hl.bind(mod .. " + CTRL + SHIFT + " .. key, hl.dsp.window.move({ direction = d.dir }))
	hl.bind(
		mod .. " + SHIFT + " .. key,
		 hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }),
			{ repeating = true }
	)
	end

	-- =============================================================================
	-- APPLICATIONS & UTILITIES
	-- =============================================================================

	hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(v.terminal))
	hl.bind(mod .. " + D", hl.dsp.exec_cmd(v.menu))
	hl.bind(mod .. " + SHIFT + D", hl.dsp.exec_cmd(v.quickMenu))
	hl.bind(mod .. " + B", hl.dsp.exec_cmd(v.browser))
	hl.bind(mod .. " + E", hl.dsp.exec_cmd(v.fileManager))
	hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd(v.terminalFm))
	hl.bind(mod .. " + C", hl.dsp.exec_cmd(v.editor))

	hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd(v.notes))
	hl.bind(mod .. " + SHIFT + A", hl.dsp.exec_cmd("pwvucontrol"))
	hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(v.systemMonitor))
	hl.bind(mod .. " + PERIOD", hl.dsp.exec_cmd(v.rofimoji))
	hl.bind(mod .. " + SLASH", hl.dsp.exec_cmd(v.keybinds))
	hl.bind(mod .. " + K", hl.dsp.exec_cmd("hyprpicker -a"))
	hl.bind(mod .. " + equal", hl.dsp.exec_cmd(v.calculator))

	-- Clipboard
	hl.bind(mod .. " + V", hl.dsp.exec_cmd(v.clipboard))
	hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd(v.clipboardcl))

	-- Screenshots & OCR
	hl.bind("Print", hl.dsp.exec_cmd(v.screenshot .. " full"))
	hl.bind("SHIFT + Print", hl.dsp.exec_cmd(v.screenshot .. " region"))
	hl.bind("CTRL + Print", hl.dsp.exec_cmd(v.screenshot .. " active"))
	hl.bind(mod .. " + O", hl.dsp.exec_cmd(v.screenshot .. " ocr"))

	-- Wallpapers
	hl.bind(mod .. " + W", hl.dsp.exec_cmd(v.wallpaper .. " select"))
	hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd(v.wallpaper .. " random"))

	-- Notifications (Mako / SwayNC + Waybar sync)
	hl.bind(mod .. " + N", hl.dsp.exec_cmd(v.dndPanel))
	hl.bind(mod .. " + CTRL + N", hl.dsp.exec_cmd(v.dndDismiss))
	hl.bind(mod .. " + CTRL + SHIFT + N", hl.dsp.exec_cmd(v.dndToggle))

	-- =============================================================================
	-- SYSTEM & SESSION
	-- =============================================================================

	hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd(v.powermenu))
	hl.bind(mod .. " + CTRL + R", hl.dsp.exec_cmd("hyprctl reload"))
	hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("sh -c 'pkill -x waybar; while pgrep -x waybar >/dev/null 2>&1; do sleep 0.1; done; exec waybar'"))

	hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd(v.lock))
	hl.bind(mod .. " + CTRL + SHIFT + P", hl.dsp.exec_cmd(v.suspend))
	hl.bind(mod .. " + CTRL + SHIFT + R", hl.dsp.exec_cmd(v.reboot))
	hl.bind(mod .. " + CTRL + SHIFT + S", hl.dsp.exec_cmd(v.shutdown))
	hl.bind(mod .. " + CTRL + SHIFT + Q", hl.dsp.exit())

	-- =============================================================================
	-- WORKSPACES & SCRATCHPAD
	-- =============================================================================

	hl.bind(mod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))
	hl.bind(mod .. " + CTRL + right", hl.dsp.focus({ workspace = "r+1" }))
	hl.bind(mod .. " + CTRL + left", hl.dsp.focus({ workspace = "r-1" }))
	hl.bind(mod .. " + CTRL + down", hl.dsp.focus({ workspace = "empty" }))

	local workspace_keys = {
		[1] = "1",
		[2] = "2",
		[3] = "3",
		[4] = "4",
		[5] = "5",
		[6] = "6",
		[7] = "7",
		[8] = "8",
		[9] = "9",
		[10] = "0",
	}

	for ws, key in pairs(workspace_keys) do
		local target = tostring(ws)
		hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = target }))
		hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = target }))
		end

		-- Special Workspace ("magic")
		hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
		hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
		hl.bind(mod .. " + T", hl.dsp.exec_cmd("[workspace special:magic] " .. v.terminal .. " --class scratchpad"))
		hl.bind(mod .. " + M", hl.dsp.exec_cmd("[workspace special:magic] " .. v.music))

		-- =============================================================================
		-- MOUSE BINDS
		-- =============================================================================

		hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
		hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
		hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true }) -- Left click
		hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- Right click

		-- =============================================================================
		-- HARDWARE MEDIA, BRIGHTNESS & SHADERS
		-- =============================================================================

		-- Volume & Mic
		hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(v.sysLevel .. " vol-up"),   { locked = true, repeating = true })
		hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(v.sysLevel .. " vol-down"), { locked = true, repeating = true })
		hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(v.sysLevel .. " vol-mute"), { locked = true })
		hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(v.sysLevel .. " mic-mute"), { locked = true })

		-- Brightness
		hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(v.sysLevel .. " bri-up"),   { locked = true, repeating = true })
		hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(v.sysLevel .. " bri-down"), { locked = true, repeating = true })

		-- Media Player
		local media_keys = {
			XF86AudioNext = "next",
			XF86AudioPrev = "previous",
			XF86AudioPlay = "play-pause",
			XF86AudioPause = "play-pause",
		}

		for key, action in pairs(media_keys) do
			hl.bind(key, hl.dsp.exec_cmd("playerctl " .. action), { locked = true })
			end

			-- Hyprshade
			hl.bind(mod .. " + F9", hl.dsp.exec_cmd("hyprshade on blue-light-filter"))
			hl.bind(mod .. " + F10", hl.dsp.exec_cmd("hyprshade on vibrance"))
			hl.bind(mod .. " + SHIFT + F10", hl.dsp.exec_cmd("hyprshade off"))
