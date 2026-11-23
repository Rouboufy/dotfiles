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
printf 'Do you want to setup alacritty ? [y/n] '
read -r doit
case $doit in
    y|Y) link "config/alacritty/alacritty.toml" ".config/alacritty/alacritty.toml" ;;
esac

# Foot
link "config/foot/foot.ini" ".config/foot/foot.ini"

# Sway status line
link "config/sway/status.sh" ".config/sway/status.sh"

# Shell
# link "shell/bashrc" ".bashrc"
# link "shell/bash_profile" ".bash_profile"

# Nvim
link "config/nvim" ".config/nvim"

# Native Gruber Darker colorscheme for Omarchy's Neovim theme integration
link "config/omarchy/themes/gruber-darker/neovim.lua" ".config/omarchy/themes/gruber-darker/neovim.lua"

# Emacs
link "config/emacs" ".emacs.d"

echo "Done!"
