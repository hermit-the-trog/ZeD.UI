"""The 1.0 Workshop covers for ZeD-GUI's add-ons (Hermit, Nov 28 2026: no tape, no two columns of picture and words, the
line alone). The family's style from Multi-Slot's tools/make_cover.py: the flag desktop, the white menu bar, a ZeD Dark
window titled ZED-GUI ADD-ON. Under the title bar a gap as tall as the bar, then the ribbon with the add-on's name, in
the add-on's own colour; under it the add-on's line, all in ZeD-GUI's gold (lighter at the top of the letters, deeper at
the foot), centred in the room left.

usage: python -I addon_cover.py <out-dir> <name> <ribbon r,g,b> <line> [<line> ...]
Writes preview.png and poster.png (512 x 512, nearest-neighbour)."""
import os
import sys
import importlib.util
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
sys.argv = sys.argv[:1]
spec = importlib.util.spec_from_file_location("ms", os.path.join(HERE, "ms_cover.py"))
ms = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ms)
ms.F57['V'] = ["10001", "10001", "10001", "10001", "10001", "01010", "00100"]
ms.F57['X'] = ["10001", "10001", "01010", "00100", "01010", "10001", "10001"]
ms.F57[','] = ["00", "00", "00", "00", "00", "01", "10"]
CHARCOAL = (54, 54, 58)   # the lower half of the window, as on the shipped covers (Dec 4 2026: the name was missing)
GOLD_ROWS = [(255, 220, 104), (255, 220, 104), (255, 220, 104), (252, 200, 72), (252, 200, 72), (252, 200, 72),
             (240, 176, 44), (240, 176, 44), (240, 176, 44)]   # (Hermit: brighter)   # gold for the charcoal: lighter at the top, deeper at the foot
spec2 = importlib.util.spec_from_file_location("lc_font", os.path.join(HERE, "lc_font.py"))
lcf = importlib.util.module_from_spec(spec2); spec2.loader.exec_module(lcf)
MIX = lcf.face(ms.F57)                                                   # (Hermit: the caption not all caps)


def mw(t, gap): return sum(len(MIX.get(ch, MIX[' '])[0]) + gap for ch in t) - gap


def gold_text(A, t, left, y, gap):
    """t in bold from left (Hermit, Nov 28 2026: the caption left-aligned), each of its rows in the gold ramp"""
    x0 = left
    for dx in (0,):                                                     # (single weight: the outline gives it body)
        x = x0 + dx
        for ch in t:
            g = MIX.get(ch, MIX[' '])
            for j, row in enumerate(g):
                for i, b in enumerate(row):
                    if b == '1': A.P(x + i, y + j, GOLD_ROWS[j])
            x += len(g[0]) + gap


def centre(A, draw, top, bot):
    """(Hermit, Nov 28 2026: "balance all the text out so it sits vertically aligned in its box") draw once to find
    the ink's rows, then draw again so the ink sits in the middle of rows top..bot (an odd row left over goes below)"""
    import numpy as np
    keep = A.im.copy()
    before = np.asarray(keep).astype(int)
    draw(top)                                                            # (the trial in its own band: drawn up in the
    after = np.asarray(A.im).astype(int)                                 #  white menu bar, white letters never showed)
    rows = np.nonzero((after != before).any(axis=(1, 2)))[0] - top
    A.im.paste(keep)
    y = top + ((bot - top + 1) - (rows.max() - rows.min() + 1)) // 2 - rows.min()
    draw(y)


def cover(name, ribbon, lines):
    A = ms.Art(); A.desktop(); A.menubar(["FILE", "EDIT", "VIEW", "SPECIAL"])
    top = A.window(6, 15, 120, 121, "ZED-GUI")                          # (Hermit: the title bar says ZeD-GUI)
    A.R(7, top, 119, 120, ms.BASE)
    # (Hermit, Nov 28 2026: "move ADD-ON back up closer to the ribbon. The ribbon and ADD-ON below are a group, and they
    # sit balanced in the white background.") the group: the ribbon (13 rows), a 4-row gap, ADD-ON (7 rows); the light
    # band from the title bar to the charcoal shares what is left above and below it (an odd row goes below)
    cz = top + 39                                                       # the charcoal's top row
    GAP = 4
    room = (cz - top) - (13 + GAP + 7)
    rt = top + room // 2                                                # the ribbon
    at = rt + 13 + GAP - 2                                              # ADD-ON's top row (Hermit: 2 px up, closer to the ribbon)
    dark = tuple(int(c * 0.7) for c in ribbon)
    A.R(7, rt, 119, rt + 12, ribbon); A.R(7, rt + 12, 119, rt + 12, dark)
    # (Hermit, Nov 28 2026: "Make the lower half of the window charcoal background.")
    A.R(7, cz, 119, 120, CHARCOAL)
    centre(A, lambda y: A.bold(name, 63, y, ms.WHT, gap=3), rt, rt + 12)                    # in the ribbon, its dark foot line counted: 3 rows above, 3 below
    centre(A, lambda y: A.bold("ADD-ON", 63, y, (52, 52, 58), gap=2), at, at + 6)          # its gap under the ribbon
    # the caption in the pixel face again (Hermit: "now we can go back to the pixel font"), gold on the charcoal, no
    # outline, left-aligned at the close box's right edge (x 20), the block in the middle of the charcoal
    pitch = 13
    def cap(y0):
        for i, t in enumerate(lines):
            gap = 2
            while mw(t, gap) + 1 > 96 and gap > 1: gap -= 1
            gold_text(A, t, 20, y0 + i * pitch, gap)
    centre(A, cap, cz, 120)
    return A.im


if __name__ == "__main__":
    out, name, rib, lines = args[0], args[1], tuple(int(v) for v in args[2].split(",")), args[3:]
    os.makedirs(out, exist_ok=True)
    big = cover(name, rib, lines).resize((512, 512), Image.NEAREST)
    big.save(os.path.join(out, "preview.png"))
    big.save(os.path.join(out, "poster.png"))
    print("wrote", out)
