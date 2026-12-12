#!/bin/sh
export LANG=C.UTF-8
if pkill -x rofi >/dev/null 2>&1; then
    exit 0
fi
if [ -x "$HOME/.config/rofi/launchers/type-2/launcher.sh" ]; then
    exec "$HOME/.config/rofi/launchers/type-2/launcher.sh"
fi
exec rofi -show drun
