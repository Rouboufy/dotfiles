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
read -n1 -p "Do you want to setup alacritty ? [y/n]" doit
case $doit in
    y|Y) echo link "config/alacritty/alacritty.toml" ".config/alacritty/alacritty.toml";;
    n|N) continue ;;
    *)  break 
esac

# Shell
# link "shell/bashrc" ".bashrc"
# link "shell/bash_profile" ".bash_profile"

#Nvim
link "config/nvim" ".config/nvim"
#
# emacs setup
link "config/emacs" ".config/emacs"

echo "Done!"
