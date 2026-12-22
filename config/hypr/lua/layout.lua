-- ██╗      █████╗ ██╗   ██╗ ██████╗ ██╗   ██╗████████╗
-- ██║     ██╔══██╗╚██╗ ██╔╝██╔═══██╗██║   ██║╚══██╔══╝
-- ██║     ███████║ ╚████╔╝ ██║   ██║██║   ██║   ██║
-- ██║     ██╔══██║  ╚██╔╝  ██║   ██║██║   ██║   ██║
-- ███████╗██║  ██║   ██║   ╚██████╔╝╚██████╔╝   ██║
-- ╚══════╝╚═╝  ╚═╝   ╚═╝    ╚═════╝  ╚═════╝    ╚═════╝

hl.config({
    general = {
        layout = "dwindle", -- "dwindle" | "master" | "scrolling"
    },

    dwindle = {
        preserve_split      = true,
        smart_split         = false, -- natural spiral
        smart_resizing      = true,
        force_split         = 0, -- 0: auto spiral | 1: left/top | 2: right/bottom
            default_split_ratio = 1.0,
    },

    master = {
        new_status     = "master",
        new_on_top     = false,
        mfact          = 0.55,
        orientation    = "left", -- "left" | "center"
        smart_resizing = true,
    },

    scrolling = {
        column_width             = 0.65,
        fullscreen_on_one_column = true,
        focus_fit_method         = 1,
        follow_focus             = 1,
        direction                = "right",
    },
})

-- Scratchpad gaps
hl.workspace_rule({
    workspace = "special:magic",
    gaps_in   = 4,
    gaps_out  = 24,
})

-- Optional: set workspace 1 as default on startup
-- hl.workspace_rule({
--     workspace = "1",
--     default   = true,
-- })

-- Optional: smart gaps when only one tiled/maximized window is visible
-- for _, ws in ipairs({ "w[tv1]", "f[1]" }) do
--     hl.workspace_rule({
--         workspace   = ws,
--         gaps_in     = 0,
--         gaps_out    = 0,
--         border_size = 0,
--         no_rounding = false, -- set true to also remove rounding
--     })
-- end
