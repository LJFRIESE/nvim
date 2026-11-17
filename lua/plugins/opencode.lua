-- OpenCode integration. Needs the `opencode` CLI on PATH.
-- https://github.com/nickjvandyke/opencode.nvim
vim.pack.add({
    { src = 'https://github.com/nickjvandyke/opencode.nvim' },
    -- Stay on `main`: it targets OpenCode v2. Tagged releases are for v1.
})

-- A table (not a string) is required: a string is run through `vim.o.shell`,
-- and here that is zsh invoked with cmd.exe's `/s /c`, which fails with
-- "can't open input file: /s" and exits 127 before the TUI appears.
-- `--continue` resumes the newest session for the current directory, which is
-- the exact session opencode.nvim targets via resolve_session(). Without it the
-- panel can sit on a different session and Ask's prompts never surface there.
local opencode_cmd = { vim.fn.exepath('opencode.exe'), '--continue' }
---@type snacks.terminal.Opts
local snacks_terminal_opts = {
    win = {
        position = 'right',
        enter = false,
    },
}

---@type opencode.Opts
vim.g.opencode_opts = {
    -- Show replies in a right-hand terminal TUI when no daemon is running.
    server = {
        start = function()
            require('snacks.terminal').open(opencode_cmd, snacks_terminal_opts)
        end,
    },
}

-- Must come after vim.g.opencode_opts: config.lua reads that global once when
-- it first loads. The Ask box is prefilled with `@this: `, which pops the
-- plugin's context completion menu. Snacks' default <CR> runs `cmp_accept`
-- first and returns early while that menu is open, so Enter accepts a
-- completion instead of submitting. Make Enter submit; use <Tab> to pick one.
-- Edit the module directly: vim.g cannot hold a key spec's numeric entries.
require('opencode.config').opts.ask.snacks.win.keys.i_cr = {
    '<cr>', 'confirm', mode = { 'i', 'n' }, expr = true, desc = 'submit',
}

-- The plugin builds every request with a hardcoded `curl` argv. Here that
-- resolves to MSYS2's curl, which rewrites the doubled backslashes in a JSON
-- body (`\\` -> `\`) when the body is passed inline via jobstart. `@this:`
-- context contains a Windows path, so the body becomes invalid JSON (`\U`,
-- `\t`) and the server returns 400 — the prompt never reaches the session.
-- Swap in the native Windows curl for the plugin's requests only; it preserves
-- the bytes. Verified: native curl via jobstart returns 200 for the same body.
local Server = require('opencode.server')
local orig_curl = Server.curl
local native_curl = 'C:/Windows/System32/curl.exe'
function Server:curl(...)
    local orig_jobstart = vim.fn.jobstart
    vim.fn.jobstart = function(cmd, opts)
        if type(cmd) == 'table' and cmd[1] == 'curl' then
            local native = vim.deepcopy(cmd)
            native[1] = native_curl
            return orig_jobstart(native, opts)
        end
        return orig_jobstart(cmd, opts)
    end
    local ok, result = pcall(orig_curl, self, ...)
    vim.fn.jobstart = orig_jobstart
    if not ok then
        error(result)
    end
    return result
end

-- Toggle the OpenCode TUI. `<C-.>` isn't sent by every terminal, so there is
-- also a leader mapping; leader is deliberately absent from terminal mode to
-- avoid input delay while typing in the TUI.
vim.keymap.set({ 'n', 't' }, '<C-.>', function()
    require('snacks.terminal').toggle(opencode_cmd, snacks_terminal_opts)
end, { desc = 'Toggle OpenCode terminal' })
vim.keymap.set('n', '<leader>at', function()
    require('snacks.terminal').toggle(opencode_cmd, snacks_terminal_opts)
end, { desc = '[T]oggle OpenCode terminal' })

-- Reveal the terminal TUI when the agent starts working on a prompt.
vim.api.nvim_create_autocmd('User', {
    pattern = { 'OpencodeEvent:session.execution.started' },
    callback = function()
        local win = require('snacks.terminal').get(opencode_cmd, { create = false })
        if win then
            win:show()
        end
    end,
})

-- Ask about the selection/cursor, or pick a built-in prompt.
vim.keymap.set({ 'n', 'x' }, '<leader>aa', function()
    require('opencode').ask('@this: ')
end, { desc = '[A]sk OpenCode about @this' })

vim.keymap.set({ 'n', 'x' }, '<leader>as', function()
    require('opencode').select()
end, { desc = '[S]elect OpenCode prompt' })

-- Send a visual range, or the current line, as context.
vim.keymap.set({ 'n', 'x' }, 'go', function()
    return require('opencode').operator('@this')
end, { desc = 'Send range to OpenCode', expr = true })

vim.keymap.set('n', 'goo', function()
    return require('opencode').operator('@this') .. '_'
end, { desc = 'Send line to OpenCode', expr = true })
