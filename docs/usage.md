# Desktop Usage

This guide describes the everyday workflows provided by the default Nuroneko keybindings and helper scripts. The active shortcut reference is also available inside the session with `SUPER + /`.

> [!NOTE]
> `SUPER` is the default modifier key in the current keybinding module. Shortcuts can change when you edit `config/hypr/lua/keybindings.lua`.

## 1. Applications and menus

| Shortcut | Action |
| :--- | :--- |
| `SUPER + ENTER` | Open the detected terminal |
| `SUPER + D` | Open the application launcher |
| `SUPER + SHIFT + D` | Open the quick menu |
| `SUPER + B` | Open the detected browser |
| `SUPER + E` | Open the detected file manager |
| `SUPER + SHIFT + E` | Open the terminal file manager |
| `SUPER + C` | Open the detected editor |
| `SUPER + .` | Open the emoji picker |
| `SUPER + =` | Open the calculator |
| `CTRL + SHIFT + ESC` | Open the system monitor |

Applications are resolved from installed commands. See [Configuration](./configuration.md#7-select-preferred-applications) to force a particular application.

## 2. Window management

The default bindings include:

| Shortcut | Action |
| :--- | :--- |
| `SUPER + Q` | Close the active window |
| `SUPER + SHIFT + Q` | Force-close the active window |
| `SUPER + SPACE` | Toggle floating mode |
| `ALT + ENTER` | Toggle fullscreen |
| `SUPER + P` | Toggle pseudo mode |
| `SUPER + J` | Toggle split direction |
| `SUPER + G` | Toggle window group |
| `SUPER + U` | Focus urgent or last window |
| `SUPER + Arrow` | Move focus in the selected direction |
| `SUPER + SHIFT + Arrow` | Resize the active window |
| `SUPER + CTRL + SHIFT + Arrow` | Move the active window |

Workspace shortcuts and additional group controls are listed in the in-session reference.

## 3. Screenshot and OCR

The default screenshot bindings are:

| Shortcut | Action |
| :--- | :--- |
| `Print` | Capture the full screen |
| `SHIFT + Print` | Select and capture a region |
| `CTRL + Print` | Capture the active window |
| `SUPER + O` | Select a region and copy recognized text (OCR) |

The deployed command can also be used from a terminal:

```bash
screenshot full
screenshot region
screenshot active
screenshot region --annotate
screenshot ocr
```

Screenshot files are saved under the Pictures directory's `Screenshots/` folder by default. Override the directory with `NURONEKO_SCREENSHOT_DIR`. OCR uses Tesseract with `ind+eng` by default; change the language list with `TESSERACT_LANG` when the matching language data is installed.

## 4. Clipboard history

- `SUPER + V` opens the clipboard history workflow.
- `SUPER + SHIFT + V` opens the alternate clipboard workflow.

Nuroneko uses `cliphist` with `wl-clipboard`. Startup watchers store text and image clipboard content while the session is running. If history is empty, see [Troubleshooting](./troubleshooting.md#clipboard-history-is-empty).

## 5. Wallpapers and dynamic colors

| Shortcut | Action |
| :--- | :--- |
| `SUPER + W` | Open the wallpaper selector |
| `SUPER + SHIFT + W` | Apply a random wallpaper |

Terminal commands:

```bash
wallpaper select
wallpaper random
wallpaper set /path/to/wallpaper.png
wallpaper restore
```

When the wallpaper changes, `wallpaper-theme` extracts a palette and refreshes the generated Waybar, Mako, and Cava theme data. Existing wallpaper selections are preserved when the asset installer runs again.

## 6. Notifications and Do Not Disturb

`SUPER + N` opens the notification workflow. The keybinding module also provides commands to dismiss notifications and toggle Do Not Disturb. Exact behavior depends on the configured notification backend (`mako` or `swaync`).

The selected backend is set in `config/hypr/lua/autostart.lua` through `NOTIFY_DAEMON`.

## 7. Power and session controls

| Shortcut | Action |
| :--- | :--- |
| `SUPER + ESC` | Open the power menu |
| `SUPER + SHIFT + L` | Lock the session |
| `SUPER + CTRL + SHIFT + P` | Suspend |
| `SUPER + CTRL + SHIFT + R` | Reboot |
| `SUPER + CTRL + SHIFT + S` | Shut down |
| `SUPER + CTRL + SHIFT + Q` | Exit Hyprland |

Power actions depend on the session and login service being correctly configured. On Artix, verify the D-Bus and Elogind integration if suspend or power actions fail.

## 8. Waybar and compositor controls

| Shortcut | Action |
| :--- | :--- |
| `SUPER + /` | Show the keybinding reference |
| `SUPER + CTRL + R` | Reload Hyprland configuration |
| `SUPER + SHIFT + B` | Restart Waybar |
| `SUPER + K` | Pick a color with Hyprpicker |
| `SUPER + SHIFT + A` | Open the audio volume control |

Waybar modules also expose clickable controls for network, Bluetooth, audio, brightness, battery, power profile, notifications, and system monitoring when the relevant utilities and services are available.

## 9. Custom helper commands

| Command | Purpose |
| :--- | :--- |
| `sysinfo` | Print combined CPU, RAM, and temperature data as Waybar JSON |
| `sysinfo cpu` | Print CPU usage |
| `sysinfo ram` | Print memory usage |
| `sysinfo temp` | Print CPU temperature (`N/A` when no supported sensor is found) |
| `sysinfo all` | Print all supported metrics |
| `wallpaper ...` | Manage wallpapers and dynamic theme refresh |
| `screenshot ...` | Capture the screen or run region OCR |

`media-title` is normally launched by Waybar to display MPRIS media metadata; it is not intended as a one-shot command.

## Related guides

- [Configuration](./configuration.md)
- [Components](./components.md)
- [Troubleshooting](./troubleshooting.md)
