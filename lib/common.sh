#!/usr/bin/env bash
# Shared helpers for install.sh and sync.sh. Sourced, not executed.
# Written for bash 3.2, which is what macOS ships.

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

OMZ_DIR="$HOME/.oh-my-zsh"
OMZ_CUSTOM_DIR="$OMZ_DIR/custom"
P10K_DIR="$OMZ_CUSTOM_DIR/themes/powerlevel10k"
AUTOSUGGESTIONS_DIR="$OMZ_CUSTOM_DIR/plugins/zsh-autosuggestions"
SYNTAX_HIGHLIGHTING_DIR="$OMZ_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
NVM_DIR_DEFAULT="$HOME/.nvm"
NVM_VERSION="v0.40.4"

# Stow has no default ignore for .DS_Store, and a local ignore file would
# replace its built-in list wholesale. Passing --ignore keeps the defaults.
STOW_IGNORE='\.DS_Store'

DRY_RUN=0

# --- output -----------------------------------------------------------------

if [ -t 1 ]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'
  C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'
else
  C_RESET=''; C_BOLD=''; C_RED=''; C_GREEN=''; C_YELLOW=''
fi

step() { printf '%s==>%s %s\n' "$C_BOLD" "$C_RESET" "$1"; }
info() { printf '    %s\n' "$1"; }
ok()   { printf '    %s%s%s\n' "$C_GREEN" "$1" "$C_RESET"; }
warn() { printf '    %swarning:%s %s\n' "$C_YELLOW" "$C_RESET" "$1" >&2; }
die()  { printf '%serror:%s %s\n' "$C_RED" "$C_RESET" "$1" >&2; exit 1; }

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    info "would run: $*"
  else
    "$@"
  fi
}

confirm() {
  # $1 prompt. Returns 0 to proceed. Auto-yes when ASSUME_YES=1.
  if [ "${ASSUME_YES:-0}" -eq 1 ]; then
    return 0
  fi
  if [ ! -t 0 ]; then
    warn "not a terminal and --yes not given, skipping: $1"
    return 1
  fi
  local reply
  printf '    %s [y/N] ' "$1"
  read -r reply
  case "$reply" in
    [yY] | [yY][eE][sS]) return 0 ;;
    *) return 1 ;;
  esac
}

# --- platform ---------------------------------------------------------------

os_name() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux)  echo linux ;;
    *)      echo unsupported ;;
  esac
}

brew_prefix() {
  local candidate
  for candidate in /opt/homebrew /usr/local; do
    if [ -x "$candidate/bin/brew" ]; then
      echo "$candidate"
      return 0
    fi
  done
  return 1
}

# Put brew on PATH for the rest of this script, without depending on the
# user's shell config having been reloaded yet.
ensure_brew_on_path() {
  local prefix
  if prefix="$(brew_prefix)"; then
    case ":$PATH:" in
      *":$prefix/bin:"*) ;;
      *) PATH="$prefix/bin:$PATH"; export PATH ;;
    esac
    return 0
  fi
  return 1
}

# --- packages: macos --------------------------------------------------------

WINDOW_MANAGER_TAP="asmvik/formulae"

# Homebrew 7 will not load formulae from a third-party tap until it is trusted.
# Until then `brew bundle` stalls or fails non-interactively, and worse,
# `brew bundle check` reports yabai and skhd as missing even when both are
# installed, so sync.sh would offer to reinstall them on every run.
#
# The tap is cloned here rather than left to `brew bundle`, which would
# otherwise do it: brew records trust under the identity it resolves from a tap
# it already has, and with no tap present it stores the literal
# "asmvik/formulae/yabai", which then matches nothing. Trusting before tapping
# therefore does nothing on exactly the fresh machine this is here for.
# Re-tapping an existing tap is a no-op.
ensure_tap_trusted() {
  local formula
  if [ "$DRY_RUN" -eq 1 ]; then
    info "would run: brew tap $WINDOW_MANAGER_TAP"
  else
    brew tap "$WINDOW_MANAGER_TAP" >/dev/null 2>&1 \
      || warn "could not tap $WINDOW_MANAGER_TAP"
  fi
  for formula in "$WINDOW_MANAGER_TAP/yabai" "$WINDOW_MANAGER_TAP/skhd"; do
    if [ "$DRY_RUN" -eq 1 ]; then
      info "would run: brew trust --formula $formula"
    else
      brew trust --formula "$formula" >/dev/null 2>&1 || true
    fi
  done
  return 0
}

# --- packages: linux --------------------------------------------------------
#
# The Brewfile is macOS only. On Linux the distro package manager covers most
# of it, but two things have to come from upstream releases, because no current
# stable distro has a new enough version:
#
#   neovim         the config needs 0.12 for vim.lsp.config and treesitter's
#                  main branch; Debian and Ubuntu stable are still on 0.9/0.10
#   tree-sitter    nvim-treesitter main requires CLI 0.26.1+ to compile
#                  parsers; Debian trixie has 0.22.6, Ubuntu 24.04 has 0.20.8
#
# Both install under ~/.local, which needs no sudo and which conf.d/00-path.zsh
# already puts on PATH.
#
# Not installed here: lua-language-server and typescript-language-server, which
# no distro packages usefully. config/lsp.lua enables a server only when its
# binary exists, so their absence is silent. Install either by hand to get it.

