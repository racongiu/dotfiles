# shellcheck shell=sh
# plugins: TPM, then the tmux plugins that tmux.conf lists. Without network,
# tmux still works: only a warning.

[ -f "$HOME/.config/tmux/tmux.conf" ] || return 0

_tpm=$HOME/.config/tmux/plugins/tpm
if [ ! -d "$_tpm/.git" ]; then
  if ! git clone --quiet --depth 1 https://github.com/tmux-plugins/tpm "$_tpm"; then
    warn "TPM not installed (network?)"
    return 0
  fi
fi

has tmux || return 0
"$_tpm/bin/install_plugins" || warn "tmux plugins not installed (network?)"
if [ "$COMMAND" = update ]; then
  "$_tpm/bin/update_plugins" all || warn "tmux plugins not updated (network?)"
fi
