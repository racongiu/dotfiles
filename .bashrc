# shellcheck shell=bash
# Interactive shells only.
case $- in *i*) ;; *) return ;; esac

# --- History ---
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/bash/history"
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T '
shopt -s histappend
# Saved after every command, like zsh's SHARE_HISTORY. Added once only.
case "${PROMPT_COMMAND:-}" in
  *"history -a"*) ;;
  *) PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac

# --- vi mode ---
set -o vi

# --- Completion ---
# bash-completion, with what Homebrew's packages ship.
# shellcheck source=/dev/null
[[ -r "${HOMEBREW_PREFIX:-}/etc/profile.d/bash_completion.sh" ]] &&
  source "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh"

# --- Tools and aliases, shared with zsh ---
# shellcheck source=/dev/null
[[ -r ~/.config/shell/interactive.sh ]] && source ~/.config/shell/interactive.sh
