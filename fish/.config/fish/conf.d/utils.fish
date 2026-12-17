# ===========================================================
# Utility functions / aliases
# ===========================================================
# Note: `command` prevents conflicts & forces fish to bypass
#        all functions/aliases
# ===========================================================

# Replaces current shell with fresh fish session &
# reruns entire startup config setup
function reload_fish
    # source "$__fish_config_dir/config.fish"
    exec fish
    echo "Fish configuration reloaded"
end

# Disable trailing backslash on ls
function ls
    command ls --color=auto --indicator-style=none $argv
end

function la
    command ls -a --color=auto --indicator-style=none $argv
end

# Alias for neovim term
function nt
    # command nvim --cmd ':term'
    # add -c 'set showtabline=0' to hide bufferline too
    command nvim -c 'term fish' -c 'setlocal winhighlight=Normal:NormalTerm' -c 'set showtabline=0'
end

# Opens my basic tmux workspace
function newt
    # Start a new tmux session (detached)
    tmux new-session -d -s newt -n "term" fish
    # tmux send-keys -t newt:1 'nt' C-m
    tmux new-window -t newt:2 -n "neo" fish
    # tmux send-keys -t newt:2 'echo hello' C-m
    tmux select-window -t newt:1
    # Attach to the session
    tmux attach-session -t newt
end

# Visualize tmux colors for tmux config
function tmux_colors
    for i in (seq 0 255)
        # echo "\x1b[38;5;" $i "mcolour" $i "\n"
        printf "\x1b[38;5;%smcolour%s\n" $i $i
    end
end

# grep/ripgrep
# Drop in replacement
# function grep
#     command rg --smart-case $argv
# end

function rgcf
  if test "$argv[1]" = "--help"
    echo "
Usage: rgcf \"<TERM>\"

Description:
  Searches current dir for file names containing <TERM>, ignoring
  large dirs like artifacts/target/node_modules/cosmos

Options:
  --help                  Show this help message.
    "
    return 0
  end

    command rg --files --hidden -g "!**/artifacts" -g "!**/target" -g "!**/node_modules" -g "!cosmos/" | rg $argv
end


function rgc
  if test "$argv[1]" = "--help"
    echo "
Usage: rgc \"<TERM>\"

Description:
  Searches files in current dir for <TERM>, ignoring
  large dirs like artifacts/target/node_modules/cosmos/go

Options:
  --help                  Show this help message.
    "
    return 0
  end

    command rg --hidden -g "!**/artifacts/" -g "!**/target/" -g "!**/node_modules/" -g "!cosmos/" -g "!go/" $argv
end

# ===========================================================
# Utils
# ===========================================================

function hex
    # printf '%s' "$argv" | od -An -tx1 | string trim | string replace -a ' ' '\\x'
    printf '%s' "$argv" | od -An -tx1 | string trim
end

function unhex
    set -f esc ''
    for b in $argv
        if not string match -rq '^[0-9A-Fa-f]{2}$' -- $b
            echo "unhex: invalid byte '$b' (expected two hex digits)" >&2
            return 1
        end
        # Append a literal \xHH sequence
        set -f esc "$esc\\x$b"
    end
    # Interpret the escape sequences
    printf '%b\n' "$esc"
end

function trex
    if test "$argv[1]" = "--help"
        echo "
Usage: trex \"dir1|dir2|...\"

Description:
  Excludes the specified directories from the tree output while still
  showing their names. Directories to exclude should be separated by
  a pipe (|).

Examples:
  trex \"src|target\"   Exclude 'src' and 'target' directories.
  trex \"node_modules\" Exclude 'node_modules' directory.

Options:
  --help                  Show this help message.
        "
        return 0
    end

    set -f dirs (string split "|" $argv)
    set -f not_paths ""
    for dir in $dirs
        set -f not_paths "$not_paths -not -path './$dir/*'"
    end
    # -a : includes hidden files/dirs
    # -F : appends "/" "@" "=" "*" "|" ">" as per ls -F
    # --dirsfirst : list directories before files
    # --fromfile : reads paths from file (stdin in this case)
    eval "find . $not_paths -exec sh -c 'test -d \"\$1\" && echo \"\$1/\" || echo \"\$1\"' _ {} \; | tree -a -F --dirsfirst --fromfile"
end

