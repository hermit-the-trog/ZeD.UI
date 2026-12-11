# ZeDUI/mockups/make_v12_left10.py
# Mockups for the 1.2 "left ten" pieces (Dec 11 2026): what other mods add, shown in ZeD's own places.
# Drawn from ZeD's own plate art (42/media/textures/ZeD/physpx) and Tokens.lua's Dark theme; the other
# mods' own pictures are stood in for by simple drawings (their art is not copied into the repo).
# Run: py ZeDUI/mockups/make_v12_left10.py   (writes ZeDUI/mockups/v12_*.png)
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PX = os.path.join(ROOT, "42", "media", "textures", "ZeD", "physpx")
FONTS = os.path.join(ROOT, "ZeDUI", "workshop", "gallery", "fonts")
OUT = os.path.join(ROOT, "ZeDUI", "mockups")

# Tokens.lua, Dark
SURF1, SURF2, SURF3 = (20, 20, 20), (28, 28, 28), (36, 36, 36)
BORDER_S = (56, 56, 56)
TEXT, TEXT_DIM, TEXT_HEAD = (218, 218, 218), (161, 161, 161), (230, 230, 230)
ACCENT = (212, 146, 42)
GOOD, WARN, DANGER = (68, 145, 226), (240, 208, 96), (217, 87, 42)

def font(name, size):
    return ImageFont.truetype(os.path.join(FONTS, name), size)

SANS = lambda s: font("FiraSans-SemiBold.ttf", s)
MONO = lambda s: font("FiraMono-Regular.ttf", s)

def plate(name, k):
    im = Image.open(os.path.join(PX, name + ".png")).convert("RGBA")
    return im.resize((im.width * k, im.height * k), Image.NEAREST)

def keycap(d, x, y, w, h, text, f, on=False):
    # System 7 keycap: 1 px frame, a 1 px shadow under and right
    d.rectangle([x + 1, y + 1, x + w, y + h], fill=(0, 0, 0))
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=ACCENT if on else SURF3, outline=BORDER_S)
    tw = d.textlength(text, font=f)
    d.text((x + (w - tw) / 2, y + (h - f.size) / 2 - 1), text, font=f, fill=(12, 12, 12) if on else TEXT)

def caption(d, x, y, text, size=15):
    d.text((x, y), text, font=SANS(size), fill=TEXT_DIM)

def broadcast(w, h, seed=0):
    # a stand-in for a channel's picture: a newsdesk at dusk, low resolution like the mod's 160 x 120 clips
    lo = Image.new("RGB", (160, 120))
    d = ImageDraw.Draw(lo)
    for yy in range(120):
        t = yy / 119
        d.line([(0, yy), (159, yy)], fill=(int(40 + 70 * t), int(60 + 40 * t), int(110 - 30 * t)))
    d.rectangle([0, 82, 159, 119], fill=(70, 48, 30))
    d.rectangle([60, 40, 100, 84], fill=(30, 30, 38))
    d.ellipse([70, 22, 90, 44], fill=(200, 160, 130))
    d.rectangle([0, 104, 159, 119], fill=(150, 20, 20))
    d.rectangle([6, 108, 70, 114], fill=(230, 230, 230))
    return lo.resize((w, h), Image.NEAREST)

def tv_on(name, scr, k, tint=None):
    im = plate(name, k)
    x, y, w, h = [v * k for v in scr]
    d = ImageDraw.Draw(im)
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=(0, 0, 0))
    # the mod's clips are 4:3: fitted keeping their shape, black at the sides of a wide screen
    pw = min(w, h * 4 // 3)
    ph = pw * 3 // 4
    pic = broadcast(pw, ph)
    if tint:
        tr, tg, tb = tint
        pic = Image.eval(pic, lambda v: v)
        r, g, b = pic.split()
        r = r.point(lambda v: v * tr // 255); g = g.point(lambda v: v * tg // 255); b = b.point(lambda v: v * tb // 255)
        pic = Image.merge("RGB", (r, g, b))
    im.paste(pic, (x + (w - pw) // 2, y + (h - ph) // 2))
    return im

def tv_mockup():
    k = 2
    a = tv_on("tv_black", (50, 14, 236, 177), k)
    b = tv_on("tv_widescreen", (18, 14, 300, 169), k)
    c = tv_on("tv_antique", (18, 14, 208, 156), k, tint=(0xa8, 0xc0, 0xa0))
    W = a.width + b.width + c.width + 80
    H = max(a.height, b.height, c.height) + 90
    out = Image.new("RGB", (W, H), SURF1)
    d = ImageDraw.Draw(out)
    d.text((20, 14), "TV and Radio ReInvented: its picture for the channel on ZeD's own sets", font=SANS(20), fill=TEXT_HEAD)
    x = 20
    for im, words in ((a, "ValuTech: the clip fills the 4:3 screen"), (b, "Premium: black at the sides, never stretched"),
                      (c, "Antique: through its green tube")):
        out.paste(im, (x, 54), im)
        caption(d, x, 54 + im.height + 6, words)
        x += im.width + 20
    out.save(os.path.join(OUT, "v12_tv_pictures.png"))

if __name__ == "__main__":
    tv_mockup()
