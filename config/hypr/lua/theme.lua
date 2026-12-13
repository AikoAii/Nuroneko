--   ████████╗██╗  ██╗███████╗███╗   ███╗███████╗
--   ╚══██╔══╝██║  ██║██╔════╝████╗ ████║██╔════╝
--      ██║   ███████║█████╗  ██╔████╔██║█████╗
--      ██║   ██╔══██║██╔══╝  ██║╚██╔╝██║██╔══╝
--      ██║   ██║  ██║███████╗██║ ╚═╝ ██║███████╗
--      ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝     ╚═╝╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  T H E M E
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- Nuroneko | Single Source of Truth for Palette, Fonts, Cursor & GTK Appearance

local theme = {
    cursor = {
        theme = "Shiroko",
        size  = 24,
    },

    gtk = {
        color_scheme = "prefer-dark",
    },

    fonts = {
        sans = "Inter",
        mono = "JetBrainsMono Nerd Font",
    },

    -- Catppuccin Mocha Tokens
    palette = {
        crust     = "11111b",
        mantle    = "181825",
        base      = "1e1e2e",
        surface0  = "313244",
        surface1  = "45475a",
        surface2  = "585b70",
        overlay0  = "6c7086",
        overlay1  = "7f849c",
        overlay2  = "9399b2",
        subtext0  = "a6adc8",
        subtext1  = "bac2de",
        text      = "cdd6f4",
        rosewater = "f5e0dc",
        flamingo  = "f2cdcd",
        pink      = "f5c2e7",
        mauve     = "cba6f7",
        red       = "f38ba8",
        maroon    = "eba0ac",
        peach     = "fab387",
        yellow    = "f9e2af",
        green     = "a6e3a1",
        teal      = "94e2d5",
        sky       = "89dceb",
        sapphire  = "74c7ec",
        blue      = "89b4fa",
        lavender  = "b4befe",
    },
}

function theme.rgb(hex)
assert(type(hex) == "string" and hex ~= "", "[Nuroneko] theme.rgb: invalid hex color")
return "rgb(" .. hex .. ")"
end

function theme.rgba(hex, alpha)
assert(type(hex) == "string" and hex ~= "", "[Nuroneko] theme.rgba: invalid hex color")
assert(type(alpha) == "string" and alpha ~= "", "[Nuroneko] theme.rgba: invalid alpha")
return "rgba(" .. hex .. alpha .. ")"
end

return theme
