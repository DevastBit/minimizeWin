# minimizeWin

Desktop-style window controls for **Hyprland + hyprbars + Noctalia**. This is an independent integration, not a fork of any upstream project.

## Features
- Titlebar close, maximize/restore and minimize buttons.
- Double-click titlebar to toggle maximize/restore.
- Minimize windows to hidden `special:minimized`.
- Track multiple windows across numbered and named workspaces, preserving original workspace, monitor, app identity, floating state and geometry metadata.
- Restore latest, a selected window, or all minimized windows.
- JSON state output and stale-record cleanup.
- Workspace-scoped Alt+Tab picker for normal and minimized windows, including restore to saved floating geometry.
- Noctalia taskbar widget with one clickable title chip per minimized window.
- Noctalia launcher provider: type `/mw` and select a minimized window to restore it.

## Requirements
Hyprland 0.57.x, official hyprbars built for the exact running Hyprland revision, Bash, jq, GNU findutils, util-linux (`flock` recommended). Noctalia Shell v5+ is required only for its optional integration. The plugin targets API level 9 (the minimum level required for function-valued UI callbacks).

Hyprland plugins are ABI-sensitive. For Hyprland 0.57.x, use the matching official plugin release instead of building the moving `main` branch:

```bash
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins 2e03a09a92ba8b0adcd2840a69d84ffc2174b886
hyprpm enable hyprbars
hyprpm reload
```

The explicit commit above is the official `hyprland-plugins` manifest pin for your Hyprland 0.57.2 commit (`11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947`). It uses the compatible scalar-rounding API; the moving upstream `main` branch currently contains a different rounding API and fails against these headers. This pin was verified against the official manifest and the build failure reported in [hyprland-plugins issue #724](https://github.com/hyprwm/hyprland-plugins/issues/724).

## Install
```bash
./install.sh
./install.sh install-noctalia
noctalia msg plugins enable devastbit/minimizewin
```
The first command installs `~/.local/bin/minimizewin`. The second installs the Noctalia plugin under `$XDG_DATA_HOME/noctalia/plugins/minimizewin` (default: `~/.local/share/noctalia/plugins/minimizewin`); the third enables it. Then add **Minimized Windows** from Noctalia's Add Widget picker.

After installing and enabling hyprbars, load exactly one preset from your `~/.config/hypr/hyprland.lua` using Lua `require()` (Hyprland 0.55+ uses Lua configuration):

```lua
-- Choose ONE preset; use the absolute path to your cloned repository.
require("/absolute/path/to/minimizeWin/config/hyprbars")
-- Or instead:
-- require("/absolute/path/to/minimizeWin/config/hyprbars-light")
```

The presets safely do nothing while Hyprbars is not loaded. When Hyprbars initializes it reloads the Hyprland config, at which point the preset applies its settings and registers the buttons. To load enabled plugins automatically on each Hyprland start, add this once to `hyprland.lua`:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpm reload")
end)
```

Keep the repository at that path, or update the `require()` path if you move it. Both presets provide close/maximize/minimize controls, hover icons and double-click maximize. Maximize uses Hyprland's documented `maximized` mode, not exclusive fullscreen.

## Keybinds

Use Noctalia's **native window switcher** for the real-thumbnail Alt+Tab experience. It captures actual window previews when the compositor exposes the image-capture protocol; it falls back to an application icon only when a preview cannot be captured. Apply the Windows-like horizontal row and current-workspace scope with these commands (Noctalia saves them in its settings.toml automatically):

~~~bash
noctalia msg config-set shell.window_switcher.style "'compact'"
noctalia msg config-set shell.window_switcher.mru true
noctalia msg config-set shell.window_switcher.show_caption true
noctalia msg config-set shell.window_switcher.show_count true
noctalia msg config-set shell.window_switcher.show_app_icon true
noctalia msg config-set shell.window_switcher.show_all_outputs false
noctalia msg config-set shell.window_switcher.current_workspace_only true
~~~

Add these bindings at the **very end** of ~/.config/hypr/hyprland.lua, after all other config includes and keybind definitions:

~~~lua
local minimizeWin = (os.getenv("HOME") or "") .. "/.local/bin/minimizewin"

hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")
hl.unbind("SUPER + SHIFT + M")
hl.unbind("SUPER + SHIFT + CTRL + M")

-- Hold Alt and press Tab to cycle; release Alt to activate the selected window.
hl.bind("ALT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold"))
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold reverse"))

-- Restore the most recently minimized window / restore every minimized window.
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd(minimizeWin .. " restore"))
hl.bind("SUPER + SHIFT + CTRL + M", hl.dsp.exec_cmd(minimizeWin .. " restore-all"))
~~~

The native switcher owns keyboard focus while it is open: Tab / Shift+Tab cycles previews, releasing Alt confirms, Enter confirms, and Escape cancels. The current_workspace_only setting keeps the list scoped to the current workspace on the monitor where the switcher opens.

**Important limitation:** MinimizeWin currently parks minimized windows in special:minimized. Noctalia's native workspace-only switcher does not list those parked windows. Use SUPER + SHIFT + CTRL + M to restore all of them, or SUPER + SHIFT + M to restore the most recently minimized one. The Minimized Windows bar widget and /mw launcher provider remain available for restoring a specific parked window.

## Commands
```bash
minimizewin minimize-active
minimizewin minimize 0xWINDOW_ADDRESS
minimizewin restore
minimizewin restore 0xWINDOW_ADDRESS
minimizewin restore-all
minimizewin list
minimizewin list --json
```

## Noctalia
Alternatively, instead of `install-noctalia`, register the repository's `noctalia` directory as a local plugin source:
```bash
noctalia msg plugins source add minimizewin-dev path /absolute/path/to/minimizeWin/noctalia
noctalia msg plugins enable devastbit/minimizewin
``
Add **Minimized Windows** to a Noctalia bar. Each minimized window appears as its own compact, clickable title chip; selecting one restores that exact window. The widget also has a refresh control. In the launcher, type `/mw` and select a result to restore a window. Install the helper first; the plugin does not alter system configuration.

## Uninstall
```bash
./install.sh uninstall-noctalia
./install.sh uninstall
``
The Noctalia plugin and helper are removed; saved window state is intentionally retained. If you registered a custom Noctalia path source, remove it separately with `noctalia msg plugins source remove minimizewin-dev`.

## Validation
Live compositor testing requires a running Hyprland 0.57.x session with a matching hyprbars build. The repository cannot bundle a universal ABI-compatible plugin binary. Minimize moves windows to a hidden special workspace; it does not suspend applications. The Noctalia bar widget is a compact per-window taskbar; the launcher is an additional way to find and restore windows.

## Layout
- `src/minimizewin`: CLI and state management.
- `config/hyprbars.lua` / `config/hyprbars-light.lua`: dark and light titlebar presets.
- `noctalia/minimizewin`: Noctalia widget and launcher provider.
- `install.sh`: installer/uninstaller.
