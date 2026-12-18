-- ===========================================
-- LSP related configuration
-- ===========================================

local legends = require('legend_registry')

legends.functions({
  {
    function()
      local tokens = vim.lsp.semantic_tokens
      tokens.enable(not tokens.is_enabled())
    end,
    description = '[PERF] Toggle LSP semantic highlighting',
  },
})

legends.commands({
  {
    ':LspHealth',
    function()
      vim.cmd('checkhealth vim.lsp')
    end,
    description = 'Display LSP health & client information',
  },
  {
    ':LspPrintAttached',
    function()
      vim.print(vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = 0 })))
    end,
    description = 'Print attached LSP clients'
  }
})

-- Autocommand for bindings when LSP attaches
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('CustomLspAttach', { clear = true }),
  callback = function(event)
    -- Which modes each char includes
    -- 'n': normal				
    -- 'x':         visual, visual line, visual block
    -- 'v':         visual, visual line, visual block, select
    -- 's':                                            select
    -- 'i': insert
    -- 't': terminal
    -- 'c': command-line
    -- 'o': operator-pending
    local map = function(modes, keys, func, desc)
      if desc then
        desc = 'LSP: ' .. desc
      end
      vim.keymap.set(modes, keys, func, { buffer = event.buf, desc = desc })
    end

    local function lsp_vsplit(func)
      return function()
        func({
          on_list = function(result)
            if #result.items == 1 then
              local item = result.items[1]

              vim.cmd.vsplit(vim.fn.fnameescape(item.filename))
              vim.api.nvim_win_set_cursor(0, { item.lnum, item.col - 1 })
            elseif #result.items > 1 then
              vim.fn.setqflist({}, ' ', result)
              vim.cmd.copen()
            end
          end,
        })
      end
    end

    vim.keymap.set({'n'},'<leader>sr', function ()
      -- defer loading telescope until this keymap is invoked
      require('telescope.builtin').lsp_references({ jump_type = "never" })
    end,{ buffer = event.buf, desc = 'SEARCH | LSP [R]eferences' })

    map({'n'},'<leader>ws', function ()
      require('telescope.builtin').lsp_dynamic_workspace_symbols()
    end,'[W]orkspace [S]ymbols')

    map({'n'}, '<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
    map({'n', 'x'}, '<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
    map({'n'}, 'gd', lsp_vsplit(vim.lsp.buf.definition), '[G]oto [D]efinition')
    map({'n'}, 'gI', lsp_vsplit(vim.lsp.buf.implementation), '[G]oto [I]mplementation')
    map({'n'}, '<leader>D', lsp_vsplit(vim.lsp.buf.type_definition), 'Type [D]efinition')
    map({'n'}, '<C-k>', lsp_vsplit(vim.lsp.buf.signature_help), 'Signature Documentation')
    map({'n'}, 'gD', lsp_vsplit(vim.lsp.buf.declaration), '[G]oto [D]eclaration')
    -- map({'n'}, 'K', vim.lsp.buf.hover, 'Hover Documentation')
    -- format command local to the LSP buffer
    for _, f in ipairs({ "Format", "Fmt", "FMt", "FMT" }) do
      vim.api.nvim_buf_create_user_command(event.buf, f, function(_)
        vim.lsp.buf.format()
      end, { desc = 'Format current buffer with LSP' })
    end
  end,
})

-- Diagnostic jumping
local function next_diagnostic(count)
  local severity = vim.diagnostic.severity
  local counts = vim.diagnostic.count(0)

  -- priority: errors > warnings > info | hint
  local target = counts[severity.ERROR] and severity.ERROR
              or counts[severity.WARN] and severity.WARN
              or (counts[severity.INFO] or counts[severity.HINT]) and {severity.INFO, severity.HINT}

  if not target then
    vim.notify('No diagnostic to jump to', vim.log.levels.INFO)
    return
  end

  local before = vim.api.nvim_win_get_cursor(0)

  vim.diagnostic.jump({
    count = count,
    severity = target,
  })

  vim.cmd('normal! zz')

  local after = vim.api.nvim_win_get_cursor(0)

  if (count > 0 and before[1] > after[1])
    or (count < 0 and before[1] < after[1]) then
    require('utils').toast_log('', 1000, 'Looping diagnostic search')
  end
