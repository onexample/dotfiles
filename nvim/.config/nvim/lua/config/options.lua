-- Must be set before lazy.nvim loads, since plugin keymaps bind to it.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.cursorline = true
-- Always reserve the sign column, so text does not jump sideways the moment a
-- diagnostic appears.
opt.signcolumn = "yes"

-- Two spaces, matching the prettier default across the web repos.
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true

opt.ignorecase = true
-- A capital letter anywhere in the pattern makes the search case-sensitive.
opt.smartcase = true
-- Live preview of :substitute in a split.
opt.inccommand = "split"

opt.splitright = true
opt.splitbelow = true

-- Undo history survives closing the file. No swapfiles, since undofile plus
-- git covers the same ground with less clutter.
opt.undofile = true
opt.swapfile = false
opt.updatetime = 250

opt.scrolloff = 8
opt.termguicolors = true
opt.mouse = "a"

-- Deferred: working out the clipboard provider costs noticeable startup time,
-- and nothing needs the system clipboard in the first few milliseconds.
-- On Linux this does nothing until xclip, xsel or wl-clipboard is installed.
vim.schedule(function()
  opt.clipboard = "unnamedplus"
end)
