#!/usr/bin/env python3
import json
import os
import pathlib
import site
import sys
import time

user_site = pathlib.Path(site.getusersitepackages())
if user_site.is_dir() and str(user_site) not in sys.path:
    sys.path.insert(0, str(user_site))

from wayfire import WayfireSocket

OUTER_GAP = 7
INNER_GAP = 10
FLOAT_STATE = pathlib.Path("/tmp/wf-floating.json")
FLOAT_APPS = {
    "org.gnome.Calculator",
    "gnome-calculator",
    "galculator",
    "blueman-manager",
    "org.gnome.Nautilus",
    "zoom",
}

def load_floating():
    try:
        return set(json.loads(FLOAT_STATE.read_text()))
    except Exception:
        return set()

def save_floating(ids):
    FLOAT_STATE.write_text(json.dumps(sorted(ids)))

def is_floating_app(v):
    app_id = v.get("app-id") or ""
    title = v.get("title") or ""
    if app_id in FLOAT_APPS or "xdg-desktop-portal" in app_id:
        return True
    if title == "Picture-in-Picture":
        return True
    return False

def dwindle_rects(views, x, y, w, h, horizontal=True):
    if not views:
        return []
    if len(views) == 1:
        return [(views[0], (x, y, w, h))]
    if horizontal:
        w1 = (w - INNER_GAP) // 2
        w2 = w - INNER_GAP - w1
        return [(views[0], (x, y, w1, h))] + dwindle_rects(
            views[1:], x + w1 + INNER_GAP, y, w2, h, not horizontal
        )
    h1 = (h - INNER_GAP) // 2
    h2 = h - INNER_GAP - h1
    return [(views[0], (x, y, w, h1))] + dwindle_rects(
        views[1:], x, y + h1 + INNER_GAP, w, h2, not horizontal
    )

def retile(sock):
    outputs = sock.list_outputs()
    views = sock.list_views()
    floating_ids = load_floating()
    alive_ids = {v.get("id") for v in views}
    if floating_ids - alive_ids:
        floating_ids &= alive_ids
        save_floating(floating_ids)

    for out in outputs:
        oid = out.get("id")
        geom = out.get("geometry", {})
        work = out.get("workarea", geom)
        ws_info = out.get("workspace", {})
        cur_ws = int(ws_info.get("x", 0))
        grid_w = int(ws_info.get("grid_width", 8)) or 8
        ow = int(geom.get("width", 1920)) or 1920
        oh = int(geom.get("height", 1080)) or 1080

        buckets = {i: [] for i in range(grid_w)}
        for v in views:
            if v.get("output-id") != oid:
                continue
            if not v.get("mapped", True) or v.get("minimized", False) or v.get("fullscreen", False):
                continue
            if v.get("role") != "toplevel" and v.get("type") != "toplevel":
                continue
            if v.get("parent", -1) not in (-1, 0, None):
                continue
            vid = v.get("id")
            if vid in floating_ids or is_floating_app(v):
                continue

            vg = v.get("geometry", {})
            cx = int(vg.get("x", 0)) + int(vg.get("width", 0)) // 2
            ws_idx = cur_ws + (cx // ow)
            if 0 <= ws_idx < grid_w:
                buckets[ws_idx].append(v)

        base_x = int(work.get("x", 0))
        base_y = int(work.get("y", 0))
        base_w = int(work.get("width", ow))
        base_h = int(work.get("height", oh))

        for ws_idx, tiled in buckets.items():
            if not tiled:
                continue
            tiled.sort(key=lambda item: item.get("id", 0))
            offset_x = (ws_idx - cur_ws) * ow
            bx = base_x + offset_x + OUTER_GAP
            by = base_y + OUTER_GAP
            bw = base_w - 2 * OUTER_GAP
            bh = base_h - 2 * OUTER_GAP

            for v, (rx, ry, rw, rh) in dwindle_rects(tiled, bx, by, bw, bh, True):
                vg = v.get("geometry", {})
                rx, ry = int(rx), int(ry)
                rw, rh = max(120, int(rw)), max(90, int(rh))
                if (
                    abs(int(vg.get("x", 0)) - rx) > 2
                    or abs(int(vg.get("y", 0)) - ry) > 2
                    or abs(int(vg.get("width", 0)) - rw) > 2
                    or abs(int(vg.get("height", 0)) - rh) > 2
                ):
                    sock.configure_view(v["id"], rx, ry, rw, rh)

def toggle_float(sock):
    view = sock.get_focused_view()
    if not view:
        return
    vid = view["id"]
    floating_ids = load_floating()
    if vid in floating_ids:
        floating_ids.remove(vid)
        save_floating(floating_ids)
        retile(sock)
    else:
        floating_ids.add(vid)
        save_floating(floating_ids)
        out = sock.get_focused_output()
        geom = out.get("geometry", {})
        ow = int(geom.get("width", 1920)) or 1920
        oh = int(geom.get("height", 1080)) or 1080
        fw, fh = int(ow * 0.58), int(oh * 0.62)
        fx, fy = (ow - fw) // 2, (oh - fh) // 2
        sock.configure_view(vid, fx, fy, fw, fh)

def focus_dir(sock, direction):
    cur = sock.get_focused_view()
    if not cur:
        return
    cg = cur.get("geometry", {})
    cx = int(cg.get("x", 0)) + int(cg.get("width", 0)) // 2
    cy = int(cg.get("y", 0)) + int(cg.get("height", 0)) // 2

    best_id = None
    best_dist = 10**12
    for v in sock.list_views():
        if v.get("id") == cur.get("id"):
            continue
        if not v.get("mapped", True) or v.get("minimized", False):
            continue
        if v.get("role") != "toplevel" and v.get("type") != "toplevel":
            continue
        vg = v.get("geometry", {})
        vx = int(vg.get("x", 0)) + int(vg.get("width", 0)) // 2
        vy = int(vg.get("y", 0)) + int(vg.get("height", 0)) // 2
        if not (0 <= vx < 1920 and 0 <= vy < 1080):
            continue
        dx, dy = vx - cx, vy - cy
        if direction == "left" and dx >= -10:
            continue
        if direction == "right" and dx <= 10:
            continue
        if direction == "up" and dy >= -10:
            continue
        if direction == "down" and dy <= 10:
            continue
        dist = dx * dx + dy * dy
        if dist < best_dist:
            best_dist = dist
            best_id = v["id"]
    if best_id is not None:
        sock.set_focus(best_id)

def main():
    if len(sys.argv) > 1 and sys.argv[1] == "--toggle-float":
        toggle_float(WayfireSocket())
        return
    if len(sys.argv) > 2 and sys.argv[1] == "--focus":
        focus_dir(WayfireSocket(), sys.argv[2])
        return

    while True:
        try:
            sock = WayfireSocket()
            retile(sock)
            sock.watch()
            while True:
                ev = sock.read_next_event()
                name = ev.get("event", "")
                if name in (
                    "view-mapped",
                    "view-unmapped",
                    "view-minimized",
                    "view-fullscreened",
                    "wset-workspace-changed",
                ):
                    time.sleep(0.02)
                    retile(sock)
        except Exception:
            time.sleep(0.5)

if __name__ == "__main__":
    main()
