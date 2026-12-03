"""Checks the Vehicle tab's car figures as installed (Car parts drawn, Nov 23 2026): the table and the textures agree,
the figure is no bigger than before (so the tab's zoom holds), every drawn part is its drawing, the side columns are
in order and mirrored, and the glass's wear is cracks cut inside the pane.

usage: py test_mech_figs.py [DIR]
  DIR: a stage (DIR/42/media/textures/ZeD/mech and DIR/42/media/lua/client/ZeD/MechFigs.lua) or a bake
  (DIR/textures and DIR/MechFigs.lua, as pixel_mech_figs.py writes it); none: the repo's installed art.
  Prints each failure and "N checks, M failed"; exits 1 when any failed."""
import os, re, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
import pixel_mech_figs as P

MAX_UNION = (167, 169)    # the biggest figure: the tab fits its zoom to this (whole zoom, 2 at 4K), so a bigger one
                          # would change every vehicle's size on screen. 147 wide before the Roadworthy column (Every
                          # part a spot, Dec 2 2026), which takes 20 more; QA measured 2x holding at 4K up to 178.
MAX_W_2X = 178
ROWS = P.ROWS             # the side columns' six rows, top to bottom
DRAWN = {"brake": P.BRAKE, "suspension": P.SPRING, "battery": P.BATTERY, "muffler": P.MUFFLER,
         "engine": P.ENGINE, "gastank": P.TANK, "heater": P.HEATER, "radio": P.RADIO, "glovebox": P.GLOVEBOX}
DRAWN.update({n: rows for n, rows in P.RDO_COL})

n_checks, failures = 0, []


def check(ok, what):
    global n_checks
    n_checks += 1
    if not ok:
        failures.append(what)
        print("FAIL", what)


def paths(d):
    if d is None:
        return (os.path.join(REPO, "42", "media", "textures", "ZeD", "mech"),
                os.path.join(REPO, "42", "media", "lua", "client", "ZeD", "MechFigs.lua"))
    if os.path.isdir(os.path.join(d, "textures")):
        return os.path.join(d, "textures"), os.path.join(d, "MechFigs.lua")
    return (os.path.join(d, "42", "media", "textures", "ZeD", "mech"),
            os.path.join(d, "42", "media", "lua", "client", "ZeD", "MechFigs.lua"))


