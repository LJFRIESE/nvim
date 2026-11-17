-- One mini.sessions session per git repo. The session follows cwd changes, so
-- opening a file in another repo (via mini.misc's auto-root) or using :cd
-- switches to that repo's session.

local MiniSessions = require('mini.sessions')

local M = {}

local ready = false
local switching = false

local function repo_name()
  local root = vim.fs.root(vim.fn.getcwd(), '.git')
  if root == nil then return nil end
  return vim.fs.basename(root)
end

local function current_name()
  local this_session = vim.fs.normalize(vim.v.this_session)
  if this_session == '' then return nil end
  return vim.fs.basename(this_session)
end

-- Mirrors mini.sessions' internal guard: only auto-read a session when Neovim
-- was opened without being asked to show something else.
local function is_something_shown()
  if vim.fn.argc() > 0 then return true end

  local listed = vim.tbl_filter(function(buf) return vim.fn.buflisted(buf) == 1 end, vim.api.nvim_list_bufs())
  if #listed > 1 then return true end
  if vim.bo.filetype ~= '' then return true end

  local n_lines = vim.api.nvim_buf_line_count(0)
  if n_lines > 1 then return true end
  local first_line = vim.api.nvim_buf_get_lines(0, 0, 1, true)[1]
  if first_line and string.len(first_line) > 0 then return true end

  return false
end

local function sync_session(startup)
  if switching then return end

  local name = repo_name()
  if name == nil then
    -- Outside a git repo: keep mini.sessions' default behaviour at startup
    -- (local Session.vim if present, else latest written global session). On a
    -- cwd change, leave the current session alone.
    if startup then MiniSessions.read() end
    return
  end

  if name == current_name() then return end

  -- Sourcing a session runs `cd`, which fires DirChanged again; the flag keeps
  -- that from re-entering this function mid-switch.
  switching = true
  local ok, err = pcall(function()
    if MiniSessions.detected[name] ~= nil then
      -- read() autowrites the outgoing session, then loads the new one.
      MiniSessions.read(name)
    else
      -- No session for this repo yet: save the outgoing one, then bind a new
      -- one without wiping buffers.
      if vim.v.this_session ~= '' then
        MiniSessions.write(nil, { force = true, verbose = false })
      end
      MiniSessions.write(name, { verbose = false })
    end
  end)
  switching = false

  if not ok then vim.notify(err, vim.log.levels.WARN) end
end

function M.setup()
  local group = vim.api.nvim_create_augroup('PerRepoSessions', {})

  vim.api.nvim_create_autocmd('VimEnter', {
    group = group,
    nested = true,
    once = true,
    callback = function()
      if not is_something_shown() then sync_session(true) end
      ready = true
    end,
    desc = 'Read the session for the current git repo',
  })

  vim.api.nvim_create_autocmd('DirChanged', {
    group = group,
    callback = function()
      if ready then sync_session(false) end
    end,
    desc = 'Switch session when the current git repo changes',
  })
end

return M
