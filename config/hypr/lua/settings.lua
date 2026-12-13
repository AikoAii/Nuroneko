--  ███████╗███████╗████████╗████████╗██╗███╗   ██╗ ██████╗ ███████╗
--  ██╔════╝██╔════╝╚══██╔══╝╚══██╔══╝██║████╗  ██║██╔════╝ ██╔════╝
--  ███████╗█████╗     ██║      ██║   ██║██╔██╗ ██║██║  ███╗███████╗
--  ╚════██║██╔══╝     ██║      ██║   ██║██║╚██╗██║██║   ██║╚════██║
--  ███████║███████╗   ██║      ██║   ██║██║ ╚████║╚██████╔╝███████║
--  ╚══════╝╚══════╝   ╚═╝      ╚═╝   ╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  P E R S O N A L  S E T T I N G S
-- Centralized Personal Preferences (Edit here instead of hunting across modules)
-- --------------------------------------------------------------------------------------------------

local home       = os.getenv("HOME") or ""
local xdg_config = os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")
local xdg_data   = os.getenv("XDG_DATA_HOME") or (home .. "/.local/share")
local theme      = require("lua.theme")
local P          = theme.palette

local settings = {
    -- Primary modifier key ("SUPER" | "ALT")
    mod = "SUPER",

    -- =========================================================================
    -- APPLICATIONS (set any key to a string to force a specific binary/command)
    -- =========================================================================
    apps = {
        terminal     = nil, -- Auto: kitty -> foot -> alacritty -> wezterm -> xterm
        file_manager = nil, -- Auto: nemo -> thunar -> nautilus -> dolphin -> pcmanfm
        menu         = nil, -- Auto: rofi -show drun -> fuzzel -> wofi --show drun
        browser      = nil, -- Auto: zen-browser -> zen -> firefox -> librewolf -> brave -> chromium
        editor       = nil, -- Auto: zeditor -> zed -> code -> codium
        message      = nil, -- Auto: serein.AppImage -> vesktop -> zapfast
        music        = nil, -- Auto: spotify -> amberol -> vlc
        notes        = nil, -- Auto: obsidian -> logseq
    },

    -- =========================================================================
    -- ENVIRONMENT
    -- =========================================================================
    environment = {
        modules = {
            session_identity = true,
            cursor           = true,
            toolkits         = true,
            browsers         = true,
            gpu_env          = true,
        },
        -- Options: "auto" (uses qt6ct/qt5ct if installed) | "qt6ct" | "qt5ct" | nil
        qt_platform_theme = "auto",
        -- Manual GPU overrides if needed (e.g. proprietary NVIDIA)
        gpu_env           = {},
    },

    -- =========================================================================
    -- MONITORS
    -- =========================================================================
    monitor = {
        -- Options: "auto" | "laptop_hidpi" | "dual_extend" | "mirror"
        active_profile = "auto",
        fallback_auto  = true,
        fallback_scale = "auto",
        notify_hotplug = true,

        profiles = {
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
        },
    },

    -- =========================================================================
    -- INPUT & GESTURES
    -- =========================================================================
    input = {
        keyboard = {
            layout       = "us",
            variant      = "",
            options      = "", -- e.g. "caps:escape" or "grp:alt_shift_toggle"
            numlock      = true,
            repeat_rate  = 50,
            repeat_delay = 250,
        },
        pointer = {
            follow_mouse                = 1,
            mouse_refocus               = true,
            float_switch_override_focus = 1,
            focus_on_close              = 1,
            special_fallthrough         = true,
            sensitivity                 = 0.0,
            accel_profile               = "flat",
            force_no_accel              = false,
        },
        touchpad = {
            disable_while_typing    = true,
            natural_scroll          = false,
            scroll_factor           = 0.8,
            tap_to_click            = true,
            tap_and_drag            = true,
            drag_lock               = 0, -- 0: disable | 1: timeout | 2: sticky
            clickfinger_behavior    = true,
            middle_button_emulation = false,
        },
        gesture_opts = {
            workspace_swipe_distance                 = 350,
            workspace_swipe_invert                   = true,
            workspace_swipe_min_speed_to_force       = 25,
            workspace_swipe_cancel_ratio             = 0.4,
            workspace_swipe_create_new               = true,
            workspace_swipe_direction_lock           = true,
            workspace_swipe_direction_lock_threshold = 10,
            workspace_swipe_forever                  = false,
        },
        -- Hyprland 0.57+ 1:1 touchpad gestures (hl.gesture)
        trackpad_gestures = {
            { fingers = 3, direction = "horizontal", action = "workspace" },
            { fingers = 3, direction = "up",   mods = "SUPER", action = "fullscreen" },
            { fingers = 3, direction = "down", mods = "SUPER", action = "float" },
        },
        devices = {
            {
                enabled       = true,
                name          = "fantech-fantech-kanata-s-vx9s",
                sensitivity   = 0.2,
                accel_profile = "flat",
            },
        },
    },

    -- =========================================================================
    -- LAYOUT
    -- =========================================================================
    layout = {
        active      = "dwindle", -- "dwindle" | "master" | "scrolling"
        cycle_order = { "dwindle", "master", "scrolling" },

        modules = {
            default_workspace = false,
            scratchpad_style  = true,
            smart_gaps        = false,
            smart_gaps_sharp  = false,
        },

        dwindle = {
            preserve_split      = true,
            smart_split         = false,
            smart_resizing      = true,
            force_split         = 2,
            default_split_ratio = 1.0,
        },
        master = {
            new_status     = "slave",
            new_on_top     = false,
            mfact          = 0.55,
            orientation    = "left",
            smart_resizing = true,
        },
        scrolling = {
            column_width             = 0.65,
            fullscreen_on_one_column = true,
            focus_fit_method         = 1,
            follow_focus             = 1,
            direction                = "right",
        },
    },

    -- =========================================================================
    -- APPEARANCE & MOTION
    -- =========================================================================
    appearance = {
        gaps_in                 = 5,
        gaps_out                = 10,
        float_gaps              = 0,
        gaps_workspaces         = 10,
        border_size             = 2,
        resize_on_border        = true,
        extend_border_grab_area = 15,
        hover_icon_on_border    = true,
        allow_tearing           = false,

        snap = {
            enabled        = true,
            window_gap     = 10,
            monitor_gap    = 10,
            border_overlap = false,
            respect_gaps   = true,
        },

        rounding              = 12,
        rounding_power        = 2.4,
        active_opacity        = 1.0,
        inactive_opacity      = 0.95,
        fullscreen_opacity    = 1.0,
        border_part_of_window = true,

        dim_inactive = true,
        dim_strength = 0.08,
        dim_special  = 0.35,
        dim_modal    = true,
        dim_around   = 0.4,

        blur = {
            enabled            = true,
            size               = 6,
            passes             = 2,
            noise              = 0.015,
            contrast           = 1.05,
            brightness         = 0.90,
            vibrancy           = 0.20,
            vibrancy_darkness  = 0.15,
            ignore_opacity     = true,
            new_optimizations  = true,
            xray               = false,
            popups             = true,
            popups_ignorealpha = 0.2,
            special            = false,
        },

        shadow = {
            enabled        = true,
            range          = 12,
            render_power   = 3,
            color          = theme.rgba(P.crust, "e6"),
            color_inactive = theme.rgba(P.crust, "55"),
        },

        group = {
            col = {
                active          = theme.rgb(P.mauve),
                inactive        = theme.rgba(P.surface1, "99"),
                locked_active   = theme.rgb(P.peach),
                locked_inactive = theme.rgba(P.surface0, "99"),
            },
            groupbar = {
                enabled              = true,
                font_family          = theme.fonts.mono,
                font_size            = 10,
                height               = 18,
                indicator_height     = 3,
                rounding             = 6,
                gradients            = true,
                render_titles        = true,
                text_color           = theme.rgb(P.text),
                text_color_inactive  = theme.rgb(P.subtext0),
                active               = theme.rgba(P.mauve, "cc"),
                inactive             = theme.rgba(P.surface0, "aa"),
                locked_active        = theme.rgba(P.peach, "cc"),
                locked_inactive      = theme.rgba(P.surface1, "aa"),
            },
        },

        animations_enabled = true,
    },

    -- =========================================================================
    -- WINDOW & LAYER RULES
    -- =========================================================================
    rules = {
        active_opacity_preset = "nuroneko_glass",
        opacity_presets = {
            nuroneko_glass = {
                default  = nil,
                opaque   = "1 override 1 override",
                terminal = "0.94 override 0.88 override",
                utility  = "0.90 override 0.85 override",
            },
            solid = {
                default  = nil,
                opaque   = "1 override 1 override",
                terminal = "1 override 1 override",
                utility  = "1 override 1 override",
            },
            translucent = {
                default  = nil,
                opaque   = "1 override 1 override",
                terminal = "0.90 override 0.82 override",
                utility  = "0.88 override 0.80 override",
            },
        },
        modules = {
            core_fixes    = true,
            opacity_rules = true,
            floating_apps = true,
            pip_window    = true,
            idle_inhibit  = true,
            layer_rules   = true,
            blur_waybar   = false,
            gaming_perf   = true,
        },
    },

    -- =========================================================================
    -- MISC, CURSOR, RENDER & BINDS BEHAVIOR
    -- =========================================================================
    misc = {
        features = {
            xwayland           = true,
            anr_protection     = true,
            auto_close_special = true,
            middle_click_paste = true,
            swallow            = true,
            low_power_mode     = false,
        },
        vrr                         = 2, -- 0: off | 1: always | 2: fullscreen only
        anr_missed_pings            = 5,
        cursor_inactive_timeout     = 5,
        direct_scanout              = 2, -- 0: off | 1: on | 2: auto (games)
        cm_enabled                  = true,
        workspace_back_and_forth    = 0,
        allow_workspace_cycles      = true,
        hide_special_on_ws_change   = true,
        window_dir_monitor_fallback = true,
    },

    -- =========================================================================
    -- KEYBINDINGS & INTERACTION
    -- =========================================================================
    keybinds = {
        float_ratio   = 0.55,
        resize_step   = 35,
        zoom_step     = 0.25,
        zoom_max      = 3.0,
        ui_file       = xdg_config .. "/hypr/keybinds_ui.txt",
        scratch_class = "scratchpad",
        wlogout       = {
            buttons_per_row = 3,
            col_spacing     = 16,
            row_spacing     = 16,
            margin_v_ratio  = 0.22, -- ~240px on 1080p
            margin_h_ratio  = 0.22, -- ~420px on 1920px
        },
    },

    -- =========================================================================
    -- AUTOSTART
    -- =========================================================================
    autostart = {
        modules = {
            dbus_env   = true,
            keyring    = true,
            polkit     = true,
            portals    = true,
            pipewire   = true,
            bar        = true,
            notify     = true,
            idle       = true,
            clipboard  = true,
            wallpaper  = true,
            osd        = true,
            network    = true,
            bluetooth  = true,
            udiskie    = true,
            gtk_sync   = true,
        },
        wallpaper_file   = xdg_data .. "/wallpapers/current",
        wallpaper_format = "xrgb", -- valid awww-daemon formats: argb | abgr | rgb | bgr
        polkit_bins      = {
            "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1",
            "/usr/lib/hyprpolkitagent",
        },
        portal_bins      = {
            "/usr/lib/xdg-desktop-portal-hyprland",
            "/usr/lib/xdg-desktop-portal",
        },
    },

    -- =========================================================================
    -- EVENTS
    -- =========================================================================
    events = {
        notify_monitor_hotplug = true,
        notify_screenshare     = true,
    },
}

return settings
