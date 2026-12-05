"""The Workshop page's top picture: a pointer clicks Subscribe, the thumbs-up and Favorite, in turn, on buttons
drawn to look like the item page's own (colors read off the live page, Nov 29 2026; the shapes are drawn here,
not Steam's image files). No captions: just the buttons and the pointer.
Writes 00_subscribe_rate_favorite.gif beside this file.

    python ZeDUI/workshop/description_img/make_subscribe_gif.py                       ZeD-GUI's
    python ZeDUI/workshop/description_img/make_subscribe_gif.py Loadouts OUT.gif      an add-on's (its name in the line)
"""
import math, os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
NAME = sys.argv[1] if len(sys.argv) > 1 else "ZeD-GUI"   # the name in the line under the rating row
W, H = 1000, 170
S = 2   # drawn at twice the size, then scaled down (smooth edges)

BG_TOP = (27, 40, 56)   # the Workshop page's own color (#1b2838): see-through in the GIF, and the edges blend into it there
BG_BOT = (26, 32, 44)
BTN = (17, 29, 42)
ICON = (140, 145, 150)
TEXT = (147, 147, 147)
UP_ON = (62, 112, 148)   # the lit thumbs-up: a blue button with a white thumb (the director's screenshot)
FAV_ON = (52, 112, 186)
FAV_CHECK = (122, 186, 246)   # Favorited: a light blue check over the blue star (the director's screenshot)
SUB_TOP = (164, 208, 7)
SUB_BOT = (83, 105, 4)
SUB_TEXT = (210, 232, 133)
NOTE = (236, 186, 52)   # the line under the rating row: gold, to stand out (Hermit, Dec 4 2026: "gold or yellow or
                        # something that stands out more and bolder")

font = ImageFont.truetype(r"C:\Windows\Fonts\arial.ttf", 26 * S)
font_sub = ImageFont.truetype(r"C:\Windows\Fonts\arial.ttf", 30 * S)
NOTE_ROOM = 470   # the line stays clear of the pointer's resting place (x 520): a long name gets a smaller size


def note_font(text):
    for size in range(28, 17, -1):
        f = ImageFont.truetype(r"C:\Windows\Fonts\arialbd.ttf", size * S)
        if f.getlength(text) <= NOTE_ROOM * S:
            return f
    return f

Y0, Y1 = 50, 114          # the rating row (Steam's 30 px buttons, a bit over twice the size)
UP = (60, Y0, 136, Y1)
DOWN = (146, Y0, 216, Y1)
FAV = (226, Y0, 446, Y1)
SUB = (620, 46, 920, 118)


def sc(b):
    return tuple(v * S for v in b)


def centre(b):
    return ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2)


def background():
    im = Image.new("RGB", (W * S, H * S))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W * S, H * S), fill=BG_TOP)   # (flat: a gradient bands in a GIF's palette)
    return im


# Steam's own thumb (rate_ico_up_tiled.png, read Dec 1 2026), traced on its 16 px grid: the fist with its finger
# lines on the left, the thumb up from the top, the cuff apart on the right. The thumbs-down is the same hand turned
# upside down (flipped top to bottom, not left to right), as on Steam.
FIST = [(5.4, 7), (8, 7), (9.2, 9.6), (10, 11.6), (11.2, 12.8), (12.4, 14.4), (12.8, 17), (12.3, 20), (11.2, 22.6),
        (2.2, 22.6), (1, 20.4), (0, 17), (0, 13.2), (1.4, 12), (6, 12), (5.6, 10)]
CUFF = [(14, 15.8), (16.2, 17.2), (15, 22.8), (12.2, 22.8)]
# each finger line runs out through the knuckles' edge, as on Steam's (Hermit, Dec 1: "not connected to the knuckles")
GROOVES = [((-1, 14.6), (4.6, 14.6)), ((-1, 17.2), (4.8, 17.2)), ((-1, 19.4), (4.8, 19.4))]
TK = 2.15   # Steam's 16 px icon in its 30 px button; ours is 64 px high


