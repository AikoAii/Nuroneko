--  █████╗ ██████╗ ██████╗ ███████╗ █████╗ ██████╗  █████╗ ███╗   ██╗ ██████╗███████╗
-- ██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗██╔══██╗██╔══██╗████╗  ██║██╔════╝██╔════╝
-- ███████║██████╔╝██████╔╝█████╗  ███████║██████╔╝███████║██╔██╗ ██║██║     █████╗
-- ██╔══██║██╔═══╝ ██╔═══╝ ██╔══╝  ██╔══██║██╔══██╗██╔══██║██║╚██╗██║██║     ██╔══╝
-- ██║  ██║██║     ██║     ███████╗██║  ██║██║  ██║██║  ██║██║ ╚████║╚██████╗███████╗
-- ╚═╝  ╚═╝╚═╝     ╚═╝     ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝ ╚═════╝╚══════╝

-- Colors (Catppuccin Mocha defaults; edit to retheme)
local active_start    = "rgb(cba6f7)"
local active_end      = "rgb(b4befe)"
local inactive_border = "rgba(45475a88)"
local shadow_active   = "rgba(11111bcc)"
local shadow_inactive = "rgba(11111b44)"

hl.config({
    general = {
        gaps_in                 = 5,
        gaps_out                = 10,
        float_gaps              = 0,
        gaps_workspaces         = 10,
        border_size             = 2,

        col = {
            active_border = {
                colors = { active_start, active_end },
                angle  = 45,
            },
            inactive_border = inactive_border,
        },

        resize_on_border        = true,
        extend_border_grab_area = 15,
        hover_icon_on_border    = true,
        allow_tearing           = false,
    },

    decoration = {
        rounding              = 12,
        rounding_power        = 2.4,

        active_opacity        = 1.0,
        inactive_opacity      = 0.96,
        fullscreen_opacity    = 1.0,
        border_part_of_window = true,

        dim_inactive          = true,
        dim_strength          = 0.06,
        dim_special           = 0.30,
        dim_modal             = true,
        dim_around            = 0.35,

        blur = {
            enabled            = true,
            size               = 5,
            passes             = 2,
            noise              = 0.012,
            contrast           = 1.02,
            brightness         = 0.92,
            vibrancy           = 0.16,
            vibrancy_darkness  = 0.12,
            ignore_opacity     = true,
            new_optimizations  = true,
            xray               = false,
            popups             = false,
            popups_ignorealpha = 0.2,
            special            = false,
        },

        shadow = {
            enabled        = true,
            range          = 10,
            render_power   = 3,
            color          = shadow_active,
            color_inactive = shadow_inactive,
        },

        glow        = { enabled = false },
        motion_blur = { enabled = false },
        wobble      = { enabled = false },
    },

    animations = { enabled = true },
})

-- Curves (smooth momentum bezier, no overshoot)
hl.curve("sheet", { type = "bezier", points = { { 0.32, 0.72 }, { 0.00, 1.00 } } })
hl.curve("glide", { type = "bezier", points = { { 0.25, 0.90 }, { 0.25, 1.00 } } })
hl.curve("fade",  { type = "bezier", points = { { 0.25, 0.10 }, { 0.25, 1.00 } } })

-- Animations
hl.animation({ leaf = "windows",          enabled = true, speed = 3.5, bezier = "sheet", style = "popin 86%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.8, bezier = "glide", style = "popin 90%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 3.5, bezier = "sheet", style = "slide" })
hl.animation({ leaf = "fade",             enabled = true, speed = 2.8, bezier = "fade" })
hl.animation({ leaf = "fadeLayers",       enabled = true, speed = 2.6, bezier = "glide" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.8, bezier = "sheet", style = "slidefade 12%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.4, bezier = "sheet", style = "slidefadevert 11%" })
hl.animation({ leaf = "border",           enabled = true, speed = 3.0, bezier = "fade" })
hl.animation({ leaf = "borderangle",      enabled = false })
