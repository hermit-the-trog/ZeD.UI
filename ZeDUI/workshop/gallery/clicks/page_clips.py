"""Six page-width moving pictures for the ZeD-GUI page: 636 px wide, from the raw 4K layers in gallery_clicks (never
written to). Same steps as clip.json, with the overrides below. usage: python -I page_clips.py <out dir> [clip ...]"""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw
HOME = os.environ["USERPROFILE"]
TOOLS = os.path.join(HOME, "Zomboid", "mods", "ZeD-UI", "ZeDUI", "workshop", "gallery", "clicks")
sys.path.insert(0, TOOLS)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gifpack_true as mygif
SRC = os.path.join(HOME, "Zomboid", "Screenshots", "gallery_clicks")
CUR = r"E:\Project Zomboid\steamapps\common\ProjectZomboid\media\ui\cursor_normal.png"
W, PTR, RING_MS = 636, 22, 260
RING = {"left": (245, 245, 240), "right": (58, 190, 190)}
REL = [2768, 1588]
OV = {
 "windows": {"crop": [1094, 0, 2746, 826], "steps": [{"frame": "01", "ms": 1000}, {"frame": "03", "ms": 2600}]},
 "grid": {"crop": [1094, 0, 2746, 826]},
 "watch": {"crop": [950, 1640, 1990, 2160]},
 "pin": {"crop": [294, 0, 1926, 816]},
 "wheel": {"crop": [1440, 826, 2400, 1306]},
 "mods": {"crop": [990, 300, 2850, 1670], "steps": [
    {"frame": "01", "ms": 600, "to": [1500, 1000]},
    {"frame": "01", "ms": 500, "from": [1500, 1000], "to": [1045, 521], "move": 450},
    {"frame": "02", "ms": 450, "to": [1045, 521]},
    {"frame": "03", "ms": 1300, "from": [1045, 521], "to": [1045, 521], "click": "left"},
    {"frame": "03", "ms": 500, "from": [1045, 521], "to": REL, "move": 450},
    {"frame": "04", "ms": 1400, "to": REL}]},
}
def ease(t):
    t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)
GHOST = [2400, 414, 2503, 532]      # the dragged thing's box in grid 05 and 08, beside the pointer at 2380, 430
def build(clip, outdir):
    s = json.load(open(os.path.join(SRC, clip, "clip.json"), encoding="utf-8")); s.update(OV.get(clip, {}))
    if clip == "grid":
        st2 = []
        for st in s["steps"]:
            if st["frame"] in ("05", "08"):
                st = dict(st, drag={"05": "04", "08": "07"}[st["frame"]], move=450, ms=600)
            st2.append(st)
        s["steps"] = st2
    if clip == "pin":
        s["steps"][-1] = {"frame": "10", "ms": 1900, "from": [590, 433], "to": [590, 433], "click": "left"}
    x0, y0, x1, y1 = s["crop"]; k = W / (x1 - x0); H = round((y1 - y0) * k); tick = 50
    cur = Image.open(CUR).convert("RGBA"); ck = PTR / cur.height
    cur = cur.resize((round(cur.width * ck), PTR), Image.LANCZOS); tip = (2 * ck, ck)
    sc = {}
    def scene(n):
        if n not in sc:
            sc[n] = Image.open(os.path.join(SRC, clip, "raw", n + ".png")).convert("RGB").crop((x0, y0, x1, y1)).resize((W, H), Image.LANCZOS)
        return sc[n]
    raw = lambda n: Image.open(os.path.join(SRC, clip, "raw", n + ".png")).convert("RGB")
    dg = {}
    def drag(n, under):            # (the picture with the thing's box taken off it, the box itself)
        if n not in dg:
            a = raw(n); box = a.crop(GHOST); a.paste(raw(under).crop(GHOST), GHOST[:2])
            bw, bh = round(box.width * k), round(box.height * k)
            dg[n] = (a.crop((x0, y0, x1, y1)).resize((W, H), Image.LANCZOS), box.resize((bw, bh), Image.LANCZOS))
        return dg[n]
    P = lambda p: ((p[0] - x0) * k, (p[1] - y0) * k)
    fr = []
    for st in s["steps"]:
        a = st.get("from") or st.get("to"); b = st.get("to") or a; mv = st.get("move", st["ms"])
        for i in range(max(1, round(st["ms"] / tick))):
            t = i * tick; e = ease(t / mv) if mv else 1
            pt = (a[0] + (b[0] - a[0]) * e, a[1] + (b[1] - a[1]) * e) if a else None
            fr.append((st["frame"], P(pt) if pt else None, st.get("click") if t < RING_MS else None, t, P(a) if a else None, st.get("drag")))
    def get(i):
        n, pt, ring, age, at, dr_ = fr[i]
        if dr_:
            im, box = drag(n, dr_); im = im.copy()
            im.paste(box, (round(pt[0] + (GHOST[0] - 2380) * k), round(pt[1] + (GHOST[1] - 430) * k)))
        else:
            im = scene(n).copy()
        if ring and at:
            d = ImageDraw.Draw(im); r = 5 + 11 * (age / RING_MS); w = max(1, round(3 * (1 - age / RING_MS)))
            d.ellipse([at[0] - r, at[1] - r, at[0] + r, at[1] + r], outline=RING[ring], width=w)
        if pt: im.paste(cur, (round(pt[0] - tip[0]), round(pt[1] - tip[1])), cur)
        return np.asarray(im), None
    out = os.path.join(outdir, "page_" + clip + ".gif")
    n = mygif.write([get(i)[0] for i in range(len(fr))], [tick] * len(fr), out)
    print(clip, f"{W}x{H}", n, "frames", sum(x["ms"] for x in s["steps"]) / 1000, "s", round(os.path.getsize(out) / 1e6, 2), "MB")
o = sys.argv[1]; os.makedirs(o, exist_ok=True)
for c in sys.argv[2:] or list(OV): build(c, o)
