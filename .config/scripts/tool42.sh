#!/bin/sh
# 42 school tools: norminette and c_formatter_42. Installed with uv when it is
# there, then pipx, then pip. Everything lands under the home directory, no
# root. Run by hand: ~/.config/scripts/tool42.sh
set -eu

# Python 3.10+: norminette sets the floor (c_formatter_42 asks 3.7).
command -v python3 >/dev/null 2>&1 || {
  printf 'Error: python3 required (3.10+ for norminette).\n' >&2
  exit 1
}
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' || {
  printf 'Error: python3 %s is too old, norminette needs 3.10+.\n' \
    "$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:3])))')" >&2
  exit 1
}

_err=$(mktemp) || {
  printf 'Error: mktemp failed.\n' >&2
  exit 1
}
trap 'rm -f -- "$_err"' EXIT INT TERM

# --- Backend ---
# uv and pipx give each tool its own environment. pip is for a machine that
# has neither.
if command -v uv >/dev/null 2>&1; then
  _backend=uv
  _bindir=$(uv tool dir --bin)
elif command -v pipx >/dev/null 2>&1; then
  _backend=pipx
  _bindir=$(pipx environment --value PIPX_BIN_DIR 2>/dev/null ||
    printf '%s/.local/bin' "$HOME")
  # `pipx upgrade --install` needs pipx 1.5; `install --force` works on any.
  if pipx upgrade --help 2>/dev/null | grep -q -- --install; then
    _pipx=upgrade
  else
    _pipx=force
  fi
else
  _backend=pip
  python3 -m pip --version >/dev/null 2>&1 || {
    printf 'Error: neither pipx nor pip is available for %s.\n' \
      "$(command -v python3)" >&2
    exit 1
  }
  # Asked, not assumed: it is not always ~/.local/bin.
  _bindir=$(python3 -c 'import sysconfig
print(sysconfig.get_path("scripts", sysconfig.get_preferred_scheme("user")))')
fi

printf 'Installing norminette and c_formatter_42\n'
printf '  backend : %s\n' "$_backend"
printf '  target  : %s\n' "$_bindir"

# One package, whichever backend: install it, or move it forward if it is
# already there.
_install() {
  if [ "$_backend" = uv ]; then
    uv tool install --upgrade "$1"
    return 0
  fi
  if [ "$_backend" = pipx ]; then
    if [ "$_pipx" = upgrade ]; then
      pipx upgrade --install "$1"
    else
      pipx install --force "$1"
    fi
    return 0
  fi
  if python3 -m pip install --user --upgrade --quiet -- "$1" 2>"$_err"; then
    return 0
  fi
  # A distribution python refuses --user (PEP 668). With --user the override
  # still writes under the home directory only.
  if ! grep -q externally-managed-environment "$_err"; then
    cat -- "$_err" >&2
    printf 'Error: %s: installation failed.\n' "$1" >&2
    return 1
  fi
  if ! python3 -m pip install --help 2>/dev/null | grep -q -- --break-system-packages; then
    printf 'Error: %s: this python is externally managed (PEP 668) and its pip\n' "$1" >&2
    printf '       predates --break-system-packages. Install pipx instead.\n' >&2
    return 1
  fi
  printf '  note    : externally managed python, retrying with --break-system-packages\n'
  if ! python3 -m pip install --user --break-system-packages --upgrade --quiet -- "$1"; then
    printf 'Error: %s: installation failed.\n' "$1" >&2
    return 1
  fi
}

# Norminette: https://github.com/42school/norminette
_install norminette
# c_formatter_42: https://github.com/dawnbeen/c_formatter_42
_install c-formatter-42

# --- Verification ---
# Looks at the files, then at PATH: installed and visible are two things.
_rc=0
for _bin in norminette c_formatter_42; do
  if [ -x "$_bindir/$_bin" ]; then
    printf 'ok      : %s\n' "$_bindir/$_bin"
  else
    printf 'MISSING : %s -- expected after a successful install\n' \
      "$_bindir/$_bin" >&2
    _rc=1
  fi
done

case ":${PATH:-}:" in
  *":$_bindir:"*) ;;
  *)
    printf 'WARNING : %s is not on PATH, so neither command resolves yet.\n' \
      "$_bindir" >&2
    ;;
esac

[ "$_rc" -eq 0 ] && printf 'Usage: norminette [file.c], c_formatter_42 < file.c\n'
exit "$_rc"
