-- ███████╗███╗   ██╗██╗   ██╗██╗██████╗  ██████╗ ███╗   ██╗███╗   ███╗███████╗███╗   ██╗████████╗
-- ██╔════╝████╗  ██║██║   ██║██║██╔══██╗██╔═══██╗████╗  ██║████╗ ████║██╔════╝████╗  ██║╚══██╔══╝
-- █████╗  ██╔██╗ ██║██║   ██║██║██████╔╝██║   ██║██╔██╗ ██║██╔████╔██║█████╗  ██╔██╗ ██║   ██║
-- ██╔══╝  ██║╚██╗██║╚██╗ ██╔╝██║██╔══██╗██║   ██║██║╚██╗██║██║╚██╔╝██║██╔══╝  ██║╚██╗██║   ██║
-- ███████╗██║ ╚████║ ╚████╔╝ ██║██║  ██║╚██████╔╝██║ ╚████║██║ ╚═╝ ██║███████╗██║ ╚████║   ██║
-- ╚══════╝╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝     ╚═╝╚══════╝╚═╝  ╚═══╝   ╚═╝

-- Check if an executable exists in PATH
local function quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function has_bin(name)
    if type(name) ~= "string" or name == "" then return false end
    local path = os.getenv("PATH") or ""
    for dir in path:gmatch("[^:]+") do
        local full = dir .. "/" .. name
        local ok = os.execute("test -f " .. quote(full) .. " && test -x " .. quote(full))
        if ok == true or ok == 0 then
            return true
        end
    end
    return false
end

-- Session identity
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE",    "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Prepend user binary directories safely
local home = os.getenv("HOME")
if home and home ~= "" then
    local path = os.getenv("PATH") or ""
    local padded = ":" .. path .. ":"
    local changed = false

    for _, dir in ipairs({ home .. "/bin", home .. "/.local/bin" }) do
        if not padded:find(":" .. dir .. ":", 1, true) then
            path = path ~= "" and (dir .. ":" .. path) or dir
            padded = ":" .. path .. ":"
            changed = true
        end
    end

    if changed then
        hl.env("PATH", path)
    end
end

-- Cursor (single source of truth; autostart.sh reads these env vars)
local cursor_theme = "arisu" -- empty = system default
local cursor_size = "24"

if cursor_theme ~= "" then
    hl.env("XCURSOR_THEME",    cursor_theme)
    hl.env("HYPRCURSOR_THEME", cursor_theme)
end
hl.env("XCURSOR_SIZE",    cursor_size)
hl.env("HYPRCURSOR_SIZE", cursor_size)

-- GUI toolkits
hl.env("GDK_BACKEND",                        "wayland,x11,*")
hl.env("QT_QPA_PLATFORM",                    "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR",        "1")
hl.env("CLUTTER_BACKEND",                    "wayland")
hl.env("_JAVA_AWT_WM_NONREPARENTING",        "1")

if not os.getenv("QT_QPA_PLATFORMTHEME") then
    if has_bin("qt6ct") then
        hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
    elseif has_bin("qt5ct") then
        hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
    end
end

-- Browsers & Electron
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND",           "1")
