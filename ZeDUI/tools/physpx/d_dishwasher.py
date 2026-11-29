"""The dishwashers (director, Nov 15 2026: "start with the three faces"): the front panels ZeD-UI draws for the Dishes
mod's three machines, full card, at every width the machine plates come in (336, 392, 450, 562) and the narrow face
for a card under 336. Drawn from the game's own tiles (Tiles2x.pack, appliances_cooking_01):

  dw_valutech     72..75   brown under-counter dishwasher, the value model: almond enamel, a brown control strip
  dw_premium      76..79   metal under-counter dishwasher, the premium model: brushed steel, a black control strip
  dw_industrial   64..67   Wash-O-Matic industrial hood dishwasher on legs (the game's own name for it): a stainless
                           hood over an open rack, raised when stopped and down over the rack while it runs

Every face offers what the Dishes design gives a dishwasher (Dishes/DESIGN.md, "ZeD-GUI face"), nothing for show that a
player would try to press: START (starts a cycle, or stops one), the cycle keys FULL (wash then dry), WASH (wash only:
the dishes come out wet) and DRY (dry only), and the door or hood, which opens the contents. What they show: the run
lamp (green running, red no power), the phase lamps of a running cycle (WASH RINSE DRY: Code steps them by the clock),
FILL when there is no water, the water meter, the cycle gauge (cycleF), the lit cycle key. A home dishwasher's door is
solid, as the real ones and the game's tile are, so its load does not show; the industrial machine's rack does, with
the dishes in it, while the hood is up.

Live state (state() below): power, running, noPower, noWater, water 0..5, hasItems, modeFull / modeWash / modeDry,
phWash / phRinse / phDry, cycleF (the dials), cycleText (the Premium Technologies readout, h:mm); the industrial face's `hood` picture draws while it runs (hood down)."""
import math

import numpy as np

from physlib import *            # noqa: F401,F403
import d_laundry as L
import d_props as PR
import m_brands as MB
import wear as WR

add_ramp("dw_strip_brown", "#5a3a24", light=1.18)     # ValuTech's brown control strip (sampled from _73)
add_ramp("dw_ink_orange", "#e2a05a")                   # its orange legends
add_ramp("dw_steel", "#a3a8ad", light=1.04)            # brushed stainless
add_ramp("dw_steel_dk", "#8a8f94", light=1.06)          # the industrial chamber's back wall, in shadow
add_ramp("dw_kick", "#38383a")                         # the toe kick
add_ramp("dw_wire", "#a7adb3", light=1.1)
add_ramp("dw_almond", "#c9bea4", light=1.04)   # the almond enamel, a step down from the ovens' (no big bright fields)              # the rack's coated wire
add_ramp("dish_white", "#e9e6dc", light=1.05, dark=0.55)
add_ramp("dish_blue", "#3f5f93")                       # a plate's blue band
add_ramp("dish_green", "#5d7f5a")
add_ramp("dish_brown", "#8a5a34")
PRINTED.update({"dw_ink_orange"})

ASPECT_HOME = 0.60 / 0.86      # a 24 in. under-counter dishwasher's front: width over height
ASPECT_IND = 0.64              # the hood machine, frame to feet, the hood raised
LEGENDS = [("WASH", "phWash"), ("RINSE", "phRinse"), ("DRY", "phDry")]
FILL = ("FILL", "noWater")
MODES = (("FULL", "modeFull"), ("WASH", "modeWash"), ("DRY", "modeDry"))


def _geom(W, aspect):
    narrow = W < L.NARROW
    H = 214 if narrow else int(round(W * 0.78))
    return narrow, int(round(H * aspect)), H


# =================================================================================== shared controls
def start_button(p, cx, cy, zp, ink="paint_w", cap="lb_white"):
    """START: a round push button on its chrome ring (it starts a cycle, or stops one), the run lamp beside it"""
    d = p.d
    d.torus(cx, cy, 5.5, 7.5, 1.2, "chrome", polish=1.0, on=zp)
    d.dome(cx, cy, 5.5, 5.5, 1.8, cap, polish=0.8, on=zp)
    tri = Mask(d.W, d.H).poly([(cx - 1.5, cy - 3), (cx - 1.5, cy + 3), (cx + 3, cy)]).get(0.45)
    d.paint(tri, "paint_k", flatlight=True)
    p.hit("start", cx - 8, cy - 8, 16, 16, needs="powered")
    lx = cx - 13
    d.dome(lx, cy, 2.2, 2.2, 1.0, "jewel_off", polish=0.9, on=zp)
    p.lamp(disc(d, lx, cy, 2.0), "running", "#5dff7a")
    p.lamp(disc(d, lx, cy, 2.0), "noPower", "#ff3a2e")
    p.label("START", cx, cy + 10, ink, align="c", auto_ink=False)


