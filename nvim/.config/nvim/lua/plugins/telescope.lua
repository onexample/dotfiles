-- Fuzzy finder. Needs ripgrep for live_grep and fd for find_files, both in the
-- Brewfile.
return {
  "nvim-telescope/telescope.nvim",
  branch = "0.1.x",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = "Telescope",
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
    { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Grep in project" },
    { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Open buffers" },
    { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help tags" },
    { "<leader>fd", "<cmd>Telescope diagnostics<CR>", desc = "Diagnostics" },
    -- Session-only switch, with live preview as you move through the list.
    -- The default lives in config/colorscheme.lua.
    { "<leader>uc", "<cmd>Telescope colorscheme enable_preview=true<CR>", desc = "Switch colorscheme" },
  },
  opts = {
    defaults = {
      file_ignore_patterns = {
        "^%.git/",
        "node_modules/",
        "^dist/",
        "^coverage/",
        "%.lock$",
      },
    },
  },
}