LOCAL_BIN="$HOME/.local/bin"
NVIM_VERSION="v0.12.6"
TREE_SITTER_VERSION="v0.27.2"

arch_tag() {
  case "$(uname -m)" in
    x86_64 | amd64)  echo x86_64 ;;
    aarch64 | arm64) echo arm64 ;;
    *) return 1 ;;
  esac
}

link_local_bin() {
  # $1 what to point at, $2 the name to expose it under
  local source="$1" name="$2"
  local link="$LOCAL_BIN/$name"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$source" ]; then
    return 0
  fi
  run mkdir -p "$LOCAL_BIN"
  run ln -sfn "$source" "$link"
  if [ "$DRY_RUN" -eq 0 ]; then
    info "linked ~/.local/bin/$name"
  fi
  return 0
}

install_distro_packages() {
  step "Distro packages"
  # cc is in this list because the tree-sitter CLI compiles each parser by
  # shelling out to it. Without a compiler every parser fails and there is no
  # highlighting at all. macOS gets one from the Xcode command line tools,
  # which Homebrew already requires, so only Linux has to ask.
  if command -v stow >/dev/null 2>&1 \
       && command -v rg >/dev/null 2>&1 \
       && command -v cc >/dev/null 2>&1 \
       && { command -v fd >/dev/null 2>&1 || command -v fdfind >/dev/null 2>&1; }; then
    ok "already present"
    return 0
  fi

  if command -v apt-get >/dev/null 2>&1; then
    run sudo apt-get update
    run sudo apt-get install -y stow ripgrep fd-find build-essential
  elif command -v dnf >/dev/null 2>&1; then
    run sudo dnf install -y stow ripgrep fd-find gcc make
  elif command -v pacman >/dev/null 2>&1; then
    run sudo pacman -S --needed --noconfirm stow ripgrep fd gcc make
  else
    warn "no apt, dnf or pacman found: install stow, ripgrep, fd and a C compiler yourself"
    return 0
  fi
  if [ "$DRY_RUN" -eq 0 ]; then
    ok "installed"
  fi
  return 0
}

# Debian and Ubuntu ship the binary as fdfind, since the package name fd-find
# collides with fdclone. telescope calls it fd.
link_fd_shim() {
  if command -v fd >/dev/null 2>&1; then
    return 0
  fi
  local fdfind
  if ! fdfind="$(command -v fdfind 2>/dev/null)"; then
    return 0
  fi
  link_local_bin "$fdfind" fd
}

install_nvim_upstream() {
  step "Neovim $NVIM_VERSION"
  local arch destination url tmpdir
  if ! arch="$(arch_tag)"; then
    warn "no upstream build for $(uname -m), install neovim 0.12+ yourself"
    return 0
  fi
  destination="$HOME/.local/nvim-$NVIM_VERSION"

  if [ -x "$destination/bin/nvim" ]; then
    ok "already installed"
  elif [ "$DRY_RUN" -eq 1 ]; then
    info "would install to $destination"
  else
    url="https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-$arch.tar.gz"
    tmpdir="$(mktemp -d)"
    curl -fsSL "$url" -o "$tmpdir/nvim.tar.gz" || die "could not download $url"
    mkdir -p "$destination"
    tar -xzf "$tmpdir/nvim.tar.gz" -C "$destination" --strip-components=1 \
      || die "could not extract neovim"
    rm -rf "$tmpdir"
    ok "installed"
  fi
  # Versioned directory plus a symlink, so bumping NVIM_VERSION leaves the old
  # one in place to fall back to.
  link_local_bin "$destination/bin/nvim" nvim
}

install_tree_sitter_upstream() {
  step "tree-sitter CLI $TREE_SITTER_VERSION"
  local asset url destination tmpdir
  case "$(uname -m)" in
    x86_64 | amd64)  asset=tree-sitter-linux-x64 ;;
    aarch64 | arm64) asset=tree-sitter-linux-arm64 ;;
    *) warn "no upstream build for $(uname -m), parsers will not compile"; return 0 ;;
  esac
  destination="$LOCAL_BIN/tree-sitter"

  if [ -x "$destination" ] \
       && "$destination" --version 2>/dev/null | grep -q "${TREE_SITTER_VERSION#v}"; then
    ok "already installed"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    info "would install to $destination"
    return 0
  fi

  url="https://github.com/tree-sitter/tree-sitter/releases/download/$TREE_SITTER_VERSION/$asset.gz"
  tmpdir="$(mktemp -d)"
  curl -fsSL "$url" -o "$tmpdir/$asset.gz" || die "could not download $url"
  gunzip -c "$tmpdir/$asset.gz" > "$tmpdir/tree-sitter" || die "could not unpack tree-sitter"
  mkdir -p "$LOCAL_BIN"
  install -m 755 "$tmpdir/tree-sitter" "$destination"
  rm -rf "$tmpdir"
  ok "installed"
  return 0
}

