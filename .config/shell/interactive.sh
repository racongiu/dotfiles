# shellcheck shell=sh
# Interactive shells, zsh and bash: tools and aliases. A missing tool must
# never break the shell.

if [ -n "${ZSH_VERSION:-}" ]; then _shell=zsh; else _shell=bash; fi

# --- mise ---
# Follows the directory you are in: tool versions and project variables.
command -v mise >/dev/null 2>&1 && eval "$(mise activate "$_shell")"

# --- gpg ---
# The terminal gpg asks its passphrase on. Without one, tty prints an error.
if command -v gpg >/dev/null 2>&1 && [ -t 0 ]; then
  GPG_TTY=$(tty)
  export GPG_TTY
fi

# --- zoxide ---
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init "$_shell")"

# --- fzf ---
if command -v fzf >/dev/null 2>&1; then
  # Hidden files included, .git left out.
  if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git --strip-cwd-prefix'
  else
    export FZF_DEFAULT_COMMAND="find . -path '*/.git' -prune -o -type f -print"
  fi
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

  export FZF_DEFAULT_OPTS='
--height=60%
--layout=reverse
--border=rounded
--prompt=" "
--pointer=" "
--preview-window=right:65%:wrap:border-left'

  # The quotes are for fzf, which parses this string itself.
  # shellcheck disable=SC2089,SC2090
  if command -v bat >/dev/null 2>&1; then
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=plain,numbers --line-range=:500 {}'"
  else
    export FZF_CTRL_T_OPTS="--preview 'head -n 500 -- {}'"
  fi

  # Ctrl-R, Ctrl-T and Alt-C. Silent with an fzf too old to know the option.
  eval "$(fzf --"$_shell" 2>/dev/null)"
fi

# --- starship ---
command -v starship >/dev/null 2>&1 && eval "$(starship init "$_shell")"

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

# --- Find with fzf ---
# fcd goes to a directory, fv opens a file in nvim, f copies a file's path.
# Leaving the list without choosing does nothing.
if command -v fzf >/dev/null 2>&1; then
  fcd() {
    if command -v fd >/dev/null 2>&1; then
      set -- "$(fd --type d --hidden --exclude .git --strip-cwd-prefix | fzf)"
    else
      set -- "$(find . -path '*/.git' -prune -o -type d -print | fzf)"
    fi
    [ -z "$1" ] || cd "$1" || return
  }
  fv() {
    set -- "$(fzf)"
    [ -z "$1" ] || nvim "$1"
  }
  f() {
    set -- "$(fzf)"
    [ -z "$1" ] || printf '%s' "$1" | pbcopy
  }
fi

# --- C ---
# On macOS plain gcc is Apple's clang, and Homebrew's is gcc-<version>. Found
# by name, highest version first, so the alias follows what brew installs.
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
  _gcc=$(find "$HOMEBREW_PREFIX/bin" -name 'gcc-[0-9]*' 2>/dev/null |
    sed 's|.*/||' | sort -t- -k2 -n | tail -1)
  # shellcheck disable=SC2139 # expanded now on purpose: the name just found
  [ -z "$_gcc" ] || alias gcc="$_gcc"
  unset _gcc
fi
# Same story for make: Homebrew's is gmake, plain make is Apple's old one.
command -v gmake >/dev/null 2>&1 && alias make='gmake'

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

# --- Kubernetes ---
alias k='kubectl'
alias kc='kubectx'
alias kns='kubens'
alias kl='kubectl logs --follow'
alias ke='kubectl exec --stdin --tty'

# --- Docker ---
alias dps='docker ps'
alias dco='docker compose'

# --- Network ---
# Open ports of a machine, with what runs behind each one and its version.
# The result also goes to a file named nmap, in the current directory.
alias scan='nmap -sC -sV -oN nmap'
alias http='xh'
