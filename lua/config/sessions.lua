-- One mini.sessions session per git repo. This module only acts when
-- `M.enter()` is called from a mapping: it never reads, writes, or changes
-- directory on its own. An explicit project directory can be passed when the
-- current buffer is not in the selected project (the projects picker).

local MiniSessions = require('mini.sessions')

local M = {}

local function project_root()
  -- Prefer the current buffer's repo so the mapping works even when the
  -- working directory is somewhere else; fall back to cwd for unnamed buffers.
  local name = vim.api.nvim_buf_get_name(0)
  local root = name ~= '' and vim.fs.root(vim.fs.dirname(name), '.git') or nil
  return root or vim.fs.root(vim.fn.getcwd(), '.git')
end

local function unsaved_buffers()
  return vim.tbl_filter(
    function(buf) return vim.bo[buf].modified and vim.bo[buf].buflisted end,
    vim.api.nvim_list_bufs()
  )
end

function M.enter(directory)
  local root = directory and vim.fs.normalize(directory) or project_root()
  if root == nil then
    vim.notify('Not inside a git repository; nothing to load.', vim.log.levels.WARN)
    return
  end
  root = vim.fs.normalize(root)

  local name = vim.fs.basename(root)

  if vim.fs.basename(vim.v.this_session) == name then
    if vim.fs.normalize(vim.fn.getcwd()) ~= root then vim.fn.chdir(root) end
    vim.notify('Already in session ' .. name, vim.log.levels.INFO)
    return
  end

  if MiniSessions.detected[name] == nil then
    -- First visit: create the session from the project root so that reading
    -- it later restores both the buffers and the directory.
    vim.fn.chdir(root)
    if vim.v.this_session ~= '' then
      pcall(MiniSessions.write, nil, { force = true, verbose = false })
    end
    local ok, err = pcall(MiniSessions.write, name, { verbose = false })
    if ok then
      vim.notify('Created session ' .. name, vim.log.levels.INFO)
    else
      vim.notify(err, vim.log.levels.ERROR)
    end
    return
  end

  local force = false
  if #unsaved_buffers() > 0 then
    local choice = vim.fn.confirm(
      'Discard unsaved buffers and enter session ' .. name .. '?',
      '&Yes\n&No',
      2
    )
    if choice ~= 1 then return end
    force = true
  end

  local ok, err = pcall(MiniSessions.read, name, { force = force })
  if not ok then
    vim.notify(err, vim.log.levels.ERROR)
    return
  end

  -- Older sessions can carry a stale `cd` written while another repo was cwd.
  -- A project session must leave the editor in that project.
  if vim.fs.normalize(vim.fn.getcwd()) ~= root then
    vim.fn.chdir(root)
  end
end

return M
