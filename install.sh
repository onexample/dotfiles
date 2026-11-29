#!/usr/bin/env bash
# Bootstrap this machine from the repo. Safe to re-run: every step checks
# before it acts.
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

ASSUME_YES=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --yes       Do not prompt. Required for unattended runs.
  --dry-run   Show what would happen, change nothing.
  -h, --help  This message.

Steps, each skipped when already satisfied:
  1. packages: Homebrew and ./Brewfile on macOS, the distro package manager
     plus upstream neovim and tree-sitter under ~/.local on Linux
  2. oh-my-zsh, powerlevel10k and nvm (git clones)
  3. ~/.env from .env.example, plus the ~/.env symlink
  4. back up conflicting files, then stow

Machine-specific shell config goes in ~/.zshrc.local, which this script does
not create or touch.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --yes | -y) ASSUME_YES=1; shift ;;
    --dry-run | -n) DRY_RUN=1; shift ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; die "unknown option: $1" ;;
  esac
done

[ "$(os_name)" = unsupported ] && die "unsupported OS: $(uname -s)"

install_homebrew() {
  step "Homebrew"
  if brew_prefix >/dev/null; then
    ensure_brew_on_path
    ok "already installed at $(brew_prefix)"
    return 0
  fi
  if ! confirm "Install Homebrew? Runs the official installer from brew.sh."; then
    warn "skipped, later steps that need brew will fail"
    return 0
  fi
  # Downloaded to its own directory and run by path, rather than piped into a
  # shell, so the thing that executes is a file that can be inspected first.
  local tmpdir installer
  tmpdir="$(mktemp -d)"
  installer="$tmpdir/homebrew-install.sh"
  run curl -fsSL -o "$installer" \
    https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
  run env NONINTERACTIVE=1 /bin/bash "$installer"
  rm -rf "$tmpdir"
  ensure_brew_on_path || warn "brew still not on PATH"
}

install_brewfile() {
  step "Brewfile packages"
  if ! ensure_brew_on_path; then
    warn "brew not available, skipping"
    return 0
  fi
  trust_tap_formulae
  run brew bundle --file="$DOTFILES_DIR/Brewfile"
  [ "$DRY_RUN" -eq 0 ] && ok "packages in sync"
  return 0
}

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

install_prerequisites() {
  step "Shell prerequisites"
  # Plain clones rather than the upstream curl installers: those rewrite
  # .zshrc and append their own nvm block, both of which this repo owns.
  clone_if_missing "$OMZ_DIR" https://github.com/ohmyzsh/ohmyzsh.git
  clone_if_missing "$P10K_DIR" https://github.com/romkatv/powerlevel10k.git
  clone_if_missing "${NVM_DIR:-$NVM_DIR_DEFAULT}" https://github.com/nvm-sh/nvm.git "$NVM_VERSION"
}

setup_env_file() {
  step "Secrets"
  local env_file="$DOTFILES_DIR/.env"
  local link="$HOME/.env"

  if [ ! -f "$env_file" ]; then
    run cp "$DOTFILES_DIR/.env.example" "$env_file"
    info "created .env from the template, fill in the values"
  else
    ok ".env already present"
  fi
  run chmod 600 "$env_file"

  # .env sits at the repo root, which is not a Stow package, so the symlink is
  # made explicitly here.
  if [ "$link" -ef "$env_file" ]; then
    ok "~/.env already linked"
  else
    if [ -e "$link" ] || [ -L "$link" ]; then
      warn "~/.env exists and does not point at the repo, leaving it alone"
    else
      run ln -s "$env_file" "$link"
      ok "linked ~/.env"
    fi
  fi
}

step "Installing from $DOTFILES_DIR"
[ "$DRY_RUN" -eq 1 ] && info "dry run, nothing will change"

if [ "$(os_name)" = macos ]; then
  install_homebrew
  install_brewfile
else
  install_linux_packages
fi
install_prerequisites
setup_env_file
deploy_packages $(stow_packages)

step "Done"
info "open a new shell, or run: exec zsh"
if [ -f "$DOTFILES_DIR/.env" ] && grep -qE '^export [A-Z_]+=$' "$DOTFILES_DIR/.env" 2>/dev/null; then
  warn ".env still has empty values, fill them in"
fi
