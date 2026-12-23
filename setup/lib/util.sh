# shellcheck shell=sh
# Helpers shared by every step.

info() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}
has() { command -v "$1" >/dev/null 2>&1; }

# Moves ~/<path> into this run's backup directory. Nothing is ever deleted.
BACKUP_DIR=$HOME/.local/state/dotfiles/backups/$(date +%Y%m%d-%H%M%S)
backup_move() {
  mkdir -p -- "$BACKUP_DIR/$(dirname -- "$1")"
  mv -- "$HOME/$1" "$BACKUP_DIR/$1"
  info "backed up: ~/$1 -> ${BACKUP_DIR#"$HOME"/}/"
}

# Runs setup/steps/<name>.sh in this shell. A step skips itself with
# `return 0`, and a failing command stops the whole run.
step() {
  [ -r "$SETUP/steps/$1.sh" ] || die "unknown step: $1"
  info "==> $1"
  # shellcheck source=/dev/null
  . "$SETUP/steps/$1.sh"
}
