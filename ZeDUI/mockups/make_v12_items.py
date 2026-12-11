"""1.2 item extras, mockups (Dec 11 2026): three pictures in ZeD's current look (Light, the teal accent), built on
crops of QA's 4K shots of Dec 11 (~/Zomboid/qa_v12) with the new parts drawn over them at the same scale (1u = 1.75 px).
  v12_item_facts.png    #2: more facts on belt slots and item rows (sharpness or a head's condition under the
                        condition strip, a belt gun's rounds and jam, a radio's battery and lamp, holes on clothing)
  v12_item_marks.png    #4: your own mark on a kind of item (the card's flag chip, the right-click row) and the New
                        tag on things never picked up
  v12_weapon_facts.png  #7: the weapon card's new rows (sharpness, head, noise reach, wear per hit, wear on trees)
Item pictures without a shot to crop (a pistol, a walkie) stand in as ZeD pixel icons.
Run from the repo root."""
import os
from PIL import Image, ImageDraw, ImageFont

QA = os.path.join(os.path.expanduser("~"), "Zomboid", "qa_v12")
FONTS = os.path.join("ZeDUI", "workshop", "gallery", "fonts")
PX = os.path.join("42", "media", "textures", "ZeD", "wheel", "32")
OUT = os.path.join("ZeDUI", "mockups")
U = 1.75   # 4K: px a design unit


def u(n):
    return int(round(n * U))


def sans(n):
    return ImageFont.truetype(os.path.join(FONTS, "FiraSans-SemiBold.ttf"), u(n))


def mono(n):
    return ImageFont.truetype(os.path.join(FONTS, "FiraMono-Regular.ttf"), u(n))


# Light theme, as the shots
ROW_A, ROW_B = (176, 184, 182), (168, 175, 173)
FRAME = (112, 120, 118)
WELL = (190, 196, 194)
DARK = (150, 157, 155)
INK = (22, 26, 25)
DIM = (74, 80, 78)
CAT = (26, 70, 60)
ACCENT = (26, 102, 85)
GOOD, WARN, BAD, INFO = (42, 85, 17), (107, 85, 16), (122, 42, 17), (26, 85, 102)
NEUTRAL = (30, 32, 32)
PAPER = (242, 242, 242)
BLACK = (12, 12, 12)
AMBER = (255, 190, 60)


def shot(run, name):
    return Image.open(os.path.join(QA, run, "v12_%s_%s.png" % (run, name))).convert("RGB")


def pxicon(name, size, color):
    im = Image.open(os.path.join(PX, "zw_%s.png" % name)).convert("RGBA").resize((size, size), Image.NEAREST)
    solid = Image.new("RGBA", im.size, color + (255,))
    solid.putalpha(im.getchannel("A"))
    return solid


def strip(d, x, y, w, h, n, k, color):
    """the framed segmented strip (ZeD.Atoms.drawSegFill)"""
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=WELL)
    f = 2
    iw = w - 2 * f
    g = 2
    cw = (iw - (n - 1) * g) / n
    for i in range(n):
        cx = x + f + i * (cw + g)
        d.rectangle([int(cx), y + f, int(cx + cw) - 1, y + h - f - 1], fill=color if i < k else DARK)
    d.rectangle([x, y, x + w - 1, y + h - 1], outline=FRAME, width=2)


