"""Mockups (1.2, Dec 12 2026): two mods' character creation choices on ZeD's pages.
  v12_one_eyed.png    Mattnetic's One Eyed Trait (3803330427): which eye, under the chosen trait
  v12_body_roll.png   [PZCh]RealismV (3701964565): the rolled body, its type list and Re-roll Body
Drawn at 4K on real frames of ZeD's pages (Dec 9 and Dec 2), in their own colors. Run: py -3 make_v12_creation_mods.py"""
import os
from PIL import Image, ImageDraw, ImageFont

HOME = os.path.expanduser("~").replace("\\", "/")
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..")
SHOTS = HOME + "/Zomboid/Screenshots/"
FONTS = HOME + "/AppData/Local/Microsoft/Windows/Fonts/"
EYE_ICON = os.environ.get("ZED_EYE_ICON", "C:/steamcmd/steamapps/workshop/content/108600/3803330427/mods/OneEyedTrait/42/media/ui/Traits/trait_one_eyed.png")


def ft(n, s): return ImageFont.truetype(FONTS + n, s)


body = ft("FiraSans-Medium.ttf", 23)
mono = ft("FiraMono-Regular.ttf", 20)
monoB = ft("FiraMono-Bold.ttf", 20)
cap = ft("FiraSans-Regular.ttf", 17)
capB = ft("FiraSansCondensed-SemiBold.ttf", 20)


def stretch(im, x0, y0, x1, y1, sx):
    """blank a box with the page's own ground: the pixel column at sx, drawn across"""
    im.paste(im.crop((sx, y0, sx + 1, y1)).resize((x1 - x0, y1 - y0)), (x0, y0))


