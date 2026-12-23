# shellcheck shell=sh
# backup: move out of the way whatever would block Stow. Nothing is deleted.

# Path of the repo from $HOME, as Stow writes it in its links.
_repo=${DOTFILES#"$(CDPATH='' cd -P -- "$HOME" && pwd)"/}
[ "$_repo" != "$DOTFILES" ] || die "the repo must live under $HOME"

# The link Stow creates at ~/<path>: one ../ per directory level.
backup_link_text() {
  printf '%s%s/%s' "$(printf '%s' "$1" | tr -cd / | sed 's|/|../|g')" "$_repo" "$1"
}

# Old config files at the root of $HOME.
for _old in .zshrc .zprofile .gitconfig .gitignore .gitignore_global .tmux.conf .tmux; do
  if [ -e "$HOME/$_old" ] || [ -L "$HOME/$_old" ]; then
    backup_move "$_old"
  fi
done

# Skip what Stow skips: the names in .stow-local-ignore.
set --
while read -r _name; do
  [ -z "$_name" ] || set -- "$@" -o -path "./$_name"
done <<IGNORED
$(sed -n -e 's|\\||g' -e 's|^\^/\(.*\)\$$|\1|p' "$DOTFILES/.stow-local-ignore")
IGNORED

# Walk the repo top-down. $_skip: an entry whose content is not visited.
_skip=
(CDPATH='' cd -- "$DOTFILES" && find . \( -name .DS_Store "$@" \) -prune -o ! -name . -print) |
  while IFS= read -r _path; do
    _path=${_path#./}
    case $_path in "$_skip"/*) continue ;; esac
    if [ -L "$HOME/$_path" ]; then
      # Any link that is not Stow's own goes.
      [ "$(readlink "$HOME/$_path")" = "$(backup_link_text "$_path")" ] ||
        backup_move "$_path"
      _skip=$_path
    elif [ ! -e "$HOME/$_path" ]; then
      _skip=$_path # nothing there: Stow links it whole
    elif [ ! -d "$DOTFILES/$_path" ] || [ ! -d "$HOME/$_path" ]; then
      backup_move "$_path"
      _skip=$_path
    fi # else a real directory on both sides: go inside
  done
