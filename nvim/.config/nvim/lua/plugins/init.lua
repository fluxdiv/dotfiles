-- ============= Misc plugins =============
-- which-key.nvim
-- numToStr/Comment.nvim
-- mini.move
-- mini.splitjoin
-- ========================================

return {
  {
    -- Useful plugin to show you pending keybinds
    'folke/which-key.nvim',
    event = "VeryLazy",
    opts = {
      icons = {
        -- disable all icons
        mappings = false,
      },
      win = {
        no_overlap = true,
        width = math.floor(vim.o.columns * 0.25), -- 25% of screen width
        height = { min = vim.o.lines, max = vim.o.lines }, -- full screen height
        col = vim.o.columns - math.floor(vim.o.columns * 0.25), -- start at 75% of screen width
        row = 0, -- start from the top
        -- border = "none",
        border = "single",
        padding = { 1, 1 },
        title = true,
        -- title = "TEST",
        -- title_pos = "center",
        title_pos = "left",
        zindex = 1000,
        bo = {},
        wo = {},
      },
    }
  },
  {
    'numToStr/Comment.nvim',
    config = function ()
      require('Comment').setup({
        toggler = {
          line = 'gcc',
          block = 'gbc'
        },
        opleader = {
          line = 'gc',
          block = 'gb'
        }
      })
    end,
  },
  {
    -- highlight then <alt + hjkl> to move text in any direction
    'echasnovski/mini.move',
    verion = false,
    config = function()
      require('mini.move').setup({
        mappings = {
          line_left = '',
          line_right = '',
          line_down = '',
          line_up = '',
        }
      })
    end
  },
  {
    -- 'gp' to move args to each on their own line
    'echasnovski/mini.splitjoin',
    version = false,
    config = function ()
      require('mini.splitjoin').setup({
        mappings = {
          toggle = '<leader>sp',
        },
      })
    end
  },

}
