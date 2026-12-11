"""Shared drawing for the v12 mockups (Dec 11 2026): ZeD's dark theme with the teal accent, from
42/media/lua/shared/ZeD/Tokens.lua, at game size (1920 x 1080, 1x). PIL only."""
import os, random
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
FONTS = os.path.join(REPO, "ZeDUI", "workshop", "gallery", "fonts")
TEX = os.path.join(REPO, "42", "media", "textures", "ZeD")


def hx(s, a=255):
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


C = dict(
    base=hx("#0C0C0C", 235), surf1=hx("#141414", 235), surf2=hx("#1C1C1C", 235), surf3=hx("#242424", 235),
    surf4=hx("#2C2C2C", 235), border=hx("#202020"), borderS=hx("#383838"),
    text=(218, 218, 218, 255), dim=(161, 161, 161, 166), head=(230, 230, 230, 235),
    accent=hx("#47A18C"), bright=hx("#5CC4AA"), onAccent=hx("#0C0C0C"),
    positive=hx("#7A9A34"), warning=hx("#C49A2A"), danger=hx("#C45A2A"),
)


def font(kind, px):
    name = {"mono": "FiraMono-Regular.ttf", "sans": "FiraSans-SemiBold.ttf"}[kind]
    return ImageFont.truetype(os.path.join(FONTS, name), px)


F1 = font("mono", 11)   # chrome: labels, section heads
F2 = font("sans", 13)   # body
F3 = font("mono", 11)   # data
F4 = font("sans", 15)   # heading
F5 = font("sans", 9)    # micro


class Canvas:
    def __init__(self, w=1920, h=1080, bg=(60, 70, 50, 255)):
        self.im = Image.new("RGBA", (w, h), bg)

    def layer(self):
        return Image.new("RGBA", self.im.size, (0, 0, 0, 0))

    def over(self, lay):
        self.im = Image.alpha_composite(self.im, lay)

    def rect(self, x, y, w, h, c):
        lay = self.layer()
        ImageDraw.Draw(lay).rectangle([x, y, x + w - 1, y + h - 1], fill=c)
        self.over(lay)

    def frame(self, x, y, w, h, c, t=1):
        lay = self.layer()
        d = ImageDraw.Draw(lay)
        for i in range(t):
            d.rectangle([x + i, y + i, x + w - 1 - i, y + h - 1 - i], outline=c)
        self.over(lay)

    def poly(self, pts, fill=None, outline=None):
        lay = self.layer()
        ImageDraw.Draw(lay).polygon(pts, fill=fill, outline=outline)
        self.over(lay)

    def text(self, s, x, y, f, c, anchor="la"):
        lay = self.layer()
        ImageDraw.Draw(lay).text((x, y), s, font=f, fill=c, anchor=anchor)
        self.over(lay)

    def tw(self, s, f):
        return int(ImageDraw.Draw(self.im).textlength(s, font=f))

    def paste(self, path, x, y, scale=1):
        im = Image.open(path).convert("RGBA")
        if scale != 1:
            im = im.resize((int(im.width * scale), int(im.height * scale)), Image.NEAREST)
        lay = self.layer()
        lay.paste(im, (x, y), im)
        self.over(lay)
        return im.size

    def save(self, path):
        self.im.convert("RGB").save(path)


