-- ███╗   ███╗██╗███████╗ ██████╗
-- ████╗ ████║██║██╔════╝██╔════╝
-- ██╔████╔██║██║███████╗██║
-- ██║╚██╔╝██║██║╚════██║██║
-- ██║ ╚═╝ ██║██║███████║╚██████╗
-- ╚═╝     ╚═╝╚═╝╚══════╝ ╚═════╝

hl.config({
    misc = {
        disable_hyprland_logo        = true,
        disable_splash_rendering     = true,
        force_default_wallpaper      = 0,

            vrr                          = 2, -- 0: off | 1: always | 2: fullscreen
            mouse_move_enables_dpms      = true,
            key_press_enables_dpms       = true,

            focus_on_activate            = true,
            allow_session_lock_restore   = true,
            close_special_on_empty       = true,
            on_focus_under_fullscreen    = 2,
            enable_anr_dialog            = true,
            anr_missed_pings             = 5,

            animate_manual_resizes       = true, -- set false on low-spec hardware
            animate_mouse_windowdragging = true,
            middle_click_paste           = true,

            enable_swallow               = true,
            swallow_regex                = "^(kitty|foot|[Aa]lacritty|wezterm|org\\.wezfurlong\\.wezterm|ghostty|com\\.mitchellh\\.ghostty|[Xx][Tt]erm)$",
          initial_workspace_tracking   = 1,
    },

    cursor = {
        no_hardware_cursors = 2, -- 2: auto
        inactive_timeout    = 5,
        hide_on_key_press   = true,
        no_warps            = false,
        persistent_warps    = true,
    },

    render = {
        direct_scanout = 2, -- 0: off | 1: on | 2: auto
    },

    xwayland = {
        enabled              = true,
        use_nearest_neighbor = false,
        force_zero_scaling   = true,
    },
})
