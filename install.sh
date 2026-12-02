#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/.local/bin/minimizewin"

if ! command -v jq >/dev/null 2>&1; then
    printf 'Missing dependency: jq\n' >&2
    exit 1
fi
if ! command -v hyprctl >/dev/null 2>&1; then
    printf 'Warning: hyprctl was not found. Install this helper from a Hyprland session.\n' >&2
fi

mkdir -p "$(dirname "$DEST")"
install -m 0755 "$ROOT/src/minimizewin" "$DEST"
printf 'Installed: %s\n' "$DEST"
printf '\nAdd this bind to your Hyprland config to restore the latest minimized window:\n'
printf 'bind = SUPER SHIFT, M, exec, %s restore\n' "$DEST"
printf '\nLoad config/hyprbars.lua after the official hyprbars plugin is available.\n'
