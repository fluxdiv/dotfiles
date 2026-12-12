--- Utility module for Neovim customization.
-- Provides helper functions like logging notifications.
local M = {}

local nvim_notify = require('notify')

--- Displays a log message using `nvim-notify`.
--- @param title (string) Title of the notification (optional, currently unused).
--- @param timeout (number) Time in milliseconds before the notification disappears (default: 2000).
--- @param msg (string|table) The message to display. If a table is passed, it is converted to a string using `vim.inspect()`.
M.toast_log = function(title, timeout, msg)
  if type(msg) == "table" then
    msg = vim.inspect(msg)
  elseif type(msg) ~= "string" then
    msg = tostring(msg)
  end

  nvim_notify.notify(msg, vim.log.levels.INFO, {
    -- title = title or "",
    timeout = timeout or 2000,
    render = "compact",
    -- animate = false
    -- stages = "static"
    -- render = "static"
  })
end

--- Shorten filepath, replace "/home/user/my/file" with ".../my/file"
--- @param filepath (string) File path to shorten
--- @return string
M.short_path = function(filepath)
  -- get home directory
  local home = vim.loop.os_homedir()
  if filepath:sub(1, #home) == home then
    return "..." .. filepath:sub(#home + 1) -- replace home prefix with "..."
  end
  return filepath -- return unchanged if not inside home
end


--- Open hover box like LSP hover box
--- @param text (table) Table with each line of text to show
M.show_hover_box = function(text)
  -- Create scratch buffer & set buffer text
  local bufnr = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, text)
  -- Define popup width and height
  local height = #text
  local row = (height + 2) * -1
    -- Define floating window options
  local opts = {
    relative = "cursor",
    -- 5 has top border 5 lines down from cursor position
    row = row,
    -- 0 has left border at right side of cursor
    col = 0,
    width = 50,
    height = height,
    style = "minimal",
    border = "single"
  }

  -- Create floating window
  local win_id = vim.api.nvim_open_win(bufnr, false, opts)

  -- Close floating window immediately when cursor moves
  vim.api.nvim_create_autocmd({"CursorMoved", "InsertEnter"}, {
    callback = function()
      if vim.api.nvim_win_is_valid(win_id) then
        vim.api.nvim_win_close(win_id, true)
      end
    end
  })
end

--- Open hover box like LSP hover box
-- @param text (table) Table with each line of text to show
-- @return integer win_id of hoverbox
M.show_hover_box_harpoon = function(text, win, result_win_line)
  -- Create scratch buffer & set buffer text
  local bufnr = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, text)
  -- Define popup width and height
  local height = #text
  -- local row = (height + 2) * -1
  local row = result_win_line - (height + 2)
    -- Define floating window options
  local opts = {
    relative = "win",
    win = win,
    row = row,
    -- 0 has left border at right side of cursor
    col = 0,
    width = 50,
    height = height,
    style = "minimal",
    border = "single"
  }

  -- Create floating window
  local win_id = vim.api.nvim_open_win(bufnr, false, opts)

  return win_id

  -- Close floating window immediately when cursor moves
  -- vim.api.nvim_create_autocmd({"CursorMoved", "InsertEnter"}, {
  --   callback = function()
  --     if vim.api.nvim_win_is_valid(win_id) then
  --       vim.api.nvim_win_close(win_id, true)
  --     end
  --   end
  -- })

end

return M
