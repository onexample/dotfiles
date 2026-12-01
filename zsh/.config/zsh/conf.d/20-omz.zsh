# oh-my-zsh. Theme and plugins must be set before oh-my-zsh.sh is sourced.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

ZSH_THEME="powerlevel10k/powerlevel10k"

# git, web-search and encode64 ship with oh-my-zsh. The rest are cloned into
# custom/plugins by install.sh and sync.sh, and oh-my-zsh prints
# "plugin not found" on every prompt for any it cannot source.
plugins=(
  git
  web-search
  encode64
  zsh-autosuggestions
  # Has to stay last: it wraps the ZLE widgets the plugins above define, so
  # upstream requires it be sourced after them.
  zsh-syntax-highlighting
)

# Guarded so a machine without oh-my-zsh still gets a usable shell instead of
# an error on every prompt.
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  print -u2 "warning: oh-my-zsh not found at $ZSH, run install.sh"
fi
