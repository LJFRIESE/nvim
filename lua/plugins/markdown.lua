vim.pack.add({
  { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim' },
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
    -- Leave inline rendering to render-markdown; keep markview enabled so
    -- :Markview splitToggle works and stays in sync with the source buffer.
    modes = {},
    icon_provider = 'devicons',
    splitview_winopts = { split = 'right' },
  },
})

vim.keymap.set('n', '<leader>vm', '<cmd>Markview splitToggle<CR>', { desc = '[M]arkdown split preview' })
vim.keymap.set('n', '<leader>vr', '<cmd>RenderMarkdown toggle<CR>', { desc = '[R]ender markdown toggle' })
