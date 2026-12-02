#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/.local/bin/minimizewin"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
PLUGIN_DEST="$DATA_HOME/noctalia/plugins/minimizewin"

case "${1:-install}" in
 install)
  for dependency in jq hyprctl; do command -v "$dependency" >/dev/null 2>&1 || { printf 'Missing dependency: %s\n' "$dependency" >&2; exit 1; }; done
  mkdir -p "$(dirname "$DEST")"
  install -m 0755 "$ROOT/src/minimizewin" "$DEST"
  printf 'Installed helper: %s\n' "$DEST"
  printf 'Lua keybind helper path: %s\n' "$DEST"
  printf 'Add hl.dsp.exec_cmd(...) keybindings from README.md at the end of hyprland.lua.\n'
  printf 'Dark titlebar preset: %s/config/hyprbars.lua\n' "$ROOT"
  printf 'Light titlebar preset: %s/config/hyprbars-light.lua\n' "$ROOT"
  printf 'Optional Noctalia install: %s install-noctalia\n' "$0"
  ;;
 install-noctalia)
  [[ -x "$DEST" ]] || { printf 'Install the helper first with: %s install\n' "$0" >&2; exit 1; }
  mkdir -p "$PLUGIN_DEST"
  cp -a "$ROOT/noctalia/minimizewin/." "$PLUGIN_DEST/"
  printf 'Installed Noctalia plugin: %s\n' "$PLUGIN_DEST"
  printf 'Enable it with: noctalia msg plugins enable devastbit/minimizewin\n'
  ;;
 uninstall-noctalia)
  rm -rf -- "$PLUGIN_DEST"
  printf 'Removed Noctalia plugin: %s\n' "$PLUGIN_DEST"
  ;;
 uninstall)
  rm -f "$DEST"
  printf 'Removed helper: %s\nState files retained in %s\n' "$DEST" "${XDG_STATE_HOME:-$HOME/.local/state}/minimizewin"
  printf 'Remove the Noctalia plugin separately with: %s uninstall-noctalia\n' "$0"
  ;;
 *)
  printf 'Usage: %s [install|install-noctalia|uninstall-noctalia|uninstall]\n' "$0" >&2
  exit 2
  ;;
esac
