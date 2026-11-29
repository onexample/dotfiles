-- Colour schemes. All are loaded so any can be switched to; which one is
-- actually applied lives in lua/config/colorscheme.lua.
--
-- Loading a scheme only puts its colors/ files on the runtimepath. Highlights
-- are not computed until :colorscheme runs, so having several costs very
-- little. priority = 1000 with lazy = false keeps them ahead of other plugins,
-- so nothing is painted in the default scheme first and then repainted.
--
-- Try one for the current session with <leader>uc (previewing picker). To
-- change the default everywhere, edit config/colorscheme.lua.
return {
  {
    -- name matters: the repo is catppuccin/nvim, so without it the plugin
    -- directory would be called "nvim".
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      -- "auto" follows vim.o.background, resolved by the mapping below.
      -- Pin one with flavour = "latte" | "frappe" | "macchiato" | "mocha".
      flavour = "auto",
      background = { light = "latte", dark = "mocha" },
      -- Detects installed plugins and styles them, so there is no
      -- integration list to maintain.
      auto_integrations = true,
    },
  },

  {
    -- Classic JetBrains Darcula, verified exact: bg #2b2b2b, keywords
    -- #cc7832, strings #6a8759, comments #808080. Provides darcula-dark,
    -- darcula-solid and dracula.
    --
    -- treesitter is a hard dependency: the plugin styles treesitter groups
    -- and LSP semantic tokens, not only legacy syntax groups.
    "xiantang/darcula-dark.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    lazy = false,
    priority = 1000,
  },

  {
    -- JetBrains "New UI" dark. Its syntax colours are exactly Islands Dark
    -- (#cf8e6d keywords, #6aab73 strings, #7a7e85 comments, #56a8f5
    -- functions), but its base is not: it hardcodes bg #000001 and fg
    -- #dddddd where Islands Dark uses a dark grey. Only `transparent` and
    -- `dim` are configurable, so correcting the base needs an override.
    "pmouraguedes/neodarcula.nvim",
    lazy = false,
    priority = 1000,
  },
}
