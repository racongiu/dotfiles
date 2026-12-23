# shellcheck shell=bash
# Login shell: brew first, then our environment and PATH on top.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# shellcheck source=/dev/null
[[ -r ~/.config/shell/env.sh ]] && source ~/.config/shell/env.sh

# bash does not read .bashrc in a login shell.
# shellcheck source=/dev/null
[[ -r ~/.bashrc ]] && source ~/.bashrc
