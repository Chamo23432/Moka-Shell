import json
import re
import select
import signal
import subprocess
import sys
import time


def say(t, **m):
    print(json.dumps({"t": t, **m}), flush=True)


try:
    import evdev
    from evdev import ecodes as e
except ImportError:
    say("error", text="python-evdev is not installed")
    time.sleep(60)
    sys.exit(1)

EDGE, TRAVEL = float(sys.argv[1]), float(sys.argv[2])
EDGES = sys.argv[3].split(",")
COUNT = {e.BTN_TOOL_FINGER: 1, e.BTN_TOOL_DOUBLETAP: 2, e.BTN_TOOL_TRIPLETAP: 3,
         e.BTN_TOOL_QUADTAP: 4, e.BTN_TOOL_QUINTTAP: 5}


def find():
    for path in evdev.list_devices():
        d = evdev.InputDevice(path)
        caps = d.capabilities().get(e.EV_KEY, [])
        if e.BTN_TOOL_FINGER in caps and e.INPUT_PROP_DIRECT not in d.input_props():
            return d
    return None


dev = find()
if dev is None:
    say("error", text="No readable touchpad. Check the udev rule and reboot.")
    time.sleep(30)
    sys.exit(1)

name = re.sub(r"[ ,\n]", "-", dev.name).lower()
frozen = False


def pad(on):
    global frozen
    lua = f"hl.device({{ name = {json.dumps(name)}, enabled = {'true' if on else 'false'} }})"
    subprocess.run(["hyprctl", "eval", lua], stdout=subprocess.DEVNULL)
    frozen = not on


signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
signal.signal(signal.SIGINT, lambda *_: sys.exit(0))

ax, ay = dev.absinfo(e.ABS_X), dev.absinfo(e.ABS_Y)
x, y = ax.value, ay.value
keys = set()
state, zone, start, origin = "idle", None, (0, 0), (0, 0)
peak, began, far, last_tap = 0, 0.0, 0.0, 0.0


def frame():
    global state, zone, start, origin, peak, began, far, last_tap
    now = time.monotonic()
    if e.BTN_TOUCH not in keys:
        if peak:
            if state == "active":
                say("end")
            elif peak == 2 and state != "spent" and now - began < 0.3 and far < 0.05:
                if began - last_tap < 0.45:
                    say("double2")
                    last_tap = 0.0
                else:
                    last_tap = now
            if frozen:
                pad(True)
        peak, state = 0, "idle"
        return

    n = max((c for k, c in COUNT.items() if k in keys), default=0)
    if not n:
        return
    nx = (x - ax.min) / (ax.max - ax.min)
    ny = (y - ay.min) / (ay.max - ay.min)
    if not peak:
        peak, began, far, origin, state = n, now, 0.0, (nx, ny), "idle"
    elif n > peak:
        peak, origin = n, (nx, ny)
    dx, dy = nx - origin[0], ny - origin[1]
    if n == peak:
        far = max(far, abs(dx), abs(dy))

    if peak > 1:
        if state == "active":
            say("cancel")
            state = "spent"
        if state == "spent" or n != peak:
            return
        wanted = (peak == 2 and origin[1] < 0.22) or peak == 3
        if wanted and dy > 0.18 and dy > abs(dx) * 1.5:
            pad(False)
            say("swipe", what="notifs" if peak == 2 else "quick")
            state = "spent"
        return

    if state == "idle":
        zone = ("top" if ny < EDGE else "left" if nx < EDGE
                else "right" if nx > 1 - EDGE else None)
        if zone not in EDGES:
            zone = None
        state = "watch" if zone else "dead"
        if zone:
            start = (nx if zone == "top" else ny,
                     ny if zone == "top" else nx if zone == "left" else 1 - nx)

    if zone is None:
        return
    along = nx if zone == "top" else ny
    depth = ny if zone == "top" else nx if zone == "left" else 1 - nx

    if state == "watch":
        if e.BTN_LEFT in keys or depth > EDGE * 1.8:
            state = "dead"
            return
        moved, inward = abs(along - start[0]), abs(depth - start[1])
        if moved >= TRAVEL:
            if moved > inward * 1.5:
                state = "active"
                pad(False)
                say("begin", zone=zone, along=along)
            else:
                state = "dead"
    elif state == "active":
        if depth > EDGE * 3:
            say("cancel")
            state = "spent"
        else:
            say("move", along=along)


try:
    pad(True)
    say("ready", name=dev.name)
    while True:
        if not select.select([dev.fd], [], [], 20 if frozen else None)[0]:
            say("cancel")
            pad(True)
            state = "spent"
            continue
        for ev in dev.read():
            if ev.type == e.EV_ABS and ev.code == e.ABS_X:
                x = ev.value
            elif ev.type == e.EV_ABS and ev.code == e.ABS_Y:
                y = ev.value
            elif ev.type == e.EV_KEY:
                if ev.value:
                    keys.add(ev.code)
                else:
                    keys.discard(ev.code)
            elif ev.type == e.EV_SYN and ev.code == e.SYN_REPORT:
                frame()
            elif ev.type == e.EV_SYN and ev.code == e.SYN_DROPPED:
                say("cancel")
                state = "spent"
finally:
    if frozen:
        pad(True)
