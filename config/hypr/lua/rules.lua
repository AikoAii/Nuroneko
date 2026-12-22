-- ██████╗ ██╗   ██╗██╗     ███████╗███████╗
-- ██╔══██╗██║   ██║██║     ██╔════╝██╔════╝
-- ██████╔╝██║   ██║██║     █████╗  ███████╗
-- ██╔══██╗██║   ██║██║     ██╔══╝  ╚════██║
-- ██║  ██║╚██████╔╝███████╗███████╗███████║
-- ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚══════╝╚══════╝

local opacity_opaque   = "1 override 1 override"
local opacity_terminal = "0.94 override 0.88 override"
local opacity_utility  = "0.95 override 0.90 override"

local function any(patterns)
return "^(" .. table.concat(patterns, "|") .. ")$"
end

local zen_classes = any({ "zen", "zen-browser", "app.zen_browser.zen" })

-- Core & XWayland fixes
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

-- Opacity: keep browsers, chat, creative, media & games opaque
hl.window_rule({
    match = {
        class = any({
            "firefox", "zen", "zen-browser", "app.zen_browser.zen",
            "chromium", "brave-browser", "[Ll]ibrewolf", "floorp", "vivaldi",
            ".*[Dd]iscord.*", ".*[Vv]esktop.*", ".*[Ss]erein.*", ".*[Zz]apfast.*",
            "[Gg]imp.*", "inkscape", "blender", "obs",
            "mpv", "vlc", "celluloid", "imv", "org.gnome.Loupe",
            "steam_app_.*", "gamescope", "Minecraft.*", "lutris", "heroic",
        }),
    },
    opacity = opacity_opaque,
})

-- Opacity: terminals & TUI popups
hl.window_rule({
    match = {
        class = any({
            "kitty", "Alacritty", "foot", "org.wezfurlong.wezterm",
            "waybar-btop", "waybar-media", "waybar-updates",
            "btop-popup", "fastfetch-popup", "yazi-popup", "scratchpad",
        }),
    },
    opacity = opacity_terminal,
})

-- Opacity: file managers & theme utilities
hl.window_rule({
    match = {
        class = any({
            "nemo", "thunar", "org.gnome.FileRoller", "file-roller",
            "qt5ct", "qt6ct", "nwg-look",
        }),
    },
    opacity = opacity_utility,
})

-- Gaming performance & fullscreen idle inhibit
hl.window_rule({
    match = {
        class = any({ "steam_app_.*", "gamescope", "Minecraft.*" }),
    },
    no_blur   = true,
    no_shadow = true,
})

hl.window_rule({
    match = {
        class = any({
            "celluloid", "mpv", "vlc", ".*[Ss]potify.*",
            "zen", "zen-browser", "app.zen_browser.zen",
            "firefox", "chromium", "brave-browser",
            "steam", "gamescope", "lutris", "heroic",
        }),
    },
    idle_inhibit = "fullscreen",
})

-- Picture-in-Picture
hl.window_rule({
    name              = "picture_in_picture",
    match             = { title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture)(.*)$]] },
               float             = true,
               keep_aspect_ratio = true,
               pin               = true,
               size              = { "monitor_w*0.25", "monitor_h*0.25" },
               move              = { "monitor_w*0.735", "monitor_h*0.725" },
})

-- Dedicated terminal scratchpad (only launched via keybind)
hl.window_rule({
    name      = "scratchpad",
    match     = { class = "^(scratchpad)$" },
               workspace = "special:magic",
               float     = true,
               center    = true,
               size      = { "monitor_w*0.75", "monitor_h*0.75" },
})

-- Floating windows with comfortable default sizes
hl.window_rule({
    match = {
        class = any({
            "waybar-btop", "btop-popup", "waybar-media", "waybar-updates", "yazi-popup",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.65", "monitor_h*0.72" },
})

hl.window_rule({
    match = {
        class = any({
            ".*[Cc]alculator.*", ".*[Qq]alculate.*", ".*kcalc.*", "speedcrunch",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.28", "monitor_h*0.52" },
})

hl.window_rule({
    match  = { class = "^(blueman-manager)$" },
               float  = true,
               center = true,
               size   = { "monitor_w*0.38", "monitor_h*0.50" },
})

hl.window_rule({
    match = {
        class = any({
            "pwvucontrol", "com.saivert.pwvucontrol",
            "pavucontrol", "org.pulseaudio.pavucontrol",
            "helvum", "nm-connection-editor",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.50", "monitor_h*0.58" },
})

hl.window_rule({
    match  = { class = zen_classes, initial_title = "^(Settings)$" },
               float  = true,
               center = true,
               size   = { "monitor_w*0.62", "monitor_h*0.72" },
})

hl.window_rule({
    match  = { class = zen_classes, initial_title = "^(Little Zen)$" },
               float  = true,
               center = true,
               size   = { "monitor_w*0.56", "monitor_h*0.68" },
})

hl.window_rule({
    match = {
        class = any({
            "org.freedesktop.impl.portal.desktop.hyprland",
            "org.freedesktop.impl.portal.desktop.gtk",
            "[Xx]dg-desktop-portal-gtk",
        }),
    },
    float  = true,
    center = true,
    size   = { "monitor_w*0.55", "monitor_h*0.65" },
})

-- Floating utilities & dialogs (auto size)
hl.window_rule({
    match = {
        class = any({
            "qt5ct", "qt6ct", "nwg-look",
            "file-roller", "org.gnome.FileRoller", "org.kde.ark",
            "org.gnome.Loupe", "imv", "feh",
            "fastfetch-popup", "yad", "zenity", "gpartedbin",
            "polkit-gnome-authentication-agent-1", "hyprpolkitagent",
            ".*dialog.*", ".*[Mm]odal.*",
        }),
    },
    float  = true,
    center = true,
})

hl.window_rule({
    match = {
        initial_title = any({
            "Open File", "Select Folder", "Save File", "Open", "Save As",
            "Choose Files", "Choose wallpaper", "Library", "Properties",
        }),
    },
    float  = true,
    center = true,
})

-- Layer rules
hl.layer_rule({
    match = {
        namespace = any({
            "rofi", "fuzzel", "notifications",
            "swaync-notification-window", "swaync-control-center",
            "wlogout", "logout_dialog",
        }),
    },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    match        = { namespace = "^(waybar)$" },
              blur         = false, -- set true to blur waybar
              ignore_alpha = 0.2,
})

hl.layer_rule({
    match   = { namespace = any({ "selection", "hyprpicker" }) },
              no_anim = true,
})