def key(im, d, x, y, w, h, word, ink, line, wash=None):
    if wash:
        o = Image.new("RGB", (w - 4, h - 4), wash)
        im.paste(Image.blend(im.crop((x + 2, y + 2, x + w - 2, y + h - 2)), o, 0.42), (x + 2, y + 2))
    d.rounded_rectangle([x, y, x + w - 1, y + h - 1], 5, outline=line, width=2)
    d.text((x + w // 2, y + h // 2), word, font=mono, fill=ink, anchor="mm")


# ---- One Eyed: the occupation and traits page ----------------------------------------------------
INK, DIM, LINE, RULE = (38, 44, 43), (84, 94, 92), (106, 117, 114), (140, 151, 148)
ACC, RED = (19, 92, 78), (122, 40, 24)


def traits(pick):
    im = Image.open(SHOTS + "mu308_4k_new_looks.png").convert("RGB")
    stretch(im, 2227, 1001, 2822, 1054, 2600)          # "None yet" and its line
    im.paste(im.crop((2227, 1100, 2822, 1153)), (2227, 1001))
    d = ImageDraw.Draw(im)
    x, y, r = 2227, 1000, 2822
    d.text((x + 14, y + 22), "Negative", font=monoB, fill=INK, anchor="lm")
    d.line([x, y + 45, r, y + 45], fill=RULE, width=2)
    y += 46
    ic = Image.open(EYE_ICON).convert("RGBA").resize((36, 36), Image.NEAREST)
    im.paste(ic, (x + 12, y + 8), ic)
    d.text((x + 62, y + 26), "One-Eyed", font=body, fill=INK, anchor="lm")
    d.text((r - 18, y + 26), "+4", font=body, fill=DIM, anchor="rm")
    d.rectangle([r - 72, y + 20, r - 61, y + 31], fill=RED)
    y += 53
    d.text((x + 62, y + 26), "Missing eye:", font=body, fill=INK, anchor="lm")
    w = 138
    for i, (k, word) in enumerate((("l", "Left eye"), ("r", "Right eye"))):
        bx = r - 18 - (2 - i) * w - (1 - i) * 10
        key(im, d, bx, y + 5, w, 42, word, INK, LINE, (92, 160, 146) if pick == k else None)
    d.line([x, y + 53, r, y + 53], fill=RULE, width=2)
    # the points, the foot's words, Next waiting
    stretch(im, 2664, 308, 2790, 340, 2640)
    d.rectangle([2654, 319, 2664, 329], fill=(38, 98, 40))
    d.text((2780, 324), "12 points", font=mono, fill=INK, anchor="rm")
    stretch(im, 1006, 1624, 1110, 1652, 1300)
    if pick:
        d.text((1012, 1638), "12 points", font=body, fill=INK, anchor="lm")
    else:
        d.text((1012, 1638), "Choose whether the left or right eye is missing before continuing.", font=body, fill=INK, anchor="lm")
        stretch(im, 2722, 1562, 2836, 1614, 2719)
        key(im, d, 2728, 1566, 102, 43, "Next", (132, 143, 140), (140, 150, 147))
    return im


# ---- the looks page ------------------------------------------------------------------------------
TXT, GREY, EDGE, BOX = (205, 208, 206), (150, 156, 153), (56, 60, 58), (29, 32, 31)


def patch(im):
    """an eyepatch on the figure's left eye (the picture's right)"""
    k = 4
    box = (1280, 540, 1400, 640)
    c = im.crop(box).resize((480, 400), Image.LANCZOS)
    d = ImageDraw.Draw(c)
    def p(x, y): return ((x - box[0]) * k, (y - box[1]) * k)
    d.line([p(1378, 600), p(1362, 584), p(1339, 568), p(1330, 563)], fill=(20, 19, 20), width=8)
    d.polygon([p(1346, 583), p(1356, 580), p(1369, 583), p(1370, 596), p(1362, 605), p(1353, 605), p(1346, 597)], fill=(22, 21, 22))
    d.line([p(1348, 585), p(1367, 585)], fill=(48, 46, 47), width=4)
    im.paste(c.resize((120, 100), Image.LANCZOS), box[:2])
    return im


def looks(roll):
    im = Image.open(SHOTS + "tiylk_4k_05_zed_looks.png").convert("RGB")
    if not roll:
        return patch(im)
    L, R, top, bot, add = 1646, 2796, 702, 1524, 112
    moved = im.crop((L, top, R, bot - add))
    ground = im.crop((2780, 642, 2781, 698)).resize((R - L, 56))
    im.paste(moved, (L, top + add))
    im.paste(ground, (L, top)); im.paste(ground, (L, top + 56))
    d = ImageDraw.Draw(im)
    y = top + 4
    d.text((1690, y + 23), "Body Type", font=body, fill=TXT, anchor="lm")
    d.rectangle([2173, y, 2470, y + 41], fill=BOX, outline=EDGE, width=2)
    d.text((2191, y + 21), "Random", font=body, fill=TXT, anchor="lm")
    d.line([2444, y + 18, 2449, y + 23, 2454, y + 18], fill=GREY, width=2)
    key(im, d, 2482, y, 181, 42, "Re-roll Body", TXT, (84, 90, 87))
    y += 56
    d.text((1690, y + 21), "Body: Lean", font=body, fill=TXT, anchor="lm")
    x = 2173
    for s in ("168 cm", "87 kg", "BF 12%", "Muscle 62 kg", "Age 34"):
        d.text((x, y + 21), s, font=mono, fill=TXT, anchor="lm")
        x += d.textlength(s, font=mono) + 30
    return im


def sheet(path, full, notes, crops, notes2):
    W, M = 1968, 24
    H = M + 1080 + 78 + (max(c.height for c in crops) + 78 if crops else 0)
    o = Image.new("RGB", (W, H), (24, 24, 24))
    d = ImageDraw.Draw(o)
    o.paste(full.resize((1920, 1080), Image.LANCZOS), (M, M))
    y = M + 1080 + 12
    d.text((M, y), notes[0], font=capB, fill=(235, 235, 235)); d.text((M, y + 28), notes[1], font=cap, fill=(200, 200, 200))
    y += 68
    x = M
    for c, n in zip(crops, notes2):
        o.paste(c, (x, y))
        d.text((x, y + c.height + 10), n[0], font=capB, fill=(235, 235, 235)); d.text((x, y + c.height + 38), n[1], font=cap, fill=(200, 200, 200))
        x += c.width + 24
    o.save(os.path.join(OUT, path))


if __name__ == "__main__":
    pane = (2216, 984, 2846, 1664)
    sheet("v12_one_eyed.png", traits(None),
          ("One-Eyed taken: which eye is missing (whole screen)", "The choice sits under the trait it belongs to. Next waits until one is picked, and the foot of the window says why."),
          [traits(None).crop(pane), traits("l").crop(pane), looks(False).crop((1010, 372, 1640, 1052))],
          [("Before picking", "Next is dim."), ("Left eye picked", "Next is ready again."), ("The next page", "The figure wears the patch on that eye.")])
    sheet("v12_body_roll.png", looks(True),
          ("RealismV: the rolled body on the Character page (whole screen)", "Two rows under Skin Color. The figure takes the rolled shape."),
          [looks(True).crop((1620, 340, 2850, 1120))],
          [("Close up", "Body Type keeps the roll to one shape (Random, Skinny, Lean, Normal, Overweight or Obese). Re-roll Body rolls again. The line under it is the body the character starts with.")])
