# shellcheck shell=sh
# Interactive shells, zsh and bash: tools and aliases. A missing tool must
# never break the shell.

if [ -n "${ZSH_VERSION:-}" ]; then _shell=zsh; else _shell=bash; fi

# --- mise ---
# Follows the directory you are in: tool versions and project variables.
command -v mise >/dev/null 2>&1 && eval "$(mise activate "$_shell")"

unset _shell

# --- Files ---
if command -v eza >/dev/null 2>&1; then
  # --icons=auto: a bare --icons takes the next argument as its value.
  alias ls='eza --icons=auto'
  alias ll='eza -lh --icons=auto --git'
  alias la='eza -lah --icons=auto --git'
  alias lt='eza --tree --level=2 --long --icons=auto --git'
else
  alias ll='ls -lh'
  alias la='ls -lah'
fi
command -v bat >/dev/null 2>&1 && alias cat='bat'
alias diff='diff --color=auto'
alias df='df -h'

# --- Shortcuts ---
alias v='nvim'
alias c='clear'
alias path='printf "%s\n" "$PATH" | tr ":" "\n"'

# --- Git ---
alias gad='git add'
alias gad.='git add .'
alias gst='git status'
alias gc='git commit -m'
alias gca='git commit -am'
alias gpu='git pull origin'
alias gp='git push'
alias gd='git diff'
alias gds='git diff --staged'
alias gck='git checkout'
alias gbd='git branch --delete'
alias gbD='git branch -D'
alias gl='git log --graph --oneline'
alias gconf='git config --list --show-origin --show-scope'

# ghc / glc <repo>: clone into $GHREPOS / $GLREPOS, and cd there.
ghc() { git clone -- "git@github.com:${GITUSER}/$1.git" "${GHREPOS}/$1" && cd -- "${GHREPOS}/$1" || return 1; }
glc() { git clone -- "git@gitlab.com:${GLUSER}/$1.git" "${GLREPOS}/$1" && cd -- "${GLREPOS}/$1" || return 1; }
