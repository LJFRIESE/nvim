-- OpenCode integration. Needs the `opencode` CLI on PATH.
-- https://github.com/nickjvandyke/opencode.nvim
vim.pack.add({
    { src = 'https://github.com/nickjvandyke/opencode.nvim' },
    -- Stay on `main`: it targets OpenCode v2. Tagged releases are for v1.
})

---@type opencode.Opts
vim.g.opencode_opts = {
    -- Defaults: connect to the running daemon, or start `opencode` in a
    -- right-hand terminal split when none is found.
}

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