def mode_keys(p, x, y, kw, kh, zp, mat="lb_white", lab_mat="paint_k"):
    """the cycle keys FULL / WASH / DRY, each with its lamp over its right corner: the lit one is the cycle set"""
    d = p.d
    for i, (t, src) in enumerate(MODES):
        kx = x + i * (kw + 3)
        PR.radio_key(p, f"mode_{t.lower()}", kx, y, kw, kh, t, mat=mat, lab_mat=lab_mat, z=1.4)
        lx = kx + kw - 4
        d.dome(lx, y - 3, 1.6, 1.6, 0.8, "jewel_off", polish=0.9, on=zp)
        p.lamp(disc(d, lx, y - 3, 1.5), src, "#7dff9a")
    for h in p.hits:
        if h["id"].startswith("mode_"): h["needs"] = "powered"
    return 3 * kw + 6


def status_rows(p, Wf, x, y, zp, ink):
    """the phase lamps with FILL, the water meter beside them or, where the face is too narrow, under them"""
    pw = L.phase_w(LEGENDS, FILL)
    L.phase_window(p, x, y, LEGENDS, zp, extra=FILL)
    if x + pw + 8 + L.METER_W <= Wf - 12:
        L.water_meter(p, x + pw + 8, y + 2, zp, ink=ink)
        return 13
    L.water_meter(p, x, y + 16, zp, ink=ink)
    return 29


def kick(p, W, H, case):
    """the toe kick: a dark recessed strip, its vent slots"""
    d = p.d
    k = Mask(W, H).rect(0, H - 14, W, 14).get()
    d.flat(k, Z_FACE - 2.0, "dw_kick", polish=0.3)
    for x in range(12, W - 12, 6):
        d.well(Mask(W, H).rect(x, H - 10, 3, 5).get(), 0.8, "blackp", bevel=0.4)
    return H - 14


TEAL, TEAL_GHOST = "#52f2d6", "#0a201d"         # the Premium Technologies microwave's display, the same make


