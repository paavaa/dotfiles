#!/bin/sh
cur=$(swaymsg -t get_workspaces | awk '
/^  \{/ { f = 0; n = 0 }
/"num":/ { gsub(/[^0-9]/, "", $2); n = $2 }
/"focused": true/ { f = 1 }
/^  \}/ { if (f && n) cur = n }
END { print (cur ? cur : 1) }
')

case "$1" in
    prev) tgt=$((cur > 1 ? cur - 1 : 1)); swaymsg "workspace number $tgt" ;;
    next) tgt=$((cur < 8 ? cur + 1 : 8)); swaymsg "workspace number $tgt" ;;
    move-prev) tgt=$((cur > 1 ? cur - 1 : 1)); swaymsg "move container to workspace number $tgt, workspace number $tgt" ;;
    move-next) tgt=$((cur < 8 ? cur + 1 : 8)); swaymsg "move container to workspace number $tgt, workspace number $tgt" ;;
esac