# ---- ZeD parts ----------------------------------------------------------------------------------
def button(cv, x, y, word, primary=False, disabled=False, h=22, sel=False):
    w = cv.tw(word, F2) + 2 * 10
    if primary:
        cv.rect(x, y, w, h, C["accent"])
        cv.frame(x, y, w, h, C["bright"])
        cv.text(word, x + w // 2, y + h // 2, F2, C["onAccent"], "mm")
    else:
        cv.rect(x, y, w, h, C["surf3"])
        if sel:
            cv.rect(x, y, w, h, C["accent"][:3] + (77,))
        cv.frame(x, y, w, h, C["borderS"])
        cv.rect(x + 1, y + h - 2, w - 2, 1, (0, 0, 0, 90))   # the keycap's lower lip
        cv.text(word, x + w // 2, y + h // 2, F2, C["dim"] if disabled else C["text"], "mm")
    return w


def switch(cv, x, y, on, h=22, words=("Off", "On")):
    sw = max(cv.tw(words[0], F2), cv.tw(words[1], F2), 14) + 16
    for i, wd in enumerate(words):
        bx = x + i * (sw + 2)
        sel = (i == 1) == on
        cv.rect(bx, y, sw, h, C["surf3"])
        if sel:
            cv.rect(bx, y, sw, h, C["accent"][:3] + (77,))
        cv.frame(bx, y, sw, h, C["borderS"])
        cv.text(wd, bx + sw // 2, y + h // 2, F2, C["text"] if sel else C["dim"], "mm")
    return 2 * sw + 2


def divider(cv, x, y, w, strong=False):
    cv.rect(x, y, w, 1, C["borderS"] if strong else C["border"])


def dot(cv, x, y, c, s=6):
    cv.rect(x, y, s, s, c)


def fillbar(cv, x, y, w, f, c, h=13, segs=10):
    cv.rect(x, y, w, h, C["base"])
    gap = 3
    sw = (w - (segs - 1) * gap) / segs
    for i in range(segs):
        sx = int(x + i * (sw + gap))
        cv.frame(sx, y, int(sw), h, C["borderS"])
        lit = max(0.0, min(1.0, f * segs - i))
        if lit > 0:
            cv.rect(sx + 2, y + 2, int((sw - 4) * lit), h - 4, c)


def window(cv, x, y, w, h, title):
    cv.rect(x, y, w, h, C["surf1"])
    cv.rect(x, y, w, 24, C["surf2"])
    cv.frame(x + 6, y + 6, 12, 12, C["dim"])
    cv.text(title, x + w // 2, y + 12, F1, C["accent"], "mm")
    divider(cv, x, y + 24, w, True)
    cv.frame(x, y, w, h, C["borderS"])


def helpband(cv, x, y, w, label, text):
    cv.rect(x, y, w, 26, C["surf2"])
    divider(cv, x, y, w, True)
    cv.text(label, x + 8, y + 13, F1, C["accent"], "lm")
    cv.text(text, x + 16 + cv.tw(label, F1), y + 13, F2, C["text"], "lm")


# ---- the world under it --------------------------------------------------------------------------
def iso(tx, ty, ox, oy, tw=32, th=16):
    return ox + (tx - ty) * tw // 2, oy + (tx + ty) * th // 2


def tile_poly(tx, ty, ox, oy, tw=32, th=16):
    cx, cy = iso(tx, ty, ox, oy, tw, th)
    return [(cx, cy - th // 2), (cx + tw // 2, cy), (cx, cy + th // 2), (cx - tw // 2, cy)]


def ground(cv, ox, oy, span=60, seed=7, tw=32, th=16, house=None, road=None):
    """Grass tiles around (ox, oy) as tile 0,0; house = (x1, y1, x2, y2) floor tiles; road = (y1, y2) rows."""
    rnd = random.Random(seed)
    lay = cv.layer()
    d = ImageDraw.Draw(lay)
    for ty in range(-span, span):
        for tx in range(-span, span):
            cx, cy = iso(tx, ty, ox, oy, tw, th)
            if cx < -tw or cx > cv.im.width + tw or cy < -th or cy > cv.im.height + th:
                continue
            g = rnd.randint(-8, 8)
            col = (72 + g, 88 + g, 52 + g, 255)
            if road and road[0] <= ty <= road[1]:
                col = (70 + g // 2, 70 + g // 2, 72 + g // 2, 255)
            if house and house[0] <= tx <= house[2] and house[1] <= ty <= house[3]:
                col = (120 + g // 2, 96 + g // 2, 70 + g // 2, 255)
            d.polygon(tile_poly(tx, ty, ox, oy, tw, th), fill=col)
    cv.over(lay)


def tiles(cv, coords, ox, oy, c, a, tw=32, th=16):
    lay = cv.layer()
    d = ImageDraw.Draw(lay)
    for tx, ty in coords:
        d.polygon(tile_poly(tx, ty, ox, oy, tw, th), fill=c[:3] + (a,))
    cv.over(lay)


def person(cv, x, y, s=1.0):
    """A small survivor standing on screen point (x, y)."""
    cv.rect(int(x - 4 * s), int(y - 30 * s), int(8 * s), int(14 * s), (60, 80, 120, 255))     # jacket
    cv.rect(int(x - 4 * s), int(y - 16 * s), int(3 * s), int(16 * s), (40, 40, 48, 255))      # legs
    cv.rect(int(x + 1 * s), int(y - 16 * s), int(3 * s), int(16 * s), (40, 40, 48, 255))
    cv.rect(int(x - 3 * s), int(y - 38 * s), int(6 * s), int(8 * s), (214, 170, 140, 255))   # head
    cv.rect(int(x - 3 * s), int(y - 39 * s), int(6 * s), int(3 * s), (70, 50, 30, 255))      # hair
    cv.rect(int(x + 4 * s), int(y - 30 * s), int(5 * s), int(12 * s), (90, 70, 40, 255))     # bag


def fps(cv, n=60):
    cv.text("FPS: %d" % n, 8, 6, F3, (230, 230, 230, 255))
