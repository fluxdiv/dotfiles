-- local legends = require('legend_registry')
--
-- legends.keymaps({
--   {
--     '<Leader>s?',
--     require('telescope.builtin').oldfiles,
--     mode = {'n'},
--     description = "SEARCH | Recent Files",
--   },
-- })

return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    dependencies = {
      {
        'nvim-treesitter/nvim-treesitter-textobjects',
        branch = 'main',
      },
    },
    config = function()
      -- Install language parsers
      require('nvim-treesitter').install({
        'c', 'cpp', 'go', 'lua', 'python',
        'rust', 'tsx', 'typescript', 'vimdoc',
        'vim', 'fish', 'markdown', 'markdown_inline',
      })

      local utils = require('utils')

      -- Enable highlighting and indentation
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup(
          'CustomTreesitter', { clear = true }
        ),
        pattern = {
          'c', 'cpp', 'go', 'lua', 'python',
          'rust', 'typescriptreact', 'typescript',
          'help', 'vim', 'fish', 'markdown',
        },
        callback = function()
          vim.treesitter.start()
          vim.bo.indentexpr =
            "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })

      -- Incremental selection (native Neovim 0.12)
      vim.keymap.set('n', '<M-i>', 'van', { remap = true })
      vim.keymap.set('x', '<M-i>', 'an', { remap = true })
      vim.keymap.set('x', '<M-e>', 'in', { remap = true })

      -- Alternative bindings
      -- vim.keymap.set('n', '<C-Space>', 'van', { remap = true })
      -- vim.keymap.set('x', '<C-Space>', 'an', { remap = true })
      -- vim.keymap.set('x', '<M-t>', 'an', { remap = true })
      -- vim.keymap.set('x', '<M-Space>', 'in', { remap = true })

      -- Legacy scope_incremental = '<C-s>'
      -- No direct native equivalent

      -- Textobject configuration
      require('nvim-treesitter-textobjects').setup({
        select = {
          -- Automatically jump forward to textobj, similar to targets.vim
          lookahead = true,
        },
        move = {
          -- Whether to set jumps in the jumplist
          set_jumps = true,
        },
      })

      local ts_select = require('nvim-treesitter-textobjects.select')
      local ts_move = require('nvim-treesitter-textobjects.move')
      local ts_swap = require('nvim-treesitter-textobjects.swap')

      -- Textobject selection
      local selections = {
        ['aa'] = '@parameter.outer',
        ['ia'] = '@parameter.inner',
        ['af'] = '@function.outer',
        ['if'] = '@function.inner',
        ['ac'] = '@class.outer',
        ['ic'] = '@class.inner',
      }

      for key, query in pairs(selections) do
        vim.keymap.set({ 'x', 'o' }, key, function()
          ts_select.select_textobject(query, 'textobjects')
        end)
      end

      -- Textobject movement
      local movements = {
        -- Next start
        [']m'] = { ts_move.goto_next_start, '@function.outer' },
        [']]'] = { ts_move.goto_next_start, '@class.outer' },
        -- ['<C-n>'] = { ts_move.goto_next_start, '@function.outer' },

        -- Next end
        [']M'] = { ts_move.goto_next_end, '@function.outer' },
        [']['] = { ts_move.goto_next_end, '@class.outer' },

        -- Previous start
        ['[m'] = { ts_move.goto_previous_start, '@function.outer' },
        ['[['] = { ts_move.goto_previous_start, '@class.outer' },
        -- ['<C-N>'] = { ts_move.goto_previous_start, '@function.outer' },

        -- Previous end
        ['[M'] = { ts_move.goto_previous_end, '@function.outer' },
        ['[]'] = { ts_move.goto_previous_end, '@class.outer' },
      }

      for key, movement in pairs(movements) do
        vim.keymap.set({ 'n', 'x', 'o' }, key, function()
          movement[1](movement[2], 'textobjects')
        end)
      end

      -- Textobject swapping
      local swaps = {
        ['<leader>a'] = { ts_swap.swap_next, '@parameter.inner' },
        ['<leader>A'] = { ts_swap.swap_previous, '@parameter.inner' },
      }

      for key, swap in pairs(swaps) do
        vim.keymap.set('n', key, function()
          swap[1](swap[2])
        end)
      end

      -- Function navigation with wrapping
      -- lol line 645 treesitter text objects:       goto_next_start = { 
      -- https://github.com/nvim-treesitter/nvim-treesitter-textobjects?tab=readme-ov-file#text-objects-move
      local function next_fn(down)
        -- set scrolloff max so search fn stays in center of screen when zipping around
        local osc = vim.opt.scrolloff:get()
        vim.opt.scrolloff = 999

        -- get current cursor position
        local before_pos = vim.api.nvim_win_get_cursor(0)

        local jump = down
          and ts_move.goto_next_start
          or ts_move.goto_previous_start

        jump('@function.outer', 'textobjects')

        -- cursor position after jumping
        local after_pos = vim.api.nvim_win_get_cursor(0)

        -- vim.notify("After pos: " .. vim.inspect(after_pos), vim.log.levels.ERROR)
        -- If cursor didn't move, loop file to opposite end
        if before_pos[1] == after_pos[1]
          and before_pos[2] == after_pos[2] then

          utils.toast_log("", 1000, "Looping function search")

          if down then
            vim.cmd("normal! gg")
          else
            vim.cmd("normal! G")
          end

          jump('@function.outer', 'textobjects')

        end

        vim.opt.scrolloff = osc
      end

      vim.keymap.set('n', '<M-f>', function()
        next_fn(true)
      end, { silent = true })

      vim.keymap.set('n', '<M-F>', function()
        next_fn(false)
      end, { silent = true })

    end,
  },
}
