# https://fishshell.com/docs/current/cmds/bind.html
# Special fish function thats auto executed when Fish initializes,
# used for custom keybindings
function fish_user_key_bindings
    # Map Alt + a to accept the entire suggestion
    bind \ea accept-autosuggestion
    # command history searching
    bind \e- history-search-backward
    bind \e= history-search-forward
    # rerun last command
    bind \er 'commandline -r (history --max=1); commandline -f execute'
end

