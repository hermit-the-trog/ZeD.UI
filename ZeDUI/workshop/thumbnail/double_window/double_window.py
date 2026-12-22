"""Double Window, the Workshop cover (Hermit, Dec 22 2026): a 1980s gum wrapper opened flat, with its two box creases. The
twins are the two windows. They stand on the wrapper's own lime and switch between two of their real tabs each: Info and
Skills, Maps and Crafting. Printed in the pack's three inks (red, dark green, white), laid out from his photo of a real pack.
The map is the game's own West Point; the tab icons are the game's own tabs, redrawn on a 14 x 14 grid in one color.
512 px art shown at 1024, one loop of about 10 seconds, under Steam's 1 MB.

Usage: python west_point_map.py <folder>, once (it reads the game's own map files and writes west_point_map.pkl there)
       python double_window.py <folder> (it reads that and tab_icons.txt, and writes double_window_1024.png and the loop)"""
import sys, os, random, pickle
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
OUT, HERE = sys.argv[1], os.path.dirname(os.path.abspath(__file__))
S, K, Q = 512, 2, 4
LIME, LIME_A, LIME_B, SHINE = (190, 218, 54), (194, 222, 60), (185, 213, 50), (240, 250, 170)
RED, INKG, WHT = (156, 10, 26), (18, 66, 34), (252, 252, 246)
F = "C:/Windows/Fonts/"

def put(img, m, x, y, c): img.paste(Image.new("RGB", m.size, c), (int(x), int(y)), m)
def shape(points):
    m = Image.new("L", (S * Q, S * Q), 0); ImageDraw.Draw(m).polygon([(x * Q, y * Q) for x, y in points], fill=255)
    return m.resize((S, S), Image.BOX).point(lambda v: 255 if v > 127 else 0)
def lettering(text, w, h, track=0, fat=0, name="GOTHICB.TTF", var=None):
    f = ImageFont.truetype(F + name, 200)
    if var: f.set_variation_by_name(var)
    x, im = 60, Image.new("L", (7000, 420), 0); d = ImageDraw.Draw(im)
    for ch in text: d.text((x, 60), ch, font=f, fill=255); x += d.textlength(ch, font=f) + track
    if fat: im = im.filter(ImageFilter.MaxFilter(fat))
    im = im.crop(im.getbbox())
    if not h: h = im.height * w / im.width
    return im.resize((int(w), int(h)), Image.LANCZOS).point(lambda v: 255 if v > 118 else 0)
def center(img, m, cx, y, c): put(img, m, round(cx - m.width / 2), y, c)

def paper(): return Image.new("RGB", (S, S), LIME)

def arrow(img, x0, x1, cy, sh, hh, hl):
    def curve(xt, xb, sg):
        a, b = xt + (xb - xt) * 0.60, cy + sg * hh * 0.22
        return [((1 - t) ** 2 * xt + 2 * t * (1 - t) * a + t * t * xb, (1 - t) ** 2 * cy + 2 * t * (1 - t) * b + t * t * (cy + sg * hh)) for t in [i / 16 for i in range(17)]]
    p = curve(x0, x0 + hl, -1) + [(x0 + hl, cy - sh), (x1 - hl, cy - sh)] + curve(x1, x1 - hl, -1)[::-1]
    p += curve(x1, x1 - hl, 1) + [(x1 - hl, cy + sh), (x0 + hl, cy + sh)] + curve(x0, x0 + hl, 1)[::-1]
    put(img, shape(p), 0, 0, INKG)

def tear(img, ac, k=1.0):
    for i in range(-1, int(S / (40 * k)) + 2):
        t = -14 * k + i * 40 * k
        put(img, shape([(ac, t), (ac + 12 * k, t + 16 * k), (ac + 6 * k, t + 16 * k), (ac + 6 * k, t + 35 * k), (ac - 6 * k, t + 35 * k),
                        (ac - 6 * k, t + 16 * k), (ac - 12 * k, t + 16 * k)]), 0, 0, RED)

