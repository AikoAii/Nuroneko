-- ██╗███╗   ██╗██████╗ ██╗   ██╗████████╗
-- ██║████╗  ██║██╔══██╗██║   ██║╚══██╔══╝
-- ██║██╔██╗ ██║██████╔╝██║   ██║   ██║
-- ██║██║╚██╗██║██╔═══╝ ██║   ██║   ██║
-- ██║██║ ╚████║██║     ╚██████╔╝   ██║
-- ╚═╝╚═╝  ╚═══╝╚═╝      ╚═════╝    ╚═╝

hl.config({
    input = {
        -- Keyboard
        kb_layout          = "us",
        kb_variant         = "",
        kb_options         = "", -- e.g. "caps:escape" or "grp:alt_shift_toggle"
        numlock_by_default = true,
        repeat_rate        = 50,
        repeat_delay       = 250,

        -- Pointer & focus
        follow_mouse                = 1,
        mouse_refocus               = true,
        float_switch_override_focus = 1,
        special_fallthrough         = true,
        sensitivity                 = 0.0,
        accel_profile               = "flat",

        -- Touchpad
        touchpad = {
            disable_while_typing    = true,
            natural_scroll          = false,
            scroll_factor           = 0.8,
            tap_to_click            = true,
            tap_and_drag            = true,
            drag_lock               = 0, -- 0 = off, 1 = timeout, 2 = sticky
            clickfinger_behavior    = true,
            middle_button_emulation = false,
        },
    },

    -- Touchpad workspace swipe behavior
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

-- Per-device overrides (put machine-specific devices in lua/local.lua)
-- Run `hyprctl devices` to find exact device names
-- hl.device({
--     name          = "your-mouse-name",
--     sensitivity   = 0.2,
--     accel_profile = "flat",
-- })
