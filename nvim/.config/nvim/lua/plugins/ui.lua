-- =====================================================
-- statusline, bufferline, scrollbar, highlight_colors
-- =====================================================

return {
  {
    -- `:help lualine.txt`
    'nvim-lualine/lualine.nvim',
    config = function()
      -- local x = require('lualine').get_config()
      local custom_horizon = require('lualine.themes.horizon')
      -- #1A1C23
      -- white  #6C6F93
      -- custom_horizon.inactive.c.bg = '#1A1C23'
      custom_horizon.inactive.c.fg = '#6C6F93'
      require('lualine').setup({
        options = {
          -- globalstatus = true,
          icons_enabled = false,
          -- theme = 'horizon',
          theme = custom_horizon,
          -- theme = 'gruvbox-material',
          -- theme = 'nordic',
          component_separators = '',
          section_separators = '',
        },
        sections = {
          lualine_a = {
            -- { 'mode' }
          },
          lualine_b = {
            {'branch', icons_enabled = true, icon = "",},
            { 'diff', padding = { left = 0, right = 1 }},
          },
          lualine_c = {
            { 'filename' },
            {
              'diagnostics',
              padding = { left = 0, right = 1 },
              symbols = {
                error = '',
                warn = '',
                info = '󰋽',
                hint = '󰋽',
              },
            }
          },
          lualine_x = {},
          lualine_y = {},
          lualine_z = {},
        },
        -- inactive_sections = {}
      })
    end,
  },
  {
    'akinsho/bufferline.nvim',
    version = "v4.9.1",
    -- enabled = false,
    dependencies = 'nvim-tree/nvim-web-devicons',
    config = function ()
      require('bufferline').setup({
        highlights = {
          fill = {
            bg = '#30302c',
            -- bf = '#FF0000',
            -- fg = '#FF0000'
          },
          --     fill = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          -- background = {
          --     -- fg = '<colour-value-here>',
          --     bg = '#00FFD0',
          -- },
          --     tab = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          -- tab_selected = {
          --     -- fg = '<colour-value-here>',
          --     bg = '#00FFD0',
          -- },
          -- tab_separator = {
          --   -- fg = '<colour-value-here>',
          --   bg = '#00FFD0',
          -- },
          --     tab_separator_selected = {
          --       fg = '<colour-value-here>',
          --       bg = '<colour-value-here>',
          --       sp = '<colour-value-here>',
          --       underline = '<colour-value-here>',
          --     },
          --     tab_close = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          -- buffer_visible = {
          --   -- fg = '<colour-value-here>',
          --   bg = '#090606',
          --   -- bg = '#0d0a0a',
          -- },
          buffer_selected = {
            -- fg = '#00FFD0',
            -- bg = '#FF0000',
            bold = false,
            italic = false,
          },
          --     numbers = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     numbers_visible = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          numbers_selected = {
            -- fg = '<colour-value-here>',
            -- bg = '<colour-value-here>',
            bold = false,
            italic = false,
          },
          --     modified = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     modified_visible = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     modified_selected = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     duplicate_selected = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --         italic = true,
          --     },
          --     duplicate_visible = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --         italic = true,
          --     },
          --     duplicate = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --         italic = true,
          --     },
          separator_selected = {
            fg = '#30302c',
            -- fg = '#FF0000',
            -- bg = '#000000',
          },
          separator_visible = {
            fg = '#30302c',
            -- fg = '#FF0000',
            -- bg = '#FF0000',
          },
          separator = {
            fg = '#30302c',
            -- fg = '#FF0000',
            -- bg = '#FF0000',
          },
          --     indicator_visible = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     indicator_selected = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     pick_selected = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --         bold = true,
          --         italic = true,
          --     },
          --     pick_visible = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --         bold = true,
          --         italic = true,
          --     },
          --     pick = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --         bold = true,
          --         italic = true,
          --     },
          --     offset_separator = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     },
          --     trunc_marker = {
          --         fg = '<colour-value-here>',
          --         bg = '<colour-value-here>',
          --     }
        },
        options = {
          separator_style = "slope",
          show_buffer_close_icons = false,
          show_close_icon = false,
          -- indicator = {
          --   style = 'underline'
          -- },
          numbers = function(opts)
            -- return "[" .. opts.id .. "]"
            return opts.id
          end,
          -- numbers = "none",
          -- numbers = function(ordinal, id, lower, raise)
          --   return "dog" .. id .. "dog"
          -- end,
          diagnostics = false,
          show_buffer_icons = true,
          -- name_formatter = function(buf)
          --   local bufnum = buf.bufnr
          --   local name = buf.name
          --   local path = buf.path
          --   return "(" .. buf.bufnr .. ") " .. buf.name
          --
          -- end,
          -- diagnostics = 'nvim_lsp',
          -- diagnostics_indicator = function(count, level, diagnostics_dict, context)
          --   local s = " "
          --   for e, n in pairs(diagnostics_dict) do
          --     local sym = e == "error" and " "
          --     or (e == "warning" and " " or "󰋽 " )
          --     s = s .. n .. sym
          --   end
          --   return s
          -- end
        }
      })
      -- require('bufferline').setup{
      --   options = {
      --     diagnostics = "nvim_lsp" | "coc",
      --     separator_style = "slope",
      --   }
      -- }
    end,
  },
  {
    'petertriho/nvim-scrollbar',
    config = function ()
      require('scrollbar').setup({
        scrollbar = {
          layout = {
            -- choose what to render, opt out of track
            columns = {
              { "thumb", "marks" },
            },
          },
          thumb = {
            -- 100 for fully transparent
            -- blend = 100,
            highlight = { bg = "#212121" },
            -- hide_if_all_visible = true, -- Hides handle if all lines are visible
          },
          track = {
          --   highlight = { bg = "#181818" },
          },
        },
        marks = {
          Error = {
            -- text = " ",
            highlight = {
              bg = "#550A0A",
              fg = "#FF0000"
            }
          },
          Warn = {
            highlight = {
              bg = "#404507",
              fg = "#FFFF00",
            }
          },
          -- Info = { color = colors.info },
          -- Hint = { color = colors.hint },
          -- Misc = { color = colors.purple },
          -- Search = { color = colors.orange },
          Cursor = {
            text = "▶",
            highlight = {
              fg = "#00FFD0"
            }
          },
        }
      })
    end
  },
  {
    'brenoprata10/nvim-highlight-colors',
    config = function()
      require("nvim-highlight-colors").setup {
        render = 'virtual',
        ---Set virtual symbol (requires render to be set to 'virtual')
        virtual_symbol = '■',
        virtual_symbol_prefix = '',
        virtual_symbol_suffix = '',
        virtual_symbol_position = 'eol',
        enable_hex = true,
        enable_short_hex = true,
        enable_rgb = true,
        -- enable_hsl = true,
        -- enable_hsl_without_function = true,
        -- ---Highlight CSS variables, e.g. 'var(--testing-color)'
        -- enable_var_usage = true,
        ---Highlight tailwind colors, e.g. 'bg-blue-500'
        enable_tailwind = true,
        -- Exclude filetypes or buftypes from highlighting e.g. 'exclude_buftypes = {'text'}'
        exclude_filetypes = {'markdown'},
        exclude_buftypes = {},
        exclude_buffer = function(bufnr)
          return vim.fn.getfsize(vim.api.nvim_buf_get_name(bufnr)) > 1000000
        end
      }
    end,
  }
}
