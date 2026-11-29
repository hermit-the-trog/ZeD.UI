#!/usr/bin/env python3
"""ZeD profession belt buckles (gen_buckles.py) — 58x40 native (ZeD_Belt BUCKLE_W 58, BUCKLE_H 40), one texel per design unit.
Field of a rect plate: x 5..51, y 5..33; emblem zone x 6..50, y 5..26; ribbon rows 28..34. Centre column x=28
(mask coords: pixel x spans [x, x+1), so the centre line is 28.5)."""
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from engine import *

C = 28.5     # centre line in mask coordinates


# ------------------------------------------------------------------ geometry helpers
def star_pts(cx, cy, R, r, n=5, rot=-90):
    pts = []
    for k in range(2 * n):
        rad = R if k % 2 == 0 else r; a = math.radians(rot) + k * math.pi / n
        pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    return pts


def mirror(pts, cx=C):
    return [(2 * cx - x, y) for x, y in pts]


def tube(pts, widths, m=None):
    """a tapered stroke along a polyline: circles stamped along each segment"""
    m = m or M()
    for i in range(len(pts) - 1):
        (x0, y0), (x1, y1) = pts[i], pts[i + 1]; w0, w1 = widths[i], widths[i + 1]
        steps = max(2, int(math.hypot(x1 - x0, y1 - y0) * 4))
        for t in np.linspace(0, 1, steps):
            x, y, r = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, (w0 + (w1 - w0) * t) / 2
            m.ellipse(x, y, r, r)
    return m


def local(origin, u, pts):
    """local (s along u, t across u) -> global"""
    ux, uy = u; l = math.hypot(ux, uy); ux, uy = ux / l, uy / l; vx, vy = -uy, ux
    ox, oy = origin
    return [(ox + s * ux + t * vx, oy + s * uy + t * vy) for s, t in pts]


def rect_plate(metal, corner="chamfer", **kw):
    return Buckle(metal).plate(shape_rect(corner, 4 if corner == "chamfer" else 5), **kw)



# ------------------------------------------------------------------ pixel masks and small type
def rows_mask(rows, ox, oy, ch="#"):
    m = np.zeros((H, W), bool)
    for r, row in enumerate(rows):
        for c, k in enumerate(row):
            if k in ch and 0 <= ox + c < W and 0 <= oy + r < H: m[oy + r, ox + c] = True
    return m


# ------------------------------------------------------------------ metal and plate shape per profession
PLATES = {
    "farmer":             ("pewter",    lambda: shape_rect("chamfer", 4), {}),
    "policeofficer":      ("brass",     shape_shield, {}),
    "burglar":            ("gold",      shape_oval, {"stipple": 0.12}),    # (unused since Nov 28 2026: burglar() builds its own crest)
    "unemployed":         ("brass",     lambda: shape_rect("round", 5), {}),
    "fireofficer":        ("brass",     shape_concave, {}),
    "parkranger":         ("pewter",    shape_arch, {}),
    "constructionworker": ("steel",     lambda: shape_saw(depth=1.7, teeth=32), {"beads": False}),   # (Hermit, Nov 28 2026: round; a saw blade, finer than Timber's)
    "securityguard":      ("silver",    shape_oval, {}),                 # (Nov 28 2026: oval; the round plate was narrower than SECURITY)
    "carpenter":          ("copper",    lambda: shape_rect("round", 3), {}),   # (Nov 28 2026: the square corners softened)
    "chef":               ("silver",    lambda: shape_platter(), {}),     # (Nov 28 2026: a silver serving platter)
    "repairman":          ("brass",     lambda: shape_rect("round", 5), {}),
    "fisherman":          ("bronze",    shape_oval, {"beads": False, "rope": True, "stipple": 0.12}),
    "doctor":             ("goldplate", shape_octagon, {}),
    "veteran":            ("brass",     lambda: shape_rect("chamfer", 4), {}),
    "nurse":              ("pewter",    shape_cushion, {}),
    "lumberjack":         ("iron",      lambda: shape_saw(), {"beads": False}),   # (Hermit, Nov 28 2026: round; its edge a saw blade)
    "fitnessinstructor":  ("silver",    lambda: shape_rect("round", 4), {"rim": 2, "beads": False, "stipple": 0}),
    "burgerflipper":      ("goldplate", lambda: shape_rect("round", 5), {}),
    "electrician":        ("copper",    shape_octagon, {}),
    "engineer":           ("steel",     lambda: shape_rect("chamfer", 9), {"beads": False}),   # (smooth rim: it carries the rulers; the corners cut for the bits)
    "metalworker":        ("steel",     lambda: shape_rect("round", 3), {}),   # (Nov 28 2026: the square corners softened)
    "mechanics":          ("brass",     lambda: shape_rect("round", 4), {"beads": False, "stipple": 0}),   # (Nov 28 2026: a Kentucky licence plate, in brass)
    "smither":            ("iron",      lambda: shape_rect("chamfer", 4), {}),
    "tailor":             ("silver",    shape_cushion, {}),
    "rancher":            ("silver",    shape_oval, {"beads": False, "rope": True}),
}
RIBBON_METAL = {"lumberjack": "brass", "mechanics": "brass", "smither": "brass"}   # applied brass scrolls on black iron


# (Hermit, Nov 28 2026: the pictures sat high, the ribbon dominating) how far each picture slides down before its ribbon
# is drawn, its foot tucked behind the ribbon. Not Chef, Tailor, Burglar, Electrician, Engineer or the Burger Flipper:
# they already sit on or behind their ribbon, or are laid out round their top
LOWER = {"farmer": 3, "unemployed": 3, "fireofficer": 3, "parkranger": 3, "constructionworker": 2, "securityguard": 3,
         "carpenter": 3, "repairman": 3, "fisherman": 2, "veteran": 3, "nurse": 2, "lumberjack": 3, "metalworker": 3,
         "smither": 3, "rancher": 3}


def shape_saw(r=18.5, depth=2.8, teeth=20, cx=28.5, cy=19.5):
    """a circular saw blade: sawtooth teeth round a circle, each rising slowly to its tip and dropping sharp, all one way
    (Hermit, Nov 28 2026: "The edge of the timber buckle should be a saw blade")"""
    pts = []
    for i in range(teeth):
        a0 = 2 * math.pi * i / teeth; a1 = 2 * math.pi * (i + 0.82) / teeth; a2 = 2 * math.pi * (i + 0.84) / teeth
        for a, rr in ((a0, r - depth), (a1, r), (a2, r - depth)):
            pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return M().poly(pts)


def shape_platter():
    """a silver serving platter (Hermit, Nov 28 2026: "the left and right edge of the chef buckle ... small handles"): the
    octagon drawn narrower, a small loop handle out from the middle of each side"""
    m = M().poly([(13, 1), (44, 1), (52, 9), (52, 30), (44, 38), (13, 38), (5, 30), (5, 9)])
    for x0 in (1, 50):                                                                               # the handles
        m.d.rounded_rectangle([x0 * SS, 14 * SS, (x0 + 6) * SS - 1, 26 * SS - 1], radius=2 * SS, fill=255)
    g = m.get()
    for hx in (3, 53):                                                                               # the loops' openings
        g &= ~M().rect(hx, 17, 1, 6).get()
    return g


def make_plate(name):
    metal, shp, kw = PLATES[name]
    b = Buckle(metal).plate(shp(), **kw)
    b.ribbon_metal = RIBBON_METAL.get(name)
    b.lower_by = LOWER.get(name, 0)
    return b


# ================================================================== the set
def farmer():
    b = make_plate("farmer")
    b.relief(M().rect(6, 26, 45, 1), height=0.6, bevel=1)                                           # ground
    # (Hermit, Nov 28 2026: a white picket fence) four pickets with pointed tops on two rails
    fence = M()
    for x in (7, 9, 11, 13): fence.rect(x, 20, 1, 6)
    fence.rect(6, 21, 10, 1).rect(6, 24, 10, 1)
    b.relief(fence, height=0.8, bevel=1, mat="white", flat=True, polish=1.0)
    b.relief(pix((7, 19), (9, 19), (11, 19), (13, 19)), height=0.8, bevel=1, mat="white", flat=True, polish=1.0)   # the points
    barn = M().poly([(14, 17), (17, 11), (24.5, 7), (32, 11), (35, 17)]).rect(16, 16, 18, 10)
    b.relief(barn, height=1.7, bevel=1.6, mat="red")                                                # (Nov 28 2026: barn red)
    # (Hermit, Nov 28 2026: "Remove the barn door. Instead put an amber gem in there to represent hay pile") the
    # doorway open and dark, an amber stone domed like a hay pile in it, lit from the upper left
    door = M().rect(20, 18, 9, 8).get()
    b.cut(door, 0.8)
    hay = M().ellipse(24.5, 26.0, 3.4, 4.2).get() & door
    b.relief(hay, height=1.2, bevel=1.6, on="current", mat="amber", polish=1.0)
    for y_, x_ in zip(*np.nonzero(hay)):
        b.lock[(int(x_), int(y_))] = 6 if (x_ < 24 and y_ < 23) else 5 if y_ < 24 else 4
    b.lock[(23, 22)] = 7
    b.cut(M().rect(23, 11, 3, 3), 0.7)                                                               # hay loft
    b.cut(M().line([(16.5, 15.5), (32.5, 15.5)], 1), 0.35)                                           # eave
    b.cylinder(38, 10, 8, 16, height=2.0)                                                            # silo
    b.dome(42, 10.5, 4, 3.2, height=2.2, on=FIELD_H + 0.4)
    for y in (14, 18, 22): b.relief(M().rect(38, y, 8, 1).get(), height=0.25, bevel=1, on="current", flat=True)
    b.ribbon("FARMER", style="green", letters="white")                         # (Hermit, Nov 28 2026: a green ribbon)
    return b


