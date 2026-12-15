# ===========================================================
# Setup / env vars
# ===========================================================

# Load machine-local setup
if test -f "$__fish_config_dir/private.fish"
    source "$__fish_config_dir/private.fish"
end

# -Ux vs -gx =================================
# -Ux sets universally
#   - Is written to disk in fish_variables
#   - Persisted there across restarts until manually erased via set -eU FOO
# -gx sets global to the current shell session
#   - Is not written to fish_variables
#   - Is not persisted across new sessions
# -x is "xported to child sessions"
#   - Exported vars are accessible to programs launched from that shell
#
# Note: using -gx inside config.fish is functionally similar to -Ux
# - Using -gx in config.fish still isn't written to fish_variables,
#   but since config.fish gets loaded on every new session,
#   it does get set on every new session.
# - It is "pseudo-persisted" without actually writing it to fish_variables

# List universally set variable's names:
# `set --names --universal` (or `set -nU`)
# can check against fish_variables file
# set -eU FOO to erase
# ============================================

# Disable greeting
set fish_greeting ""

# do not remove
set -gx TERM "tmux-256color"

# Set nvim as default eidtor
set -gx EDITOR nvim

# Set external tools/scripts to use rg
set -gx GREP rg

set -gx BAT_PAGER "less -RFX"
set -gx BAT_PAGING "never"

# set -gx RUSTC_WRAPPER "sccache"

# Interactive sessions are direct interaction with the terminal
# non-interactive are things like scripts etc.
if status is-interactive
    # Commands to run in interactive sessions
    starship init fish | source
end

