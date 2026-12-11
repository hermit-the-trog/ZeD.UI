# Mockup: naming a container and a car (1.2, item 14). Built on real game frames (Steam Deck size, 1280x800):
# the new rows and the new name are drawn over them in the menu's own colors. Run: py v12_names_make.py
from PIL import Image, ImageDraw, ImageFont
import os
HOME = os.path.expanduser("~").replace("\\", "/")

SHOTS = HOME + "/Zomboid/Screenshots/"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "v12_names.png")
FS = HOME + "/AppData/Local/Microsoft/Windows/Fonts/FiraSans-Regular.ttf"
FSB = HOME + "/AppData/Local/Microsoft/Windows/Fonts/FiraSansCondensed-SemiBold.ttf"
FM = HOME + "/AppData/Local/Microsoft/Windows/Fonts/FiraMono-Regular.ttf"
body = ImageFont.truetype(FS, 11)
head = ImageFont.truetype(FSB, 14)
mono = ImageFont.truetype(FM, 10)
cap = ImageFont.truetype(FS, 15)
capB = ImageFont.truetype(FSB, 18)

BG = (176, 184, 182)      # the menu's surface (light theme, as in the frames)
EDGE = (112, 120, 118)
INK = (22, 26, 25)
SEP = (140, 148, 146)
HOT = (120, 160, 150)

# the rename glyph ZeD's item menu already uses (cut from a real frame)
storage = Image.open(HOME + "/Zomboid/qa_v12/storage/v12_storage_menu.png").convert("RGB")
glyph = storage.crop((1922, 1561, 1946, 1583)).resize((14, 13), Image.LANCZOS)


def menu_rows(d, img, x, y, w, rows, hot=None):
    """a ZeD context list in the frames' look: 18 px rows, a line between groups"""
    h = 4 + sum(6 if r == "-" else 18 for r in rows) + 4
    d.rectangle([x + 2, y + 2, x + w + 2, y + h + 2], fill=(30, 34, 33))     # hard shadow
    d.rectangle([x, y, x + w, y + h], fill=BG, outline=EDGE)
    cy = y + 4
    for r in rows:
        if r == "-":
            d.line([x + 6, cy + 3, x + w - 6, cy + 3], fill=SEP)
            cy += 6
            continue
        text, sub, icon = r
        if text == hot:
            d.rectangle([x + 1, cy, x + w - 1, cy + 17], fill=HOT)
        if icon:
            img.paste(glyph, (x + 7, cy + 2))
        d.text((x + 26, cy + 2), text, font=body, fill=INK)
        if sub:
            d.text((x + w - 12, cy + 2), ">", font=body, fill=INK)
        cy += 18
    return h


# Panel A: a crate named "Tools", the World window's box menu open on it
a = Image.open(SHOTS + "hell_deck_s1_loot.png").convert("RGB")
d = ImageDraw.Draw(a)
crate = a.crop((648, 117, 668, 137)).resize((16, 16), Image.LANCZOS)
d.rectangle([671, 3, 729, 15], fill=(169, 177, 175))                    # the title: the name given
d.text((673, 3), "Tools", font=mono, fill=INK)
d.rectangle([678, 24, 770, 42], fill=BG)                                # the header: the name given
a.paste(crate, (679, 25))
d.text((699, 24), "Tools", font=head, fill=INK)
menu_rows(d, a, 748, 18, 170, [
    ("Keyboard map", False, False), ("ZeD setup...", False, False), ("Show me around", False, False), "-",
    ("Name this container", False, True), "-",
    ("Theme", True, False), ("Accent", True, False), ("Text size", True, False), ("See-through", True, False),
    ("Style", True, False), ("List columns", True, False), "-",
    ("Reset this window", False, False), ("Save position", False, False)], hot="Name this container")

# Panel B: the car's right-click with the new row; the car already named "Blue Bird"
b = Image.open(SHOTS + "ctxs_deck_04_car_mechanics.png").convert("RGB")
d2 = ImageDraw.Draw(b)
# the menu grows by a line and a row
d2.rectangle([618, 463, 768, 493], fill=BG)
d2.line([618, 405, 618, 493], fill=EDGE)
d2.line([768, 405, 768, 493], fill=EDGE)
d2.line([618, 493, 768, 493], fill=EDGE)
d2.line([624, 465, 762, 465], fill=SEP)
d2.rectangle([619, 469, 767, 486], fill=HOT)
b.paste(glyph, (627, 471))
d2.text((645, 471), "Name this car", font=body, fill=INK)

# Panel C: the name box (ZeD's own small window, as for an item's name), over panel B's frame
c = b.copy()
d3 = ImageDraw.Draw(c)
x, y, w, h = 470, 300, 340, 120
d3.rectangle([x + 3, y + 3, x + w + 3, y + h + 3], fill=(30, 34, 33))
d3.rectangle([x, y, x + w, y + h], fill=BG, outline=EDGE)
for i in range(4, 15, 2):                                                # the striped bar, close box at left
    d3.line([x + 22, y + i, x + w - 6, y + i], fill=(150, 158, 156))
d3.rectangle([x + 5, y + 4, x + 16, y + 15], fill=BG, outline=INK)
d3.text((x + 14, y + 26), "Name this car", font=body, fill=INK)
d3.rectangle([x + 14, y + 44, x + w - 14, y + 64], fill=(214, 220, 218), outline=EDGE)
d3.text((x + 19, y + 47), "Blue Bird", font=body, fill=INK)
d3.line([x + 70, y + 47, x + 70, y + 61], fill=INK)
for bx, label, prim in ((x + w - 150, "Cancel", False), (x + w - 74, "OK", True)):
    d3.rectangle([bx, y + 80, bx + 62, y + 100], fill=(196, 204, 202), outline=INK)
    if prim:
        d3.rectangle([bx - 2, y + 78, bx + 64, y + 102], outline=INK)
    tw = d3.textlength(label, font=mono)
    d3.text((bx + 31 - tw / 2, y + 84), label, font=mono, fill=INK)

# The sheet: three frames at game size, a caption under each
W, H = 1280, 800
pad, capH = 24, 120
sheet = Image.new("RGB", (W * 2 + pad * 3, (H + capH) * 2 + pad * 3), (24, 24, 24))
sd = ImageDraw.Draw(sheet)
captions = [
    (a, "A crate named Tools", "The World window's title and header use the name. The window's menu (the box at the right of the title bar) has Name this container: mouse and controller. Right-clicking the crate's button on the strip still gives the game's own Rename. Saved with the crate, and every player sees it."),
    (b, "The car's right-click: Name this car", "On a car the player has the key to, or whose key is in the ignition (single player: any car). The controller gets the same row in the Vehicle wheel."),
    (c, "The name box", "ZeD's own small window, the same as for an item's name. For a car, an empty name takes the name away. The name then shows on the Vehicle tab, the seat chooser, the dash's heading and the car's right-click heading."),
]
for i, (img, title, text) in enumerate(captions):
    cx = pad + (i % 2) * (W + pad)
    cy = pad + (i // 2) * (H + capH + pad)
    sheet.paste(img, (cx, cy))
    sd.text((cx, cy + H + 10), title, font=capB, fill=(230, 230, 230))
    words, line, ly = text.split(), "", cy + H + 38
    for wd in words:
        t = (line + " " + wd).strip()
        if sd.textlength(t, font=cap) > W:
            sd.text((cx, ly), line, font=cap, fill=(200, 200, 200)); ly += 20; line = wd
        else:
            line = t
    sd.text((cx, ly), line, font=cap, fill=(200, 200, 200))
sheet.save(OUT)
print(OUT, sheet.size)
