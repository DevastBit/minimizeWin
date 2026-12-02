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