end

legends.keymaps({
  { '<M-d>', function() next_diagnostic(1) end },
  { '<M-D>', function() next_diagnostic(-1) end },
})

-- See `schema_walkthrough.md`,
-- this is used to get LSP completions/suggestions/hoverdocs
-- in configs (like toml) for apps that export a schema
local schemas_dir = vim.fn.expand("~/.schemas/")
local function schema_file_name(path)
  return vim.uri.from_fname(schemas_dir .. path)
end

-- Every LSP in this list is auto-installed by Mason (if not already)
local lsp_servers = {
  bashls = {},
  fish_lsp = {},
  clangd = {},
  rust_analyzer = {},
  -- jdtls = {},
  -- pyright = {},
  ty = {
    init_options = {
      -- no external command execution, including uv integration
      untrustedWorkspace = true,
    },
  },
  ruff = {
    -- let ty exclusively handle hover docs
    on_attach = function(client)
      client.server_capabilities.hoverProvider = false
    end,
    init_options = {
      settings = {
        -- let ty handle syntax errors to avoid duplicates
        showSyntaxErrors = false,
        lint = {
          -- Add rules to the existing selection
          extendSelect = { "B", "I", "UP", "SIM", "RUF" },
        },
      }
    },
  },
  jsonls = {},
  taplo = {
    settings = {
      evenBetterToml = {
        schema = {
          enabled = true,
          catalogs = {},
          associations = {
            ["Cargo\\.toml$"] = schema_file_name("cargo.toml.json"),
            ['/\\.cargo/config\\.toml$'] = schema_file_name('cargo-config.toml.json'),
            ["starship\\.toml$"] = schema_file_name("starship.toml.json"),
          },
        },
      },
    },
  },
  lua_ls = {
    settings = {
      Lua = {
        workspace = { checkThirdParty = false },
        telemetry = { enable = false },
      },
    },
  },
  -- cssls = {},
  -- tailwindcss = {},
  ts_ls = {
    init_options = {
      preferences = {
        includeCompletionsForModuleExports = false
      },
    },
  },
}

return {
  {
    -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      {'mason-org/mason.nvim', config = true},
      'mason-org/mason-lspconfig.nvim',
      'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
      -- Configure shared LSP capabilities
      vim.lsp.config('*', {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
      })

      -- Configure individual language servers
      for server_name, config in pairs(lsp_servers) do
        vim.lsp.config(server_name, config)
      end

      -- Install and automatically enable language servers
      require('mason-lspconfig').setup({
        ensure_installed = vim.tbl_keys(lsp_servers),
        automatic_enable = true
      })

      -- Feel like this should go elsewhere like theme.lua probably
      -- This is the text of the actual error
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { bg = "#210003" })
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", { bg = "#292400" })
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo", { bg = "#003236" })
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineHint", { bg = "#003236" })
      vim.api.nvim_set_hl(0, "DiagnosticErrorLn", { bg = "#210003" })
      vim.api.nvim_set_hl(0, "DiagnosticWarnLn", { bg = "#292400" })
      vim.api.nvim_set_hl(0, "DiagnosticInfoLn", { bg = "#003236" })
      vim.api.nvim_set_hl(0, "DiagnosticHintLn", { bg = "#003236" })

      vim.diagnostic.config({
        severity_sort = true,
        virtual_text = false,
        signs = {
          linehl = { "DiagnosticErrorLn", "DiagnosticWarnLn", "DiagnosticInfoLn", "DiagnosticHintLn" },
        },
      })

    end,
  },
}
