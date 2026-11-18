-- Static Oracle SQL language server.
-- Schema catalog: ~/agent_projects/oracle-lsp/catalog/catalog.sqlite
-- Grammar: sqlglot Oracle dialect. No database connection.
local exe = vim.fn.exepath('oracle-lsp')
if exe == '' then
  exe = vim.fn.expand('~/.local/bin/oracle-lsp.exe')
end

return {
  cmd = {
    exe,
    '--catalog',
    vim.fn.expand('~/agent_projects/oracle-lsp/catalog/catalog.sqlite'),
  },
  filetypes = { 'sql' },
  root_markers = { '.git', '.sqlfluff' },
}
