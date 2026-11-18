
local servers = {
  markdown_oxide = {
    filetypes = { 'markdown' }, --'quarto' },
    server_capabilities = {
      workspace = {
        didChangeWatchedFiles = {
          dynamicRegistration = true,
        },
      },
    },
  },
  ruff = {
    filetypes = { 'python' },
  },
  -- SQL is served by oracle-lsp. See lsp/oracle.lua.
  -- (sqls is dead: no binary, no config.yml; left disabled.)
  -- marksman = {
  --   filetypes = { 'quarto' },
  --   root_dir = util.root_pattern('.git', '.marksman.toml', '_quarto.yml'),
  -- },
  -- r_language_server = {
  --   server_capabilities = {
  --     workspace = {
  --       didChangeWatchedFiles = {
  --         dynamicRegistration = false, -- stops quarto preview fighting with nvim
  --       },
  --     },
  --   },
  --   settings = {
  --     r = {
  --       flags = lsp_flags,
  --       lsp = {
  --         rich_documentation = false,
  --       },
  --     },
  --   },
  -- },
  lua_ls = {
    settings = {
      Lua = {
        diagnostics = { disable = { 'missing-parameter', 'missing-fields' }, globals = { 'vim' } },
      },
    },
  },
}
