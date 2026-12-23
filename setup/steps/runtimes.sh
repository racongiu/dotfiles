# shellcheck shell=sh
# runtimes: install the tools of the mise config. Only update upgrades.

[ -e "$HOME/.config/mise/config.toml" ] || return 0

# From $HOME: inside the repo, mise would ask to trust its own config.
(
  CDPATH='' cd -- "$HOME" || exit
  mise install --yes
  [ "$COMMAND" != update ] || mise upgrade --yes
)
