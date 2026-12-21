#!/usr/bin/env python3
"""niri-late-rules: apply niri window rules after a window's title settles.

niri applies properties like `open-floating` and `default-column-width` only
when the window is created. Some apps open with a generic title and only later
change it to the final one, so rules matching the final title never fire.

This daemon watches niri's IPC event stream and applies matching rules from a
JSON config once the final title appears. Each rule is applied once per window
ID, so it won't keep fighting later manual resizes.

Config format: a JSON list of objects with optional keys:
  app_id      regex matched anywhere against the window app ID
  title       regex matched anywhere against the window title
  floating    true/false to move the window into the floating/tiling layout
  width       fixed width in logical pixels
  height      fixed height in logical pixels
  position    object with x, y, relative_to/relative-to (niri
              default-floating-position semantics); x/y default to 0,
              relative_to defaults to top-left. Allowed values: top-left,
              top-right, bottom-left, bottom-right, top, bottom, left, right.
              For corners, x and y are padding/insets from that corner:
              top-right x=5 y=5 means 5px from the right edge and 5px from
              the top edge. For top/bottom x is an offset from horizontal
              centre; for left/right y is an offset from vertical centre.
              x/y/relative_to may also be given at the top level.

Usage: niri-late-rules.py [config.json]
Default config: ~/.config/niri/late-rules.json
"""
import json
import math
import os
import queue
import re
import socket
import sys
import threading

DEFAULT_CONFIG = os.path.expanduser("~/.config/niri/late-rules.json")

EVENTS_THAT_MATTER = (
    "WindowsChanged", "WindowOpenedOrChanged", "WindowClosed",
)


# ---- niri IPC ---------------------------------------------------------------

class Niri:
    """Minimal newline-delimited JSON client for the niri IPC socket."""

    def __init__(self):
        path = os.environ.get("NIRI_SOCKET")
        if not path:
            raise RuntimeError("NIRI_SOCKET is not set")
        self.path = path
        self.sock = None
        self.f = None
        self.lock = threading.Lock()

    def close(self):
        for close in (getattr(self.f, "close", None), getattr(self.sock, "close", None)):
            if close:
                try:
                    close()
                except OSError:
                    pass
        self.sock = self.f = None

    def _send(self, obj):
        with self.lock:
            if self.sock is None:
                self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
                self.sock.connect(self.path)
                self.f = self.sock.makefile("rwb")
            try:
                self.f.write((json.dumps(obj) + "\n").encode())
                self.f.flush()
                line = self.f.readline()
                if not line:
                    raise ConnectionError("niri closed the connection")
                return json.loads(line)
            except Exception:
                self.close()
                raise

    def query(self, name):
        reply = self._send(name)
        if "Err" in reply:
            raise RuntimeError(reply["Err"])
        ok = reply.get("Ok")
        return ok.get(name) if isinstance(ok, dict) else None

    def action(self, action):
        reply = self._send({"Action": action})
        if "Err" in reply:
            raise RuntimeError(reply["Err"])


_client = None


def client():
    global _client
    if _client is None:
        _client = Niri()
    return _client


def event_reader(q):
    """Read the niri event stream straight off its own socket connection."""
    try:
        sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        sock.connect(os.environ["NIRI_SOCKET"])
        sock.sendall(b'"EventStream"\n')
        f = sock.makefile("rb")
        f.readline()  # {"Ok":"Handled"}
        while True:
            line = f.readline()
            if not line:
                break
            try:
                ev = json.loads(line)
            except json.JSONDecodeError:
                continue
            if any(k in ev for k in EVENTS_THAT_MATTER):
                q.put(ev)
    except Exception as e:  # keep the daemon alive; service will restart it
        print(f"niri-late-rules: event stream: {e}", file=sys.stderr)
    q.put(None)


# ---- config -----------------------------------------------------------------

def compile_opt(pattern, field):
    if pattern is None:
        return None
    try:
        return re.compile(pattern)
    except re.error as e:
        raise ValueError(f"invalid {field} regex {pattern!r}: {e}") from e


RELATIVE_TO = {
    "top-left", "top-right", "bottom-left", "bottom-right",
    "top", "bottom", "left", "right",
}


def parse_position(item, i):
    pos = item.get("position")
    if pos is None:
        if not any(k in item for k in ("x", "y", "relative_to", "relative-to")):
            return None
        pos = {k: item[k] for k in ("x", "y", "relative_to", "relative-to")
               if k in item}
    elif not isinstance(pos, dict):
        raise ValueError(f"rule {i} position must be an object")
    x = pos.get("x", 0)
    y = pos.get("y", 0)
    for name, value in (("x", x), ("y", y)):
        if (isinstance(value, bool)
                or not isinstance(value, (int, float))
                or not math.isfinite(value)):
            raise ValueError(f"rule {i} position {name} must be a number")
    relative_to = pos.get("relative_to", pos.get("relative-to", "top-left"))
    if relative_to not in RELATIVE_TO:
        raise ValueError(
            f"rule {i} position relative_to must be one of "
            f"{', '.join(sorted(RELATIVE_TO))}")
    return {"x": float(x), "y": float(y), "relative_to": relative_to}


