--  ███████╗██╗   ██╗███████╗███╗   ██╗████████╗███████╗
--  ██╔════╝██║   ██║██╔════╝████╗  ██║╚══██╔══╝██╔════╝
--  █████╗  ██║   ██║█████╗  ██╔██╗ ██║   ██║   ███████╗
--  ██╔══╝  ╚██╗ ██╔╝██╔══╝  ██║╚██╗██║   ██║   ╚════██║
--  ███████╗ ╚████╔╝ ███████╗██║ ╚████║   ██║   ███████║
--  ╚══════╝  ╚═══╝  ╚══════╝╚═╝  ╚═══╝   ╚═╝   ╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  E V E N T S
-- Reactive Hyprland 0.57.x Lua Event Hooks
-- --------------------------------------------------------------------------------------------------

local sys      = require("lua.lib.sys")
local settings = require("lua.settings")

local cfg = settings.events or {}

if cfg.notify_monitor_hotplug ~= false then
    hl.on("monitor.added", function(mon)
        local label = (mon and mon.name and mon.name ~= "") and mon.name or "Unknown"
        sys.notify("Monitor connected: " .. label, { icon = "info", timeout = 2500 })
    end)

    hl.on("monitor.removed", function(mon)
        local label = (mon and mon.name and mon.name ~= "") and mon.name or "Unknown"
        sys.notify("Monitor disconnected: " .. label, { icon = "warn", timeout = 2500 })
    end)
end

if cfg.notify_screenshare ~= false then
    hl.on("screenshare.state", function(active, _, name)
        local target = (name and name ~= "") and (" (" .. name .. ")") or ""
        if active then
            sys.notify("Screenshare started" .. target, { icon = "warn", timeout = 2500 })
        else
            sys.notify("Screenshare stopped" .. target, { icon = "ok", timeout = 2000 })
        end
    end)
end
