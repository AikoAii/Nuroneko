# Troubleshooting

This guide covers common installation and desktop issues. Start with the built-in diagnostic command before changing multiple settings at once.

## 1. First diagnostic steps

From the repository directory, run:

```bash
./install.sh doctor
```

The doctor command checks the detected distribution and init system, selected commands, deployment state, and supported service status. It also reports whether an AUR helper is available.

Collect basic environment information when reporting a problem:

```bash
cat /etc/os-release
hyprland --version
printf 'Init: '; ps -p 1 -o comm=
printf 'Session: %s\n' "$XDG_SESSION_TYPE"
```

Do not post private logs that contain tokens, personal file paths, or other sensitive information.

## 2. Installer exits immediately

### `Do not run this installer as root`

**Cause:** The installer refuses to run with UID 0 because it deploys user files and may invoke `makepkg` for AUR packages.

**Fix:** Run it from your normal desktop user account:

```bash
./install.sh --dry-run
./install.sh
```

Do not prefix the installer with `sudo`. The installer uses `sudo` or `doas` internally for privileged tasks.

### `Neither sudo nor doas found`

**Cause:** No supported privilege escalation command was found.

**Fix:** Install and configure either `sudo` or `doas`, then ensure your user is allowed to perform the required system operations.

### `Unsupported distribution` or `Unsupported init system`

**Cause:** The installer could not identify an Arch-compatible distribution or one of the supported init systems.

**Fix:** Verify that the system is Arch Linux or Artix Linux, that `/etc/os-release` is present, and that PID 1 is the expected init. Other distributions and init systems are not currently installer targets.

### `Missing required command`

**Cause:** A core command needed by the installer is not installed or cannot be found in `PATH`.

**Fix:** Install the missing command using the distribution's package manager, open a new shell if `PATH` was changed, and rerun the installer.

## 3. Package installation or AUR failures

### Official package installation fails

**Check:** Refresh repository metadata and confirm that your mirrors and repositories are enabled for your distribution. Check the exact package name in the manifest selected by the installer.

```bash
sudo pacman -Syu
```

Use `doas` instead of `sudo` when that is your configured privilege command. Avoid mixing repositories from different Arch/Artix branches.

### AUR package build fails

**Cause:** AUR packages are community-maintained and can fail because of changed sources, missing build dependencies, temporary network failures, or package updates.

**Fix:** Read the failing package output, inspect its `PKGBUILD`, and retry the package separately with your chosen AUR helper. The installer prefers `paru`, then `yay`; without either, it uses `makepkg -si`. Do not run `makepkg` as root.

### Rust tools were skipped or are missing

**Cause:** Cargo was not available, the Rust build failed, or the release binaries were not produced.

**Fix:** Check the toolchain and build output:

```bash
rustc --version
cargo --version
```

The crate requires Rust `1.82` or newer. Install the `rust` package, then rerun the configuration stage. Check that these files exist afterward:

```bash
ls -l ~/.local/bin/{wallpaper-theme,sysinfo,media-title}
```

If the shell cannot find them, confirm that `~/.local/bin` is in `PATH` and start a new session.

## 4. Hyprland session does not start

### SDDM does not show a Hyprland session

**Check:** Confirm that the session entry exists:

```bash
ls -l /usr/share/wayland-sessions/hyprland.desktop
```

On non-`systemd` systems, also check:

```bash
ls -l /usr/local/bin/nuroneko-hyprland-session
```

**Fix:** Rerun the system integration stage from the repository, review its output, and verify that SDDM is installed and enabled for the active init system. Select **Hyprland** from the session menu at login.

### D-Bus or login-session errors on Artix

**Cause:** The non-`systemd` session relies on D-Bus and Elogind integration, with a session wrapper that starts D-Bus conditionally.

**Fix:** Confirm that the packages from `packages/nonsystemd-common.txt` and the matching `packages/init/<init>.txt` manifest are installed. Check the D-Bus and Elogind services with the service manager used by your system. Verify the wrapper is executable:

```bash
stat /usr/local/bin/nuroneko-hyprland-session
```

### Hyprland starts but Lua configuration fails

**Checks:**

1. Confirm the installed Hyprland release matches the project's `0.57.x` target.
2. Check that `~/.config/hypr/hyprland.lua` and the required `lua/` modules exist.
3. Validate the syntax of the file you last edited:

   ```bash
   luac -p ~/.config/hypr/lua/FILE.lua
   ```

4. Revert the last change if the error began immediately after editing a module.

A Lua syntax check does not validate every Hyprland runtime API call. Read the compositor's startup output for the exact module or API error.

### A keybinding launches the wrong app or nothing

**Cause:** The application resolver selects the first installed candidate. If a preferred app is not on `PATH`, another candidate may be selected or the command may fail.

