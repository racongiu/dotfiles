# shellcheck shell=sh
# directories: create what the next steps and the configs count on.

# Real directories, or Stow would turn a missing ~/.config into a link to
# the repo.
mkdir -p -- "$HOME/.config" "$HOME/.cache" "$HOME/.local/share" "$HOME/.local/state"

# Histories: these programs do not create the directory of their file.
mkdir -p -- "$HOME/.local/state/zsh" "$HOME/.local/state/bash" \
  "$HOME/.local/state/node" "$HOME/.cache/less" "$HOME/.local/share/python"

# zsh completion cache: without the directory, it is rebuilt at every start.
mkdir -p -- "$HOME/.cache/zsh"

# Repos: the same paths as REPOS in .config/shell/env.sh.
mkdir -p -- "$HOME/lab/github" "$HOME/lab/gitlab"

# ~/icloud: a short path to iCloud Drive, on a Mac that has it.
_icloud="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
if [ -d "$_icloud" ] && [ ! -e "$HOME/icloud" ]; then
  ln -s "$_icloud" "$HOME/icloud"
fi