def lockup(img, x0, x1, cy, sh, hh, hl, cap, top_h, bot_h):
    arrow(img, x0, x1, cy, sh, hh, hl); mid = (x0 + x1) / 2; w = x1 - x0 - 2 * hl + hl * 0.46
    a, b = lettering("DOUBLE", w * 0.455, cap, 4, 13), lettering("WINDOW", w * 0.505, cap, 4, 13)
    put(img, a, round(mid - w / 2), cy - cap // 2, WHT); put(img, b, round(mid + w / 2) - b.width, cy - cap // 2, WHT)
    span = x1 - x0 - 2 * hl - hl * 0.3
    center(img, lettering("ZERODAY", span, top_h, 110, 11), mid, cy - sh - top_h - round(top_h * .26), RED)
    center(img, lettering("USER INTERFACE", span, bot_h, 26, 9), mid, cy + sh + round(bot_h * .36), RED)

# ---- the two windows, laid out as the game shows them ----------------------------------------------------
# Character: tabs, the Info tab's license, the inventory, the bags. World: the bags, the ground, the map, tabs.
INK2, INK3, SKIN = (30, 88, 48), (112, 146, 52), (240, 196, 160)
def label(img, text, x, y, h, c, right=False, var="SemiBold SemiCondensed"):
    f = ImageFont.truetype(F + "bahnschrift.ttf", 200); f.set_variation_by_name(var)
    im = Image.new("L", (4000, 320), 0); d = ImageDraw.Draw(im); d.text((40, 30), text, font=f, fill=255)
    t = ImageDraw.Draw(Image.new("L", (9, 9))).textbbox((40, 30), "H", font=f); k = h / (t[3] - t[1])
    bb = im.getbbox(); im = im.crop((bb[0], t[1] - 60, bb[2], t[3] + 60))
    im = im.resize((max(1, round(im.width * k)), round(im.height * k)), Image.LANCZOS).point(lambda v: 255 if v > 105 else 0)
    put(img, im, x - im.width if right else x, y - round(60 * k), c)

def item(d, kind, x, y):
    """Things in a list, 13 px square."""
    P, W, R_ = LIME, WHT, (196, 32, 44); r = lambda a, b, c, e, f: d.rectangle([x + a, y + b, x + c, y + e], fill=f)
    if kind == "apple": d.ellipse([x + 1, y + 3, x + 11, y + 12], fill=R_); r(6, 0, 7, 3, P); r(8, 1, 10, 2, P); r(3, 5, 4, 7, W)
    elif kind == "book": r(1, 1, 11, 11, R_); r(3, 3, 9, 4, W); r(1, 10, 11, 11, W)
    elif kind == "hammer": d.line([x + 2, y + 11, x + 8, y + 4], fill=P, width=2); d.polygon([(x + 4, y + 1), (x + 7, y), (x + 12, y + 5), (x + 10, y + 7)], fill=W)
    elif kind == "bat": d.line([x + 1, y + 11, x + 11, y + 1], fill=P, width=3); d.line([x + 1, y + 11, x + 4, y + 8], fill=R_, width=3)
    elif kind == "ammo": r(1, 5, 11, 11, P); r(2, 1, 3, 4, W); r(5, 1, 6, 4, W); r(8, 1, 9, 4, W); r(3, 7, 9, 9, R_)
    elif kind == "aid": r(1, 2, 11, 11, W); r(5, 4, 7, 9, R_); r(3, 6, 9, 7, R_)
    elif kind == "can": r(2, 1, 10, 11, W); r(2, 4, 10, 8, R_)
    elif kind == "gas": r(1, 3, 10, 12, R_); r(3, 0, 7, 1, R_); r(9, 0, 11, 3, R_); r(3, 6, 8, 9, W)
    elif kind == "axe": d.line([x + 2, y + 12, x + 8, y + 2], fill=P, width=2); d.polygon([(x + 6, y), (x + 12, y + 2), (x + 11, y + 7), (x + 6, y + 4)], fill=R_)
    elif kind == "light": r(0, 5, 7, 8, P); r(8, 3, 10, 10, W); r(3, 5, 4, 6, R_)
    elif kind == "nails": r(2, 4, 10, 12, P); r(4, 1, 5, 4, W); r(7, 0, 8, 4, W); r(4, 7, 8, 9, INKG)
    elif kind == "spear": d.line([x + 1, y + 12, x + 9, y + 3], fill=P, width=2); d.polygon([(x + 8, y + 1), (x + 12, y), (x + 11, y + 5)], fill=W)
    elif kind == "fire": d.line([x, y + 12, x + 12, y + 9], fill=(190, 140, 84), width=2); d.line([x, y + 9, x + 12, y + 12], fill=(190, 140, 84), width=2); d.polygon([(x + 6, y - 1), (x + 9, y + 3), (x + 10, y + 7), (x + 8, y + 9), (x + 4, y + 9), (x + 2, y + 6), (x + 4, y + 4)], fill=R_); d.polygon([(x + 6, y + 4), (x + 8, y + 7), (x + 7, y + 9), (x + 5, y + 9), (x + 4, y + 7)], fill=P)
    elif kind == "splint": r(2, 0, 4, 12, (190, 140, 84)); r(8, 0, 10, 12, (190, 140, 84)); r(1, 3, 11, 4, W); r(1, 8, 11, 9, W)
    elif kind == "cloth": d.polygon([(x + 1, y + 3), (x + 4, y + 1), (x + 8, y + 1), (x + 12, y + 3), (x + 10, y + 6), (x + 9, y + 5), (x + 9, y + 12), (x + 3, y + 12), (x + 3, y + 5), (x + 2, y + 6)], fill=W); d.line([x + 6, y + 5, x + 5, y + 8, x + 7, y + 12], fill=R_)
    elif kind == "rope": d.ellipse([x + 1, y + 1, x + 11, y + 11], outline=W, width=3); d.line([x + 8, y + 9, x + 12, y + 12], fill=W, width=2); d.arc([x + 1, y + 1, x + 11, y + 11], 200, 250, fill=P, width=3)
    elif kind == "bandage": r(1, 3, 9, 11, W); d.ellipse([x + 7, y + 2, x + 12, y + 12], fill=W, outline=P); r(3, 6, 5, 8, R_)
    elif kind == "bottle": r(4, 0, 7, 2, R_); r(3, 3, 8, 12, W); r(3, 6, 8, 9, P)

def frame_(img, x, y, w, h, title, tab):
    d = ImageDraw.Draw(img)
    d.rectangle([x - 2, y - 2, x + w + 1, y + h + 1], fill=LIME); d.rectangle([x, y, x + w - 1, y + h - 1], fill=INKG)
    d.rectangle([x, y + 16, x + w - 1, y + 16], fill=LIME)
    for bx in (x + 5, x + w - 14): d.rectangle([bx, y + 4, bx + 8, y + 12], outline=LIME)
    d.line([x + 7, y + 6, x + 11, y + 10], fill=LIME); d.line([x + 11, y + 6, x + 7, y + 10], fill=LIME)
    for q in (6, 8, 10): d.line([x + w - 12, y + q, x + w - 8, y + q], fill=LIME)
    label(img, title, x + 18, y + 4, 9, WHT, var="Bold SemiCondensed")
    f = ImageFont.truetype(F + "bahnschrift.ttf", 40); f.set_variation_by_name("Bold SemiCondensed"); px = x + 18 + TITLE_W[title]
    d.line([px, y + 8, px + 4, y + 8], fill=LIME); d.line([px + 2, y + 6, px + 2, y + 10], fill=LIME); label(img, tab, px + 9, y + 4, 9, WHT, var="Bold SemiCondensed")

TITLE_W = {"Rob Zomboid": 67, "Ground": 39}
# The tab icons in one color, drawn pixel by pixel on a 14 x 14 grid after the game's own tabs (tab_icons.txt). They sit
# straight on the window, with no square of their own; only the open tab has one, in the wrapper's lime.
def icons(path):
    T, cur = {}, None
    for r in open(path, encoding="utf-8").read().split("\n")[1:]:
        r = r.strip()
        if not r: cur = None
        elif cur is None: cur = r; T[cur] = []
        else: T[cur].append(r)
    for n, g in T.items(): assert len(g) == 14 and all(len(r) == 14 and set(r) <= set("#.") for r in g), n
    return T
ICONS = icons(os.path.join(HERE, "tab_icons.txt"))
def strip(img, x, y, kinds, on):
    """A column of the game's own tabs, in the game's own order, the open one lit; every icon in one color."""
    d = ImageDraw.Draw(img); px = img.load()
    for i, k in enumerate(kinds):
        yy = y + i * 20; lit = i == on
        if lit: d.rectangle([x, yy, x + 17, yy + 17], fill=LIME)
        for b in range(14):
            for a in range(14):
                if ICONS[k][b][a] == "#": px[x + 2 + a, yy + 2 + b] = INKG if lit else LIME

def skills(img, x, y, w, h):
    """The Skills tab: the level at the left, the name, and a bar of ten at the right."""
    d = ImageDraw.Draw(img); label(img, "Skills", x + 2, y + 5, 10, WHT)
    rows = (("Combat - Melee",), (3, "Axe", 4), (5, "Long Blunt", 7), (2, "Maintenance", 3), ("Crafting",), (4, "Carpentry", 6), (2, "Cooking", 8), (1, "Electrical", 5), (3, "Mechanics", 2))
    top = y + 21; rh = (h - 21) / len(rows); k = 0
    for i, r in enumerate(rows):
        a = round(top + i * rh); b = round(top + (i + 1) * rh) - 1; m = (a + b) // 2
        if len(r) == 1: label(img, r[0], x + 2, m - 3, 9, LIME, var="Bold Condensed"); d.line([x, b, x + w - 1, b], fill=INK3); k = 0; continue
        if k % 2 == 0: d.rectangle([x, a, x + w - 1, b], fill=INK2)
        k += 1; label(img, str(r[0]), x + 3, m - 4, 9, WHT); label(img, r[1], x + 14, m - 4, 9, LIME, var="SemiBold Condensed")
        bx = x + w - 33; d.rectangle([bx, m - 3, bx + 31, m + 3], outline=INK3)
        for q in range(r[2]): d.rectangle([bx + 2 + q * 3, m - 1, bx + 3 + q * 3, m + 1], fill=LIME)

def crafting(img, x, y, w, h):
    """The Crafting tab: the category at the top, what can be made now, and Craft at the foot."""
    d = ImageDraw.Draw(img); d.rectangle([x, y + 1, x + w - 1, y + 16], outline=INK3); label(img, "Category:", x + 5, y + 5, 9, LIME); label(img, "All", x + 53, y + 5, 9, WHT, var="Bold SemiCondensed")
    cx = x + w - 11; d.line([cx, y + 7, cx + 3, y + 10], fill=LIME); d.line([cx + 3, y + 10, cx + 6, y + 7], fill=LIME)
    rows = (("bandage", "Clean Bandage"), ("spear", "Create Spear"), ("fire", "Make Campfire Kit"), ("splint", "Make Splint"), ("cloth", "Rip Clothing"), ("rope", "Tie Sheet Rope")); top = y + 21; foot = y + h - 20; rh = (foot - top) / len(rows)
    for i, (k, name) in enumerate(rows):
        a = round(top + i * rh); b = round(top + (i + 1) * rh) - 1; m = (a + b) // 2
        if i % 2 == 0: d.rectangle([x, a, x + w - 1, b], fill=INK2)
        d.rectangle([x + 3, m - 1, x + 6, m + 2], fill=LIME); item(d, k, x + 11, m - 6); label(img, name, x + 28, m - 4, 9, LIME, var="SemiBold Condensed")
    d.rectangle([x, foot + 4, x + 61, y + h - 1], outline=INK3); label(img, "Show: Ready", x + 5, foot + 8, 9, LIME, var="SemiBold Condensed")
    d.rounded_rectangle([x + w - 44, foot + 3, x + w - 1, y + h - 1], 4, outline=LIME); d.rounded_rectangle([x + w - 42, foot + 5, x + w - 3, y + h - 3], 2, outline=LIME); label(img, "Craft", x + w - 34, foot + 8, 9, WHT, var="Bold SemiCondensed")

def listing(img, x, y, w, h, head, weight, rows):
    d = ImageDraw.Draw(img); label(img, head, x + 4, y + 5, 10, WHT)
    if weight: label(img, weight, x + w - 4, y + 7, 7, LIME, right=True)
    y += 21; n = len(rows); rh = (h - 21) / n
    for i, (k, name) in enumerate(rows):
        a = round(y + i * rh); b = round(y + (i + 1) * rh) - 1
        if i % 2 == 0: d.rectangle([x, a, x + w - 1, b], fill=INK2)
        m = (a + b) // 2; item(d, k, x + 3, m - 6); label(img, name, x + 21, m - 4, 9, LIME)

def license_(img, x, y, w, h):
    d = ImageDraw.Draw(img); d.rounded_rectangle([x, y, x + w - 1, y + h - 1], 5, fill=WHT)
    d.rectangle([x + 3, y + 4, x + w - 4, y + 25], fill=RED)
    label(img, "Kentucky", x + 8, y + 9, 12, WHT, var="Bold")
    # the photo: a survivor in a cap and dark glasses
    px, py, pw, ph = x + 6, y + 31, 50, 60; d.rectangle([px, py, px + pw - 1, py + ph - 1], fill=LIME)
    c = px + 25; r = lambda a, b, e, f, k: d.rectangle([c + a, py + b, c + e, py + f], fill=k)
    d.polygon([(c - 23, py + ph - 1), (c - 19, py + 46), (c - 7, py + 40), (c + 7, py + 40), (c + 19, py + 46), (c + 23, py + ph - 1)], fill=INKG)
    r(-5, 34, 5, 43, (214, 166, 130)); d.ellipse([c - 11, py + 9, c + 11, py + 38], fill=SKIN)
    d.pieslice([c - 13, py + 3, c + 13, py + 31], 180, 360, fill=RED); r(-13, 17, 13, 19, RED); r(-14, 19, 14, 20, INKG); d.rectangle([c - 5, py + 7, c + 5, py + 14], fill=WHT)
    r(-9, 22, -2, 26, INKG); r(2, 22, 9, 26, INKG); r(-2, 22, 2, 23, INKG); r(-3, 32, 3, 33, (150, 70, 60)); r(-12, 20, -11, 28, (96, 60, 34)); r(11, 20, 12, 28, (96, 60, 34))
    d.rectangle([px, py, px + pw - 1, py + ph - 1], outline=INKG)
    # what it says
    fx = px + pw + 6
    for i, (b, hh) in enumerate((("Zomboid", 10), ("Rob", 10), ("Male", 9), ("80 kg", 9))): label(img, b, fx, y + 32 + i * 16, hh, INKG, var="Bold Condensed" if i == 0 else "Bold SemiCondensed")
    rows = (("Hair", "Brown"), ("Weapon", "Bat"), ("Zombies", "332"), ("Survived", "9 days")); top = y + 98; rh = (y + h - 5 - top) / len(rows)
    for i, (a, b) in enumerate(rows):
        yy = round(top + i * rh); d.line([x + 7, yy, x + w - 8, yy], fill=(196, 208, 180)); m = yy + round(rh / 2) - 4
        label(img, a, x + 7, m, 9, RED, var="SemiBold Condensed"); label(img, b, x + w - 7, m, 9, INKG, right=True, var="Bold Condensed")

FINE = []                                  # pictures laid on at full size, after the art is doubled: (picture, x, y)
def survey(img, x, y, w, h):
    """The Maps tab over West Point, drawn from the game's own map data as the Survey map draws it, in the pack's colors."""
    ss = 3; W, H = w * K * ss, h * K * ss; wx, wy = 11585, 6330; k = W / 800
    ground, wood, water, ink = (218, 230, 158), (84, 138, 62), (46, 122, 126), INKG
    m = Image.new("RGB", (W, H), ground); d = ImageDraw.Draw(m)
    feats = pickle.load(open(os.path.join(OUT, "west_point_map.pkl"), "rb"))
    P = lambda r: [((a - wx) * k, (b - wy) * k) for a, b in r]
    def lay(test, c, grow=0):
        for pr, t, rings in feats:
            if test(pr) and len(rings[0]) > 2:
                p = P(rings[0]); d.polygon(p, fill=c)
                if grow: d.line(p + p[:2], fill=c, width=grow, joint="curve")
    lay(lambda p: "natural" in p, wood); lay(lambda p: "water" in p, water)
    lay(lambda p: p.get("highway") == "trail", (186, 128, 62), 3); lay(lambda p: p.get("highway") in ("secondary", "tertiary"), WHT, 3)
    lay(lambda p: "building" in p, ink); lay(lambda p: "railway" in p, ink, 2)
    lay(lambda p: p.get("highway") == "primary", WHT, 16); lay(lambda p: p.get("highway") == "primary", RED, 7)
    m = m.resize((w * K, h * K), Image.BOX); d = ImageDraw.Draw(m)
    def say(text, cx, cy, size, c, halo):
        f = ImageFont.truetype(F + "bahnschrift.ttf", size); f.set_variation_by_name("Bold")
        d.text((cx, cy), text, font=f, fill=c, anchor="mm", stroke_width=2 if halo else 0, stroke_fill=halo)
    q = lambda a, b: ((a - wx) * 224 / 800, (b - wy) * 224 / 800)
    say("Ohio River", *q(11830, 6462), 19, WHT, None); say("West Point", *q(11835, 6885), 19, INKG, WHT); 
    for a, b in ((11646, 7420), (12236, 7010)):
        cx, cy = q(a, b); d.rounded_rectangle([cx - 15, cy - 9, cx + 15, cy + 9], 5, fill=WHT, outline=INKG, width=2); say("31W", cx, cy, 13, INKG, None)
    X, Y = w * K - 96, h * K - 38; d.rectangle([X, Y, X + 87, Y + 29], fill=WHT, outline=INKG, width=2)     # the scale, as the game has it
    for i_ in range(4): d.rectangle([X + 8 + i_ * 14, Y + 7, X + 22 + i_ * 14, Y + 11], fill=INKG if i_ % 2 == 0 else WHT, outline=INKG)
    f = ImageFont.truetype(F + "bahnschrift.ttf", 11); d.text((X + 8, Y + 14), "0", font=f, fill=INKG); d.text((X + 64, Y + 14), "200 m", font=f, fill=INKG, anchor="ra")
    d.polygon([(X + 76, Y + 5), (X + 82, Y + 15), (X + 70, Y + 15)], fill=INKG); d.text((X + 76, Y + 21), "N", font=f, fill=INKG, anchor="mm")
    d.rectangle([0, 0, w * K - 1, h * K - 1], outline=LIME, width=2)
    FINE[:] = [(m, x * K, y * K)]

def character(img, x, y, w, h, tab):
    frame_(img, x, y, w, h, "Rob Zomboid", {"identity": "Info", "skills": "Skills"}[tab]); t = y + 19; b = h - 23
    k = "loot equip health thermal identity journal skills".split(); strip(img, x + 3, t, k, k.index(tab))
    (license_ if tab == "identity" else skills)(img, x + 24, t, 112, b)
    listing(img, x + 140, t, w - 140 - 24, b, "Inventory", "", (("apple", "Apple"), ("bat", "Bat"), ("book", "Book"), ("ammo", "Bullets"), ("aid", "First aid"), ("hammer", "Hammer"), ("bottle", "Water")))
    strip(img, x + w - 21, t, "pocket pack fanny satchel".split(), 0)

def world(img, x, y, w, h, tab):
    frame_(img, x, y, w, h, "Ground", {"maps": "Maps", "craft": "Crafting"}[tab]); t = y + 19; b = h - 23; FINE[:] = []
    strip(img, x + 3, t, ["floor"], 0)
    listing(img, x + 24, t, w - 140 - 24, b, "Ground", "", (("axe", "Axe"), ("can", "Beans"), ("light", "Flashlight"), ("gas", "Gas can"), ("nails", "Nails"), ("bottle", "Soda"), ("book", "Magazine")))
    if tab == "maps": label(img, "Maps", x + w - 136, t + 5, 10, WHT); survey(img, x + w - 136, t + 20, 112, b - 20)
    else: crafting(img, x + w - 136, t, 112, b)
    k = "loot craft build furniture maps forage animals".split(); strip(img, x + w - 21, t, k, k.index(tab))

FOLD1, FOLD2, WIN, WEND = 193, 270, 286, 498          # the two box creases, and where the windows start
def cover_b(ctab, wtab):
    img = paper(); c = 256
    for i in range(-1, 14):                 # the tear strip, across the top
        t = -16 + i * 40
        put(img, shape([(t + 35, 15), (t + 19, 3), (t + 19, 9), (t, 9), (t, 21), (t + 19, 21), (t + 19, 27)]), 0, 0, RED)
    center(img, lettering("DOUBLE YOUR PLEASURE", 480, 26, 20, 9), c, 219, INKG)
    lockup(img, 5, 507, 112, 33, 55, 62, 46, 32, 25)
    character(img, 6, WIN, 248, WEND - WIN, ctab); world(img, 258, WIN, 248, WEND - WIN, wtab)
    return img

def worn():
    """How the paper has lain: light (multiplier) and rubbed-off ink (0..1), both on the 512 grid."""
    r = np.random.default_rng(1985); yy, xx = np.mgrid[0:S, 0:S].astype(float)
    def noise(n, amp):
        a = Image.fromarray((r.random((n, n)) * 255).astype("uint8")).resize((S, S), Image.BICUBIC); return (np.asarray(a, float) / 255 - .5) * 2 * amp
    light = noise(3, .026) + noise(7, .014)
    warp = noise(14, 5.0); rub = np.zeros((S, S)); grain = r.random((S, S))
    # pocket wrinkles: each a soft ridge, light on one side and dark on the other, fading out at its ends
    for _ in range(40):
        cx, cy, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, np.pi); L = r.uniform(28, 120); wd = r.uniform(4, 15); amp = r.uniform(.006, .020)
        t = (xx - cx) * np.cos(a) + (yy - cy) * np.sin(a); d = -(xx - cx) * np.sin(a) + (yy - cy) * np.cos(a) + warp
        end = np.clip(1 - (t / L) ** 2, 0, 1); side = np.where(d > 0, 1, -1) * (1 if np.cos(a) > 0 else -1)
        light += amp * end * side * np.exp(-np.abs(d) / wd)
    # the box's own two creases, straight across: a bright worn ridge, a dark valley beside it, the panel turning away
    for y0, sg in ((FOLD1, 1), (FOLD2, -1)):
        d = yy - (y0 + noise(7, 1.0) + noise(40, .5)); e = d * sg
        light += np.where(e > 0, -.050, .026) * np.exp(-np.abs(d) / 9)
        light += -.13 * ((e > .8) & (e <= 2.4)) + .10 * ((e <= -.6) & (e > -2.0))
        rub += (np.abs(e) <= .9) * np.where(grain > .35, .50, .15)
    light = np.round(light / .010) * .010                    # flat steps, so it stays drawn and not a photo
    return light, np.clip(rub, 0, .85)
