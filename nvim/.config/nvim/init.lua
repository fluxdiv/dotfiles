-- use Neovim's experimental Lua module loader that does byte-caching of Lua modules
vim.loader.enable()

-- Set <space> as the leader key, must happen before plugins are required
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- using vimcmd to get around limitation of user cmds starting with lowercase letter
vim.cmd('cnoreabbrev hsp split')

-- Only show 1 global status line
-- vim.o.laststatus = 3
-- make cmdline & status line share same line
vim.opt.cmdheight = 0

-- Make scrolling always have 10 lines between cursor and top/bottom of window
vim.o.scrolloff = 10

-- Set `listchars` for visible whitespaces, tabs, etc.
vim.opt.listchars = {
  space = '·',
  -- tab = '→ ',
  tab = '▸ ',
  eol = '↲',
  trail = '·',
}

vim.opt.termguicolors = true

-- Vertical splits opened to right automatically
vim.o.splitright = true

-- Set highlight on search
-- vim.o.hlsearch = false

-- Make line numbers default
vim.wo.number = true
vim.wo.rnu = true

-- Enable mouse mode
vim.o.mouse = 'a'

-- Enable break indent
vim.o.breakindent = true

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching unless \C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.wo.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250
vim.o.timeout = true
vim.o.timeoutlen = 300

-- Disable vim-sleuth heuristics for C and C++ files
vim.g.sleuth_c_heuristics = 0
vim.g.sleuth_cpp_heuristics = 0

-- Sync clipboard between OS and Neovim.
--  Remove 'unnamedplus' to keep OS and neovim clipboards independent
vim.o.clipboard = 'unnamedplus'
vim.g.clipboard = 'wl-copy'
-- solution for clipboard on wsl :help clipboard-wsl
-- vim.cmd [[
-- let g:clipboard = {
--     \ 'name': 'WslClipboard',
--     \ 'copy': {
--     \     '+': 'clip.exe',
--     \     '*': 'clip.exe',
--     \ },
--     \ 'paste': {
--     \     '+': 'wl-paste -n',
--     \     '*': 'wl-paste -n',
--     \ },
--     \ 'cache_enabled': 0
-- \ }
-- ]]

-- local border = {
--   {"╭", "FloatBorder"}, {"─", "FloatBorder"}, {"╮", "FloatBorder"},
--   {"│", "FloatBorder"}, {"╯", "FloatBorder"}, {"─", "FloatBorder"},
--   {"╰", "FloatBorder"}, {"│", "FloatBorder"},
-- }
local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  opts.border = opts.border or "rounded"
  return orig_util_open_floating_preview(contents, syntax, opts, ...)
end

-- :help vim.highlight.on_yank()
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.hl_op()
  end,
  group = highlight_group,
  pattern = '*',
})

-- Install package manager | :help lazy.nvim.txt | https://github.com/folke/lazy.nvim
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  -- Detect tabstop and shiftwidth automatically
  'tpope/vim-sleuth',
  {
    "folke/lazydev.nvim",
    ft = "lua", -- only load on lua files
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
  {
    "j-hui/fidget.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "rcarriga/nvim-notify",
    config = function()
      require('notify').setup({
        stages = "static",
        merge_duplicates = true
      })
    end,
  },
  {
    -- Add indentation guides even on blank lines
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    opts = {
      scope = {
        show_start = false,
        show_end = false,
      }
    },
  },
  {
    import = 'plugins'
  },
})

-- `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
