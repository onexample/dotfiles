# nvm, plus automatic switching when a directory has an .nvmrc.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

if [[ ! -s "$NVM_DIR/nvm.sh" ]]; then
  return 0
fi

source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

autoload -U add-zsh-hook

# Note: this runs `nvm install` when an .nvmrc asks for a version that is not
# installed, so cd-ing into such a repo can trigger a download.
#
# $1 is passed through to `nvm use`. Startup passes --silent, because any
# output during initialization makes Powerlevel10k's instant prompt complain.
# chpwd passes nothing, where seeing the switch is the point.
load-nvmrc() {
  local silent="${1:-}"
  local node_version="$(nvm version)"
  local nvmrc_path="$(nvm_find_nvmrc)"

  if [[ -n "$nvmrc_path" ]]; then
    local nvmrc_node_version="$(nvm version "$(cat "$nvmrc_path")")"

    if [[ "$nvmrc_node_version" == "N/A" ]]; then
      nvm install
    elif [[ "$nvmrc_node_version" != "$node_version" ]]; then
      nvm use $silent
    fi
  elif [[ "$node_version" != "$(nvm version default)" ]]; then
    [[ -z "$silent" ]] && echo "Reverting to nvm default version"
    nvm use $silent default
  fi

  # When PATH already holds an nvm entry, nvm rewrites it in place instead of
  # prepending. A shell started from one that had loaded nvm therefore keeps
  # that entry wherever it was, which is behind Homebrew, and `node` resolves
  # to brew's copy however many times nvm says it switched.
  if [[ -n "$NVM_BIN" ]]; then
    path=("$NVM_BIN" ${path:#"$NVM_BIN"})
  fi
}

add-zsh-hook chpwd load-nvmrc
load-nvmrc --silent
