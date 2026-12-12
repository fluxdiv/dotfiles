-- =============================================================
-- Shared types
-- =============================================================

---@alias LegendMode
---| 'n' # Normal
---| 'x' # Visual, visual line, visual block
---| 'v' # Visual and select
---| 's' # Select
---| 'i' # Insert
---| 't' # Terminal
---| 'c' # Command-line
---| 'o' # Operator-pending
---| 'l' # Language mappings

---@alias LegendHandler string|function

---Context in which the Legendary finder was opened.
---@class LegendContext
---@field buf integer Buffer ID.
---@field buftype string Buffer type.
---@field filetype string File type.
---@field mode string Current editor mode.
---@field cursor_pos integer[] Cursor row and column.
---@field marks? integer[] Visual selection coordinates.

---Filters controlling item visibility in the Legendary finder.
---These do not restrict the actual execution of keymaps.
---@class LegendFilters
---@field ft? string|string[] Filetype filter.
---@field filetype? string|string[] Alias for ft.
---@field bt? string|string[] Buffer type filter.
---@field buftype? string|string[] Alias for bt.
---@field [integer] fun(item: table, context: LegendContext): boolean

---Neovim keymap options.
---@class LegendKeymapOpts: vim.keymap.set.Opts
---@field buffer? boolean|integer Legacy buffer-local option.

---Neovim user command options.
---@class LegendCommandOpts: vim.api.keyset.user_command
---@field buffer? integer Buffer visibility filter (0 = current).

---@class LegendFunctionOpts
---@field buffer? integer Buffer visibility filter (0 = current).
---@field desc? string Alternative description.

-- =============================================================
-- Keymap types
-- =============================================================

---A keymap implementation with mode-specific options.
---@class LegendModeHandler
---@field opts? LegendKeymapOpts Mode-specific options.
---@field [1] LegendHandler Keys or Lua function to execute.

---@alias LegendModeKeymaps table<LegendMode, LegendHandler|LegendModeHandler>

---A Legendary keymap definition.
---@class LegendKeymap
---@field description? string Description displayed in the finder.
---@field mode? LegendMode|LegendMode[] Defaults to normal mode.
---@field opts? LegendKeymapOpts Options passed to vim.keymap.set().
---@field hide? boolean Create the mapping but hide it from the finder.
---@field filters? LegendFilters Filter visibility in the finder.
---@field [1] string Key sequence (LHS).
---@field [2] LegendHandler|LegendModeKeymaps|nil Implementation; omit to register an existing mapping.

-- =============================================================
-- Command types
-- =============================================================

---@alias LegendModeCommands table<LegendMode, LegendHandler>

---A Legendary user command definition.
---@class LegendCommand
---@field description? string Description displayed in the finder.
---@field opts? LegendCommandOpts User command options.
---@field hide? boolean Hide the command from the finder.
---@field unfinished? boolean Populate the command line instead of immediately executing.
---@field filters? LegendFilters Filter visibility in the finder.
---@field [1] string Command name, e.g. ':Foo'.
---@field [2] LegendHandler|LegendModeCommands|nil Implementation; omit to register an existing command.

-- =============================================================
-- Function types
-- =============================================================

---A Lua function executable from the Legendary finder.
---@class LegendFunction
---@field description? string Required unless provided through opts.desc.
---@field opts? LegendFunctionOpts Additional options.
---@field filters? LegendFilters Filter visibility in the finder.
---@field [1] function Lua function to execute.

-- =============================================================
-- Item groups
-- =============================================================

---A group of related items displayed as a folder in Legendary.
---Groups sharing the same itemgroup ID are merged.
---@class LegendGroup
---@field itemgroup string Unique group identifier.
---@field icon? string Group icon.
---@field description? string Group description.
---@field filters? LegendFilters Group visibility filters.
---@field keymaps? LegendKeymap[] Keymaps belonging to this group.
---@field commands? LegendCommand[] Commands belonging to this group.
---@field funcs? LegendFunction[] Functions belonging to this group.

---@alias LegendKeymapItem LegendKeymap|LegendGroup
---@alias LegendCommandItem LegendCommand|LegendGroup
---@alias LegendFunctionItem LegendFunction|LegendGroup

-- =============================================================
-- Registry interfaces and hover documentation
-- =============================================================

