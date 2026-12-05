"""DJ booth v2 (mockup): Lifestyle: Hobbies' DJ deck as real 1993 gear, from Hermit's reference photos (Dec 4 2026).

A coffin road case (as in v1) holding two Audiotronique AT-120 turntables, an Audiotronique disco mixer between them with the dual CD
player's controller under it, and on the case's front lip: the drum pads (the SPD-8 kind), the loop sampler (the MS-1
kind), the effects rhythm programmer (the RY10 kind) and a light controller. A record on each deck (Hermit, Dec 4
2026: "A record on both decks.", as the mod has; deck A's label an American flag, deck B's blue with cream print: Hermit, Dec 4 2026, "1 and 3"). Where the mod's controls went (the mod's words in brackets):
  the two records ............ Disc Scratch
  CD TRACK back / forward .... change the song (each player's track number counts on its LCD)
  sampler keys 1-4 ........... Loop Mode 1-4 (Requires Music 2 / 4 / 6 / 8), lamp lit when on
  sampler BANK A-D ........... the loop in the chosen mode (Drumbeats A-C, Dreamscape A-D, Electrobeats A-D, Lofi A-D)
  sampler STOP / CUSTOM / REC  Stop Loop, Custom Loop, Record Loop (Requires Music 5); MEMORY 1-3 lamps
  drum pads .................. Kick, Electric Kick, Safari Kick, Snare, Electric Snare, Snap, Clap, Open Hat
  rhythm programmer pads ..... Rewind, Woosh, Impact, Crowd, War, Synth, Airhorn, Sirens
  rhythm programmer keys ..... TEMPO down / up (speed 0-4 on its LCD), MISS lamp (a fail)
  LIGHTS rockers ............. Light Scheme 1-6, red lamps without a Disco Floor
usage: py make_dj_booth_v2.py [page | still]
"""
import base64
import io
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "tools", "physpx"))
from physlib import *            # noqa: F401,F403
from physlib import Plate, rbox, ring, disc, Z_FACE, cut_variant
MOCK = os.path.dirname(os.path.abspath(__file__))   # (physlib's star import brings its own HERE)
from engine import add_ramp, Mask, text_w
from widgets import knob, window, nameplate, rivet, seg_digit, line_mask

# the badge's lowercase (the shared 5x7 face is capitals only; these live in this mockup)
import engine as _eng
_eng.F57.update({
    "e": ["00000", "00000", "01110", "10001", "11111", "10000", "01110"],
    "k": ["10000", "10000", "10010", "10100", "11000", "10100", "10010"],
    "n": ["00000", "00000", "10110", "11001", "10001", "10001", "10001"],
    "i": ["1", "0", "1", "1", "1", "1", "1"],
    # q: the bowl to the baseline like the others, then its tail (the descender) three rows below it (Hermit, Dec 4
    # 2026: the q was "missing its drop")
    "q": ["00000", "00000", "01111", "10001", "10001", "10001", "01111", "00001", "00001", "00001"],
    "u": ["00000", "00000", "10001", "10001", "10001", "10011", "01101"],
    # d, o, t and r for Audiotronique (Hermit, Dec 4 2026: one maker on the turntables and the mixer)
    "d": ["00001", "00001", "01111", "10001", "10001", "10001", "01111"],
    "o": ["00000", "00000", "01110", "10001", "10001", "10001", "01110"],
    "t": ["01000", "01000", "11110", "01000", "01000", "01000", "00110"],
    "r": ["00000", "00000", "10110", "11001", "10000", "10000", "10000"],
})
import numpy as np
from PIL import Image

add_ramp("tolex", "#1a1a1c")
add_ramp("tt_body", "#9a9c9f", light=1.15)      # the turntables' silver plinth (the US SL-1200MK2's finish)
add_ramp("felt", "#151517")
add_ramp("vinyl", "#101012", light=1.4)
add_ramp("mat_rubber", "#232326", light=1.3)   # the rubber platter mat with its raised rings
add_ramp("label_a", "#b0392e")
add_ramp("label_b", "#2d4f93")
add_ramp("flag_red", "#b22234")
add_ramp("flag_white", "#e6e1d4")      # (toned down from pure white)
add_ramp("flag_navy", "#2e3266")
add_ramp("mixer", "#222225", light=1.3)
add_ramp("pad_rubber", "#6a6a6e", light=1.2)
add_ramp("rec_red", "#a3241c", light=1.2)
add_ramp("strobe_dot", "#c8c9cc", light=1.1)
add_ramp("label_ink", "#e8e2d2", light=1.0)
add_ramp("foam", "#141414")
add_ramp("navy", "#24316b")
add_ramp("pad_dark", "#2f3034", light=1.2)
add_ramp("ms_grey", "#2e2f32", light=1.25)
# the sampler in the gold RY9's colors (Hermit's photo, Dec 4 2026)
add_ramp("ms_gold", "#c9bb92", light=1.1)          # the champagne plastic
add_ramp("ms_tan", "#dcb56c", light=1.1)           # the beige-yellow keys
add_ramp("ms_blue", "#4f86c2", light=1.1)          # the one blue key
add_ramp("ms_red", "#e0402f", light=1.1)           # the round REC button
add_ramp("ms_pad", "#202022", light=1.3)           # the black rubber pads
add_ramp("ry_black", "#1f1f22", light=1.3)
add_ramp("mx_grey", "#3a3c40", light=1.25)
add_ramp("arm_grey", "#4c4f55", light=1.3)            # the tonearm: dark like the real one, light enough to read over the record
add_ramp("mx_plate", "#2b2c2f", light=1.25)
add_ramp("talk_green", "#8fd47a", light=1.15)

W, H = 776, 358                             # the coffin case: its aluminium edge, then 6 px to the gear
TTS = ((10, "A"), (530, "B"))                # the turntables' left edges
TT_W, TT_H = 236, 226                       # the turntable inside
MX, MX_Y, MX_W, MX_H = 254, 10, 268, 168        # the disco mixer, as wide as the CD controller under it
R2_Y, R2_H = 248, 104                       # the gear on the table in front
R2_X = (10, 202, 398, 616)                  # pads, sampler, rhythm programmer, lights
R2_W = (184, 188, 210, 150)                 # the four fill the row, edge to edge with the turntables
CD_W, CD_H = 268, 50                        # the dual CD player's controller (19 in., true to the turntables' scale)
CD_X, CD_Y = 254, 186
CH_NAMES = ("DRUMS", "DREAM", "ELECTRO", "LOFI")
CH_NEED = (2, 4, 6, 8)
CH_KEYS = ("ABC", "ABCD", "ABCD", "ABCD")
DRUMS = (("KICK", "Kick"), ("E KICK", "Electric Kick"), ("SAFARI", "Safari Kick"), ("SNARE", "Snare"),
         ("E SNARE", "Electric Snare"), ("SNAP", "Snap"), ("CLAP", "Clap"), ("OPEN HAT", "Open Hat"))
FX = (("REWIND", "Rewind"), ("WOOSH", "Woosh"), ("IMPACT", "Impact"), ("CROWD", "Crowd"),
      ("WAR", "War"), ("SYNTH", "Synth"), ("AIRHORN", "Airhorn"), ("SIRENS", "Sirens"))
LIGHTS = ("OFF", "DISCO", "JAZZ", "ELEC 1", "ELEC 2", "ELEC 3")
LAMP_ON, LAMP_RED, LAMP_AMB, LED_RED = "#7dff6a", "#ff3a2a", "#ffb43a", "#ff3424"

DEFAULT = dict(arm=(False, False), label_ang=(0.0, 0.0), speed=0, fail=False, mode_on=(False,) * 4, lcd="LOOP:-",
               meter=(0, 0), mem=0, rec=False, pad=None, light=None, floor=True, track=(1, 1),
               bare=())       # a record on both decks (Hermit, Dec 4 2026); ("B",) would leave deck B's mat bare


