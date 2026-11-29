-- Syntax highlighting via tree-sitter.
--
-- Tracks the main branch on purpose: master is frozen and does not support
-- Neovim 0.12, which is what Homebrew ships. The two branches have different
-- APIs, so tutorials written against master (`require('nvim-treesitter.configs')
-- .setup { highlight = { enable = true } }`) do not apply here. On main the
-- plugin installs parsers and highlighting is started per buffer.
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  -- Upstream states this plugin does not support lazy-loading.
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({
      "bash",
      "css",
      "diff",
      "html",
      "javascript",
      "jsdoc",
      "json",
      "lua",
      "luadoc",
      "markdown",
      "markdown_inline",
      "query",
      "tsx",
      "typescript",
      "vim",
      "vimdoc",
      "yaml",
    })

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(event)
        local language = vim.treesitter.language.get_lang(event.match)
        if not language then
          return
        end
        -- pcall: a filetype whose parser is not installed yet would otherwise
        -- throw on every buffer open.
        pcall(vim.treesitter.start, event.buf, language)
      end,
    })

    -- Tree-sitter indentation and folding are experimental on main. To try
    -- indentation later, set in the autocmd above:
    --   vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
}
