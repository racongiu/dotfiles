#!/bin/sh
# Prints "light" or "dark", nothing else. TERM_THEME forces the answer.
set -u

case "${TERM_THEME:-}" in
  light | dark)
    printf '%s\n' "$TERM_THEME"
    exit 0
    ;;
esac

# macOS: `defaults` answers "Dark" in dark mode and fails in light mode, where
# the key does not exist. Without the command, dark.
if command -v defaults >/dev/null 2>&1 &&
  [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" != "Dark" ]; then
  printf 'light\n'
else
  printf 'dark\n'
fi
