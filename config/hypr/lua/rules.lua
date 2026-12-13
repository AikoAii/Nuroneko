-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  W I N D O W  &  L A Y E R  R U L E S
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- =============================================================================
-- CONFIGURATION & MODULAR TOGGLES
-- =============================================================================

local ACTIVE_OPACITY_PRESET = "nuroneko_glass"

local MODULES = {
    core_fixes    = true,  -- Suppress maximize events and handle unfocused XWayland popups
    opacity_rules = true,  -- Apply transparency rules for terminals, browsers, and utilities
    floating_apps = true,  -- Auto-float system dialogs, settings apps, and media viewers
    pip_window    = true,  -- Auto-configure Picture-in-Picture windows (size, position, pin)
    idle_inhibit  = true,  -- Prevent screen blanking during media playback or gaming
    layer_rules   = true,  -- Apply background blur to rofi, notifications, and panels
    blur_waybar   = false, -- Enable background blur directly behind Waybar
    gaming_perf   = true,  -- Disable blur and shadows for games to maximize frame rates
}

-- =============================================================================
-- OPACITY PRESETS & HELPERS
-- =============================================================================

local OPACITY_PRESETS = {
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
}

local OP = assert(
    OPACITY_PRESETS[ACTIVE_OPACITY_PRESET],
    "Unknown opacity preset: " .. tostring(ACTIVE_OPACITY_PRESET)
)

local function regex_union(patterns)
return "^(" .. table.concat(patterns, "|") .. ")$"
end

local ZEN_CLASSES = regex_union({ "zen", "zen-browser", "app.zen_browser.zen" })

-- =============================================================================
-- CORE SYSTEM & XWAYLAND FIXES
-- =============================================================================

