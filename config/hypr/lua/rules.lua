--  ██████╗ ██╗   ██╗██╗     ███████╗███████╗
--  ██╔══██╗██║   ██║██║     ██╔════╝██╔════╝
--  ██████╔╝██║   ██║██║     █████╗  ███████╗
--  ██╔══██╗██║   ██║██║     ██╔══╝  ╚════██║
--  ██║  ██║╚██████╔╝███████╗███████╗███████║
--  ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚══════╝╚══════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  W I N D O W  &  L A Y E R  R U L E S
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- =============================================================================
-- CONFIG & HELPERS
-- =============================================================================

local blur_waybar = false

local OPACITY = {
    opaque   = "1 override 1 override",
    terminal = "0.94 override 0.88 override",
    utility  = "0.90 override 0.85 override",
}

local function regex_union(patterns)
return "^(" .. table.concat(patterns, "|") .. ")$"
end

local ZEN_CLASSES = regex_union({ "zen", "zen-browser", "app.zen_browser.zen" })

-- =============================================================================
-- CORE & XWAYLAND FIXES
-- =============================================================================

hl.window_rule({
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    match    = { class = "^$", title = "^$", xwayland = true, float = true },
    no_focus = true,
})

hl.window_rule({
    match   = { xwayland = true, float = true },
    no_blur = true,
})

-- =============================================================================
-- OPACITY RULES
-- =============================================================================

-- Opaque (Browsers, Messengers, Creative, Media, Games)
hl.window_rule({
    match = {
        class = regex_union({
            "firefox", "zen", "zen-browser", "app.zen_browser.zen",
            "chromium", "brave-browser", "LibreWolf", "floorp", "vivaldi",
            ".*[Vv]esktop.*", ".*[Ss]erein.*", ".*[Zz]apfast.*",
            "Gimp-.*", "inkscape", "blender", "obs",
            "mpv", "vlc", "celluloid", "imv", "org.gnome.Loupe",
            "steam_app_.*", "gamescope", "Minecraft.*", "lutris", "heroic",
        }),
    },
    opacity = OPACITY.opaque,
})

-- Terminals & TUI Popups
hl.window_rule({
    match = {
        class = regex_union({
            "kitty", "Alacritty", "foot", "org.wezfurlong.wezterm",
            "waybar-btop", "waybar-media", "waybar-updates",
            "btop-popup", "fastfetch-popup", "yazi-popup", "scratchpad",
        }),
    },
    opacity = OPACITY.terminal,
})

-- File Managers & Theme Utilities
hl.window_rule({
    match = {
        class = regex_union({
            "nemo", "thunar", "org.gnome.FileRoller", "file-roller",
            "qt5ct", "qt6ct", "nwg-look",
        }),
    },
    opacity = OPACITY.utility,
})

-- =============================================================================
-- GAMING & IDLE INHIBIT
-- =============================================================================

hl.window_rule({
    match = {
        class = regex_union({ "steam_app_.*", "gamescope", "Minecraft.*" }),
    },
    no_blur   = true,
    no_shadow = true,
})

hl.window_rule({
    match = {
        class = regex_union({
            ".*celluloid.*", ".*mpv.*", ".*vlc.*", ".*spotify.*",
            "zen", "zen-browser", "app.zen_browser.zen",
            "firefox", "chromium", "brave-browser",
            "steam", "gamescope", "lutris", "heroic",
        }),
    },
    idle_inhibit = "fullscreen",
})

-- =============================================================================
-- PICTURE-IN-PICTURE & SCRATCHPAD (SPECIAL:MAGIC)
-- =============================================================================

hl.window_rule({
    name              = "picture_in_picture",
    match             = { title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture)(.*)$]] },
               float             = true,
               keep_aspect_ratio = true,
               pin               = true,
               move              = { "monitor_w*0.745", "monitor_h*0.74" },
               size              = { "monitor_w*0.25", "monitor_h*0.25" },
})

-- Terminal Scratchpad
hl.window_rule({
    match     = { class = "^(scratchpad)$" },
               workspace = "special:magic",
               float     = true,
               center    = true,
               size      = { "monitor_w*0.75", "monitor_h*0.75" },
})

