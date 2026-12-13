--  ███╗   ███╗██╗███████╗ ██████╗
--  ████╗ ████║██║██╔════╝██╔════╝
--  ██╔████╔██║██║███████╗██║
--  ██║╚██╔╝██║██║╚════██║██║
--  ██║ ╚═╝ ██║██║███████║╚██████╗
--  ╚═╝     ╚═╝╚═╝╚══════╝ ╚═════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  M I S C
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- Nuroneko | Window Behavior, Cursor, Render & XWayland

local vars = require("lua.variables")

local FEATURES = {
    xwayland           = true,
    anr_protection     = true,
    auto_close_special = true,
    middle_click_paste = true,
    swallow            = true,
    low_power_mode     = false, -- Set true on low-spec laptops to disable resize/drag animations
}

-- Ambil basename terminal dari vars.terminal (mis. "/usr/bin/kitty" -> "kitty")
local swallow_terms = { "kitty", "foot", "alacritty", "wezterm", "ghostty" }
local active_cmd    = (vars.terminal or ""):match("^(%S+)")
local active_term   = active_cmd and active_cmd:match("([^/]+)$") or nil

if active_term and active_term ~= "" then
    local exists = false
    for _, name in ipairs(swallow_terms) do
        if name == active_term then
            exists = true
            break
            end
            end
            if not exists then
                swallow_terms[#swallow_terms + 1] = active_term
                end
                end

                local function escape_regex(str)
                return str:gsub("([%^%$%(%)%[%]%*%+%-%?%.])", "\\%1")
                end

                local escaped_terms = {}
                for i, name in ipairs(swallow_terms) do
                    escaped_terms[i] = escape_regex(name)
                    end

                    hl.config({
                        misc = {
                            disable_hyprland_logo        = true,
                            disable_splash_rendering     = true,
                            force_default_wallpaper      = 0,

                                vrr                          = 2, -- 0: off | 1: always | 2: fullscreen only
                                mouse_move_enables_dpms      = true,
                                key_press_enables_dpms       = true,

                                focus_on_activate            = true,
                                allow_session_lock_restore   = true,
                                close_special_on_empty       = FEATURES.auto_close_special,
                                on_focus_under_fullscreen    = 2,
                                enable_anr_dialog            = FEATURES.anr_protection,
                                anr_missed_pings             = 5,

                                animate_manual_resizes       = not FEATURES.low_power_mode,
                                animate_mouse_windowdragging = not FEATURES.low_power_mode,
                                middle_click_paste           = FEATURES.middle_click_paste,

                                enable_swallow               = FEATURES.swallow,
                                swallow_regex                = "^(" .. table.concat(escaped_terms, "|") .. ")$",
                              initial_workspace_tracking   = 1,
                        },

                        cursor = {
                            no_hardware_cursors = 2, -- Auto-disable hardware cursors when tearing
                            inactive_timeout    = 5,
                            hide_on_key_press   = true,
                            no_warps            = false,
                            persistent_warps    = true,
                        },

                        render = {
                            direct_scanout = 2, -- Auto: enable for game content
                        },

                        xwayland = {
                            enabled              = FEATURES.xwayland,
                            use_nearest_neighbor = false,
                            force_zero_scaling   = true,
                        },
                    })
