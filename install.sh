#!/bin/sh
# Dotfiles installer - creates symlinks for all config files
# Usage: ./install.sh

set -e

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
    src="$DOTFILES/$1"
    dest="$HOME/$2"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        mv "$dest" "$dest.bak"
        echo "Backed up $dest -> $dest.bak"
    fi
    ln -sf "$src" "$dest"
    echo "Linked $src -> $dest"
}

echo "Installing dotfiles..."

# Alacritty
if input("Do you want want to setup alacritty y/n ?") == y:
    link "config/alacritty/alacritty.toml" ".config/alacritty/alacritty.toml"
fi


# Shell
link "shell/bashrc" ".bashrc"
link "shell/bash_profile" ".bash_profile"

#Nvim
link "config/nvim" ".config/nvim"

echo "Done!
