-- ============= Terminal related plugins =============
-- term-edit.nvim
-- toggleterm.nvim
-- ========================================
--
-- In terminal mode, use esc & ctrl-[ to return to normal mode
vim.keymap.set('t', '<esc>', [[<C-\><C-n>]])
vim.keymap.set('t', '<C-[>', [[<C-\><C-n>]])

return {
  {
    'chomosuke/term-edit.nvim',
    -- event = 'TermOpen',
    version = '1.4',
    config = function()
      require('term-edit').setup({
        prompt_end = {'└─> ', '%$ ' },
        debug = false,
        feedkeys_delay = 2,
        -- For more examples and detailed explaination, see :h term-edit.mapping
        mapping = {
          -- mode = {
          --     lhs = new_lhs
          -- }
          n --[[normal mode]] = {
            s = false -- disable remap of s
          },
          -- x --[[visual mode]] = {
          --   D = 'd' -- not what I want, remaps normal visual selection delete too
          -- }
          -- visual line mode doesnt work
          -- V --[[should be visual line mode]] = {
          --   D = 'd'
          -- }
        },

        -- If this function returns true, term-edit.nvim will use up and down arrow
        -- to move the cursor as well as left and right arrow.
        -- It will be called before terminal mode is entered and the cursor is moved.
        use_up_down_arrows = function()
          return false
        end,
        -- Set this to change the register that term-edit uses for yank and put.
        default_reg = '"',
      })
    end
  },
  {
    'akinsho/toggleterm.nvim',
    version = "*",
    -- config = true
    config = function()
      -- Toggleterm
      require("toggleterm").setup({
        -- hide_numbers = true,
        -- Remap the key to open & close terminal
        open_mapping = [[tt]],
        -- open_mapping = [[<c-\>]]
        -- open/close mapping disabled when editor is in insert mode
        insert_mappings = false,
        -- open/close mapping disabled when terminal is in insert mode (terminal mode)
        terminal_mappings = false,
        start_in_insert = false,
        shell = "/usr/bin/fish",
      })

      -- vim.api.nvim_create_user_command('Term', 'ToggleTerm', {})
      function _G.set_toggleterm_keymaps()
        local opts = { buffer = 0 }
        vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
        vim.keymap.set('t', '<C-[>', [[<C-\><C-n>]], opts)
      end

      -- vim.cmd('autocmd! TermOpen term://* lua set_toggleterm_keymaps()')
      vim.cmd('autocmd! TermOpen term://*toggleterm#* lua set_toggleterm_keymaps()')

      vim.api.nvim_create_autocmd({"TermOpen", "TermEnter", "BufEnter"}, {
        pattern = { "term://*" },
        callback = function()
          vim.wo.relativenumber	= false
          vim.wo.number			= false
          vim.o.signcolumn		= "no"
          vim.cmd([[ startinsert ]])
        end,
      })

      -- -- if you only want these mappings for toggle term use term://*toggleterm#* instead
      -- vim.cmd('autocmd! TermOpen term://*toggleterm#* lua set_terminal_keymaps()')
    end,
  }
}
