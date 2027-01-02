# --- History ---
# zsh does not create this directory: without it, nothing is saved.
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
HISTSIZE=120000
SAVEHIST=100000

setopt SHARE_HISTORY
# Before the first write: turned on later, the file ends up in two formats.
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# --- Shell behaviour ---
setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT
# Off by default in zsh: a pasted line ending in `# comment` would pass the
# comment to the command as arguments.
setopt INTERACTIVE_COMMENTS

# --- vi mode ---
bindkey -v
# 10 ms after Escape.
KEYTIMEOUT=1

# --- Completion ---
# What Homebrew's packages ship, and zsh-completions. (N): skipped if absent.
typeset -U fpath
fpath=($HOMEBREW_PREFIX/share/{zsh-completions,zsh/site-functions}(N) $fpath)
autoload -Uz compinit
# Dump and cache under ~/.cache, not next to this file.
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
zstyle ':completion:*' use-cache on
zstyle ':completion::complete:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
# Case-insensitive.
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# --- fzf-tab ---
# After compinit, and before anything else that takes Tab.
if [[ -r $HOMEBREW_PREFIX/share/fzf-tab/fzf-tab.zsh ]]; then
  source $HOMEBREW_PREFIX/share/fzf-tab/fzf-tab.zsh
  # Required: fzf-tab replaces the menu zsh would open.
  zstyle ':completion:*' menu no
  # Previews: the directory for cd and z, the file for the rest.
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=auto $realpath 2>/dev/null'
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always --icons=auto $realpath 2>/dev/null'
  zstyle ':fzf-tab:complete:*:*' fzf-preview 'bat --color=always --style=numbers --line-range=:500 ${(Q)realpath} 2>/dev/null'
  zstyle ':fzf-tab:*' fzf-min-height 20
  zstyle ':fzf-tab:*' switch-group '<' '>'
  zstyle ':fzf-tab:*' fzf-bindings 'tab:down'
fi

# --- Tools and aliases, shared with bash ---
[[ -r ~/.config/shell/interactive.sh ]] && source ~/.config/shell/interactive.sh

# --- deja ---
# Suggestions while typing. Ctrl-E accepts, Ctrl-N cycles: Tab stays with
# fzf-tab. An empty key is a shortcut left unbound.
if (( $+commands[deja] )); then
  export DEJA_ACCEPT_KEY='^E'
  export DEJA_CYCLE_KEY='^N'
  export DEJA_CYCLE_FUZZY_KEY=
  export DEJA_CYCLE_FUZZY_BACK_KEY=
  export DEJA_TOGGLE_EMPTY_KEY=
  if [[ -r ~/.local/share/deja/init.zsh ]]; then
    source ~/.local/share/deja/init.zsh
  else
    eval "$(deja init zsh)"
  fi
fi

# --- Syntax highlighting ---
# Last: it wraps the widgets defined above.
if [[ -r $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
