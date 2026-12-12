"""1.2 (Dec 12 2026): Better Walkie Talkies (3779480293) on ZeD's belt. The mod draws a small battery on each walkie
in the game's hotbar, which is hidden under ZeD's belt. ZeD's belt already shows a walkie's battery as its strip (ten
cells, ItemMeter "uses") and lights its lamp while it is on; with the mod, the strip takes the mod's colors by its own
limits: green, amber at 20% or less, red at 10% or less (ZeD's status colors). Drawn over QA's 4K game frame
(qa_v12/bind, Light theme) at its own pixels. Writes ZeDUI/mockups/v12_walkie_battery.png."""
import os, glob, math
from PIL import Image, ImageDraw
from zedmock import *

SHOT = sorted(glob.glob(os.path.join(REPO, "..", "..", "qa_v12", "bind", "*.png")))[0]
ICONS = os.environ.get("ZED_ICONS", "")   # the game's walkie icons (pz_unpack.py from UI2.pack)
src = Image.open(SHOT).convert("RGBA")

BOX = 77                                   # a slot at 4K, UI 1.75: 2 px ink rim, paper inside
Y0 = 2044
FRAME, WELL = (112, 120, 118, 255), (184, 192, 190, 255)
INK = (12, 12, 12, 255)                    # Light theme T.text: "uses" today
POS, WARN, DANGER = hx("#2A5511"), hx("#6B5510"), hx("#7A2A11")   # Light theme positive, warning, danger
PAPER = (242, 242, 242, 255)


def find_slots():
    xs, y, run = [], 2080, 0
    for x in range(1600, 2400):
        p = src.getpixel((x, y))[:3]
        if p == (20, 20, 20):
            run += 1
        else:
            if run == 2: xs.append(x - 2)
            run = 0
    out = []
    for a in xs:
        if a + BOX - 2 in xs: out.append(a)
    return out


def walkie_slot(belt, x, f, lit, col, icon):
    """paint a walkie into the slot at belt x (local coordinates): the picture, the strip, the lamp"""
    d = ImageDraw.Draw(belt)
    by = Y0 - TOP
    d.rectangle([x + 2, by + 22, x + BOX - 3, by + BOX - 3], fill=PAPER)          # clear the slot's word
    ic = Image.open(icon).convert("RGBA").resize((46, 46), Image.BILINEAR)
    belt.paste(ic, (x + (BOX - 46) // 2, by + 10), ic)
    sx, sy, sw, sh = x + 5, by + 58, 67, 14                                       # the framed strip
    d.rectangle([sx, sy, sx + sw - 1, sy + sh - 1], fill=FRAME)
    d.rectangle([sx + 2, sy + 2, sx + sw - 3, sy + sh - 3], fill=WELL)
    n = min(10, math.ceil(f * 10 - 1e-9))
    cx = sx + 2
    for i in range(10):
        w = 5 if i % 2 == 0 else 4
        if i < n: d.rectangle([cx, sy + 2, cx + w - 1, sy + sh - 3], fill=col(f))
        cx += w + 2
    if lit:                                                                       # the lamp: it is on
        lx, ly, r = x + BOX - 13, by + 32, 5
        d.ellipse([lx - r - 2, ly - r - 2, lx + r + 2, ly + r + 2], fill=(20, 20, 20, 255))
        d.ellipse([lx - r, ly - r, lx + r, ly + r], fill=(255, 199, 61, 255))


TOP, BOT, LEFT, RIGHT = 1990, 2160, 1630, 2420
slots = find_slots()
print("slots at", slots)


def belt_with(colfn):
    b = src.crop((LEFT, TOP, RIGHT, BOT))
    icons = ["Item_WalkieTalkieCivilian.png", "Item_WalkieTalkiePolice.png", "Item_WalkieTalkieBudget.png"]
    for (sx, f, lit), ic in zip([(slots[2], 0.8, True), (slots[3], 0.18, False), (slots[4], 0.08, False)], icons):
        walkie_slot(b, sx - LEFT, f, lit, colfn, os.path.join(ICONS, ic))
    return b


today = belt_with(lambda f: INK)
modded = belt_with(lambda f: DANGER if f <= 0.10 else (WARN if f <= 0.20 else POS))

cv = Canvas(1920, 700, (20, 20, 20, 255))
fps(cv)
cv.text("Better Walkie Talkies on ZeD's belt", 40, 40, F4, C["head"])
cv.text("The mod draws a small battery on each walkie in the game's hotbar, which ZeD's belt hides. ZeD's belt already shows a walkie's battery as its strip",
        40, 66, F2, C["text"])
cv.text("and lights its lamp while it is on. With the mod, the strip takes the mod's colors by its own limits. The mod's low battery beeps already work as they are.",
        40, 86, F2, C["text"])

y = 130
for label, b in (("Today (and without the mod): ten cells in the ink, whatever is left", today),
                 ("With Better Walkie Talkies: green, amber at 20% or less, red at 10% or less", modded)):
    cv.text(label, 40, y, F2, C["text"])
    lay = cv.layer(); lay.paste(b, (40, y + 22)); cv.over(lay)
    z = b.crop((slots[2] - LEFT - 10, 40, slots[4] - LEFT + BOX + 10, 140))
    z = z.resize((z.width * 2, z.height * 2), Image.NEAREST)
    lay = cv.layer(); lay.paste(z, (1000, y + 22)); cv.over(lay)
    y += 22 + 170 + 70

cv.text("Slots 3 to 5: a walkie at 80% (on: the lamp), one at 18%, one at 8%. On the right, the same slots at twice the size.", 40, y, F2, C["dim"])
cv.save(os.path.join(REPO, "ZeDUI", "mockups", "v12_walkie_battery.png"))
print("ok")
