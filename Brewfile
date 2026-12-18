# Packages required by the configs tracked in this repo. macOS only: the Linux
# equivalent lives in install_linux_packages() in lib/common.sh.
# Anything not needed by a tracked dotfile does not belong here.
#
# Usage:
#   brew bundle --file=~/dotfiles/Brewfile

# yabai and skhd. Tapped under asmvik, not the koekeishiya that every guide
# names: the author renamed the account, and a different account has since
# registered the old name, so koekeishiya/formulae resolves only by a GitHub
# redirect that lasts until that account creates a repo of the same name.
tap "asmvik/formulae"

# Required to deploy this repo into $HOME
brew "stow"

# --- nvim/ -------------------------------------------------------------------
# The nvim config requires 0.12+ (native vim.lsp.config, treesitter's main
# branch).
brew "neovim"

# nvim-treesitter's main branch compiles parsers by shelling out to the
# tree-sitter CLI and does not bundle it. Without this, every parser fails with
# ENOENT: 'tree-sitter'. The frozen master branch did not need it, which is why
# older guides omit it.
#
# Note the formula name: plain "tree-sitter" is the library only, ships no
# binary, and is already pulled in as a neovim dependency, so requiring it
# would look satisfied while the CLI stayed missing.
brew "tree-sitter-cli"

# telescope: live_grep needs ripgrep, find_files uses fd.
brew "ripgrep"
brew "fd"

# lsp/lua_ls.lua, so editing this config is pleasant.
brew "lua-language-server"

# lsp/ts_ls.lua. This provides only the wrapper. tsserver itself must come from
# the project's own node_modules/typescript, because the typescript formula it
# depends on is now TypeScript 7 (native Go port) and ships no tsserver.js.
# lsp/ts_ls.lua handles that by not starting where no project copy exists.
brew "typescript-language-server"

# Not here on purpose: prettier. conform.nvim runs the project's own copy from
# node_modules/.bin, so the editor formats exactly like CI. A global prettier
# would drift from whatever each repo declares.

# --- window management -------------------------------------------------------
# .config/yabai/yabairc and .config/skhd/skhdrc
brew "asmvik/formulae/yabai"
brew "asmvik/formulae/skhd"

# Nerd font for the powerlevel10k prompt in .zshrc.
# The terminal must also be set to use it.
cask "font-meslo-lg-nerd-font"
