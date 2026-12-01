# dotfiles

My dotfiles for macOS and Linux, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Overview

The Stow packages, and what each one configures:

```
dotfiles/
├── zsh/         oh-my-zsh, Powerlevel10k, nvm with .nvmrc switching
├── nvim/        LSP, treesitter, telescope, conform, colour schemes
├── yabai/       tiling window manager          macOS only
├── skhd/        hotkeys that drive yabai       macOS only
│
├── install.sh   set up a new machine
├── sync.sh      update one already set up
├── lib/         what both scripts share
├── Brewfile     packages, macOS; Linux installs from lib/
└── .env         secrets, gitignored, never committed
```

Paths inside a package mirror `$HOME`, so `zsh/.config/zsh/conf.d/00-path.zsh`
ends up at `~/.config/zsh/conf.d/00-path.zsh`. Packages deploy by name, which is
how a Linux box gets `stow zsh nvim` and skips the window manager configs. The
scripts work that out from `uname`.

Everything at the repo root sits outside any package, so Stow cannot link the
README or the scripts into `$HOME` by accident. That is also why there is no
`.stow-local-ignore`.

## Requirements

macOS or Linux, with `git` and `curl` present. `install.sh` handles the rest,
though it is worth knowing what it brings in.

macOS gets Homebrew and the Brewfile: stow, neovim, tree-sitter-cli, ripgrep,
fd, the language servers, plus yabai, skhd and a Nerd Font.

Linux does not use the Brewfile. stow, ripgrep, fd and a C compiler come from
apt, dnf or pacman; neovim and the tree-sitter CLI are fetched from their
upstream releases into `~/.local`, because no current stable distro is new
enough. The config needs nvim 0.12 where Debian and Ubuntu stable are still on
0.9, and nvim-treesitter needs tree-sitter 0.26.1 where Debian trixie has
0.22.6 and Ubuntu 24.04 has 0.20.8. The compiler is not optional either:
tree-sitter builds every parser by calling `cc`, so without one there is no
highlighting at all. One Debian quirk handled on the way past is `fd`, which
installs as `fdfind`, so a `~/.local/bin/fd` symlink is added for the tools
that call it by name.

The language servers are skipped on Linux, where no distro packages them
usefully. `lua/config/lsp.lua` enables a server only when its binary exists, so
their absence is silent rather than an error. Install either by hand to get it.

Both platforms get oh-my-zsh, Powerlevel10k, two zsh plugins and nvm as git
clones rather than packages, because their own installers rewrite `.zshrc` and
brew's layout matches neither the theme path nor the `nvm.sh` that `.zshrc`
sources. They land in `~/.oh-my-zsh`, its custom themes and plugins
directories, and `~/.nvm`, with the nvm version pinned in `lib/common.sh`
alongside the pinned nvim and tree-sitter versions.

The scripts run under whatever `bash` is first on PATH, which on a newly cloned
machine is `/bin/bash`, still 3.2 because Apple avoids GPLv3. Nothing from bash
4 is used, which is why `stow_packages` returns a space-separated string rather
than an array.

One thing no script can do for you: selecting a Nerd Font in the terminal
itself, which the Powerlevel10k prompt needs for its glyphs.

## Installation

### New machine

```sh
git clone https://github.com/onexample/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
```

It works through Homebrew, the Brewfile, the shell prerequisites, `.env` from
the template, and then the symlinks. Every step checks before it acts, so re-running
is safe. Anything already sitting where a symlink should go is moved to
`~/.dotfiles-backup/<timestamp>/` first.

Afterwards, fill in `~/dotfiles/.env` and run `exec zsh`.

### Existing machine

```sh
cd ~/dotfiles && ./sync.sh
```

Pulls, installs anything new from the Brewfile, clones any prerequisite that is
missing, and re-links. It skips the pull if the working tree is dirty, so local
edits are never clobbered.

Both scripts take `--dry-run` to show what they would do without touching
anything, `--yes` for unattended runs, and `--help`.

## zsh

`.zshrc` is only a loader. The real config is in `~/.config/zsh/conf.d/`, as
numbered files sourced in order: PATH and Homebrew, secrets, oh-my-zsh, nvm.
OS-specific behaviour goes in `os/darwin.zsh` or `os/linux.zsh`, picked from
`$OSTYPE`. Anything belonging to one machine alone goes in `~/.zshrc.local`,
which is not tracked and which the scripts never touch.

On top of what oh-my-zsh bundles, `conf.d/20-omz.zsh` loads zsh-autosuggestions
and zsh-syntax-highlighting. The second has to stay last in that plugin list,
since it wraps the ZLE widgets the earlier plugins define.

Most things that look machine-specific are not. Guard on whether something
exists and one tracked line works everywhere:

```sh
[[ -d "$HOME/.docker/bin" ]] && path+=("$HOME/.docker/bin")
```

Secrets do not belong in any of those files. They go in `.env`.

## nvim

Deliberately few plugins, and some of those are only colour schemes. Neovim
0.12 does LSP and completion itself, so there is no lspconfig, no cmp and no
mason here; server
configs are plain files in `lsp/`, and the servers come from the Brewfile like
everything else. The rest is treesitter, telescope and conform, which formats
through whatever prettier the project already has.

Leader is space: `<leader>f` for the telescope pickers, `<leader>cf` to format,
`<leader>uc` to switch colour scheme. The LSP bindings are Neovim's own rather
than anything invented here, so `:help lsp-defaults` is the list.

The TypeScript server only starts where the project has its own TypeScript in
`node_modules`, since Homebrew's is the Go port and ships no `tsserver.js`, and
on Linux it is not installed at all. It stays quiet rather than erroring, so if
completion is missing, run `npm install` and reopen the file. Highlighting works
either way.

catppuccin is the default and follows the terminal's light and dark. Also
installed, for the JetBrains look: darcula-dark, darcula-solid, dracula and
neodarcula. The default is one line in `lua/config/colorscheme.lua`.

Plugin versions are pinned in `lazy-lock.json`, which is committed so every
machine lands on the same ones. Update it deliberately and commit the result:

```sh
nvim --headless "+Lazy! sync" +qa
```

## Secrets

`.env` lives at the repo root, gitignored and `chmod 600`, and `install.sh`
symlinks it to `~/.env`. Every line needs `export`, or nothing outside the
shell ever sees the value:

```sh
export GH_ENTERPRISE_TOKEN=...
```

`git check-ignore -v .env` if you ever want to be sure.
