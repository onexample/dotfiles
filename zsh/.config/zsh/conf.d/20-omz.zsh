# oh-my-zsh. Theme and plugins must be set before oh-my-zsh.sh is sourced.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

ZSH_THEME="powerlevel10k/powerlevel10k"

# All three ship with oh-my-zsh, so they need no extra clones.
plugins=(git web-search encode64)

# Guarded so a machine without oh-my-zsh still gets a usable shell instead of
# an error on every prompt.
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  print -u2 "warning: oh-my-zsh not found at $ZSH, run install.sh"
fi
