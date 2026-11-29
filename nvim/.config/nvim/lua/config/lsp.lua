-- LSP needs no plugin on Neovim 0.11+. Server configs live in lsp/<name>.lua
-- at the config root, which Neovim discovers on the runtimepath automatically.
--
-- Each server is enabled only when its binary is actually present. Without
-- that check, a machine missing a language server (a minimal Linux box, or
-- one where typescript-language-server was skipped because it has no Linux
-- bottle) would show a client-failed-to-start error on every matching file.
local servers = {
  lua_ls = "lua-language-server",
  ts_ls = "typescript-language-server",
}

for name, binary in pairs(servers) do
  if vim.fn.executable(binary) == 1 then
    vim.lsp.enable(name)
  end
end

vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  severity_sort = true,
  float = { border = "rounded", source = true },
})

-- Completion is built in too, so there is no completion plugin to maintain.
-- <C-y> accepts the selected item, <C-n> and <C-p> cycle, <C-e> dismisses.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end
  end,
})
