# Mockup: hair and beard pictures in character creation, and more hair colors (1.2, suggestion 15).
# Built on a real frame of ZeD's Character view (3840x2160, shown at 1920x1080); the new rows are drawn in its colors,
# the figures cut from real frames of ZeD's in-game hair list. Run: py v12_hair_pictures_make.py
from PIL import Image, ImageDraw, ImageFont
import os

HOME = os.path.expanduser("~").replace("\\", "/")
HERE = os.path.dirname(os.path.abspath(__file__))
SHOT = HOME + "/Zomboid/Screenshots/zqa_mbs_3840x2160_looks.png"
AV = os.path.join(HERE, "..", "qa", "archive", "hair_avatars")
OUT = os.path.join(HERE, "v12_hair_pictures.png")
FONTS = HOME + "/AppData/Local/Microsoft/Windows/Fonts/"
k = 0.885                                   # ZeD's design unit at this size (a 32-unit row is 28 px)
def px(n): return int(round(n * k))
sans = ImageFont.truetype(FONTS + "FiraSans-Regular.ttf", 13)
small = ImageFont.truetype(FONTS + "FiraSans-Regular.ttf", 11)
mono = ImageFont.truetype(FONTS + "FiraMono-Bold.ttf", 11)
cap = ImageFont.truetype(FONTS + "FiraSans-Regular.ttf", 17)
capB = ImageFont.truetype(FONTS + "FiraSansCondensed-SemiBold.ttf", 20)

BG = (24, 26, 26)          # the rows' ground (dark, see-through over the desk)
SURF3 = (40, 41, 40)       # a figure's frame (T.surf3)
BORDER = (56, 58, 57)      # T.borderS
HEAD = (222, 222, 222)     # T.textHead: the chosen frame
DIM = (150, 150, 150)      # T.textDim: the names under the figures
WASH = (77, 90, 86)        # the focused row's accent wash

base = Image.open(SHOT).convert("RGB").resize((1920, 1080), Image.LANCZOS)

# the figures: every head-and-shoulders frame of the in-game list's pictures
heads = []
im = Image.open(os.path.join(AV, "hair_list.png")).convert("RGB")
for y in (59, 193, 327, 422):
    heads.append(im.crop((40, y + 1, 108, y + 69)))
im = Image.open(os.path.join(AV, "hair_list_female.png")).convert("RGB")
heads.append(im.crop((40, 381, 108, 449)))
heads.append(im.crop((29, 96, 143, 223)))
heads.append(im.crop((181, 96, 295, 223)))
beards = []
im = Image.open(os.path.join(AV, "beard_list.png")).convert("RGB")
for y in (59, 193, 288, 383):
    beards.append(im.crop((40, y + 1, 108, y + 69)))

L, R = 844, 1390            # the row's inner width (label column to the scroll bar)
FW, FH, GAP = px(60), px(68), px(6)
N = 9                       # frames in the strip: the chosen in the middle, four either side


def strip(img, d, y, names, pics, chosen, hot=None, cursor=None):
    """the row's pictures: each the character in that style; the chosen in a 2u frame, the pointer's in a 1u one"""
    x0 = L + 6
    for i in range(N):
        x = x0 + i * (FW + GAP)
        d.rectangle([x, y, x + FW - 1, y + FH - 1], fill=SURF3, outline=BORDER)
        pic = pics[i % len(pics)].resize((FW - 2, FH - 2), Image.LANCZOS)
        img.paste(pic, (x + 1, y + 1))
        if i == chosen:
            d.rectangle([x - 3, y - 3, x + FW + 2, y + FH + 2], outline=HEAD, width=2)
        if i == hot or i == cursor:
            d.rectangle([x - 2, y - 2, x + FW + 1, y + FH + 1], outline=HEAD, width=1)
        t = names[i]
        if d.textlength(t, font=small) > FW:
            while len(t) > 1 and d.textlength(t + "...", font=small) > FW:
                t = t[:-1]
            t = t.rstrip() + "..."
        tw = d.textlength(t, font=small)
        d.text((x + (FW - tw) / 2, y + FH + 3), t, font=small, fill=HEAD if i == chosen else DIM)
    return FH + 3 + 14 + px(8)


