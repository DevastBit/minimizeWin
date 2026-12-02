# minimizeWin

Desktop-style window controls for **Hyprland + hyprbars + Noctalia**. This is an independent integration, not a fork of any upstream project.

## Features
- Titlebar close, maximize/restore and minimize buttons.
- Double-click titlebar to toggle maximize/restore.
- Minimize windows to hidden `special:minimized`.
- Track multiple windows across numbered and named workspaces, preserving original workspace, monitor, app identity, floating state and geometry metadata.
- Restore latest, a selected window, or all minimized windows.
- JSON state output and stale-record cleanup.
- Noctalia taskbar widget with one clickable title chip per minimized window.
- Noctalia launcher provider: type `/mw` and select a minimized window to restore it.

## Requirements
Hyprland 0.57.x, official hyprbars built for the exact running Hyprland revision, Bash, jq, GNU findutils, util-linux (`flock` recommended). Noctalia Shell v5+ is required only for its optional integration. The plugin targets API level 9 (the minimum level required for function-valued UI callbacks).

Hyprland plugins are ABI-sensitive. Install the plugin for your exact Hyprland build:
```bash
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprbars
```

## Install
```bash
./install.sh
./install.sh install-noctalia
noctalia msg plugins enable devastbit/minimizewin
```
The first command installs `~/.local/bin/minimizewin`. The second installs the Noctalia plugin under `$XDG_DATA_HOME/noctalia/plugins/minimizewin` (default: `~/.local/share/noctalia/plugins/minimizewin`); the third enables it. Then add **Minimized Windows** from Noctalia's Add Widget picker.

Load `config/hyprbars.lua` (dark preset) or `config/hyprbars-light.lua` (light preset) after the Hyprland Lua API and hyprbars plugin are available. Use one preset at a time. Both provide close/maximize/minimize controls, hover icons and double-click maximize. Maximize uses Hyprland's documented `maximized` mode, not exclusive fullscreen.

## Keybinds
```ini
bind = SUPER SHIFT, M, exec, $HOME/.local/bin/minimizewin restore
bind = SUPER SHIFT CTRL, M, exec, $HOME/.local/bin/minimizewin restore-all
```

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
```
Add **Minimized Windows** to a Noctalia bar. Each minimized window appears as its own compact, clickable title chip; selecting one restores that exact window. The widget also has a refresh control. In the launcher, type `/mw` and select a result to restore a window. Install the helper first; the plugin does not alter system configuration.

## Uninstall
```bash
./install.sh uninstall-noctalia
./install.sh uninstall
```
The Noctalia plugin and helper are removed; saved window state is intentionally retained. If you registered a custom Noctalia path source, remove it separately with `noctalia msg plugins source remove minimizewin-dev`.

## Validation
Live compositor testing requires a running Hyprland 0.57.x session with a matching hyprbars build. The repository cannot bundle a universal ABI-compatible plugin binary. Minimize moves windows to a hidden special workspace; it does not suspend applications. The Noctalia bar widget is a compact per-window taskbar; the launcher is an additional way to find and restore windows.

## Layout
- `src/minimizewin`: CLI and state management.
- `config/hyprbars.lua` / `config/hyprbars-light.lua`: dark and light titlebar presets.
- `noctalia/minimizewin`: Noctalia widget and launcher provider.
- `install.sh`: installer/uninstaller.
