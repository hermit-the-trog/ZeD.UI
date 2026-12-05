"""QA (punch 286, Dec 4 2026): measure horizontal lines in the desk's pictures.

stripes_measure.py <runner log> <pictures folder> [<before.png>=<name of a picture with the same layout> ...]

Reads the test's lines "ZEDQA d286 PICTURE Zomboid/Screenshots/<file> | <what> | tube x,y,w,h; win x,y,w,h;
titleBar n; step s; line l" (desk_stripes_286.lua) and measures three bands in each picture:
  body     inside the window, under its title bar
  desktop  the tube beside the window (its wider side), over the window's height
  title    the title bar's left part, between the close box and the title
For a band: the mean luminance of each row (0-255), less its running mean over one step, folded by the step; the depth
is the spread of the folded medians (max - min). The old scanlines (black at alpha 0.11, one line every step over the
whole tube) give a depth of several levels on a light window; with none it is near 0. For the title bar the best
period from 2 to 8 is reported with its depth (the title bar's own stripes should show).
A before picture (taken on the old code) is measured with the regions of the named picture of this run.
Runs with any Python that has Pillow and numpy.
"""
import os
import re
import sys

import numpy as np
from PIL import Image

PIC = re.compile(r"PICTURE Zomboid/Screenshots/(\S+) \| (.*?) \| tube (-?\d+),(-?\d+),(\d+),(\d+); win (-?\d+),(-?\d+),(\d+),(\d+); "
                 r"titleBar (\d+); step (\d+); line (\d+)")


def lum(path):
    a = np.asarray(Image.open(path).convert("RGB"), dtype=np.float64)
    return 0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]


def rows(L, x0, y0, x1, y1, min_w=16, min_h=24):
    h, w = L.shape
    x0, y0, x1, y1 = max(0, x0), max(0, y0), min(w, x1), min(h, y1)
    if x1 - x0 < min_w or y1 - y0 < min_h:
        return None
    return L[y0:y1, x0:x1].mean(axis=1)


def depth(r, P):
    """The spread of the row means' detrended values folded by P (levels), or None when the band is too short."""
    if r is None or len(r) < 2 * P + 4 * P:
        return None
    rm = np.convolve(r, np.ones(P) / P, mode="same")
    d = (r - rm)[P:-P]
    # (the median of each phase, not the mean: a window's few hard edges, a dark slot or a text line, leave big
    # residuals on a handful of rows that a mean folds into one phase; scanlines darken every line row alike)
    m = [float(np.median(d[i::P])) for i in range(P)]
    return float(max(m) - min(m))


def bands(L, reg):
    tx, ty, tw, th, wx, wy, ww, wh, tb, step = reg
    body = rows(L, wx + 8, wy + tb + 6, wx + ww - 8, wy + wh - 6)
    right = (wx + ww + 8, tx + tw - 8)
    left = (tx + 8, wx - 8)
    side = right if (right[1] - right[0]) >= (left[1] - left[0]) else left
    desk = rows(L, side[0], wy, side[1], wy + wh)
    title = rows(L, wx + 2 * tb, wy + 1, wx + int(ww * 0.3), wy + tb - 1, min_h=12)
    out = {"body": depth(body, step), "desktop": depth(desk, step), "body_mean": None if body is None else float(body.mean()),
           "desk_w": side[1] - side[0]}
    best = None
    if title is not None:
        for P in range(2, 9):
            dp = depth(title, P) if len(title) >= 3 * P else None
            if dp is not None and (best is None or dp > best[1]):
                best = (P, dp)
    out["title"] = best
    return out


def fmt(v):
    return "-" if v is None else ("%.2f" % v)


def main():
    log, folder = sys.argv[1], sys.argv[2]
    befores = [a.split("=", 1) for a in sys.argv[3:]]
    text = open(log, encoding="utf-8", errors="replace").read()
    regs = {}
    print("| picture | what | step | body (levels) | desktop (levels) | title bar: period, depth |")
    print("|---|---|---|---|---|---|")
    for m in PIC.finditer(text):
        f, what = m.group(1), m.group(2)
        n = [int(v) for v in m.groups()[2:]]
        reg = tuple(n[:9]) + (n[9],)   # tube 4, win 4, titleBar, step
        regs[f] = reg
        p = os.path.join(folder, f)
        if not os.path.exists(p):
            print("| %s | (missing) | | | | |" % f)
            continue
        b = bands(lum(p), reg)
        t = b["title"]
        print("| %s | %s | %d | %s | %s | %s |" % (f, what, reg[9], fmt(b["body"]), fmt(b["desktop"]),
                                                  "-" if t is None else ("%d px, %.2f" % (t[0], t[1]))))
    for path, like in befores:
        hit = [k for k in regs if like in k]
        if not hit:
            print("| %s | (no picture named like %s) | | | | |" % (os.path.basename(path), like))
            continue
        reg = regs[hit[0]]
        b = bands(lum(path), reg)
        t = b["title"]
        print("| %s (before, as %s) | the old code | %d | %s | %s | %s |" % (os.path.basename(path), hit[0], reg[9], fmt(b["body"]),
                                                                       fmt(b["desktop"]), "-" if t is None else ("%d px, %.2f" % (t[0], t[1]))))


if __name__ == "__main__":
    main()
