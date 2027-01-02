# shellcheck shell=sh
# update: pull the repo, re-apply everything, upgrade.

step pull
step prereqs
step packages
step directories
step migrate
step nvim
step backup
step symlinks
step runtimes
step plugins
step gitsign
