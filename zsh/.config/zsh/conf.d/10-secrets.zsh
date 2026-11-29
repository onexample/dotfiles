# Secrets. ~/.env is a symlink to the gitignored ~/dotfiles/.env, created by
# install.sh. Its lines must use `export`, or the values stay shell-local and
# tools like gh and acli never see them. See .env.example.
if [[ -r ~/.env ]]; then
  source ~/.env
fi
