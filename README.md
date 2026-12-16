# dotfiles

My dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

# Readme Contents
- [Git Hooks](#git-hooks)
- [Shell](#shell)
    - [Bash](#bash)
    - [Tmux](#tmux)
    - [Fish](#fish)

# Git Hooks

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
