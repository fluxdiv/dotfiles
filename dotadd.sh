#!/usr/bin/env bash
set -euo pipefail

repo="$HOME/.dotfiles"
package="${1:?Usage: dotadd <package> <path>}"
src="$(realpath -s -- "${2:?Missing path}")"

# Only accept paths inside HOME, outside the repository.
if [[ "$src" != "$HOME/"* || "$src" == "$repo" || "$src" == "$repo/"* ]]; then
    echo "Invalid source path"
    exit 1
fi

# Reject invalid package names.
if [[ "$package" == .* || "$package" == */* ]]; then
    echo "Invalid package name"
    exit 1
fi

# Avoid moving nonexistent or already symlinked files.
if [[ ! -e "$src" || "$src" != "$(realpath -- "$src")" || -L "$src" ]]; then
    echo "Source does not exist or is already symlinked"
    exit 1
fi

dest="$repo/$package/${src#"$HOME/"}"

# Prevent overwriting existing repository files.
if [[ -e "$dest" || -L "$dest" ]]; then
    echo "Destination already exists: $dest"
    exit 1
fi

mkdir -p "$(dirname "$dest")"
mv -- "$src" "$dest"

# Preview and apply symlinks.
if stow -d "$repo" -t "$HOME" -nv -- "$package" &&
   stow -d "$repo" -t "$HOME" -v -- "$package"; then
    echo "Successfully stowed: $src"
else
    echo "Stow failed. Your original files are now at: $dest" >&2
    exit 1
fi
