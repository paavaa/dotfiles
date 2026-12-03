#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$HOME/.config"

link_item() {
    local src="$1"
    local dest="$2"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        mv "$dest" "${dest}.bak.$(date +%Y%m%d%H%M%S)"
    fi
    ln -sfn "$src" "$dest"
    echo "Enlazado: $dest -> $src"
}

link_item "$DOTFILES_DIR/.config/hypr" "$HOME/.config/hypr"
link_item "$DOTFILES_DIR/.config/ghostty" "$HOME/.config/ghostty"
link_item "$DOTFILES_DIR/.config/waybar" "$HOME/.config/waybar"
link_item "$DOTFILES_DIR/scripts" "$HOME/scripts"
link_item "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"

chmod +x "$DOTFILES_DIR/scripts/"*.sh "$DOTFILES_DIR/scripts/"*.py 2>/dev/null || true
echo "Listo. Dotfiles aplicados."
