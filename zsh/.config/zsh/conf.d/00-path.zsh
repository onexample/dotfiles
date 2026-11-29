# PATH and Homebrew. Sourced from both .zprofile and .zshrc, so it must stay
# idempotent: -U keeps path entries unique no matter how often this runs.
typeset -U path PATH

# Find Homebrew rather than hardcoding a prefix, so one line covers both Apple
# Silicon and Intel. `brew shellenv` sets HOMEBREW_PREFIX, MANPATH and INFOPATH
# as well as PATH, which a bare PATH export does not. Inert on Linux, where
# packages come from the distro and ~/.local instead.
for brew_candidate in /opt/homebrew /usr/local; do
  if [[ -x "$brew_candidate/bin/brew" ]]; then
    eval "$("$brew_candidate/bin/brew" shellenv zsh)"
    break
  fi
done
unset brew_candidate

# Guard on existence rather than branching per machine, so these lines are
# inert where the directory is absent.
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)
[[ -d "$HOME/.docker/bin" ]] && path+=("$HOME/.docker/bin")

return 0
