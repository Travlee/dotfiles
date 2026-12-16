#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Setting up dotfiles from $DOTFILES_DIR..."

mkdir -p "$HOME/.config"

# Symlink configs
ln -sf "$DOTFILES_DIR/.aliases" "$HOME/.aliases"
ln -snf "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
ln -snf "$DOTFILES_DIR/tmux" "$HOME/.config/tmux"

# Make scripts executable
chmod +x "$DOTFILES_DIR/scripts/cheats"

# Link cheats to /usr/local/bin
echo "Linking cheats to /usr/local/bin..."
if [ -w /usr/local/bin ]; then
    ln -sf "$DOTFILES_DIR/scripts/cheats" /usr/local/bin/cheats
else
    sudo ln -sf "$DOTFILES_DIR/scripts/cheats" /usr/local/bin/cheats
fi

echo "Init done."