def thumb(d, b, up, fill, bg):
    cx, cy = centre(b)

    def at(x, y):
        return ((cx + (x - 8) * TK) * S, (cy + ((y - 15) if up else (15 - y)) * TK) * S)

    for pts in (FIST, CUFF):
        d.polygon([at(x, y) for x, y in pts], fill=fill)
    for a, z in GROOVES:
        d.line([at(*a), at(*z)], fill=bg, width=int(1.1 * TK * S))


def star(d, cx, cy, r, fill):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append(((cx + rr * math.cos(a)) * S, (cy + rr * math.sin(a)) * S))
    d.polygon(pts, fill=fill)


def text_at(d, x, b, t, f, fill):
    asc, desc = f.getmetrics()
    d.text((x * S, centre(b)[1] * S - (asc + desc) / 2 + 2 * S), t, font=f, fill=fill)


def pointer(d, x, y, down):
    if down:
        y += 1
    arrow = [(0, 0), (0, 25), (6, 19), (10, 29), (14, 27), (10, 18), (18, 18)]
    pts = [((x + px * 1.6) * S, (y + py * 1.6) * S) for px, py in arrow]
    d.polygon(pts, fill=(0, 0, 0), outline=(255, 255, 255), width=2 * S)


def dim(c, pressed):
    return tuple(int(v * 0.75) for v in c) if pressed else c


def frame(state, px, py, down, pressed=None):
    im = background()
    d = ImageDraw.Draw(im)

    # thumbs up, thumbs down
    up_bg = dim(UP_ON if state >= 2 else BTN, pressed == "up")
    d.rounded_rectangle(sc(UP), radius=4 * S, fill=up_bg)
    thumb(d, UP, True, (255, 255, 255) if state >= 2 else ICON, up_bg)
    d.rounded_rectangle(sc(DOWN), radius=4 * S, fill=BTN)
    thumb(d, DOWN, False, ICON, BTN)

    # Favorite / Favorited
    d.rounded_rectangle(sc(FAV), radius=4 * S, fill=dim(BTN, pressed == "fav"))
    sx, sy = FAV[0] + 32, centre(FAV)[1]
    star(d, sx, sy, 14, FAV_ON if state >= 3 else ICON)
    if state >= 3:
        ck = [((sx - 9) * S, (sy + 3) * S), ((sx - 3) * S, (sy + 10) * S), ((sx + 11) * S, (sy - 3) * S)]
        d.line(ck, fill=(16, 32, 54), width=8 * S, joint="curve")
        d.line(ck, fill=FAV_CHECK, width=4 * S, joint="curve")
    text_at(d, FAV[0] + 58, FAV, "Favorited" if state >= 3 else "Favorite", font, TEXT)

    # the line under the rating row (the director, Nov 29; Dec 4 2026: "say this helps others find", gold and bold)
    note = "This helps others find %s." % NAME
    nf = note_font(note)
    nw = d.textlength(note, font=nf)
    cx = max((UP[0] + FAV[2]) / 2, UP[0] - 40 + nw / S / 2)   # (centered under the row; a long line starts near its left)
    d.text((cx * S - nw / 2, (Y1 + 16) * S), note, font=nf, fill=NOTE)
    # and over the row, in the same gold (Hermit, Dec 4 2026: "and above have it say please rate")
    ask = "Please rate"
    af = note_font(ask)
    aw = d.textlength(ask, font=af)
    asc, desc = af.getmetrics()
    d.text(((UP[0] + FAV[2]) / 2 * S - aw / 2, (Y0 - 10) * S - asc), ask, font=af, fill=NOTE)

    # Subscribe / Subscribed: the green button, lit from the top
    top, bot = SUB_TOP, SUB_BOT
    if pressed == "sub":
        top, bot = dim(top, True), dim(bot, True)
    g = Image.new("RGB", (SUB[2] - SUB[0], SUB[3] - SUB[1]))
    gd = ImageDraw.Draw(g)
    for y in range(g.height):
        t = min(1, max(0, (y / (g.height - 1) - 0.05) / 0.9))
        gd.line([(0, y), (g.width, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bot)))
    g = g.resize((g.width * S, g.height * S))
    mask = Image.new("L", g.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, g.width - 1, g.height - 1), radius=5 * S, fill=255)
    im.paste(g, (SUB[0] * S, SUB[1] * S), mask)
    ix, iy = SUB[0] + 40, centre(SUB)[1]
    if state >= 1:
        d.line([((ix - 10) * S, iy * S), ((ix - 3) * S, (iy + 8) * S), ((ix + 11) * S, (iy - 9) * S)], fill=SUB_TEXT, width=5 * S)
        text_at(d, SUB[0] + 72, SUB, "Subscribed", font_sub, SUB_TEXT)
    else:
        d.line([((ix - 11) * S, iy * S), ((ix + 11) * S, iy * S)], fill=(240, 240, 240), width=6 * S)
        d.line([(ix * S, (iy - 11) * S), (ix * S, (iy + 11) * S)], fill=(240, 240, 240), width=6 * S)
        text_at(d, SUB[0] + 72, SUB, "Subscribe", font_sub, SUB_TEXT)

    pointer(d, px, py, down)
    return im.resize((W, H), Image.LANCZOS)


