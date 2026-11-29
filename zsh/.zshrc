# Loader only. Real configuration lives in ~/.config/zsh/.
#
# Load order:
#   1. conf.d/*.zsh    shared by every machine, in filename order
#   2. os/<os>.zsh     selected from $OSTYPE
#   3. ~/.zshrc.local  this machine only, never tracked

# Powerlevel10k instant prompt. Must stay near the top: anything that prints or
# asks for input has to run above this block.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

zsh_conf_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

for zsh_conf_file in "$zsh_conf_dir"/conf.d/*.zsh(N); do
  source "$zsh_conf_file"
done

case "$OSTYPE" in
  darwin*) zsh_conf_os=darwin ;;
  linux*)  zsh_conf_os=linux ;;
  *)       zsh_conf_os= ;;
esac
if [[ -n "$zsh_conf_os" && -r "$zsh_conf_dir/os/$zsh_conf_os.zsh" ]]; then
  source "$zsh_conf_dir/os/$zsh_conf_os.zsh"
fi

if [[ -r ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi

# To customize the prompt, run `p10k configure` or edit ~/.p10k.zsh.
if [[ -r ~/.p10k.zsh ]]; then
  source ~/.p10k.zsh
fi

unset zsh_conf_dir zsh_conf_file zsh_conf_os
