# minimizeWin

A small Hyprland titlebar workflow that adds familiar window controls and a usable minimize/restore action.

This repository is an independent integration project. It does **not** create a GitHub fork of Hyprland or its plugins. Window decorations are provided by the official [hyprbars](https://github.com/hyprwm/hyprland-plugins/tree/main/hyprbars) plugin; this project supplies the controls configuration and the minimize/restore helper.

## Features

- Minimize the window whose titlebar button was clicked into the named special workspace `special:minimized`.
- Restore the most recently minimized window to the workspace it came from.
- List windows currently tracked as minimized.
- Maximize/restore using Hyprland's `maximized` fullscreen mode (not exclusive fullscreen).
- Close button.
- Double-click the titlebar to toggle maximize/restore.

> Minimized windows are moved to a dedicated special workspace, not destroyed. The helper records their original workspace ID and restores them there. This first implementation restores the most recently minimized window; a taskbar-style visual list and per-window restore UI are planned separately.

## Requirements

- Hyprland 0.57.x with the matching Hyprland development headers.
- The official `hyprbars` plugin, installed for the exact running Hyprland build.
- `hyprctl`, `jq`, and Bash.

Install the official plugin through `hyprpm` so it selects the matching pinned release:

```bash
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprbars
```

Do not load a plugin binary built against a different Hyprland revision. Hyprland plugins are ABI-sensitive.

## Install the helper

From a clone of this repository:

```bash
./install.sh
```

The helper is installed to `~/.local/bin/minimizewin`.

## Configure titlebar buttons

Import `config/hyprbars.lua` from your Hyprland Lua configuration after Hyprland's `hl` API is available. The file configures three buttons (close, maximize/restore, minimize) and double-click maximize.

If your setup uses a different config loader, copy the contents into the part of your configuration where `hl.config` and `hl.plugin.hyprbars` are available.

## Restore shortcut

Add this to your Hyprland binds:

```ini
bind = SUPER SHIFT, M, exec, $HOME/.local/bin/minimizewin restore
```

The shortcut restores the latest minimized window to its original workspace.

## Helper commands

```bash
minimizewin minimize-active
minimizewin restore
minimizewin list
```

## Current scope / next development

- [x] Initial project structure and documented architecture.
- [x] Titlebar button configuration using the official Hyprbars Lua API.
- [x] Save original workspace and minimize the clicked window.
- [x] Restore the most recently minimized window.
- [x] List tracked minimized windows in the terminal.
- [ ] Visual taskbar / tray integration for restoring any selected window.
- [ ] Per-window maximize state polish and geometry tests.
- [ ] Build and runtime validation against the user's exact Hyprland 0.57.2 package.

The C++ decoration renderer remains upstream Hyprbars. This keeps the project small and avoids duplicating a compositor plugin whose API must match the exact Hyprland build.
