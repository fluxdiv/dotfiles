# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/)

## Content
- [Stow usage](#stow-usage)
    - [dotadd.sh](#dotaddsh)
- [Git Hooks](#git-hooks)
- [Shell](#shell)
    - [Bash](#bash)
    - [Tmux](#tmux)
    - [Fish](#fish)
    - [Starship](#starship)
- [Neovim](#neovim)
- [Schemas](#schemas)
- [Tools](#tools)

---

## Stow usage

Each top level directory is a separate Stow package.

The contents of each package mirror their intended paths relative to `$HOME`.

Run from `~/.dotfiles/`:
```
stow -nv <package>             # Preview
stow <package>                 # Stow
stow -R <package>              # Restow
stow -D <package>              # Unstow
stow --no-folding <package>    # Symlink individual files
```
`--no-folding` keeps dirs as real dirs, rather than symlinking them.

Useful when an app generates files that should remain outside the repo.

### dotadd.sh

[`dotadd.sh`](/dotadd.sh):
- Moves an existing file or directory into a Stow package (preserving its path relative to `$HOME`)
    - Creates directory in `dotfiles/` for package if needed
- Then runs Stow

Usage:
```
dotadd.sh <package> <path>
```
Examples:
```
# Stow an entire directory
#    - Creates /.dotfiles/nvim/ dir (package) if needed
#    - Moves ~/.config/nvim into /.dotfiles/nvim/.config/nvim
#    - Symlinks ~/.config/nvim -> /.dotfiles/nvim/.config/nvim
dotadd.sh nvim ~/.config/nvim

# Stow an individual file
#    - Creates /.dotfiles/starship/ dir (package) if needed
#    - Moves ~/.config/starship.toml into /.dotfiles/starship/.config/starship.toml
#    - Symlinks ~/.config/starship.toml -> /.dotfiles/starship/.config/starship.toml
dotadd.sh starship ~/.config/starship.toml

# Stow multiple individual files in the same package
#    - Creates /.dotfiles/tmux/ dir (package) if needed
#    - Moves both into /.dotfiles/tmux/.config/_.conf
#    - Symlinks original -> new location
dotadd.sh tmux ~/.config/tmux/tmux.conf
dotadd.sh tmux ~/.config/tmux/style.conf

# Stow files in the home directory
#    - Creates /.dotfiles/bash/ dir (package) if needed
#    - Moves both into /.dotfiles/bash/
#    - Symlinks original -> new location
dotadd.sh bash ~/.bashrc
dotadd.sh bash ~/.profile
```

- **Does not apply `--no-folding`**
- Rejects paths outside `$HOME`, existing symlinks and existing destinations

---

## Git Hooks

See [`.githooks/`](/.githooks/)

Enable them after cloning:
```
chmod +x .githooks/pre-commit
chmod +x .githooks/commit-msg
git config --local core.hooksPath .githooks
```

[`.githooks/pre-commit`](/.githooks/pre-commit)
- Displays repo status & staged files, requires confirmation
before committing.

[`.githooks/commit-msg`](/.githooks/commit-msg)
- Validates commit messages follow a modified
conventional commit spec. 
- See [fluxdiv/cc_validator](https://github.com/fluxdiv/cc_validator)

---

# Shell

## Initialization timeline

1. Linux initializes environment
2. Bash starts as a login shell
3. `/etc/profile` & `/etc/profile.d/` sourced
4. [`.profile`](/bash/.profile) sourced for PATH
    - Initializes Rust/Cargo
    - Adds various directories to PATH
    - Sources [`.bashrc`](/bash/.bashrc) after PATH initialization
5. [`.bashrc`](/bash/.bashrc) inits bash settings/aliases/prompt

Upon starting fish:

6. Fish inherits the env exported by bash (PATH, etc)
7. Fish sources [`conf.d/*`](/fish/.config/fish/conf.d/)
8. Fish sources [`config.fish`](/fish/.config/fish/config.fish)
    - `private.fish` sourced if present
9. Functions in [`functions/`](/fish/.config/fish/functions/) are loaded when invoked

Upon starting Tmux via `newt`:

10. Tmux starts a server & captures env of process
11. Tmux loads [`tmux.conf`](/tmux/.config/tmux/tmux.conf)
12. Each window gets a Fish shell

Upon opening additional Tmux windows:

13. Window inherits the Tmux env
14. Bash starts as a login shell (default Tmux shell)
15. [`.profile`](/bash/.profile) and [`.bashrc`](/bash/.bashrc) are sourced again

---

## Bash

[`.profile`](/bash/.profile)
- Sourced by bash login shells
- Initializes PATH
- Sources `.bashrc` after PATH initialization

[`.bashrc`](/bash/.bashrc)
- Automatically sourced by interactive non-login bash shells
- Also sourced manually by `.profile`
- Returns early if shell is non-interactive
- Handles bash settings, aliases, history, nvm, starship

---

## Tmux

[`tmux/.config/tmux/tmux.conf`](/tmux/.config/tmux/tmux.conf)
- Loaded when Tmux server starts
- Defines keybindings, behavior, etc

[`tmux/.config/tmux/style.conf`](/tmux/.config/tmux/style.conf)
- Sourced by `tmux.conf`
- Styling

**Environment**
- Tmux captures env of process that starts the server
- New windows inherit the Tmux env

---

## Fish

[`fish/.config/fish/conf.d/*`](/fish/.config/fish/conf.d/)
- Auto-sourced during startup
- Loaded before main `config.fish`

[`fish/.config/fish/functions/`](/fish/.config/fish/functions/)
- One fish function per file, file name == function name
- Loaded on-demand automatically when invoked

[`fish/.config/fish/config.fish`](/fish/.config/fish/config.fish)
- Main Fish config file
- Loaded in both interactive & non-interactive sessions

### Variable scopes using `set`
- `-U` sets universally
  - Is written to disk in fish_variables
  - Persists until explicitly erased via `set -eU`
- `-g` sets global
  - Is not written to fish_variables
  - Is not persisted across new sessions
  - Exists within current Fish session
- `-x` exported to child sessions
  - Makes it accessible to child processes launched from that shell
  - Often combined with scope flags (`-gx`, `-Ux`)
- `-f` function scoped variable
- `-l` block-local variable (includes nested blocks)

Prefer `set -gx` over `set -Ux` in config files.

Using `-gx` in startup config effectively persists the variable by 
recreating it every time Fish starts, without writing to disk.

Global vars take precedence over universal vars of the same name.

- `set --show FOO`
  - Inspect var's value and scope
- `set --names --universal` or `set -nU`
  - List universal var names
- `set -eU FOO`
  - Erase a universal var (deletes from fish_variables)

---

## Starship

[`starship/.config/starship.toml`](/starship/.config/starship.toml)

- Shell prompt config
- Used by both Bash & Fish if installed

---

# Neovim

See [`nvim/.config/nvim/`](/nvim/.config/nvim/)

[`init.lua`](/nvim/.config/nvim/init.lua)
- General settings

[`lua/plugins/`](/nvim/.config/nvim/lua/plugins/)
- Modular plugin configs

[`lua/plugins/LSP.lua`](/nvim/.config/nvim/lua/plugins/LSP.lua)
- LSP config & installation
- Schema associations (see [`Schemas`](#schemas) section below)

[`lua/legend_registry.lua`](/nvim/.config/nvim/lua/legend_registry.lua)
- Central registry for keymaps, commands & functions
- See also: [`plugins/legendary.lua`](/nvim/.config/nvim/lua/plugins/legendary.nvim)

[`lua/utils.lua`](/nvim/.config/nvim/lua/utils.lua)
- Shared utilities

[`after/ftplugin/`](/nvim/.config/nvim/after/ftplugin/)
- Filetype-specific editor settings

---

# Schemas

See [`schemas/.schemas/`](/schemas/.schemas/)

JSON Schemas used by Neovim's language servers to provide autocomplete 
and hover docs when editing config files.

Language servers are configured in [`LSP.lua`](/nvim/.config/nvim/lua/plugins/LSP.lua):
- `taplo` for TOML files
- `jsonls` for JSON files

Included schemas:
- [`cargo.toml.json`](/schemas/.schemas/cargo.toml.json)
- [`starship.toml.json`](/schemas/.schemas/starship.toml.json)

See [`schema_walkthrough.md`](/schemas/.schemas/schema_walkthrough.md)
for instructions on generating schemas for custom applications
& integrating them with the LSP setup.

---

# Tools

[sharkdp/bat](https://github.com/sharkdp/bat)
- `cat` alternative with syntax highlighting
- [Config](/bat/.config/bat/config)

[fluxdiv/bfi](https://github.com/fluxdiv/bfi)
- CLI tool for displaying configurable file & directory information
- [Config](/bfi/.config/bfi/config.json)
