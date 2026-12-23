# shellcheck shell=sh
# gitsign: turn commit signing on when the signing key is on this machine.
# With no key, signing would make every commit fail.

[ -e "$HOME/.config/git/config" ] || return 0

_key=.ssh/id_signing_sk.pub
_local=$HOME/.config/git/config.local

if [ -r "$HOME/$_key" ]; then
  _content="# Written by the dotfiles installer on every run: do not edit.
[user]
    signingkey = ~/$_key
[commit]
    gpgsign = true"
else
  _content="# Written by the dotfiles installer on every run: do not edit.
# No ~/$_key on this machine: commits are not signed."
fi

# Written only when it changes.
if [ ! -e "$_local" ] || [ "$(cat "$_local")" != "$_content" ]; then
  printf '%s\n' "$_content" >"$_local"
  info "wrote ~/.config/git/config.local"
fi

# allowed_signers: which key signs for which email, so git can verify
# signatures. Lines are added, never changed or removed.
[ -r "$HOME/$_key" ] || return 0

_signers=$HOME/.config/git/allowed_signers
[ -e "$_signers" ] ||
  printf '%s\n' "# Written by the dotfiles installer. Lines are only ever added." >"$_signers"
# Without a final newline, the next line would be glued to the last one.
[ -z "$(tail -c1 "$_signers")" ] || printf '\n' >>"$_signers"

_pub=$(cat "$HOME/$_key")
_blob=${_pub#* }
_blob=${_blob%% *}
for _file in config config.gitlab; do
  _mail=$(git config --file "$HOME/.config/git/$_file" user.email) || continue
  # Skip an email that already has this key.
  awk -v m="$_mail" -v b="$_blob" '$1 == m && index($0, b) { f = 1 } END { exit !f }' \
    "$_signers" && continue
  # namespaces="git": the key is trusted for git signatures only.
  printf '%s namespaces="git" %s\n' "$_mail" "$_pub" >>"$_signers"
  info "allowed_signers: added $_mail"
done
