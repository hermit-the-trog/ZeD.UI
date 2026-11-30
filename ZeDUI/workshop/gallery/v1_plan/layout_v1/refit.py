"""Refit the book's crops to QA's 1.0 pictures (Nov 29 2026). For every print, the piece of the OLD picture it showed
(QA kept them in zed_backups/gallery_before_20261129) is looked for in the NEW picture by template matching. A match
moves the print's box, and every mark that points into that print (arrow ends, rings), by the same offset. A crop
with no good match (the world changed round Jon) is left as it is and listed for fitting by eye.
    py refit.py <spreads dir> [--write]       without --write it only reports
"""
import glob, json, os, sys
import cv2
import numpy as np

HOME = os.path.expanduser("~").replace("\\", "/")
SHOTS = HOME + "/Zomboid/Screenshots"
BACK = HOME + "/Zomboid/zed_backups/gallery_before_20261129"
GOOD = 0.88


def paths(src, screens_rel):
    if src.startswith("~/"):
        new = HOME + src[1:]
        rel = new[len(SHOTS) + 1:] if new.startswith(SHOTS) else None
    else:
        new = SHOTS + "/" + screens_rel + "/" + src
        rel = screens_rel + "/" + src
    old = BACK + "/" + rel if rel else None
    return new, old


def load(p):
    im = cv2.imread(p, cv2.IMREAD_COLOR)
    return im


def find(old, new, box):
    x0, y0, x1, y1 = [int(v) for v in box]
    tpl = old[y0:y1, x0:x1]
    if tpl.size == 0: return None, 0
    s = 0.5
    t2 = cv2.resize(tpl, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
    n2 = cv2.resize(new, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
    if t2.shape[0] >= n2.shape[0] or t2.shape[1] >= n2.shape[1] or min(t2.shape[:2]) < 8: return None, 0
    r = cv2.matchTemplate(n2, t2, cv2.TM_CCOEFF_NORMED)
    _, score, _, loc = cv2.minMaxLoc(r)
    # refine at full size round the coarse hit
    cx, cy = int(loc[0] / s), int(loc[1] / s)
    pad = 6
    ax0, ay0 = max(0, cx - pad), max(0, cy - pad)
    win = new[ay0:min(new.shape[0], cy + tpl.shape[0] + pad), ax0:min(new.shape[1], cx + tpl.shape[1] + pad)]
    if win.shape[0] >= tpl.shape[0] and win.shape[1] >= tpl.shape[1]:
        r2 = cv2.matchTemplate(win, tpl, cv2.TM_CCOEFF_NORMED)
        _, score2, _, loc2 = cv2.minMaxLoc(r2)
        return (ax0 + loc2[0] - x0, ay0 + loc2[1] - y0), score2
    return (cx - x0, cy - y0), score


def shift_marks(page, idx, dx, dy):
    for m in page.get("marks", []):
        to = m.get("to")
        if to:
            lst = to if isinstance(to[0], list) else [to]
            for t in lst:
                if t[0] == idx: t[1] += dx; t[2] += dy
        c = m.get("circle")
        if c and c.get("print") == idx and "box" in c:
            b = c["box"]; c["box"] = [b[0] + dx, b[1] + dy, b[2] + dx, b[3] + dy]


def main():
    folder, write = sys.argv[1], "--write" in sys.argv
    book = json.load(open(os.path.join(folder, "_book.json"), encoding="utf-8"))
    screens_rel = book["screens"].split("Screenshots/")[-1]
    report = []
    cache = {}
    for f in sorted(glob.glob(os.path.join(folder, "[0-9]*.json"))):
        sp = json.load(open(f, encoding="utf-8")); changed = False
        for side in ("left", "right"):
            page = sp.get(side, {})
            for i, pr in enumerate(page.get("prints", [])):
                new_p, old_p = paths(pr["src"], screens_rel)
                tag = "%s %s #%d %s" % (os.path.basename(f), side, i, os.path.basename(pr["src"]))
                if not os.path.exists(new_p): report.append(("MISSING", tag, "")); continue
                if not old_p or not os.path.exists(old_p): report.append(("NOOLD", tag, "")); continue
                if os.path.getsize(new_p) == os.path.getsize(old_p) and open(new_p, "rb").read() == open(old_p, "rb").read():
                    report.append(("SAME", tag, "")); continue
                for p in (new_p, old_p):
                    if p not in cache: cache[p] = load(p)
                new, old = cache[new_p], cache[old_p]
                if new is None or old is None: report.append(("UNREADABLE", tag, "")); continue
                off, score = find(old, new, pr["box"])
                if off is None or score < GOOD:
                    report.append(("BYEYE", tag, "best %.2f" % score)); continue
                dx, dy = off
                report.append(("MOVED" if (dx or dy) else "STAYS", tag, "%+d %+d (%.2f)" % (dx, dy, score)))
                if dx or dy:
                    b = pr["box"]; pr["box"] = [b[0] + dx, b[1] + dy, b[2] + dx, b[3] + dy]
                    shift_marks(page, i, dx, dy); changed = True
        if changed and write:
            json.dump(sp, open(f, "w", encoding="utf-8", newline="\n"), indent=1, ensure_ascii=False)
    kinds = {}
    for k, t, n in report: kinds[k] = kinds.get(k, 0) + 1
    print(kinds)
    for k, t, n in report:
        if k != "SAME": print(k, t, n)


main()
