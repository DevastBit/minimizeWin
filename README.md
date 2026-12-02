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

Hyprland plugins are ABI-sensitive. For Hyprland 0.57.x, use the matching official plugin release instead of building the moving `main` branch:

On Arch Linux, `hyprpm` is packaged separately from Hyprland. Install it first if the command is missing:

```bash
sudo pacman -S hyprpm
```

```bash
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins 2e03a09a92ba8b0adcd2840a69d84ffc2174b886
hyprpm enable hyprbars
hyprpm reload
```

The explicit commit above is the official `hyprland-plugins` manifest pin for your Hyprland 0.57.2 commit (`11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947`). It uses the compatible scalar-rounding API; the moving upstream `main` branch currently contains a different rounding API and fails against these headers. This pin was verified against the official manifest and the build failure reported in [hyprland-plugins issue #724](https://github.com/hyprwm/hyprland-plugins/issues/724).

## Install

Clone the repository and run the installer once. It configures the helper, Hyprland Lua bindings, Noctalia window-switcher presentation, and the Noctalia plugin drop-in as one managed installation:

~~~bash
git clone https://github.com/DevastBit/minimizeWin.git
cd minimizeWin
./install.sh install
~~~

The installer requires Bash, Python 3, jq, a running Noctalia session, Hyprland 0.57.x, and an existing `~/.config/hypr/hyprland.lua`. It creates dedicated files rather than replacing the user's main configuration:

- `~/.config/hypr/minimizewin.lua` — managed keybindings.
- `~/.config/hypr/minimizewin-hyprbars.lua` — optional titlebar preset; it activates when a compatible Hyprbars plugin is loaded.
- `~/.config/noctalia/minimizewin.toml` — compact thumbnail switcher preferences.
- `~/.local/share/noctalia/plugins/minimizewin/` — the local Noctalia widget and launcher provider.
- A clearly marked import block in `hyprland.lua` — removed by the uninstaller.

Hyprbars is optional because Hyprland plugins are ABI-sensitive. Install a Hyprbars build matching the exact running Hyprland revision to get titlebar minimize/maximize/close buttons. The keyboard minimize/restore bindings work without Hyprbars.

After installation, reload Hyprland:

~~~bash
hyprctl reload
~~~

### Keybindings

| Shortcut | Action |
| --- | --- |
| `Alt + Tab` | Open Noctalia's standard window switcher for regular windows. Minimized windows are listed separately by the MinimizeWin widget and `/mw` launcher. |
| `Alt + Shift + Tab` | Cycle backward. |
| `Super + M` | Minimize the active window. |
| `Super + Shift + M` | Restore the most recently minimized window. |
| `Super + Shift + Ctrl + M` | Restore all minimized windows. |

### Uninstall

Run the same installer from the cloned repository:

~~~bash
./install.sh uninstall
~~~

The uninstaller restores the previous effective values of every Noctalia window-switcher setting it changed, disables the plugin only if it was not already enabled before installation, removes its local plugin directory and managed configuration files, removes only its marked import block from `hyprland.lua`, and removes the installed helper. It first attempts to restore any windows still parked by MinimizeWin; if restoration fails, uninstall stops rather than leaving windows stranded. User-owned settings and unrelated lines in the main configuration are preserved.

Re-running the installer updates files only when its installation marker exists. If a destination file exists without that marker, the installer stops instead of overwriting a user-owned file.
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

## Noctalia integration

The installer deploys and enables the local Noctalia plugin automatically. Add **Minimized Windows** from the bar's Add-widget picker. Each minimized window gets its own restore button. In the launcher, type `/mw` to find minimized windows on the active workspace and restore one.

Alt+Tab remains Noctalia's built-in switcher and is not modified by this project. Hyprland special-workspace windows are not part of that switcher's normal candidate list. Use the MinimizeWin bar widget or type `/mw` in the Noctalia launcher to list and restore minimized windows. These integrations run as ordinary Noctalia plugins and do not require rebuilding or patching Noctalia.

## Uninstall

Run `./install.sh uninstall` from the cloned repository. The installer restores the saved Noctalia switcher settings, restores any windows still minimized by minimizeWin, disables the plugin only if it was not enabled before installation, and removes only files and the marked Hyprland import managed by this project. User-owned configuration and unrelated state are preserved.

## Validation
Live compositor testing requires a running Hyprland 0.57.x session with a matching hyprbars build. The repository cannot bundle a universal ABI-compatible plugin binary. Minimize moves windows to a hidden special workspace; it does not suspend applications. The Noctalia bar widget and `/mw` launcher are independent ways to find and restore windows; the built-in Alt+Tab switcher is left untouched.

## Layout
- `src/minimizewin`: CLI and state management.
- `config/hyprbars.lua` / `config/hyprbars-light.lua`: dark and light titlebar presets.
- `noctalia/minimizewin`: Noctalia widget and launcher provider.
- `install.sh`: installer/uninstaller.
