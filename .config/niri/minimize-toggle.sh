#!/usr/bin/env bash
CLI="biri"
command -v biri >/dev/null 2>&1 || CLI="niri"

STATE_FILE="/tmp/niri-minimized-win.id"
SCRATCH_WS=9

FOCUSED_JSON=$($CLI msg -j focused-window 2>/dev/null)
FOCUSED_ID=$(echo "$FOCUSED_JSON" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('id',''))" 2>/dev/null)

if [ -f "$STATE_FILE" ]; then
    SAVED_ID=$(cat "$STATE_FILE")
    WIN_EXISTS=$($CLI msg -j windows 2>/dev/null | python3 -c "import sys,json; ids=[str(w.get('id')) for w in json.load(sys.stdin)]; print('yes' if '$SAVED_ID' in ids else 'no')" 2>/dev/null)

    if [ "$WIN_EXISTS" = "yes" ]; then
        CUR_WS=$($CLI msg -j workspaces 2>/dev/null | python3 -c "import sys,json; ws=[w for w in json.load(sys.stdin) if w.get('is_focused')]; print(ws[0].get('idx',1) if ws else 1)" 2>/dev/null)
        $CLI msg action move-window-to-workspace --focus false --window-id "$SAVED_ID" "$CUR_WS"
        $CLI msg action focus-window --id "$SAVED_ID"
        rm -f "$STATE_FILE"
        exit 0
    else
        rm -f "$STATE_FILE"
    fi
fi

if [ -n "$FOCUSED_ID" ]; then
    echo "$FOCUSED_ID" > "$STATE_FILE"
    $CLI msg action move-window-to-workspace --focus false --window-id "$FOCUSED_ID" "$SCRATCH_WS"
fi
