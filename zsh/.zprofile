# Login shells. Runs before .zshrc.
#
# PATH setup lives in ~/.config/zsh/conf.d/00-path.zsh so that interactive
# non-login shells get it too. Sourcing it twice is harmless: that file keeps
# path entries unique.

zprofile_path_conf="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/conf.d/00-path.zsh"
if [[ -r "$zprofile_path_conf" ]]; then
  source "$zprofile_path_conf"
fi
unset zprofile_path_conf