# Idempotent and quick to skip, so sync.sh calls this too.
install_linux_packages() {
  install_distro_packages
  link_fd_shim
  install_nvim_upstream
  install_tree_sitter_upstream
}

# --- shell prerequisites ----------------------------------------------------

clone_if_missing() {
  # $1 destination, $2 repo url, $3 optional ref to check out
  local destination="$1" url="$2" ref="${3:-}"
  if [ -d "$destination/.git" ]; then
    ok "$(basename "$destination") already present"
    return 0
  fi
  if [ -e "$destination" ]; then
    warn "$destination exists but is not a git clone, leaving it alone"
    return 0
  fi
  if [ -n "$ref" ]; then
    run git clone --quiet "$url" "$destination"
    run git -C "$destination" checkout --quiet "$ref"
  else
    run git clone --quiet --depth=1 "$url" "$destination"
  fi
  ok "cloned $(basename "$destination")"
}

# Idempotent and quick to skip, so sync.sh calls this too. It has to: the two
# zsh plugins are named in conf.d/20-omz.zsh, and oh-my-zsh prints
# "plugin not found" on every shell start for any of them it cannot source.
install_prerequisites() {
  step "Shell prerequisites"
  # Plain clones rather than the upstream curl installers: those rewrite
  # .zshrc and append their own nvm block, both of which this repo owns.
  clone_if_missing "$OMZ_DIR" https://github.com/ohmyzsh/ohmyzsh.git
  clone_if_missing "$P10K_DIR" https://github.com/romkatv/powerlevel10k.git
  clone_if_missing "$AUTOSUGGESTIONS_DIR" \
    https://github.com/zsh-users/zsh-autosuggestions.git
  clone_if_missing "$SYNTAX_HIGHLIGHTING_DIR" \
    https://github.com/zsh-users/zsh-syntax-highlighting.git
  clone_if_missing "${NVM_DIR:-$NVM_DIR_DEFAULT}" https://github.com/nvm-sh/nvm.git "$NVM_VERSION"
}

# --- stow -------------------------------------------------------------------

# Space separated, because bash 3.2 cannot return arrays. Package names have
# no spaces, so word splitting at the call site is intentional.
stow_packages() {
  # zsh and nvim deploy everywhere. yabai and skhd configure a macOS-only
  # window manager, so a Linux machine never gets them.
  local packages="zsh nvim"
  if [ "$(os_name)" = macos ]; then
    packages="$packages yabai skhd"
  fi
  echo "$packages"
}

# Every file a package would place in $HOME, as paths relative to $HOME.
package_targets() {
  local package="$1"
  ( cd "$DOTFILES_DIR/$package" \
      && find . -type f ! -name '.DS_Store' | sed 's|^\./||' )
}

# Move anything already at a target path out of the way, unless it is already
# the symlink Stow would create. Without this, stow aborts on the first
# conflict and leaves the deploy half done.
backup_conflicts() {
  local backup_root="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  local moved=0
  local package relative target

  for package in "$@"; do
    while IFS= read -r relative; do
      [ -n "$relative" ] || continue
      target="$HOME/$relative"

      # -e is false for a broken symlink, so test -L as well.
      if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        continue
      fi

      # -ef compares device and inode through symlinks: true means this is
      # already stowed from this repo.
      if [ "$target" -ef "$DOTFILES_DIR/$package/$relative" ]; then
        continue
      fi

      if [ "$DRY_RUN" -eq 1 ]; then
        info "would back up ~/$relative"
      else
        mkdir -p "$backup_root/$(dirname "$relative")"
        mv "$target" "$backup_root/$relative"
        info "backed up ~/$relative"
      fi
      moved=$((moved + 1))
    done <<EOF
$(package_targets "$package")
EOF
  done

  if [ "$moved" -gt 0 ] && [ "$DRY_RUN" -eq 0 ]; then
    ok "$moved file(s) moved to $backup_root"
  elif [ "$moved" -eq 0 ]; then
    info "nothing to back up"
  fi
}

deploy_packages() {
  if ! command -v stow >/dev/null 2>&1; then
    if [ "$(os_name)" = macos ]; then
      die "stow not found, install it first (brew install stow)"
    fi
    die "stow not found, install it with your package manager"
  fi

  local packages="$*"
  step "Deploying packages: $packages"
  backup_conflicts $packages

  if [ "$DRY_RUN" -eq 1 ]; then
    # Conflicts are expected here: the backup step above only simulated its
    # moves, so stow still sees the original files. Not a failure.
    if ! ( cd "$DOTFILES_DIR" \
             && stow -n -v --ignore="$STOW_IGNORE" -t "$HOME" $packages ); then
      info "the conflicts above are the files the backup step would move first"
    fi
    return 0
  fi

  ( cd "$DOTFILES_DIR" \
      && stow -R --ignore="$STOW_IGNORE" -t "$HOME" $packages ) \
    || die "stow failed"
  ok "symlinks in place"
  return 0
}
