local legends = require('legend_registry')

legends.keymaps({
  {
    '<Leader>s?',
    require('telescope.builtin').oldfiles,
    mode = {'n'},
    description = "SEARCH | Recent Files",
  },
  {
    '<Leader><space>',
    require('telescope.builtin').buffers,
    mode = {'n'},
    description = "SEARCH | Open Buffers",
  },
  {
    '<Leader>sg',
    require('telescope.builtin').git_files,
    mode = {'n'},
    description = "SEARCH | Git Files",
  },
  {
    '<Leader>sh',
    require('telescope.builtin').help_tags,
    mode = {'n'},
    description = "SEARCH | Help",
  },
  {
    '<Leader>sw',
    require('telescope.builtin').grep_string,
    mode = {'n'},
    description = "SEARCH | Current Word",
  },
  {
    '<Leader>s/',
    require('telescope.builtin').live_grep,
    mode = {'n'},
    description = "SEARCH | Grep",
  },
  {
    '<Leader>sd',
    require('telescope.builtin').diagnostics,
    mode = {'n'},
    description = "SEARCH | Diagnostics",
  },
  {
    '<Leader>pla',
    require('telescope.builtin').planets,
    mode = {'n'},
    description = "wat",
  },
})

return {
  {
    -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    -- branch = '0.1.x',
    version = "*",
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      -- See `:help telescope` and `:help telescope.setup()`
      require('telescope').setup({
        defaults = {
          -- preview = {
          --   mime_hook = function(filepath, bufnr, opts)
          --     local hubble = require("hubble")
          --     hubble.hubble(filepath, bufnr, opts)
          --   end
          -- },
          initial_mode = 'normal',
          mappings = {
            i = {
              ['<C-u>'] = false,
              ['<C-d>'] = false,
              [',x'] = require('telescope.actions').select_horizontal,
              [',v'] = require('telescope.actions').select_vertical,
            },
            n = {
              [',x'] = require('telescope.actions').select_horizontal,
              [',v'] = require('telescope.actions').select_vertical,
              ["<C-[>"] = require("telescope.actions").close
            }
          },
          layout_strategy = 'horizontal',
          winblend = 15,
          -- winblend = 0,
          layout_config = {
            vertical = {
              width = 0.99,
              height = 0.99,
            },
            horizontal = {
              width = 0.9,
              height = 0.9,
              -- have file preview box take up 60%
              preview_width = 0.6,
              prompt = {
                winblend = 0
              }
            }
          }
        },
        pickers = {
          live_grep = {
            initial_mode = 'insert',
          },
          buffers = {
            sort_mru = true
          },
          find_files = {
            -- modify find command to include hidden files & ignore git ignore
            find_command = {
              "rg",
              "--no-ignore",
              "--hidden",
              "--files",
              "-g",
              "!**/node_modules/*",
              "-g",
              "!**/.git/*",
            },
          },
          -- diagnostics = {
          --
          -- },
        },
        extensions = {
          file_browser = {
            hijack_netrw = true,
            -- display_stat = { date = false, size = false, mode = false },
            display_stat = false,
            -- have broswer show hidden files & directories
            hidden = { file_browser = true, folder_browser = true },
            prompt_path = true,
          },
        },
      })
      -- -- Enable telescope fzf native, if installed
      -- pcall(require('telescope').load_extension, 'fzf')
      -- -- Load telescope file browser 
      -- require("telescope").load_extension "file_browser"
    end,
  },

  -- Fuzzy Finder Algorithm which requires local dependencies to be built.
  -- Only load if `make` is available. Make sure you have the system
  -- requirements installed.
  {
    'nvim-telescope/telescope-fzf-native.nvim',
    -- NOTE: If you are having trouble with this installation,
    --       refer to the README for telescope-fzf-native for more instructions.
    build = 'make',
    cond = function()
      return vim.fn.executable 'make' == 1
    end,
    config = function()
      -- Enable telescope fzf native, if installed
      pcall(require('telescope').load_extension, 'fzf')
    end,
  },
  {
    "nvim-telescope/telescope-file-browser.nvim",
    dependencies = {
      "nvim-telescope/telescope.nvim",
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons"
    },
    config = function()
      -- Load telescope file browser 
      require("telescope").load_extension("file_browser")
      -- set keymap for using file_browser
      vim.keymap.set('n', '<leader>sf', require('telescope').extensions.file_browser.file_browser, { desc = 'SEARCH | Files' })
    end,
  },
  -- {
  --   "OXY2DEV/markview.nvim",
  --   lazy = false,
  --   -- For `nvim-treesitter` users.
  --   priority = 49,
  --   config = function()
  --     local presets = require("markview.presets")
  --
  --     require("markview").setup({
  --       preview = {
  --         enable = true,
  --         filetypes = { "md" },
  --         ignore_buftypes = { "nofile" },
  --         -- ignore_previews = {},
  --         raw_previews = {},
  --         modes = { "n", "no", "c" },
  --         hybrid_modes = {},
  --         debounce = 50,
  --         draw_range = { vim.o.lines, vim.o.lines },
  --         edit_range = { 1, 0 },
  --         callbacks = {},
  --         splitview_winopts = { split = "right" }
  --       },
  --       renderers = {},
  --       html = {
  --         enable = false,
  --       },
  --       latex = {
  --         enable = false,
  --       },
  --       markdown = {
  --         enable = true,
  --         block_quotes = {},
  --         code_blocks = {},
  --         headings = {},
  --         horizontal_rules = presets.horizontal_rules.thick,
  --         list_items = {},
  --         metadata_plus = {},
  --         metadata_minus = {},
  --         tables = {}
  --       },
  --       markdown_inline = {
  --         enable = true,
  --         block_references = {},
  --         checkboxes = {},
  --         emails = {},
  --         embed_files = {},
  --         entities = {},
  --         escapes = {},
  --         footnotes = {},
  --         highlights = {},
  --         hyperlinks = {},
  --         images = {},
  --         inline_codes = {},
  --         internal_links = {},
  --         uri_autolinks = {}
  --       },
  --       typst = {
  --         enable = true,
  --         codes = {},
  --         escapes = {},
  --         headings = {},
  --         labels = {},
  --         list_items = {},
  --         math_blocks = {},
  --         math_spans = {},
  --         raw_blocks = {},
  --         raw_spans = {},
  --         reference_links = {},
  --         subscripts = {},
  --         superscript = {},
  --         symbols = {},
  --         terms = {},
  --         url_links = {}
  --       },
  --       yaml = {
  --         enable = false,
  --         properties = {}
  --       }
  --     })
  --   end,
  -- },

}