def turntable(p, x0, y0, side, st):
    d = p.d
    body = Mask(W, H).rrect(x0, y0, TT_W, TT_H, 4).get()
    d.slab(body, Z_FACE + 2.0, "tt_body", bevel=2.2, polish=0.5)
    d.grain_pebble(body, 0.03, seed=11 + x0)
    cx, cy = x0 + 94, y0 + 111
    # the platter: aluminium rim with its strobe dots, the rubber mat, the record (or the bare mat)
    d.slab(disc(d, cx, cy, 85), Z_FACE + 3.2, "alu", bevel=1.6, polish=0.9)
    ang = np.degrees(np.arctan2(d.YY + 0.5 - cy, d.XX + 0.5 - cx)) % 360
    rr = np.hypot(d.XX + 0.5 - cx, d.YY + 0.5 - cy)
    for r0, step, off in ((82.0, 3.4, 0.0), (79.2, 3.4, 1.7)):
        dots = (rr >= r0 - 0.9) & (rr <= r0 + 0.9) & (((ang + off) % step) < 1.3)
        d.paint(dots, "strobe_dot", flatlight=True)
    bare = side in st["bare"]
    if bare:
        # the rubber mat, no record on it: a plain outer band, then raised rings closing in toward the spindle
        d.slab(disc(d, cx, cy, 77), Z_FACE + 3.6, "mat_rubber", bevel=0.8, polish=0.15)
        for rr_ in (66, 60, 53, 47, 42, 37.5, 33.5, 30, 26.5, 23.5, 20.5, 17.5, 15, 12.5, 10, 8):
            ridge = (rr >= rr_ - 0.6) & (rr <= rr_ + 0.6)
            d.h[ridge] += 0.6
            d.tex[ridge] += 0.05
    else:
        d.slab(disc(d, cx, cy, 77), Z_FACE + 3.6, "mat_rubber", bevel=0.8, polish=0.15)   # the same mat, under the record
        rec = disc(d, cx, cy, 75)
        d.slab(rec, Z_FACE + 4.2, "vinyl", bevel=0.8, polish=1.0)
        grooves = rec & (rr > 24) & ((np.floor(rr) % 3) == 0)
        d.tex[grooves] += 0.07
        for rb in (38, 53, 66):                                   # the tracks' gaps
            d.tex[rec & (rr >= rb) & (rr < rb + 1.2)] -= 0.08
        lab = disc(d, cx, cy, 22)
        # the label's print turns with the record (the game draws it live): u across the label, v down it
        la = math.radians(st["label_ang"][0 if side == "A" else 1])
        ca, sa = math.cos(la), math.sin(la)
        dx, dy = d.XX + 0.5 - cx, d.YY + 0.5 - cy
        u, v = dx * ca + dy * sa, -dx * sa + dy * ca
        if side == "A":
            # deck A: an American flag (Hermit, Dec 4 2026, "1 and 3"): 13 stripes, red at top and bottom, the blue
            # field over the top seven, rows of white stars in it
            sh = 44.0 / 13
            d.paint(lab, "flag_white", polish=0.2, flatlight=True)
            d.paint(lab & (np.floor((v + 22) / sh) % 2 == 0), "flag_red", polish=0.2, flatlight=True)
            fw, fh = 44 * 0.46, sh * 7
            field = lab & (u < -22 + fw) & (v < -22 + fh)
            d.paint(field, "flag_navy", polish=0.2, flatlight=True)
            stars = np.zeros_like(field)
            for r_ in range(5):
                for c_ in range(5 if r_ % 2 else 6):
                    su = -22 + (c_ + 0.5 + (0.5 if r_ % 2 else 0)) * fw / 6
                    sv = -22 + (r_ + 0.6) * fh / 5.3
                    # one pixel each, the one under the star's turned centre (a round mask this small comes
                    # out as dashes)
                    sx = int(math.floor(cx + su * ca - sv * sa))
                    sy = int(math.floor(cy + su * sa + sv * ca))
                    stars |= (d.XX == sx) & (d.YY == sy)
            d.paint(field & stars, "flag_white", flatlight=True)
        else:
            # deck B: the blue label with cream print too small to read (Hermit, Dec 4 2026, "1 and 3"): a ring, the
            # record company's name in a bold bar, a line of print, rules either side of the hole, two lines under
            d.paint(lab, "label_b", polish=0.2, flatlight=True)
            ink = lab & (rr >= 19.0) & (rr < 19.9)
            ink |= (np.abs(u) <= 9) & (v >= -14) & (v < -11)
            ink |= (np.abs(v) < 0.55) & (np.abs(u) >= 5.5) & (np.abs(u) <= 18)
            for (v0, u0, u1, words) in ((-8.6, -12, 12, (4, 2, 5, 3, 3)), (6.0, -14, 14, (3, 5, 2, 4, 4, 2)),
                                        (9.6, -11, 11, (5, 3, 2, 4))):
                row = (v >= v0) & (v < v0 + 1.2)
                x = u0
                for w_ in words:                   # words of print, a gap after each
                    if x >= u1: break
                    ink |= row & (u >= x) & (u < min(x + w_, u1))
                    x += w_ + 1.2
            d.paint(lab & ink, "label_ink", flatlight=True)
    d.dome(cx, cy, 2.4, 2.4, Z_FACE + 6.0, "chrome", polish=1.0)
    # the tonearm (the Audio-Technica J arm, at true scale: 12 in. record = r 75): the round base plate with three
    # screws and the lift slot, the bearing yoke, the big counterweight with its dial behind the pivot, the
    # anti-skating dial and the cue lever on the right, the long straight tube with one bend near the end, the ribbed
    # collar, the black headshell with its holes and finger lift; on its rest or on the record
    px_, py_ = x0 + 198, y0 + 46                         # the base plate stands well clear of the platter
    playing = st["arm"][0 if side == "A" else 1] and not bare   # no record, no arm down
    TUBE = [(0, 0), (0, 70), (-1.5, 78), (-4.5, 85), (-8, 89.5), (-11, 92.5)]
    COL0, COL1 = (-11, 92.5), (-13.8, 96.5)               # the ribbed collar
    SHELL0, SHELL1 = (-13.8, 96.5), (-27, 116)            # the headshell, on the bend's line; the stylus near its tip

    def rot(pt, th):
        c, s_ = math.cos(th), math.sin(th)
        return (px_ + pt[0] * c - pt[1] * s_, py_ + pt[0] * s_ + pt[1] * c)

    def stylus_r(th):
        sx_, sy_ = rot(SHELL1, th)
        return math.hypot(sx_ - cx, sy_ - cy)

    th_rest = math.radians(-6.0)                          # hugging the right side, clear of the platter
    lo, hi = th_rest, math.radians(60.0)                  # swung over the record: the stylus in the outer grooves
    for _ in range(40):
        mid_ = (lo + hi) / 2
        if stylus_r(mid_) > 68: lo = mid_
        else: hi = mid_
    th = (lo + hi) / 2 if playing else th_rest
    zon = Z_FACE + 2.0
    # the base plate: black, a darker recess, three screws, the lift slot on the left
    d.slab(disc(d, px_, py_, 19), 2.0, "blackp", bevel=1.4, polish=0.6, on=zon)
    d.well(disc(d, px_, py_, 14), 0.6, "mx_grey", bevel=0.6)
    for a_ in (-46, 192, 71):
        sx_, sy_ = px_ + 16.5 * math.cos(math.radians(a_)), py_ + 16.5 * math.sin(math.radians(a_))
        d.dome(sx_, sy_, 1.6, 1.6, 0.8, "chrome", polish=1.0, on=zon + 2.0)
    prr = np.hypot(d.XX + 0.5 - px_, d.YY + 0.5 - py_)
    pang = np.degrees(np.arctan2(d.YY + 0.5 - py_, d.XX + 0.5 - px_)) % 360
    d.well((prr >= 10.5) & (prr <= 12.2) & (pang >= 125) & (pang <= 215), 0.8, "rubber", bevel=0.3)
    knob(d, px_ + 20, py_ + 3, 5, mat="blackp", on=zon, z=2.4, knurl=True, pointer=-90, cap=None)   # anti-skating
    d.slab(line_mask(d, px_ + 10, py_ + 9, px_ + 16, py_ + 22, 2.4), 2.6, "blackp", bevel=0.8, polish=0.7, on=zon)  # cue lever
    rest_pt = rot((0, 62), th_rest)                        # the arm rest, a post beside the tube at rest
    d.slab(Mask(W, H).rrect(int(rest_pt[0]) + 3, int(rest_pt[1]) - 3, 4, 7, 1).get(), 3.0, "blackp", bevel=1.0, polish=0.6, on=zon)
    d.slab(Mask(W, H).rrect(int(rest_pt[0]) - 4, int(rest_pt[1]) + 3, 11, 2, 1).get(), 2.4, "blackp", bevel=0.6, polish=0.6, on=zon)
    zarm = Z_FACE + 8.0
    # the bearing yoke across the pivot, then the counterweight on its stub with the dial ring
    y0_, y1_ = rot((-13, -9), th), rot((9, 6), th)
    d.slab(line_mask(d, *y0_, *y1_, 4.0), 2.4, "arm_grey", bevel=1.0, polish=0.8, on=zarm - 2.0)
    s0, s1 = rot((0, 0), th), rot((0, -18), th)
    d.slab(line_mask(d, *s0, *s1, 4.0), 2.2, "arm_grey", bevel=1.0, polish=0.9, on=zarm - 1.0)
    cw0, cw1 = rot((0, -19), th), rot((0, -32), th)
    d.slab(line_mask(d, *cw0, *cw1, 14.0), 3.4, "blackp", bevel=2.2, polish=0.9, on=zarm - 1.0)
    for k in range(-6, 7, 2):                              # the dial's ticks at the weight's front
        t0, t1 = rot((k, -19), th), rot((k, -21), th)
        d.paint(line_mask(d, *t0, *t1, 0.8), "chrome", flatlight=True)
    # the tube: straight, then one bend into the collar
    tube = Mask(W, H).line([rot(q, th) for q in TUBE], 4.0).get()
    d.slab(tube, 2.6, "arm_grey", bevel=1.4, polish=1.0, on=zarm)
    d.dome(*rot((0, 0), th), 2.0, 2.0, 1.2, "chrome", polish=1.0, on=zarm + 2.6)    # the pivot's cap
    ux, uy = COL1[0] - COL0[0], COL1[1] - COL0[1]; L = math.hypot(ux, uy); ux, uy = ux / L, uy / L
    nx, ny = -uy, ux
    d.slab(line_mask(d, *rot(COL0, th), *rot(COL1, th), 5.5), 3.0, "blackp", bevel=1.0, polish=0.8, on=zarm)
    for f in (0.3, 0.7):
        r0 = (COL0[0] + ux * L * f, COL0[1] + uy * L * f)
        d.paint(line_mask(d, *rot((r0[0] + nx * 2.6, r0[1] + ny * 2.6), th), *rot((r0[0] - nx * 2.6, r0[1] - ny * 2.6), th), 0.7), "mx_grey", flatlight=True)
    a0, a1 = SHELL0, SHELL1
    ux, uy = a1[0] - a0[0], a1[1] - a0[1]; L = math.hypot(ux, uy); ux, uy = ux / L, uy / L
    nx, ny = -uy, ux
    hw = 4.5                                               # the headshell: 9 x 24, as wide as a fingernail
    tip = 3.0
    shell = [rot((a0[0] + nx * hw, a0[1] + ny * hw), th), rot((a0[0] - nx * hw, a0[1] - ny * hw), th),
             rot((a1[0] - nx * hw + ux * tip, a1[1] - ny * hw + uy * tip), th), rot((a1[0] + nx * hw + ux * tip, a1[1] + ny * hw + uy * tip), th)]
    d.slab(Mask(W, H).poly(shell).get(), 2.2, "blackp", bevel=1.0, polish=0.8, on=zarm)
    for along in (5, 9, 13, 17):                           # the rows of holes
        for side_ in (-2.4, 2.4):
            hx, hy = a0[0] + ux * along + nx * side_, a0[1] + uy * along + ny * side_
            d.paint(disc(d, *rot((hx, hy), th), 0.6), "tt_body", flatlight=True)
    for side_ in (-2.6, 2.6):                              # the cartridge screws at the front
        hx, hy = a1[0] - ux * 1 + nx * side_, a1[1] - uy * 1 + ny * side_
        d.dome(*rot((hx, hy), th), 0.9, 0.9, 0.6, "chrome", polish=1.0, on=zarm + 2.2)
    f0 = rot((a1[0] - ux * 2 - nx * hw, a1[1] - uy * 2 - ny * hw), th)       # the finger lift, off the right front
    f1 = rot((a1[0] + ux * 1 - nx * (hw + 6), a1[1] + uy * 1 - ny * (hw + 6)), th)
    d.slab(line_mask(d, *f0, *f1, 2.0), 2.0, "blackp", bevel=0.6, polish=0.9, on=zarm)
    # the pitch slider, bottom right: +8 / 0 / -8
    slot = rbox(d, x0 + 217, y0 + 104, 3, 92)
    d.well(slot, 1.6, "rubber", bevel=0.6)
    for i in range(9):
        yy = y0 + 106 + i * 11
        d.paint(rbox(d, x0 + 223, int(yy), 3 if i % 4 == 0 else 2, 1), "paint_k", flatlight=True)
    d.text("+", x0 + 228, y0 + 104, "paint_k", flatlight=True)
    d.text("0", x0 + 228, y0 + 148, "paint_k", flatlight=True)
    d.text("-", x0 + 228, y0 + 192, "paint_k", flatlight=True)
    d.slab(Mask(W, H).rrect(x0 + 211, y0 + 146, 15, 8, 1).get(), 3.0, "blackp", bevel=1.2, polish=0.7, on=Z_FACE + 2.0)
    d.paint(rbox(d, x0 + 212, y0 + 149, 13, 1), "paint_w", flatlight=True)
    # START / STOP, 33 and 45, the strobe lamp
    d.slab(Mask(W, H).rrect(x0 + 6, y0 + 196, 30, 22, 1).get(), 1.8, "alu", bevel=1.2, polish=0.7, on=Z_FACE + 2.0)
    d.text("START", x0 + 21, y0 + 200, "paint_k", align="c", flatlight=True)
    d.text("STOP", x0 + 21, y0 + 208, "paint_k", align="c", flatlight=True)
    for i, t in enumerate(("33", "45")):
        d.slab(Mask(W, H).rrect(x0 + 40 + i * 16, y0 + 210, 13, 8, 1).get(), 1.4, "alu", bevel=1.0, polish=0.7, on=Z_FACE + 2.0)
        d.text(t, x0 + 46 + i * 16, y0 + 202, "paint_k", align="c", flatlight=True)
    # the power knob with the strobe lamp in it, front left; the pitch's green zero lamp
    knob(d, x0 + 14, y0 + 184, 7, mat="alu", on=Z_FACE + 2.0, z=2.4, knurl=True)
    d.dome(x0 + 14, y0 + 184, 3, 3, 3.2, "lens", polish=1.0, on=Z_FACE + 2.0)
    d.dome(x0 + 206.5, y0 + 150.5, 2.2, 2.2, 1.4, "lens", polish=1.0, on=Z_FACE + 2.0)
    if playing:
        d.glow(disc(d, x0 + 14, y0 + 184, 2.0), "#ff5a2a")
        d.glow(disc(d, x0 + 206.5, y0 + 150.5, 1.5), LAMP_ON)
        d.glow(rbox(d, x0 + 48 - 8, y0 + 219, 13, 1), LAMP_AMB)
    # the brand
    bx = x0 + 7                                           # the badge, a letter at a time: a wider gap keeps the
    for ch in "Audiotronique":                            # lowercase from running together under its shadow
        nameplate(d, ch, bx, y0 + 5, on=Z_FACE + 2.0, mat="blackp", font="57")
        bx += text_w(ch, "57") + 2
    d.text("AT-120", bx + 4, y0 + 9, "paint_k", flatlight=True)                       # the model number, after the badge
    d.text("QUARTZ DIRECT DRIVE", x0 + 132, y0 + 215, "paint_k", align="c", flatlight=True)
    # the hits
    p.hit("disc_" + side, cx - 75, cy - 75, 150, 150)
    return cx, cy


