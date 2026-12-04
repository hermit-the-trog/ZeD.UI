"""DJ booth v1 (mockup): Lifestyle: Hobbies' DJ deck redrawn as ZeD's own pixel plate (Hermit, Dec 4 2026).

A 1993 coffin road case holding two direct-drive turntables either side of a four-channel mixer, with a drum pad
bank, an effects pad bank and a light controller on the case's front lip. Every control of the mod's deck has a
place on it (the mod's words in brackets):
  the two records ............ Disc Scratch
  SONG < > / SPEED up down ... the mod's arrows (change the song, speed 0 to 4 on the LED readout, red on a fail)
  channel faders 1-4 ......... Loop Mode 1-4 (Requires Music 2 / 4 / 6 / 8)
  keys A-D on each channel ... the loops (Drumbeats A-C, Dreamscape A-D, Electrobeats A-D, Lofi A-D) + bank lamp
  STOP / REC / CUSTOM ........ Stop Loop, Record Loop (Requires Music 5), Custom Loop, and the three memory lamps
  BEAT BOX pads .............. Kick, Electric Kick, Safari Kick, Snare, Electric Snare, Snap, Clap, Open Hat
  FX pads .................... Rewind, Woosh, Impact, Crowd, War, Synth, Airhorn, Sirens
  LIGHTS rockers ............. Light Scheme 1-6 (none, disco, jazz, electronic 1-3), red lamps without a Disco Floor

Drawn with the appliance plates' kit (ZeDUI/tools/physpx: a height field lit from above, a material per pixel).
Writes zed_dj_booth_v1/ (base plate, the state sprites cut from it, hits.json) and zed_dj_booth_v1.html.
usage: py make_dj_booth_v1.py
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
    "q": ["00000", "00000", "01111", "10001", "10001", "01111", "00001"],
    "u": ["00000", "00000", "10001", "10001", "10001", "10011", "01101"],
})
import numpy as np
from PIL import Image

add_ramp("tolex", "#1a1a1c")
add_ramp("tt_body", "#9a9c9f", light=1.15)      # the turntables' silver plinth (the US SL-1200MK2's finish)
add_ramp("felt", "#151517")
add_ramp("vinyl", "#101012", light=1.4)
add_ramp("label_a", "#b0392e")
add_ramp("label_b", "#2d4f93")
add_ramp("mixer", "#222225", light=1.3)
add_ramp("pad_rubber", "#6a6a6e", light=1.2)
add_ramp("rec_red", "#a3241c", light=1.2)
add_ramp("strobe_dot", "#c8c9cc", light=1.1)
add_ramp("label_ink", "#e8e2d2", light=1.0)
add_ramp("mx_grey", "#3a3c40", light=1.25)
add_ramp("arm_grey", "#4c4f55", light=1.3)            # the tonearm: dark like the real one, light enough to read over the record

W, H = 720, 332
TT = ((10, "A"), (474, "B"))         # the turntables' left edges
TT_W, TT_H = 236, 226
M0, M_W = 254, 212                   # the mixer
LIP_Y = 246                          # the case's front lip
CH_NAMES = ("DRUMS", "DREAM", "ELECTRO", "LOFI")
CH_NEED = (2, 4, 6, 8)
CH_KEYS = ("ABC", "ABCD", "ABCD", "ABCD")
MOD_LOOP = ("Drumbeats", "Dreamscape", "Electrobeats", "Lofi")
DRUMS = (("KICK", "Kick"), ("E KICK", "Electric Kick"), ("SAFARI", "Safari Kick"), ("SNARE", "Snare"),
         ("E SNARE", "Electric Snare"), ("SNAP", "Snap"), ("CLAP", "Clap"), ("OPEN HAT", "Open Hat"))
FX = (("REWIND", "Rewind"), ("WOOSH", "Woosh"), ("IMPACT", "Impact"), ("CROWD", "Crowd"),
      ("WAR", "War"), ("SYNTH", "Synth"), ("AIRHORN", "Airhorn"), ("SIRENS", "Sirens"))
LIGHTS = ("OFF", "DISCO", "JAZZ", "ELEC 1", "ELEC 2", "ELEC 3")
LAMP_ON, LAMP_RED, LAMP_AMB, LED_RED = "#7dff6a", "#ff3a2a", "#ffb43a", "#ff3424"

DEFAULT = dict(arm=(False, False), label_ang=(0.0, 0.0), speed=0, fail=False, fader=(False,) * 4,
               bank=None, key=None, meter=(0, 0), mem=0, rec=False, pad=None, light=None, floor=True, song=False)


def strip_x(i): return M0 + 14 + i * 47


def turntable(p, x0, y0, side, st):
    d = p.d
    body = Mask(W, H).rrect(x0, y0, TT_W, TT_H, 4).get()
    d.slab(body, Z_FACE + 2.0, "tt_body", bevel=2.2, polish=0.5)
    d.grain_pebble(body, 0.03, seed=11 + x0)
    cx, cy = x0 + 94, y0 + 111
    # the platter: aluminium rim with its strobe dots, the felt slipmat, the record
    d.slab(disc(d, cx, cy, 85), Z_FACE + 3.2, "alu", bevel=1.6, polish=0.9)
    ang = np.degrees(np.arctan2(d.YY + 0.5 - cy, d.XX + 0.5 - cx)) % 360
    rr = np.hypot(d.XX + 0.5 - cx, d.YY + 0.5 - cy)
    for r0, step, off in ((82.0, 3.4, 0.0), (79.2, 3.4, 1.7)):
        dots = (rr >= r0 - 0.9) & (rr <= r0 + 0.9) & (((ang + off) % step) < 1.3)
        d.paint(dots, "strobe_dot", flatlight=True)
    d.slab(disc(d, cx, cy, 77), Z_FACE + 3.6, "felt", bevel=0.8, polish=0.1)
    rec = disc(d, cx, cy, 75)
    d.slab(rec, Z_FACE + 4.2, "vinyl", bevel=0.8, polish=1.0)
    grooves = rec & (rr > 24) & ((np.floor(rr) % 3) == 0)
    d.tex[grooves] += 0.07
    for rb in (38, 53, 66):                                   # the tracks' gaps
        d.tex[rec & (rr >= rb) & (rr < rb + 1.2)] -= 0.08
    lab = disc(d, cx, cy, 22)
    d.paint(lab, "label_a" if side == "A" else "label_b", polish=0.2, flatlight=True)
    # the label's print turns with the record (the game draws it live)
    la = math.radians(st["label_ang"][0 if side == "A" else 1])
    for dy, t in ((-9, "SIDE " + side), (5, "33")):
        pass
    ca, sa = math.cos(la), math.sin(la)
    bar = line_mask(d, cx + ca * 8, cy + sa * 8, cx + ca * 19, cy + sa * 19, 2.0) & lab
    d.paint(bar, "label_ink", flatlight=True)
    arc = lab & (rr >= 12) & (rr <= 14) & (((ang - math.degrees(la) + 180) % 360) < 60)
    d.paint(arc, "label_ink", flatlight=True)
    d.dome(cx, cy, 2.4, 2.4, Z_FACE + 6.0, "chrome", polish=1.0)
    # the tonearm (the Audio-Technica J arm, at true scale: 12 in. record = r 75): the round base plate with three
    # screws and the lift slot, the bearing yoke, the big counterweight with its dial behind the pivot, the
    # anti-skating dial and the cue lever on the right, the long straight tube with one bend near the end, the ribbed
    # collar, the black headshell with its holes and finger lift; on its rest or on the record
    px_, py_ = x0 + 198, y0 + 46                         # the base plate stands well clear of the platter
    playing = st["arm"][0 if side == "A" else 1]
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
    for ch in "Teknique":                                 # lowercase from running together under its shadow
        nameplate(d, ch, bx, y0 + 5, on=Z_FACE + 2.0, mat="blackp", font="57")
        bx += text_w(ch, "57") + 2
    d.text("TK120", x0 + 66, y0 + 9, "paint_k", flatlight=True)                       # the model number
    d.text("QUARTZ DIRECT DRIVE", x0 + 132, y0 + 215, "paint_k", align="c", flatlight=True)
    # the hits
    p.hit("disc_" + side, cx - 75, cy - 75, 150, 150)
    return cx, cy


def mixer(p, st):
    d = p.d
    x0, y0 = M0, 10
    body = Mask(W, H).rrect(x0, y0, M_W, TT_H, 3).get()
    d.slab(body, Z_FACE + 1.4, "mixer", bevel=1.8, polish=0.5)
    d.grain_brushed(body, 0.05, seed=4)
    for cx_ in (x0, x0 + M_W - 7):                               # the wood cheeks
        ch = Mask(W, H).rrect(cx_, y0, 7, TT_H, 2).get()
        d.slab(ch, Z_FACE + 2.2, "walnut", bevel=1.4, polish=0.45)
        d.grain_wood(ch, scale=1.0, seed=cx_, along="y")
    for (rx, ry) in ((x0 + 13, y0 + TT_H - 6), (x0 + M_W - 14, y0 + TT_H - 6)):
        rivet(d, rx, ry, on=Z_FACE + 1.4)
    nameplate(d, "GEMINO", x0 + 12, y0 + 6, on=Z_FACE + 1.4, font="57")
    d.text("MX-27 PRO MIXER", x0 + M_W - 12, y0 + 8, "paint_w", align="r", flatlight=True)
    # the LED readout: SPEED 0 to 4 (red 0 on a fail)
    win = window(d, x0 + 84, y0 + 20, 44, 30, 1.4, face="ledwin", bezel="chrome", r=1, bezel_t=2, on=Z_FACE + 1.4)
    dx_, dy_ = x0 + 99, y0 + 25
    seg_digit(d, str(st["speed"]), dx_, dy_, 14, 20, LED_RED if not st["fail"] else "#ff2010", off_color="#3a0d0b", t=3)
    d.text("SPEED", x0 + 106, y0 + 52, "paint_w", align="c", flatlight=True)
    # SONG < >, SPEED up and down
    for i, (lab, hid, mod) in enumerate((("<", "song_prev", "RIGHTLEFT"), (">", "song_next", "RIGHTLEFT"))):
        bx = x0 + 22 + i * 26
        d.slab(Mask(W, H).rrect(bx, y0 + 28, 22, 14, 1).get(), 1.8, "blackp", bevel=1.0, polish=0.5, on=Z_FACE + 1.4)
        tri = [(bx + 8, y0 + 35), (bx + 14, y0 + 31), (bx + 14, y0 + 39)] if lab == "<" else [(bx + 14, y0 + 35), (bx + 8, y0 + 31), (bx + 8, y0 + 39)]
        d.paint(Mask(W, H).poly(tri).get(), "paint_w", flatlight=True)
        p.hit(hid, bx, y0 + 28, 22, 14)
    d.text("SONG", x0 + 46, y0 + 46, "paint_w", align="c", flatlight=True)
    if st["song"]:
        d.glow(rbox(d, x0 + 38, y0 + 52, 17, 1), LAMP_AMB)
    for i, (lab, hid) in enumerate((("UP", "speed_up"), ("DOWN", "speed_down"))):
        by = y0 + 20 + i * 16
        d.slab(Mask(W, H).rrect(x0 + 144, by, 30, 13, 1).get(), 1.8, "blackp", bevel=1.0, polish=0.5, on=Z_FACE + 1.4)
        d.text(lab, x0 + 159, by + 4, "paint_w", align="c", flatlight=True)
        p.hit(hid, x0 + 144, by, 30, 13)
    # the twin LED meters, green, amber, red
    for c_, lv in enumerate(st["meter"]):
        mx = x0 + 183 + c_ * 9
        for k in range(9):
            sy = y0 + 51 - k * 4
            seg = rbox(d, mx, sy, 6, 3)
            d.paint(seg, "ledoff", flatlight=True)
            if lv > k:
                d.glow(seg, "#5cff4a" if k < 6 else ("#ffc83a" if k < 8 else "#ff3a2a"))
    d.text("L", x0 + 186, y0 + 56, "paint_w", align="c", flatlight=True)
    d.text("R", x0 + 195, y0 + 56, "paint_w", align="c", flatlight=True)
    # the loop row: STOP, REC with its three memory lamps, CUSTOM
    ly = y0 + 66
    d.paint(rbox(d, x0 + 8, ly - 5, M_W - 16, 1), "paint_kd", flatlight=True)
    d.slab(Mask(W, H).rrect(x0 + 14, ly + 4, 34, 13, 1).get(), 1.8, "blackp", bevel=1.0, polish=0.5, on=Z_FACE + 1.4)
    d.text("STOP", x0 + 31, ly + 8, "paint_w", align="c", flatlight=True)
    p.hit("stop_loop", x0 + 14, ly + 4, 34, 13)
    rcx, rcy = x0 + 82, ly + 11
    d.torus(rcx, rcy, 9, 11.5, 1.4, "chrome", on=Z_FACE + 1.4)
    d.dome(rcx, rcy, 9, 9, 2.4, "rec_red", polish=0.9, on=Z_FACE + 1.4)
    if st["rec"]:
        d.glow(disc(d, rcx, rcy, 6.5), "#ff4a30")
    d.text("REC", rcx, ly + 25, "paint_w", align="c", flatlight=True)
    p.hit("rec_loop", rcx - 11, rcy - 11, 22, 22)
    d.text("MEMORY", x0 + 120, ly + 3, "paint_w", align="c", flatlight=True)
    for i in range(3):
        mx = x0 + 108 + i * 10
        d.dome(mx + 1.5, ly + 14.5, 3, 3, 1.6, "lens", polish=1.0, on=Z_FACE + 1.4)
        if st["mem"] > i:
            d.glow(disc(d, mx + 1.5, ly + 14.5, 2.0), LAMP_AMB)
        d.text(str(i + 1), mx + 2, ly + 20, "paint_w", align="c", flatlight=True)
    d.slab(Mask(W, H).rrect(x0 + 150, ly + 4, 46, 13, 1).get(), 1.8, "blackp", bevel=1.0, polish=0.5, on=Z_FACE + 1.4)
    d.text("CUSTOM", x0 + 173, ly + 8, "paint_w", align="c", flatlight=True)
    p.hit("custom_loop", x0 + 150, ly + 4, 46, 13)
    d.paint(rbox(d, x0 + 8, ly + 32, M_W - 16, 1), "paint_kd", flatlight=True)
    # four channels: bank lamp, the loop keys, the fader (up = the loop mode on), name and the Music level it needs
    for i in range(4):
        sx = strip_x(i)
        top = y0 + 104
        d.text(str(i + 1), sx + 20, top, "paint_w", align="c", flatlight=True)
        d.dome(sx + 32.5, top + 2.5, 2.6, 2.6, 1.4, "lens", polish=1.0, on=Z_FACE + 1.4)
        if st["bank"] == i:
            d.glow(disc(d, sx + 32.5, top + 2.5, 1.8), LAMP_ON)
        keys = CH_KEYS[i]
        for k, ch in enumerate(keys):
            kx = sx + 1 + k * 10
            d.slab(Mask(W, H).rrect(kx, top + 9, 8, 8, 1).get(), 1.6, "alu", bevel=0.9, polish=0.7, on=Z_FACE + 1.4)
            if st["key"] == (i, k):
                d.glow(rbox(d, kx + 2, top + 11, 4, 4), LAMP_ON)
            d.text(ch, kx + 4, top + 19, "paint_w", align="c", flatlight=True)
            p.hit(f"loop_{i}_{ch}", kx, top + 9, 8, 8)
        # the fader
        fx, fy0, fh = sx + 19, top + 30, 54
        d.well(rbox(d, fx, fy0, 3, fh), 1.6, "rubber", bevel=0.6)
        for t in range(0, 11):
            ty = fy0 + 2 + int(t * (fh - 4) / 10)
            d.paint(rbox(d, sx + 10, ty, 3 if t % 5 == 0 else 2, 1), "paint_w", flatlight=True)
        up = st["fader"][i]
        cy_ = fy0 + 2 if up else fy0 + fh - 10
        cap = Mask(W, H).rrect(fx - 6, cy_, 15, 9, 1).get()
        d.slab(cap, 3.2, "blackp", bevel=1.2, polish=0.7, on=Z_FACE + 1.4)
        d.paint(rbox(d, fx - 5, cy_ + 4, 13, 1), "paint_w", flatlight=True)
        p.hit(f"fader_{i}", fx - 7, fy0, 17, fh)
        d.text(CH_NAMES[i], sx + 20, fy0 + fh + 4, "paint_w", align="c", flatlight=True)
        d.text(f"MUSIC {CH_NEED[i]}", sx + 20, fy0 + fh + 11, "paint_c", align="c", flatlight=True)
    # the crossfader (part of the look)
    cfy = y0 + TT_H - 14
    d.well(rbox(d, x0 + 66, cfy, 80, 3), 1.6, "rubber", bevel=0.6)
    d.slab(Mask(W, H).rrect(x0 + 100, cfy - 3, 12, 9, 1).get(), 3.0, "blackp", bevel=1.2, polish=0.7, on=Z_FACE + 1.4)
    d.text("A", x0 + 58, cfy - 1, "paint_w", align="c", flatlight=True)
    d.text("B", x0 + 154, cfy - 1, "paint_w", align="c", flatlight=True)
    # the headphone and mic jacks (part of the look)
    for jx, t in ((x0 + 22, "PHONES"), (x0 + 190, "MIC")):
        d.torus(jx, cfy + 1, 2.5, 4.5, 1.2, "chrome", on=Z_FACE + 1.4)
        d.well(disc(d, jx, cfy + 1, 2.4), 1.5, "hole")


def lip(p, st):
    d = p.d
    lipm = rbox(d, 6, LIP_Y, W - 12, H - LIP_Y - 6)
    d.slab(lipm, Z_FACE + 0.6, "tolex", bevel=1.0, polish=0.3)
    d.grain_pebble(lipm, 0.05, seed=21)

    def bank(x0, title, pads, prefix, pad_on):
        d.slab(Mask(W, H).rrect(x0, LIP_Y + 4, 228, H - LIP_Y - 18, 2).get(), Z_FACE + 1.6, "mixer", bevel=1.4, polish=0.4)
        d.text(title, x0 + 6, LIP_Y + 8, "paint_w", flatlight=True)
        for n, (lab, _) in enumerate(pads):
            r_, c_ = divmod(n, 4)
            px_, py_ = x0 + 8 + c_ * 54, LIP_Y + 16 + r_ * 26
            m = Mask(W, H).rrect(px_, py_, 50, 14, 2).get()
            d.slab(m, 2.2 if pad_on != n else 1.0, "pad_rubber", bevel=1.6, polish=0.25, on=Z_FACE + 1.6)
            if pad_on == n:
                d.glow(Mask(W, H).rrect(px_ + 2, py_ + 2, 46, 10, 1).get(), "#e8a640")
            d.text(lab, px_ + 25, py_ + 16, "paint_w", align="c", flatlight=True)
            p.hit(f"{prefix}_{n}", px_, py_, 50, 14)

    pad = st["pad"]
    bank(14, "BEAT BOX", DRUMS, "drum", pad[1] if pad and pad[0] == "drum" else None)
    bank(W - 14 - 228, "FX", FX, "fx", pad[1] if pad and pad[0] == "fx" else None)
    # the light controller: six rockers, a lamp over each; red lamps when there is no Disco Floor
    x0 = 254
    d.slab(Mask(W, H).rrect(x0, LIP_Y + 4, 212, H - LIP_Y - 18, 2).get(), Z_FACE + 1.6, "mixer", bevel=1.4, polish=0.4)
    d.text("LIGHTS", x0 + 6, LIP_Y + 8, "paint_w", flatlight=True)
    d.text("DISCO FLOOR", x0 + 206, LIP_Y + 8, "paint_w", align="r", flatlight=True)
    d.dome(x0 + 156.5, LIP_Y + 10.5, 2.4, 2.4, 1.4, "lens", polish=1.0, on=Z_FACE + 1.6)
    d.glow(disc(d, x0 + 156.5, LIP_Y + 10.5, 1.6), LAMP_ON if st["floor"] else LAMP_RED)
    for i, t in enumerate(LIGHTS):
        cx = x0 + 16 + i * 26
        d.dome(cx, LIP_Y + 21, 3, 3, 1.6, "lens", polish=1.0, on=Z_FACE + 1.6)
        if not st["floor"]:
            d.glow(disc(d, cx, LIP_Y + 21, 2.0), LAMP_RED)
        elif st["light"] == i:
            d.glow(disc(d, cx, LIP_Y + 21, 2.0), LAMP_ON)
        on = st["light"] == i
        m = Mask(W, H).rrect(cx - 7, LIP_Y + 27, 14, 20, 1).get()
        d.slab(m, 1.0, "blackp", bevel=1.0, polish=0.3, on=Z_FACE + 1.6)
        half = (d.YY < LIP_Y + 37) if on else (d.YY >= LIP_Y + 37)
        d.h[m & half] += 1.6
        d.text(t, cx, LIP_Y + 50, "paint_w", align="c", flatlight=True)
        p.hit(f"light_{i}", cx - 8, LIP_Y + 26, 16, 22)


def booth(**kw):
    st = dict(DEFAULT); st.update(kw)
    p = Plate("dj_booth", W, H, seed=19, title="DJ booth")
    d = p.d
    # the coffin case: black tolex, aluminium edge, ball corners
    case = Mask(W, H).rrect(0, 0, W, H, 4).get()
    d.slab(case, Z_FACE - 0.4, "tolex", bevel=1.0, polish=0.3)
    d.grain_pebble(case, 0.05, seed=2)
    edge = case & ~Mask(W, H).rrect(4, 4, W - 8, H - 8, 2).get()
    d.slab(edge, Z_FACE + 0.8, "alu", bevel=1.2, polish=0.9)
    for (cx, cy) in ((5, 5), (W - 6, 5), (5, H - 6), (W - 6, H - 6)):
        d.dome(cx + 0.5, cy + 0.5, 5.5, 5.5, 3.0, "chrome", polish=1.0)
    for (x, side) in TT:
        turntable(p, x, 10, side, st)
    mixer(p, st)
    lip(p, st)
    import wear as WR
    WR.scuffs(d, WR.mat_mask(d, "tolex"), 0.0015, seed=6, amount=0.05)
    return p


def render(**kw):
    return booth(**kw).d.render(chrome_env="room")


def b64(img):
    buf = io.BytesIO(); img.save(buf, "PNG", optimize=True)
    return base64.b64encode(buf.getvalue()).decode()


def page(out):
    data = json.load(open(os.path.join(out, "booth_data.json")))
    tpl = open(os.path.join(MOCK, "zed_dj_booth_v1_tpl.html"), encoding="utf-8").read()
    html = tpl.replace("/*DATA*/null", json.dumps(data))
    open(os.path.join(MOCK, "zed_dj_booth_v1.html"), "w", encoding="utf-8").write(html)
    print("html KB", len(html) // 1024)


def main():
    out = os.path.join(MOCK, "zed_dj_booth_v1")
    os.makedirs(out, exist_ok=True)
    p0 = booth()
    base = p0.d.render(chrome_env="room")
    base.save(os.path.join(out, "booth_base.png"))
    for w_ in p0.warnings: print("warn:", w_)
    sprites = {}

    def var(name, **kw):
        img = render(**kw)
        sub, at = cut_variant(base, img)
        if sub is not None:
            sprites[name] = {"x": at[0], "y": at[1], "w": sub.size[0], "h": sub.size[1], "png": b64(sub)}

    for s in (0, 1):
        var(f"arm_{s}", arm=(s == 0, s == 1))
        for a in range(1, 8):
            ang = [0.0, 0.0]; ang[s] = a * 45.0
            var(f"label_{s}_{a}", label_ang=tuple(ang))
    for n in range(1, 5): var(f"speed_{n}", speed=n)
    for n in range(1, 10):
        var(f"meterL_{n}", meter=(n, 0)); var(f"meterR_{n}", meter=(0, n))
    var("speed_fail", fail=True)
    var("song", song=True)
    for i in range(4):
        f = [False] * 4; f[i] = True
        var(f"fader_{i}", fader=tuple(f))
        var(f"bank_{i}", bank=i)
        for k in range(len(CH_KEYS[i])):
            var(f"key_{i}_{k}", key=(i, k))
    for m in (1, 2, 3): var(f"mem_{m}", mem=m)
    var("rec", rec=True)
    for n in range(8):
        var(f"pad_drum_{n}", pad=("drum", n))
        var(f"pad_fx_{n}", pad=("fx", n))
    for i in range(6): var(f"light_{i}", light=i)
    var("nofloor", floor=False)
    # the hits with the mod's words
    names = {"disc_A": "Disc Scratch", "disc_B": "Disc Scratch", "song_prev": "Change the song", "song_next": "Change the song",
             "speed_up": "Speed up", "speed_down": "Slow down", "stop_loop": "Stop Loop", "rec_loop": "Record Loop (Requires Music 5)",
             "custom_loop": "Custom Loop"}
    for i in range(4):
        names[f"fader_{i}"] = f"Loop Mode {i + 1} (Requires Music {CH_NEED[i]})"
        for ch in CH_KEYS[i]: names[f"loop_{i}_{ch}"] = f"{MOD_LOOP[i]} {ch}"
    for n, (_, w_) in enumerate(DRUMS): names[f"drum_{n}"] = w_
    for n, (_, w_) in enumerate(FX): names[f"fx_{n}"] = w_
    for i, s_ in enumerate(("None", "disco", "jazz", "electronic 1", "electronic 2", "electronic 3")):
        names[f"light_{i}"] = f"Light Scheme {i + 1}"
    hits = [dict(h, name=names.get(h["id"], h["id"])) for h in p0.hits]
    json.dump(hits, open(os.path.join(out, "hits.json"), "w"), indent=1)
    data = {"W": W, "H": H, "base": b64(base), "sprites": sprites, "hits": hits}
    json.dump(data, open(os.path.join(out, "booth_data.json"), "w"))
    tpl = open(os.path.join(MOCK, "zed_dj_booth_v1_tpl.html"), encoding="utf-8").read()
    html = tpl.replace("/*DATA*/null", json.dumps(data))
    open(os.path.join(MOCK, "zed_dj_booth_v1.html"), "w", encoding="utf-8").write(html)
    print("sprites", len(sprites), "hits", len(hits), "html KB", len(html) // 1024)
    # a still of the busy state for the director
    busy = render(arm=(True, True), speed=2, meter=(7, 6), fader=(True, False, True, False), bank=2, key=(2, 1), mem=2, light=1)
    busy.save(os.path.join(out, "booth_playing.png"))
    busy.resize((W * 2, H * 2), Image.NEAREST).save(os.path.join(out, "booth_playing_2x.png"))


if __name__ == "__main__":
    if sys.argv[1:] == ["page"]: page(os.path.join(MOCK, "zed_dj_booth_v1"))   # the page only, from the last render
    else: main()
