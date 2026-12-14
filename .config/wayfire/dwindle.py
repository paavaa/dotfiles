#!/usr/bin/env python3
import fcntl, json, os, pathlib, site, subprocess, sys, time

user_site = pathlib.Path(site.getusersitepackages())
if user_site.is_dir() and str(user_site) not in sys.path:
    sys.path.insert(0, str(user_site))

from wayfire import WayfireSocket

OUTER_GAP = 12
INNER_GAP = 10
FLOAT_STATE = pathlib.Path("/tmp/wf-floating.json")
RATIO_STATE = pathlib.Path("/tmp/wf-ratios.json")
ORDER_STATE = pathlib.Path("/tmp/wf-order.json")
FOCUS_STATE = pathlib.Path("/tmp/wf-focused-border.txt")
CLOSE_LOCK = "/tmp/wf-close.lock"

IPC_DIR = pathlib.Path.home() / ".config/wayfire/ipc-scripts"
BORDER_SHADER = pathlib.Path.home() / ".config/wayfire/shaders/focus-border"

FLOAT_APPS = {
    "org.gnome.Calculator",
    "gnome-calculator",
    "galculator",
    "blueman-manager",
    "org.gnome.Nautilus",
    "zoom",
}


def load_json(path, default):
    try:
        return json.loads(path.read_text())
    except Exception:
        return default


def save_json(path, data):
    path.write_text(json.dumps(data))


def load_floating():
    return set(load_json(FLOAT_STATE, []))


def save_floating(ids):
    save_json(FLOAT_STATE, sorted(ids))


def is_floating_app(v):
    app_id = v.get("app-id") or ""
    title = v.get("title") or ""
    if app_id in FLOAT_APPS or "xdg-desktop-portal" in app_id:
        return True
    if title == "Picture-in-Picture":
        return True
    return False


def apply_focus_border(sock, vid=None):
    if not BORDER_SHADER.exists():
        return
    cur = sock.get_focused_view()
    if not cur:
        return
    if not vid:
        vid = cur.get("id")
    if not vid:
        return

    is_fs = bool(cur.get("fullscreen"))
    if not is_fs:
        g = cur.get("geometry") or {}
        if g.get("x") == 0 and g.get("y") == 0 and g.get("width", 0) >= 1920 and g.get("height", 0) >= 1080:
            is_fs = True

    try:
        prev = int(FOCUS_STATE.read_text().strip())
    except Exception:
        prev = None

    from wayfire.extra.wpe import WPE
    wpe = WPE(sock)
    no_border = BORDER_SHADER.parent / "no-border"

    def clear_border(target_id):
        if not target_id:
            return
        try:
            if no_border.exists():
                wpe.set_view_shader(target_id, str(no_border))
            wpe.unset_view_shader(target_id)
        except Exception:
            pass

    if is_fs:
        clear_border(prev)
        clear_border(vid)
        FOCUS_STATE.unlink(missing_ok=True)
        return

    if prev == vid:
        return

    clear_border(prev)
    try:
        wpe.set_view_shader(vid, str(BORDER_SHADER))
    except Exception:
        pass
    FOCUS_STATE.write_text(str(vid))



def dwindle_rects(views, x, y, w, h, ratios, depth=0, horizontal=True):
    if not views:
        return []
    if len(views) == 1:
        return [(views[0], (x, y, w, h))]
    ratio = max(0.20, min(0.80, float(ratios.get(str(depth), 0.5))))
    if horizontal:
        w1 = int((w - INNER_GAP) * ratio)
        w2 = w - INNER_GAP - w1
        return [(views[0], (x, y, w1, h))] + dwindle_rects(
            views[1:], x + w1 + INNER_GAP, y, w2, h, ratios, depth + 1, not horizontal
        )
    h1 = int((h - INNER_GAP) * ratio)
    h2 = h - INNER_GAP - h1
    return [(views[0], (x, y, w, h1))] + dwindle_rects(
        views[1:], x, y + h1 + INNER_GAP, w, h2, ratios, depth + 1, not horizontal
    )


def sync_order(ws_key, views, all_orders):
    current_ids = [v["id"] for v in sorted(views, key=lambda item: item.get("id", 0))]
    saved = [i for i in all_orders.get(ws_key, []) if i in current_ids]
    for i in current_ids:
        if i not in saved:
            saved.append(i)
    all_orders[ws_key] = saved
    by_id = {v["id"]: v for v in views}
    return [by_id[i] for i in saved]


