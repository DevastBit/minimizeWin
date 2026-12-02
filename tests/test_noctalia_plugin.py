#!/usr/bin/env python3
from pathlib import Path
import tomllib

root = Path(__file__).resolve().parents[1]
manifest = tomllib.loads((root / "noctalia/minimizewin/plugin.toml").read_text())
widget = (root / "noctalia/minimizewin/widget.luau").read_text()
launcher = (root / "noctalia/minimizewin/launcher.luau").read_text()
panel = (root / "noctalia/minimizewin/panel.luau").read_text()

assert manifest["id"] == "devastbit/minimizewin"
assert manifest["name"] == "Minimized Windows"
assert manifest["version"] == "1.2.2"
assert manifest["plugin_api"] == 13
assert "jq" in manifest["dependencies"]
assert "grim" not in manifest["dependencies"]
assert manifest["widget"][0]["entry"] == "widget.luau"
assert manifest["launcher_provider"][0]["entry"] == "launcher.luau"
assert manifest["panel"][0]["id"] == "switcher"
assert manifest["panel"][0]["entry"] == "panel.luau"
assert manifest["panel"][0]["keyboard_focus"] == "exclusive"
assert set(manifest["panel"][0]["capture_keys"]) >= {"left", "right", "up", "down", "Return", "ctrl+Return", "r", "a", "ctrl+r"}
assert manifest["launcher_provider"][0]["prefix"] == "mw"
assert manifest["launcher_provider"][0]["debounce_ms"] == 120

for source in (widget, launcher, panel):
    assert "noctalia.runAsync({" not in source, "runAsync must receive a shell command string"
    assert "helperCommand(" in source, "helper commands must be shell-quoted"
    assert "noctalia.json.decode" in source

assert 'noctalia.runAsync("noctalia msg panel-open devastbit/minimizewin:switcher"' in widget
assert "noctalia.togglePanel(" not in widget, "togglePanel requires a newer plugin API"
assert "noctalia msg panel-open devastbit/minimizewin:switcher" in (root / "config/minimizewin.lua").read_text()
assert "ui.image" in panel
assert "function onKey(chord, pressed)" in panel
assert "restoreAll()" in panel
assert "key = address" in panel
assert "id = address" in launcher
assert 'if not id:match("^0x[%x]+$") then return end' in launcher
print("Noctalia manifest and entry API checks passed.")