def cycle_display(p, right, y, zp, ink):
    """the Premium Technologies cycle readout (director, Nov 15 2026: a digital display, not a dial): a teal display
    under glass, the time the cycle has left (h:mm; stopped, the length of the cycle set), CYCLE under it. Code feeds
    cycleText; the figures are dark without power"""
    d = p.d
    n, cw, ch, pitch = 4, 5, 9, 7
    w, h = n * pitch + 5, ch + 6
    x = right - w
    window_glass(p, x, y, w, h, face="vfd", bezel="blackp", depth=1.2, on=zp, r=1, bezel_t=1, lens=True)
    p.part("digits", src="cycleText", x=x + 3, y=y + 3, cw=cw, ch=ch, pitch=pitch, st=1, n=n, color=TEAL, ghost=TEAL_GHOST,
           align="r")
    p.ink_rect(x + 3, y + 3, n * pitch, ch, "cycle figures")
    p.label("CYCLE", x + w // 2, y + h + 3, ink, align="c", auto_ink=False)


# =================================================================================== the home dishwashers
def home(W, kind, worn_):
    narrow, Wf, H = _geom(W, ASPECT_HOME)
    prem = kind == "premium"
    p = Plate(("dw_premium" if prem else "dw_valutech") + ("_n" if narrow else ""), Wf, H, seed=611 if prem else 601,
              title="Premium Technologies dishwasher" if prem else "ValuTech dishwasher")
    d = p.d
    case = "dw_steel" if prem else "dw_almond"
    strip_mat = "panel_black" if prem else "dw_strip_brown"
    ink = "paint_w" if prem else "dw_ink_orange"
    # the case: the tub's front frame round the door
    case_m = Mask(Wf, H).rrect(0, 0, Wf, H, 3).get()
    d.slab(case_m, Z_FACE, case, bevel=2.0, polish=0.6)
    if prem: d.grain_brushed(case_m, 0.02, seed=613)
    else: d.grain_pebble(case_m, 0.012, seed=603)
    kick_y = kick(p, Wf, H, case)
    # the control strip across the top of the door
    sx, sy, sw = 6, 6, Wf - 12
    pw = L.phase_w(LEGENDS, FILL)
    one_row_status = 14 + pw + 8 + L.METER_W <= Wf - 12
    sh = 30 + 20 + (16 if one_row_status else 32)
    strip = Mask(Wf, H).rrect(sx, sy, sw, sh, 3).get()
    d.slab(strip, 1.0, strip_mat, bevel=1.0, polish=0.65 if prem else 0.45, on=Z_FACE)
    if not prem: d.grain_wood(strip, scale=0.8, seed=605)              # the 1980s woodgrain print, faint
    zp = Z_FACE + 1.0
    # row 1: the brand at the left, the cycle gauge and START at the right
    bx = sx + sw - 18
    start_button(p, bx, sy + 12, zp, ink=ink, cap="lb_white")
    if prem:
        cycle_display(p, bx - 19, sy + 4, zp, ink)
        dw_ = 54                                      # the badge: a silver label, black letters (director, Nov 15)
        d.slab(Mask(Wf, H).rrect(sx + 8, sy + 5, dw_, 20, 2).get(), 0.8, "alu", bevel=0.8, polish=0.9, on=zp)
        p.label("PREMIUM", sx + 8 + dw_ // 2, sy + 9, "paint_k", align="c", auto_ink=False)
        p.label("TECHNOLOGIES", sx + 8 + dw_ // 2, sy + 16, "paint_k", align="c", auto_ink=False)
    else:
        L.cycle_gauge(p, bx - 34, sy + 11, 8, zp, ink=ink, label=True)
        MB.valutech_logo(p, sx + 8 + 36, sy + 8)
        p.label("DISHWASHER", sx + 8, sy + 19, ink, auto_ink=False)
    # row 2: the cycle keys
    avail = sw - 16
    kw = int(min(34, (avail - 6) / 3))
    mode_keys(p, sx + 8, sy + 36, kw, 12, zp, mat="lb_white" if not prem else "blackp",
              lab_mat="paint_k" if not prem else "paint_w")
    # row 3: the phase lamps, FILL and the water meter
    status_rows(p, Wf, sx + 8, sy + 54, zp, ink)
    # the door: a recessed pull under the strip, the door's panel, its foot rail
    dy0 = sy + sh + 4
    pull = Mask(Wf, H).rrect(sx + 10, dy0, sw - 20, 6, 2).get()
    d.well(pull, 1.6, "blackp" if prem else "dw_strip_brown", bevel=0.8)
    door_top, door_bot = dy0 + 10, kick_y - 6
    door = Mask(Wf, H).rrect(sx + 2, door_top, sw - 4, door_bot - door_top, 2).get()
    if prem:
        d.slab(door, 0.6, "dw_steel", bevel=0.8, polish=0.8, on=Z_FACE)
        d.grain_brushed(door, 0.022, seed=617)
        d.seam(Mask(Wf, H).rect(sx + 2, door_bot - 10, sw - 4, 1).get(), 0.4)
    else:
        d.slab(door, 0.6, "dw_almond", bevel=0.8, polish=0.6, on=Z_FACE)
        d.seam(Mask(Wf, H).rect(sx + 6, door_bot - 12, sw - 12, 1).get(), 0.45)   # the lower panel's line (the tile's)
    if not narrow:
        p.label("ENERGY SAVER" if not prem else "QUIET WASH", sx + 10, door_bot - 8, "paint_k" if not prem else "dw_steel_dk",
                auto_ink=False)
    p.hit("door", sx + 2, dy0, sw - 4, door_bot - dy0)
    if worn_:
        WR.grime(d, d.solid & ~strip, amount=0.08, seed=p.d.H + 7)
        WR.scuffs(d, door, 0.0006, seed=621, amount=-0.04)
    return p


def valutech(W=392, worn_=True):
    """ValuTech dishwasher (appliances_cooking_01_72..75), the value model: almond enamel, the brown strip"""
    return home(W, "valutech", worn_)


def premium(W=392, worn_=True):
    """Premium Technologies dishwasher (appliances_cooking_01_76..79), the premium model: brushed steel, black strip"""
    return home(W, "premium", worn_)


# =================================================================================== the industrial hood machine
def _dishes(p, x0, x1, base_y, s, seed):
    """the load standing in the rack, seen from the front: plates on edge in a row, the back ones peeking over the
    front ones, two bowls, a mug upside down, the cutlery basket with spoons and forks standing in it"""
    d = p.d
    rng = np.random.default_rng(seed)
    w = x1 - x0
    pr = max(7.0, 15.0 * s)
    for row, (dz, dy, mat) in enumerate(((0.0, -pr * 0.55, "dish_white"), (0.8, -pr * 0.15, "dish_white"))):
        n = max(3, int(w * 0.62 / (pr * 1.05)))
        for i in range(n):
            cx = x0 + pr + 2 + i * pr * 1.05 + (row * pr * 0.5)
            if cx + pr > x0 + w * 0.68: break
            cy = base_y + dy
            d.dome(cx, cy, pr, pr, 1.4 + dz, mat, polish=0.85, on=Z_FACE - 6 + dz)
            band = ring(d, cx, cy, pr - 2.6 * max(1, s), pr - 1.2 * max(1, s)) & disc(d, cx, cy, pr) & (d.YY + 0.5 < cy + pr)
            d.paint(band, "dish_blue")
            d.seam(ring(d, cx, cy, pr * 0.55, pr * 0.55 + 1), 0.25)
    # the cutlery basket at the right, spoons and forks standing in it
    bxl, bw, bh = int(x0 + w * 0.72), int(w * 0.24), int(pr * 1.4)
    for k in range(6):
        hx_ = bxl + 3 + k * (bw - 6) / 5
        top = base_y - bh - rng.uniform(4, 10) * s
        d.slab(Mask(d.W, d.H).rect(int(hx_), int(top), 2, int(base_y - top)).get(), 1.2, "steel", bevel=0.4, polish=1.0,
               on=Z_FACE - 6)
        if k % 2 == 0: d.dome(hx_ + 1, top, 2.2 * max(1, s), 3.0 * max(1, s), 1.0, "steel", polish=1.0, on=Z_FACE - 5)
        else:
            for t in range(3):
                d.paint(rbox(d, int(hx_ - 1 + t * 1.5), int(top - 4 * max(1, s)), 1, int(4 * max(1, s))), "steel")
    bm = Mask(d.W, d.H).rrect(bxl, int(base_y - bh), bw, bh, 2).get()
    d.slab(bm, 1.4, "dw_wire", bevel=0.6, polish=0.7, on=Z_FACE - 5)
    for gx in range(bxl + 2, bxl + bw - 1, 3):
        d.well(Mask(d.W, d.H).rect(gx, int(base_y - bh + 2), 1, bh - 4).get(), 0.6, "blackp", bevel=0.2)


def industrial(W=392, worn_=True, dishes=False, hood="none"):
    """Wash-O-Matic industrial hood dishwasher (appliances_cooking_01_64..67), as the game's tile has it (director,
    Nov 15): the hood rides a track at each side exactly as tall as the hood, so raised it sits on top of the track
    over the open rack, and closed it covers the track with nothing above it. Its handle is a bar on two arms from
    pivots low on the hood's sides: up near the hood's top while it is raised, swung out and down to waist height while
    it is closed, where it is lifted from. hood: "none" (the base picture: the face's other layers go over it), "up"
    (stopped) or "down" (running); the cabinet under it with the controls, the legs"""
    narrow, Wf, H = _geom(W, ASPECT_IND)
    p = Plate("dw_industrial" + ("_n" if narrow else ""), Wf, H, seed=631, title="Wash-O-Matic industrial dishwasher")
    d = p.d
    s = Wf / 190.0
    leg_h = max(8, int(H * 0.05))
    cab_bot = H - leg_h
    pw = L.phase_w(LEGENDS, FILL)
    LIP = 7                                            # the room under the closed hood where its handle hangs
    ctrl_h = LIP + 56 + (13 if 10 + pw + 8 + L.METER_W <= Wf - 12 else 29) + 6     # handle room, badge, keys, status
    cab_top = min(int(H * 0.62), cab_bot - ctrl_h)
    col_w = max(6, int(Wf * 0.05))
    # the legs and their feet
    for lx in (6, Wf - 6 - col_w):
        d.slab(Mask(Wf, H).rect(lx + 1, cab_bot - 2, col_w - 2, leg_h).get(), 2.0, "steel", bevel=0.8, polish=0.9)
        d.slab(Mask(Wf, H).rrect(lx - 1, H - 4, col_w + 2, 4, 1).get(), 2.2, "blackp", bevel=0.6, polish=0.4)
    # the hood's height: the raised hood and the track under it share the room over the rack
    rack_y = cab_top - 4
    top = 4
    hood_h = (rack_y - top) // 2
    tr_top = rack_y - hood_h                            # the track's top: the raised hood's foot
    # the two tracks the hood rides on, as tall as the hood, from the cabinet up
    for cx_ in (4, Wf - 4 - col_w):
        m = Mask(Wf, H).rect(cx_, tr_top, col_w, rack_y - tr_top + 4).get()
        d.slab(m, 3.0, "dw_steel", bevel=1.0, polish=0.85)
        d.grain_brushed(m, 0.02, seed=633)
    # the chamber between the tracks: the back wall, the rinse pipes, the wash arm, the rack
    ch_x0, ch_x1 = 4 + col_w, Wf - 4 - col_w
    back = Mask(Wf, H).rect(ch_x0, tr_top, ch_x1 - ch_x0, rack_y - tr_top).get()
    d.flat(back, Z_FACE - 8, "dw_steel_dk", polish=0.5)
    d.grain_brushed(back, 0.015, seed=635)
    d.dark[back] = 0.10 + 0.14 * np.clip((d.YY[back] - tr_top) / max(1, rack_y - tr_top), 0, 1)   # deeper toward the rack
    for px_ in (ch_x0 + 8, ch_x1 - 10):
        d.slab(Mask(Wf, H).rect(px_, tr_top + 2, 3, rack_y - tr_top - 4).get(), 1.4, "steel", bevel=0.5, polish=1.0, on=Z_FACE - 8)
    arm_y = rack_y + 1
    d.slab(Mask(Wf, H).rrect(ch_x0 + 6, arm_y, ch_x1 - ch_x0 - 12, 3, 1).get(), 1.0, "steel", bevel=0.4, polish=1.0,
           on=Z_FACE - 7)
    if dishes:
        _dishes(p, ch_x0 + 4, ch_x1 - 4, rack_y - 4, s, 641)
    rack = Mask(Wf, H).rect(ch_x0 + 2, rack_y - 6, ch_x1 - ch_x0 - 4, 5).get()
    d.slab(rack, 1.2, "dw_wire", bevel=0.4, polish=0.8, on=Z_FACE - 4)
    for gx in range(ch_x0 + 4, ch_x1 - 3, max(3, int(4 * s))):
        d.well(Mask(Wf, H).rect(gx, rack_y - 5, 1, 3).get(), 0.5, "blackp", bevel=0.2)
    p.hit("door", ch_x0, tr_top, ch_x1 - ch_x0, rack_y - tr_top)       # the chamber, with the hood up or down
    hood_m, handle = None, None
    if hood in ("up", "down"):
        # the hood: a stainless box on the track (raised: on top of it; closed: over it, down to the cabinet)
        hy = top if hood == "up" else tr_top
        hood_m = Mask(Wf, H).rrect(2, hy, Wf - 4, hood_h + (4 if hood == "down" else 0), 3).get()
        d.slab(hood_m, Z_FACE + 1.0, "dw_steel", bevel=1.6, polish=0.8)
        d.dark[hood_m] = 0                                 # (the back wall's shadow stays behind it)
        d.grain_brushed(hood_m, 0.02, seed=637)
        hb = hy + hood_h + (4 if hood == "down" else 0)    # the hood's foot
        d.seam(Mask(Wf, H).rect(4, hb - 6, Wf - 8, 1).get(), 0.45)
        handle = (hy, hb)
    def _handle():
        # the handle: pivots low on the hood's sides, two arms, the bar across the front (drawn after the cabinet,
        # which the closed hood's bar hangs in front of)
        piv_y = hb - max(8, int(hood_h * 0.22))
        if hood == "up":
            bar_y = hy + max(6, int(hood_h * 0.28))        # up near the hood's top
            ends = (1, Wf - 2)
        else:
            bar_y = cab_top + 5                           # swung out and down: waist height, clear of the hood
            ends = (0, Wf - 1)                            # (out toward the viewer, a touch wider)
        for px_, ex in ((3, ends[0]), (Wf - 4, ends[1])):
            arm = line_mask(d, px_, piv_y, ex, bar_y, 2.2)
            d.slab(arm, 1.6, "chrome", bevel=0.6, polish=1.0, on=Z_FACE + 2.0)
        bt = 5 if hood == "down" else 4                   # nearer the viewer swung out: a little heavier
        if hood == "down":                                # its shadow on the cabinet under the bar
            d.seam(Mask(Wf, H).rect(ends[0] + 3, bar_y + 3, ends[1] - ends[0] - 6, 2).get(), 0.45)
        d.cyl(ends[0], bar_y - 2, ends[1] - ends[0] + 1, bt, 2.4, "chrome", axis="h", polish=1.0, on=Z_FACE + 3.0)
        for ex in (3, Wf - 4):
            d.dome(ex, piv_y, 3.0, 3.0, 1.2, "blackp", polish=0.6, on=Z_FACE + 3.0)

    # the cabinet under the rack: the badge, the controls, the phase lamps in the dark slot the tile shows
    cab = Mask(Wf, H).rrect(2, cab_top, Wf - 4, cab_bot - cab_top, 2).get()
    d.slab(cab, Z_FACE, "dw_steel", bevel=1.4, polish=0.75)
    d.grain_brushed(cab, 0.02, seed=639)
    if handle:
        _handle()
    zp = Z_FACE
    ink = "paint_k"
    cx0 = 10
    badge_w = 62
    d.slab(Mask(Wf, H).rrect(cx0, cab_top + LIP + 6, badge_w, 18, 2).get(), 0.8, "blackp", bevel=0.8, polish=0.5, on=zp)
    p.label("WASH-O-MATIC", cx0 + badge_w // 2, cab_top + LIP + 9, "paint_w", align="c", auto_ink=False)
    p.label("INDUSTRIAL", cx0 + badge_w // 2, cab_top + LIP + 16, "lb_grey", align="c", auto_ink=False)
    bx = Wf - 22
    start_button(p, bx, cab_top + LIP + 14, zp, ink=ink, cap="lb_white")
    L.cycle_gauge(p, bx - 34, cab_top + LIP + 13, 8, zp, ink=ink, label=True)
    avail = Wf - 20
    kw = int(min(34, (avail - 6) / 3))
    mode_keys(p, cx0, cab_top + LIP + 38, kw, 12, zp, mat="blackp", lab_mat="paint_w")
    status_rows(p, Wf, cx0, cab_top + LIP + 56, zp, ink)
    if worn_:
        WR.grime(d, d.solid & ~back, amount=0.08, seed=643)
        WR.scuffs(d, cab | hood_m if hood_m is not None else cab, 0.0006, seed=645, amount=-0.04)
    return p


# =================================================================================== state, variants
def state(kind, running=False, powered=True, water=5, items=False, mode="full", phase=None, cycle=0.0, left=None):
    """the live state for the previews (and the names Code feeds): kind valutech / premium / industrial"""
    s = dict(power=powered, running=running and powered, noPower=not powered, hasItems=items, cycleF=cycle,
             water=water, noWater=powered and water <= 0)
    s.update(modeFull=powered and mode == "full", modeWash=powered and mode == "wash", modeDry=powered and mode == "dry")
    for ph_ in ("phWash", "phRinse", "phDry"): s[ph_] = bool(running and powered and phase == ph_)
    if kind == "industrial": s["hood"] = bool(running and powered)
    if kind == "premium":                             # the readout: the time left, or the cycle's length when stopped
        mins = left if left is not None else 70
        s["cycleText"] = "%d:%02d" % (mins // 60, mins % 60)
    return s


# the industrial machine's load shows on the rack (hasItems); its hood sits raised on its track while it is stopped and
# comes down over the rack while it runs (the base picture has no hood, so the raised one goes when the hood comes down
# and nothing shows above the closed hood): the hood pictures go after the dishes, so the closed one covers them
VARIANTS = {"valutech": [], "premium": [],
            "industrial": [("dishes", "hasItems", True, {"dishes": True}), ("hoodup", "hood", False, {"hood": "up"}),
                           ("hood", "hood", True, {"hood": "down"})]}
WIDE = {"valutech": valutech, "premium": premium, "industrial": industrial}
