#!/usr/bin/env python3
from pathlib import Path
import tomllib

root = Path(__file__).resolve().parents[1]
manifest = tomllib.loads((root / "noctalia/minimizewin/plugin.toml").read_text())
widget = (root / "noctalia/minimizewin/widget.luau").read_text()
launcher = (root / "noctalia/minimizewin/launcher.luau").read_text()

assert manifest["id"] == "devastbit/minimizewin"
assert manifest["name"] == "Minimized Windows"
assert manifest["version"] == "1.0.3"
assert manifest["plugin_api"] == 9
assert "jq" in manifest["dependencies"]
assert manifest["widget"][0]["entry"] == "widget.luau"
assert manifest["launcher_provider"][0]["entry"] == "launcher.luau"
assert manifest["launcher_provider"][0]["prefix"] == "mw"
assert manifest["launcher_provider"][0]["debounce_ms"] == 120

for source in (widget, launcher):
    assert "noctalia.runAsync({" not in source, "runAsync must receive a shell command string"
    assert "helperCommand(" in source, "helper commands must be shell-quoted"
    assert "noctalia.json.decode" in source

assert "onClick = function()" in widget
assert "restoreAddress(address)" in widget
assert "key = address" in widget
assert "id = address" in launcher
assert 'if not id:match("^0x[%x]+$") then return end' in launcher
print("Noctalia manifest and entry API checks passed.")
