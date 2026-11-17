vim.pack.add({
  { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim', version = 'v8.14.0' },
  { src = 'https://github.com/OXY2DEV/markview.nvim' },
})

-- Inline rendering. markview handles the on-demand split preview; its own
-- inline preview is disabled below so the two plugins don't fight over the
-- same buffer.
require('render-markdown').setup({
  heading = {
    enabled = true,
    render_modes = true,
    sign = true,
    icons = { '󰲡 ', '󰲣 ', '󰲥 ', '󰲧 ', '󰲩 ', '󰲫 ' },
    position = 'overlay',
    signs = { '󰫎 ' },
    width = 'full',
    left_margin = 0,
    left_pad = 0,
    right_pad = 0,
    min_width = 0,
    border = false,
    backgrounds = {
      'RenderMarkdownH1Bg', 'RenderMarkdownH2Bg', 'RenderMarkdownH3Bg',
      'RenderMarkdownH4Bg', 'RenderMarkdownH5Bg', 'RenderMarkdownH6Bg',
    },
    foregrounds = {
      'RenderMarkdownH1', 'RenderMarkdownH2', 'RenderMarkdownH3',
      'RenderMarkdownH4', 'RenderMarkdownH5', 'RenderMarkdownH6',
    },
  },
  code = {
    enabled = true,
    render_modes = true,
    sign = true,
    style = 'full',
    position = 'left',
    language_pad = 0,
    language_name = true,
    disable_background = { 'diff' },
    width = 'full',
    left_margin = 0,
    left_pad = 0,
    right_pad = 0,
    min_width = 0,
    border = 'thin',
    above = '▄',
    below = '▀',
    highlight = 'RenderMarkdownCode',
    highlight_inline = 'RenderMarkdownCodeInline',
  },
  checkbox = {
    enabled = true,
    render_modes = true,
    unchecked = { icon = '󰄱 ', highlight = 'RenderMarkdownUnchecked' },
    checked = { icon = '󰱒 ', highlight = 'RenderMarkdownChecked' },
    custom = {
      todo = { raw = '[-]', rendered = '󰗡 Todo', highlight = 'RenderMarkdownTodo' },
    },
  },
  pipe_table = {
    enabled = true,
    render_modes = true,
    preset = 'none',
    style = 'full',
    cell = 'padded',
    padding = 1,
    border = {
      '┌', '┬', '┐', '├', '┼', '┤', '└', '┴', '┘', '│', '─',
    },
  },
  callout = {
    note = { raw = '[!NOTE]', rendered = '󰋽 Note', highlight = 'RenderMarkdownInfo' },
    tip = { raw = '[!TIP]', rendered = '󰌶 Tip', highlight = 'RenderMarkdownSuccess' },
    warning = { raw = '[!WARNING]', rendered = '󰀪 Warning', highlight = 'RenderMarkdownWarn' },
    caution = { raw = '[!CAUTION]', rendered = '󰳦 Caution', highlight = 'RenderMarkdownError' },
    -- Obsidian-style callouts
    todo = { raw = '[!TODO]', rendered = '󰗡 Todo', highlight = 'RenderMarkdownInfo' },
  },
  -- markview's splitview preview is a scratch (nofile) buffer with filetype
  -- markdown; don't render it a second time here.
  overrides = {
    buftype = { nofile = { enabled = false } },
  },
})

require('markview').setup({
  preview = {
    -- Splitview only: `modes = {}` is not enough. markview renders inline on
    -- buffer attach regardless of `modes`, and its on_attach sets
    -- conceallevel = 3, which hides the leading `#` of headings.
    -- `splitToggle` renders its scratch buffer with enable = true explicitly,
    -- so splitview still works with preview disabled here.
    enable = false,
    icon_provider = 'devicons',
    splitview_winopts = { split = 'right' },
  },
})

-- The split shows a raw source on the left and the rendered preview on the
-- right. Save the source's inline render state so closing the split restores
-- it exactly, even if <leader>vr had already turned rendering off.
local saved_render = {}
local group = vim.api.nvim_create_augroup('MarkdownSplitView', { clear = true })

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MarkviewSplitviewOpen',
  callback = function(args)
    local src = args.data.source
    if not src or not vim.api.nvim_buf_is_valid(src) then
      return
    end
    saved_render[src] = require('render-markdown.state').get(src).enabled
    require('render-markdown.core.manager').set_buf(src, false)
  end,
})

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MarkviewSplitviewClose',
  callback = function(args)
    local src = args.data.source
    if not src or not vim.api.nvim_buf_is_valid(src) then
      return
    end
    local enabled = saved_render[src]
    saved_render[src] = nil
    if enabled ~= nil then
      require('render-markdown.core.manager').set_buf(src, enabled)
    end
  end,
})

vim.keymap.set('n', '<leader>vm', '<cmd>Markview splitToggle<CR>', { desc = '[M]arkdown split preview' })
vim.keymap.set('n', '<leader>vr', '<cmd>RenderMarkdown toggle<CR>', { desc = '[R]ender markdown toggle' })
