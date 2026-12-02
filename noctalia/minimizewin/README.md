# Minimized Windows — Noctalia plugin

Adds a Noctalia bar widget and launcher provider for the minimizeWin Hyprland helper.

## Requirements

- Noctalia Shell v5+ (plugin API 9 or newer).
- Hyprland 0.57.x with Lua configuration.
- Bash, jq, and Python 3.
- Hyprbars is optional; it is needed only for titlebar buttons.

## Install

Use the repository installer from the project root. It installs the helper, managed Hyprland bindings, Noctalia thumbnail-switcher settings, and this plugin:

~~~bash
./install.sh install
~~~

To remove the complete integration and restore the previous Noctalia preferences:

~~~bash
./install.sh uninstall
~~~

After installation, add **Minimized Windows** to a Noctalia bar using the Add Widget picker.
## Use

- Each minimized window appears as an individual compact title button in the bar.
- Click a window button to restore that exact window.
- Use the refresh button to update the list.
- Open the Noctalia launcher and type `/mw`.
- Select a result to restore that exact window to its original workspace.

The plugin invokes the helper through Noctalia's shell subprocess API. The root installer owns its local plugin directory and removes it during uninstall.


## Window switching

For the Windows-style real-thumbnail Alt+Tab interface, use Noctalia's built-in window switcher rather than the plugin's text launcher provider. Configure its style as compact and bind Alt+Tab to:

~~~lua
hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")
hl.bind("ALT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold"))
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold reverse"))
~~~

Hold Alt and tap Tab to cycle; release Alt to activate. The /mw provider remains available as a separate way to locate and restore one of MinimizeWin's parked windows. Since those windows live in `special:minimized`, an unmodified Noctalia native switcher does not list them. To include them in native Alt+Tab while retaining active-workspace filtering, apply the Noctalia core patch and rebuild Noctalia as documented in the main repository README. Until then, use the widget or `/mw` launcher provider to restore them.
