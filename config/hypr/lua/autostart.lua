--  █████╗ ██╗   ██╗████████╗ ██████╗ ███████╗████████╗ █████╗ ██████╗ ████████╗
-- ██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗██╔════╝╚══██╔══╝██╔══██╗██╔══██╗╚══██╔══╝
-- ███████║██║   ██║   ██║   ██║   ██║███████╗   ██║   ███████║██████╔╝   ██║
-- ██╔══██║██║   ██║   ██║   ██║   ██║╚════██║   ██║   ██╔══██║██╔══██╗   ██║
-- ██║  ██║╚██████╔╝   ██║   ╚██████╔╝███████║   ██║   ██║  ██║██║  ██║   ██║
-- ╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝ ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  A U T O S T A R T
-- Native Hyprland Lua Configuration (Artix Linux / dinit)
-- --------------------------------------------------------------------------------------------------

local theme = require("lua.theme")
local vars  = require("lua.variables")
local exec  = hl.exec_cmd

-- Opsi: "mako" | "swaync"
local NOTIFY_DAEMON = "mako"

local function shell_quote(val)
return "'" .. tostring(val):gsub("'", "'\\''") .. "'"
end

local function exec_once(proc_name, cmd)
exec(string.format(
    "pgrep -x %s >/dev/null 2>&1 || exec %s",
    shell_quote(proc_name),
                   cmd
))
end

local function exec_once_match(pattern, cmd)
exec(string.format(
    "pgrep -f %s >/dev/null 2>&1 || exec %s",
    shell_quote(pattern),
                   cmd
))
end

hl.on("hyprland.start", function()
-- Environment
exec("dbus-update-activation-environment --all")

-- Audio (PipeWire - aman bila sudah dijalankan oleh dinit user service)
exec_once("pipewire", "pipewire")
exec_once("pipewire-pulse", "pipewire-pulse")
exec_once("wireplumber", "wireplumber")

-- Authentication Agent & Keyring
exec_once(
    "polkit-gnome-authentication-agent-1",
    "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
)
exec_once("gnome-keyring-daemon", "gnome-keyring-daemon --start --components=secrets")

-- Core Desktop UI
exec_once("waybar", "waybar")
if NOTIFY_DAEMON == "swaync" then
    exec_once("swaync", "swaync")
    else
        exec_once("mako", "mako")
        end
        exec_once("hypridle", "hypridle")

        -- Wallpaper (menjalankan awww-daemon --format xrgb & memulihkan wallpaper terakhir)
exec((vars.wallpaper or "wallpaper") .. " restore")

-- Clipboard
exec("wl-paste --type text --watch cliphist store")
exec("wl-paste --type image --watch cliphist store")

-- System Tray Applets
exec_once("nm-applet", "nm-applet --indicator")
exec_once("blueman-applet", "blueman-applet")
exec_once("udiskie", "udiskie --tray")

-- GTK Appearance
if type(theme.cursor) == "table" then
    exec(string.format("gsettings set org.gnome.desktop.interface cursor-theme %s", shell_quote(theme.cursor.theme)))
    exec(string.format("gsettings set org.gnome.desktop.interface cursor-size %d", tonumber(theme.cursor.size) or 24))
    end
    if type(theme.gtk) == "table" and theme.gtk.color_scheme then
        exec(string.format("gsettings set org.gnome.desktop.interface color-scheme %s", shell_quote(theme.gtk.color_scheme)))
        end
        end)
