--   ███╗   ███╗ ██████╗ ███╗   ██╗██╗████████╗ ██████╗ ██████╗ ███████╗
--   ████╗ ████║██╔═══██╗████╗  ██║██║╚══██╔══╝██╔═══██╗██╔══██╗██╔════╝
--   ██╔████╔██║██║   ██║██╔██╗ ██║██║   ██║   ██║   ██║██████╔╝███████╗
--   ██║╚██╔╝██║██║   ██║██║╚██╗██║██║   ██║   ██║   ██║██╔══██╗╚════██║
--   ██║ ╚═╝ ██║╚██████╔╝██║ ╚████║██║   ██║   ╚██████╔╝██║   ██║███████║
--   ╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝   ╚═╝    ╚═════╝ ╚═╝   ╚═╝╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  M O N I T O R S
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- Nuroneko | Display & Monitor Profiles

-- Options: "auto" | "laptop_hidpi" | "dual_extend" | "mirror"
local ACTIVE_PROFILE = "auto"
local FALLBACK_AUTO  = true -- Catch-all rule so newly plugged monitors never stay blank

local PROFILES = {
    auto = {},

    laptop_hidpi = {
        { output = "eDP-1", mode = "preferred", position = "0x0", scale = 1.25 },
    },

    dual_extend = {
        { output = "eDP-1",    mode = "preferred", position = "0x0",  scale = 1 },
        { output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1 },
    },

    mirror = {
        { output = "eDP-1",    mode = "preferred", position = "0x0",  scale = 1 },
        { output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1, mirror = "eDP-1" },
    },
}

local profile = assert(PROFILES[ACTIVE_PROFILE], "Unknown monitor profile: " .. tostring(ACTIVE_PROFILE))

for _, mon in ipairs(profile) do
    hl.monitor(mon)
    end

    if FALLBACK_AUTO then
        hl.monitor({
            output   = "",
            mode     = "preferred",
            position = "auto",
            scale    = 1,
        })
        end