def ease(t):
    return t * t * (3 - 2 * t)


frames, times = [], []


def add(im, ms):
    frames.append(im)
    times.append(ms)


start = (520, 100)
targets = [("sub", SUB, 1, 70), ("up", UP, 2, 0), ("fav", FAV, 3, 30)]
pos = start
state = 0
add(frame(0, *pos, False), 700)
for key, b, st, dx in targets:
    tx, ty = centre(b)
    tx, ty = tx - 8 + dx, ty - 4
    steps = 16
    for i in range(1, steps + 1):
        t = ease(i / steps)
        add(frame(state, pos[0] + (tx - pos[0]) * t, pos[1] + (ty - pos[1]) * t, False), 40)
    pos = (tx, ty)
    add(frame(state, *pos, True, pressed=key), 160)
    state = st
    add(frame(state, *pos, False), 700)
add(frame(state, *pos, False), 1600)
for i in range(1, 11):
    t = ease(i / 10)
    add(frame(state, pos[0] + (start[0] - pos[0]) * t, pos[1] + (start[1] - pos[1]) * t, False), 40)
add(frame(state, *start, False), 900)

out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, "00_subscribe_rate_favorite.gif")
# one palette for every frame, from a sheet of key frames plus pure black and white (the pointer's own colors)
sheet = Image.new("RGB", (W, H * 4 + 20))
for k, f in enumerate((frames[0], frames[len(frames) // 3], frames[2 * len(frames) // 3], frames[-1])):
    sheet.paste(f, (0, H * k))
ImageDraw.Draw(sheet).rectangle((0, H * 4, W // 2, H * 4 + 20), fill=(0, 0, 0))
ImageDraw.Draw(sheet).rectangle((W // 2, H * 4, W, H * 4 + 20), fill=(255, 255, 255))
for k, c in enumerate((FAV_ON, UP_ON, SUB_TEXT, FAV_CHECK, BG_TOP, NOTE)):   # (the lit colors, so the palette keeps them exactly)
    ImageDraw.Draw(sheet).rectangle((k * 60, H * 4, k * 60 + 59, H * 4 + 20), fill=c)
ref = sheet.quantize(colors=128, method=Image.MEDIANCUT)
pal = [f.quantize(palette=ref, dither=Image.NONE) for f in frames]
# the background is see-through: the palette entry nearest the page color is the GIF's transparent one, and every
# frame is whole and cleared before the next (disposal 2), so the moving pointer leaves no trail
bg = pal[0].getpixel((2, 2))   # (the index the page color itself was given)
assert all(f.getpixel((2, 2)) == bg for f in pal)
pal[0].save(out, save_all=True, append_images=pal[1:], duration=times, loop=0, optimize=False, disposal=2,
            transparency=bg, background=bg)
print(out, len(frames), "frames", os.path.getsize(out) // 1024, "KB")
