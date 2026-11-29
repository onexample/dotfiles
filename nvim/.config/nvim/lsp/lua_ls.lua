-- Lua, mainly so that editing this config is pleasant.
return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  -- Nested list means equal priority: either .luarc file roots the workspace.
  root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      -- Without this it flags the `vim` global in every file here.
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
}
