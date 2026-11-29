-- Neovim 0.11+ ships LSP keymaps, so they are deliberately NOT redefined here:
--
--   grn  rename              gra  code action        grr  references
--   gri  implementation      grt  type definition    gO   document symbols
--   K    hover               <C-s> signature help (insert mode)
--
-- See :help lsp-defaults. Learn these rather than rebinding them.

local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Window focus without the <C-w> prefix. Same hjkl directions as the yabai
-- bindings in skhdrc, so the muscle memory carries over.
map("n", "<C-h>", "<C-w><C-h>", { desc = "Focus window left" })
map("n", "<C-j>", "<C-w><C-j>", { desc = "Focus window down" })
map("n", "<C-k>", "<C-w><C-k>", { desc = "Focus window up" })
map("n", "<C-l>", "<C-w><C-l>", { desc = "Focus window right" })

map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })
