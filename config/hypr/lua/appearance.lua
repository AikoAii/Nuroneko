--  █████╗ ██████╗ ██████╗ ███████╗ █████╗ ██████╗  █████╗ ███╗   ██╗ ██████╗███████╗
-- ██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗██╔══██╗██╔══██╗████╗  ██║██╔════╝██╔════╝
-- ███████║██████╔╝██████╔╝█████╗  ███████║██████╔╝███████║██╔██╗ ██║██║     █████╗
-- ██╔══██║██╔═══╝ ██╔═══╝ ██╔══╝  ██╔══██║██╔══██╗██╔══██║██║╚██╗██║██║     ██╔══╝
-- ██║  ██║██║     ██║     ███████╗██║  ██║██║  ██║██║  ██║██║ ╚████║╚██████╗███████╗
-- ╚═╝  ╚═╝╚═╝     ╚═╝     ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝ ╚═════╝╚══════╝

-- Nuroneko | Appearance & Motion Profiles (Target: Hyprland 0.57.x)

local theme = require("lua.theme")
assert(type(theme) == "table", "lua.theme must return a table")

local P = theme.palette

-- Pilihan style animasi:
-- "velvet" | "macos_glide" | "fluid" | "zen_drift" | "tactile_snap" | "silk_ribbon"
local ACTIVE_MOTION = "macos_glide"

hl.config({
    general = {
        gaps_in                 = 5,
        gaps_out                = 10,
        float_gaps              = 0,
        gaps_workspaces         = 10,
        border_size             = 2,

        col = {
            active_border = {
                colors = { theme.rgb(P.mauve), theme.rgb(P.lavender) },
          angle  = 45,
            },
            inactive_border = theme.rgba(P.surface1, "88"),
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
            color          = theme.rgba(P.crust, "cc"),
          color_inactive = theme.rgba(P.crust, "44"),
        },

        glow        = { enabled = false },
        motion_blur = { enabled = false },
        wobble      = { enabled = false },
    },

    animations = { enabled = true },
})

