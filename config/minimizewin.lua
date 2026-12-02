local helper = (os.getenv("HOME") or "") .. "/.local/bin/minimizewin"

-- Remove earlier definitions so the managed bindings are deterministic.
hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")
hl.unbind("SUPER + M")
hl.unbind("SUPER + SHIFT + M")
hl.unbind("SUPER + SHIFT + CTRL + M")

-- Native Noctalia switcher: held Alt cycles real window snapshots.
hl.bind("ALT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold"))
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher hold reverse"))

-- Minimize and restore actions.
hl.bind("SUPER + M", hl.dsp.exec_cmd(helper .. " minimize-active"))
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd(helper .. " restore"))
hl.bind("SUPER + SHIFT + CTRL + M", hl.dsp.exec_cmd(helper .. " restore-all"))

-- Optional titlebar controls; this preset safely returns when Hyprbars is absent.
pcall(require, (os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")) .. "/hypr/minimizewin-hyprbars")