-- Music Player
hl.window_rule({
    match = {
        class = regex_union({ ".*ytm-rs.*", ".*[Ss]potify.*", ".*amberol.*" }),
    },
    workspace = "special:magic",
    float     = true,
    center    = true,
    size      = { "monitor_w*0.44", "monitor_h*0.56" },
})

-- Message / Chat (by class & fallback title untuk AppImage)
hl.window_rule({
    match = {
        class = regex_union({ ".*[Vv]esktop.*", ".*[Ss]erein.*", ".*[Zz]apfast.*" }),
    },
    workspace = "special:magic",
    float     = true,
    center    = true,
    size      = { "monitor_w*0.68", "monitor_h*0.75" },
})

hl.window_rule({
    match     = { title = [[^(.*[Ss]erein.*)$]] },
               workspace = "special:magic",
               float     = true,
               center    = true,
               size      = { "monitor_w*0.68", "monitor_h*0.75" },
})

-- =============================================================================
-- FLOATING APPS (CUSTOM SIZE)
-- =============================================================================

-- Waybar TUI Popups
hl.window_rule({
    match = {
        class = regex_union({
            "waybar-btop", "btop-popup", "waybar-media", "waybar-updates", "yazi-popup",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.65", "monitor_h*0.68" },
})

-- Calculator
hl.window_rule({
    match = {
        class = regex_union({
            ".*[Cc]alculator.*", ".*[Qq]alculate.*", ".*kcalc.*", "speedcrunch",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.21", "monitor_h*0.48" },
})

-- Bluetooth Manager
hl.window_rule({
    match  = { class = "^(blueman-manager)$" },
               float  = true,
               center = true,
               size   = { "monitor_w*0.30", "monitor_h*0.44" },
})

-- Zen Browser Popups
hl.window_rule({
    match  = { class = ZEN_CLASSES, initial_title = "^(Settings)$" },
               float  = true,
               center = true,
               size   = { "monitor_w*0.62", "monitor_h*0.72" },
})

hl.window_rule({
    match  = { class = ZEN_CLASSES, initial_title = "^(Little Zen)$" },
               float  = true,
               center = true,
               size   = { "monitor_w*0.54", "monitor_h*0.66" },
})

-- XDG Desktop Portals
hl.window_rule({
    match = {
        class = regex_union({
            "org.freedesktop.impl.portal.desktop.hyprland",
            "org.freedesktop.impl.portal.desktop.gtk",
            "[Xx]dg-desktop-portal-gtk",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.45", "monitor_h*0.55" },
})

-- =============================================================================
-- FLOATING UTILITIES & DIALOGS (AUTO SIZE)
-- =============================================================================

hl.window_rule({
    match = {
        class = regex_union({
            "nm-connection-editor", "helvum", "pwvucontrol", "com.saivert.pwvucontrol",
            "qt5ct", "qt6ct", "nwg-look",
            "file-roller", "org.gnome.FileRoller", "org.kde.ark",
            "org.gnome.Loupe", "imv", "feh",
            "fastfetch-popup", "yad", "zenity", "gpartedbin",
            "polkit-gnome-authentication-agent-1",
            ".*dialog.*", ".*[Mm]odal.*",
        }),
    },
    float  = true,
    center = true,
})

hl.window_rule({
    match = {
        initial_title = regex_union({
            "Open File", "Select Folder", "Save File", "Open", "Save As",
            "Choose Files", "Choose wallpaper", "Library", "Properties",
        }),
    },
    float  = true,
    center = true,
})

-- =============================================================================
-- LAYER RULES
-- =============================================================================

hl.layer_rule({
    match = {
        namespace = regex_union({
            "rofi", "fuzzel", "notifications",
            "swaync-notification-window", "swaync-control-center",
            "avizo", "ironbar", "wlogout", "logout_dialog",
        }),
    },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    match        = { namespace = "^(waybar)$" },
              blur         = blur_waybar,
              ignore_alpha = 0.2,
})

hl.layer_rule({
    match   = { namespace = regex_union({ "selection", "hyprpicker" }) },
              no_anim = true,
})