def compose(palette=False):
    img = base.copy()
    d = ImageDraw.Draw(img)
    top = 426                                   # under the Hair Type row
    color = base.crop((820, 426, 1400, 510))    # Color and Stubble
    beard = base.crop((820, 510, 1400, 566))    # Beard's head and its Beard Type row
    bstub = base.crop((820, 566, 1400, 592))    # Beard's Stubble
    d.rectangle([820, top, 1398, 766], fill=BG)
    hair_names = ["Bald Spot", "Buzz Cut", "Crew Cut", "Fabian", "Grungey", "Grungey Behind Ears", "Grungey Parted",
                  "Long Center Parting", "Messy"]
    y = top + px(2)
    y += strip(img, d, y, hair_names, heads, 4, hot=6 if not palette else None)
    img.paste(color, (820, y))
    # the More well after the twenty: the game's colors first, then any color
    s, g = 20, 5
    wx, wy = 1086 + 10 * 24.5, y + 33      # (a line of eleven: the well ends the second line)
    wx = int(wx)
    d.rectangle([wx, wy, wx + s, wy + s], fill=SURF3, outline=BORDER)
    if palette:
        d.rectangle([wx - 3, wy - 3, wx + s + 3, wy + s + 3], outline=HEAD, width=1)
    for i in range(3):
        d.rectangle([wx + 5 + i * 4, wy + s // 2, wx + 6 + i * 4, wy + s // 2 + 1], fill=HEAD)
    y += 84
    img.paste(beard, (820, y))
    y += 56
    beard_names = ["None", "Chops", "Mustache", "Goatee", "Honest Abe", "Full", "Long", "Scruffy", "Chin"]
    y += strip(img, d, y + px(2), beard_names, beards, 0, cursor=3 if not palette else None) + px(2)
    img.paste(bstub, (820, y))
    if palette:
        # ZeD's own palette (the clothing tints' 84), opened from the More well
        PAL = [555, 303, 304, 403, 503, 314, 315, 505, 414, 523, 524, 525, 535, 545,
               444, 300, 400, 310, 500, 311, 501, 510, 422, 521, 433, 532, 533, 544,
               333, 420, 330, 430, 431, 530, 341, 442, 443, 543, 451, 550, 553, 554,
               222, 20, 121, 30, 132, 230, 141, 142, 50, 52, 243, 250, 343, 353,
               111, 33, 35, 134, 43, 233, 44, 144, 145, 53, 55, 154, 254, 455,
               0, 2, 3, 4, 5, 103, 113, 125, 224, 225, 325, 235, 345, 445]
        cell = px(20)
        pw, ph = 14 * cell + px(8), 6 * cell + px(8)
        ax, ay = wx + s - pw, wy + s + px(4)
        d.rectangle([ax + 3, ay + 3, ax + pw + 3, ay + ph + 3], fill=(0, 0, 0))
        d.rectangle([ax, ay, ax + pw, ay + ph], fill=(20, 20, 20), outline=BORDER)
        for i, code in enumerate(PAL):
            r, gg, b = code // 100 / 5, (code // 10) % 10 / 5, code % 10 / 5
            cx, cy = ax + px(4) + (i % 14) * cell, ay + px(4) + (i // 14) * cell
            d.rectangle([cx + 1, cy + 1, cx + cell - 2, cy + cell - 2], fill=(int(r * 255), int(gg * 255), int(b * 255)))
            if i == 31:
                d.rectangle([cx, cy, cx + cell - 1, cy + cell - 1], outline=HEAD, width=2)
    return img


W, H = 1920, 1080
a, b = compose(), compose(True)
crop = (640, 140, 1430, 800)                     # the Character view on the monitor
pa, pb = a.crop(crop), b.crop(crop)
cw, chh = pa.size
pad, capH = 24, 150
sheet = Image.new("RGB", (W + pad * 2, H + pad * 3 + capH + chh + capH), (24, 24, 24))
sd = ImageDraw.Draw(sheet)
sheet.paste(a, (pad, pad))


def caption(x, y, title, text, width):
    sd.text((x, y), title, font=capB, fill=(230, 230, 230))
    line, ly = "", y + 30
    for wd in text.split():
        t = (line + " " + wd).strip()
        if sd.textlength(t, font=cap) > width:
            sd.text((x, ly), line, font=cap, fill=(200, 200, 200)); ly += 22; line = wd
        else:
            line = t
    sd.text((x, ly), line, font=cap, fill=(200, 200, 200))


caption(pad, pad + H + 10, "The Character view: hair and beard as pictures (whole screen, 1920x1080)",
        "Under Hair Type and Beard Type, a line of pictures: the character as now, wearing each style, the one in use in the middle "
        "with a 2-unit frame; the pointer's gets a 1-unit frame. A click puts that style on; the line follows it. The mouse wheel over "
        "the line steps through the styles. The controller: left and right on the row step the style, as they do now, and the pictures "
        "follow; A still opens the list of names. After the game's twenty hair colors, one more well (three dots) opens ZeD's palette.", W)
y2 = pad * 2 + H + capH
sheet.paste(pa, (pad, y2))
sheet.paste(pb, (pad * 2 + cw, y2))
caption(pad, y2 + chh + 10, "Close up: the pictures (left), and the More well's palette open (right)",
        "The palette is the one ZeD already shows for clothing tints: 84 colors, the D-pad walks it, A takes a color, B closes it. "
        "A color that is not one of the game's twenty shows in the More well, framed as the one in use.", W)
sheet.save(OUT)
print(OUT, sheet.size)
