#!/bin/sh
AREA=$(slurp) || exit 0
case "$1" in
    copy)
        grim -g "$AREA" - | wl-copy
        ;;
    save)
        DIR="$HOME/Imágenes/Screenshots"
        mkdir -p "$DIR"
        grim -g "$AREA" - | tee "$DIR/$(date +%Y-%m-%d_%H-%M-%S).png" | wl-copy
        ;;
esac
