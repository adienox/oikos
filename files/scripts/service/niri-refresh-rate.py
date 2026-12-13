#!/usr/bin/env python3
"""niri-refresh-rate: drop refresh rate on battery below a threshold (event-driven)."""
import glob
import json
import subprocess

THRESHOLD = 75  # percent


def battery():
    for bat in glob.glob("/sys/class/power_supply/BAT*"):
        try:
            with open(f"{bat}/capacity") as f:
                cap = int(f.read())
            with open(f"{bat}/status") as f:
                status = f.read().strip()
            return cap, status
        except OSError:
            continue
    return None, None


def internal_output():
    raw = subprocess.check_output(["niri", "msg", "--json", "outputs"])
    for name, out in json.loads(raw).items():
        if name.startswith(("eDP", "LVDS", "DSI")):
            return name, out
    return None, None


def set_rate(want_low):
    name, out = internal_output()
    if not name or out.get("current_mode") is None:
        return
    modes = out["modes"]
    cur = modes[out["current_mode"]]
    same_res = [m for m in modes
                if (m["width"], m["height"]) == (cur["width"], cur["height"])]
    target = (min if want_low else max)(same_res, key=lambda m: m["refresh_rate"])
    if target["refresh_rate"] == cur["refresh_rate"]:
        return
    mode = f'{target["width"]}x{target["height"]}@{target["refresh_rate"] / 1000:.3f}'
    subprocess.run(["niri", "msg", "output", name, "mode", mode], check=False)


def apply():
    cap, status = battery()
    if cap is not None:
        set_rate(status == "Discharging" and cap < THRESHOLD)


def main():
    apply()  # initial state
    last = None
    with subprocess.Popen(["upower", "--monitor"], stdout=subprocess.PIPE,
                          text=True) as proc:
        for _ in proc.stdout:  # blocks until UPower reports a change
            state = battery()
            if state != last:  # only act when capacity/status actually changed
                last = state
                apply()


if __name__ == "__main__":
    main()
