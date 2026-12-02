#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
HYPR_DIR="$CONFIG_HOME/hypr"
HYPR_MAIN="$HYPR_DIR/hyprland.lua"
HYPR_MODULE="$HYPR_DIR/minimizewin"
HYPR_MODULE_FILE="$HYPR_DIR/minimizewin.lua"
HYPRBARS_MODULE="$HYPR_DIR/minimizewin-hyprbars.lua"
PLUGIN_DIR="$DATA_HOME/noctalia/plugins/minimizewin"
NOCTALIA_CONFIG_ROOT="${NOCTALIA_CONFIG_HOME:-$CONFIG_HOME}"
NOCTALIA_DIR="$NOCTALIA_CONFIG_ROOT/noctalia"
NOCTALIA_CONFIG="$NOCTALIA_DIR/minimizewin.toml"
INSTALL_STATE="$STATE_HOME/minimizewin/installer"
BACKUP_DIR="$INSTALL_STATE/backups"
HELPER="$HOME/.local/bin/minimizewin"
BEGIN_MARKER="-- >>> minimizeWin managed import >>>"
END_MARKER="-- <<< minimizeWin managed import <<<"

die() { printf 'minimizeWin: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "Missing dependency: $1"; }
atomic_copy() { local src="$1" dst="$2" tmp; mkdir -p "$(dirname "$dst")"; tmp="$(mktemp "${dst}.tmp.XXXXXX")"; command install -m "${3:-0644}" "$src" "$tmp"; mv -f "$tmp" "$dst"; }

backup_managed_paths() {
  local name path
  mkdir -p "$BACKUP_DIR"
  for name in helper hypr_module hyprbars_module noctalia_config plugin_dir; do
    case "$name" in
      helper) path="$HELPER" ;;
      hypr_module) path="$HYPR_MODULE_FILE" ;;
      hyprbars_module) path="$HYPRBARS_MODULE" ;;
      noctalia_config) path="$NOCTALIA_CONFIG" ;;
      plugin_dir) path="$PLUGIN_DIR" ;;
    esac
    if [[ -e "$path" || -L "$path" ]]; then
      [[ ! -e "$BACKUP_DIR/$name" && ! -L "$BACKUP_DIR/$name" ]] || die "Backup already exists for $path; refusing to overwrite it."
      mkdir -p "$(dirname "$BACKUP_DIR/$name")"
      mv -- "$path" "$BACKUP_DIR/$name"
    fi
  done
}

restore_managed_backups() {
  local name path
  [[ -d "$BACKUP_DIR" ]] || return 0
  for name in helper hypr_module hyprbars_module noctalia_config plugin_dir; do
    [[ -e "$BACKUP_DIR/$name" || -L "$BACKUP_DIR/$name" ]] || continue
    case "$name" in
      helper) path="$HELPER" ;;
      hypr_module) path="$HYPR_MODULE_FILE" ;;
      hyprbars_module) path="$HYPRBARS_MODULE" ;;
      noctalia_config) path="$NOCTALIA_CONFIG" ;;
      plugin_dir) path="$PLUGIN_DIR" ;;
    esac
    mkdir -p "$(dirname "$path")"
    [[ ! -e "$path" && ! -L "$path" ]] || rm -rf -- "$path"
    mv -- "$BACKUP_DIR/$name" "$path"
  done
}

save_noctalia_settings() {
  local key value
  for key in style mru show_caption show_count show_app_icon show_all_outputs current_workspace_only; do
    [[ -f "$INSTALL_STATE/original.$key" ]] && continue
    value="$(noctalia msg config-get "shell.window_switcher.$key")" || die "Could not read Noctalia setting: $key"
    printf '%s' "$value" > "$INSTALL_STATE/original.$key"
  done
}

apply_noctalia_settings() {
  noctalia msg config-set shell.window_switcher.style "'compact'" >/dev/null
  noctalia msg config-set shell.window_switcher.mru true >/dev/null
  noctalia msg config-set shell.window_switcher.show_caption true >/dev/null
  noctalia msg config-set shell.window_switcher.show_count true >/dev/null
  noctalia msg config-set shell.window_switcher.show_app_icon true >/dev/null
  noctalia msg config-set shell.window_switcher.show_all_outputs false >/dev/null
  noctalia msg config-set shell.window_switcher.current_workspace_only true >/dev/null
}

restore_noctalia_settings() {
  local key value
  [[ -d "$INSTALL_STATE" ]] || return 0
  for key in style mru show_caption show_count show_app_icon show_all_outputs current_workspace_only; do
    [[ -f "$INSTALL_STATE/original.$key" ]] || continue
    value="$(cat "$INSTALL_STATE/original.$key")"
    if [[ "$key" == "style" ]]; then
      noctalia msg config-set "shell.window_switcher.$key" "'$value'" >/dev/null
    else
      [[ "$value" == "true" || "$value" == "false" ]] || die "Refusing to restore invalid saved Noctalia value for $key"
      noctalia msg config-set "shell.window_switcher.$key" "$value" >/dev/null
    fi
  done
}

