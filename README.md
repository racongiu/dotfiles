# dotfiles

My whole working environment, versioned and reproducible. macOS on Apple
Silicon only, for now.

> [!WARNING]
> These are my settings. Read before you run.

## Stack

- Shell: zsh (login shell) · bash
- Prompt: starship
- Runtimes: mise
- Theme: Catppuccin, automatic light and dark
- Terminals: ghostty · kitty
- Multiplexer: tmux
- Editors: nvim · vim (fallback) · JetBrains

## Quick start

```sh
git clone git@github.com:racongiu/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./run install
exec zsh -l
```

The repo must live under the home directory.

| Command         | What it does                                                 |
| --------------- | ------------------------------------------------------------ |
| `./run install` | Sets the machine up. Safe to run again at any time.          |
| `./run update`  | Pulls the repo, runs the same steps, and upgrades the tools. |

`update` upgrades the Homebrew packages, the mise tools and the tmux plugins,
and pulls the Neovim configuration.

## Commit signing

Signing turns on by itself when `~/.ssh/id_signing_sk.pub` exists: once the
keys are in `~/.ssh`, run `./run install` again. Without that file, commits
are simply not signed.

On a new machine the keys come after the install: `ssh-keygen -K` needs the
OpenSSH from Homebrew, the one that ships with macOS cannot read them.

`~/.ssh` is not managed by this repo.

## How it is laid out

The repo mirrors the home directory: a file at `.config/git/config` here ends
up at `~/.config/git/config`. GNU Stow creates the links. What stays in the
repo and is never linked (`run`, `setup/`, `Brewfile`, this file) is listed
in `.stow-local-ignore`.

To add a configuration, put the file at the same path as in the home
directory and run `./run install`.

- `Brewfile` lists the Homebrew packages and applications.
- `.config/mise/config.toml` lists the language runtimes and their versions.
- `setup/` holds the installer: one file per step in `setup/steps/`, and the
  order of the steps in `setup/commands/`.

### Backups

The installer never deletes anything. A file that stands where a link must
go is moved to `~/.local/state/dotfiles/backups/<date>-<time>/`, at the same
path it had under the home directory. To get one back, move it back.
