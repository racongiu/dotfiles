# shellcheck shell=sh
# nvim: the Neovim config, a submodule of this repo. It lives on a branch, not
# on the commit the repo records, and update pulls the branch it is on.

_nvim=$DOTFILES/.config/nvim
git config --file "$DOTFILES/.gitmodules" submodule..config/nvim.url >/dev/null 2>&1 || return 0

# An old config in a real directory goes to the backup whole, not file by file.
if [ -d "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
  backup_move .config/nvim
fi

# Cloned at the tip of its branch, not at the recorded commit, which the
# remote may no longer have. A clone that failed halfway has no commit checked
# out, so the next run tries again.
if ! git -C "$_nvim" rev-parse --quiet --verify HEAD >/dev/null 2>&1 ||
  [ "$(git -C "$_nvim" rev-parse --show-toplevel 2>/dev/null)" != "$_nvim" ]; then
  if ! git -C "$DOTFILES" submodule update --init --remote .config/nvim; then
    warn "nvim config not cloned, see the error above"
    return 0
  fi
fi

# A submodule starts on a detached commit: move it to its branch.
if ! git -C "$_nvim" symbolic-ref --quiet HEAD >/dev/null; then
  _branch=$(git config --file "$DOTFILES/.gitmodules" submodule..config/nvim.branch || printf main)
  git -C "$_nvim" checkout --quiet "$_branch" || warn "nvim config: could not switch to $_branch"
fi

[ "$COMMAND" = update ] || return 0
if [ -n "$(git -C "$_nvim" status --porcelain)" ]; then
  warn "nvim config has changes in progress, not pulled"
elif git -C "$_nvim" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
  git -C "$_nvim" pull --ff-only || warn "nvim config not pulled"
else
  warn "nvim config: branch without upstream, not pulled"
fi
