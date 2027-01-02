# shellcheck shell=sh
# pull: fast-forward the repo. Anything else stops the run.

if git -C "$DOTFILES" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
  _before=$(git -C "$DOTFILES" rev-parse HEAD)
  git -C "$DOTFILES" pull --ff-only
  # The pull may have changed the installer itself: start again from the new
  # files. The second run pulls nothing, so it goes on.
  if [ "$_before" != "$(git -C "$DOTFILES" rev-parse HEAD)" ]; then
    info "installer updated, starting again"
    exec "$DOTFILES/run" update
  fi
else
  warn "no upstream branch, nothing to pull"
fi
