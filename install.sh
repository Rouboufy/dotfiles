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

# Sway
link "config/sway/config" ".config/sway/config"
link "config/sway/status-wrapper.py" ".config/sway/status-wrapper.py"
link "config/sway/wallpaper.conf" ".config/sway/wallpaper.conf"

# i3
link "config/i3/config" ".config/i3/config"
link "config/i3/status-wrapper.py" ".config/i3/status-wrapper.py"
link "config/i3/rofi-network-manager.py" ".config/i3/rofi-network-manager.py"

# Rofi
link "config/rofi/config.rasi" ".config/rofi/config.rasi"
link "config/rofi/i3bar-theme.rasi" ".config/rofi/i3bar-theme.rasi"

# Alacritty
link "config/alacritty/alacritty.toml" ".config/alacritty/alacritty.toml"

# LXQt
for f in "$DOTFILES"/config/lxqt/*.conf; do
    link "config/lxqt/$(basename "$f")" ".config/lxqt/$(basename "$f")"
done

# Scripts
link "scripts/lxqt-i3-session" ".local/bin/lxqt-i3-session"

# Shell
link "shell/bashrc" ".bashrc"
link "shell/bash_profile" ".bash_profile"

# Wallpapers
mkdir -p "$HOME/wallpapers"
for f in "$DOTFILES"/wallpapers/*; do
    cp -n "$f" "$HOME/wallpapers/" 2>/dev/null || true
done

echo "Done! Restart your compositor to apply changes."
