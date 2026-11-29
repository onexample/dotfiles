-- Entry point. Deliberately thin.
--
-- Options and keymaps load first, so a broken plugin still leaves a usable
-- editor. The leader key in particular must be set before lazy.nvim loads,
-- because plugin keymaps bind against it.

require("config.options")
require("config.keymaps")

-- Everything below needs 0.12+: native vim.lsp.config, and treesitter's main
-- branch. Distro packages are often far older (Debian stable and Ubuntu LTS
-- ship 0.9), so degrade to a plain but usable editor instead of throwing an
-- error on every start. Homebrew ships 0.12.6 on both macOS and Linux.
if vim.fn.has("nvim-0.12") == 0 then
  vim.schedule(function()
    vim.notify(
      ("nvim 0.12+ required for plugins and LSP, found %s.\n"):format(tostring(vim.version()))
        .. "Running with options and keymaps only. Install a current nvim: brew install neovim",
      vim.log.levels.WARN
    )
  end)
  return
end

-- lazy.nvim bootstrap, as published at https://lazy.folke.io/installation
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  -- Use the real theme in lazy's own install/update UI.
  install = { colorscheme = { "catppuccin" } },
  -- Plugin versions are pinned in lazy-lock.json, which is tracked in the
  -- dotfiles repo so every machine resolves to identical versions. Update
  -- deliberately with :Lazy sync, then commit the lockfile.
  checker = { enabled = false },
  change_detection = { notify = false },
})

require("config.colorscheme")
require("config.lsp")
