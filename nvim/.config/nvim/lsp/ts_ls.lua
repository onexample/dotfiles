-- TypeScript and JavaScript.
--
-- typescript-language-server is a wrapper around tsserver.js, which it expects
-- the *project* to provide in node_modules/typescript. Homebrew's typescript
-- formula is now TypeScript 7, the native Go port, and ships only tsc.js with
-- no tsserver.js, so there is no global fallback to point at.
--
-- Starting anyway gives "Could not find a valid TypeScript installation" on
-- every TS file outside a project with installed dependencies. The root_dir
-- function below therefore declines to start unless a project-local tsserver
-- exists: not calling on_dir means no client is created, so there is no error.
-- Run npm install and reopen the file.

local function find_project_tsserver(from)
  for dir in vim.fs.parents(from) do
    if vim.fn.filereadable(dir .. "/node_modules/typescript/lib/tsserver.js") == 1 then
      return dir
    end
  end
  return nil
end

return {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
  },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    if fname == "" or not find_project_tsserver(fname) then
      return
    end
    -- tsconfig.json ahead of package.json and .git, so a package inside an nx
    -- monorepo roots at its own project rather than the repo top.
    on_dir(vim.fs.root(fname, { "tsconfig.json", "jsconfig.json", "package.json", ".git" }))
  end,
}
