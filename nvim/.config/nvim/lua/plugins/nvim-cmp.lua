
-- nvim-cmp autocompletion 
-- See `:help cmp`

return {
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      -- Snippet Engine & its associated nvim-cmp source
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          -- Build Step is needed for regex support in snippets
          -- This step is not supported in many windows environments
          -- Remove the below condition to re-enable on windows
          if vim.fn.has 'win32' == 1 then
            return
          end
          return 'make install_jsregexp'
        end)(),
      },
      'saadparwaiz1/cmp_luasnip',

      -- Adds LSP completion capabilities
      'hrsh7th/cmp-nvim-lsp',

      -- Adds a number of user-friendly snippets
      'rafamadriz/friendly-snippets',
    },
    opts = function(_, opts)
      opts.sources = opts.sources or {}
      table.insert(opts.sources, {
        name = "lazydev",
        -- set group index to 0 to skip loading LuaLS completions
        group_index = 0,
      })
    end,
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')
      require('luasnip.loaders.from_vscode').lazy_load()
      luasnip.config.setup({})
      vim.api.nvim_set_hl(0, 'CmpDocBorder', { bg = '#223249', fg = '#575444' })
      cmp.setup({
        preselect = cmp.PreselectMode.None,
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        formatting = {
          format = function(entry, vim_item)
            -- this is the type like "function"
            -- vim_item.kind = "AAA";
            -- this is the name of the thing, like .size()
            -- vim_item.abbr = "BBB";
            -- this is the weird shit in gray to the left
            vim_item.menu = nil;
            return vim_item;
          end,
        },
        completion = {
          -- completeopt = 'menu,menuone,noinsert',
          -- completeopt = 'menu,menuone',
          completeopt = 'menu,menuone,noinsert,noselect',
        },
        window = {
          documentation = {
            border = "single",
            -- winhighlight = "NormalFloat:NormalFloat,FloatBorder:Pmenu",
            -- winhighlight = "NormalFloat:QuickFixLine",
            -- winhighlight = "NormalFloat:PmenuSbar,FloatBorder:PmenuSbar",
            winhighlight = "NormalFloat:PmenuSbar,FloatBorder:CmpDocBorder",
          },
          completion = {
            -- border = "rounded",
          }
        },
        -- preselect = 'None',
        mapping = cmp.mapping.preset.insert {
          -- ['<C-n>'] = cmp.mapping.select_next_item(),
          -- ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          -- alt-shift-j for scrolling down docs
          ['<M-J>'] = cmp.mapping.scroll_docs(4),
          -- alt-shift-k for scolling up docs
          ['<M-K>'] = cmp.mapping.scroll_docs(-4),
          ['<C-Space>'] = cmp.mapping.complete {},
          ['<Esc>'] = cmp.mapping(function(fallback)

            if cmp.visible() then
              local entry = cmp.get_selected_entry()
              -- if menu is visible but nothing has been tabbed to yet then abort the menu AND send esc
              if not entry then
                cmp.abort()
                vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'n', true)
              else
                -- if something has been tabbed to then just abort the menu but dont send esc/exit insert mode
                cmp.abort()
              end
            else
              fallback()
            end
          end),
          ['<CR>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              local entry = cmp.get_selected_entry()
              if entry then
                cmp.confirm({
                  behavior = cmp.ConfirmBehavior.Replace,
                  select = true,
                })
              else
                fallback()
              end
            else
              fallback()
            end
          end),
          ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              cmp.complete({
                config = {
                  sources = {
                    { name = 'nvim_lsp' },
                  },
                },
              })
            end
          end, { 'i', 's' }),
        },
        sources = {
          {
            name = 'lazydev',
            group_index = 0,
          },
          {
            name = "nvim_lsp",
            entry_filter = function(entry)
              return require("cmp").lsp.CompletionItemKind.Snippet ~= entry:get_kind()
            end
          },
          { name = 'luasnip' },
          { name = 'path' },
        },

      })
    end,

  },

}
