--  ██╗███╗   ██╗██████╗ ██╗   ██╗████████╗
--  ██║████╗  ██║██╔══██╗██║   ██║╚══██╔══╝
--  ██║██╔██╗ ██║██████╔╝██║   ██║   ██║
--  ██║██║╚██╗██║██╔═══╝ ██║   ██║   ██║
--  ██║██║ ╚████║██║     ██║   ██║   ██║
--  ╚═╝╚═╝  ╚═══╝╚═╝     ╚██████╔╝   ██║
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  I N P U T
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- Nuroneko | Keyboard, Pointer, Touchpad & Gestures

local KEYBOARD = {
    layout  = "us",
    variant = "",
    options = "", -- e.g. "caps:escape" or "grp:alt_shift_toggle"
    numlock = true,
}

local DEVICES = {
    {
        enabled       = true,
        name          = "fantech-fantech-kanata-s-vx9s",
        sensitivity   = 0.2,
        accel_profile = "flat",
    },
}

hl.config({
    input = {
        kb_layout                   = KEYBOARD.layout,
        kb_variant                  = KEYBOARD.variant,
        kb_options                  = KEYBOARD.options,
        numlock_by_default          = KEYBOARD.numlock,
        repeat_rate                 = 50,
        repeat_delay                = 250,

        follow_mouse                = 1,
        mouse_refocus               = true,
        float_switch_override_focus = 1,
        special_fallthrough         = true,
        sensitivity                 = 0.0,
        accel_profile               = "flat",
        force_no_accel              = false,

            touchpad = {
                disable_while_typing    = true,
                natural_scroll          = false,
                scroll_factor           = 0.8,
                tap_to_click            = true,
                tap_and_drag            = true,
                drag_lock               = 0, -- 0 = disable, 1 = timeout, 2 = sticky
                clickfinger_behavior    = true,
                middle_button_emulation = false,
            },
    },

    gestures = {
        workspace_swipe_distance                 = 350,
        workspace_swipe_invert                   = true,
        workspace_swipe_min_speed_to_force       = 25,
        workspace_swipe_cancel_ratio             = 0.4,
        workspace_swipe_create_new               = true,
        workspace_swipe_direction_lock           = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_forever                  = false,
    },
})

for _, dev in ipairs(DEVICES) do
    if dev.enabled ~= false then
        local cfg = {}
        for k, v in pairs(dev) do
            if k ~= "enabled" then
                cfg[k] = v
                end
                end
                hl.device(cfg)
                end
                end
