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
  printf '%s\n' '{"address":"0xaaa","workspace":{"id":3,"name":"3"},"title":"Editor","class":"editor","monitor":"DP-1","floating":false,"at":[10,20],"size":[800,600]}'
elif [[ "$1" == "-j" && "$2" == "clients" ]]; then
  printf '%s\n' '[{"address":"0xaaa","workspace":{"id":3,"name":"3"},"title":"Editor","class":"editor","monitor":"DP-1","floating":false,"at":[10,20],"size":[800,600]},{"address":"0xbbb","workspace":{"id":-1337,"name":"name:dev"},"title":"Browser","class":"browser","monitor":"DP-1","floating":true,"at":[30,40],"size":[900,700]}]'
elif [[ "$1" == "dispatch" ]]; then
  printf '%s\n' "$*" >>"$MOCK_HYPRCTL_LOG"
  printf 'ok\n'
else
  printf 'unexpected hyprctl args: %s\n' "$*" >&2
  exit 2
fi
MOCK
chmod +x "$TMP/bin/hyprctl"
export PATH="$TMP/bin:$PATH"
export XDG_STATE_HOME="$TMP/state"
export MOCK_HYPRCTL_LOG="$TMP/dispatch.log"
export HOME="$TMP/home"
export XDG_DATA_HOME="$TMP/data"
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
"$ROOT/src/minimizewin" list --json | jq -e 'length == 2 and any(.[]; .address == "0xaaa" and .workspace_id == 3 and .title == "Editor") and any(.[]; .address == "0xbbb" and .workspace_id == -1337 and .workspace_name == "name:dev")' >/dev/null
"$ROOT/src/minimizewin" restore 0xaaa
"$ROOT/src/minimizewin" restore-all
grep -q 'movetoworkspacesilent special:minimized,address:0xaaa' "$MOCK_HYPRCTL_LOG"
grep -q 'movetoworkspace 3,address:0xaaa' "$MOCK_HYPRCTL_LOG"
grep -q 'movetoworkspace -1337,address:0xbbb' "$MOCK_HYPRCTL_LOG"
test "$("$ROOT/src/minimizewin" list --json | jq -r 'length')" = "0"

"$ROOT/install.sh" install
test -x "$HOME/.local/bin/minimizewin"
"$ROOT/install.sh" install-noctalia
test -f "$XDG_DATA_HOME/noctalia/plugins/minimizewin/plugin.toml"
"$ROOT/install.sh" uninstall-noctalia
test ! -e "$XDG_DATA_HOME/noctalia/plugins/minimizewin"
"$ROOT/install.sh" uninstall
test ! -e "$HOME/.local/bin/minimizewin"

printf 'minimizeWin helper and installer tests passed.\n'
