#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin"
cat >"$TMP/bin/hyprctl" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$1" == "-j" && "$2" == "activewindow" ]]; then
  printf '%s\n' '{"address":"0xaaa","workspace":{"id":3,"name":"3"},"title":"Editor","class":"editor","stableId":"1001","monitor":0,"floating":false,"at":[10,20],"size":[800,600]}'
elif [[ "$1" == "-j" && "$2" == "monitors" ]]; then
  printf '%s\n' '[{"id":0,"name":"DP-1","x":0,"y":0}]'
elif [[ "$1" == "-j" && "$2" == "clients" ]]; then
  printf '%s\n' '[{"address":"0xaaa","workspace":{"id":3,"name":"3"},"title":"Editor","class":"editor","stableId":"1001","monitor":0,"floating":false,"at":[10,20],"size":[800,600]},{"address":"0xbbb","workspace":{"id":-1337,"name":"name:dev"},"title":"Browser","class":"browser","stableId":"1002","monitor":0,"floating":true,"at":[30,40],"size":[900,700]}]'
elif [[ "$1" == "reload" ]]; then
  printf '%s\n' 'ok'
elif [[ "$1" == "dispatch" ]]; then
  printf '%s\n' "$*" >>"$MOCK_HYPRCTL_LOG"
  printf 'ok\n'
else
  printf 'unexpected hyprctl args: %s\n' "$*" >&2
  exit 2
fi
MOCK
chmod +x "$TMP/bin/hyprctl"
cat >"$TMP/bin/grim" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
[[ "$1" == "-T" && "$3" == "-s" && "$4" == "0.25" ]] || exit 2
printf '%s\\n' "$*" >>"$MOCK_GRIM_LOG"
output="${@: -1}"
mkdir -p "$(dirname "$output")"
printf 'mock-thumbnail' >"$output"
MOCK
chmod +x "$TMP/bin/grim"
export PATH="$TMP/bin:$PATH"
export XDG_STATE_HOME="$TMP/state"
export MOCK_HYPRCTL_LOG="$TMP/dispatch.log"
export MOCK_GRIM_LOG="$TMP/grim.log"
export HOME="$TMP/home"
export XDG_DATA_HOME="$TMP/data"
export XDG_CONFIG_HOME="$TMP/config"
mkdir -p "$XDG_CONFIG_HOME/hypr"
printf '%s\n' '-- test Hyprland config' > "$XDG_CONFIG_HOME/hypr/hyprland.lua"
cat > "$TMP/bin/noctalia" <<'MOCK'
#!/usr/bin/env bash
case "$*" in
  "msg status"|"msg config-reload"|"msg config-set "*|"msg plugins enable devastbit/minimizewin"|"msg plugins disable devastbit/minimizewin") exit 0 ;;
  "msg config-get plugins.enabled") printf '[]\n' ;;
  "msg config-get shell.window_switcher.style") printf 'carousel\n' ;;
  "msg config-get shell.window_switcher.mru") printf 'false\n' ;;
  "msg config-get shell.window_switcher.show_caption") printf 'true\n' ;;
  "msg config-get shell.window_switcher.show_count") printf 'true\n' ;;
  "msg config-get shell.window_switcher.show_app_icon") printf 'true\n' ;;
  "msg config-get shell.window_switcher.show_all_outputs") printf 'true\n' ;;
  "msg config-get shell.window_switcher.current_workspace_only") printf 'false\n' ;;
  *) printf 'unexpected noctalia args: %s\n' "$*" >&2; exit 2 ;;
esac
MOCK
chmod +x "$TMP/bin/noctalia"
"$ROOT/src/minimizewin" minimize-active
"$ROOT/src/minimizewin" minimize 0xbbb
if "$ROOT/src/minimizewin" minimize "../../bad"; then
  printf 'Invalid address was accepted by minimize.\n' >&2
  exit 1
fi
if "$ROOT/src/minimizewin" restore "not-an-address"; then
  printf 'Invalid address was accepted by restore.\n' >&2
  exit 1
fi
"$ROOT/src/minimizewin" list --json | jq -e 'length == 2 and any(.[]; .address == "0xaaa" and .workspace_id == 3 and .title == "Editor" and (.thumbnail | endswith("/aaa.png"))) and any(.[]; .address == "0xbbb" and .workspace_id == -1337 and .workspace_name == "name:dev")' >/dev/null
test -f "$XDG_STATE_HOME/minimizewin/thumbnails/aaa.png"
grep -q -- '-T 1001 -s 0.25' "$MOCK_GRIM_LOG"
"$ROOT/src/minimizewin" restore 0xaaa
"$ROOT/src/minimizewin" restore-all
test ! -e "$XDG_STATE_HOME/minimizewin/thumbnails/aaa.png"
test ! -e "$XDG_STATE_HOME/minimizewin/thumbnails/bbb.png"

# Thumbnail capture is optional; minimization and restoration still work without grim.
mv "$TMP/bin/grim" "$TMP/bin/grim.disabled"
"$ROOT/src/minimizewin" minimize-active
"$ROOT/src/minimizewin" list --json | jq -e 'any(.[]; .address == "0xaaa" and (.thumbnail == ""))' >/dev/null
"$ROOT/src/minimizewin" restore 0xaaa
mv "$TMP/bin/grim.disabled" "$TMP/bin/grim"
grep -q 'workspace = "special:minimized"' "$MOCK_HYPRCTL_LOG"
grep -q 'workspace = "3"' "$MOCK_HYPRCTL_LOG"
grep -q 'workspace = "-1337"' "$MOCK_HYPRCTL_LOG"
test "$("$ROOT/src/minimizewin" list --json | jq -r 'length')" = "0"

"${ROOT}/install.sh" install
test -x "$HOME/.local/bin/minimizewin"
test -f "$XDG_CONFIG_HOME/hypr/minimizewin.lua"
test -f "$XDG_DATA_HOME/noctalia/plugins/minimizewin/plugin.toml"
test -f "$XDG_DATA_HOME/noctalia/plugins/minimizewin/panel.luau"
grep -q "minimizeWin managed import" "$XDG_CONFIG_HOME/hypr/hyprland.lua"
"$ROOT/install.sh" install
"$ROOT/install.sh" uninstall
test ! -e "$HOME/.local/bin/minimizewin"
test ! -e "$XDG_CONFIG_HOME/hypr/minimizewin.lua"
test ! -e "$XDG_CONFIG_HOME/hypr/minimizewin-hyprbars.lua"
test ! -e "$XDG_CONFIG_HOME/noctalia/minimizewin.toml"
test ! -e "$XDG_DATA_HOME/noctalia/plugins/minimizewin"
! grep -q "minimizeWin managed import" "$XDG_CONFIG_HOME/hypr/hyprland.lua"
grep -q -- "-- test Hyprland config" "$XDG_CONFIG_HOME/hypr/hyprland.lua"
printf 'minimizeWin helper and installer tests passed.\n'
