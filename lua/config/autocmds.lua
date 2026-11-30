vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('ljfriese/pack', {}),
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == 'nvim-treesitter' and kind == 'update' then
            if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
            if vim.fn.executable('tree-sitter') == 1 then
                vim.cmd('TSUpdate')
            end
        end
    end
})

-- Don't auto-wrap comments and don't insert comment leader after hitting 'o'
-- If don't do this on `FileType`, this keeps reappearing due to being set in
-- filetype plugins.
-- Use 'q' to close special buffer types. '' catches a lot of transient plugin windows.
vim.api.nvim_create_autocmd({ 'FileType' }, {
    group = vim.api.nvim_create_augroup('ljfriese/close_with_q', {}),
    desc = 'Close with <q>',
    pattern = {
        '',
        'help',
        'fugitive',
        'checkhealth',
        'vim',
        'git',
        'help',
        'man',
        'qf',
        'scratch',
    },
    callback = function(args)
        if args.match ~= 'help' or not vim.bo[args.buf].modifiable then
            vim.keymap.set('n', 'q', '<cmd>quit<cr>', { buffer = args.buf })
        end
    end,
})

-- This was something about plugins/ftplugin files overwriting things... Necessary?
--vim.api.nvim_create_autocmd('FileType', {
--    group = vim.api.nvim_create_augroup('ljfriese/formatting', {}),
--    pattern = '*',
--    callback = function()
--        vim.cmd('setlocal formatoptions-=c formatoptions-=o')
--    end,
--    desc = [[Ensure proper 'formatoptions']],
--})

-- Search for word under cursor
vim.api.nvim_create_autocmd({ 'BufWritePre' }, {
    desc = 'Trim trailing whitespace',
    group = vim.api.nvim_create_augroup('ljfriese/yanking', {}),
    pattern = '*',
    callback = function(args)
        if vim.bo[args.buf].buftype ~= '' then
            return
        end
        pcall(vim.cmd, 'silent! %s/\\s\\+$//e')
    end,
})

vim.api.nvim_create_autocmd('BufReadPost', {
    group = vim.api.nvim_create_augroup('ljfriese/last_location', {}),
    desc = 'Go to the last location when opening a buffer',
    callback = function(args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local line_count = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 0 and mark[1] <= line_count then
            vim.cmd 'normal! g`"zz'
        end
    end,
})

-- Highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
    group = vim.api.nvim_create_augroup('ljfriese/yanking', {}),
    pattern = '*',
    callback = function()
        vim.hl.on_yank({
            higroup = 'IncSearch',
            timeout = 100,
        })
    end,
})

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('ljfriese/lsp', {}),
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client:supports_method('textDocument/foldingRange') then
            local win = vim.api.nvim_get_current_win()
            vim.api.nvim_win_set_option(win, 'foldexpr', 'v:lua.vim.lsp.foldexpr()')
        end
    end,
})


-- Mixed line endings: a single LF-only line makes Neovim read a CRLF file as
-- 'unix', so every remaining CR shows up as ^M. Strip the stray CRs and pick
-- the format the majority of lines use, without dirtying the buffer.
vim.api.nvim_create_autocmd('BufReadPost', {
    group = vim.api.nvim_create_augroup('ljfriese/mixed_eol', {}),
    desc = 'Normalise mixed line endings',
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].binary or vim.bo[buf].buftype ~= '' then return end
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        if #lines == 0 then return end
        local cr = 0
        for _, l in ipairs(lines) do
            if l:sub(-1) == '\r' then cr = cr + 1 end
        end
        if cr == 0 or cr == #lines then return end -- uniform, leave alone
        local dos = cr * 2 > #lines
        for i, l in ipairs(lines) do
            lines[i] = (l:gsub('\r$', ''))
        end
        -- Keep the heal out of the undo tree so `u` cannot bring the ^M back.
        local undolevels = vim.bo[buf].undolevels
        vim.bo[buf].undolevels = -1
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].undolevels = undolevels
        vim.bo[buf].fileformat = dos and 'dos' or 'unix'
        vim.bo[buf].modified = false -- the ^M was never user intent
    end,
})

--- Center when inserting
vim.api.nvim_create_autocmd('InsertEnter', {
    group = vim.api.nvim_create_augroup('ljfriese/insert', {}),
    callback = function()
        local debounce = 8
        if vim.fn.abs(vim.fn.line('.') - math.floor(vim.fn.line('w0') + vim.fn.winheight(0) / 2)) >= debounce then
            vim.cmd('norm! zz')
        end
    end,
})