def status(f):
    k = 0 if f <= 0 else (5 if f >= 1 else max(1, -(-int(f * 50) // 10)))
    c = GOOD if k >= 4 else (WARN if k >= 2 else BAD)
    return k, c


def tag(d, x, y, text, mark, font=None, color=DIM):
    """ZeD.Molecules.drawTag: a status square, then the word"""
    font = font or mono(11)
    q = u(6)
    d.rectangle([x, y - q // 2, x + q - 1, y + q - q // 2 - 1], fill=mark)
    d.text((x + q + u(4), y), text, font=font, fill=color, anchor="lm")
    return x + q + u(4) + d.textlength(text, font=font)


def bold(d, xy, text, font, fill, anchor="la"):
    d.text(xy, text, font=font, fill=fill, anchor=anchor)
    d.text((xy[0] + 1, xy[1]), text, font=font, fill=fill, anchor=anchor)


# ---------------------------------------------------------------------------
# #2: item facts
# ---------------------------------------------------------------------------
def icon_crops():
    none = shot("none", "lists").crop((1130, 0, 1930, 700))
    eq = shot("guns", "c_equip").crop((290, 0, 1200, 700))
    return {
        "apple": none.crop((80, 148, 126, 194)),
        "hammer": none.crop((80, 413, 126, 459)),
        "knife": none.crop((80, 572, 126, 618)),
        "watch": none.crop((80, 466, 126, 512)),
        "jacket": eq.crop((80, 345, 126, 391)),
    }


def keyed(im, bg):
    """an icon crop with its row's background taken out"""
    im = im.convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            if abs(p[0] - bg[0]) + abs(p[1] - bg[1]) + abs(p[2] - bg[2]) < 14:
                px[x, y] = (0, 0, 0, 0)
    return im


def list_window(rows, title_note=None):
    """the inventory window of the shot, its rows drawn again with the Status (COND) column shown"""
    base = shot("none", "lists").crop((1130, 0, 1930, 700))
    d = ImageDraw.Draw(base)
    x0, x1, top = 67, 693, 110
    # header
    d.rectangle([x0, top, x1, 144], fill=ROW_A)
    f1 = mono(11)
    d.text((138, 127), "Name", font=f1, fill=INK, anchor="lm")
    d.line([138, 136, 138 + d.textlength("Name", font=f1), 136], fill=INK, width=2)
    d.text((356, 127), "Status", font=f1, fill=INK, anchor="lm")
    d.text((470, 127), "Category", font=f1, fill=INK, anchor="lm")
    d.text((657, 127), "Weight", font=f1, fill=INK, anchor="rm")
    d.line([x0, 144, x1, 144], fill=FRAME, width=2)
    y = 145
    for i, r in enumerate(rows):
        bg = ROW_A if i % 2 == 0 else ROW_B
        d.rectangle([x0, y, x1, y + 52], fill=bg)
        cy = y + 26
        if r.get("icon") is not None:
            icn = r["icon"] if r["icon"].mode == "RGBA" else keyed(r["icon"], r["icon"].getpixel((1, 1)))
            base.paste(icn, (80, y + 3), icn)
        room = 346 - 138 - (u(12) + u(6) if r.get("mine") else 0)
        if r.get("tag"):
            room -= u(6) + u(4) + d.textlength(r["tag"][0], font=mono(11)) + u(6)
        name = r["name"]
        while d.textlength(name, font=sans(13)) > room and len(name) > 3:
            name = name[:-4].rstrip() + "..."
        d.text((138, cy), name, font=sans(13), fill=INK, anchor="lm")
        nx = 138 + d.textlength(name, font=sans(13)) + u(6)
        if r.get("mine"):
            fl = pxicon("flag", u(12), ACCENT)
            base.paste(fl, (int(nx), cy - u(6)), fl)
            nx += u(12) + u(6)
        if r.get("tag"):
            t, m = r["tag"]
            nx = tag(d, int(nx), cy, t, m) + u(6)
        # status column: the condition strip, and under it the edge (sharpness or the head)
        if r.get("cond") is not None:
            if r.get("edge") is not None:
                k, c = status(r["cond"])
                strip(d, 356, cy - u(7), 100, u(8), 5, k, c)
                k2, c2 = status(r["edge"])
                strip(d, 356, cy + u(3), 100, u(4), 5, k2, c2)
            elif r.get("fill") is not None:
                strip(d, 356, cy - u(4), 100, u(8), 10, int(r["fill"] * 10), NEUTRAL)
            else:
                k, c = status(r["cond"])
                strip(d, 356, cy - u(4), 100, u(8), 5, k, c)
        cat = r["cat"]
        while d.textlength(cat, font=mono(11)) > 140 and len(cat) > 3:
            cat = cat[:-4].rstrip() + "..."
        bold(d, (470, cy), cat, mono(11), CAT, anchor="lm")
        d.text((657, cy), r["wt"], font=mono(11), fill=INK, anchor="rm")
        y += 53
    d.rectangle([x0, y, x1, 625], fill=ROW_A if len(rows) % 2 == 0 else ROW_B)
    return base


def belt():
    b = shot("guns", "lists").crop((1600, 1990, 2700, 2160))
    d = ImageDraw.Draw(b)
    ic = icon_crops()
    boxes = {1: 65, 2: 161, 3: 404, 4: 500, 5: 596}
    W = 75
    top = 55

    def item_box(n, pic, cond, edge=None, fill=None, count=None, jam=False, lamp=False):
        x = boxes[n]
        keep = b.crop((x, top, x + W, top + 24))              # the key tag and the side mark
        d.rectangle([x + 1, top + 1, x + W - 2, top + W - 2], fill=PAPER)
        stripH, ins = u(8), u(3)
        sy = top + W - ins - stripH
        stop = sy - (u(5) if edge is not None else 0)
        isz = u(24) if edge is not None else u(28)
        pic = pic.resize((isz, isz), Image.NEAREST)
        b.paste(pic, (x + (W - isz) // 2, top + max(2, (stop - top - isz) // 2)), pic)
        if fill is not None:
            strip(d, x + ins, sy, W - 2 * ins, stripH, 10, int(fill * 10), NEUTRAL)
        else:
            k, c = status(cond)
            strip(d, x + ins, sy, W - 2 * ins, stripH, 5, k, c)
        if edge is not None:
            k, c = status(edge)
            strip(d, x + ins, sy - u(5), W - 2 * ins, u(4), 5, k, c)
        if count:
            f = mono(11)
            tw = int(d.textlength(count, font=f)) + u(4)
            d.rectangle([x + W - 2 - tw, sy - u(13), x + W - 3, sy - u(1)], fill=PAPER, outline=BLACK, width=1)
            bold(d, (x + W - 2 - tw // 2 - 1, sy - u(7)), count, f, BLACK, anchor="mm")
        if jam:
            s = u(12)
            d.rectangle([x + W - 4 - s - 4, sy - s - 6, x + W - 4, sy - 2], fill=BAD)
            j = pxicon("unjam", s, PAPER)
            b.paste(j, (x + W - 4 - s - 2, sy - s - 4), j)
        b.paste(keep.crop((0, 0, 26, 24)), (x, top))
        b.paste(keep.crop((W - 26, 0, W, 24)), (x + W - 26, top))
        if lamp:
            q = u(6)
            lx, ly = x + W - q - u(3), top + u(3) + 24
            d.ellipse([lx - 2, ly - 2, lx + q + 1, ly + q + 1], fill=BLACK)
            d.ellipse([lx, ly, lx + q - 1, ly + q - 1], fill=AMBER)

    gun = pxicon("gun", 64, (40, 40, 40))
    walkie = pxicon("walkie", 64, (40, 40, 40))
    item_box(1, keyed(ic["hammer"], ic["hammer"].getpixel((1, 1))), 0.95, edge=0.7)
    item_box(2, gun, 0.9, count="12+1")
    item_box(3, keyed(ic["knife"], ic["knife"].getpixel((1, 1))), 0.8, edge=0.35)
    item_box(4, gun, 0.5, jam=True)
    item_box(5, walkie, 0.9, fill=0.6, lamp=True)
    return b


def caption(d, x, y, lines, f=None):
    f = f or sans(10)
    for ln in lines:
        d.text((x, y), ln, font=f, fill=(225, 225, 225))
        y += u(15)
    return y


def facts():
    ic = icon_crops()
    rows = [
        {"icon": ic["apple"], "name": "Apple (Fresh)", "cat": "Food", "wt": "0.2"},
        {"icon": ic["hammer"], "name": "Claw Hammer", "cat": "Tool / Weapon", "wt": "1.5", "cond": 0.95, "edge": 0.7},
        {"icon": ic["knife"], "name": "Hunting Knife", "cat": "Weapon", "wt": "1.0", "cond": 0.8, "edge": 0.35},
        {"icon": pxicon("gun", 46, (40, 40, 40)), "name": "M9 Pistol", "cat": "Weapon", "wt": "1.0", "cond": 0.9,
         "tag": ("12+1", INFO)},
        {"icon": pxicon("gun", 46, (40, 40, 40)), "name": "M9 Pistol", "cat": "Weapon", "wt": "1.0", "cond": 0.5,
         "tag": ("Jammed", BAD)},
        {"icon": ic["jacket"], "name": "Military Jacket", "cat": "Clothing", "wt": "2.0", "cond": 0.55,
         "tag": ("Holes 2", WARN)},
        {"icon": pxicon("walkie", 46, (40, 40, 40)), "name": "Walkie Talkie", "cat": "Communications", "wt": "0.5",
         "cond": 1, "fill": 0.6},
        {"icon": ic["watch"], "name": "Digital Watch", "cat": "Accessory", "wt": "0.1"},
    ]
    win = list_window(rows)
    bl = belt()
    W = win.width + 40 + bl.width + 40
    out = Image.new("RGB", (W, 820), (38, 40, 40))
    d = ImageDraw.Draw(out)
    caption(d, 20, 14, ["#2 More facts on belt slots and item rows (mockup v1, Light theme, 4K)"], sans(13))
    out.paste(win, (20, 80))
    out.paste(bl, (win.width + 60, 80))
    caption(d, win.width + 60, 280, [
        "Belt, left to right:",
        "1  a hammer: the head's condition in a thin strip over the handle's",
        "2  a pistol on the belt: its rounds, 12 and 1 in the chamber",
        "3  a knife: its sharpness over its condition (low: yellow)",
        "4  a jammed pistol: the jam mark in the danger color",
        "5  a walkie that is on: its lamp, and its battery in the light neutral",
        "",
        "Rows (the Status column shown): a blade's sharpness or a head's",
        "condition under the condition strip; a gun's rounds or Jammed and",
        "a garment's holes as tags after the name (the game's own words);",
        "a radio's battery as its bar. The hover card names each one.",
        "Pictures without a shot (pistol, walkie) stand in as pixel icons.",
    ])
    p = os.path.join(OUT, "v12_item_facts.png")
    out.save(p)
    print(p, out.size)


# ---------------------------------------------------------------------------
# #4: your marks and New
# ---------------------------------------------------------------------------
def card_top(card, marked):
    """the card's mark strip with a fourth chip, the flag (lit: marked)"""
    d = ImageDraw.Draw(card)
    x, y, s = 168 + 41, 186, 38
    d.rectangle([x, y, x + s - 1, y + s - 1], fill=ACCENT if marked else ROW_A, outline=INK, width=2)
    fl = pxicon("flag", u(16), PAPER if marked else INK)
    card.paste(fl, (x + (s - u(16)) // 2, y + (s - u(16)) // 2), fl)
    return card


def marks():
    ic = icon_crops()
    rows = [
        {"icon": ic["apple"], "name": "Apple (Fresh)", "cat": "Food", "wt": "0.2"},
        {"icon": ic["hammer"], "name": "Claw Hammer", "cat": "Tool / Weapon", "wt": "1.5", "mine": True},
        {"icon": ic["knife"], "name": "Hunting Knife", "cat": "Weapon", "wt": "1.0", "tag": ("New", ACCENT)},
        {"icon": ic["jacket"], "name": "Military Jacket", "cat": "Clothing", "wt": "2.0", "mine": True,
         "tag": ("New", ACCENT)},
        {"icon": ic["watch"], "name": "Digital Watch", "cat": "Accessory", "wt": "0.1"},
    ]
    win = list_window(rows)
    card = Image.open(os.path.join(QA, "cards", "v12_cards_card5.png")).convert("RGB").crop((750, 0, 1200, 300))
    dc = ImageDraw.Draw(card)
    dc.rectangle([80, 125, 420, 168], fill=ROW_A)
    dc.text((86, 146), "Claw Hammer", font=sans(13), fill=INK, anchor="lm")
    card_top(card, True)
    # the help band's line while the pointer is on the flag
    dc.rectangle([62, 262, 449, 299], fill=(200, 206, 204))
    dc.text((72, 281), "Your mark on every Claw Hammer, in every list", font=sans(10), fill=INK, anchor="lm")
    out = Image.new("RGB", (win.width + 60 + card.width + 380, 820), (38, 40, 40))
    d = ImageDraw.Draw(out)
    caption(d, 20, 14, ["#4 Your own mark on a kind of item; New on things never picked up (mockup v1)"], sans(13))
    out.paste(win, (20, 80))
    out.paste(card, (win.width + 60, 80))
    # the right-click menu's new row
    mx, my = win.width + 60, 420
    f = sans(11)
    items = ["Equip", "Drop", "Mark", "More"]
    d.rectangle([mx, my, mx + 260, my + len(items) * 42 + 8], fill=(226, 230, 228), outline=INK, width=2)
    for i, t in enumerate(items):
        yy = my + 6 + i * 42
        if t == "Mark":
            d.rectangle([mx + 4, yy, mx + 256, yy + 38], fill=(196, 214, 208))
            fl = pxicon("flag", u(12), INK)
            out.paste(fl, (mx + 14, yy + 9), fl)
        d.text((mx + 50, yy + 19), t, font=f, fill=INK, anchor="lm")
    caption(d, mx + card.width + 20, 90, [
        "Card: a fourth chip, the flag, after",
        "Favorite, No craft and Dispose. Lit:",
        "every thing of this kind wears your",
        "flag in every list (lists, grid, belt",
        "hover). Press again to take it off.",
        "Mouse and pad, as the other chips.",
        "",
        "Right-click: Mark / Unmark, for one",
        "thing or many picked.",
        "",
        "New (ZeD setup, off by default):",
        "kinds this character has never",
        "carried get a New tag. Carried",
        "once (picked up, made, found in a",
        "bag you hold) and it goes.",
        "Kept in the character's save.",
    ])
    p = os.path.join(OUT, "v12_item_marks.png")
    out.save(p)
    print(p, out.size)


# ---------------------------------------------------------------------------
# #7: weapon facts on the card
# ---------------------------------------------------------------------------
def weapon():
    src = Image.open(os.path.join(QA, "cards", "v12_cards_card5.png")).convert("RGB").crop((750, 0, 1200, 720))
    card = Image.new("RGB", (450, 1040), ROW_A)
    card.paste(src.crop((0, 0, 450, 590)), (0, 0))
    d = ImageDraw.Draw(card)
    d.rectangle([62, 125, 420, 168], fill=ROW_A)
    d.text((86, 146), "Hunting Knife", font=sans(13), fill=INK, anchor="lm")
    d.rectangle([62, 250, 420, 315], fill=ROW_A)
    lab, val = sans(13), mono(11)

    def row(y, label, value, mark=None):
        d.text((86, y), label, font=lab, fill=INK, anchor="lm")
        bold(d, (396, y), value, val, INK, anchor="rm")
        if mark:
            w = d.textlength(value, font=val)
            q = u(6)
            d.rectangle([396 - w - u(5) - q, y - q // 2, 396 - w - u(5) - 1, y + q - q // 2 - 1], fill=mark)

    for yy, a, b in ((265, "Kind", "Weapon"), (302, "Weight", "1.0 kg")):
        bold(d, (86, yy), a, mono(11), DIM, anchor="lm")
        d.text((396, yy), b, font=sans(13), fill=INK, anchor="rm")
    d.rectangle([0, 560, 80, 1040], fill=ROW_A)
    d.line([81, 560, 81, 1040], fill=FRAME, width=2)
    # group 3 again, with the new rows
    d.rectangle([62, 595, 420, 1040], fill=ROW_A)
    y = 613
    row(y, "Condition", "8 / 10", GOOD); y += 38
    row(y, "Sharpness", "35%", WARN); y += 38
    row(y, "Ammo", "-"); y += 22
    d.line([86, y, 396, y], fill=FRAME, width=2); y += 22
    row(y, "Noise reach", "3 tiles"); y += 38
    row(y, "Wear per hit", "1 in 17"); y += 38
    row(y, "Wear on trees", "1 in 9"); y += 22
    d.line([86, y, 396, y], fill=FRAME, width=2)
    d.rectangle([423, 230, 449, 1040], fill=ROW_A)
    out = Image.new("RGB", (450 + 40 + 700, 1120), (38, 40, 40))
    od = ImageDraw.Draw(out)
    caption(od, 20, 14, ["#7 More weapon facts on the card (mockup v1)"], sans(13))
    out.paste(card, (20, 70))
    caption(od, 500, 600, [
        "Combat facts: Sharpness (a blade) or Head condition (an axe,",
        "a hammer) under Condition, in the game's own words.",
        "",
        "A new group under Ammo:",
        "Noise reach   how far the swing or the shot is heard, in tiles",
        "Wear per hit  the game's roll to lower the condition: 1 in",
        "              (its chance + your Maintenance and weapon level)",
        "Wear on trees an axe or a blade chopping: the tree roll",
        "              (only on weapons that hurt trees)",
        "",
        "Guns: Noise reach and Wear per shot (no Maintenance).",
    ])
    p = os.path.join(OUT, "v12_weapon_facts.png")
    out.save(p)
    print(p, out.size)


if __name__ == "__main__":
    facts()
    marks()
    weapon()
