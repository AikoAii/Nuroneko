-- ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗      █████╗ ███╗   ██╗██████╗
-- ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║     ██╔══██╗████╗  ██║██╔══██╗
-- ███████║ ╚████╔╝ ██████╔╝██████╔╝██║     ███████║██╔██╗ ██║██║  ██║
-- ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║     ██╔══██║██║╚██╗██║██║  ██║
-- ██║  ██║   ██║   ██║     ██║  ██║███████╗██║  ██║██║ ╚████║██████╔╝
-- ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝  ╚═╝ ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝

-- Environment variables
require("lua.environment")

-- Hardware
require("lua.monitors")
require("lua.input")

-- Layout & visuals
require("lua.layout")
require("lua.appearance")
require("lua.rules")

-- Keybinds & misc
require("lua.keybindings")
require("lua.misc")

-- Startup
require("lua.autostart")

-- Optional per-machine overrides (.gitignore)
pcall(require, "lua.local")
