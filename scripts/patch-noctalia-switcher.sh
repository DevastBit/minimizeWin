#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH="$ROOT/patches/noctalia/0001-include-minimizewin-windows-in-switcher.patch"
SOURCE="${1:-}"

if [[ -z "$SOURCE" || ! -d "$SOURCE/.git" ]]; then
  printf 'Usage: %s /path/to/noctalia-source\n' "$0" >&2
  exit 2
fi
command -v git >/dev/null 2>&1 || { echo 'git is required' >&2; exit 127; }

if git -C "$SOURCE" apply --reverse --check "$PATCH" >/dev/null 2>&1; then
  echo 'Noctalia already contains the minimizeWin switcher patch.'
  exit 0
fi

git -C "$SOURCE" apply --check "$PATCH"
git -C "$SOURCE" apply "$PATCH"
echo 'Patched Noctalia: Alt+Tab now includes windows parked in special:minimized.'
echo 'Rebuild and install Noctalia from this source tree, then restart Noctalia.'
