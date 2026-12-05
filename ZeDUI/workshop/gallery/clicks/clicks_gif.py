"""The moving gallery pictures of common tasks (Hermit, Dec 5 2026: "show some clicking, like a right click and the menu
opening up and then a selection made. Basic things. Try to show how quick it is to do things.").

Built in layers, never from an older GIF (feedback: colour drains each time a finished picture is edited again):
  Zomboid/Screenshots/gallery_clicks/<clip>/raw/<name>.png   the game's own 4K frames, as taken (gallery_clicks_lib.ps1)
  Zomboid/Screenshots/gallery_clicks/<clip>/clip.json         the crop, and the steps: which frame shows, for how long,
                                                              where the pointer moves, which button clicks
The pointer is the game's own (media/ui/cursor_normal.png, read from the game folder), drawn where the real pointer
was: the game's pictures never show it, because Windows draws it. A click shows as a small ring at the fingertip for
a moment (white for the left button, the accent for the right).
Output: <clip>/<clip>.gif (1920 x 1080, under 2 MB) and <clip>/still.png (the frame the GIF ends on).

usage: python -I clicks_gif.py <clip> [<clip> ...]

clip.json:
  { "crop": [x0, y0, x1, y1],          16:9 in the 4K frame
    "pointer_px": 48,                  the pointer's height in the picture
    "tick": 50,                        ms per drawn frame
    "steps": [ { "frame": "01", "ms": 600, "from": [x, y], "to": [x, y], "move": 400, "click": "right" }, ... ] }
  A step shows raw/<frame>.png for ms; the pointer glides from "from" to "to" (4K screen points) over "move" ms
  (default: the whole step), then rests; "click" rings at the start of the step, at "from".
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gifpack  # noqa: E402

ROOT = os.path.join(os.environ["USERPROFILE"], "Zomboid", "Screenshots", "gallery_clicks")
GAME_UI = r"E:\Project Zomboid\steamapps\common\ProjectZomboid\media\ui"
W, H = 1920, 1080
RING_MS = 260
RING = {"left": (245, 245, 240), "right": (58, 190, 190)}


def pointer(px):
    im = Image.open(os.path.join(GAME_UI, "cursor_normal.png")).convert("RGBA")
    k = px / im.height
    return im.resize((round(im.width * k), px), Image.NEAREST), k


def ease(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def build(clip):
    d = os.path.join(ROOT, clip)
    spec = json.load(open(os.path.join(d, "clip.json"), encoding="utf-8"))
    x0, y0, x1, y1 = spec["crop"]
    sc = W / (x1 - x0)
    tick = spec.get("tick", 50)
    hand, hk = pointer(spec.get("pointer_px", 48))
    tip = (round(2 * hk), round(1 * hk))          # the fingertip in the hand picture (its hot spot)
    scenes = {}

    def scene(name):
        if name not in scenes:
            im = Image.open(os.path.join(d, "raw", name + ".png")).convert("RGB").crop((x0, y0, x1, y1))
            scenes[name] = im.resize((W, H), Image.LANCZOS)
        return scenes[name]

    def to_pic(pt):
        return ((pt[0] - x0) * sc, (pt[1] - y0) * sc)

    frames = []                                    # (scene name, pointer xy in the picture, ring or None, ring age)
    for st in spec["steps"]:
        ms = st["ms"]
        a = st.get("from") or st.get("to")
        b = st.get("to") or a
        mv = st.get("move", ms)
        n = max(1, round(ms / tick))
        for i in range(n):
            t = i * tick
            e = ease(t / mv) if mv else 1.0
            pt = (a[0] + (b[0] - a[0]) * e, a[1] + (b[1] - a[1]) * e) if a else None
            ring = st.get("click") if st.get("click") and t < RING_MS else None
            frames.append((st["frame"], to_pic(pt) if pt else None, ring, t, to_pic(a) if a else None))

    def get(i):
        name, pt, ring, age, at = frames[i]
        im = scene(name).copy()
        if ring and at:
            dr = ImageDraw.Draw(im)
            r = 10 + 26 * (age / RING_MS)
            w = max(2, round(5 * (1 - age / RING_MS)))
            dr.ellipse([at[0] - r, at[1] - r, at[0] + r, at[1] + r], outline=RING[ring], width=w)
        if pt:
            im.paste(hand, (round(pt[0] - tip[0]), round(pt[1] - tip[1])), hand)
        return np.asarray(im), None

    out = os.path.join(d, clip + ".gif")
    n = gifpack.pack(get, len(frames), [tick] * len(frames), out, tol=6)
    Image.fromarray(get(len(frames) - 1)[0]).save(os.path.join(d, "still.png"))
    total = sum(st["ms"] for st in spec["steps"])
    print(f"{clip}: {len(frames)} ticks, {n} frames written, {total / 1000:.1f} s, {os.path.getsize(out) / 1e6:.2f} MB")


if __name__ == "__main__":
    for c in sys.argv[1:]:
        build(c)
