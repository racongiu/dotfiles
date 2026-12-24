# shellcheck shell=sh
# packages: install what the Brewfile lists. Only update upgrades.

case "$COMMAND" in
  update)
    # brew's auto-update is off in the shell config: refresh its list here.
    brew update
    _upgrade=--upgrade
    ;;
  *) _upgrade=--no-upgrade ;;
esac
brew bundle --file="$DOTFILES/Brewfile" "$_upgrade"

# zsh refuses to load completions from a directory that others can write to,
# and Homebrew creates this one group-writable.
chmod go-w "$HOMEBREW_PREFIX/share"