LIGHT, RUB = worn()

def up(im):
    im = im.resize((S * K, S * K), Image.NEAREST)
    for m, x, y in FINE: im.paste(m, (x, y))
    a = np.asarray(im, float); big = lambda q: np.repeat(np.repeat(q, K, 0), K, 1)[..., None]
    calm = np.ones((S, S)); calm[WIN:WEND + 1, 6:254] = .45; calm[WIN:WEND + 1, 258:506] = .45          # easier on the windows, so they read
    a = a * (1 + big(LIGHT * calm)); rb = big(RUB * calm); a = a * (1 - rb) + np.array((236, 240, 196.)) * rb
    return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))

def sheen(big, pos):
    """Light sliding over waxed paper: a wide soft band, broken up by the paper's own wrinkles, with no hard edge anywhere."""
    yy, xx = np.mgrid[0:S, 0:S].astype(float)
    rel = LIGHT - np.asarray(Image.fromarray(((LIGHT + .5) * 255).clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(14)), float) / 255 + .5
    d = xx * .88 + yy * .47 - (-210 + 1110 * pos) + rel * 900              # the wrinkles bend the light
    g = np.exp(-(d / 88) ** 2) * .30 + np.exp(-((d + 12) / 34) ** 2) * .13
    g = g * np.clip(1 + rel * 7, .55, 1.5)
    g = np.round(g / .055) * .055
    a = np.asarray(big, float); lum = a.mean(2, keepdims=True) / 255
    q = np.repeat(np.repeat(g, K, 0), K, 1)[..., None] * (.30 + .70 * lum)  # dark ink takes less light than the paper
    return Image.fromarray(np.clip(a + (np.array((255, 255, 232.)) - a) * q, 0, 255).astype("uint8"))

