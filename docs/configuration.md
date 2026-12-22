# Configuration Guide

Nuroneko keeps the desktop configuration in separate application directories under `config/`. After deployment, these normally live under `${XDG_CONFIG_HOME:-$HOME/.config}/`.

Make a copy of a file before changing it. Prefer editing the module responsible for the behavior instead of adding overrides in several unrelated places.

## 1. Hyprland Lua configuration

The entry point is:

```text
~/.config/hypr/hyprland.lua
```

It loads the Lua modules under `~/.config/hypr/lua/`. The active configuration is organized as follows:

| File | Responsibility |
| :--- | :--- |
| `environment.lua` | Wayland, toolkit, browser, cursor, and GPU environment variables |
| `monitors.lua` | Monitor profiles, output names, position, mode, and scale |
| `input.lua` | Keyboard, pointer, touchpad, and workspace gestures |
| `layout.lua` | Dwindle, master, and scrolling layout behavior |
| `rules.lua` | Window and workspace rules |
| `appearance.lua` | Gaps, borders, rounding, opacity, blur, shadows, and animation curves |
| `variables.lua` | Application discovery and commands used by keybindings |
| `keybindings.lua` | Keyboard shortcuts, gaming submap, and dispatch actions |
| `misc.lua` | Miscellaneous compositor, cursor, rendering, and XWayland behavior |
| `autostart.lua` | Entry hook calling `scripts/autostart.sh` on session start |
| `local.lua` | Optional per-machine overrides (gitignored, loaded via `pcall`) |

The current project targets Hyprland `0.57.x` and uses the native Lua configuration interface. Keep that version target in mind when copying configuration examples from other Hyprland releases.

## 2. Change the monitor profile

Edit `lua/monitors.lua` or place machine-specific overrides in `lua/local.lua` (gitignored). The default rule is a catch-all:

```lua
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
```

Check the real output names reported by:

```bash
hyprctl monitors
```

Replace the example output names and adjust `mode`, `position`, and `scale` to match the actual hardware. Do not copy the example monitor names blindly.

## 3. Change keyboard, pointer, and touchpad behavior

Edit `lua/input.lua` for generic defaults, or override per-machine keyboard layouts and devices in `lua/local.lua`:

```lua
kb_layout  = "us",
kb_variant = "",
kb_options = "",
numlock_by_default = true,
```

Change `kb_layout`, `kb_variant`, and `kb_options` for your keyboard. The same module contains pointer sensitivity, acceleration, touchpad scrolling, tapping, and gesture settings. Device-specific overrides belong in `lua/local.lua` after checking the device name exposed by `hyprctl devices`.

## 4. Change the window layout

In `lua/layout.lua`, set:

```lua
local ACTIVE_LAYOUT = "dwindle"
```

Supported values are `dwindle`, `master`, and `scrolling`. The rest of the module contains layout-specific behavior such as split ratio, master width, column width, workspace defaults, and scratchpad gaps.

## 5. Change appearance and animations

Edit `lua/appearance.lua` for compositor appearance. The file controls gaps, border size, corner rounding, opacity, blur, shadows, and animation behavior.

Change the active motion profile here:

```lua
local ACTIVE_MOTION = "macos_glide"
```

Available profiles:

- `velvet`
- `macos_glide`
- `fluid`
- `zen_drift`
- `tactile_snap`
- `silk_ribbon`

For a lower-powered machine, reduce blur size/passes and shadow effects, or disable animations and other expensive visual effects. Change one group at a time so performance impact is easier to identify.

## 6. Change colors, fonts, and cursor

Compositor accent/border/shadow colors are defined at the top of `lua/appearance.lua`. Cursor theme and size are defined once in `lua/environment.lua` (`cursor_theme` and `cursor_size`) and inherited by `scripts/autostart.sh` when syncing GTK settings via `gsettings`.

Color values use Hyprland's `rgb(rrggbb)` or `rgba(rrggbbaa)` syntax. Changing the session cursor in `lua/environment.lua` does not automatically replace system-level cursor defaults installed by the system integration stage.

## 7. Select preferred applications

`lua/variables.lua` detects available applications and selects the first matching candidate. The current resolver has fallback candidates for terminal, file manager, launcher, browser, editor, media, and other tools.

To force an application, edit the `OVERRIDES` table near the `USER OVERRIDES` section. For example:

