# minimizeWin

Desktop-style window controls and a thumbnail switcher for **Hyprland + hyprbars + Noctalia**. This is an independent integration, not a fork of any upstream project.

## Features
- Titlebar close, maximize/restore and minimize buttons.
- Double-click titlebar to toggle maximize/restore.
- Minimize windows to hidden `special:minimized`.
- Track multiple windows across numbered and named workspaces, preserving original workspace, monitor, app identity, floating state and geometry metadata.
- Restore latest, a selected window, or all minimized windows.
- Thumbnail switcher panel with mouse hover/click and keyboard navigation.
- JSON state output and stale-record cleanup.
- Noctalia bar widget that opens the thumbnail switcher and shows the minimized-window count.
- Noctalia launcher provider: type `/mw` and select a minimized window to restore it.

## Requirements
Hyprland 0.57.x, Bash, jq, GNU findutils, util-linux (`flock` recommended), and optional `grim` for pixel-accurate window thumbnails. Noctalia Shell v5.0.0-beta.5 or newer is required for the panel keyboard controls (plugin API 13). Hyprbars is optional and must be built for the exact running Hyprland revision.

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

Clone the repository and run the installer once. It configures the helper, Hyprland Lua bindings, and the Noctalia thumbnail-switcher plugin as one managed installation:

~~~bash
git clone https://github.com/DevastBit/minimizeWin.git
cd minimizeWin
./install.sh install
~~~

The installer requires Bash, Python 3, jq, a running Noctalia session, Hyprland 0.57.x, and an existing `~/.config/hypr/hyprland.lua`. It creates dedicated files rather than replacing the user's main configuration:

- `~/.config/hypr/minimizewin.lua` — managed keybindings.
- `~/.config/hypr/minimizewin-hyprbars.lua` — optional titlebar preset; it activates when a compatible Hyprbars plugin is loaded.
- `~/.local/share/noctalia/plugins/minimizewin/` — the local Noctalia widget, thumbnail panel, and launcher provider.
- A clearly marked import block in `hyprland.lua` — removed by the uninstaller.

Hyprbars is optional because Hyprland plugins are ABI-sensitive. Install a Hyprbars build matching the exact running Hyprland revision to get titlebar minimize/maximize/close buttons. The keyboard minimize/restore bindings work without Hyprbars. `grim` is optional: install it on Arch Linux with `sudo pacman -S grim` only if you want image thumbnails; without it, the switcher uses application-icon placeholders and all minimize/restore functions still work.

After installation, reload Hyprland:

~~~bash
hyprctl reload
~~~

### Keybindings

| Shortcut | Action |
| --- | --- |
| `Alt + Tab` | Noctalia native switcher for regular windows; its settings are not modified. |
| `Super + Alt + M` | Open the MinimizeWin thumbnail switcher. |
| `Alt + Shift + Tab` | Cycle backward. |
| `Super + M` | Minimize the active window. |
| `Super + Shift + M` | Restore the most recently minimized window. |
| `Super + Shift + Ctrl + M` | Restore all minimized windows. |

### Uninstall

Run the same installer from the cloned repository:

~~~bash
./install.sh uninstall
~~~

The uninstaller restores any Noctalia window-switcher settings saved by older minimizeWin releases, disables the plugin only if it was not already enabled before installation, removes its local plugin directory and managed configuration files, removes only its marked import block from `hyprland.lua`, and removes the installed helper. It first attempts to restore any windows still parked by MinimizeWin; if restoration fails, uninstall stops rather than leaving windows stranded. User-owned settings and unrelated lines in the main configuration are preserved.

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

The installer deploys and enables the local Noctalia plugin automatically. Add **Minimized Windows** from the bar's Add-widget picker. Clicking its icon opens the thumbnail switcher panel. When optional `grim` is available, the panel shows a snapshot captured directly from the window toplevel immediately before it is moved into `special:minimized`. It uses Hyprland’s `stableId` with `grim -T`, backed by the Wayland foreign-toplevel image-capture protocol; this captures the actual window even when another window overlaps it, instead of cropping screen coordinates. `grim` is not an installer or plugin dependency: without it (or when the compositor does not expose a stable toplevel ID), the panel shows the application-icon placeholder and all other features continue to work. Existing minimized records created before the thumbnail feature may show an application placeholder until restored and minimized again. In the launcher, type `/mw` to find minimized windows on the active workspace and restore one.

The panel supports mouse hover to select and click to restore. Keyboard controls: arrow keys move selection, `Enter` restores the selected window, `A` or `Ctrl+Enter` restores all, `Ctrl+R` refreshes, and `Esc` closes. The footer buttons provide the same actions. `Alt+Tab` remains Noctalia's built-in switcher for regular windows; this project no longer changes its settings or patches Noctalia core. No Noctalia rebuild is required.

## Uninstall

Run `./install.sh uninstall` from the cloned repository. The installer restores any saved legacy Noctalia switcher settings, restores windows still minimized by minimizeWin, disables the plugin only if it was not enabled before installation, and removes only files and the marked Hyprland import managed by this project. User-owned configuration and unrelated state are preserved.

## Validation
Live compositor testing requires a running Hyprland 0.57.x session with a matching hyprbars build. The repository cannot bundle a universal ABI-compatible Hyprbars binary. Minimize moves windows to a hidden special workspace; it does not suspend applications. When installed, `grim -T` captures the toplevel before it is hidden. The thumbnail is a static snapshot, not a live video stream. `grim` remains optional; no Noctalia core patch or rebuild is used. The Noctalia bar widget, keyboard panel and `/mw` launcher are independent ways to find and restore windows; the built-in Alt+Tab switcher is left untouched.

## Layout
- `src/minimizewin`: CLI and state management.
- `config/hyprbars.lua` / `config/hyprbars-light.lua`: dark and light titlebar presets.
- `noctalia/minimizewin`: Noctalia widget, thumbnail panel and launcher provider.
- `install.sh`: installer/uninstaller.
