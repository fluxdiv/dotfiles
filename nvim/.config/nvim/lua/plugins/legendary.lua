local legends = require('legend_registry')

-- Misc keymaps/commands/legendary functions set here,
-- plugin specific are set in their respective files
legends.functions({
  {
    function()
      vim.api.nvim_set_hl(0, "NonText", { link = "Whitespace" })
      vim.opt.list = true
    end,
    description = 'Enable whitespace characters',
  },
  {
    function()
      vim.opt.list = false
    end,
    description = 'Disable whitespace characters',
  },
})

legends.keymaps({
  {
    itemgroup = "Misc. Keymaps",
    icon = " Misc ",
    description = "Collection of Misc. Keymaps",
    keymaps = {
      {
        '<space><space>x',
        { n = 'ggVG:lua<CR>', v = ':lua<CR>' },
        filters = { ft = 'lua' },
        description = 'Quick run lua file / highlighted lua code',
      },
      { '<Leader>L', ':Legendary<CR>', description = 'Open Legendary' },
      {
        '<C-[>', '<Esc>:noh<CR>',
        mode = { 'n' },
        description = 'Clear search highlights on escape always'
      },
    }
  },
})

-- Which modes each 'char' includes
-- 'n': normal				
-- 'x':         visual, visual line, visual block
-- 'v':         visual, visual line, visual block, select
-- 's':                                            select
-- 'i': insert
-- 't': terminal
-- 'c': command-line
-- 'o': operator-pending


-- Remaps don't work in item groups
legends.keymaps({
  -- ========== Split Navigating ==============
  { '<Leader>h', '<C-W>h', mode = {'n'}, description = '<C-W>h' },
  { '<Leader>j', '<C-W>j', mode = {'n'}, description = '<C-W>j' },
  { '<Leader>k', '<C-W>k', mode = {'n'}, description = '<C-W>k' },
  { '<Leader>l', '<C-W>l', mode = {'n'}, description = '<C-W>l' },

  -- ========== Clipboard ====================
  { '<space>y', '"+ygv', mode = {'v'}, description = '"+ygv' },
  -- ========== Deleting Things ==============
  -- === text ===
  -- Delete to blackhole register instead of overwriting clipboard
  { 'd', '"_d', mode = { 'n', 'x' }, hide = true },
  { 'D', '"_D', mode = { 'n', 'x' }, hide = true },
  { 'x', '"_x', mode = { 'n', 'x' }, hide = true },
  { 'c', '"_c', mode = { 'n', 'x' }, hide = true },
  { 'C', '"_C', mode = { 'n', 'x' }, hide = true },
  -- {'<space>d', '"_d', mode = {'v','n'},},
  {
    '<space>dd', '"_dd', mode = {'v','n'},
    description = 'Delete to black hole instead of copying'
  },
  -- === harpoon tags ===
  -- ========== Diagnostics ===================
  -- trouble diagnostic list
  -- keymap.set('n', '<leader>q', vim.diagnostic.setloclist, {desc='Open diag list'})
  {
    '<Leader>fd', vim.diagnostic.goto_prev, mode = {'n'},
    description = 'Go to previous diagnostic message'
  },
  {
    '<Leader>fD', vim.diagnostic.goto_next, mode = {'n'},
    description = 'Go to next diagnostic message'
  },
  {
    '<Leader>e', vim.diagnostic.open_float, mode = {'n'},
    description = 'Open floating diagnostic message'
  },
  -- ============== Misc ================
  {
    '<Space>', '<Nop>', mode = {'n','v'}, opts = { silent = true }
  },
  {
    'k', "v:count == 0 ? 'gk' : 'k'", mode = {'n'}, opts = {expr = true, silent = true}
  },
  {
    'j', "v:count == 0 ? 'gj' : 'j'", mode = {'n'}, opts = {expr = true, silent = true}
  },
  {
    '<S-c>',
    function()
      -- local utils = require('utils')
      local buf = vim.api.nvim_get_current_buf()
      -- srow is start selection line, erow is end selection line
      local _, srow, scol = unpack(vim.fn.getpos('v'))
      local _, erow, ecol = unpack(vim.fn.getpos('.'))
      -- utils.toast_log("", 3000, "srow:" .. srow .. "scol:" .. scol)
      -- utils.toast_log("", 3000, "erow:" .. erow .. "ecol:" .. ecol)

      local lines

      if srow > erow then
        lines = vim.api.nvim_buf_get_lines(0, erow - 1, srow, true)
      else
        lines = vim.api.nvim_buf_get_lines(0, srow - 1, erow, true)
      end
      -- for idx, line in ipairs(lines) do
      -- end
      vim.api.nvim_buf_set_lines(buf, erow, erow, false, lines)
    end,
    mode = {'v'},
    opts = { noremap = true, silent = true },
    description = "duplicate highlighted text",
    hide = true
  },
  {
    'J',
    function()
      -- Step 1: do the normal join
      vim.cmd.normal({ args = { "J" }, bang = true })

      -- Step 2: loop while whitespace under cursor
      while true do
        local col = vim.fn.col(".")
        local line = vim.fn.getline(".")
        if col > #line then break end  -- at end of line

        local char = line:sub(col, col)
        if char:match("%s") then
          vim.cmd.normal({ args = { "x" }, bang = true }) -- delete whitespace
        else
          break
        end
      end
    end,
    mode = { 'n' },
    opts = { noremap = true, silent = true },
    description = "Join Lines but remove inserted space",
    hide = true
  }
})

return {
  {
    'mrjones2014/legendary.nvim',
    -- latest as of 2/12/2025
    version = 'v2.13.13',
    -- its recommended to load legendary.nvim before other plugins
    priority = 10000,
    lazy = false,
    -- sqlite is only needed if you want to use frecency sorting
    -- dependencies = { 'kkharji/sqlite.lua' }
    dependencies = {
      { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
      -- { "stevearc/dressing.nvim", opts = {} },
    },
    config = function()
      legends.setup({
        default_opts = {
          keymaps = { noremap = true, silent = true },
        },
        extensions = {
          -- automatically load keymaps from lazy.nvim's `keys` option
          lazy_nvim = true,
        },
      })
      require('legendary').setup({
        keymaps = legends.keymaps,
        commands = legends.commands,
        funcs = legends.functions,
        -- autocmds = {},
        -- load extensions
      })
    end,
  },
  {
    'stevearc/dressing.nvim',
    event = 'VeryLazy',
    config = function()
      require('dressing').setup({
        select = {
          get_config = function(opts)
            opts = opts or {}
            local cfg = {
              telescope = {
                layout_config = {
                  width = 120,
                  height = 25,
                },
              },
            }
            if opts.kind == 'legendary.nvim' then
              cfg.telescope.sorter = require('telescope.sorters').fuzzy_with_index_bias({})
            elseif opts.prompt == 'Select process: ' then
              -- nvim-dap process picker needs extra width to see full process names
              cfg.telescope.layout_config = {
                width = vim.o.columns - 4,
                height = 50,
              }
            end
            return cfg
          end,
        },
      })
    end,
  },
}
