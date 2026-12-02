#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/.local/bin/minimizewin"
case "${1:-install}" in
 install)
  for dependency in jq hyprctl; do command -v "$dependency" >/dev/null 2>&1 || { printf 'Missing dependency: %s\n' "$dependency" >&2; exit 1; }; done
  mkdir -p "$(dirname "$DEST")"
  install -m 0755 "$ROOT/src/minimizewin" "$DEST"
  printf 'Installed: %s\n' "$DEST"
  printf 'bind = SUPER SHIFT, M, exec, %s restore\n' "$DEST"
  printf 'bind = SUPER SHIFT CTRL, M, exec, %s restore-all\n' "$DEST"
  printf 'Dark titlebar preset: %s/config/hyprbars.lua\n' "$ROOT"
  printf 'Light titlebar preset: %s/config/hyprbars-light.lua\n' "$ROOT"
  ;;
 uninstall)
  rm -f "$DEST"
  printf 'Removed: %s\nState files retained in %s\n' "$DEST" "${XDG_STATE_HOME:-$HOME/.local/state}/minimizewin"
  ;;
 *) printf 'Usage: %s [install|uninstall]\n' "$0" >&2; exit 2 ;;
esac
