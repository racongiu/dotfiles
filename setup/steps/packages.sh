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
# One entry that fails must not stop everything: only these two are needed
# by the steps that follow.
brew bundle --file="$DOTFILES/Brewfile" "$_upgrade" ||
  warn "some Brewfile entries failed, see above"
for _tool in stow mise; do
  has "$_tool" || die "$_tool is missing, cannot go on"
done

# zsh refuses to load completions from a directory that others can write to,
# and Homebrew creates this one group-writable.
chmod go-w "$HOMEBREW_PREFIX/share"
