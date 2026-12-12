return {
  -- {
  --   "folke/tokyonight.nvim",
  --   lazy = false,
  --   priority = 1000,
  --   -- opts = {},
  --   config = function()
  --     -- require('tokyonight').load()
  --     require('tokyonight').setup({
  --       style = "moon",
  --       -- transparent = true,
  --     })
  --     vim.cmd("colorscheme tokyonight")
  --   end
  -- },
  {
    'rebelot/kanagawa.nvim',
    priority = 1001,
    config = function()
      -- Setting vim.o.background sets the theme mapped to by
      -- background = { dark = "wave", light = "wave" },
      -- & wave is the one I customize in colors->theme->wave
      vim.o.background = "dark"
      -- load dragon_theme to use when overwriting wave theme backgrounds
      local dragon_theme = require('kanagawa.colors').setup({ theme = "dragon" })

      -- #1b1c1f

      require('kanagawa').setup({
        theme = "wave",
        terminalColors = true,
        compile = false,
        typeStyle = {},
        dimInactive = false,
        transparent = false,
        undercurl = false,
        commentStyle = {italic = false},
        functionStyle = {},
        --
        keywordStyle = {italic = false, bold = false,},
        statementStyle = {bold = false},
        overrides = function(colors)
          return {
            -- NormalFloat = { bg = "#00FFD0" },
            -- NormalDark = { fg = "#000000", bg = "#00FFD0" },
            -- Used when opening :term via fish cmd `nt`
            NormalTerm = {
              fg = "#ebebeb",
              bg = "#1b1c1f",
              -- bg = "#000000"
            },
            Boolean = {
              bold = false
            },
            WinSeparator = { fg = colors.theme.ui.float.fg_border, bg = "NONE" }
          }
        end,
        background = {
          dark = "wave",
          light = "wave",
          -- dark = "dragon",
          -- light = "lotus",
        },
        colors = {
          theme = {
            wave = {
              ui = {
                -- -- bg_dim = dragon_theme.theme.ui.bg_dim,
                -- BEFORE SWITCH -- bg = dragon_theme.theme.ui.bg,
                -- bg = "#1b1c1f",
                bg = dragon_theme.theme.ui.bg_dim,
                -- -- bg_gutter = dragon_theme.theme.ui.bg_gutter,
                -- -- bg_gutter = "#00FFD0",
                -- -- set line # gutter background to same as window
                bg_gutter = dragon_theme.theme.ui.bg_dim,

                -- -- "special" is the left indent line that's currently highlighted
                -- special = "#54546D",
                special = "#2A2A37",

                -- -- "whitespace" is the left indent lines that aren't highlighted
                -- whitespace = "#2A2A37",
                whitespace = "#1a1a21",
                -- whitespace = "#00FFD0",

                -- highlight when searching via /searchterm
                bg_search  = "#004a3c",
                -- background when highlighting in visual mode
                bg_visual  = "#004a3c",
                --
                -- bg_m3 = "#004a3c",
                -- bg_m2 = "#004a3c",
                -- bg_m1 = "#004a3c",
                -- bg_p1 = "#004a3c",
                -- bg_p2 = "#004a3c",
                -- -- bg = dragon_theme.theme.ui.bg,
              },
            }
          }
        }
      })
      vim.cmd("colorscheme kanagawa")
    end,
  },

  -- {
  --   "vague2k/vague.nvim",
  --   priority = 1001,
  --   lazy = false,
  --   config = function()
  --     require("vague").setup({
  --       transparent = false, -- don't set background
  --       -- disable bold/italic globally in `style`
  --       bold = false,
  --       italic = false,
  --       -- style = {
  --       --   -- "none" is the same thing as default. But "italic" and "bold" are also valid options
  --       --   boolean = "bold",
  --       --   number = "none",
  --       --   float = "none",
  --       --   error = "bold",
  --       --   comments = "italic",
  --       --   conditionals = "none",
  --       --   functions = "none",
  --       --   headings = "bold",
  --       --   operators = "none",
  --       --   strings = "italic",
  --       --   variables = "none",
  --       --
  --       --   -- keywords
  --       --   keywords = "none",
  --       --   keyword_return = "italic",
  --       --   keywords_loop = "none",
  --       --   keywords_label = "none",
  --       --   keywords_exception = "none",
  --       --
  --       --   -- builtin
  --       --   builtin_constants = "bold",
  --       --   builtin_functions = "none",
  --       --   builtin_types = "bold",
  --       --   builtin_variables = "none",
  --       -- },
  --       -- plugin styles where applicable
  --       -- make an issue/pr if you'd like to see more styling options!
  --       -- plugins = {
  --       --   cmp = {
  --       --     match = "bold",
  --       --     match_fuzzy = "bold",
  --       --   },
  --       --   dashboard = {
  --       --     footer = "italic",
  --       --   },
  --       --   lsp = {
  --       --     diagnostic_error = "bold",
  --       --     diagnostic_hint = "none",
  --       --     diagnostic_info = "italic",
  --       --     diagnostic_ok = "none",
  --       --     diagnostic_warn = "bold",
  --       --   },
  --       --   neotest = {
  --       --     focused = "bold",
  --       --     adapter_name = "bold",
  --       --   },
  --       --   telescope = {
  --       --     match = "bold",
  --       --   },
  --       -- },
  --
  --       -- Override highlights or add new highlights
  --       -- on_highlights = function(highlights, colors)
  --       -- end,
  --
  --       -- Override colors
  --       colors = {
  --         bg = "#141415",
  --         fg = "#cdcdcd",
  --         floatBorder = "#878787",
  --         line = "#252530",
  --         comment = "#606079",
  --         builtin = "#b4d4cf",
  --         func = "#c48282",
  --         string = "#e8b589",
  --         number = "#e0a363",
  --         property = "#c3c3d5",
  --         constant = "#aeaed1",
  --         parameter = "#bb9dbd",
  --         visual = "#333738",
  --         error = "#d8647e",
  --         warning = "#f3be7c",
  --         hint = "#7e98e8",
  --         operator = "#90a0b5",
  --         keyword = "#6e94b2",
  --         type = "#9bb4bc",
  --         search = "#405065",
  --         plus = "#7fa563",
  --         delta = "#f3be7c",
  --       },
  --     })
  --     vim.cmd("colorscheme vague")
  --     -- example: make regular indent lines a subtle gray
  --     vim.api.nvim_set_hl(0, "IndentBlanklineChar", { fg = "#3b3b3b", nocombine = true })
  --
  --     -- example: make current context indent line brighter
  --     vim.api.nvim_set_hl(0, "IndentBlanklineContextChar", { fg = "#474747", nocombine = true })
  --
  --   end,
  -- },
}
