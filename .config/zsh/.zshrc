# --- History ---
# zsh does not create this directory: without it, nothing is saved.
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt SHARE_HISTORY
# Before the first write: turned on later, the file ends up in two formats.
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# --- Tools and aliases, shared with bash ---
[[ -r ~/.config/shell/interactive.sh ]] && source ~/.config/shell/interactive.sh
