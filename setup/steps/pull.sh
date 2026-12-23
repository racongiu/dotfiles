# shellcheck shell=sh
# pull: fast-forward the repo. Anything else stops the run.

if git -C "$DOTFILES" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
  git -C "$DOTFILES" pull --ff-only
else
  warn "no upstream branch, nothing to pull"
fi