def mixer2(p, st):
    """a disco mixer (the Audio-Technica AT-MX33G kind), as wide as the CD controller under it: a charcoal panel with
    green print and rails, screws in the corners; the smoked window with the brand, POWER and the OUTPUT LEVEL LEDs;
    TALK, the MIC knob, the PFL selector (A, B, OUT) and the MONITOR knob; TAPE / CD / PHONO for A and B, the INPUTS
    faders and their DIRECT keys; the seven-band graphic equalizer, the MASTER and BOOTH faders; the crossfader on its
    own screwed-in plate (all part of the look: the meters dance while the records play)"""
    d = p.d
    x0, y0, w, h = MX, MX_Y, MX_W, MX_H
    G = "paint_g"
    body = Mask(W, H).rrect(x0, y0, w, h, 2).get()
    d.slab(body, Z_FACE + 1.4, "mx_grey", bevel=1.6, polish=0.4)
    d.grain_pebble(body, 0.03, seed=4)
    on = Z_FACE + 1.4
    for gx in (x0 + 5, x0 + w - 6):
        d.paint(rbox(d, gx, y0 + 28, 1, h - 40), G, flatlight=True)
    for (sx, sy) in ((x0 + 5, y0 + 5), (x0 + w - 6, y0 + 5), (x0 + 5, y0 + h - 6), (x0 + w - 6, y0 + h - 6)):
        d.dome(sx + 0.5, sy + 0.5, 2.3, 2.3, 1.2, "blackp", polish=0.8, on=on)
        d.paint(rbox(d, sx - 1, sy, 3, 1), "paint_kd", flatlight=True)
    # the smoked window: brand, POWER, OUTPUT LEVEL
    window(d, x0 + 11, y0 + 4, w - 22, 20, 1.0, face="blackglass", bezel=None, r=1, bezel_t=1, on=on, lens=True)
    d.text("AUDIOTRONIQUE", x0 + 15, y0 + 7, "paint_w", flatlight=True)   # the turntables' maker too (Hermit, Dec 4 2026)
    d.text("DISCO MIXER DM-27", x0 + 15, y0 + 15, "paint_w", flatlight=True)
    bx = x0 + w - 112
    for (a, b, c_, e) in ((bx, y0 + 6, 25, 1), (bx, y0 + 21, 25, 1), (bx, y0 + 6, 1, 16), (bx + 24, y0 + 6, 1, 16)):
        d.paint(rbox(d, a, b, c_, e), "paint_w", flatlight=True)
    d.text("POWER", bx + 13, y0 + 8, "paint_w", align="c", flatlight=True)
    d.glow(rbox(d, bx + 12, y0 + 16, 3, 2), LED_RED)
    for r_, lv in enumerate(st["meter"]):
        my = y0 + 8 + r_ * 7
        d.text("LR"[r_], x0 + w - 80, my - 1, "paint_w", flatlight=True)
        for k in range(12):
            seg = rbox(d, x0 + w - 74 + k * 5, my, 4, 4)
            d.paint(seg, "ledoff", flatlight=True)
            if lv > k:
                d.glow(seg, "#5cff4a" if k < 8 else ("#ffc83a" if k < 10 else "#ff3a2a"))

    def bar(x, y, bw, t):
        d.paint(rbox(d, x, y, bw, 7), G, flatlight=True)
        d.text(t, x + bw // 2, y + 1, "paint_k", align="c", flatlight=True)

    def key(x, y, kw, kh, mat="blackp"):
        d.slab(Mask(W, H).rrect(x, y, kw, kh, 1).get(), 1.8, mat, bevel=1.0, polish=0.6, on=on)

    def fader(cx, y, fl, cap_at):
        d.well(rbox(d, cx - 1, y, 3, fl), 1.6, "rubber", bevel=0.6)
        for t in range(11):
            ty = y + 1 + int(t * (fl - 3) / 10)
            d.paint(rbox(d, cx - 8, ty, 5, 1), G, flatlight=True)
            d.paint(rbox(d, cx + 4, ty, 5, 1), G, flatlight=True)
        cy = y + int(cap_at * (fl - 8))
        d.slab(Mask(W, H).rrect(cx - 6, cy, 13, 8, 1).get(), 3.0, "blackp", bevel=1.2, polish=0.7, on=on)
        d.paint(rbox(d, cx - 5, cy + 3, 11, 1), "paint_w", flatlight=True)

    FY, FL = 74, 48                                       # the faders' top and length
    # left: TALK, MIC, the PFL selector, MONITOR
    lx = x0 + 14
    key(lx + 3, y0 + 30, 12, 8, "talk_green")
    d.text("TALK", lx + 19, y0 + 31, "paint_w", flatlight=True)
    bar(lx, y0 + 46, 40, "MIC")
    knob(d, lx + 20, y0 + 63, 5, mat="blackp", on=on, z=3.0, knurl=True, pointer=-60, cap="chrome")
    d.text("PFL", lx + 20, y0 + 73, "paint_w", align="c", flatlight=True)
    for i, t in enumerate(("A", "B", "OUT")):
        key(lx + i * 14, y0 + 80, 11, 8)
        d.text(t, lx + 5 + i * 14 + (1 if t == "OUT" else 0), y0 + 90, G, align="c", flatlight=True)
    bar(lx, y0 + 102, 40, "MONITOR")
    knob(d, lx + 20, y0 + 120, 5, mat="blackp", on=on, z=3.0, knurl=True, pointer=-120, cap="chrome")
    # middle: TAPE / CD / PHONO for A and B, INPUTS, the faders, DIRECT
    mx_ = x0 + 66
    for r_, t in enumerate(("TAPE", "CD", "PHONO")):
        yy = y0 + 30 + r_ * 10
        key(mx_ + 9, yy, 13, 8); key(mx_ + 68, yy, 13, 8)
        d.text(t, mx_ + 45, yy + 1, "paint_w", align="c", flatlight=True)
    bar(mx_, y0 + 64, 90, "INPUTS")
    for i, cx in enumerate((mx_ + 22, mx_ + 68)):
        fader(cx, y0 + FY, FL, 0.75 if i == 0 else 0.95)
        key(cx - 6, y0 + FY + FL + 5, 12, 6, "talk_green")
    d.text("DIRECT", mx_ + 45, y0 + FY + FL + 4, G, align="c", flatlight=True)
    # right: the graphic equalizer, MASTER and BOOTH
    rx = x0 + 168
    ew = w - 14 - 168
    for (a, b, c_, e) in ((rx, y0 + 28, ew, 1), (rx, y0 + 61, ew, 1), (rx, y0 + 28, 1, 34), (rx + ew - 1, y0 + 28, 1, 34)):
        d.paint(rbox(d, a, b, c_, e), G, flatlight=True)
    d.text("GRAPHIC EQ", rx + ew // 2, y0 + 31, G, align="c", flatlight=True)
    for i, pos in enumerate((0.35, 0.5, 0.45, 0.6, 0.4, 0.55, 0.3)):
        sx = rx + 7 + i * ((ew - 16) // 6)
        d.well(rbox(d, sx, y0 + 39, 2, 19), 1.2, "rubber", bevel=0.5)
        cy = y0 + 39 + int(pos * 15)
        d.slab(Mask(W, H).rrect(sx - 2, cy, 6, 4, 1).get(), 2.2, "blackp", bevel=0.8, polish=0.7, on=on)
        d.paint(rbox(d, sx - 1, cy + 1, 4, 1), "paint_r", flatlight=True)
    hw_ = (ew - 4) // 2
    for i, (t, cap) in enumerate((("MASTER", 0.8), ("BOOTH", 0.6))):
        bx_ = rx + i * (hw_ + 4)
        bar(bx_, y0 + 64, hw_, t)
        fader(bx_ + hw_ // 2, y0 + FY, FL, cap)
    # the crossfader plate
    pw, ph = 124, 21
    px0, py0 = x0 + (w - pw) // 2, y0 + h - 29
    d.slab(Mask(W, H).rrect(px0, py0, pw, ph, 1).get(), 0.8, "mx_plate", bevel=0.8, polish=0.4, on=on)
    for sx in (px0 + 5, px0 + pw - 6):
        d.dome(sx + 0.5, py0 + 12.5, 2.0, 2.0, 1.0, "chrome", polish=1.0, on=on + 0.8)
        d.paint(rbox(d, sx - 1, py0 + 12, 3, 1), "paint_kd", flatlight=True)
    for k in range(37):                                   # the green wedge
        hh = 1 + k * 5 // 36
        d.paint(rbox(d, px0 + 26 + k * 2, py0 + 8 - hh, 1, hh), G, flatlight=True)
    d.well(rbox(d, px0 + 20, py0 + 12, pw - 40, 2), 1.4, "rubber", bevel=0.5)
    for t in range(11):
        d.paint(rbox(d, px0 + 22 + t * 8, py0 + 16, 1, 3), G, flatlight=True)
    kx = px0 + pw // 2 - 3
    d.slab(Mask(W, H).rrect(kx, py0 + 7, 7, 12, 1).get(), 3.0, "blackp", bevel=1.0, polish=0.8, on=on + 0.8)
    d.paint(rbox(d, kx + 3, py0 + 8, 1, 10), "paint_w", flatlight=True)
    d.text("A", px0 + 13, py0 + 10, G, align="c", flatlight=True)
    d.text("B", px0 + pw - 13, py0 + 10, G, align="c", flatlight=True)


def pad_unit(p, st):
    """the drum pads (the Roland SPD-8 kind): a cream case, a navy band with the brand, eight big rubber pads"""
    d = p.d
    x0, y0, w, h = R2_X[0], R2_Y, R2_W[0], R2_H
    body = Mask(W, H).rrect(x0, y0, w, h, 3).get()
    d.slab(body, Z_FACE + 1.6, "cream", bevel=2.0, polish=0.4)
    d.grain_pebble(body, 0.02, seed=31)
    d.slab(rbox(d, x0 + 4, y0 + 4, w - 8, 16), Z_FACE + 1.8, "navy", bevel=0.8, polish=0.6)
    d.text("ROWLAND", x0 + 8, y0 + 7, "paint_w", font="57", flatlight=True)
    d.text("PD-8", x0 + 56, y0 + 9, "paint_w", flatlight=True)
    d.text("TRIG", x0 + w - 16, y0 + 9, "paint_w", align="r", flatlight=True)
    d.dome(x0 + w - 10.5, y0 + 11.5, 2.2, 2.2, 1.2, "lens", polish=1.0, on=Z_FACE + 1.8)
    pad = st["pad"]
    if pad and pad[0] == "drum":
        d.glow(disc(d, x0 + w - 10.5, y0 + 11.5, 1.5), LED_RED)
    well = rbox(d, x0 + 6, y0 + 24, w - 12, h - 30)
    d.slab(well, Z_FACE + 1.0, "pad_dark", bevel=0.6, polish=0.1)
    pw, ph = (w - 12 - 6) // 4, (h - 30 - 4) // 2
    for n, (lab, _) in enumerate(DRUMS):
        r_, c_ = divmod(n, 4)
        px_, py_ = x0 + 8 + c_ * (pw + 2), y0 + 26 + r_ * (ph + 2)
        hit = pad and pad[0] == "drum" and pad[1] == n
        m = Mask(W, H).rrect(px_, py_, pw, ph, 1).get()
        d.slab(m, 1.6 if not hit else 0.6, "pad_dark", bevel=1.6, polish=0.2, on=Z_FACE + 1.0)
        d.grain_pebble(m, 0.04, seed=40 + n)
        if hit: d.tex[m] -= 0.14
        d.text(lab, px_ + 3, py_ + 3, "paint_c", flatlight=True)
        p.hit(f"drum_{n}", px_, py_, pw, ph)


def sampler(p, st):
    """the loops: dressed like Yamaha's gold RY9 (Hermit, Dec 4 2026, from his photo: "The plastic color, the button
    colors. I like that blue and red button and the beige yellow buttons"): a champagne case printed in black, the
    grey LCD in its black bezel, beige-yellow keys for BANK A to D, a red STOP key printed white, black rubber pads with white numbers for
    the loop modes 1 to 4 (their lamps lit when on), the one blue key for CUSTOM, the round red REC button, the three
    memory lamps"""
    d = p.d
    x0, y0, w, h = R2_X[1], R2_Y, R2_W[1], R2_H
    body = Mask(W, H).rrect(x0, y0, w, h, 3).get()
    d.slab(body, Z_FACE + 1.6, "ms_gold", bevel=2.0, polish=0.55)
    d.grain_pebble(body, 0.02, seed=33)
    on = Z_FACE + 1.6
    window(d, x0 + 8, y0 + 7, 84, 16, 1.0, face="lcd", bezel="blackp", r=1, bezel_t=2, on=on, lens=False)
    d.text(st["lcd"], x0 + 13, y0 + 12, "paint_kd", flatlight=True)
    d.text("ROWLAND", x0 + w - 8, y0 + 7, "paint_k", font="57", align="r", flatlight=True)
    d.text("DIGITAL SAMPLER MS-5", x0 + w - 8, y0 + 17, "paint_k", align="r", flatlight=True)
    cols = [x0 + 58 + i * 32 for i in range(4)]
    d.text("BANK", x0 + 52, y0 + 29, "paint_k", align="r", flatlight=True)
    for i, ch in enumerate("ABCD"):
        m = Mask(W, H).rrect(cols[i], y0 + 28, 26, 7, 1).get()
        d.slab(m, 1.4, "ms_tan", bevel=0.8, polish=0.6, on=on)
        d.text(ch, cols[i] + 13, y0 + 29, "paint_k", align="c", flatlight=True)
        p.hit(f"bank_{ch}", cols[i], y0 + 28, 26, 7)
    for i in range(4):
        cx = cols[i]
        d.dome(cx + 22.5, y0 + 41.5, 1.8, 1.8, 1.0, "lens", polish=1.0, on=on)
        if st["mode_on"][i]:
            d.glow(rbox(d, cx + 21, y0 + 40, 3, 3), LAMP_ON)
        m = Mask(W, H).rrect(cx, y0 + 45, 26, 13, 2).get()
        d.slab(m, 1.8, "ms_pad", bevel=1.2, polish=0.35, on=on)
        d.text(str(i + 1), cx + 13, y0 + 49, "paint_w", align="c", flatlight=True)
        d.text(CH_NAMES[i], cx + 13, y0 + 61, "paint_k", align="c", flatlight=True)
        d.text(f"MUSIC {CH_NEED[i]}", cx + 13, y0 + 68, "paint_r", align="c", flatlight=True)
        p.hit(f"mode_{i}", cx, y0 + 45, 26, 13)
    # STOP red with white print (Hermit, Dec 4 2026: "Make the stop button red. White label text.")
    for i, (t, hid, mat, ink) in enumerate((("STOP", "stop_loop", "ms_red", "paint_wb"),
                                            ("CUSTOM", "custom_loop", "ms_blue", "paint_w"))):
        # a key as wide as its word needs, 3 px either side (Hermit, Dec 4 2026: CUSTOM "needs to be wider so it
        # fits the label"); it still ends clear of the MEMORY lamps
        kw = max(26, text_w(t) + 6)
        m = Mask(W, H).rrect(cols[i], y0 + 80, kw, 12, 1).get()
        d.slab(m, 1.8, mat, bevel=1.0, polish=0.6, on=on)
        d.text(t, cols[i] + kw // 2, y0 + 84, ink, align="c", flatlight=True, keep_ink=(t == "STOP"))
        p.hit(hid, cols[i], y0 + 80, kw, 12)
    d.text("MEMORY", cols[2] + 28, y0 + 78, "paint_k", align="c", flatlight=True)
    for i in range(3):
        mx = cols[2] + 16 + i * 12
        d.dome(mx + 1.5, y0 + 88.5, 2.4, 2.4, 1.4, "lens", polish=1.0, on=on)
        if st["mem"] > i:
            d.glow(disc(d, mx + 1.5, y0 + 88.5, 1.6), LAMP_AMB)
        d.text(str(i + 1), mx + 2, y0 + 93, "paint_k", align="c", flatlight=True)
    # SAMPLING: the round red REC button (the RY9's), its words above it, lit while it records
    rx, ry = x0 + 30, y0 + 85
    d.text("SAMPLING", rx, y0 + 66, "paint_k", align="c", flatlight=True)
    d.text("REC", rx, y0 + 73, "paint_k", align="c", flatlight=True)
    d.dome(rx + 0.5, ry + 0.5, 6.5, 6.5, 2.4, "ms_red", polish=0.8, on=on)
    if st["rec"]:
        d.glow(disc(d, rx + 0.5, ry + 0.5, 3.2), "#ffb09a")
    p.hit("rec_loop", rx - 7, ry - 7, 15, 15)


def rhythm(p, st):
    """the effects (the Yamaha RY10 kind): a black case with the ribbed top, the LCD with the tempo (the mod's speed,
    0 to 4), the MISS lamp (a missed beat), SONG and TEMPO keys, eight light grey pads"""
    d = p.d
    x0, y0, w, h = R2_X[2], R2_Y, R2_W[2], R2_H
    body = Mask(W, H).rrect(x0, y0, w, h, 3).get()
    d.slab(body, Z_FACE + 1.6, "ry_black", bevel=2.0, polish=0.45)
    d.grain_pebble(body, 0.03, seed=35)
    for gx in range(x0 + 6, x0 + w - 6, 4):            # the ribs
        d.well(rbox(d, gx, y0 + 4, 2, 12), 0.8, None, bevel=0.4)
    d.text("YAMADA", x0 + 8, y0 + 21, "paint_w", font="57", flatlight=True)
    d.text("RHYTHM PROGRAMMER RY-14", x0 + 8, y0 + 31, "paint_w", flatlight=True)
    window(d, x0 + w - 70, y0 + 19, 62, 22, 1.0, face="lcd", bezel="blackp", r=1, bezel_t=2, on=Z_FACE + 1.6, lens=False)
    d.text("TEMPO", x0 + w - 65, y0 + 24, "paint_kd", flatlight=True)
    seg_digit(d, str(st["speed"]), x0 + w - 28, y0 + 23, 9, 14, "#1f2a1c", off_color="#93a083", t=2)
    d.dome(x0 + w - 84.5, y0 + 24.5, 2.2, 2.2, 1.2, "lens", polish=1.0, on=Z_FACE + 1.6)
    if st["fail"]:
        d.glow(disc(d, x0 + w - 84.5, y0 + 24.5, 1.5), LED_RED)
    d.text("MISS", x0 + w - 84, y0 + 30, "paint_w", align="c", flatlight=True)
    # SONG < >  TEMPO down up
    keys = (("speed_down", "v"), ("speed_up", "^"))
    for n, (hid, g) in enumerate(keys):
        kx = x0 + 8 + n * 15
        ky = y0 + 40
        d.slab(Mask(W, H).rrect(kx, ky, 13, 9, 1).get(), 1.6, "blackp", bevel=0.8, polish=0.6, on=Z_FACE + 1.6)
        c = (kx + 6.5, ky + 4.5)
        tri = {"<": [(c[0] - 2.5, c[1]), (c[0] + 1.5, c[1] - 3), (c[0] + 1.5, c[1] + 3)],
               ">": [(c[0] + 2.5, c[1]), (c[0] - 1.5, c[1] - 3), (c[0] - 1.5, c[1] + 3)],
               "v": [(c[0], c[1] + 2.5), (c[0] - 3, c[1] - 1.5), (c[0] + 3, c[1] - 1.5)],
               "^": [(c[0], c[1] - 2.5), (c[0] - 3, c[1] + 1.5), (c[0] + 3, c[1] + 1.5)]}[g]
        d.paint(Mask(W, H).poly(tri).get(), "paint_w", flatlight=True)
        p.hit(hid, kx, ky, 13, 9)
    d.text("TEMPO", x0 + 22, y0 + 51, "paint_w", align="c", flatlight=True)
    pw, ph = 46, 18
    for n, (lab, _) in enumerate(FX):
        r_, c_ = divmod(n, 4)
        px_, py_ = x0 + 8 + c_ * (pw + 4), y0 + 60 + r_ * (ph + 3)
        hit = st["pad"] and st["pad"][0] == "fx" and st["pad"][1] == n
        m = Mask(W, H).rrect(px_, py_, pw, ph, 2).get()
        d.slab(m, 2.2 if not hit else 0.8, "pad_key", bevel=1.6, polish=0.4, on=Z_FACE + 1.6)
        if hit: d.tex[m] -= 0.14
        d.text(lab, px_ + 3, py_ + ph - 7, "paint_k", flatlight=True)
        p.hit(f"fx_{n}", px_, py_, pw, ph)


def lights(p, st):
    """the light controller: six rockers in two rows, a lamp over each, the Disco Floor lamp; red without a floor"""
    d = p.d
    x0, y0, w, h = R2_X[3], R2_Y, R2_W[3], R2_H
    body = Mask(W, H).rrect(x0, y0, w, h, 3).get()
    d.slab(body, Z_FACE + 1.6, "mixer", bevel=2.0, polish=0.45)
    d.grain_brushed(body, 0.05, seed=8)
    d.text("LIGHTS", x0 + 7, y0 + 6, "paint_w", flatlight=True)
    d.text("FLOOR", x0 + w - 7, y0 + 6, "paint_w", align="r", flatlight=True)
    d.dome(x0 + w - 32.5, y0 + 8.5, 2.2, 2.2, 1.2, "lens", polish=1.0, on=Z_FACE + 1.6)
    d.glow(disc(d, x0 + w - 32.5, y0 + 8.5, 1.5), LAMP_ON if st["floor"] else LAMP_RED)
    for i, t in enumerate(LIGHTS):
        r_, c_ = divmod(i, 3)
        cx = x0 + 30 + c_ * 45
        top = y0 + 16 + r_ * 44
        d.dome(cx, top + 3, 2.6, 2.6, 1.4, "lens", polish=1.0, on=Z_FACE + 1.6)
        if not st["floor"]:
            d.glow(disc(d, cx, top + 3, 1.8), LAMP_RED)
        elif st["light"] == i:
            d.glow(disc(d, cx, top + 3, 1.8), LAMP_ON)
        on = st["light"] == i
        m = Mask(W, H).rrect(cx - 7, top + 8, 14, 20, 1).get()
        d.slab(m, 1.0, "blackp", bevel=1.0, polish=0.3, on=Z_FACE + 1.6)
        half = (d.YY < top + 18) if on else (d.YY >= top + 18)
        d.h[m & half] += 1.6
        d.text(t, cx, top + 31, "paint_w", align="c", flatlight=True)
        p.hit(f"light_{i}", cx - 8, top + 7, 16, 22)


def cd_player(p, st):
    """the dual CD player's controller (the Denon DN-2000F kind, 1992: two drawers in a rack unit under the table, this
    on a cable): a half for each player, each with its LCD (track, time, pitch), TRACK back / forward (the mod's
    change the song), CUE with its lamp, PLAY / PAUSE, the jog wheel and a pitch slider; the brand in the middle"""
    d = p.d
    x0, y0, w, h = CD_X, CD_Y, CD_W, CD_H
    body = Mask(W, H).rrect(x0, y0, w, h, 2).get()
    d.slab(body, Z_FACE + 1.6, "ry_black", bevel=1.8, polish=0.45)
    d.grain_pebble(body, 0.03, seed=37)
    mid = x0 + w // 2
    d.paint(rbox(d, mid - 19, y0 + 3, 1, h - 6), "paint_kd", flatlight=True)
    d.paint(rbox(d, mid + 19, y0 + 3, 1, h - 6), "paint_kd", flatlight=True)
    nameplate(d, "DENNON", mid, y0 + 8, on=Z_FACE + 1.6, font="57", align="c")
    d.text("DN-260F", mid, y0 + 20, "paint_w", align="c", flatlight=True)
    d.text("COMPACT", mid, y0 + 30, "paint_w", align="c", flatlight=True)
    d.text("DISC", mid, y0 + 37, "paint_w", align="c", flatlight=True)
    for i, side in enumerate("12"):
        hx = x0 + 6 if i == 0 else mid + 24
        window(d, hx, y0 + 5, 56, 19, 1.0, face="lcd", bezel="blackp", r=1, bezel_t=2, on=Z_FACE + 1.6, lens=False)
        d.text(f"TR{st['track'][i]:02d}", hx + 5, y0 + 9, "paint_kd", flatlight=True)
        d.text("2:41", hx + 51, y0 + 9, "paint_kd", align="r", flatlight=True)
        d.text("PITCH 0.0", hx + 5, y0 + 16, "paint_kd", flatlight=True)
        # TRACK back / forward, CUE, PLAY
        for n, (hid, g) in enumerate(((f"track_{i}_prev", "<"), (f"track_{i}_next", ">"))):
            kx, ky = hx + n * 12, y0 + 30
            d.slab(Mask(W, H).rrect(kx, ky, 10, 8, 1).get(), 1.6, "pad_key", bevel=0.8, polish=0.6, on=Z_FACE + 1.6)
            c = (kx + 5, ky + 4)
            tri = [(c[0] - 2.5, c[1]), (c[0] + 1.5, c[1] - 2.5), (c[0] + 1.5, c[1] + 2.5)] if g == "<" else                   [(c[0] + 2.5, c[1]), (c[0] - 1.5, c[1] - 2.5), (c[0] - 1.5, c[1] + 2.5)]
            d.paint(Mask(W, H).poly(tri).get(), "paint_k", flatlight=True)
            p.hit(hid, kx, ky, 10, 8)
        d.text("TRACK", hx + 11, y0 + 41, "paint_w", align="c", flatlight=True)
        d.slab(Mask(W, H).rrect(hx + 26, y0 + 30, 13, 8, 1).get(), 1.6, "pad_key", bevel=0.8, polish=0.6, on=Z_FACE + 1.6)
        d.paint(rbox(d, hx + 31, y0 + 33, 3, 2), "jewel_off", flatlight=True)
        d.text("CUE", hx + 32, y0 + 41, "paint_w", align="c", flatlight=True)
        d.slab(Mask(W, H).rrect(hx + 42, y0 + 30, 14, 8, 1).get(), 1.6, "pad_key", bevel=0.8, polish=0.6, on=Z_FACE + 1.6)
        d.paint(Mask(W, H).poly([(hx + 46, y0 + 32), (hx + 46, y0 + 36), (hx + 49, y0 + 34)]).get(), "paint_k", flatlight=True)
        d.paint(rbox(d, hx + 51, y0 + 32, 1, 5), "paint_k", flatlight=True)
        d.paint(rbox(d, hx + 53, y0 + 32, 1, 5), "paint_k", flatlight=True)
        d.text("PLAY", hx + 49, y0 + 41, "paint_w", align="c", flatlight=True)
        # the jog wheel and the pitch slider (part of the look)
        jx = hx + 75
        d.torus(jx, y0 + 25, 13, 16, 1.6, "chrome", on=Z_FACE + 1.6)
        knob(d, jx, y0 + 25, 13, mat="blackp", on=Z_FACE + 1.6, z=2.6, knurl=True)
        d.well(disc(d, jx + 5, y0 + 19, 2.6), 1.0, None, bevel=0.6)
        d.well(rbox(d, hx + 96, y0 + 8, 2, 36), 1.2, "rubber", bevel=0.5)
        d.slab(Mask(W, H).rrect(hx + 93, y0 + 23, 8, 5, 1).get(), 2.2, "blackp", bevel=0.8, polish=0.7, on=Z_FACE + 1.6)


def booth(**kw):
    st = dict(DEFAULT); st.update(kw)
    p = Plate("dj_booth_v2", W, H, seed=19, title="DJ booth")
    d = p.d
    # the coffin case, as in v1: black tolex, aluminium edge, ball corners
    case = Mask(W, H).rrect(0, 0, W, H, 4).get()
    d.slab(case, Z_FACE - 0.4, "tolex", bevel=1.0, polish=0.3)
    d.grain_pebble(case, 0.05, seed=2)
    edge = case & ~Mask(W, H).rrect(4, 4, W - 8, H - 8, 2).get()
    d.slab(edge, Z_FACE + 0.8, "alu", bevel=1.2, polish=0.9)
    # (the ball corners are drawn last, below: Hermit, Dec 4 2026, "They need to be full circles")
    # the case's front lip, the front row's shelf
    lipm = rbox(d, 6, R2_Y - 4, W - 12, H - R2_Y - 2)
    d.slab(lipm, Z_FACE + 0.6, "tolex", bevel=1.0, polish=0.3)
    d.grain_pebble(lipm, 0.05, seed=21)
    for (x, side) in TTS:
        turntable(p, x, 10, side, st)
    mixer2(p, st)
    pad_unit(p, st)
    sampler(p, st)
    rhythm(p, st)
    lights(p, st)
    cd_player(p, st)
    # the ball corners, whole: drawn after the front lip and the gear (the lip used to cover the bottom two's inner
    # quarter), and a little smaller, so each sits inside the case clear of the pad unit's frame (x 10)
    for (cx, cy) in ((5.0, 5.0), (W - 5.0, 5.0), (5.0, H - 5.0), (W - 5.0, H - 5.0)):
        d.dome(cx, cy, 4.5, 4.5, 3.0, "chrome", polish=1.0)
    import wear as WR
    WR.scuffs(d, WR.mat_mask(d, "tolex"), 0.0015, seed=6, amount=0.05)
    return p


def render(**kw):
    return booth(**kw).d.render(chrome_env="room")


def b64(img):
    buf = io.BytesIO(); img.save(buf, "PNG", optimize=True)
    return base64.b64encode(buf.getvalue()).decode()


LCD_TEXTS = ["LOOP:-", "REC", "CUSTOM"] + [f"{n}:-" for n in CH_NAMES] + \
            [f"{n}:{ch}" for i, n in enumerate(CH_NAMES) for ch in CH_KEYS[i]]


def main():
    out = os.path.join(MOCK, "zed_dj_booth_v2")
    os.makedirs(out, exist_ok=True)
    p0 = booth()
    base = p0.d.render(chrome_env="room")
    base.save(os.path.join(out, "booth_base.png"))
    sprites = {}

    def var(name, **kw):
        sub, at = cut_variant(base, render(**kw))
        if sub is not None:
            sprites[name] = {"x": at[0], "y": at[1], "w": sub.size[0], "h": sub.size[1], "png": b64(sub)}

    for s in (0, 1):
        var(f"arm_{s}", arm=(s == 0, s == 1))
        for a in range(1, 8):
            ang = [0.0, 0.0]; ang[s] = a * 45.0
            var(f"label_{s}_{a}", label_ang=tuple(ang))
    for n in range(1, 5): var(f"speed_{n}", speed=n)
    var("fail", fail=True)
    for i in range(2):
        for t in range(2, 10):
            tr = [1, 1]; tr[i] = t
            var(f"track_{i}_{t}", track=tuple(tr))
    for n in range(1, 13):
        var(f"meterL_{n}", meter=(n, 0)); var(f"meterR_{n}", meter=(0, n))
    for t in LCD_TEXTS[1:]:
        var("lcd_" + t, lcd=t)
    for i in range(4):
        m = [False] * 4; m[i] = True
        var(f"mode_{i}", mode_on=tuple(m))
    for m in (1, 2, 3): var(f"mem_{m}", mem=m)
    var("rec", rec=True)
    for n in range(8):
        var(f"pad_drum_{n}", pad=("drum", n))
        var(f"pad_fx_{n}", pad=("fx", n))
    for i in range(6): var(f"light_{i}", light=i)
    var("nofloor", floor=False)
    names = {"disc_A": "Disc Scratch", "disc_B": "Disc Scratch", "track_0_prev": "Change the song", "track_0_next": "Change the song",
             "track_1_prev": "Change the song", "track_1_next": "Change the song",
             "speed_up": "Speed up", "speed_down": "Slow down", "stop_loop": "Stop Loop", "rec_loop": "Record Loop (Requires Music 5)",
             "custom_loop": "Custom Loop"}
    for i in range(4): names[f"mode_{i}"] = f"Loop Mode {i + 1} (Requires Music {CH_NEED[i]})"
    for ch in "ABCD": names[f"bank_{ch}"] = f"Loop {ch} in the chosen mode"
    for n, (_, w_) in enumerate(DRUMS): names[f"drum_{n}"] = w_
    for n, (_, w_) in enumerate(FX): names[f"fx_{n}"] = w_
    for i in range(6): names[f"light_{i}"] = f"Light Scheme {i + 1}"
    hits = [dict(h, name=names.get(h["id"], h["id"])) for h in p0.hits]
    data = {"W": W, "H": H, "base": b64(base), "sprites": sprites, "hits": hits, "modes": CH_NAMES, "keys": CH_KEYS}
    json.dump(data, open(os.path.join(out, "booth_data.json"), "w"))
    page(out)
    busy = render(arm=(True, True), speed=2, meter=(9, 8), mode_on=(True, False, True, False), lcd="ELECTRO:B", mem=2, light=1)
    busy.save(os.path.join(out, "booth_playing.png"))
    busy.resize((W * 2, H * 2), Image.NEAREST).save(os.path.join(out, "booth_playing_2x.png"))
    print("sprites", len(sprites), "hits", len(hits))


def page(out):
    data = json.load(open(os.path.join(out, "booth_data.json")))
    tpl = open(os.path.join(MOCK, "zed_dj_booth_v2_tpl.html"), encoding="utf-8").read()
    html = tpl.replace("/*DATA*/null", json.dumps(data))
    open(os.path.join(MOCK, "zed_dj_booth_v2.html"), "w", encoding="utf-8").write(html)
    print("html KB", len(html) // 1024)


REPO = os.path.normpath(os.path.join(MOCK, "..", ".."))
GAME_TEX = "media/textures/ZeD/physpx/djbooth/"
GAME_LUA = os.path.join(REPO, "42", "media", "lua", "client", "ZeD", "ModSupport", "LifestyleHobbies_DJBoothPx.lua")


def sprite_file(name):
    """A sprite's file name: the LCD texts' colon is not a file-name letter."""
    return name.replace(":", "_")


def pack():
    """The booth into the game: the base and every sprite as PNGs in 42/media/textures/ZeD/physpx/djbooth/, and their
    places and the controls as ModSupport/LifestyleHobbies_DJBoothPx.lua (read by LifestyleHobbies_DJ.lua)."""
    data = json.load(open(os.path.join(MOCK, "zed_dj_booth_v2", "booth_data.json")))
    tex = os.path.join(REPO, "42", *GAME_TEX.strip("/").split("/"))
    os.makedirs(tex, exist_ok=True)
    for f in os.listdir(tex):
        if f.endswith(".png"): os.remove(os.path.join(tex, f))
    open(os.path.join(tex, "booth.png"), "wb").write(base64.b64decode(data["base"]))
    for n, s in data["sprites"].items():
        open(os.path.join(tex, sprite_file(n) + ".png"), "wb").write(base64.b64decode(s["png"]))
    L = ["-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJBoothPx.lua",
         "-- GENERATED by ZeDUI/mockups/make_dj_booth_v2.py (py make_dj_booth_v2.py, then py make_dj_booth_v2.py pack).",
         "-- Do not edit by hand. Lifestyle: Hobbies' DJ booth as ZeD's own gear (Hermit, Dec 4 2026): the plate's size,",
         "-- its picture, the state pictures laid over it (x, y, w, h in plate pixels) and the controls' boxes.",
         "-- One plate pixel = one screen pixel at 1080p, a whole multiple k above (ZeD.Px).",
         "ZeD = ZeD or {}",
         "ZeD.ModSupport = ZeD.ModSupport or {}",
         "ZeD.ModSupport.LifestyleDJPx = {",
         "    w = %d, h = %d," % (data["W"], data["H"]),
         '    texdir = "%s",' % GAME_TEX,
         '    base = "booth",',
         "    sprites = {"]
    for n in sorted(data["sprites"]):
        s = data["sprites"][n]
        L.append('        ["%s"] = { file = "%s", x = %d, y = %d, w = %d, h = %d },' % (n, sprite_file(n), s["x"], s["y"], s["w"], s["h"]))
    L.append("    },")
    L.append("    hits = {")
    for h in data["hits"]:
        L.append('        { id = "%s", x = %d, y = %d, w = %d, h = %d },' % (h["id"], h["x"], h["y"], h["w"], h["h"]))
    L.append("    },")
    L.append("    modes = { %s }," % ", ".join('"%s"' % m for m in data["modes"]))
    L.append("    keys = { %s }," % ", ".join('"%s"' % k_ for k_ in data["keys"]))
    L.append("}")
    L.append("return ZeD.ModSupport.LifestyleDJPx")
    src = "\r\n".join(L) + "\r\n"
    assert all(ord(c) < 128 for c in src)
    open(GAME_LUA, "w", encoding="ascii", newline="").write(src)
    print("packed", len(data["sprites"]), "sprites,", len(data["hits"]), "controls ->", tex)


if __name__ == "__main__":
    if sys.argv[1:] == ["pack"]: pack()
    elif sys.argv[1:] == ["page"]: page(os.path.join(MOCK, "zed_dj_booth_v2"))
    elif sys.argv[1:] == ["still"]:
        im = render(arm=(True, False), speed=2, meter=(9, 8), mode_on=(True, False, True, False), lcd="ELECTRO:B", mem=2,
                    light=1, pad=("fx", 2), label_ang=(30, 0))
        im.resize((W * 2, H * 2), Image.NEAREST).save(os.path.join(MOCK, "zed_dj_booth_v2", "test2x.png"))
    else: main()
