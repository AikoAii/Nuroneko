--   ██╗      █████╗ ██╗   ██╗ ██████╗ ██╗   ██╗████████╗
--   ██║     ██╔══██╗╚██╗ ██╔╝██╔═══██╗██║   ██║╚══██╔══╝
--   ██║     ███████║ ╚████╔╝ ██║   ██║██║   ██║   ██║
--   ██║     ██╔══██║  ╚██╔╝  ██║   ██║██║   ██║   ██║
--   ███████╗██║  ██║   ██║   ╚██████╔╝╚██████╔╝   ██║
--   ╚══════╝╚═╝  ╚═╝   ╚═╝    ╚═════╝  ╚═════╝    ╚═════╝
-- --------------------------------------------------------------------------------------------------
-- N U R O N E K O  /  L A Y O U T
-- Native Hyprland Lua Configuration (Target: Hyprland 0.57.x)
-- --------------------------------------------------------------------------------------------------

-- Nuroneko | Layout Engine & Workspace Rules

-- Pilihan:
-- "dwindle"   -> spiral seimbang (horizontal/vertikal otomatis sesuai rasio window)
-- "master"    -> window baru selalu jadi master utama, window lama bergeser ke samping
-- "scrolling" -> pita horizontal tetap (tidak mengecil saat di-spam)
local ACTIVE_LAYOUT = "dwindle"

local MODULES = {
    default_workspace = false, -- Enforce Workspace 1 as primary default on boot
    scratchpad_style  = true,  -- Wider outer gaps for special:magic scratchpad
    smart_gaps        = false, -- Remove gaps, borders, and rounding when only 1 window is visible
}

hl.config({
    general = {
        layout = ACTIVE_LAYOUT,
    },

    dwindle = {
        preserve_split      = true,
        smart_split         = false, -- Spiral alami (seperti contoh layout.conf)
smart_resizing      = true,
force_split         = 0,     -- 0: otomatis spiral | 1: kiri/atas | 2: kanan/bawah
    default_split_ratio = 1.0,
    },

    master = {
        new_status     = "master", -- Window baru langsung menempati area utama (tengah/kiri)
new_on_top     = false,
mfact          = 0.55,
orientation    = "left",   -- Ubah ke "center" jika ingin master di tengah saat >= 3 window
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

if MODULES.default_workspace then
    hl.workspace_rule({
        workspace = "1",
        default   = true,
    })
    end

    if MODULES.scratchpad_style then
        hl.workspace_rule({
            workspace = "special:magic",
            gaps_in   = 4,
            gaps_out  = 24,
        })
        end

        if MODULES.smart_gaps then
            for _, ws in ipairs({ "w[tv1]", "f[1]" }) do
                hl.workspace_rule({
                    workspace   = ws,
                    gaps_in     = 0,
                    gaps_out    = 0,
                    border_size = 0,
                    no_rounding = false,
                })
                end
                end
