#!/bin/sh
STATE="/tmp/sway-desktop-$(id -u).ids"
if [ -s "$STATE" ]; then
    while IFS= read -r id; do
        [ -n "$id" ] && swaymsg "[con_id=$id] move workspace current, floating disable" >/dev/null 2>&1
    done < "$STATE"
    rm -f "$STATE"
    exit 0
fi

if command -v python3 >/dev/null 2>&1; then
    swaymsg -t get_tree | python3 -c '
import json, sys

tree = json.load(sys.stdin)

def find_focused_ws(node):
    if node.get("type") == "workspace":
        stack = [node]
        while stack:
            cur = stack.pop()
            if cur.get("focused"):
                return node
            stack.extend(cur.get("nodes", []))
            stack.extend(cur.get("floating_nodes", []))
    for child in node.get("nodes", []):
        res = find_focused_ws(child)
        if res:
            return res
    return None

def collect_ids(node, out):
    if not node.get("nodes") and not node.get("floating_nodes") and node.get("pid"):
        out.append(str(node["id"]))
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        collect_ids(child, out)

ws = find_focused_ws(tree)
if ws:
    ids = []
    collect_ids(ws, ids)
    print("\n".join(ids))
' > "$STATE"
    if [ -s "$STATE" ]; then
        while IFS= read -r id; do
            [ -n "$id" ] && swaymsg "[con_id=$id] move scratchpad" >/dev/null 2>&1
        done < "$STATE"
    else
        rm -f "$STATE"
    fi
fi
