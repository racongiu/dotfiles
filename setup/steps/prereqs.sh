# shellcheck shell=sh
# prereqs: install Homebrew when missing, and put it on PATH.

_brew=/opt/homebrew/bin/brew

if [ ! -x "$_brew" ]; then
  info "installing Homebrew (asks for your password)"
  # Downloaded first: a failed download must never reach bash.
  _installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) ||
    die "Homebrew: download failed"
  /bin/bash -c "$_installer" || die "Homebrew: installer failed"
  [ -x "$_brew" ] || die "Homebrew is not at $_brew (Intel Macs are not supported)"
fi

eval "$("$_brew" shellenv)"
has git || die "git not found"