install_hypr_import() {
  [[ -f "$HYPR_MAIN" ]] || die "Hyprland Lua config not found: $HYPR_MAIN"
  python - "$HYPR_MAIN" "$HYPR_MODULE" "$BEGIN_MARKER" "$END_MARKER" <<'PY'
import os, pathlib, sys, tempfile
main, module, begin, end = sys.argv[1:]
path = pathlib.Path(main)
text = path.read_text()
lines = text.splitlines()
if begin in lines or end in lines:
    if lines.count(begin) != 1 or lines.count(end) != 1 or lines.index(begin) >= lines.index(end):
        raise SystemExit('Malformed existing minimizeWin import markers; refusing to edit Hyprland config.')
    a, b = lines.index(begin), lines.index(end)
    del lines[a:b+1]
if f'require("{module}")' in lines:
    raise SystemExit('An unmanaged minimizeWin require already exists; refusing to duplicate it.')
block = [begin, f'require("{module}")', end]
if lines and lines[-1].strip(): lines.append('')
lines.extend(block)
new = '\n'.join(lines) + '\n'
fd, tmp = tempfile.mkstemp(prefix=path.name+'.', dir=str(path.parent))
with os.fdopen(fd, 'w') as f: f.write(new)
os.chmod(tmp, path.stat().st_mode)
os.replace(tmp, path)
PY
}

remove_hypr_import() {
  [[ -f "$HYPR_MAIN" ]] || return 0
  python - "$HYPR_MAIN" "$BEGIN_MARKER" "$END_MARKER" <<'PY'
import os, pathlib, sys, tempfile
path = pathlib.Path(sys.argv[1]); begin, end = sys.argv[2:]
lines = path.read_text().splitlines()
if begin not in lines and end not in lines: raise SystemExit(0)
if lines.count(begin) != 1 or lines.count(end) != 1 or lines.index(begin) >= lines.index(end):
    raise SystemExit('Malformed minimizeWin markers; left Hyprland config untouched.')
a, b = lines.index(begin), lines.index(end)
del lines[a:b+1]
while a < len(lines) and not lines[a].strip(): del lines[a]
new = '\n'.join(lines) + ('\n' if lines else '')
fd, tmp = tempfile.mkstemp(prefix=path.name+'.', dir=str(path.parent))
with os.fdopen(fd, 'w') as f: f.write(new)
os.chmod(tmp, path.stat().st_mode)
os.replace(tmp, path)
PY
}


INSTALL_ROLLBACK=0
rollback_on_exit() {
  local status=$?
  if [[ "$INSTALL_ROLLBACK" == "1" && "$status" -ne 0 ]]; then
    trap - EXIT
    printf 'minimizeWin: installation failed (exit %s); reverting managed changes.\n' "$status" >&2
    if [[ ! -f "$INSTALL_STATE/plugin-was-enabled" ]]; then
      noctalia msg plugins disable devastbit/minimizewin >/dev/null 2>&1 || true
    fi
    remove_hypr_import >/dev/null 2>&1 || true
    rm -f -- "$HYPR_MODULE_FILE" "$HYPRBARS_MODULE" "$NOCTALIA_CONFIG" "$HELPER"
    restore_managed_backups
    rm -rf -- "$PLUGIN_DIR"
    noctalia msg config-reload >/dev/null 2>&1 || true
    restore_noctalia_settings >/dev/null 2>&1 || true
    rm -rf -- "$INSTALL_STATE"
    rmdir --ignore-fail-on-non-empty "$STATE_HOME/minimizewin" 2>/dev/null || true
    hyprctl reload >/dev/null 2>&1 || true
    exit "$status"
  fi
}
trap rollback_on_exit EXIT

