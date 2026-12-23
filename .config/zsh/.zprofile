# Login shell: brew first, then our environment and PATH on top.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

[[ -r ~/.config/shell/env.sh ]] && source ~/.config/shell/env.sh
