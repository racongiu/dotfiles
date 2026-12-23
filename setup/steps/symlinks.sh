# shellcheck shell=sh
# symlinks: link the repo (the "." package) into $HOME with Stow.
# --restow also removes the links to files that left the repo.

stow --dir="$DOTFILES" --target="$HOME" --restow .
