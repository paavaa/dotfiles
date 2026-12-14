#!/usr/bin/env python3
import pathlib, site, sys

user_site = pathlib.Path(site.getusersitepackages())
if user_site.is_dir() and str(user_site) not in sys.path:
    sys.path.insert(0, str(user_site))

from wayfire import WayfireSocket

sock = WayfireSocket()
view = sock.get_focused_view()
if not view:
    sys.exit(0)

vid = view["id"]
g = view.get("geometry", {})
x, y, w, h = int(g.get("x", 0)), int(g.get("y", 0)), int(g.get("width", 800)), int(g.get("height", 600))

action = sys.argv[1]
direction = sys.argv[2]
step = int(sys.argv[3]) if len(sys.argv) > 3 else 35

if action == "resize":
    if direction == "left":
        w = max(120, w - step)
    elif direction == "right":
        w += step
    elif direction == "up":
        h = max(80, h - step)
    elif direction == "down":
        h += step
    sock.configure_view(vid, x, y, w, h)
elif action == "move":
    if direction == "left":
        x -= step
    elif direction == "right":
        x += step
    elif direction == "up":
        y -= step
    elif direction == "down":
        y += step
    sock.configure_view(vid, x, y, w, h)