**Fix:** Install the intended application or set its command in the `OVERRIDES` table in `config/hypr/lua/variables.lua`. See [Configuration](./configuration.md#7-select-preferred-applications).

## 5. Monitor or input problems

### External monitor is blank or positioned incorrectly

**Check:**

```bash
hyprctl monitors
```

**Fix:** Use the actual output names in `config/hypr/lua/monitors.lua`. The included `dual_extend` and `mirror` profiles use example names (`eDP-1`, `HDMI-A-1`); they may differ on your machine. Start with the `auto` profile if the manual profile does not match the hardware.

### Keyboard layout is incorrect

**Fix:** Change `KEYBOARD.layout`, `variant`, and `options` in `config/hypr/lua/input.lua`, then reload Hyprland. Use an XKB layout name supported by your system.

### Touchpad or mouse behavior is uncomfortable

**Fix:** Adjust the touchpad and pointer settings in `input.lua` incrementally. Change one value at a time, reload the session, and test before changing additional options.

## 6. Waybar problems

### Waybar does not start or disappears

**Checks:**

```bash
command -v waybar
waybar
```

Running Waybar from a terminal can reveal parsing or missing-module errors. Check `config/waybar/config.jsonc` for invalid JSONC and `config/waybar/style.css` for CSS errors. Restart it with `SUPER + SHIFT + B`.

### CPU, RAM, or temperature module is empty

**Fix:** Confirm `sysinfo` is installed and executable:

```bash
command -v sysinfo
sysinfo all
```

Temperature can legitimately report `N/A` when the kernel does not expose a supported CPU sensor under `/sys`. CPU and memory values do not depend on a dedicated hardware monitoring daemon.

### Media title is missing

**Checks:**

```bash
command -v media-title
playerctl -l
```

The media player must expose MPRIS metadata. A browser or player that does not publish MPRIS state will not appear in the media module. Confirm `playerctl` is installed and that a media session is active.

## 7. Audio, network, Bluetooth, and brightness

### No audio or volume control

**Check:** Confirm these components are installed:

```bash
command -v pipewire pipewire-pulse wireplumber wpctl
```

The startup module starts PipeWire, `pipewire-pulse`, and WirePlumber when they are not already running. Avoid starting duplicate instances from an unrelated autostart configuration. Check user-session logs for PipeWire errors.

### Network or Bluetooth tray icon is missing

**Check:** Confirm NetworkManager/BlueZ and their applets are installed, then verify their services are enabled for the active init system. Nuroneko starts `nm-applet` and `blueman-applet` during session startup.

### Brightness controls do not work

**Cause:** A supported backlight device may not exist, or the current user may not have permission to access it.

**Check:**

```bash
brightnessctl -l
ls -l /sys/class/backlight/
```

Use the device and permission guidance for your hardware. Do not apply broad permission changes to `/sys` as a workaround.

## 8. Wallpaper or dynamic theme problems

### Wallpaper selector is empty

**Check:**

```bash
find "${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers" -maxdepth 1 -type f
command -v awww-daemon
command -v magick
```

Add supported image files to the wallpaper directory. The helper scans top-level JPG, JPEG, PNG, WebP, and GIF files. Confirm that the wallpaper daemon is available and that the session startup completed.

### Wallpaper changes but colors do not update

**Cause:** The `wallpaper-theme` helper or ImageMagick may be missing, or the theme refresh may have failed.

**Fix:**

```bash
command -v wallpaper-theme
command -v magick
```

Rebuild the Rust helpers if necessary. Inspect the wallpaper helper's theme log under `${XDG_CACHE_HOME:-$HOME/.cache}/nuroneko/wallpaper-theme/` for refresh errors. Do not manually edit `waybar/themes/nuroneko-dynamic.css`; it is generated output.

### Previous wallpaper is not restored

**Check:**

```bash
ls -l "${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers/current"
wallpaper restore
```

The `current` path is a symlink to the selected wallpaper. Recreate the selection with `wallpaper select` if its target no longer exists.

## 9. Screenshot, OCR, and clipboard problems

### Screenshot capture fails

**Check:** Confirm `grim`, `slurp`, and `wl-copy` are installed. Active-window capture also requires a running Hyprland session and `hyprctl`. Region selection requires `slurp` to be able to interact with the current Wayland session.

### Satty annotation is unavailable

Install or repair `satty` and run a capture mode with `--annotate`, for example:

```bash
screenshot region --annotate
```

### OCR says language data is missing

The default OCR language is `ind+eng`. Confirm the language data is installed:

```bash
tesseract --list-langs
```

Install the matching Tesseract language packages or set `TESSERACT_LANG` to a language that is available.

### Clipboard history is empty

**Cause:** The clipboard watcher may not have started, or the clipboard helper is not running in the active Wayland session.

**Check:**

```bash
command -v cliphist wl-paste wl-copy
pgrep -af 'wl-paste.*cliphist'
cliphist list
```

Log out and back in after fixing the startup configuration. Confirm both text and image watcher commands are present in `autostart.lua`.

## 10. Notifications or power controls do not work

### No notifications appear

Confirm the selected backend matches `NOTIFY_DAEMON` in `autostart.lua` and that the corresponding package is installed. Mako is the default; SwayNC is the alternative. Avoid running both unintentionally.

### Suspend, reboot, or shutdown fails

Power actions depend on the login/session service. On Artix, check D-Bus and Elogind packages and service state. On `systemd`, confirm the logind service is available. Inspect the exact command error before changing polkit or service permissions.

## 11. Still stuck?

When opening an issue, include:

- Distribution and init system.
- Hyprland version.
- The exact command or shortcut that failed.
- Relevant error output, with private data redacted.
- What you already checked or changed.

Also attach the output of `./install.sh doctor` when the problem is related to installation or service setup.

## Related guides

- [Installation](./installation.md)
- [Configuration](./configuration.md)
- [Desktop Usage](./usage.md)
- [FAQ](./faq.md)
