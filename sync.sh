#!/usr/bin/env bash
# Bring an already-installed machine up to date: pull, install any new
# packages, re-point the symlinks.
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

PULL=1
ASSUME_YES=0

usage() {
  cat <<'EOF'
Usage: ./sync.sh [options]

Options:
  --no-pull    Skip git pull, just re-apply what is in the working tree.
  --yes        Do not prompt.
  --dry-run    Show what would happen, change nothing.
  -h, --help   This message.

For a machine that has never been set up, use ./install.sh instead.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --no-pull) PULL=0; shift ;;
    --yes | -y) ASSUME_YES=1; shift ;;
    --dry-run | -n) DRY_RUN=1; shift ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; die "unknown option: $1" ;;
  esac
done

[ "$(os_name)" = unsupported ] && die "unsupported OS: $(uname -s)"

pull_repo() {
  step "Updating the repo"
  if [ "$PULL" -eq 0 ]; then
    info "skipped (--no-pull)"
    return 0
  fi
  if [ -n "$(git -C "$DOTFILES_DIR" status --porcelain)" ]; then
    warn "working tree is dirty, skipping pull so nothing of yours is lost"
    git -C "$DOTFILES_DIR" status --short | sed 's/^/    /'
    return 0
  fi
  # --ff-only so a diverged branch stops here rather than opening a merge.
  if run git -C "$DOTFILES_DIR" pull --ff-only --quiet; then
    ok "at $(git -C "$DOTFILES_DIR" rev-parse --short HEAD)"
  else
    warn "pull failed, continuing with the current working tree"
  fi
}

update_packages() {
  if [ "$(os_name)" != macos ]; then
    install_linux_packages
    return 0
  fi

  step "Brewfile packages"
  if ! ensure_brew_on_path; then
    warn "brew not available, skipping"
    return 0
  fi
  # Before the check, not just before an install: an untrusted tap makes the
  # check report installed formulae as missing.
  ensure_tap_trusted
  if brew bundle check --file="$DOTFILES_DIR/Brewfile" >/dev/null 2>&1; then
    ok "already in sync"
    return 0
  fi
  info "missing packages found"
  if confirm "Install them with brew bundle?"; then
    run brew bundle --file="$DOTFILES_DIR/Brewfile"
    [ "$DRY_RUN" -eq 0 ] && ok "packages in sync"
  else
    warn "skipped"
  fi
  return 0
}

pull_repo
update_packages
install_prerequisites
deploy_packages $(stow_packages)

step "Done"
info "run 'exec zsh' to pick up shell changes"