def get_workspace_buckets(sock):
    outputs = sock.list_outputs()
    views = sock.list_views()
    floating_ids = load_floating()
    alive_ids = {v.get("id") for v in views}
    if floating_ids - alive_ids:
        floating_ids &= alive_ids
        save_floating(floating_ids)

    all_orders = load_json(ORDER_STATE, {})
    result = []
    for out in outputs:
        oid = out.get("id")
        geom = out.get("geometry", {})
        work = out.get("workarea", geom)
        ws_info = out.get("workspace", {})
        cur_ws = int(ws_info.get("x", 0))
        grid_w = int(ws_info.get("grid_width", 8)) or 8
        ox = int(geom.get("x", 0))
        oy = int(geom.get("y", 0))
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
            cx = int(vg.get("x", 0)) + int(vg.get("width", 0)) // 2 - ox
            ws_idx = cur_ws + (cx // ow)
            if 0 <= ws_idx < grid_w:
                buckets[ws_idx].append(v)

        for ws_idx in buckets:
            buckets[ws_idx] = sync_order(f"{oid}:{ws_idx}", buckets[ws_idx], all_orders)
        result.append((out, cur_ws, ox, oy, ow, oh, work, buckets))

    save_json(ORDER_STATE, all_orders)
    return result


def retile(sock):
    all_ratios = load_json(RATIO_STATE, {})
    for out, cur_ws, ox, oy, ow, oh, work, buckets in get_workspace_buckets(sock):
        oid = out.get("id")
        base_x = int(work.get("x", ox))
        base_y = int(work.get("y", oy))
        base_w = int(work.get("width", ow))
        base_h = int(work.get("height", oh))

        for ws_idx, tiled in buckets.items():
            if not tiled:
                continue
            offset_x = (ws_idx - cur_ws) * ow
            bx = base_x + offset_x + OUTER_GAP
            by = base_y + OUTER_GAP
            bw = base_w - 2 * OUTER_GAP
            bh = base_h - 2 * OUTER_GAP
            ws_ratios = all_ratios.get(f"{oid}:{ws_idx}", {})

            for v, (rx, ry, rw, rh) in dwindle_rects(tiled, bx, by, bw, bh, ws_ratios, 0, True):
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


def find_neighbor(sock, cur, direction, only_tiled=False):
    out = sock.get_focused_output()
    if not cur or not out:
        return None
    og = out.get("geometry", {})
    ox, oy = int(og.get("x", 0)), int(og.get("y", 0))
    ow, oh = int(og.get("width", 1920)) or 1920, int(og.get("height", 1080)) or 1080

    cg = cur.get("geometry", {})
    cx = int(cg.get("x", 0)) + int(cg.get("width", 0)) // 2
    cy = int(cg.get("y", 0)) + int(cg.get("height", 0)) // 2
    floating_ids = load_floating()

    best_v = None
    best_score = 10**15
    for v in sock.list_views():
        if v.get("id") == cur.get("id"):
            continue
        if not v.get("mapped", True) or v.get("minimized", False):
            continue
        if v.get("role") != "toplevel" and v.get("type") != "toplevel":
            continue
        if only_tiled and (v.get("id") in floating_ids or is_floating_app(v)):
            continue
        vg = v.get("geometry", {})
        vx = int(vg.get("x", 0)) + int(vg.get("width", 0)) // 2
        vy = int(vg.get("y", 0)) + int(vg.get("height", 0)) // 2
        if not (ox <= vx < ox + ow and oy <= vy < oy + oh):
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

        score = (abs(dx) + abs(dy) * 3) if direction in ("left", "right") else (abs(dy) + abs(dx) * 3)
        if score < best_score:
            best_score = score
            best_v = v
    return best_v


def focus_dir(sock, direction):
    cur = sock.get_focused_view()
    target = find_neighbor(sock, cur, direction, only_tiled=False)
    if target is not None:
        sock.set_focus(target["id"])
        apply_focus_border(sock, target["id"])


def swap_dir(sock, direction):
    cur = sock.get_focused_view()
    if not cur:
        return
    vid = cur["id"]
    floating_ids = load_floating()
    if vid in floating_ids or is_floating_app(cur):
        g = cur.get("geometry", {})
        x, y = int(g.get("x", 0)), int(g.get("y", 0))
        w, h = int(g.get("width", 800)), int(g.get("height", 600))
        step = 45
        if direction == "left":
            x -= step
        elif direction == "right":
            x += step
        elif direction == "up":
            y -= step
        elif direction == "down":
            y += step
        sock.configure_view(vid, x, y, w, h)
        return

    target = find_neighbor(sock, cur, direction, only_tiled=True)
    if not target:
        return
    tid = target["id"]
    all_orders = load_json(ORDER_STATE, {})
    for key, ids in all_orders.items():
        if vid in ids and tid in ids:
            i, j = ids.index(vid), ids.index(tid)
            ids[i], ids[j] = ids[j], ids[i]
            save_json(ORDER_STATE, all_orders)
            retile(sock)
            sock.set_focus(vid)
            apply_focus_border(sock, vid)
            return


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
        ox, oy = int(geom.get("x", 0)), int(geom.get("y", 0))
        ow = int(geom.get("width", 1920)) or 1920
        oh = int(geom.get("height", 1080)) or 1080
        fw, fh = int(ow * 0.58), int(oh * 0.62)
        fx, fy = ox + (ow - fw) // 2, oy + (oh - fh) // 2
        sock.configure_view(vid, fx, fy, fw, fh)


def resize_dir(sock, direction):
    cur = sock.get_focused_view()
    if not cur:
        return
    vid = cur["id"]
    floating_ids = load_floating()
    if vid in floating_ids or is_floating_app(cur):
        g = cur.get("geometry", {})
        x, y = int(g.get("x", 0)), int(g.get("y", 0))
        w, h = int(g.get("width", 800)), int(g.get("height", 600))
        step = 40
        if direction == "left":
            w = max(160, w - step)
        elif direction == "right":
            w += step
        elif direction == "up":
            h = max(120, h - step)
        elif direction == "down":
            h += step
        sock.configure_view(vid, x, y, w, h)
        return

    all_ratios = load_json(RATIO_STATE, {})
    for out, cur_ws, ox, oy, ow, oh, work, buckets in get_workspace_buckets(sock):
        oid = out.get("id")
        tiled = buckets.get(cur_ws, [])
        ids = [v["id"] for v in tiled]
        if vid not in ids or len(ids) < 2:
            continue
        idx = ids.index(vid)
        key = f"{oid}:{cur_ws}"
        ws_ratios = all_ratios.setdefault(key, {})
        if direction in ("left", "right"):
            even_depths = [d for d in range(len(ids) - 1) if d % 2 == 0 and d <= idx]
            if not even_depths:
                continue
            target_d = even_depths[-1]
            delta = 0.05 if direction == "right" else -0.05
            if idx > target_d:
                delta = -delta
            cur_r = float(ws_ratios.get(str(target_d), 0.5))
            ws_ratios[str(target_d)] = round(max(0.20, min(0.80, cur_r + delta)), 2)
        else:
            odd_depths = [d for d in range(len(ids) - 1) if d % 2 == 1 and d <= idx]
            if not odd_depths:
                continue
            target_d = odd_depths[-1]
            delta = 0.05 if direction == "down" else -0.05
            if idx > target_d:
                delta = -delta
            cur_r = float(ws_ratios.get(str(target_d), 0.5))
            ws_ratios[str(target_d)] = round(max(0.20, min(0.80, cur_r + delta)), 2)
        save_json(RATIO_STATE, all_ratios)
        retile(sock)
        return


def close_focused(sock):
    fd = os.open(CLOSE_LOCK, os.O_CREAT | os.O_RDWR, 0o600)
    fcntl.flock(fd, fcntl.LOCK_EX)
    try:
        raw = os.pread(fd, 64, 0).decode().strip()
        now = time.monotonic()
        if raw and (now - float(raw)) < 0.45:
            return
        os.ftruncate(fd, 0)
        os.pwrite(fd, str(now).encode(), 0)
    finally:
        fcntl.flock(fd, fcntl.LOCK_UN)
        os.close(fd)

    cur = sock.get_focused_view()
    if not cur:
        return
    vid = cur.get("id")
    if not vid:
        return
    try:
        sock.close_view(vid)
    except Exception:
        sock.send_json({"method": "window-rules/close-view", "data": {"id": vid}})


def main():
    if len(sys.argv) > 1 and sys.argv[1] == "--close":
        close_focused(WayfireSocket())
        return
    if len(sys.argv) > 1 and sys.argv[1] == "--toggle-float":
        toggle_float(WayfireSocket())
        return
    if len(sys.argv) > 2 and sys.argv[1] == "--focus":
        focus_dir(WayfireSocket(), sys.argv[2])
        return
    if len(sys.argv) > 2 and sys.argv[1] == "--swap":
        swap_dir(WayfireSocket(), sys.argv[2])
        return
    if len(sys.argv) > 2 and sys.argv[1] == "--resize":
        resize_dir(WayfireSocket(), sys.argv[2])
        return

    while True:
        try:
            watch_sock = WayfireSocket()
            sock = WayfireSocket()
            retile(sock)
            apply_focus_border(sock)
            watch_sock.watch()
            while True:
                ev = watch_sock.read_next_event()
                name = ev.get("event", "")
                if name == "view-focused":
                    view = ev.get("view") or {}
                    apply_focus_border(sock, view.get("id"))
                elif name in (
                    "view-mapped",
                    "view-unmapped",
                    "view-minimized",
                    "view-fullscreened",
                    "wset-workspace-changed",
                ):
                    time.sleep(0.02)
                    retile(sock)
                    apply_focus_border(sock)
        except Exception:
            time.sleep(0.5)


if __name__ == "__main__":
    main()
