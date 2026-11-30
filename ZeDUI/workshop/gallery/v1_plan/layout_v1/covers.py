"""Which printed words a taped print covers, page by page (Nov 29 2026, the 1.0 refit). spread.py checks captions;
this checks every word of the body text too.
    py covers.py <spreads dir> [id,id]
"""
import glob, json, os, sys
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.join(os.path.expanduser("~"), "Zomboid", "mods", "ZeD-UI", "ZeDUI", "workshop", "gallery"))
import spread as S    # noqa: E402
import page_px as pp  # noqa: E402

folder = sys.argv[1]
only = set(sys.argv[2].split(",")) if len(sys.argv) > 2 else None
book = json.load(open(os.path.join(folder, "_book.json"), encoding="utf-8"))
screens = pp.home_path(book["screens"])
total = 0
for f in sorted(glob.glob(os.path.join(folder, "[0-9]*.json"))):
    sp = json.load(open(f, encoding="utf-8"))
    if only and sp["id"] not in only: continue
    canvas = Image.new("RGB", (S.OW, S.OH)); d = ImageDraw.Draw(canvas)
    words = {}
    for side in ("left", "right"):
        bx = []
        S.printed(canvas, d, side, sp[side].get("blocks", []), bx, [])
        words[side] = bx
    out = []
    for side in ("left", "right"):
        for k, p in enumerate(sp[side].get("prints", [])):
            if p.get("full"): continue
            bx0, by0, bx1, by1 = p["box"]
            x, y = S.ev(p["at"][0]), S.ev(p["at"][1])
            pb = (x - 12, y - 12, x + round((bx1 - bx0) * p["scale"]) + 12, y + round((by1 - by0) * p["scale"]) + 12)
            hit = [w for w, wb in words[side] if S.overlap(wb, pb)]
            if hit:
                out.append("  %s print %d (%s): %d words, \"%s\"" % (side, k, os.path.basename(p["src"]), len(hit),
                                                                      " ".join(str(h) for h in hit[:10])))
    if out:
        total += 1
        print("%02d %s" % (sp["n"], sp["id"])); print("\n".join(out))
print("pages with covered words:", total)