```lua
local OVERRIDES = {
    terminal    = "foot",
    fileManager = "nemo",
    menu        = "rofi -show drun",
    message     = nil,
    browser     = "firefox",
    editor      = "nvim",
}
```

Use the exact table keys shown above. Set a value to `nil` to let automatic detection choose an installed candidate. The executable or command must be available in the session's `PATH`.

## 8. Change startup and notification behavior

`lua/autostart.lua` invokes `config/hypr/scripts/autostart.sh` when Hyprland starts. The script detects whether PID 1 is `systemd` or a non-systemd init (`dinit`, `openrc`, `runit`) and starts only the required session components:

- D-Bus activation environment sync
- PipeWire, WirePlumber, and PipeWire-Pulse (on non-systemd systems)
- Polkit authentication agent and `gnome-keyring-daemon`
- XDG desktop portals (on non-systemd systems)
- Waybar, Mako (or SwayNC fallback), and Hypridle
- Wallpaper restoration, clipboard watchers (`wl-paste` + `cliphist`), and tray applets
- GTK cursor/color-scheme sync via `gsettings` (inheriting `XCURSOR_THEME` and `XCURSOR_SIZE` from `lua/environment.lua`)

## 9. Configure Waybar

The main Waybar configuration is in `config/waybar/`:

- `config.jsonc` — module order, module options, click actions, and polling intervals.
- `style.css` — visual styling and CSS rules.
- `themes/nuroneko-dynamic.css` — generated color tokens imported by the stylesheet.

Edit `config.jsonc` to add, remove, or reorder modules. Edit `style.css` for spacing, typography, borders, and component appearance.

> [!WARNING]
> `nuroneko-dynamic.css` is generated by the `wallpaper-theme` utility. Do not treat it as the primary place for manual color changes; the generator can overwrite it when the wallpaper changes.

Restart Waybar with `SUPER + SHIFT + B` after a configuration change. Check the terminal output if Waybar fails to parse the JSONC or CSS.

## 10. Configure the other applications

| Component | Configuration location | Typical changes |
| :--- | :--- | :--- |
| Rofi | `config/rofi/` | Launcher, quick menu, clipboard, emoji, keybind, and wallpaper selector themes |
| Mako | `config/mako/` | Notification appearance and behavior |
| SwayNC | `config/swaync/` | Alternative notification center and DND appearance |
| Wlogout | `config/wlogout/` | Power menu layout and styling |
| Fish | `config/fish/` | Shell initialization, abbreviations, aliases, and functions |
| Kitty | `config/kitty/` | Terminal appearance and behavior |
| Neovim | `config/nvim/` | LazyVim options and plugins |
| Tmux | `config/tmux/` | Status line, keybindings, and plugins |
| Yazi | `config/yazi/` | File manager layout, `init.lua`, keymaps, and `package.toml` (run `ya pkg install` on fresh installs) |
| Cava | `config/cava/` | Audio visualizer appearance |

The repository may contain more application configuration folders than this quick reference. Browse `config/` for the complete set.

For Yazi plugins, upstream plugin sources are not vendored in Git (`config/yazi/plugins/` is gitignored). After deploying the configuration on a fresh machine, install the declared plugins from `config/yazi/package.toml` with:

```bash
ya pkg install
```

## 11. Add wallpapers

The asset deployment stage copies wallpapers from `assets/wallpapers/` into:

```text
${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers/
```

You can also add image files directly to that directory. The wallpaper helper scans the top level for JPG, JPEG, PNG, WebP, and GIF files.

Useful commands:

```bash
wallpaper select        # Open the wallpaper selector
wallpaper random        # Choose a random wallpaper
wallpaper set /path/to/image.png
wallpaper restore       # Restore the current selection
```

The helper keeps the current selection through the `wallpapers/current` link. If a file with the same name already exists during asset deployment, the installer skips it rather than overwriting it.

## 12. Apply and validate changes

- Hyprland: press `SUPER + CTRL + R` to reload the configuration.
- Waybar: press `SUPER + SHIFT + B` to restart the bar.
- Keybindings: press `SUPER + /` to open the shortcut reference.
- Lua syntax: run `luac -p` on the Lua file you changed, when `luac` is installed.

Example:

```bash
luac -p ~/.config/hypr/lua/monitors.lua
```

A syntax check does not guarantee that every Hyprland Lua API call is valid at runtime. Reload the session and inspect the compositor output after editing.

## Related guides

- [Desktop Usage](./usage.md)
- [Components](./components.md)
- [Troubleshooting](./troubleshooting.md)
