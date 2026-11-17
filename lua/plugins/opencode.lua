-- OpenCode integration. Needs the `opencode` CLI on PATH.
-- https://github.com/nickjvandyke/opencode.nvim
vim.pack.add({
    { src = 'https://github.com/nickjvandyke/opencode.nvim' },
    -- Stay on `main`: it targets OpenCode v2. Tagged releases are for v1.
})

-- A table (not a string) is required: a string is run through `vim.o.shell`,
-- and here that is zsh invoked with cmd.exe's `/s /c`, which fails with
-- "can't open input file: /s" and exits 127 before the TUI appears.
local opencode_cmd = { vim.fn.exepath('opencode.exe') }

-- Snacks keys terminals by cmd + cwd, so capture the directory on every call
-- instead of once at startup. This keeps the terminal's identity in step with
-- nvim's cwd as mini.misc's auto-root (or :cd) moves it. Passing cwd explicitly
-- also stores it in `b:snacks_terminal.cwd` so we can spot stale terminals.
---@return snacks.terminal.Opts
local function opencode_terminal_opts()
    return {
        cwd = vim.fn.getcwd(),
        win = {
            position = 'right',
            enter = false,
        },
    }
end

---@type opencode.Opts
vim.g.opencode_opts = {
    -- Show replies in a right-hand terminal TUI when no daemon is running.
    server = {
        start = function()
            require('snacks.terminal').open(opencode_cmd, opencode_terminal_opts())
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

-- A TUI stays attached to the session for the directory it was launched in,
-- but opencode.nvim resolves prompts against nvim's *current* directory.
-- mini.misc's auto-root changes cwd when a file from another repo opens, so
-- hide any OpenCode terminal from a different directory on every cwd change;
-- otherwise the old panel keeps showing a session Ask never posts to.
vim.api.nvim_create_autocmd('DirChanged', {
    callback = function()
        local cwd = vim.fn.getcwd()
        for _, term in ipairs(require('snacks.terminal').list()) do
            if term.buf and term:buf_valid() then
                local meta = vim.b[term.buf].snacks_terminal
                if meta and vim.deep_equal(meta.cmd, opencode_cmd)
                    and (not meta.cwd or meta.cwd ~= cwd) then
                    term:hide() -- hides the window, keeps the TUI job/session
                end
            end
        end
    end,
})

-- Make sure a TUI exists for the current directory before a prompt is sent;
-- replies only surface in the panel that shares the session's directory.
-- Called when the Ask/Select UI opens, while the prompt is being composed, so
-- the new opencode process has time to register its session before submit.
local function ensure_opencode_terminal()
    local term = require('snacks.terminal').get(opencode_cmd, opencode_terminal_opts())
    if term and not term:valid() then
        term:show()
    end
end

-- Toggle the OpenCode TUI. `<C-.>` isn't sent by every terminal, so there is
-- also a leader mapping; leader is deliberately absent from terminal mode to
-- avoid input delay while typing in the TUI.
vim.keymap.set({ 'n', 't' }, '<C-.>', function()
    require('snacks.terminal').toggle(opencode_cmd, opencode_terminal_opts())
end, { desc = 'Toggle OpenCode terminal' })
vim.keymap.set('n', '<leader>at', function()
    require('snacks.terminal').toggle(opencode_cmd, opencode_terminal_opts())
end, { desc = '[T]oggle OpenCode terminal' })

-- Reveal the terminal TUI when the agent starts working on a prompt.
vim.api.nvim_create_autocmd('User', {
    pattern = { 'OpencodeEvent:session.execution.started' },
    callback = function()
        local win = require('snacks.terminal').get(opencode_cmd, {
            create = false,
            cwd = vim.fn.getcwd(),
        })
        if win then
            win:show()
        end
    end,
})

-- Ask about the selection/cursor, or pick a built-in prompt.
vim.keymap.set({ 'n', 'x' }, '<leader>aa', function()
    ensure_opencode_terminal()
    require('opencode').ask('@this: ')
end, { desc = '[A]sk OpenCode about @this' })

vim.keymap.set({ 'n', 'x' }, '<leader>as', function()
    ensure_opencode_terminal()
    require('opencode').select()
end, { desc = '[S]elect OpenCode prompt' })

-- Send a visual range, or the current line, as context.
vim.keymap.set({ 'n', 'x' }, 'go', function()
    return require('opencode').operator('@this')
end, { desc = 'Send range to OpenCode', expr = true })

vim.keymap.set('n', 'goo', function()
    return require('opencode').operator('@this') .. '_'
end, { desc = 'Send line to OpenCode', expr = true })
