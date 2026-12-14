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
| `appearance.lua` | Gaps, borders, rounding, opacity, blur, shadows, and animation profile |
| `theme.lua` | Palette, fonts, cursor, and GTK color scheme |
| `variables.lua` | Application discovery and commands used by keybindings |
| `keybindings.lua` | Keyboard shortcuts and dispatch actions |
| `misc.lua` | Miscellaneous compositor, cursor, rendering, and XWayland behavior |
| `autostart.lua` | Startup applications, audio stack, notification daemon, applets, and wallpaper restore |

The current project targets Hyprland `0.57.x` and uses the native Lua configuration interface. Keep that version target in mind when copying configuration examples from other Hyprland releases.

## 2. Change the monitor profile

Edit `lua/monitors.lua` and select one of the built-in profiles by changing `ACTIVE_PROFILE`:

```lua
local ACTIVE_PROFILE = "auto"
```

Available profile names:

- `auto` — lets Hyprland choose preferred monitor settings.
- `laptop_hidpi` — example laptop display profile with scale `1.25`.
- `dual_extend` — example internal plus HDMI extended desktop.
- `mirror` — example internal plus HDMI mirrored display.

The example profiles use output names such as `eDP-1` and `HDMI-A-1`. Check the real names reported by:

```bash
hyprctl monitors
```

Replace the example output names and adjust `mode`, `position`, and `scale` to match the actual hardware. Do not copy the example monitor names blindly.

## 3. Change keyboard, pointer, and touchpad behavior

Edit `lua/input.lua`. Common settings include:

```lua
local KEYBOARD = {
    layout  = "us",
    variant = "",
    options = "",
    numlock = true,
}
```

Change `layout`, `variant`, and `options` for your keyboard. The same module contains pointer sensitivity, acceleration, touchpad scrolling, tapping, and gesture settings. Device-specific overrides can be added to the `DEVICES` table after checking the device name exposed by the system.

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

`lua/theme.lua` is the shared theme source. It defines:

- Cursor theme and cursor size.
- GTK color scheme.
- Sans and monospace fonts.
- The Catppuccin Mocha palette tokens used by the Hyprland appearance module.

Color values are six-character hexadecimal strings without a leading `#`, for example:

```lua
palette = {
    base = "1e1e2e",
    text = "cdd6f4",
    mauve = "cba6f7",
}
```

When changing a token, preserve the expected token names because other modules refer to them. The `Shiroko` cursor is also installed as a system-level default by the system integration stage; changing the session cursor in `theme.lua` does not automatically replace every global cursor setting.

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

Edit `lua/autostart.lua` to select the notification daemon:

```lua
local NOTIFY_DAEMON = "mako"
```

The supported choices in the module are `mako` and `swaync`. Mako is the current default. Avoid starting both notification daemons simultaneously unless you deliberately configure that behavior.

The same file starts the desktop's user-level components, including Waybar, Hypridle, PipeWire processes when they are not already running, clipboard watchers, applets, the authentication agent, and wallpaper restoration.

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
| Yazi | `config/yazi/` | File manager layout and theme |
| Cava | `config/cava/` | Audio visualizer appearance |

The repository may contain more application configuration folders than this quick reference. Browse `config/` for the complete set.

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