---Register searchable keymaps.
---
---Always pass an array of items, even for a single keymap.
---Omit the implementation to register an existing mapping.
---
---### Modes
---| Mode | Meaning |
---| --- | --- |
---| `n` | Normal |
---| `x` | Visual, visual line, visual block |
---| `v` | Visual and select |
---| `s` | Select |
---| `i` | Insert |
---| `t` | Terminal |
---| `c` | Command-line |
---| `o` | Operator-pending |
---| `l` | Language mappings |
---
---### Examples
---```lua
---legends.keymaps({
---  {
---    '<leader>w', '<Cmd>write<CR>',
---    mode = { 'n' },
---    description = 'Save file',
---    opts = { silent = true },
---  },
---  {
---    '<leader>ff',
---    function()
---      require('telescope.builtin').find_files()
---    end,
---    description = 'Find files',
---  },
---})
---```
---
---Different implementations per mode:
---```lua
---legends.keymaps({
---  {
---    '<leader>x',
---    {
---      n = 'ggVG:lua<CR>',
---      v = ':lua<CR>',
---    },
---    description = 'Execute Lua code',
---    filters = { ft = 'lua' },
---  },
---})
---```
---@class LegendKeymapRegistry
---@field [integer] LegendKeymapItem
---@overload fun(items: LegendKeymapItem[])

---Register searchable user commands.
---
---Always pass an array of items.
---Omit the implementation to register an existing command.
---
---### Modes (for per-mode implementations)
---| Mode | Meaning |
---| --- | --- |
---| `n` | Normal |
---| `x` | Visual, visual line, visual block |
---| `v` | Visual and select |
---| `s` | Select |
---| `i` | Insert |
---| `t` | Terminal |
---| `c` | Command-line |
---| `o` | Operator-pending |
---| `l` | Language mappings |
---
---### Examples
---```lua
---legends.commands({
---  {
---    ':MD',
---    function()
---      vim.cmd('Markview splitToggle')
---    end,
---    description = 'Toggle markdown preview',
---  },
---  {
---    ':LspRestart',
---    description = 'Restart LSP',
---  },
---})
---```
---
---Command accepting arguments:
---```lua
---legends.commands({
---  {
---    ':Say [message]',
---    function(input)
---      print(input.args)
---    end,
---    description = 'Print a message',
---    unfinished = true,
---    opts = { nargs = '+' },
---  },
---})
---```
---@class LegendCommandRegistry
---@field [integer] LegendCommandItem
---@overload fun(items: LegendCommandItem[])

---Register Lua functions executable from the Legendary finder.
---Unlike keymaps and commands, these do not create a binding.
---
---### Modes
---Functions do not accept a mode field. Use a custom filter
---and inspect context.mode if mode-specific visibility is needed.
---
---| Mode | Meaning |
---| --- | --- |
---| `n` | Normal |
---| `x` | Visual, visual line, visual block |
---| `v` | Visual and select |
---| `s` | Select |
---| `i` | Insert |
---| `t` | Terminal |
---| `c` | Command-line |
---| `o` | Operator-pending |
---| `l` | Language mappings |
---
---### Examples
---```lua
---legends.functions({
---  {
---    function()
---      vim.opt.list = not vim.opt.list:get()
---    end,
---    description = 'Toggle whitespace characters',
---  },
---  {
---    function()
---      vim.treesitter.stop()
---    end,
---    description = 'Disable Treesitter highlighting',
---  },
---})
---```
---@class LegendFunctionRegistry
---@field [integer] LegendFunctionItem
---@overload fun(items: LegendFunctionItem[])

-- =============================================================
-- Runtime implementation
-- =============================================================

local initialized = false

---Creates a callable array that queues items before Legendary
---initialization and registers them immediately afterward.
---@param method 'keymaps'|'commands'|'funcs'
---@return table
local function make_appendable(method)
  return setmetatable({}, {
    __call = function(self, items)
      if initialized then
        require('legendary')[method](items)
      else
        for _, item in ipairs(items) do
          table.insert(self, item)
        end
      end
    end,
  })
end

---Central registry for Legendary items.
---@class LegendRegistry
---@field keymaps LegendKeymapRegistry Searchable keymaps.
---@field commands LegendCommandRegistry Searchable commands.
---@field functions LegendFunctionRegistry Searchable Lua functions.
---@field setup fun(opts?: table) Initialize Legendary and register queued items.

---@type LegendRegistry
local legends = {
  keymaps = make_appendable('keymaps'),
  commands = make_appendable('commands'),
  functions = make_appendable('funcs'),
}

---Initialize Legendary with all previously queued items.
---Subsequent registrations are forwarded directly to Legendary.
---@param opts? table Legendary configuration options.
function legends.setup(opts)
  assert(not initialized, 'Legendary is already initialized')

  opts = opts or {}

  opts.keymaps = legends.keymaps
  opts.commands = legends.commands
  opts.funcs = legends.functions

  require('legendary').setup(opts)

  initialized = true
end

return legends
