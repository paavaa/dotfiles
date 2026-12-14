#!/usr/bin/env python3
import json, pathlib, site, sys, time

user_site = pathlib.Path(site.getusersitepackages())
if user_site.is_dir() and str(user_site) not in sys.path:
    sys.path.insert(0, str(user_site))

from wayfire import WayfireSocket

def get_ws_state(sock):
    out = sock.get_focused_output()
    ws = out.get("workspace", {})
    cur = int(ws.get("x", 0)) + 1
    total = int(ws.get("grid_width", 8))
    out_id = out.get("id", 1)
    geom = out.get("geometry", {})
    ow = int(geom.get("width", 1920)) or 1920

    occupied = {cur}
    try:
        for v in sock.list_views():
            if not v.get("mapped") or v.get("minimized"):
                continue
            if v.get("role") != "toplevel":
                continue
            g = v.get("geometry", {})
            cx = int(g.get("x", 0)) + int(g.get("width", 0)) // 2
            ws_idx = (cur - 1) + (cx // ow) + 1
            if 1 <= ws_idx <= total:
                occupied.add(ws_idx)
    except Exception:
        pass

    return cur, total, out_id, occupied

def goto_ws(sock, target_1based):
    _, total, out_id, _ = get_ws_state(sock)
    nxt = max(0, min(total - 1, target_1based - 1))
    if hasattr(sock, "set_workspace"):
        sock.set_workspace(nxt, 0, out_id)
    else:
        sock.send_json({"method": "vswitch/set-workspace", "data": {"x": nxt, "y": 0, "output-id": out_id}})

def step_ws(sock, delta):
    cur, total, _, _ = get_ws_state(sock)
    nxt = ((cur - 1 + delta) % total) + 1
    goto_ws(sock, nxt)

if len(sys.argv) > 1 and sys.argv[1] == "--goto":
    goto_ws(WayfireSocket(), int(sys.argv[2]))
    sys.exit(0)

if len(sys.argv) > 1 and sys.argv[1] in ("--next", "--prev"):
    step_ws(WayfireSocket(), 1 if sys.argv[1] == "--next" else -1)
    sys.exit(0)

ws_num = int(sys.argv[1])

def emit(cur, occupied):
    if ws_num == cur:
        cls = "focused"
    elif ws_num in occupied:
        cls = "occupied"
    else:
        cls = "empty"
    print(json.dumps({"text": str(ws_num), "class": cls}), flush=True)

while True:
    try:
        sock = WayfireSocket()
        cur, _, _, occ = get_ws_state(sock)
        emit(cur, occ)
        sock.watch()
        while True:
            sock.read_next_event()
            cur, _, _, occ = get_ws_state(sock)
            emit(cur, occ)
    except Exception:
        time.sleep(0.5)
