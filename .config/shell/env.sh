# shellcheck shell=sh
# Environment shared by zsh and bash. Read once, by the login shell.

# --- XDG ---
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# --- Editor, locale, pager ---
export EDITOR="nvim"
export VISUAL="$EDITOR"
export LANG="en_US.UTF-8"
export PAGER="less"
export LESS="-R --quit-if-one-screen"

# --- Repos (ghc, glc) ---
export GITUSER="racongiu"
export GLUSER="racongiu"
export REPOS="$HOME/lab"
export GHREPOS="$REPOS/github"
export GLREPOS="$REPOS/gitlab"

# --- Browser ---
# Linux only: on macOS firefox is not on PATH, and `open` picks the browser.
if command -v firefox >/dev/null 2>&1; then export BROWSER="firefox"; fi

# --- Homebrew ---
# No update on the side of another command, no usage statistics.
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_ANALYTICS=1

# --- Histories and caches, out of $HOME ---
# The history directories must exist: these programs do not create them.
export LESSHISTFILE="$XDG_CACHE_HOME/less/history"
export PYTHON_HISTORY="$XDG_DATA_HOME/python/history"
export NODE_REPL_HISTORY="$XDG_STATE_HOME/node/history"
export npm_config_cache="$XDG_CACHE_HOME/npm"
# Collections, roles and temporary files, instead of ~/.ansible.
export ANSIBLE_HOME="$XDG_DATA_HOME/ansible"

# --- PATH ---
# Moves <dir> to the front. Moves, not adds: in a tmux pane, macOS has put
# the system directories back in front of ours.
path_front() {
  [ -d "$1" ] || return 0
  _p=":$PATH:"
  while :; do
    case $_p in
      *":$1:"*) _p="${_p%%":$1:"*}:${_p#*":$1:"}" ;;
      *) break ;;
    esac
  done
  _p=${_p#:}
  PATH="$1${_p:+:${_p%:}}"
}
# The last call wins: the mise shims come first.
path_front "$HOME/.local/bin"
path_front "$XDG_DATA_HOME/mise/shims"
# JetBrains Toolbox launchers (idea, pycharm...). Last: they must never shadow
# a real tool.
_p="$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
if [ -d "$_p" ]; then
  case ":$PATH:" in
    *":$_p:"*) ;;
    *) PATH="$PATH:$_p" ;;
  esac
fi
export PATH
unset -f path_front
unset _p
