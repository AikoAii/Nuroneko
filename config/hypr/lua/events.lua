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

local function notify(msg)
    local quoted = "'" .. tostring(msg):gsub("'", "'\\''") .. "'"
    hl.exec_cmd("command -v notify-send >/dev/null 2>&1 && notify-send -a Hyprland " .. quoted)
end

local cfg = {
    notify_monitor_hotplug = true,
    notify_screenshare     = true,
}

if cfg.notify_monitor_hotplug then
    hl.on("monitor.added", function(mon)
        local label = (mon and mon.name and mon.name ~= "") and mon.name or "Unknown"
        notify("Monitor connected: " .. label)
    end)

    hl.on("monitor.removed", function(mon)
        local label = (mon and mon.name and mon.name ~= "") and mon.name or "Unknown"
        notify("Monitor disconnected: " .. label)
    end)
end

if cfg.notify_screenshare then
    hl.on("screenshare.state", function(active, _, name)
        local target = (name and name ~= "") and (" (" .. name .. ")") or ""
        if active then
            notify("Screenshare started" .. target)
        else
            notify("Screenshare stopped" .. target)
        end
    end)
end