def load_rules(path):
    with open(path, encoding="utf-8") as f:
        raw = json.load(f)
    if not isinstance(raw, list):
        raise ValueError("config must be a JSON list of rule objects")
    rules = []
    for i, item in enumerate(raw):
        if not isinstance(item, dict):
            raise ValueError(f"rule {i} must be an object")
        app_id = compile_opt(item.get("app_id"), f"rule {i} app_id")
        title = compile_opt(item.get("title"), f"rule {i} title")
        if app_id is None and title is None:
            raise ValueError(f"rule {i} needs at least one of app_id/title")
        floating = item.get("floating")
        if floating is not None and not isinstance(floating, bool):
            raise ValueError(f"rule {i} floating must be true/false")
        width = item.get("width")
        height = item.get("height")
        for name, value in (("width", width), ("height", height)):
            if (isinstance(value, bool)
                    or (value is not None
                        and (not isinstance(value, int) or value <= 0))):
                raise ValueError(f"rule {i} {name} must be a positive integer")
        rules.append({
            "app_id": app_id,
            "title": title,
            "floating": floating,
            "width": width,
            "height": height,
            "position": parse_position(item, i),
        })
    return rules


# ---- rule application ---------------------------------------------------------

def size_of(w):
    layout = w.get("layout") or {}
    s = layout.get("tile_size") or layout.get("window_size")
    return (int(s[0]), int(s[1])) if s else None


def matches(rule, w):
    if rule["app_id"] and not rule["app_id"].search(w.get("app_id") or ""):
        return False
    if rule["title"] and not rule["title"].search(w.get("title") or ""):
        return False
    return True


def max_off_screen(size):
    """How far niri lets a floating window hang off the working-area edge."""
    min_on = min(75.0, max(10.0, size / 4.0))
    return max(0.0, size - min_on)


def place_window(wid, pos, ww, wh):
    """Move a floating window using niri default-floating-position semantics."""
    rel = pos["relative_to"]
    x, y = pos["x"], pos["y"]
    if rel in ("top-right", "bottom-right", "right"):
        # SetProportion(100) anchors the top-left at the clamp limit, leaving
        # min(75, max(10, size/4)) px on screen, so account for that overshoot.
        ax, dx = {"SetProportion": 100.0}, -(x + max_off_screen(ww))
    elif rel in ("top", "bottom"):
        ax, dx = {"SetProportion": 50.0}, x - ww / 2
    else:
        ax, dx = {"SetFixed": x}, None

    if rel in ("bottom-left", "bottom-right", "bottom"):
        ay, dy = {"SetProportion": 100.0}, -(y + max_off_screen(wh))
    elif rel in ("left", "right"):
        ay, dy = {"SetProportion": 50.0}, y - wh / 2
    else:
        ay, dy = {"SetFixed": y}, None

    if dx is None and dy is None:
        client().action({"MoveFloatingWindow": {
            "id": wid, "x": ax, "y": ay}})
        return
    client().action({"MoveFloatingWindow": {
        "id": wid, "x": ax, "y": ay}})
    client().action({"MoveFloatingWindow": {
        "id": wid,
        "x": {"AdjustFixed": dx or 0.0},
        "y": {"AdjustFixed": dy or 0.0}}})


def apply_rule(w, rule):
    wid = w["id"]
    want_floating = rule["floating"]
    toggled = False
    if want_floating is not None and bool(w.get("is_floating")) != want_floating:
        client().action({"ToggleWindowFloating": {"id": wid}})
        toggled = True
    size = size_of(w)
    width, height = rule["width"], rule["height"]
    if width is not None and (toggled or not size or size[0] != width):
        client().action({"SetWindowWidth": {
            "id": wid, "change": {"SetFixed": width}}})
    if height is not None and (toggled or not size or size[1] != height):
        client().action({"SetWindowHeight": {
            "id": wid, "change": {"SetFixed": height}}})
    if rule["position"] is not None:
        ww = width if width is not None else (size[0] if size else None)
        wh = height if height is not None else (size[1] if size else None)
        if ww is not None and wh is not None:
            place_window(wid, rule["position"], ww, wh)


def process(rules, late_done):
    windows = client().query("Windows") or []
    present = {w["id"] for w in windows if "id" in w}
    late_done.intersection_update(present)
    for w in windows:
        wid = w.get("id")
        if wid is None or wid in late_done:
            continue
        matched = False
        for rule in rules:
            if not matches(rule, w):
                continue
            matched = True
            apply_rule(w, rule)
        if matched:
            late_done.add(wid)


def main():
    config_path = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_CONFIG
    try:
        rules = load_rules(config_path)
    except (OSError, ValueError, json.JSONDecodeError) as e:
        print(f"niri-late-rules: config: {e}", file=sys.stderr)
        return 1

    late_done = set()
    q = queue.Queue()
    threading.Thread(target=event_reader, args=(q,), daemon=True).start()
    try:
        process(rules, late_done)
    except Exception as e:
        print(f"niri-late-rules: {e}", file=sys.stderr)

    while True:
        ev = q.get()
        if ev is None:
            return 1
        # Drain any queued burst so we act once on the newest state, but
        # don't wait for quiet time after the event that woke us.
        while True:
            try:
                queued = q.get_nowait()
            except queue.Empty:
                break
            if queued is None:
                return 1
        try:
            process(rules, late_done)
        except Exception as e:  # keep the daemon alive
            print(f"niri-late-rules: {e}", file=sys.stderr)


if __name__ == "__main__":
    sys.exit(main())