local MOTION_PROFILES = {
    -- 1. Velvet: empuk, organik, micro-settle ~1.7%
    velvet = {
        curves = {
            { "velvet_win",  { type = "spring", mass = 1.0, stiffness = 360, damping = 30 } },
            { "velvet_ws",   { type = "spring", mass = 1.0, stiffness = 310, damping = 28 } },
            { "velvet_fade", { type = "bezier", points = { { 0.22, 0.85 }, { 0.28, 1.00 } } } },
        },
        animations = {
            { leaf = "windows",          enabled = true, speed = 3.8, spring = "velvet_win",  style = "popin 84%" },
            { leaf = "windowsOut",       enabled = true, speed = 3.0, bezier = "velvet_fade", style = "popin 88%" },
            { leaf = "windowsMove",      enabled = true, speed = 3.8, spring = "velvet_win",  style = "slide" },
            { leaf = "fade",             enabled = true, speed = 3.0, bezier = "velvet_fade" },
            { leaf = "fadeLayers",       enabled = true, speed = 2.8, spring = "velvet_win" },
            { leaf = "workspaces",       enabled = true, speed = 4.0, spring = "velvet_ws",   style = "slidefade 15%" },
            { leaf = "specialWorkspace", enabled = true, speed = 3.6, spring = "velvet_win",  style = "slidefadevert 12%" },
            { leaf = "border",           enabled = true, speed = 3.2, bezier = "velvet_fade" },
        },
    },

    -- 2. macOS Glide: murni kurva momentum tanpa pegas, halus & sinematik
    macos_glide = {
        curves = {
            { "apple_sheet", { type = "bezier", points = { { 0.32, 0.72 }, { 0.00, 1.00 } } } },
            { "apple_glide", { type = "bezier", points = { { 0.25, 0.90 }, { 0.25, 1.00 } } } },
            { "apple_fade",  { type = "bezier", points = { { 0.25, 0.10 }, { 0.25, 1.00 } } } },
        },
        animations = {
            { leaf = "windows",          enabled = true, speed = 3.5, bezier = "apple_sheet", style = "popin 86%" },
            { leaf = "windowsOut",       enabled = true, speed = 2.8, bezier = "apple_glide", style = "popin 90%" },
            { leaf = "windowsMove",      enabled = true, speed = 3.5, bezier = "apple_sheet", style = "slide" },
            { leaf = "fade",             enabled = true, speed = 2.8, bezier = "apple_fade" },
            { leaf = "fadeLayers",       enabled = true, speed = 2.6, bezier = "apple_glide" },
            { leaf = "workspaces",       enabled = true, speed = 3.8, bezier = "apple_sheet", style = "slidefade 12%" },
            { leaf = "specialWorkspace", enabled = true, speed = 3.4, bezier = "apple_sheet", style = "slidefadevert 11%" },
            { leaf = "border",           enabled = true, speed = 3.0, bezier = "apple_fade" },
        },
    },

    -- 3. Fluid: critically-damped spring cepat untuk kerja harian
    fluid = {
        curves = {
            { "fluid_spring", { type = "spring", mass = 1.0, stiffness = 480, damping = 42 } },
            { "ws_spring",    { type = "spring", mass = 1.0, stiffness = 400, damping = 36 } },
            { "silky",        { type = "bezier", points = { { 0.25, 0.90 }, { 0.30, 1.00 } } } },
        },
        animations = {
            { leaf = "windows",          enabled = true, speed = 3.2, spring = "fluid_spring", style = "popin 88%" },
            { leaf = "windowsOut",       enabled = true, speed = 2.6, spring = "fluid_spring", style = "popin 92%" },
            { leaf = "windowsMove",      enabled = true, speed = 3.2, spring = "fluid_spring", style = "slide" },
            { leaf = "fade",             enabled = true, speed = 2.6, bezier = "silky" },
            { leaf = "fadeLayers",       enabled = true, speed = 2.4, spring = "fluid_spring" },
            { leaf = "workspaces",       enabled = true, speed = 3.4, spring = "ws_spring",    style = "slidefade 12%" },
            { leaf = "specialWorkspace", enabled = true, speed = 3.2, spring = "fluid_spring", style = "slidefadevert 10%" },
            { leaf = "border",           enabled = true, speed = 2.6, bezier = "silky" },
        },
    },

    -- 4. Zen Drift: gnomed entry yang tenang + exit super bersih
    zen_drift = {
        curves = {
            { "zen_in",  { type = "spring", mass = 1.0, stiffness = 330, damping = 29 } },
            { "zen_out", { type = "bezier", points = { { 0.20, 0.90 }, { 0.30, 1.00 } } } },
            { "zen_ws",  { type = "bezier", points = { { 0.22, 0.88 }, { 0.28, 1.00 } } } },
        },
        animations = {
            { leaf = "windows",          enabled = true, speed = 3.6, spring = "zen_in",  style = "gnomed" },
            { leaf = "windowsOut",       enabled = true, speed = 2.2, bezier = "zen_out", style = "popin 94%" },
            { leaf = "windowsMove",      enabled = true, speed = 3.4, spring = "zen_in",  style = "slide" },
            { leaf = "fade",             enabled = true, speed = 2.6, bezier = "zen_out" },
            { leaf = "fadeLayers",       enabled = true, speed = 2.4, bezier = "zen_out" },
            { leaf = "workspaces",       enabled = true, speed = 3.5, bezier = "zen_ws",  style = "slidefade 10%" },
            { leaf = "specialWorkspace", enabled = true, speed = 3.2, spring = "zen_in",  style = "slidefadevert 10%" },
            { leaf = "border",           enabled = true, speed = 2.8, bezier = "zen_out" },
        },
    },

    -- 5. Tactile Snap: lincah & padat seperti switch mekanikal linear
    tactile_snap = {
        curves = {
            { "snap_spring", { type = "spring", mass = 0.9, stiffness = 520, damping = 38 } },
            { "snap_ws",     { type = "spring", mass = 0.9, stiffness = 460, damping = 36 } },
            { "snap_fade",   { type = "bezier", points = { { 0.20, 0.92 }, { 0.25, 1.00 } } } },
        },
        animations = {
            { leaf = "windows",          enabled = true, speed = 3.0, spring = "snap_spring", style = "popin 89%" },
            { leaf = "windowsOut",       enabled = true, speed = 2.3, bezier = "snap_fade",   style = "popin 93%" },
            { leaf = "windowsMove",      enabled = true, speed = 2.9, spring = "snap_spring", style = "slide" },
            { leaf = "fade",             enabled = true, speed = 2.4, bezier = "snap_fade" },
            { leaf = "fadeLayers",       enabled = true, speed = 2.2, spring = "snap_spring" },
            { leaf = "workspaces",       enabled = true, speed = 3.2, spring = "snap_ws",     style = "slide" },
            { leaf = "specialWorkspace", enabled = true, speed = 3.0, spring = "snap_spring", style = "slidevert" },
            { leaf = "border",           enabled = true, speed = 2.5, bezier = "snap_fade" },
        },
    },

    -- 6. Silk Ribbon: ekor perlambatan panjang, terasa mewah & mengalir
    silk_ribbon = {
        curves = {
            { "ribbon_quint", { type = "bezier", points = { { 0.19, 1.00 }, { 0.22, 1.00 } } } },
            { "ribbon_ws",    { type = "spring", mass = 1.0, stiffness = 280, damping = 27 } },
            { "ribbon_fade",  { type = "bezier", points = { { 0.25, 0.85 }, { 0.25, 1.00 } } } },
        },
        animations = {
            { leaf = "windows",          enabled = true, speed = 4.2, bezier = "ribbon_quint", style = "popin 82%" },
            { leaf = "windowsOut",       enabled = true, speed = 3.0, bezier = "ribbon_fade",  style = "popin 90%" },
            { leaf = "windowsMove",      enabled = true, speed = 4.0, bezier = "ribbon_quint", style = "slide" },
            { leaf = "fade",             enabled = true, speed = 3.2, bezier = "ribbon_fade" },
            { leaf = "fadeLayers",       enabled = true, speed = 3.0, bezier = "ribbon_quint" },
            { leaf = "workspaces",       enabled = true, speed = 4.4, spring = "ribbon_ws",    style = "slidefade 18%" },
            { leaf = "specialWorkspace", enabled = true, speed = 3.8, bezier = "ribbon_quint", style = "slidefadevert 14%" },
            { leaf = "border",           enabled = true, speed = 3.2, bezier = "ribbon_fade" },
        },
    },
}

local profile = assert(MOTION_PROFILES[ACTIVE_MOTION], "Unknown motion profile: " .. tostring(ACTIVE_MOTION))

for _, curve in ipairs(profile.curves) do
    hl.curve(curve[1], curve[2])
    end

    for _, anim in ipairs(profile.animations) do
        hl.animation(anim)
        end

        hl.animation({ leaf = "borderangle", enabled = false })
