#!/bin/sh
# git's pager: delta, in the flavour of the moment. Chosen at each call, so a
# shell already open follows the system when it switches.
set -u

# Without delta, git still shows its diffs.
command -v delta >/dev/null 2>&1 || exec less

case "$("${XDG_CONFIG_HOME:-$HOME/.config}/scripts/theme/detect.sh" 2>/dev/null)" in
  light) _flavour=catppuccin-latte ;;
  *) _flavour=catppuccin-mocha ;;
esac

exec delta --features="$_flavour" "$@"
