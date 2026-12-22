require("full-border"):setup({
    set = ui.Border.ROUNDED,
})

require("git"):setup()

if os.getenv("NVIM") then
    require("toggle-pane"):entry("min-preview")
end
