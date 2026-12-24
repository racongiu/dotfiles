# shellcheck shell=sh
# migrate: move the histories out of the root of $HOME. A history already at
# the new location wins: the old one goes to the backup.

while read -r _old _new; do
  { [ -f "$HOME/$_old" ] && [ ! -L "$HOME/$_old" ]; } || continue
  if [ -e "$HOME/$_new" ]; then
    backup_move "$_old"
  else
    mv -- "$HOME/$_old" "$HOME/$_new"
    info "migrated: ~/$_old -> ~/$_new"
  fi
done <<HISTORIES
.bash_history .local/state/bash/history
.zsh_history .local/state/zsh/history
.lesshst .cache/less/history
.python_history .local/share/python/history
.node_repl_history .local/state/node/history
HISTORIES

# deja gets the zsh history once: only while it has no database yet.
_history=$HOME/.local/state/zsh/history
if has deja && [ -r "$_history" ] && [ ! -e "$HOME/.local/share/deja/deja.db" ]; then
  deja import --file "$_history"
fi
