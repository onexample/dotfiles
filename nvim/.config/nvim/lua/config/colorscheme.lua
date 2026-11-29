-- The active colour scheme, and the only place to change it.
--
-- Editing this changes the default on every machine, since it is tracked.
-- <leader>uc switches for the current session only, which is the right tool
-- for trying one out.
--
-- Available, once the plugins in plugins/colorscheme.lua are installed:
--   catppuccin         follows terminal light/dark
--   catppuccin-mocha   catppuccin-macchiato, -frappe, -latte  pinned flavours
--   darcula-dark       classic JetBrains Darcula
--   darcula-solid      flatter Darcula variant
--   dracula            ships with the darcula plugin
--   neodarcula         JetBrains New UI dark, Islands Dark syntax palette
local active = "catppuccin"

-- pcall so a renamed or broken scheme leaves a usable editor with one warning,
-- rather than an error on every start.
if not pcall(vim.cmd.colorscheme, active) then
  vim.schedule(function()
    vim.notify(
      ("colorscheme %q failed to load, falling back to the default"):format(active),
      vim.log.levels.WARN
    )
  end)
end
