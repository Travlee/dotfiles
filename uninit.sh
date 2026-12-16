#!/usr/bin/env bash
set -e

echo "Removing dotfile symlinks..."

# Remove aliases symlink
if [ -L "$HOME/.aliases" ]; then
    rm "$HOME/.aliases"
    echo "Removed $HOME/.aliases"
fi

# Remove nvim symlink
if [ -L "$HOME/.config/nvim" ]; then
    rm "$HOME/.config/nvim"
    echo "Removed $HOME/.config/nvim"
fi

# Remove tmux symlink
if [ -L "$HOME/.config/tmux" ]; then
    rm "$HOME/.config/tmux"
    echo "Removed $HOME/.config/tmux"
fi

# Remove cheats symlink / binary from /usr/local/bin
if [ -L /usr/local/bin/cheats ] || [ -f /usr/local/bin/cheats ]; then
    echo "Removing /usr/local/bin/cheats..."
    if [ -w /usr/local/bin ]; then
        rm /usr/local/bin/cheats
    else
        sudo rm /usr/local/bin/cheats
    fi
    echo "Removed /usr/local/bin/cheats"
fi

echo "Uninit done."
