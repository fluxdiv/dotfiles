# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.

# the default umask is set in /etc/profile; for setting the umask
# for ssh logins, install and configure the libpam-umask package.
#umask 022

# Rust / Cargo
if [ -r "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# ===========================================================
# PATH
# ===========================================================

# Turso
if [ -d "$HOME/.turso" ]; then
    PATH="$HOME/.turso:$PATH"
fi

# Neovim
if [ -d "/opt/nvim-linux64/bin" ]; then
    PATH="/opt/nvim-linux64/bin:$PATH"
fi

# Bun
if [ -d "$HOME/.bun/bin" ]; then
    export BUN_INSTALL="$HOME/.bun"
    PATH="$BUN_INSTALL/bin:$PATH"
fi

# User binaries
if [ -d "$HOME/bin" ]; then
    PATH="$HOME/bin:$PATH"
fi

if [ -d "$HOME/.local/bin" ]; then
    PATH="$HOME/.local/bin:$PATH"
fi

# Go
if [ -d "/usr/local/go/bin" ]; then
    PATH="$PATH:/usr/local/go/bin"
fi

if [ -d "$HOME/go/bin" ]; then
    PATH="$PATH:$HOME/go/bin"
fi

export PATH

# ===========================================================
# Bash initialization
# ===========================================================
# Done after PATH initialization so everything in .bashrc
# (nvm, starship, ..) has access to the fully initialized path

# If running Bash, load interactive shell configuration
if [ -n "$BASH_VERSION" ] && [ -r "$HOME/.bashrc" ]; then
    . "$HOME/.bashrc"
fi