im = lambda a, b: up(cover_b(a, b))
full = im("identity", "maps"); st2 = im("identity", "craft"); st3 = im("skills", "craft"); st4 = im("skills", "maps"); full.save(os.path.join(OUT, "double_window_1024.png"))
N = 22; ease = lambda t: t * t * (3 - 2 * t) * .5 + t * .5
seq = [(full, 900)] + [(sheen(full, ease((i + 1) / (N + 1))), 90) for i in range(N)] + [(full, 1300), (st2, 2000), (st3, 2600), (st4, 1600)]
face = full.crop((70, 668, 172, 794)).resize((408, 504), Image.NEAREST)
mix = Image.new("RGB", (2048, 3720))
for k, i in enumerate((0, 8, 13, 18)): mix.paste(seq[i][0], ((k % 2) * 1024, (k // 2) * 1024))
for k in range(5): mix.paste(face, (k * 409, 2050))
mix.paste(st3.crop((0, 560, 1024, 1024)), (0, 2560)); mix.paste(st2.crop((0, 560, 1024, 1024)), (1024, 2560))
chart = full.crop((740, 652, 966, 1000)).resize((452, 696), Image.NEAREST)          # the map counts extra too: it has the most colors
for k in range(4): mix.paste(chart if k < 3 else face.resize((452, 558), Image.NEAREST), (k * 452, 3024))
mix = mix.crop((0, 0, 1808, 3720)); pal = mix.quantize(255, kmeans=1, dither=Image.Dither.NONE)
idx = [np.asarray(f.quantize(palette=pal, dither=Image.Dither.NONE)) for f, _ in seq]; p = os.path.join(OUT, "double_window_animated.gif")
fr = []                                     # each picture after the first holds only what changed, so the file stays small
for k, a in enumerate(idx):
    q = a if k == 0 else np.where(a == idx[k - 1], 255, a).astype("uint8")
    f = Image.fromarray(q, "P"); f.putpalette((pal.getpalette() + [0] * 768)[:768]); f.info["transparency"] = 255; fr.append(f)
fr[0].save(p, save_all=True, append_images=fr[1:], duration=[t for _, t in seq], loop=0, optimize=False, disposal=1, transparency=255)
print(sum(t for _, t in seq), "ms", os.path.getsize(p), "bytes")