def police():
    b = make_plate("policeofficer")
    chief = M().rect(10, 5, 38, 7).get() & b.field
    # (Hermit, Nov 28 2026: "Police banner background should be blue") the banner in blue enamel, POLICE raised in brass
    b.relief(chief, height=1.6, bevel=1.0, mat="blue", polish=1.0)
    b.relief(text_mask("POLICE", 28 - text_w("POLICE") // 2, 6), height=0.45, bevel=0.6, on="current", mat="brass", flat=True, polish=1.0)
    # (Hermit, Nov 28 2026: "Police needs like a crest on each side of the star") a laurel sprig curving up each side
    # of the star, a wreath as on a badge
    # (Nov 28 2026: the right sprig was a blob, its leaves cropped by the narrowing shield) the left sprig drawn once,
    # its leaves kept whole (one the shield's edge would crop is left out), and mirrored for the right, so both match
    stem = [(22.5, 29.0), (19.6, 26.4), (17.2, 23.0), (15.8, 19.4), (15.6, 15.2)]                 # up the strip of shield beside the star
    stem_m = tube(stem, [1, 1, 1, 1, 1]).get() & b.field
    leaves = np.zeros((H, W), bool)
    for i in range(len(stem) - 1):
        (x0, y0), (x1, y1) = stem[i], stem[i + 1]
        a_ = math.atan2(y1 - y0, x1 - x0)
        for t, side in ((0.3, 1), (0.8, -1)):
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            nx, ny = -math.sin(a_) * side, math.cos(a_) * side
            lf = M().poly(leaf(x + nx * 1.3, y + ny * 1.3, a_ + side * 0.6, L=2.2, Wd=1.0)).get()
            if (lf & ~b.field).any(): continue                                                         # it would be cropped
            leaves |= lf
    for m_ in (stem_m, np.fliplr(stem_m)):
        b.relief(m_ & b.field, height=0.7, bevel=1, on=FIELD_H + 0.1, mat="silver")                    # silver on the brass: a two-tone badge
    for m_ in (leaves, np.fliplr(leaves)):
        b.relief(m_ & b.field, height=1.1, bevel=1.0, on=FIELD_H + 0.1, mat="silver", polish=1.0)
    b.relief(M().poly(star_pts(C, 23.5, 10.5, 4.3)), height=2.2, pyramid=True, polish=1.0)
    b.dome(C, 23.5, 2.2, 2.2, height=0.7, on="current")
    return b


def burglar():
    """A stolen wrestling title (Hermit, Nov 28 2026: rodeo is "too much of a Rockies and West thing ... wrestling in that
    day was very popular"). The burglar wears the centre plate off somebody's championship belt: a wide gold crest
    pointed at the sides, a blue enamel globe in gold grid lines, red rhinestones out on the wings, CHAMP on a red
    ribbon. A generic title, no real promotion's"""
    crest = M().poly([(2.5, 19.5), (9, 9), (18, 3.5), (39, 3.5), (48, 9), (54.5, 19.5), (48, 30), (39, 35.5), (18, 35.5), (9, 30)])
    b = Buckle("gold").plate(crest.get(), stipple=0.1)
    b.ribbon_metal = None
    on = FIELD_H + 0.3
    gx, gy, r = C, 15.5, 7.6
    # gaudy (Hermit, Nov 28 2026: "Add more texture ... in the background, add more gaudiness"): a raised rope border
    # inside the crest's edge, and a bright-cut sunburst fanning out from the globe across the gold
    cm = crest.get()
    d_in = ndi.distance_transform_edt(cm)
    band = (d_in >= 6) & (d_in < 7.2)
    yy, xx = np.mgrid[0:H, 0:W]
    rope = band & ((xx + 2 * yy) % 3 != 2)
    b.relief(rope, height=0.6, bevel=0.6, on=FIELD_H, flat=True, polish=1.0)
    ang = np.degrees(np.arctan2(yy + 0.5 - gy, xx + 0.5 - gx)) % 360
    dist = np.hypot(xx + 0.5 - gx, yy + 0.5 - gy)
    rays = ((ang % 12) < 5.0) & (dist > r + 2.5) & b.field & ~b.raised & (d_in > 7.5)
    b.cut(rays, 0.4, patina=False)
    for y_, x_ in zip(*np.nonzero(b.field & ~b.raised & ~rays & (dist > r + 2.5) & (d_in > 7.5))): b.lock[(int(x_), int(y_))] = 5   # the gold between the rays polished bright
    # the globe: blue enamel, a gold ring round it, gold lines of latitude and longitude over it
    b.relief(M().ellipse(gx, gy, r + 1.4, r + 1.4), height=1.6, bevel=1.0, on=on, polish=1.0)
    b.relief(M().ellipse(gx, gy, r, r), height=2.0, bevel=2.6, on=on + 0.2, mat="blue", polish=1.0)
    disc = M().ellipse(gx, gy, r - 0.4, r - 0.4).get()
    grid = M()
    grid.line([(gx - r, gy), (gx + r, gy)], 0.8)                                                   # the equator
    grid.line([(gx, gy - r), (gx, gy + r)], 0.8)                                                   # a meridian, and one pair curving
    grid.d.ellipse([(gx - 4.2) * SS, (gy - r) * SS, (gx + 4.2) * SS - 1, (gy + r) * SS - 1], outline=255, width=int(0.8 * SS))
    b.relief(grid.get(0.4) & disc, height=0.4, bevel=0.6, on="current", mat="gold", flat=True, polish=1.0)
    # rhinestones out on the wings, and two at the globe's shoulders
    for (x, y, rr) in ((16.5, 15.5, 1.7), (40.5, 15.5, 1.7), (19.3, 8.6, 1.2), (37.7, 8.6, 1.2), (19.3, 22.4, 1.2), (37.7, 22.4, 1.2)):   # (Hermit: in close round the globe)
        b.relief(M().ellipse(x, y, rr + 0.9, rr + 0.9), height=1.3, bevel=0.8, on=on, polish=1.0)   # the setting
        b.dome(x, y, rr, rr, height=1.0, on="current", mat="red")
        stone = M().ellipse(x, y, rr, rr).get()
        for y_, x_ in zip(*np.nonzero(stone)): b.lock[(int(x_), int(y_))] = 3 if (y_ + 0.5) > y else 4   # deep ruby
        b.lock[(int(x - 0.5), int(y - 0.5))] = 7                                                    # its sparkle
    b.ribbon("CHAMP", style="red", letters="gold")
    return b

KY_LONLAT = [(-89.42, 36.50), (-89.13, 36.98), (-88.70, 37.08), (-88.47, 37.07), (-88.08, 37.47), (-88.03, 37.80),
             (-87.59, 37.84), (-87.11, 37.77), (-86.52, 38.04), (-86.03, 37.99), (-85.76, 38.25), (-85.42, 38.53),
             (-85.17, 38.69), (-84.80, 38.79), (-84.82, 39.10), (-84.51, 39.10), (-83.83, 38.66), (-83.30, 38.62),
             (-82.99, 38.73), (-82.60, 38.47), (-82.59, 38.17), (-82.30, 37.68), (-81.97, 37.54), (-82.35, 37.27),
             (-82.72, 37.04), (-83.12, 36.77), (-83.68, 36.60), (-85.00, 36.62), (-86.50, 36.64), (-88.07, 36.68),
             (-88.07, 36.50)]


def ky_poly(x0, x1, ytop):
    lons = [p[0] for p in KY_LONLAT]; lats = [p[1] for p in KY_LONLAT]
    lo0, lo1, la1 = min(lons), max(lons), max(lats)
    sx = (x1 - x0) / (lo1 - lo0); sy = sx / math.cos(math.radians(37.5))
    return [(x0 + (lo - lo0) * sx, ytop + (la1 - la) * sy) for lo, la in KY_LONLAT]


def unemployed():
    b = make_plate("unemployed")
    b.relief(M().poly(ky_poly(9, 48, 7)), height=1.8, bevel=1.8, polish=1.0)
    b.ribbon("KENTUCKY", pad=2, style="frenchblue", letters="white")      # (Hermit, Nov 28 2026: Kentucky blue)
    return b


def axe_head(origin, u, flip=1):
    """felling axe head at the top of a handle; blade on the +t side when flip=1"""
    return local(origin, u, [(-1.6, -2.5 * flip), (1.6, -2.5 * flip), (1.8, 2.5 * flip), (3.6, 6.5 * flip), (-3.6, 6.5 * flip), (-1.8, 2.5 * flip)])


def fireoff():
    b = make_plate("fireofficer")
    crossed_axes(b, "silver")                                                                          # (Hermit, Nov 28 2026: Timber's crossed axes behind the hydrant, in silver)
    hyd = FIELD_H + 2.0                                                                                # (the hydrant stands in front of them)
    axes = b.raised.copy()
    b.relief(M().rect(7, 26, 43, 1), height=0.5, bevel=1)                                           # pavement
    b.cylinder(22, 25, 13, 2, height=1.2, axis="h", on=hyd)                                          # base flange
    for x in (23, 33): b.dome(x + 0.5, 25.5, 0.8, 0.8, height=0.5, on="current")
    b.cylinder(23, 12, 11, 13, height=2.2, on=hyd)                                                   # barrel
    b.cylinder(21, 11, 15, 2, height=1.0, axis="h", on=hyd + 1.4)                                    # top flange
    b.dome(C, 10.8, 6.4, 4.6, height=2.5, on=hyd)                                                    # bonnet
    b.relief(M().rect(27, 4.5, 3, 3), height=2.8, bevel=1, on=hyd)                                   # operating nut
    for sgn in (-1, 1):                                                                              # stubby side nozzles with caps
        b.cylinder(20 if sgn < 0 else 34, 15, 3, 5, height=1.6, axis="h", on=hyd + 0.3)
        b.cylinder(17 if sgn < 0 else 37, 14, 3, 7, height=2.0, on=hyd + 0.3)
        b.relief(M().rect(17 if sgn < 0 else 37, 17, 3, 1).get(), height=0.3, bevel=1, on="current", flat=True)
    b.dome(C, 19.5, 3.4, 3.4, height=1.4, on="current")                                             # pumper cap
    b.relief(M().rect(27, 18, 3, 3), height=0.45, bevel=1, on="current", flat=True)
    b.cut(M().rect(23, 23, 11, 1).get(), 0.25)
    hydrant = b.raised & ~M().rect(7, 26, 43, 1).get()
    hydrant &= ~axes | (b.h > FIELD_H + 2.0)                                                       # the hydrant only, not the axes behind it
    b.paint(hydrant, "yellow")                                                                      # (Hermit, Nov 28 2026: the hydrant yellow)
    b.ribbon("FIRE DEPT", style="red", letters="brass", pad=3)
    return b

def pine(m, cx, top, tiers, w0, dw, dy):
    for i in range(tiers):
        y = top + i * dy; w = w0 + i * dw
        m.poly([(cx, y), (cx - w, y + dy + 3), (cx + w, y + dy + 3)])
    return m


def parkranger():
    b = make_plate("parkranger")
    ridge = M().poly([(6, 22), (12, 15), (16, 18), (22, 12), (28, 17), (34, 11), (40, 16), (45, 13), (51, 19), (51, 26), (6, 26)])
    b.relief(ridge, height=0.55, bevel=1.4, mat="bronze", polish=0.3)                                # (Hermit, Nov 28 2026: the range in bronze)
    for cx, top, tiers, w0, dw, dy, hgt in ((13.5, 12, 3, 2.0, 1.4, 3.3, 1.5), (43.5, 12, 3, 2.0, 1.4, 3.3, 1.5), (C, 5, 4, 2.4, 1.8, 4.0, 1.9)):
        m = pine(M(), cx, top, tiers, w0, dw, dy)
        b.relief(m, height=hgt, bevel=1.5, on=FIELD_H + 0.3, mat="green")                             # (Nov 28 2026: green pines)
        for i in range(1, tiers):                                                                     # bough breaks
            y = top + i * dy + 2.6; w = w0 + (i - 1) * dw
            b.cut(M().line([(cx - w + 0.6, y), (cx + w - 0.6, y)], 0.8).get(0.5) & m.get(), 0.35)
        tx = int(cx); b.relief(M().rect(tx - 1 if cx == C else tx - 1, top + tiers * dy + 2, 3 if cx == C else 2, 2), height=1.0, bevel=1, on=FIELD_H + 0.3)
    b.relief(M().rect(6, 26, 45, 1), height=0.5, bevel=1)
    b.ribbon("RANGER", style="yellow")                                         # (Hermit, Nov 28 2026: a yellow ribbon)
    return b


def constructionworker():
    b = make_plate("constructionworker")
    # a hard hat, three-quarter front: ribbed dome over a brim whose peak dips toward us
    hb = FIELD_H + 0.3
    yy = np.mgrid[0:H, 0:W][0]
    brim = M().poly([(15, 19.2), (17.5, 18), (39.5, 18), (42, 19.2), (40.5, 21), (35, 23.6), (28.5, 25.6), (22, 23.6), (16.5, 21)]).get()
    b.relief(brim, height=1.5, bevel=1.6, on=hb, mat="yellow", polish=1.0)                       # (Nov 28 2026: safety yellow)
    dome = M().ellipse(C, 20, 11.5, 14).get() & (yy < 20)
    b.relief(dome, height=2.4, bevel=4.2, on=hb + 0.5, mat="yellow", polish=0.95)
    for dx in (-4.5, 4.5):                                                                           # side ribs
        b.relief(M().arc(C + dx * 0.15, 20, abs(dx) + 0.6, 13.4, 200 if dx < 0 else 270, 270 if dx < 0 else 340, 1.2).get(0.5) & dome, height=0.45, bevel=1, on="current", flat=True, polish=1.0)
    b.relief(M().rect(27, 6.5, 3, 13).get() & dome, height=0.5, bevel=1, on="current", flat=True, polish=1.0)   # centre rib
    b.paint((dome | brim) & b.solid, "yellow")                                                      # the ribs yellow too
    b.ribbon("LOCAL189")                                                         # (Hermit, Nov 28 2026: no space, a narrower ribbon)
    return b

def securityguard():
    b = make_plate("securityguard")
    # (Hermit, Nov 28 2026: the stars and the ribbon bronze, on the silver plate)
    b.relief(M().poly(star_pts(C, 15.0, 9.2, 3.8)), height=2.2, pyramid=True, mat="bronze", polish=1.0)
    b.dome(C, 15.0, 1.9, 1.9, height=0.7, on="current", mat="bronze")
    # (Hermit, Nov 28 2026: "just put 5 stars, 1 big star and then 2 on each side of the big star") two smaller stars
    # each side of the big one, stepping down and out in an arc
    for sgn in (-1, 1):
        for (dx, y, R, r) in ((13.5, 17.0, 3.8, 1.6), (19.0, 20.0, 3.0, 1.25)):
            b.relief(M().poly(star_pts(C + sgn * dx, y, R, r)).get() & b.field, height=1.4, bevel=0.7, mat="bronze", polish=1.0)
    b.ribbon("SECURITY", y=27, mat="bronze")
    return b


def carpenter():
    b = make_plate("carpenter")
    pb = FIELD_H + 0.2
    # the cast body: sole along the bottom, the cheek rising in a long low curve, nose and heel rounded off
    body = M().poly([(7.5, 25), (49.5, 25), (49.5, 22.2), (47.0, 20.2), (40, 19.0), (16, 19.0), (10.0, 20.2), (7.5, 22.2)])
    b.relief(body, height=1.6, bevel=1.2, on=pb, mat="iron", polish=0.9)
    b.cut(M().rect(9, 23, 40, 1).get(), 0.25, patina=False)                                               # the sole's edge
    # the knob up front: a turned mushroom on a short neck
    b.relief(M().rect(12, 16, 4, 4), height=1.3, bevel=1.0, on=pb + 0.6)
    b.dome(14, 13.2, 3.4, 3.6, height=2.0, on=pb + 0.6, polish=0.9)
    b.cut(M().rect(11, 16, 6, 1).get(), 0.25)
    # the frog: lever cap and iron bedded at 45 degrees, leaning back toward the tote
    u = (1.0, -1.25)
    cap = M().poly(local((24.5, 19.5), u, [(0, -2.6), (14.0, -2.4), (14.0, 2.4), (0, 2.6)]))
    b.relief(cap, height=1.7, bevel=1.1, on=pb + 0.4, mat="steel", polish=1.0)
    iron = M().poly(local((24.5, 19.5), u, [(13.0, -1.8), (16.5, -1.8), (16.5, 1.4), (13.0, 1.4)]))
    b.relief(iron, height=1.3, bevel=1.0, on=pb + 0.4, mat="steel", polish=0.8)
    b.cut(M().line(local((24.5, 19.5), u, [(7.5, -1.2), (7.5, 1.2)]), 0.8).get(0.45), 0.35)             # the cap's lever
    b.dome(*local((24.5, 19.5), u, [(4.5, 0)])[0], 1.0, 1.0, height=0.6, on="current", polish=1.0)    # the cap screw
    # depth adjuster wheel behind the frog
    b.dome(33.5, 17.6, 1.7, 1.7, height=1.2, on=pb + 1.0, mat="brass", polish=1.0)
    # the tote: a pistol grip raked back, the front edge hollowed for the fingers, a horn curling forward on top
    tote = M().poly([(38.0, 20.5), (45.8, 20.5), (47.2, 16.0), (48.6, 11.0), (49.6, 8.0), (48.8, 6.0), (46.6, 5.4),
                     (44.2, 6.0), (43.0, 7.4), (44.4, 8.8), (43.8, 11.2), (42.4, 13.8), (41.4, 16.4), (40.6, 18.6)]).get()
    b.relief(tote, height=1.9, bevel=1.4, on=pb + 0.6, polish=0.85)
    b.dome(43.6, 18.6, 0.9, 0.9, height=0.4, on="current", polish=1.0)                                    # the tote bolt
    b.ribbon("CARPENTER", pad=2)
    return b


def chef():
    b = make_plate("chef")
    # toque: three puffs over a pleated band
    tq = M().ellipse(21.5, 11.5, 5, 4.6).ellipse(35.5, 11.5, 5, 4.6).ellipse(C, 9.5, 6.4, 5.2).ellipse(C, 13.5, 10.5, 4.5)
    b.relief(tq, height=2.0, bevel=2.6, on=FIELD_H + 0.4)
    band = M().rect(20, 16, 17, 10)
    b.cylinder(20, 16, 17, 10, height=1.8, on=FIELD_H + 0.4)
    for x in (23, 26, 31, 34): b.cut(M().rect(x, 17, 1, 9), 0.25)
    b.relief(M().rect(20, 16, 17, 2), height=0.3, bevel=1, on="current", flat=True)
    b.cut(M().rect(20, 18, 17, 1), 0.25)
    # (Hermit, Nov 28 2026: "make the right vertical stripe on the cap red ... like they are the head chef") the
    # band's second pleat from the right in red, the one streak (Hermit: not the last one, a little more left)
    b.paint(M().rect(32, 19, 2, 7).get() & b.solid, "red")                                 # under the band's top line
    for y in range(19, 26):                                                                  # a clear red, lit on its left
        b.lock[(32, y)] = 5 if y < 25 else 4; b.lock[(33, y)] = 4 if y < 25 else 3
    # fork, left (Hermit, Nov 28 2026: the fork and the knife sat too high; both 2 px lower, the handles a little shorter)
    fk = M()
    for x in (10, 12, 14): fk.rect(x, 8, 1, 6)                                                       # (1 px in: the platter is narrower)
    fk.poly([(9.6, 13), (15.4, 13), (14, 17), (11, 17)]).rect(11.5, 16, 2, 14)                       # (Hermit: longer, more below; then one more pixel)
    b.relief(fk, height=1.4, bevel=1.0)
    # chef's knife, right, point up (Hermit, Nov 28 2026: a kitchen knife, not a hunting knife): a broad blade with a
    # straight spine on the left, a deep heel, the edge curving up to the point; no guard; a slim bolster and a riveted
    # handle in line with the spine, the heel standing out past it on the edge side
    kn = M().poly([(41, 6.4), (42.6, 7.4), (44.8, 9.8), (46.6, 13.0), (47.8, 16.4), (48.2, 19.4), (41, 19.4)])   # (1 px in)
    b.relief(kn, height=1.2, bevel=0.8, polish=1.0)
    b.relief(M().rect(41, 19.4, 4, 1.6), height=1.5, bevel=1)                                        # the bolster
    b.cylinder(41, 21, 4, 9, height=1.5)                                                             # the handle, in line with the spine (longer)
    b.cut(pix((43, 23), (43, 27)), 0.3)                                                              # rivets
    # (Hermit, Nov 28 2026: "Make the chef badge a French blue, like a Le Cordon Bleu") French blue enamel in the
    # field inside the silver rim, the toque and the cutlery standing in silver; CHEF on a French blue ribbon
    b.paint(b.field & ~b.raised, "frenchblue")
    b.ribbon("CHEF", style="frenchblue", letters="white")
    return b


def repairman():
    b = make_plate("repairman")
    sd = FIELD_H + 0.2
    # claw hammer leaning left out of the tray
    b.relief(tube([(19.5, 14), (15.5, 7.5)], [2.4, 2.4]), height=1.3, bevel=1, on=sd, polish=0.8)
    head = M().poly(local((15.2, 7.2), (-4, -6.5), [(-1.8, -4.6), (1.8, -4.6), (1.8, 3.0), (-1.8, 3.0)]))
    b.relief(head, height=1.9, bevel=1.0, on=sd + 0.2, polish=1.0)
    claw = tube(local((15.2, 7.2), (-4, -6.5), [(0, 3.0), (-0.6, 5.0), (-2.0, 6.4)]), [3.0, 2.2, 1.2]).get()
    b.relief(claw, height=1.6, bevel=1.0, on=sd + 0.2, polish=1.0)
    # wrench leaning right out of the tray
    b.relief(tube([(37.5, 14.5), (40.6, 7.4)], [2.6, 2.6]), height=1.3, bevel=1, on=sd, polish=1.0)
    jaw = M().ellipse(41.2, 5.6, 3.8, 3.4).get() & ~M().poly([(41.4, 5.8), (44.6, 0.8), (46.4, 2.6)]).get()
    b.relief(jaw, height=1.5, bevel=1, on=sd, polish=1.0)
    b.relief(M().rect(23, 7, 11, 2).rect(23, 7, 2, 7).rect(32, 7, 2, 7), height=1.4, bevel=1.0, on=FIELD_H + 0.3)     # carry handle
    bx = FIELD_H + 0.5
    b.relief(M().rect(10, 13, 37, 13), height=1.9, bevel=1.4, on=bx, mat="red", polish=0.9)          # red enamel box
    b.relief(M().rect(9, 13, 39, 3), height=2.3, bevel=1.0, on=bx, mat="red", polish=1.0)            # lid lip
    b.cut(M().rect(10, 16, 37, 1), 0.4)
    b.relief(M().rect(26, 15, 5, 4), height=2.4, bevel=1.0, on=bx, polish=1.0)                       # brass latch
    b.cut(pix((28, 17)), 0.4)
    for x in (12, 44): b.dome(x + 0.5, 23.5, 0.9, 0.9, height=0.4, on="current", mat="brass")
    b.ribbon("FIX IT")
    return b

BASS = {   # largemouth bass in profile, head at +s; units are pixels, origin mid-body (Nov 28 2026: the jaw low on the head, under the eye)
    "body": [(-13, -1.6), (-8, -4.2), (-2, -6.2), (4, -6.6), (9, -5.6), (12.5, -3.6), (15.0, -1.4), (16.4, 1.8), (12.8, 3.0), (15.6, 4.6),
             (13, 5.6), (8, 5.8), (2, 6.2), (-4, 5.2), (-9, 3.2), (-13, 1.6)],
    "tail": [(-12, -1.4), (-18, -6.2), (-16.6, 0), (-18, 6.2), (-12, 1.4)],
    "spiny": [(-4, -5.4), (-3, -10), (-1, -8.6), (0.5, -10.2), (2, -8.6), (3.5, -9.6), (5, -6.4)],
    "soft": [(-11, -2.6), (-9, -7.6), (-5.5, -5.2)],
    "anal": [(-8, 3.6), (-6, 8.2), (-3, 5.4)],
    "pelvic": [(2, 5.8), (3.5, 9), (5.5, 5.8)],
}


def fisherman():
    b = make_plate("fisherman")
    org = (27.5, 15.5); u = (math.cos(math.radians(-20)), math.sin(math.radians(-20)))          # (Nov 28 2026: leaping a little more)
    P = lambda key: local(org, u, BASS[key])
    fb = FIELD_H + 0.2
    for key, hgt in (("tail", 1.2), ("spiny", 1.0), ("soft", 1.0), ("anal", 1.0), ("pelvic", 1.0)):
        b.relief(M().poly(P(key)), height=hgt, bevel=0.9, on=fb, polish=0.6)
    body = M().poly(P("body")).get()
    b.relief(body, height=2.2, bevel=2.4, on=fb + 0.1, polish=0.9)
    spiny = M().poly(P("spiny")).get()
    for s0 in (-2.5, -0.5, 1.5, 3.5):                                                                # fin rays
        b.cut(M().line(local(org, u, [(s0, -6.4), (s0 + 0.3, -9)]), 0.6).get(0.45) & spiny, 0.2)
    b.cut(M().line(local(org, u, [(-12, 0.2), (-6, -0.6), (0, 0.4), (6, -0.8)]), 0.9).get(0.45) & body, 0.35)   # dark lateral band
    b.cut(M().line(local(org, u, [(9.4, -4.2), (8.4, 0), (9.4, 4)]), 0.7).get(0.45) & body, 0.4)     # gill cover
    e = local(org, u, [(12, -2.4)])[0]
    b.dome(e[0], e[1], 1.3, 1.2, height=0.6, on="current", polish=1.0); b.cut(pix((int(e[0]), int(e[1]))), 0.45)
    mouth = local(org, u, [(16.4, 2.0), (12.4, 3.0), (15.6, 4.2)])                 # (Hermit, Nov 28 2026: lower; a bass's mouth sits low)
    b.cut(M().poly(mouth), 0.6)
    tip = local(org, u, [(14.2, 3.0)])[0]                                                            # the line, to the lure in its jaw
    b.relief(M().line([(15, 5.4), (24, 6.2), (tip[0], tip[1])], 0.7).get(0.35), height=0.4, bevel=1, flat=True, polish=1.0)
    # the water it leaps from (Hermit, Nov 28 2026: "Add some turquoise ... below the fish ... to represent some
    # waves"): a band of turquoise enamel under the fish, its top rolling in long low waves, bright on the crests and
    # deeper below; on the bare field only, so the fish stays in front of it
    top = {x: 22 + (0, 0, 1, 1, 1, 1, 0, 0, -1, -1, -1, -1)[(x + 3) % 12] // 1 for x in range(7, 51)}
    water = np.zeros((H, W), bool)
    for x, t in top.items(): water[t:26, x] = True
    water &= b.field & ~b.raised
    b.relief(water, height=0.4, bevel=0.5, on=FIELD_H + 0.05, mat="turq", flat=True, polish=1.0)
    for y_, x_ in zip(*np.nonzero(water)):
        d = y_ - top[int(x_)]
        b.lock[(int(x_), int(y_))] = 6 if d == 0 else 4 if d == 1 else 3 if d < 3 else 2
    b.ribbon("ANGLER")
    b.patina |= b.field & ~b.raised                                                                # (Nov 28 2026) the field antiqued dark, as a trophy buckle's, so the polished bass stands off it
    return b

SERIF_M = [
    "####.....####",
    ".###.....###.",
    ".####...####.",
    ".##.##.##.##.",
    ".##.##.##.##.",
    ".##..###..##.",
    ".##..###..##.",
    ".##...#...##.",
    ".##.......##.",
    ".##.......##.",
    ".##.......##.",
    "####.....####",
]
SERIF_D = [
    "########...",
    ".##....##..",
    ".##.....##.",
    ".##.....##.",
    ".##.....###",
    ".##.....###",
    ".##.....###",
    ".##.....###",
    ".##.....##.",
    ".##.....##.",
    ".##....##..",
    "########...",
]


def doctor():
    b = make_plate("doctor")
    eb = FIELD_H + 0.2
    # the staff, its ball finial and the wings spread from just under the ball
    b.relief(M().rect(28, 7, 1, 25), height=1.2, bevel=1, on=eb, polish=1.0)
    b.dome(C, 6.0, 1.6, 1.6, height=1.4, on=eb, mat="red", polish=1.0)                               # (Nov 28 2026) a ruby on the finial
    lw = [(27.6, 9.0), (24, 7.6), (20, 6.4), (15.5, 5.6), (13.0, 6.0), (15.0, 7.2), (13.4, 8.0), (16.4, 8.8),
          (15.4, 9.8), (19.0, 10.2), (18.6, 11.2), (22.6, 11.2), (27.6, 12.4)]
    wings = M().poly(lw).poly(mirror(lw))
    b.relief(wings, height=1.3, bevel=1.2, on=eb, polish=0.95)
    wm = wings.get()
    for sgn in (-1, 1):
        for (x1, y1) in ((15.8, 7.4), (16.4, 9.2), (19.4, 10.6)):
            x0, y0 = 25.0, 9.6
            xs = lambda x: C + sgn * (C - x)
            b.cut(M().line([(xs(x0 + (x1 - x0) * 0.4), y0 + (y1 - y0) * 0.4), (xs(x1), y1)], 0.55).get(0.45) & wm, 0.3)
    # two snakes twining up the staff, crossing at every turn, heads facing each other under the wings
    sn = M()
    for sgn in (-1, 1):
        pts = [(C + sgn * 2.6 * math.sin((y - 13.5) / 3.6 * math.pi) * (1.0 - (y - 13) / 40), y) for y in np.linspace(14.5, 29.5, 40)]
        sn = tube(pts, [1.25] * len(pts), sn)
        sn = tube([(C + sgn * 2.0, 14.6), (C + sgn * 2.6, 13.2), (C + sgn * 1.4, 12.6)], [1.6, 1.8, 1.2], sn)
    b.relief(sn, height=1.0, bevel=1.0, on=eb + 0.4, mat="green", polish=1.0)                       # (Hermit, Nov 28 2026: colour) green snakes
    # the letters, raised and buffed
    m = rows_mask(SERIF_M, 9, 15)
    d = rows_mask(SERIF_D, 37, 15)
    b.relief(m | d, height=1.6, bevel=1.0, on=eb, polish=1.0)
    return b


def veteran():
    b = make_plate("veteran")
    eb = FIELD_H + 0.2
    # wings displayed and raised, built feather by feather: each a tapered quill from the shoulder out to its tip,
    # laid lowest first so every feather above overlaps the one below and the overlaps read as clean steps
    tips = [(15.0, 19.8), (11.0, 17.6), (8.2, 14.6), (7.0, 11.0), (8.0, 7.6), (10.6, 4.6)]
    roots = [(23.6, 19.0), (23.0, 17.6), (22.6, 16.2), (22.6, 14.8), (23.0, 13.6), (24.4, 12.6)]
    wm = np.zeros((H, W), bool)
    owner = np.full((H, W), -1, np.int16)
    for i, (tp, rt) in enumerate(zip(tips, roots)):
        for sgn in (1, -1):
            pts = [rt, tp] if sgn > 0 else mirror([rt, tp])
            f = tube(pts, [3.4, 2.2]).get()
            b.relief(f, height=1.25, bevel=1.0, on=eb + 0.12 * i, polish=1.0)
            wm |= f; owner[f] = i
    # a dark seam where each feather tucks under the next one up
    up = np.full((H, W), -1, np.int16)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        up = np.maximum(up, np.roll(np.roll(owner, dy, 0), dx, 1))
    b.cut((owner >= 0) & (up > owner), 0.45)
    # the coverts: a smooth shoulder over the quill roots, its lower edge scalloped
    for sgn in (1, -1):
        cov = [(25.6, 12.4), (22.0, 11.4), (18.6, 11.0), (16.6, 12.6), (16.4, 14.6), (17.8, 16.6), (20.4, 18.0), (25.6, 18.6)]
        b.relief(M().poly(cov if sgn > 0 else mirror(cov)), height=1.45, bevel=1.4, on=eb + 0.5, polish=1.0)
    # the tail fanned under the shield
    tail = M().poly([(26.0, 22.0), (31.0, 22.0), (33.4, 26.6), (23.6, 26.6)])
    b.relief(tail, height=1.4, bevel=1.0, on=eb, polish=0.9)
    for x in (26.6, 30.4): b.cut(M().line([(x, 23.4), (C + (x - C) * 2.0, 26.0)], 0.5).get(0.5), 0.3)
    # olive branch in the right talon (viewer's left), arrows in the left
    b.relief(tube([(24.0, 21.8), (21.0, 23.4), (17.6, 24.0)], [1, 1, 1]), height=0.8, bevel=1, on=eb)
    for (x, y, a) in ((20.0, 22.4, -2.6), (17.8, 22.9, -2.9), (19.4, 25.0, 2.6)):
        b.relief(M().poly(leaf(x, y, a, L=1.5, Wd=0.85)), height=0.9, bevel=1, on=eb + 0.1, polish=0.9)
    for dy in (0.0, 1.6):
        b.relief(M().line([(33.0, 21.6 + dy * 0.3), (39.6, 22.8 + dy)], 0.7).get(0.5), height=0.7, bevel=1, on=eb, flat=True, polish=1.0)
    b.relief(pix((39, 21), (40, 22), (39, 25), (40, 25)), height=0.6, bevel=1, on=eb, flat=True)        # arrowheads
    # the white head turned to its right (viewer's left), hooked brass beak, a gap above it for the plate to show
    neck = M().poly([(25.6, 14.0), (31.4, 14.0), (31.0, 11.0), (26.0, 11.0)]).get()
    b.relief(neck, height=1.8, bevel=1.2, on=eb + 0.5, polish=0.9)
    head = M().ellipse(C, 9.2, 3.0, 2.8).get() | neck & (np.mgrid[0:H, 0:W][0] < 12)
    b.relief(head, height=2.0, bevel=1.3, on=eb + 0.8, polish=1.0)
    b.paint(head, "white")
    beak = M().poly([(26.0, 8.6), (23.2, 9.4), (23.4, 10.8), (24.4, 10.4), (26.0, 10.8)]).get() & ~head
    b.relief(beak, height=2.2, bevel=1.0, on=eb + 0.8, mat="goldplate", polish=1.0)
    b.cut(pix((27, 8)), 0.5)
    # the shield on the breast: blue chief with three stars, red and white pales, pointed foot
    shield = M().poly([(24, 13.5), (33, 13.5), (33, 19), (28.5, 22.6), (24, 19)])
    sm = shield.get()
    b.relief(sm, height=1.3, bevel=1.0, on=eb + 0.6, polish=1.0, flat=True)
    yy, xx = np.mgrid[0:H, 0:W]
    b.paint(sm, "white")
    chief = sm & (yy < 16)
    b.paint(chief, "blue")
    b.paint(sm & ~chief & (xx % 2 == 0), "red")
    b.paint(pix((26, 14), (28, 14), (30, 14)), "white")
    b.ribbon("VETERAN")
    return b


def leaf(cx, cy, ang, L=2.6, Wd=1.3):
    return [(cx + L * math.cos(t) * math.cos(ang) - Wd * math.sin(t) * math.sin(ang),
             cy + L * math.cos(t) * math.sin(ang) + Wd * math.sin(t) * math.cos(ang)) for t in np.linspace(0, 2 * math.pi, 14)]


def laurel(b, sgn, base=(None, 25)):
    stem = [(C + sgn * 8.5, 25.5), (C + sgn * 13.5, 23), (C + sgn * 16.5, 18), (C + sgn * 17, 12), (C + sgn * 15.5, 6.5)]
    b.relief(tube(stem, [1, 1, 1, 1, 1]), height=0.7, bevel=1)
    pts = []
    for i in range(len(stem) - 1):
        (x0, y0), (x1, y1) = stem[i], stem[i + 1]
        for t in (0.25, 0.75): pts.append((x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, math.atan2(y1 - y0, x1 - x0)))
    for k, (x, y, a) in enumerate(pts):
        side = 1 if k % 2 else -1
        nx, ny = -math.sin(a) * side, math.cos(a) * side
        b.relief(M().poly(leaf(x + nx * 1.6, y + ny * 1.6, a + side * 0.6)), height=1.0, bevel=1.0, on=FIELD_H + 0.1, polish=0.9)


def nurse():
    """Florence Nightingale's lamp, lit, in a laurel wreath (Hermit, Nov 28 2026: the cross and RN "shows no respect to
    nurses at all"; the lamp, "light it up"). The lady with the lamp is nursing's own emblem, the one on the pins nurses
    are given when they graduate. A brass oil lamp facing right, its flame burning at the spout with a glow round it,
    laurel up both sides, NURSE in white on a red ribbon"""
    b = make_plate("nurse")
    for sgn in (-1, 1): laurel(b, sgn)
    on = FIELD_H + 0.3
    # the handle, a loop at the back
    b.relief(tube([(21.0, 17.6), (18.6, 17.0), (17.6, 19.2), (18.6, 21.6), (21.0, 21.6)], [1.5, 1.5, 1.5, 1.5, 1.5]),
             height=1.3, bevel=1.0, on=on, mat="brass", polish=0.9)
    # the spout, tapering up and out to the right
    b.relief(M().poly([(32.5, 17.0), (37.0, 15.6), (39.6, 14.6), (40.2, 15.8), (37.6, 18.4), (33.0, 21.2)]),
             height=1.5, bevel=1.0, on=on, mat="brass", polish=1.0)
    # the body, the foot under it, the lid and its knob on top
    b.relief(M().ellipse(27.0, 19.4, 7.4, 3.9), height=2.2, bevel=2.4, on=on, mat="brass", polish=1.0)
    b.relief(M().rect(25, 23, 4, 1.6), height=1.6, bevel=1.0, on=on, mat="brass")
    b.relief(M().ellipse(27.0, 25.0, 4.6, 1.3), height=1.5, bevel=1.0, on=on, mat="brass", polish=1.0)
    b.dome(27.0, 15.6, 3.0, 1.5, height=1.0, on="current", mat="brass")
    b.dome(27.0, 13.6, 0.9, 0.9, height=0.6, on="current", mat="brass")
    # (Hermit, Nov 28 2026: "Instead of trying to do a flame on a piece of metal, why not use a gemstone there? Amber,
    # perhaps?") the flame is an amber stone cut to a flame's shape, a polished cabochon in a brass bezel at the spout
    fx, fy = 40.4, 10.0
    stone = M().poly([(40.4, 5.6), (42.2, 8.0), (43.2, 10.6), (42.6, 13.0), (40.4, 14.6), (38.2, 13.0), (37.6, 10.6), (38.6, 8.0)])
    sm = stone.get()
    bezel = ndi.binary_dilation(sm) & ~sm
    b.relief(bezel | sm, height=1.6, bevel=1.0, on=FIELD_H + 0.6, mat="brass", polish=1.0)      # the bezel
    b.relief(sm, height=1.6, bevel=2.6, on="current", mat="amber", polish=1.0)                   # the stone, domed
    b.cut(M().line([(39.6, 9.8), (41.2, 13.0)], 0.8).get(0.5) & ndi.binary_erosion(sm), 0.2, patina=False)   # the light inside it
    b.lock[(39, 8)] = 7; b.lock[(39, 9)] = 7; b.lock[(40, 8)] = 6                            # its catch-light
    b.ribbon("NURSE", style="red", letters="white")
    return b

def crossed_axes(b, mat="bronze", handle=None, k=1.0):
    """two axes crossed, heads up and out (Timber's; Fire Dept's behind its hydrant, Nov 28 2026); k scales the pair
    about its crossing (Timber's round plate is narrower)"""
    for sgn in (-1, 1):
        top = (C + sgn * 13.5 * k, 16 + (8.5 - 16) * k); bot = (C - sgn * 12 * k, 16 + (24 - 16) * k)
        u = (top[0] - bot[0], top[1] - bot[1])
        b.relief(tube([bot, top], [2.8, 2.6]), height=1.3, bevel=1.0, on=FIELD_H + 0.1, mat=handle or mat)
        head = M().poly(local(top, u, [(x_ * k, y_ * k) for x_, y_ in [(-1.9, -2.8 * sgn), (1.9, -2.8 * sgn), (2.1, 2.5 * sgn), (4.2, 7.0 * sgn), (-4.2, 7.0 * sgn), (-2.1, 2.5 * sgn)]]))
        b.relief(head, height=1.6, bevel=1.1, on=FIELD_H + 0.3, mat=mat, polish=1.0)
        edge = local(top, u, [(-4.0 * k, 6.6 * sgn * k), (4.0 * k, 6.6 * sgn * k)])
        b.relief(M().line(edge, 0.8).get(0.4), height=0.25, bevel=1, on="current", mat=mat, flat=True, polish=1.0)


def lumberjack():
    b = make_plate("lumberjack")
    b.paint(b.plate_mask & ~b.field, "steel")                                                        # the blade's toothed rim in bright steel
    crossed_axes(b, "bronze", handle="red", k=0.8)                                                     # (Hermit, Nov 28 2026: bronze heads, red handles; smaller for the round plate)
    # the log across the bottom, end grain to the left
    lg = FIELD_H + 0.6
    b.cylinder(15, 20, 28, 6, height=1.9, axis="h", on=lg, mat="bronze")                           # (narrower, inside the round plate)
    for (x, y, w) in ((19, 22, 3), (24, 24, 4), (31, 21, 4), (37, 23, 3)):
        b.cut(M().rect(x, y, w, 1), 0.3)
    b.relief(M().ellipse(15.5, 23.0, 2.6, 3.2), height=2.0, bevel=1.2, on=lg, mat="bronze", polish=0.4)
    b.cut(M().ellipse(15.5, 23.0, 1.6, 2.0).get() & ~M().ellipse(15.5, 23.0, 0.9, 1.2).get(), 0.25)
    b.ribbon("LUMBER")                                                           # (Hermit, Nov 28 2026: LUMBER, not TIMBER)
    return b


BOLD = {
    "B": ["#####.", "##..##", "##..##", "#####.", "##..##", "##..##", "##..##", "#####."],
    "O": [".####.", "##..##", "##..##", "##..##", "##..##", "##..##", "##..##", ".####."],
    "D": ["#####.", "##..##", "##..##", "##..##", "##..##", "##..##", "##..##", "#####."],
    "Y": ["##..##", "##..##", "##..##", ".####.", "..##..", "..##..", "..##..", "..##.."],
    "C": [".#####", "##....", "##....", "##....", "##....", "##....", "##....", ".#####"],
    "H": ["##..##", "##..##", "##..##", "######", "##..##", "##..##", "##..##", "##..##"],
    "I": ["##", "##", "##", "##", "##", "##", "##", "##"],
    "S": [".#####", "##....", "##....", ".####.", "....##", "....##", "....##", "#####."],
    "E": ["#####", "##...", "##...", "####.", "##...", "##...", "##...", "#####"],
    "L": ["##...", "##...", "##...", "##...", "##...", "##...", "##...", "#####"],
}


def bold_w(t): return sum(len(BOLD[c][0]) + 1 for c in t) - 1


def bold_mask(t, x, y):
    m = np.zeros((H, W), bool); cx = x
    for c in t:
        m |= rows_mask(BOLD[c], cx, y); cx += len(BOLD[c][0]) + 1
    return m


def small_text(t, x, y, space=1):
    m = np.zeros((H, W), bool); cx = x
    for c in t:
        if c == " ": cx += space; continue
        m |= text_mask(c, cx, y); cx += len(FONT[c][0]) + 1
    return m


def small_w(t, space=1): return sum(space if c == " " else len(FONT[c][0]) + 1 for c in t) - 1


def fitnessinstructor():
    b = make_plate("fitnessinstructor")
    field = b.field.copy()
    b.paint(field, "black")                                                                            # black enamel sign
    lh = FIELD_H + 0.2
    top = bold_mask("BODY", 29 - bold_w("BODY") // 2 - 1, 6)
    mid = bold_mask("CHISEL", 29 - bold_w("CHISEL") // 2 - 1, 15)
    letters = top | mid
    b.relief(letters, height=1.1, bevel=0.8, on=lh, mat="white", polish=1.0, flat=True)
    yy, xx = np.mgrid[0:H, 0:W]
    def span(m): c = np.nonzero(m.any(0))[0]; return (xx >= c.min()) & (xx <= c.max())
    stripe = (((yy == 10) & span(top)) | ((yy == 19) & span(mid))) & field
    b.paint(stripe & letters, "red")
    b.relief(stripe & ~letters, height=0.25, bevel=1, on=FIELD_H, mat="red", polish=0.6, flat=True)
    # the chisel stroke cutting in at the top left
    bx = np.nonzero(top.any(0))[0].min()
    b.relief(M().line([(bx - 4.2, 4.2), (bx - 0.6, 7.2)], 0.9).get(0.45) & field, height=1.1, bevel=1, on=lh, mat="white", flat=True)
    tag = "GYM & FITNESS"
    tw = small_w(tag, space=0)                       # 46 px: the sign's field is 49, so the spaces go
    b.relief(small_text(tag, 28 - tw // 2, 26, space=0), height=0.6, bevel=1, on=FIELD_H, mat="silver", flat=True, polish=1.0)
    return b


def burgerflipper():
    b = make_plate("burgerflipper")
    word = "BEST FLIPPER"; tw = text_w(word); px0 = 28 - tw // 2 - 2
    plaque = M(); plaque.d.rounded_rectangle([px0 * SS, 4 * SS, (px0 + tw + 4) * SS - 1, 11 * SS - 1], radius=1.5 * SS, fill=255)
    b.relief(plaque, height=1.6, bevel=1.0, polish=1.0)
    b.cut(text_mask(word, 28 - tw // 2, 5), 0.45)
    bb = FIELD_H + 0.3
    yy = np.mgrid[0:H, 0:W][0]
    crown = M().ellipse(C, 17.5, 11, 5.6).get() & (yy < 18) & (yy >= 12)
    b.relief(crown, height=2.1, bevel=2.8, on=bb, polish=1.0)
    for (x, y) in ((23, 13), (28, 12.6), (33, 13), (25.5, 15), (30.5, 15)):                         # sesame seeds
        b.relief(pix((int(x), int(y)), (int(x) + 1, int(y))), height=0.35, bevel=1, on="current", flat=True, polish=1.0)
    lettuce = M().poly([(17, 18)] + [(17 + k, 19.4 + 0.7 * math.sin(k * 1.4)) for k in range(0, 24)] + [(40, 18)])
    b.relief(lettuce, height=1.3, bevel=1.0, on=bb)
    b.cylinder(18, 19.5, 22, 3, height=1.6, axis="h", on=bb)                                          # patty
    b.relief(M().poly([(21, 19.4), (23, 19.4), (22, 21.2)]).poly([(33, 19.4), (35, 19.4), (34, 21.6)]), height=1.7, bevel=1, on=bb, polish=1.0)   # cheese drips
    heel = M(); heel.d.rounded_rectangle([18 * SS, 22.6 * SS, 40 * SS - 1, 26.4 * SS - 1], radius=1.8 * SS, fill=255)
    b.relief(heel, height=1.8, bevel=1.4, on=bb)
    b.cut(M().rect(18, 22, 22, 1).get(), 0.3)
    b.ribbon("SPIFFOS '91", style="red", letters="goldplate", pad=2, tail_len=3)
    return b



def bolt_pts(cx, cy, ang, sc):
    a = math.radians(ang); ca, sa = math.cos(a), math.sin(a)
    return [(cx + sc * (x * ca - y * sa), cy + sc * (x * sa + y * ca)) for x, y in BOLT]


def fist(b, x, y, arm="down", arm_len=10):
    """front-on fist, knuckles up; (x, y) = top-left of the finger columns. 15 wide x 15 tall."""
    fa = FIELD_H + 1.0
    if arm == "down":
        a = M(); a.d.rounded_rectangle([(x + 2.1) * SS, (y + 11.6) * SS, (x + 12.1) * SS - 1, (y + 11.6 + arm_len) * SS - 1], radius=1.5 * SS, fill=255)
        b.relief(a, height=1.7, bevel=2.2, on=fa, polish=0.8)
    elif arm == "downright":
        b.relief(M().poly([(x + 6, y + 12), (x + 14.5, y + 10), (x + 20, y + 22), (x + 11, y + 23)]), height=1.7, bevel=2.2, on=fa, polish=0.8)
    palm = M(); palm.d.rounded_rectangle([x * SS, (y + 3.6) * SS, (x + 14.6) * SS - 1, (y + 14.6) * SS - 1], radius=3 * SS, fill=255)
    b.relief(palm, height=1.8, bevel=2.0, on=fa, polish=0.9)
    for x0 in (0, 3.8, 7.6, 11.4):
        f = M(); f.d.rounded_rectangle([(x + x0) * SS, y * SS, (x + x0 + 3.4) * SS - 1, (y + 9.2) * SS - 1], radius=1.7 * SS, fill=255)
        b.relief(f, height=1.7, bevel=1.2, on=fa + 0.6, polish=1.0)
    for dx in (3.6, 7.4, 11.2): b.cut(M().rect(int(x + dx), int(y + 1.1), 1, 7.5).get(), 0.7)
    # the thumb folds across the index finger and stops at about the middle finger
    th = tube([(x - 0.6, y + 10.6), (x + 2.4, y + 9.0), (x + 5.0, y + 8.3), (x + 6.4, y + 8.4)], [4.4, 3.8, 3.2, 2.6]).get()
    b.relief(th, height=1.5, bevel=1.2, on=fa + 1.4, polish=1.0)
    b.cut(M().line([(x + 4.6, y + 7.4), (x + 6.2, y + 7.5)], 0.6).get(0.4) & th, 0.25)               # thumbnail
    b.cut(M().line([(x + 0.4, y + 12.2), (x + 6.4, y + 10.6)], 0.6).get(0.45), 0.35)                # shadow under the thumb


STAND = [(29.5, 4.5), (39.5, 4.5), (32.5, 12.6), (38.5, 12.6), (20.5, 28), (25.6, 17.4), (19, 17.4)]


# palm-side raised fist, authored pixel by pixel. #=hand  c=crease  T=thumb  n=thumbnail  w=wrist  .=empty
FIST = [
    "...##..##..##..##.",
    "..################",
    "..####c###c###c###",
    "..####c###c###c###",
    "..####c###c###c###",
    ".TTTTTTTTTc###c###",
    "TTTTTTTTnTc###c###",
    "TTTTTTTTT#cccccccc",
    ".TTTTTTT##########",
    "..################",
    "...##############.",
    "....############..",
]

def sprite_masks(rows, ox, oy):
    ms = {}
    for r, row in enumerate(rows):
        for c, ch in enumerate(row):
            if ch == ".": continue
            ms.setdefault(ch, np.zeros((H, W), bool))[oy + r, ox + c] = True
    return ms

def fist3(b, ox, oy, arm_len=11, arm_w=(5, 14), sleeve=True):
    fa = FIELD_H + 1.0
    ms = sprite_masks(FIST, ox, oy)
    allm = np.zeros((H, W), bool)
    for m in ms.values(): allm |= m
    # forearm first, under the fist
    x0, x1 = ox + arm_w[0], ox + arm_w[1]
    arm = M().poly([(x0, oy + 11), (x1 + 1, oy + 11), (x1 + 2, oy + 11 + arm_len), (x0 - 1, oy + 11 + arm_len)]).get()   # forearm, widening toward the elbow
    b.relief(arm, height=1.6, bevel=2.2, on=fa - 0.1, polish=0.75)
    if sleeve:
        b.relief(M().rect(x0 - 1, oy + 18, x1 - x0 + 3, arm_len - 7).get(), height=1.9, bevel=1.2, on=fa - 0.1, polish=0.55)
        b.cut(M().rect(x0 - 1, oy + 19, x1 - x0 + 3, 1).get(), 0.3)
    b.relief(allm, height=1.9, bevel=1.4, on=fa, polish=0.95)                                        # the hand as one mass
    thumb = ms.get("T", 0) | ms.get("n", 0)
    b.relief(thumb, height=0.9, bevel=1.0, on="current", polish=1.0)                                 # thumb stands proud of the fingers
    b.cut(ms["c"], 0.22, patina=False)                                                                # creases stop inside the hand (Nov 28 2026: shallow, a soft shadow; cut deep and black they read "111")
    if "n" in ms: b.cut(ms["n"], 0.25, patina=False)
    for kx in (3, 7, 11, 15): b.lock[(ox + kx, oy)] = 7               # each knuckle catches the light

def electrician():
    """A spark gap (Hermit, Nov 28 2026: the union fist throwing a bolt would not draw at this size; "two points spread
    apart with a spark connection in between ... the spark in the center ... two ... rods coming from each side"). A
    steel rod comes in from each side of the plate through a white ceramic insulator and ends in a point; a bright
    spark jumps the gap between them in the middle, a few sparks thrown off it. LOCAL 369 on a red ribbon in brass"""
    # (Hermit, Nov 28 2026: "a couple notch cutouts in the top for different gauge wires ... not just form, it also has
    # some function ... so they can measure wire gauges") three slots of falling width cut through the top edge, the
    # wire gauge on a stripper, each with its size stamped under it: 10, 12, 14, the house wires (AWG counts up as the
    # wire gets thinner; Hermit caught 3, 2, 1 running the wrong way). Cut after the rim is raised, with only a
    # thin edge round each (Hermit: "less of a border"; cut before, the rim looped round every slot)
    b = make_plate("electrician")
    ty = int(np.nonzero(b.solid[:, int(C)])[0].min())                                               # the plate's top edge
    slots = np.zeros((H, W), bool)
    for x0, w, num in ((14, 3, "10"), (28, 2, "12"), (42, 1, "14")):     # spread out, so each size has room
        slots[:ty + 5, x0:x0 + w] = True
        b.cut(text_mask(num, int(round(x0 + (w - 1) / 2.0 - (text_w(num) - 1) / 2.0)), ty + 8), 0.45)
    edge = ndi.binary_dilation(slots) & ~slots & b.solid
    b.solid &= ~slots; b.field &= ~slots; b.raised &= ~slots; b.patina &= ~slots
    b.h[slots] = 0; b.mat[slots] = -1
    b.h[edge] -= 0.5                                                                                # the slot's thin edge
    on = FIELD_H + 0.3
    cy = 20.5                                                                                         # (Hermit: rods and spark 5 px lower)
    for sgn in (-1, 1):
        x_out, x_tip = C + sgn * 23.5, C + sgn * 6.5                                                 # the plate's edge, the point
        b.relief(tube([(x_out, cy), (C + sgn * 11.0, cy)], [4.0, 4.0]), height=1.5, bevel=1.2, on=on, mat="steel", polish=1.0)
        b.relief(M().poly([(C + sgn * 11.2, cy - 2.0), (x_tip, cy - 0.3), (x_tip, cy + 0.3), (C + sgn * 11.2, cy + 2.0)]),
                 height=1.6, bevel=0.8, on=on, mat="steel", polish=1.0)                                # the point
        # a porcelain insulator on the rod: a white drum with two grooves cut round it, three ribs
        x0, x1 = sorted((C + sgn * 14.5, C + sgn * 20.5))
        ins = M(); ins.d.rounded_rectangle([x0 * SS, (cy - 3.0) * SS, x1 * SS - 1, (cy + 3.0) * SS - 1], radius=1.2 * SS, fill=255)
        b.relief(ins, height=1.9, bevel=1.0, on=on, mat="white", polish=1.0)
        for gx in (x0 + 2, x0 + 4): b.cut(M().rect(int(gx), int(cy - 2.5), 1, 5).get(), 0.45, patina=False)
    # the spark: a jagged arc leaping the gap from point to point, white hot, a fork off it, a tight gold glow, sparks
    main = [(C - 6.5, cy), (C - 4.0, cy - 3.4), (C - 1.4, cy + 2.4), (C + 1.2, cy - 3.0), (C + 3.8, cy + 2.6), (C + 6.5, cy)]
    arc = M().line(main, 1.0).get(0.4)
    arc |= M().line([(C - 1.4, cy + 2.4), (C - 2.6, cy + 4.8)], 0.9).get(0.4)                         # the fork, down (clear of the numbers)
    glow = ndi.binary_dilation(arc) & ~arc & b.field & ~b.raised
    b.relief(glow, height=0.3, bevel=0.5, on=FIELD_H + 0.1, mat="goldplate", flat=True, polish=1.0)
    b.relief(arc, height=0.8, bevel=0.5, on=on + 0.4, mat="goldplate", flat=True, polish=1.0)
    for y_, x_ in zip(*np.nonzero(glow)): b.lock[(int(x_), int(y_))] = 4
    for y_, x_ in zip(*np.nonzero(arc)): b.lock[(int(x_), int(y_))] = 7
    for (x, y) in ((C - 5.0, cy - 5.0), (C + 5.5, cy - 4.5), (C + 5.0, cy + 4.5)):
        b.relief(pix((int(x), int(y))), height=0.5, bevel=1, on=FIELD_H + 0.1, mat="goldplate", flat=True, polish=1.0)
        b.lock[(int(x), int(y))] = 6
    b.ribbon("LOCAL 369", style="red", letters="brass")                     # (Hermit: LOCAL 369 red)
    return b

def gear(b, cx, cy, r, teeth, tooth_h, height, on, bore, tw=1.4):
    m = M().ellipse(cx, cy, r, r)
    for k in range(teeth):
        a = 2 * math.pi * k / teeth + math.pi / teeth
        m.poly(local((cx, cy), (math.cos(a), math.sin(a)), [(r - 1, -tw), (r + tooth_h, -tw), (r + tooth_h, tw), (r - 1, tw)]))
    b.relief(m, height=height, bevel=1.2, on=on, polish=0.95)
    if bore: b.cut(M().ellipse(cx, cy, bore, bore), 0.8)
    return m

EQ_GLYPHS = {"=": ["000", "111", "000", "111", "000"],
             "^": ["11", "01", "10", "11", "00"],                                                     # a small raised 2 (squared)
             "p": ["000", "111", "101", "101", "101"]}                                                # pi


def eq_mask(t, x, y):
    """t in the stamping font with = , pi (p) and squared (^) added"""
    m = np.zeros((H, W), bool)
    for ch in t:
        g = EQ_GLYPHS.get(ch) or FONT[ch]
        for r, row in enumerate(g):
            for c, v in enumerate(row):
                if v == "1" and 0 <= x + c < W and 0 <= y + r < H: m[y + r, x + c] = True
        x += len(g[0]) + 1
    return m


def eq_w(t): return sum(len((EQ_GLYPHS.get(ch) or FONT[ch])[0]) + 1 for ch in t) - 1


def engineer():
    """A list of common equations (Hermit, Nov 28 2026: "instead of a bridge, it's a list of common equations"), in
    raised bronze letters on the steel like a reference card, two columns of three; rulers on the rim and a screw in each
    corner (below)"""
    b = make_plate("engineer")
    cols = (["E=MC^", "F=MA", "V=IR"], ["W=FD", "A=pR^", "P=IV"])                       # (PV=NRT was too long to sit beside E=MC2)
    xs = (8, 33)                                                                                       # (Hermit: the left column out to 8 for optical balance; the E's corner sits in the cut corner's shadow)
    for col, x0 in zip(cols, xs):
        for k, t in enumerate(col):
            b.relief(eq_mask(t, x0, 9 + k * 6), height=0.6, bevel=0.6, on=FIELD_H + 0.1, mat="bronze", flat=True, polish=1.0)
    b.ribbon("ENGINEER", tails=False)                                                              # (no tails: the bits come out of the lower corners)
    # (Hermit, Nov 28 2026: "each corner is a different bit, Phillips, hex, star, flathead ... different measurements on
    # each edge") rulers cut along the rim, a different scale on each edge, and a screw in each corner, each with a
    # different drive, holding the plate on (drawn last: the ribbon's tails tuck under the lower two)
    for i, x in enumerate(range(12, 45, 2)):                                                          # top: inches in sixteenths
        L = 2 if i % 4 == 0 else 1
        b.cut(pix(*[(x, y) for y in range(2, 2 + L)]), 0.5)
    for i, x in enumerate(range(12, 45, 2)):                                                          # bottom: centimetres
        L = 2 if i % 5 == 0 else 1
        b.cut(pix(*[(x, y) for y in range(37 - L, 37)]), 0.5)
    for i, y in enumerate(range(12, 27, 3)):                                                          # left: quarter inches
        L = 2 if i % 2 == 0 else 1
        b.cut(pix(*[(x, y) for x in range(2, 2 + L)]), 0.5)
    for i, y in enumerate(range(12, 27, 2)):                                                          # right: millimetres
        L = 2 if i % 4 == 0 else 1
        b.cut(pix(*[(x, y) for x in range(55 - L, 55)]), 0.5)
    # (Hermit, Nov 28 2026: "You wouldn't be able to see the bit heads because it would be in profile coming out the
    # corners. So you could hold the belt at edge. Get more leverage that way.") a driver bit comes out of each cut
    # corner, seen side on: Phillips (tapered to a point), flathead (a squared blade), hex (straight, its detent
    # groove near the end), star (a toothed end); each seated in a collar at the corner
    def bit(base, tip, kind):
        bx, by = base; tx, ty = tip
        L = math.hypot(tx - bx, ty - by); ux, uy = (tx - bx) / L, (ty - by) / L
        at = lambda t: (bx + ux * t, by + uy * t)
        b.relief(tube([at(0), at(1.6)], [3.6, 3.6]), height=1.6, bevel=1.0, on="current", mat="steel", polish=1.0)   # the collar
        if kind == "phillips":
            b.relief(tube([at(1.6), at(L - 2.4), at(L)], [2.4, 2.4, 0.6]), height=1.3, bevel=0.9, on="current", mat="silver", polish=1.0)
        elif kind == "flat":
            b.relief(tube([at(1.6), at(L - 1.6)], [2.4, 2.4]), height=1.3, bevel=0.9, on="current", mat="silver", polish=1.0)
            vx, vy = -uy, ux
            e0, e1 = at(L - 1.6), at(L)
            b.relief(M().poly([(e0[0] + vx * 1.2, e0[1] + vy * 1.2), (e1[0] + vx * 1.6, e1[1] + vy * 1.6),
                               (e1[0] - vx * 1.6, e1[1] - vy * 1.6), (e0[0] - vx * 1.2, e0[1] - vy * 1.2)]), height=1.2, bevel=0.6, on="current", mat="silver", polish=1.0)
        else:
            b.relief(tube([at(1.6), at(L)], [2.4, 2.4]), height=1.3, bevel=0.9, on="current", mat="silver", polish=1.0)
            if kind == "hex":
                b.cut(tube([at(L - 2.2), at(L - 1.7)], [2.6, 2.6]).get(), 0.35)                       # the detent groove
            else:
                for t in (L - 0.6, L - 1.8): b.cut(pix((int(at(t)[0]), int(at(t)[1]))), 0.35)        # the star's teeth
    bit((6.6, 6.6), (1.2, 1.2), "phillips")                                                          # from the middle of each cut corner, out
    bit((49.4, 6.6), (54.8, 1.2), "hex")
    bit((6.6, 31.4), (1.2, 36.8), "star")
    bit((49.4, 31.4), (54.8, 36.8), "flat")
    return b

def metalworker():
    b = make_plate("metalworker")
    sh = FIELD_H + 0.3
    # (Hermit, Nov 28 2026: the faceplate "a little too Daft Punk robotic"; then two photos of the real thing) a classic
    # welding hood: a tall rounded oblong shell, a small rectangular lens a third of the way down in a thick raised
    # frame (dark green glass), a knob at the side where the headgear pivots
    hood = M(); hood.d.rounded_rectangle([(C - 9.5) * SS, 4.5 * SS, (C + 9.5) * SS - 1, 33 * SS - 1], radius=8.5 * SS, fill=255)
    b.relief(hood, height=2.0, bevel=5.0, on=sh, polish=0.85)                                         # (a soft, even dome)
    frame = M().rect(23, 10, 12, 6).get()
    b.cut(ndi.binary_dilation(frame) & ~frame, 0.5)                                                    # a groove round the frame
    b.relief(frame, height=1.0, bevel=0.8, on="current", polish=1.0)                                   # the lens frame, thick, about half the hood's width
    b.relief(M().rect(25, 12, 8, 2).get(), height=0.2, bevel=1, on=sh + 2.3, mat="green", flat=True, polish=1.0)   # the lens
    for y_ in range(12, 14):
        for x_ in range(25, 33): b.lock[(x_, y_)] = 2 if y_ > 12 else 3                                # dark welding glass
    b.lock[(25, 12)] = 7; b.lock[(26, 12)] = 6
    b.dome(C + 10.2, 15.5, 1.5, 1.7, height=2.0, on=sh, mat="black", polish=1.0)                       # the pivot knob
    sh = sh
    # the arc, a light blue gemstone (Hermit, Nov 28 2026): a four-point star cut stone, lit from the upper left, its
    # facets stepping down to the lower right, a cross of smaller points behind it
    gem = M().poly(star_pts(44.5, 21.5, 5.2, 1.3, n=4, rot=-90)).get()
    back = M().poly(star_pts(44.5, 21.5, 3.4, 0.9, n=4, rot=-45)).get()
    b.relief(back, height=1.0, pyramid=True, mat="frenchblue", polish=1.0)
    b.relief(gem, height=1.4, pyramid=True, mat="frenchblue", polish=1.0)
    for y_, x_ in zip(*np.nonzero(gem | back)):
        dx, dy = x_ + 0.5 - 44.5, y_ + 0.5 - 21.5
        b.lock[(int(x_), int(y_))] = 7 if (dx <= 0 and dy <= 0) else 6 if (dx <= 0 or dy <= 0) else 5
    b.lock[(44, 21)] = 7
    for (x, y) in ((39, 25), (48, 17), (49, 25), (40, 17)): b.relief(pix((x, y)), height=0.7, bevel=1, flat=True, polish=1.0)
    b.slide_x = -3                                                                                     # (Hermit, Nov 28 2026: the helmet and spark a bit left)
    b.ribbon("LOCAL 110")
    return b

def wrench(b, p_open, p_tail, on, hand=1, mat=None, k=1.0):
    ux, uy = p_open[0] - p_tail[0], p_open[1] - p_tail[1]; L = math.hypot(ux, uy); ux, uy = ux / L, uy / L
    a = math.radians(15 * hand); jx, jy = ux * math.cos(a) - uy * math.sin(a), ux * math.sin(a) + uy * math.cos(a)
    neck = (p_open[0] - ux * 3.2, p_open[1] - uy * 3.2)
    b.relief(tube([p_tail, neck], [2.6 * k, 2.8 * k]), height=1.2, bevel=1.0, on=on, mat=mat, polish=1.0)
    b.relief(M().line([p_tail, neck], 0.7).get(0.5), height=0.25, bevel=1, on="current", mat=mat, flat=True, polish=1.0)   # centre rib
    head = M().ellipse(p_open[0], p_open[1], 4.4 * k, 4.4 * k).get() | tube([neck, p_open], [3.0 * k, 5.0 * k]).get()
    mouth = M().poly(local(p_open, (jx, jy), [(-0.2, -1.55), (6.0, -1.9), (6.0, 1.9), (-0.2, 1.55)])).get() | M().ellipse(p_open[0] - jx * 0.2, p_open[1] - jy * 0.2, 1.55, 1.55).get()
    b.relief(head & ~mouth, height=1.7, bevel=1.1, on=on, mat=mat, polish=1.0)
    b.dome(p_tail[0], p_tail[1], 1.5 * k, 1.5 * k, height=1.2, on=on, mat=mat, polish=0.9)

PLATE_GLYPHS = {   # WRENCH for the plate, 10 rows, every stroke 2 px across or down (Hermit, Nov 28 2026: "the horizontal line
                   # weight ... the same as the vertical line weight")
    "W": ["##....##"] * 5 + ["##.##.##"] * 3 + ["########"] * 2,
    "R": ["#####.", "######", "##..##", "##..##", "######", "#####.", "##.##.", "##..##", "##..##", "##..##"],
    "E": ["#####", "#####", "##...", "##...", "####.", "####.", "##...", "##...", "#####", "#####"],
    "N": ["##..##", "###.##", "######", "######", "##.###", "##..##", "##..##", "##..##", "##..##", "##..##"],
    "C": [".#####", "######", "##....", "##....", "##....", "##....", "##....", "##....", "######", ".#####"],
    "H": ["##..##"] * 4 + ["######"] * 2 + ["##..##"] * 4,
}


def mechanics():
    """A Kentucky licence plate of 1993 (Hermit, Nov 28 2026: "lean into it. It should be a Kentucky license plate, and
    the license plate number should be something that spells something related to mechanic. Wrench?"), laid out as the
    1988-1998 plate: white enamel in a silver rim, the vanity number WRENCH embossed in blue, a slotted bolt in each
    corner"""
    b = make_plate("mechanics")
    # (Hermit, Nov 28 2026, from a chart of Kentucky plates: the 1988-1998 plate, the one of 1993) KENTUCKY across the
    # top; under it a thin blue band, a spire of Churchill Downs at each end, the county a flicker of white in it; the
    # number; Bluegrass State a short broken stroke along the foot (Hermit: "Bluegrass and Knox do not need to be
    # legible": the small print of a plate)
    glyphs = PLATE_GLYPHS
    b.relief(small_text("KENTUCKY", int(round(C - small_w("KENTUCKY") / 2.0)) + 1, 6), height=0.5, bevel=0.6, on=FIELD_H + 0.1, mat="blue", flat=True, polish=1.0)
    band = M().rect(8, 12, 41, 3).get()
    b.relief(band, height=0.4, bevel=0.5, on=FIELD_H + 0.1, mat="blue", flat=True, polish=1.0)
    for sx in (10.5, 46.5):                                                                              # the twin spires
        b.relief(M().poly([(sx - 1.6, 12), (sx + 1.6, 12), (sx, 7.5)]), height=0.4, bevel=0.5, on=FIELD_H + 0.1, mat="blue", flat=True, polish=1.0)
    county = np.zeros((H, W), bool)
    for x in (24, 25, 27, 29, 30, 32, 33): county[13, x] = True                                           # KNOX, a flicker of white
    b.paint(county, "white")
    for y_, x_ in zip(*np.nonzero(band)): b.lock[(int(x_), int(y_))] = 7 if county[y_, x_] else 4
    small = np.zeros((H, W), bool)                                                                       # BLUEGRASS STATE, small print
    for x in list(range(15, 26)) + list(range(28, 32)) + list(range(34, 43)): small[31, x] = True        # (low, by the foot)
    for x in (15, 18, 22, 25, 28, 31, 34, 37, 40): small[30, x] = True
    b.relief(small, height=0.4, bevel=0.5, on=FIELD_H + 0.1, mat="blue", flat=True, polish=1.0)
    num = "WRENCH"
    nw = sum(len(glyphs[c][0]) + 1 for c in num) - 1
    x = int(round(C - nw / 2.0)) - 1; m = np.zeros((H, W), bool)                                       # (Hermit: 2 px left of where it first sat)
    for c in num:                                                                                        # (Hermit: taller) 10 rows
        m |= rows_mask(glyphs[c], x, 17); x += len(glyphs[c][0]) + 1
    b.relief(m, height=1.2, bevel=0.8, on=FIELD_H + 0.2, mat="blue", polish=1.0)                        # the number, embossed
    # (Hermit, Nov 28 2026: "it's still a belt buckle ... a nice belt buckle ... brass, pewter, silver, not white") the
    # plate is the buckle's own metal; only the lettering and the band are enamel. Its face light ("much lighter metal"),
    # a faint brushed grain across it
    bare = b.field & ~b.raised
    for y_, x_ in zip(*np.nonzero(bare)): b.lock[(int(x_), int(y_))] = 5 if y_ % 3 == 0 else 6
    for (x0, y0) in ((6.5, 6.5), (50.5, 6.5), (6.5, 32.5), (50.5, 32.5)):                                # a bolt in each corner
        head = M().ellipse(x0, y0, 2.6, 2.6).get()
        b.relief(head, height=1.0, bevel=1.0, on="current", mat="silver", polish=1.0)
        for y_, x_ in zip(*np.nonzero(head)): b.lock[(int(x_), int(y_))] = 6 if (x_ + 0.5 < x0 and y_ + 0.5 < y0) else 5 if (x_ + 0.5 < x0 or y_ + 0.5 < y0) else 4
        for dx in (-1, 0, 1): b.lock[(int(x0) + dx, int(y0))] = 1                                       # the slot
    return b


def smither():
    b = make_plate("smither")
    av = FIELD_H + 0.3
    # (Hermit, Nov 28 2026: "The anvil is too wide ... the proportions are off") narrower, the horn shorter, the waist
    # and the foot in step with it
    body = M().poly([(12, 14.5), (18, 13), (41, 13), (41, 18), (36, 19), (33.5, 21), (24.5, 21), (22, 19), (18, 17.5)])
    b.relief(body, height=2.1, bevel=1.6, on=av, polish=0.9)
    b.relief(M().rect(18, 13, 23, 1), height=0.3, bevel=1, on="current", flat=True, polish=1.0)       # the face, polished
    foot = M().poly([(24, 21), (34, 21), (37.5, 26), (20.5, 26)])
    b.relief(foot, height=1.7, bevel=1.3, on=av)
    yy = np.mgrid[0:H, 0:W][0]
    b.paint(foot.get() & (yy >= 21) & (yy <= 22), "brass")                                             # (Hermit, Nov 28 2026) the waist's ring in the ribbon's brass
    b.cut(M().rect(37, 14, 1, 2), 0.4)                                                                 # hardy hole
    # hammer above, mid-swing: head and handle
    hm = FIELD_H + 0.3
    b.relief(tube([(44.5, 4.0), (34, 10.5)], [2.4, 2.4]), height=1.2, bevel=1.0, on=hm)
    head = M().poly(local((34, 10), (10.5, -6.5), [(-2.2, -4.8), (2.2, -4.8), (2.5, 4.8), (-2.5, 4.8)]))
    b.relief(head, height=1.8, bevel=1.1, on=hm, polish=1.0)
    for (x, y) in ((26, 9), (24, 11), (27, 6), (22, 8)):                                               # sparks off the face: very
        b.relief(pix((x, y)), height=0.6, bevel=1, flat=True, mat="amber", polish=1.0)                 #  small amber gems (Hermit)
        b.lock[(x, y)] = 7 if (x, y) == (27, 6) else 6
    # (Hermit, Nov 28 2026: "two lines below the hammerhead striking the anvil ... also need gems encrusted") the two
    # bright strokes where the head meets the anvil, set with amber like the sparks
    strike = [(35, 14), (36, 14), (34, 15), (35, 15), (38, 13), (38, 14), (38, 15), (37, 16)]
    b.paint(pix(*strike) & b.solid, "amber")
    for (x, y) in strike: b.lock[(x, y)] = 6
    b.lock[(38, 13)] = 7; b.lock[(36, 14)] = 7
    b.ribbon("FORGE")
    return b


def tailor(k=1.05):
    """(Hermit, Nov 28 2026: "The base of the sewing machine should be the tailor's ribbon ... give the body of the
    sewing machine more space") no wooden base: the machine's bed sits on the TAILOR ribbon, and the machine is drawn
    larger (k) in the room the base took, centred on the plate"""
    b = make_plate("tailor")
    mb = FIELD_H + 0.2
    ox, oy = C, 26.0
    def P(pts): return [(C + (x - 31.4) * k * 0.92, 29.6 + (y - 23.0) * k) for x, y in pts]     # the bed's foot (y 23) on the ribbon's top; 8% narrower (Hermit)
    def R(x, y, w, h): return M().poly(P([(x, y), (x + w, y), (x + w, y + h), (x, y + h)]))
    def E(cx, cy, rx, ry): (px, py), = P([(cx, cy)]); return M().ellipse(px, py, rx * k, ry * k)
    # the bed plate (the ribbon is its base)
    bed = R(9, 20, 39, 3).get()
    b.relief(bed, height=1.5, bevel=1.0, on=mb + 0.4, mat="black", polish=1.0)
    # the arm: a flared pillar at the right, the arm arching over (higher at the pillar), the head dropping at the left
    arm = M().poly(P([(35.0, 20), (45.0, 20), (44.0, 15), (44.0, 10.4), (42.4, 7.0), (38.4, 5.6), (30, 5.6), (22, 6.2),
                      (17.0, 6.8), (12.6, 7.4), (12.4, 16.8), (17.8, 16.8), (18.4, 11.6), (24, 10.2), (31, 10.0),
                      (35.6, 11.2), (37.6, 13.6), (37.2, 17.0)])).get()
    b.relief(arm, height=2.0, bevel=1.6, on=mb + 0.4, mat="black", polish=1.0)
    # gold decal lines along the arm, like a Singer's
    b.paint(M().line(P([(21, 8.4), (36, 8.2), (40, 9.6)]), 0.7).get(0.45) & arm, "goldplate")
    b.paint(M().line(P([(40.5, 14), (41.5, 15.2), (40.5, 16.4)]), 0.7).get(0.45) & arm, "goldplate")
    # needle bar and presser foot under the head
    b.relief(R(14, 17, 2, 3), height=1.0, bevel=1.0, on=mb + 0.6, mat="silver", polish=1.0)
    b.relief(R(12.6, 19.2, 4.4, 1.0).get(0.3), height=0.8, bevel=1, on=mb + 0.9, mat="silver", flat=True)
    # the handwheel at the right end, and the spool on its pin on top of the arm
    wheel = E(46.0, 12.5, 4.4, 4.8).get()
    b.relief(wheel, height=1.8, bevel=1.4, on=mb + 0.8, mat="silver", polish=1.0)
    (wx, wy), = P([(46.0, 12.5)])
    b.cut(M().ellipse(wx, wy, 2.6, 2.8).get() & ~M().ellipse(wx, wy, 1.6, 1.8).get(), 0.35)              # the rim's groove
    b.dome(wx, wy, 1.0, 1.0, height=0.6, on="current", mat="silver", polish=1.0)
    (sx, sy), = P([(31.5, 5.6)])
    b.relief(M().rect(round(sx) - 1, round(sy) - 2, 1, 2), height=1.0, bevel=1, on=mb + 0.6, mat="silver", flat=True)
    b.cylinder(round(sx) - 3, round(sy) - 3, 5, 2, height=1.2, on=mb + 1.4, mat="red", polish=0.7)              # the spool
    b.ribbon("TAILOR", y=29)                                                    # (1 px lower, with the machine)
    return b


def rancher():
    b = make_plate("rancher")
    sk = FIELD_H + 0.3
    # (Hermit, Nov 28 2026: "The turquoise stone in Rancher needs to be larger. So the bull skull will need to be
    # enlarged") the skull and horns 15 percent larger, grown up from the snout, so a larger stone sits in the brow
    k = 1.15
    T = lambda x, y: (C + (x - C) * k, 25.5 + (y - 25.5) * k)
    for sgn in (-1, 1):                                                                                # horns
        # (the horns keep their size and sweep: grown with the skull, their upturned tips ran into the rim)
        pts = [(C + sgn * 5, 12), (C + sgn * 10, 12.2), (C + sgn * 14, 11.6), (C + sgn * 16.6, 10.2), (C + sgn * 17.4, 7.8)]
        b.relief(tube(pts, [4.4, 3.4, 2.6, 1.9, 1.0]), height=1.9, bevel=1.4, on=sk, polish=1.0)
        for x in (C + sgn * 8.5, C + sgn * 12): b.cut(M().line([(x, 10.6), (x + sgn * 0.6, 13.4)], 0.6).get(0.45), 0.2)
    ex, ey = T(C, 14)
    skull = M().ellipse(ex, ey, 6.4 * k, 5.5 * k).poly([T(22.5, 14), T(34.5, 14), T(33, 20), T(31.5, 25.5), T(25.5, 25.5), T(24, 20)])
    b.relief(skull, height=2.2, bevel=2.2, on=sk + 0.4, polish=0.9)
    for sgn in (-1, 1):
        ox, oy = T(C + sgn * 3.5, 16.2)
        b.cut(M().ellipse(ox, oy, 1.6 * k, 1.8 * k), 0.7)
    b.cut(pix((27, 23), (30, 23)), 0.5)
    b.cut(M().line([T(C, 19.5), T(C, 21.5)], 0.8).get(0.5), 0.2)
    # a turquoise stone set in the steer's brow, in a silver bezel
    sx, sy = T(C, 13.2)
    stone = M().ellipse(sx, sy, 3.2, 2.4).get()
    b.relief(ndi.binary_dilation(stone) | stone, height=0.5, bevel=0.8, on="current", polish=1.0)
    b.dome(sx, sy, 3.2, 2.4, height=0.9, on="current", mat="turq")
    for y_, x_ in zip(*np.nonzero(stone)): b.lock[(int(x_), int(y_))] = 6 if (x_ + 0.5 < sx and y_ + 0.5 < sy) else 5 if (y_ + 0.5) < sy + 1 else 4
    b.lock[(int(sx - 1.5), int(sy - 1))] = 7
    # (Hermit, Nov 28 2026: "add some shadow around the turquoise stone so it looks set better") a dark ring round the
    # bezel, deepest on the lower right, away from the light
    bez = ndi.binary_dilation(stone)
    ring = ndi.binary_dilation(bez) & ~bez & b.solid
    for y_, x_ in zip(*np.nonzero(ring)):
        b.lock[(int(x_), int(y_))] = 1 if (x_ + 0.5 >= sx or y_ + 0.5 >= sy) else 2
    b.ribbon("RANCH")
    b.patina |= b.field & ~b.raised                                                                # (Hermit, Nov 28 2026) the field darkened, antiqued
    return b


SET = [
    ("farmer", farmer), ("policeofficer", police), ("burglar", burglar), ("unemployed", unemployed), ("fireofficer", fireoff),
    ("parkranger", parkranger), ("constructionworker", constructionworker), ("securityguard", securityguard),
    ("carpenter", carpenter), ("chef", chef), ("repairman", repairman), ("fisherman", fisherman), ("doctor", doctor),
    ("veteran", veteran), ("nurse", nurse), ("lumberjack", lumberjack), ("fitnessinstructor", fitnessinstructor),
    ("burgerflipper", burgerflipper), ("electrician", electrician), ("engineer", engineer), ("metalworker", metalworker),
    ("mechanics", mechanics), ("smither", smither), ("tailor", tailor), ("rancher", rancher),
]

if __name__ == "__main__":
    import argparse
    ap = argparse.ArgumentParser(description="Render the profession buckles (58x40 PNGs).")
    ap.add_argument("--to", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "out"), help="output folder")
    ap.add_argument("only", nargs="*", help="profession ids to render (default: all)")
    args = ap.parse_args()
    os.makedirs(args.to, exist_ok=True)
    for name, fn in SET:
        if args.only and name not in args.only: continue
        fn().render().save(os.path.join(args.to, f"buckle_{name}.png"))
    print("wrote", args.to)
