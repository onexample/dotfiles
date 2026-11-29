-- Formatting.
--
-- conform prefers the project's own prettier from node_modules/.bin, so the
-- editor formats exactly like CI does. That is why prettier is deliberately
-- NOT in the Brewfile: a globally pinned version would drift from whatever
-- each repo declares.
return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true })
      end,
      desc = "Format buffer",
    },
  },
  opts = {
    formatters_by_ft = {
      javascript = { "prettier" },
      javascriptreact = { "prettier" },
      typescript = { "prettier" },
      typescriptreact = { "prettier" },
      css = { "prettier" },
      scss = { "prettier" },
      html = { "prettier" },
      json = { "prettier" },
      jsonc = { "prettier" },
      yaml = { "prettier" },
      markdown = { "prettier" },
    },
    -- lsp_format never: only the formatters listed above touch a file, so
    -- saving a filetype with no entry here changes nothing.
    format_on_save = { timeout_ms = 1000, lsp_format = "never" },
  },
}
