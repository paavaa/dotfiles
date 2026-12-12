#!/bin/sh
if swaymsg -t get_tree | grep -Eq '"scratchpad_state":[[:space:]]*"(fresh|changed)"'; then
    swaymsg 'scratchpad show'
    swaymsg 'floating disable'
else
    swaymsg 'fullscreen toggle'
fi