def main():
    tex_dir, mf = paths(sys.argv[1] if len(sys.argv) > 1 else None)
    src = open(mf, encoding="utf-8").read()
    head, _, tail = src.partition("unions")
    tail, _, rest = tail.partition("cores")
    rect = r'\["([A-Za-z0-9_]+)"\] = \{ x = (\d+), y = (\d+), w = (\d+), h = (\d+)'
    layers = {k: tuple(map(int, v)) for k, *v in re.findall(rect, head)}
    unions = {k: tuple(map(int, v)) for k, *v in re.findall(rect, tail)}
    cores = {k: tuple(map(int, v)) for k, *v in re.findall(rect, rest)}
    parts = dict(re.findall(r'(\w+) = "(\w+)",', rest.partition("parts")[2]))
    check(len(layers) > 0 and len(unions) > 0, "MechFigs.lua has its layers and its unions")

    def img(name):
        p = os.path.join(tex_dir, "zm_" + name + ".png")
        return np.asarray(Image.open(p).convert("RGBA")) if os.path.exists(p) else None

    # 1. every layer's texture (and a part's rim and two wear overlays) is there, the table's size
    for key, (x, y, w, h) in sorted(layers.items()):
        names = [key] if key.endswith("_base") else [key, key + "_rim", key + "_wear1", key + "_wear2"]
        for n in names:
            a = img(n)
            check(a is not None, f"zm_{n}.png is there")
            if a is not None:
                check(a.shape[:2] == (h, w), f"zm_{n}.png is {w} x {h} as the table says (it is {a.shape[1]} x {a.shape[0]})")

    # 2. the figure is no bigger than before, so the tab's zoom holds
    mw, mh = max(u[2] for u in unions.values()), max(u[3] for u in unions.values())
    check((mw, mh) == MAX_UNION, f"the biggest figure is {MAX_UNION[0]} x {MAX_UNION[1]} (it is {mw} x {mh})")
    check(mw <= MAX_W_2X, f"the biggest figure keeps 2x at 4K ({mw} wide, {MAX_W_2X} at most)")
    for p, (ux, uy, uw, uh) in unions.items():
        for key, (x, y, w, h) in layers.items():
            if key.startswith(p):
                check(ux <= x and uy <= y and x + w <= ux + uw and y + h <= uy + uh, f"{key} lies inside its union")

    # 3. every drawn part is its drawing (the same picture for every body, left and right)
    for key in sorted(layers):
        body, part = key.split("_", 1)
        kind = part if part in DRAWN else part.split("_")[0] if part.split("_")[0] in DRAWN else part
        if kind not in DRAWN: continue
        a = img(key)
        if a is None: continue
        t, m = P.sprite(DRAWN[kind])
        check(a.shape[:2] == m.shape and np.array_equal(a[..., 3] > 0, m), f"{key} is the {kind} drawing")
        if a.shape[:2] == m.shape:
            check(np.array_equal(a[..., 0][m], np.clip(t, 0, 255).astype(np.uint8)[m]), f"{key} has the drawing's tones")

    # 4. the side columns: six rows top to bottom, none touching the next, each row's two parts on one line, and the
    #    two columns mirrored about the car
    bodies = sorted({k.split("_", 1)[0] for k in layers})
    # (QA, Nov 23 2026) a trailer's left and right pairs stand at one height: its springs and brakes row by row
    for b in bodies:
        if b + "_engine" in layers: continue
        for pos in ("front", "rear"):
            for part in ("suspension", "brake"):
                l, r = layers.get(f"{b}_{part}_{pos}_left"), layers.get(f"{b}_{part}_{pos}_right")
                if l and r:
                    check(l[1] == r[1], f"{b}: {part} {pos} left and right on one line ({l[1]} / {r[1]})")
    for b in bodies:
        if b + "_engine" not in layers: continue                  # (the trailers keep the game's layout)
        base = layers[b + "_base"]
        cx0, cx1 = base[0], base[0] + base[2]
        last = None
        for pair in ROWS:
            rs = [layers.get(f"{b}_{n}") for n in pair]
            rs = [r for r in rs if r]
            if not rs: continue
            top, bot = min(r[1] for r in rs), max(r[1] + r[3] for r in rs)
            mids = [r[1] + r[3] / 2.0 for r in rs]
            check(max(mids) - min(mids) <= 1.0, f"{b}: {pair[0]} and {pair[1]} sit on one line")
            if last is not None:
                check(top - last >= 2, f"{b}: {pair[0]} is clear of the row above ({top - last} rows)")
            last = bot
        lc = [layers[f"{b}_{l}"] for l, r in ROWS if f"{b}_{l}" in layers]
        rc = [layers[f"{b}_{r}"] for l, r in ROWS if f"{b}_{r}" in layers]
        lmid = np.mean([r[0] + r[2] / 2.0 for r in lc]); rmid = np.mean([r[0] + r[2] / 2.0 for r in rc])
        lcol, rcol = {round(r[0] + r[2] / 2.0) for r in lc}, {round(r[0] + r[2] / 2.0) for r in rc}
        check(max(lcol) - min(lcol) <= 1 and max(rcol) - min(rcol) <= 1, f"{b}: each column's parts share its centre")
        check(abs((cx0 - lmid) - (rmid - cx1)) <= 1.5, f"{b}: the two columns stand as far off the car")

    # 4b. every part a spot (Dec 2 2026): the parts the game's overlay has no picture for each light a layer on every
    #     car body (the seats in that body's rows), the Roadworthy column stands outside the left one on the rows'
    #     line, a car's figure without it (cores) holds everything else, and the seats and the dash sit in the cabin
    rdo = [n for n, rows in P.RDO_COL]
    check(set(parts) == set(P.EXTRA_PARTS) and all(parts[k] == v for k, v in P.EXTRA_PARTS.items()),
          "MechFigs.parts names a layer for every part with no picture")
    for b in bodies:
        if b + "_engine" not in layers: continue
        p = b + "_"
        rows = P.SEAT_ROWS.get(b, ("front",))
        for pid, n in P.EXTRA_PARTS.items():
            if n in ("trunk", "trailer", "trunk_lid"): continue       # the game's own pieces, on the bodies that have them
            if n.startswith("seat_"): want = n.split("_")[1] in rows
            elif n == "lightbar": want = b in P.LIGHTBAR
            elif "_middle_" in n: want = b in P.MIDDLE_SIDES or (n.startswith("window_") and b in ("suv", "stationwagon"))   # (the game's own middle windows)
            else: want = True
            check((p + n in layers) == want, f"{b}: {pid} {'has' if want else 'has no'} layer ({n})")
        check(p + "window_rear_windshield" in layers, f"{b}: has rear glass (the pickup's is drawn here)")
        core = cores.get(p)
        check(core is not None, f"{b}: has its figure without the Roadworthy column")
        if core:
            ux, uy, uw, uh = core
            for key, (x, y, w, h) in layers.items():
                if not key.startswith(p): continue
                inside = ux <= x and uy <= y and x + w <= ux + uw and y + h <= uy + uh
                check(inside != key[len(p):].startswith("rdo_"), f"{key} {'outside' if key[len(p):].startswith('rdo_') else 'inside'} the figure without the column")
        col = [layers[p + n] for n in rdo if p + n in layers]
        if len(col) == len(rdo):
            cx = {round(r[0] + r[2] / 2.0) for r in col}
            check(max(cx) - min(cx) <= 1, f"{b}: the Roadworthy column's parts share its centre")
            lx0 = min(layers[f"{b}_{l}"][0] for l, r in ROWS if f"{b}_{l}" in layers)
            check(all(r[0] + r[2] <= lx0 - P.RDO_GAP + 1 for r in col), f"{b}: the Roadworthy column clears the left one")
            for (n, _), (l, r) in zip(P.RDO_COL, ROWS):
                a, q = layers[p + n], layers.get(f"{b}_{l}")
                if q:
                    # (both centred on the row's line, each rounded to a whole pixel)
                    check(abs((a[1] + a[3] / 2.0) - (q[1] + q[3] / 2.0)) <= 1.0, f"{b}: {n} on {l}'s row")
        base = layers[p + "base"]
        for n in ["heater", "radio", "glovebox"] + [f"seat_{r}_{s}" for r in rows for s in ("left", "right")]:
            q = layers.get(p + n)
            if q:
                check(base[0] < q[0] and q[0] + q[2] < base[0] + base[2] and base[1] < q[1] and q[1] + q[3] < base[1] + base[3],
                      f"{b}: {n} inside the car")
        for r in rows:
            l, rr = layers.get(f"{p}seat_{r}_left"), layers.get(f"{p}seat_{r}_right")
            if l and rr:
                check(l[1] == rr[1] and l[3] == rr[3] and l[0] + l[2] < rr[0], f"{b}: the {r} seats side by side")

    # 5. the glass: the wear is cracks, cut inside the pane (a cut, its lit lip, the strike), more of it when red
    cut_c, lip_c, chip_c = (np.array(c, np.uint8) for c in (P.CRACK, P.CRACK_LIP, P.CHIP))
    for key in sorted(layers):
        if "_window_" not in key: continue
        pane = img(key)
        if pane is None: continue
        m = pane[..., 3] > 0
        inner = (m & ndi.binary_erosion(m)) if min(m.shape) >= 3 else m
        counts = []
        for k in (1, 2):
            wv = img(f"{key}_wear{k}")
            if wv is None: continue
            on = wv[..., 3] > 0
            rgb = wv[..., :3]
            cut = on & np.all(rgb == cut_c, axis=2)
            lip = on & np.all(rgb == lip_c, axis=2)
            chip = on & np.all(rgb == chip_c, axis=2)
            check(not (on & ~(cut | lip | chip)).any(), f"{key}_wear{k} holds only the crack's three tones")
            check(not (on & ~inner).any(), f"{key}_wear{k} stays inside the pane, off its outline")
            check(chip.sum() <= 1, f"{key}_wear{k} has one strike at most")
            # a crack is a line: no 2 x 2 block of cut, but round the strike
            blk = cut[:-1, :-1] & cut[1:, :-1] & cut[:-1, 1:] & cut[1:, 1:]
            # (the tool lets the strike's own ring of pixels close a block: any block with a pixel next to the strike)
            nx = ndi.binary_dilation(chip, structure=np.ones((3, 3), bool)) if chip.any() else np.zeros_like(chip)
            near = nx[:-1, :-1] | nx[1:, :-1] | nx[:-1, 1:] | nx[1:, 1:]
            check(not (blk & ~near).any(), f"{key}_wear{k}: the cracks are lines, not blots")
            counts.append(int(cut.sum()))
        if len(counts) == 2 and inner.sum() >= 6:
            check(counts[1] > 0, f"{key}: red glass is cracked")
            check(counts[1] >= counts[0], f"{key}: red glass is cracked at least as much as yellow ({counts})")

    # 9. (QA, Dec 2 2026: the van's DoorRear had a spot the cursor could never light) every part's spot can be lit:
    #    MechanicsTab's figurePartAt takes the smallest box under the cursor (each box padded 2 px at 1080p, 1 px a
    #    figure pixel at 4K's zoom 2), so each layer needs a pixel of its box where it is the one smallest box
    for prefix in sorted({k.rsplit("_base", 1)[0] for k in layers if k.endswith("_base")}):
        boxes = [(k[len(prefix) + 1:], v) for k, v in sorted(layers.items())
                 if k.startswith(prefix + "_") and not k.endswith("_base")]
        if not boxes: continue
        X1 = max(x + w for _, (x, y, w, h) in boxes) + 8
        Y1 = max(y + h for _, (x, y, w, h) in boxes) + 8
        OFF = 4   # (room for a box grown past the figure's top or left edge)

        def grown(x, y, w, h, mn, sh):
            # (QA, Dec 2 2026: the 1x misses) a part box smaller than mn either way grows evenly about the part, in
            # whole pixels (MechanicsTab: the cursor's box is at least px(4) each way); sh is the panel's fraction of
            # a pixel on screen (its place is not always whole)
            x0, y0, x1, y1 = float(x) + sh, float(y) + sh, float(x + w) + sh, float(y + h) + sh
            if x1 - x0 < mn: c = (x0 + x1) / 2; x0, x1 = c - mn / 2, c + mn / 2
            if y1 - y0 < mn: c = (y0 + y1) / 2; y0, y1 = c - mn / 2, c + mn / 2
            return int(np.floor(x0)), int(np.floor(y0)), int(np.ceil(x1)), int(np.ceil(y1))

        def real(x, y, w, h, sh):
            return (int(np.floor(x + sh)), int(np.floor(y + sh)), int(np.ceil(x + w + sh)), int(np.ceil(y + h + sh)))

        def smallest(pad, mn, sh):
            best = np.full((Y1 + OFF, X1 + OFF), np.inf)
            who = np.full((Y1 + OFF, X1 + OFF), -1)
            tie = np.zeros((Y1 + OFF, X1 + OFF), bool)
            for i, (n, (x, y, w, h)) in enumerate(boxes):
                x0, y0, x1, y1 = grown(x, y, w, h, mn, sh)
                x0, y0, x1, y1 = x0 - pad + OFF, y0 - pad + OFF, x1 + pad + OFF, y1 + pad + OFF
                a = np.full((y1 - y0, x1 - x0), float((x1 - x0) * (y1 - y0)))
                if pad == 0:
                    # (QA, Dec 3 2026: the Deck's wagon bed) over the part's own pixels it counts at its real size
                    r0, s0, r1, s1 = real(x, y, w, h, sh)
                    a[s0 + OFF - y0:s1 + OFF - y0, r0 + OFF - x0:r1 + OFF - x0] = (r1 - r0) * (s1 - s0)
                ys, xs = slice(max(0, y0), y1), slice(max(0, x0), x1)
                a = a[max(0, y0) - y0:, max(0, x0) - x0:]
                b, wo, t = best[ys, xs], who[ys, xs], tie[ys, xs]
                same = b == a
                t[same] = True
                less = b > a
                b[less], wo[less], t[less] = a[less], i, False
            return who, tie
        # (the picker: the smallest part box the cursor is in; only outside every part box the padded boxes)
        # at 1x (1080p, the Deck) a figure pixel is a screen pixel: margin 2, part boxes at least 4; at 4K's zoom 2
        # (UI scale 1.75) a figure pixel is two: margin and least size in figure pixels about 1 and 3.5. The Deck's
        # Auto scale can make px(2) and px(4) 1 and 3, and the panel can sit half a pixel off.
        for pad, mn, sh in ((2, 4, 0), (2, 4, 0.5), (1, 3, 0), (1, 3, 0.5), (2, 3, 0.5), (1, 3.5, 0)):
            who0, tie0 = smallest(0, mn, sh)
            whop, tiep = smallest(pad, mn, sh)
            inside = who0 >= 0
            who = np.where(inside, who0, whop)
            tie = np.where(inside, tie0, tiep)
            for i, (n, _) in enumerate(boxes):
                own = (who == i) & ~tie
                check(own.any(), f"{prefix}_{n}: the cursor can light it somewhere (boxes padded {pad}, at least {mn}, "
                                 f"off {sh})")
                # and somewhere a pixel's slip can't lose it: a 2 x 2 block of its own (QA's 1x misses were the
                # cursor a pixel off a one-pixel strip)
                block = own[:-1, :-1] & own[1:, :-1] & own[:-1, 1:] & own[1:, 1:]
                check(block.any(), f"{prefix}_{n}: a 2 x 2 spot of its own (boxes padded {pad}, at least {mn}, "
                                   f"off {sh})")

    print(f"{n_checks} checks, {len(failures)} failed")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
