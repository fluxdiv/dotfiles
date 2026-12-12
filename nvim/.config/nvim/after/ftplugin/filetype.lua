vim.filetype.add({
  pattern = {
    ["^.*/%.config/tmux/.*%.conf$"] = "tmux", -- Matches any `.conf` inside `~/.config/tmux/`
    -- ["^.*/%.tmux%.conf$"] = "tmux"           -- Matches `~/.tmux.conf`
  }
})