if MODULES.core_fixes then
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
    end

    -- =============================================================================
    -- OPACITY RULES
    -- =============================================================================

    if MODULES.opacity_rules then
        if OP.default then
            hl.window_rule({
                match   = { class = ".*" },
                opacity = OP.default,
            })
            end

            -- Browsers & Messengers (keep 100% opaque)
            hl.window_rule({
                match = {
                    class = regex_union({
                        "firefox", "zen", "zen-browser", "app.zen_browser.zen",
                        "chromium", "brave-browser", "LibreWolf", "floorp", "vivaldi",
                        "vesktop", "serein", "Serein",
                    }),
                },
                opacity = OP.opaque,
            })

            -- Creative & Media Viewers (keep 100% opaque)
            hl.window_rule({
                match = {
                    class = regex_union({
                        "Gimp-.*", "inkscape", "blender", "obs",
                        "mpv", "vlc", "celluloid", "imv", "org.gnome.Loupe",
                    }),
                },
                opacity = OP.opaque,
            })

            -- Games & Launchers (keep 100% opaque)
            hl.window_rule({
                match = {
                    class = regex_union({
                        "steam_app_.*", "gamescope", "Minecraft.*", "lutris", "heroic",
                    }),
                },
                opacity = OP.opaque,
            })

            -- Terminals & TUI Popups (including scratchpad & fastfetch-popup)
            if OP.terminal then
                hl.window_rule({
                    match = {
                        class = regex_union({
                            "kitty", "Alacritty", "foot", "org.wezfurlong.wezterm",
                            "waybar-btop", "waybar-media", "waybar-updates",
                            "btop-popup", "fastfetch-popup", "yazi-popup", "scratchpad",
                        }),
                    },
                    opacity = OP.terminal,
                })
                end

                -- File Managers & Theme Utilities
                if OP.utility then
                    hl.window_rule({
                        match = {
                            class = regex_union({
                                "nemo", "thunar", "org.gnome.FileRoller", "file-roller",
                                "qt5ct", "qt6ct", "nwg-look",
                            }),
                        },
                        opacity = OP.utility,
                    })
                    end
                    end

                    -- =============================================================================
                    -- GAMING PERFORMANCE & IDLE INHIBIT
                    -- =============================================================================

                    if MODULES.gaming_perf then
                        hl.window_rule({
                            match = {
                                class = regex_union({ "steam_app_.*", "gamescope", "Minecraft.*" }),
                            },
                            no_blur   = true,
                            no_shadow = true,
                        })
                        end

                        if MODULES.idle_inhibit then
                            hl.window_rule({
                                match = {
                                    class = regex_union({
                                        ".*celluloid.*", ".*mpv.*", ".*vlc.*", ".*spotify.*",
                                        "zen", "zen-browser", "firefox", "chromium", "brave-browser",
                                        "steam", "gamescope", "lutris", "heroic",
                                    }),
                                },
                                idle_inhibit = "fullscreen",
                            })
                            end

                            -- =============================================================================
                            -- PICTURE-IN-PICTURE & FLOATING UTILITIES
                            -- =============================================================================

                            if MODULES.pip_window then
                                hl.window_rule({
                                    name              = "picture_in_picture",
                                    match             = { title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture)(.*)$]] },
                                               float             = true,
                                               keep_aspect_ratio = true,
                                               pin               = true,
                                               move              = { "monitor_w*0.745", "monitor_h*0.74" },
                                               size              = { "monitor_w*0.25", "monitor_h*0.25" },
                                })
                                end

                                if MODULES.floating_apps then
                                    -- Waybar TUI Popups (btop, musikcube, system updates)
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

                                    -- Bluetooth & Audio Control (always open in active workspace)
                                    hl.window_rule({
                                        match = {
                                            class = regex_union({
                                                "blueman-manager", "org.pulseaudio.pavucontrol", "com.saivert.pwvucontrol",
                                            }),
                                        },
                                        float     = true,
                                        center    = true,
                                        size      = { "monitor_w*0.48", "monitor_h*0.55" },
                                        workspace = "unset",
                                    })

                                    -- Zen Browser Popups (Settings & Little Zen)
                                    hl.window_rule({
                                        match = {
                                            class         = ZEN_CLASSES,
                                            initial_title = "^(Settings)$",
                                        },
                                        float  = true,
                                        center = true,
                                        size   = { "monitor_w*0.62", "monitor_h*0.72" },
                                    })

                                    hl.window_rule({
                                        match = {
                                            class         = ZEN_CLASSES,
                                            initial_title = "^(Little Zen)$",
                                        },
                                        float  = true,
                                        center = true,
                                        size   = { "monitor_w*0.54", "monitor_h*0.66" },
                                    })

                                    -- General Floating Utilities & Dialogs
                                    hl.window_rule({
                                        match = {
                                            class = regex_union({
                                                "nm-connection-editor", "qt5ct", "qt6ct", "nwg-look",
                                                "file-roller", "org.gnome.FileRoller", "org.kde.ark",
                                                "qalculate-qt", "gnome-calculator", "qalculate-gtk", "speedcrunch",
                                                "helvum", "fastfetch-popup", "yad", "zenity", "gpartedbin",
                                                "org.gnome.Loupe", "imv", "feh",
                                                "polkit-gnome-authentication-agent-1",
                                            }),
                                        },
                                        float  = true,
                                        center = true,
                                    })

                                    hl.window_rule({
                                        match  = { initial_title = [[^(Open File|Select Folder|Save File|Open|Save As|Choose Files|Choose wallpaper|Library|Properties)$]] },
                                                   float  = true,
                                                   center = true,
                                    })

                                    hl.window_rule({
                                        match  = { class = [[^(.*dialog.*|.*[Mm]odal.*)$]] },
                                                   float  = true,
                                                   center = true,
                                    })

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

                                    -- Scratchpad (floating & centered inside special:magic)
                                    hl.window_rule({
                                        match     = { class = "^(scratchpad)$" },
                                                   workspace = "special:magic",
                                                   float     = true,
                                                   center    = true,
                                                   size      = { "monitor_w*0.75", "monitor_h*0.75" },
                                    })
                                    end

                                    -- =============================================================================
                                    -- LAYER RULES
                                    -- =============================================================================

                                    if MODULES.layer_rules then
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
                                                      blur         = MODULES.blur_waybar,
                                                      ignore_alpha = 0.2,
                                        })

                                        hl.layer_rule({
                                            match   = { namespace = regex_union({ "selection", "hyprpicker" }) },
                                                      no_anim = true,
                                        })
                                        end
