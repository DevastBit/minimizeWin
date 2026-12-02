# Minimized Windows — Noctalia plugin

Adds a Noctalia bar widget and launcher provider for the minimizeWin Hyprland helper.

## Requirements

- Noctalia Shell v5+ (plugin API 9 or newer).
- Hyprland and the official hyprbars plugin.
- Installed helper at `~/.local/bin/minimizewin`.

## Install from this repository

From the repository root, install both parts and enable the plugin:

```bash
./install.sh
./install.sh install-noctalia
noctalia msg plugins enable devastbit/minimizewin
```

Alternatively, register the repository's `noctalia` directory as a local plugin source:

```bash
noctalia msg plugins source add minimizewin-dev path /absolute/path/to/minimizeWin/noctalia
noctalia msg plugins enable devastbit/minimizewin
```

Then add **Minimized Windows** to a bar using Noctalia's Add Widget picker.

## Use

- Each minimized window appears as an individual compact title button in the bar.
- Click a window button to restore that exact window.
- Use the refresh button to update the list.
- Open the Noctalia launcher and type `/mw`.
- Select a result to restore that exact window to its original workspace.

The plugin invokes the helper through Noctalia's shell subprocess API; it does not change Hyprland configuration. Remove a manually installed copy with `./install.sh uninstall-noctalia`.


## Workspace-scoped Alt+Tab picker

The `/mw` provider lists normal and MinimizeWin windows saved from the active workspace only. Selecting a minimized floating entry restores its original workspace, monitor-relative position and size. Tiled windows are reinserted by the active Hyprland layout, which may choose a different tile slot. Put this at the very end of `~/.config/hypr/hyprland.lua`, after other config includes and keybind definitions. Unbinding first prevents an older Alt+Tab definition from competing with this one:

```lua
hl.unbind("ALT + TAB")
hl.bind("ALT + TAB", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher /mw"))
```

Select a result and press Enter. The helper's windows are kept in a special workspace, so Noctalia's native workspace-only switcher cannot include them.