install() {
  local existing=0
  need bash; need jq; need hyprctl; need python; need noctalia
  noctalia msg status >/dev/null 2>&1 || die "Noctalia is not running or its IPC is unavailable."
  [[ -f "$ROOT/src/minimizewin" ]] || die 'Run this installer from the cloned repository.'
  [[ -f "$HYPR_MAIN" ]] || die "Expected Hyprland Lua config at $HYPR_MAIN"
  if [[ -f "$INSTALL_STATE/status" ]]; then
    existing=1
    [[ -f "$HYPR_MODULE_FILE" && -f "$NOCTALIA_CONFIG" && -f "$HYPRBARS_MODULE" && -d "$PLUGIN_DIR" ]] || die 'Existing installation is incomplete; run uninstall before reinstalling.'
  else
    [[ ! -e "$HYPR_MODULE_FILE" ]] || die "$HYPR_MODULE_FILE already exists; move it aside before installing."
    [[ ! -e "$NOCTALIA_CONFIG" ]] || die "$NOCTALIA_CONFIG already exists; move it aside before installing."
    [[ ! -e "$PLUGIN_DIR" ]] || die "$PLUGIN_DIR already exists; move it aside before installing."
    [[ ! -e "$HELPER" ]] || die "$HELPER already exists without an installation marker; move it aside first."
  fi
  if (( existing == 0 )); then INSTALL_ROLLBACK=1; fi
  mkdir -p "$INSTALL_STATE" "$HOME/.local/bin" "$HYPR_DIR" "$NOCTALIA_DIR"
  if (( existing == 0 )); then backup_managed_paths; fi
  save_noctalia_settings
  atomic_copy "$ROOT/src/minimizewin" "$HELPER" 0755
  atomic_copy "$ROOT/config/minimizewin.lua" "$HYPR_MODULE_FILE" 0644
  atomic_copy "$ROOT/config/hyprbars.lua" "$HYPRBARS_MODULE" 0644
  atomic_copy "$ROOT/config/minimizewin.toml" "$NOCTALIA_CONFIG" 0644
  rm -rf -- "$PLUGIN_DIR"
  mkdir -p "$PLUGIN_DIR"
  cp -a "$ROOT/noctalia/minimizewin/." "$PLUGIN_DIR/"
  install_hypr_import
  printf '%s\n' 'installed' > "$INSTALL_STATE/status"
  noctalia msg config-reload >/dev/null
  apply_noctalia_settings
  if noctalia msg config-get plugins.enabled | jq -e 'index("devastbit/minimizewin") != null' >/dev/null 2>&1; then
    printf '%s\n' 'yes' > "$INSTALL_STATE/plugin-was-enabled"
  fi
  noctalia msg plugins enable devastbit/minimizewin >/dev/null
  printf '%s\n' 'yes' > "$INSTALL_STATE/plugin-enabled"
  hyprctl reload >/dev/null || die "Hyprland could not reload the managed Lua configuration."
  INSTALL_ROLLBACK=0
  printf '%s\n' 'Noctalia plugin enabled from the local data directory.'
  if command -v hyprpm >/dev/null 2>&1; then
    printf '%s\n' 'Hyprbars titlebar preset installed; enable the matching Hyprbars plugin to show window buttons.'
  else
    printf '%s\n' 'Titlebar buttons need Hyprbars. On Arch Linux install its manager with: sudo pacman -S hyprpm'
    printf '%s\n' 'Then follow the version-pinned Hyprbars commands in README.md.'
  fi
  printf '\n%s\n' 'minimizeWin installed.' 'Reload Hyprland with: hyprctl reload' 'Alt+Tab: thumbnail switcher' 'Super+M: minimize active window' 'Super+Shift+M: restore latest' 'Super+Shift+Ctrl+M: restore all'
}

uninstall() {
  need jq; need hyprctl; need noctalia; need python
  [[ -f "$INSTALL_STATE/status" ]] || die "No minimizeWin installation marker found; refusing to remove unowned files."
  noctalia msg status >/dev/null 2>&1 || die "Noctalia is not running; start it before uninstalling so previous settings can be restored."
  hyprctl -j clients >/dev/null 2>&1 || die "Hyprland is not running; start the compositor before uninstalling."
  if [[ -x "$HELPER" ]]; then
    if "$HELPER" list --json 2>/dev/null | jq -e 'length > 0' >/dev/null; then
      "$HELPER" restore-all || die 'Could not restore every minimized window; aborting uninstall to avoid stranding windows.'
    fi
  fi
  if command -v noctalia >/dev/null 2>&1; then
    if [[ -f "$INSTALL_STATE/plugin-enabled" && ! -f "$INSTALL_STATE/plugin-was-enabled" ]]; then noctalia msg plugins disable devastbit/minimizewin >/dev/null 2>&1 || true; fi
  fi
  remove_hypr_import
  rm -f -- "$HYPR_MODULE_FILE" "$HYPRBARS_MODULE" "$NOCTALIA_CONFIG" "$HELPER"
  restore_managed_backups
  rm -rf -- "$PLUGIN_DIR"
  if command -v noctalia >/dev/null 2>&1; then
    noctalia msg config-reload >/dev/null 2>&1 || true
    restore_noctalia_settings
  fi
  rm -rf -- "$INSTALL_STATE"
  rm -f -- "$STATE_HOME/minimizewin/.lock"
  rmdir --ignore-fail-on-non-empty "$STATE_HOME/minimizewin" 2>/dev/null || true
  printf '%s\n' 'minimizeWin configuration and installed files removed. User-owned configuration files were left intact.'
  hyprctl reload >/dev/null 2>&1 || true
  printf '%s\n' 'Hyprland configuration reloaded.'
}

case "${1:-install}" in
  install) install ;;
  uninstall|remove) uninstall ;;
  *) printf 'Usage: %s [install|uninstall]\n' "$0" >&2; exit 2 ;;
esac
