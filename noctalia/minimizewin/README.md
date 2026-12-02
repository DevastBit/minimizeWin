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


## Window switching

For the Windows-style real-thumbnail Alt+Tab interface, use Noctalia's built-in window switcher rather than the plugin's text launcher provider. Configure its style as compact and bind Alt+Tab to:

~~~lua
hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")
hl.bind("ALT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold"))
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold reverse"))
~~~

Hold Alt and tap Tab to cycle; release Alt to activate. The /mw provider remains available as a separate way to locate and restore one of MinimizeWin's parked windows. Since those windows live in special:minimized, the native current-workspace switcher does not list them. The main repository README documents the restore and restore-all shortcuts.
