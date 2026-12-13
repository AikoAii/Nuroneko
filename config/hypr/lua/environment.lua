--  ███████╗███╗   ██╗██╗   ██╗██╗██████╗  ██████╗ ███╗   ██╗███╗   ███╗███████╗███╗   ██╗████████╗
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  E N V I R O N M E N T
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- Nuroneko | Session Environment & Toolkit Variables

local theme = require("lua.theme")
assert(type(theme) == "table", "[Nuroneko] lua.theme must return a table")

local MODULES = {
    session_identity = true,
    cursor           = true,
    toolkits         = true,
    browsers         = true,
    gpu_env          = true,
}

-- Options: "auto" (uses qt6ct/qt5ct if installed) | "qt6ct" | "qt5ct" | nil
local QT_PLATFORM_THEME = "auto"

local GPU_ENV = {}

local function bin_in_path(name)
local quoted = "'" .. name:gsub("'", "'\\''") .. "'"
local pipe = io.popen("command -v " .. quoted .. " >/dev/null 2>&1 && printf 1", "r")
if not pipe then
    return false
    end
    local out = pipe:read("*a")
    pipe:close()
    return out == "1"
    end

    -- 1. Session identity & user binaries
    if MODULES.session_identity then
        hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
        hl.env("XDG_SESSION_TYPE",    "wayland")
        hl.env("XDG_SESSION_DESKTOP", "Hyprland")

        local home = os.getenv("HOME") or ""
        local path = os.getenv("PATH") or ""
        if home ~= "" then
            local local_bin = home .. "/.local/bin"
            local user_bin  = home .. "/bin"
            if not path:find(local_bin, 1, true) then
                path = local_bin .. ":" .. path
                end
                if not path:find(user_bin, 1, true) then
                    path = user_bin .. ":" .. path
                    end
                    hl.env("PATH", path)
                    end
                    end

                    -- 2. Cursor
                    if MODULES.cursor then
                        local cursor = assert(type(theme.cursor) == "table" and theme.cursor, "[Nuroneko] theme.cursor is missing")
                        local size   = tonumber(cursor.size)

                        assert(type(cursor.theme) == "string" and cursor.theme ~= "", "[Nuroneko] theme.cursor.theme is invalid")
                        assert(size and size > 0 and size % 1 == 0, "[Nuroneko] theme.cursor.size must be a positive integer")

                        hl.env("XCURSOR_THEME",    cursor.theme)
                        hl.env("XCURSOR_SIZE",     tostring(size))
                        hl.env("HYPRCURSOR_THEME", cursor.theme)
                        hl.env("HYPRCURSOR_SIZE",  tostring(size))
                        end

                        -- 3. GUI toolkits
                        if MODULES.toolkits then
                            hl.env("GDK_BACKEND",                        "wayland,x11,*")
                            hl.env("QT_QPA_PLATFORM",                    "wayland;xcb")
                            hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
                            hl.env("QT_AUTO_SCREEN_SCALE_FACTOR",        "1")
                            hl.env("CLUTTER_BACKEND",                    "wayland")
                            hl.env("_JAVA_AWT_WM_NONREPARENTING",        "1")

                            local qt_theme = QT_PLATFORM_THEME
                            if qt_theme == "auto" then
                                qt_theme = bin_in_path("qt6ct") and "qt6ct" or (bin_in_path("qt5ct") and "qt5ct" or nil)
                                end
                                if qt_theme then
                                    hl.env("QT_QPA_PLATFORMTHEME", qt_theme)
                                    end
                                    end

                                    -- 4. Browsers & Electron
                                    if MODULES.browsers then
                                        hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
                                        hl.env("MOZ_ENABLE_WAYLAND",           "1")
                                        end

                                        -- 5. Optional GPU overrides
                                        if MODULES.gpu_env then
                                            for name, value in pairs(GPU_ENV) do
                                                hl.env(name, value)
                                                end
                                                end
