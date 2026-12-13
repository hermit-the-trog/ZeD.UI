"""Mockups (1.2, Dec 12 2026), four things for Hermit to pick or turn down:
  v12_pick_menu_pictures.png   Context Menu Icons and its kind: ZeD's pictures first, or the pack's
  v12_pick_craft_output.png    Craft Output Destination and Zone Crafting on the Craft card
  v12_pick_map_place.png       Location Header on the Maps card
  v12_pick_safehouse_vip.png   Safehouse & Faction Manager's VIPs and its Highlight on the Safehouse card
The first three are drawn on real 4K frames of the game; the fourth on ZeD's own drawing of the card
(claim_cards_sim.lua with ZEDQA_SVG=<folder> ZEDQA_SVG_ONLY="1080 Normal": safe-row.svg).
Run: py -3 make_v12_left_picks.py <folder with safe-row.svg>"""
import os, re, sys
from PIL import Image, ImageDraw, ImageFont

HOME = os.path.expanduser("~").replace("\\", "/")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..") + "/"
SHOTS = HOME + "/Zomboid/Screenshots/"
FONTS = HOME + "/AppData/Local/Microsoft/Windows/Fonts/"
PACK = "C:/steamcmd/steamapps/workshop/content/108600/3830018449/mods/BetterContextMenuIcons/42/media/ui/BetterContextMenuIcons/"


def ft(n, s): return ImageFont.truetype(FONTS + n, s)


PAGE, HEAD, SUB = (24, 26, 26), (232, 234, 233), (160, 168, 165)
H1, H2 = ft("FiraSans-SemiBold.ttf", 34), ft("FiraSans-Regular.ttf", 25)


def board(panels, gap=48, top=112):
    """pictures side by side, a title and a line over each"""
    w = sum(p[0].width for p in panels) + gap * (len(panels) + 1)
    h = max(p[0].height for p in panels) + top + gap
    im = Image.new("RGB", (w, h), PAGE)
    d = ImageDraw.Draw(im)
    x = gap
    for p, a, b in panels:
        d.text((x, 24), a, font=H1, fill=HEAD)
        d.text((x, 68), b, font=H2, fill=SUB)
        im.paste(p, (x, top))
        x += p.width + gap
    return im


# ---- the menu --------------------------------------------------------------------------------------
def menu(mod):
    im = Image.open(SHOTS + "ctxs_4k_21_a_hunting_knife_item_.png").convert("RGB")
    if mod:
        # each row's picture is 22 px wide at x 1924; the row's own ground is taken from just left of it
        rows = {727: "Attach", 769: "PlaceItem", 811: "Favorite", 853: "Unwanted", 1080: "EquipPrimary", 1122: "EquipSecondary", 1164: "Drop"}
        for cy, n in rows.items():
            im.paste(im.crop((1910, cy - 18, 1911, cy + 18)).resize((46, 36)), (1911, cy - 18))
            ic = Image.open(PACK + n + ".png").convert("RGBA").resize((32, 32), Image.LANCZOS)
            im.paste(ic, (1920, cy - 16), ic)
    c = im.crop((1890, 646, 2334, 1262))
    return c.resize((c.width * 2, c.height * 2), Image.LANCZOS)


board([(menu(False), "Now", "ZeD's pictures first, the pack's where ZeD has none"),
       (menu(True), "The pack's first", "ZeD's only where the pack has none")]).save(OUT + "v12_pick_menu_pictures.png")

# ---- the craft card --------------------------------------------------------------------------------
INK, LINE, SOFT, ACC = (33, 30, 38), (119, 113, 128), (96, 90, 104), (57, 22, 128)
monoB, body, cap = ft("FiraMono-Bold.ttf", 20), ft("FiraSansCondensed-SemiBold.ttf", 25), ft("FiraSansCondensed-Medium.ttf", 19)


def caret(d, x, y, ink=INK):
    d.line([x - 5, y - 3, x, y + 3, x + 5, y - 3], fill=ink, width=2)


def drop(d, x, y, w, word, h=40):
    d.rectangle([x, y, x + w, y + h], outline=LINE, width=2)
    d.text((x + 12, y + h // 2), word, font=body, fill=INK, anchor="lm")
    caret(d, x + w - 18, y + h // 2)


def tick(d, x, y, word, on):
    d.rectangle([x, y, x + 22, y + 22], outline=ACC if on else LINE, width=2, fill=ACC if on else None)
    if on:
        d.line([x + 6, y + 6, x + 16, y + 16], fill=(230, 226, 236), width=3)
        d.line([x + 16, y + 6, x + 6, y + 16], fill=(230, 226, 236), width=3)
    d.text((x + 36, y + 11), word, font=body, fill=INK, anchor="lm")


def craft(which):
    im = Image.open(SHOTS + "rt_c2.png").convert("RGB")
    d = ImageDraw.Draw(im)
    L, R, y = 3065, 3482, 550                          # the recipe's column, under its Outputs
    if which == "dest":
        # (the mod's own words: Output, Character, Ground, then the bags and the furniture in reach)
        d.text((3111, y + 20), "Output", font=body, fill=INK, anchor="lm")
        drop(d, 3200, y, 268, "Character")
        bx, by, bw = 3200, y + 44, 268
        rows = ("Character", "Ground", "Duffel Bag", "Wooden Crate", "Metal Shelves")
        d.rectangle([bx, by, bx + bw, by + 38 * len(rows) + 4], fill=(196, 192, 203), outline=LINE, width=2)
        for i, r in enumerate(rows):
            if i == 3: d.rectangle([bx + 2, by + 2 + 38 * i, bx + bw - 2, by + 2 + 38 * (i + 1)], fill=(160, 143, 190))
            d.text((bx + 12, by + 21 + 38 * i), r, font=body, fill=INK, anchor="lm")
    else:
        # (the recipe scrolled down, as a long one does: the column moves up under its top edge)
        up = im.crop((L, 382, R, 632 - 100)); bare = im.crop((L, 560, R, 561)).resize((R - L, 632 - 112))
        im.paste(bare, (L, 112)); im.paste(up, (L, 124)); y = 290
        d.line([3080, y + 8, 3086, y + 14, 3092, y + 8], fill=INK, width=2)
        d.text((3096, y + 11), "Zone Crafting", font=monoB, fill=INK, anchor="lm")
        d.line([L, y + 28, R, y + 28], fill=LINE, width=2)
        tick(d, 3111, y + 40, "Enable", True)
        d.text((3111, y + 92), "Output location", font=body, fill=INK, anchor="lm")
        drop(d, 3300, y + 72, 168, "Inventory", 38)
        tick(d, 3111, y + 130, "Drop output if inventory is full", True)
        tick(d, 3111, y + 172, "Show activity messages", True)
    return im.crop((2640, 0, 3560, 800 if which == "dest" else 740))


board([(craft("dest"), "Craft Output Destination", "where finished things go: a list under Outputs"),
       (craft("zone"), "Zone Crafting", "the mod's options, a section of the recipe")]).save(OUT + "v12_pick_craft_output.png")


# ---- the map ---------------------------------------------------------------------------------------
def maps(on):
    im = Image.open(SHOTS + "mlab_4k_maps.png").convert("RGB")
    if on:
        d = ImageDraw.Draw(im)
        d.text((3468, 77), "Rosewood, KY", font=ft("FiraSansCondensed-SemiBold.ttf", 26), fill=(19, 92, 78), anchor="rm")
    return im.crop((2640, 0, 3552, 740))


board([(maps(False), "Now", "the place name is only on the game's own map"),
       (maps(True), "With the place name", "where you stand, on the card's heading; pick it and the map centers")]).save(OUT + "v12_pick_map_place.png")

# ---- the safehouse card ----------------------------------------------------------------------------
K = 2


def hexc(s): s = s.lstrip("#"); s = s if len(s) == 6 else "".join(c * 2 for c in s); return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def svg(path, extra, height):
    s = open(path, encoding="utf-8").read()
    s = re.sub(r"<clipPath.*?</clipPath>", "", s)
    im = Image.new("RGB", (480 * K, 800 * K), (18, 16, 12))
    for m in re.finditer(r"<(rect|text) ([^>]*?)/?>(?:([^<]*)</text>)?", s + extra):
        a = dict(re.findall(r'([\w-]+)="([^"]*)"', m.group(2)))
        op = float(a.get("fill-opacity", 1))
        lay = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(lay)
        x, y = float(a.get("x", 0)) * K, float(a.get("y", 0)) * K
        if m.group(1) == "rect":
            w, h = float(a["width"]) * K, float(a["height"]) * K
            if a.get("fill") != "none": d.rectangle([x, y, x + w - 1, y + h - 1], fill=hexc(a["fill"]) + (int(255 * op),))
        else:
            mono = "font-family" in a
            f = ft("FiraMono-Regular.ttf" if mono else "FiraSans-Medium.ttf", int(float(a["font-size"]) * K))
            d.text((x, y), m.group(3).replace("&apos;", "'").replace("&amp;", "&"), font=f, fill=hexc(a["fill"]) + (int(255 * op),), anchor="ls")
        im = Image.alpha_composite(im.convert("RGBA"), lay).convert("RGB")
    return im.crop((0, 0, 480 * K, height * K))


MONO = 'font-family="Fira Mono"'


def key(x, y, w, word, ink="#d9d8d7", h=22):
    g = "#3c3a37"
    return (f'<rect x="{x+2}" y="{y}" width="{w-4}" height="1" fill="{g}"/><rect x="{x+2}" y="{y+h-1}" width="{w-4}" height="1" fill="{g}"/>'
            f'<rect x="{x+1}" y="{y+1}" width="{w-2}" height="1" fill="{g}"/><rect x="{x+1}" y="{y+h-2}" width="{w-2}" height="1" fill="{g}"/>'
            f'<rect x="{x}" y="{y+2}" width="1" height="{h-4}" fill="{g}"/><rect x="{x+w-1}" y="{y+2}" width="1" height="{h-4}" fill="{g}"/>'
            f'<text x="{x + (w - len(word) * 6.6) / 2:.1f}" y="{y+h/2+3.5}" font-size="11" fill="{ink}" {MONO}>{word}</text>')


src = os.path.join(sys.argv[1], "safe-row.svg")
tag = f'<text x="172" y="312" font-size="11" fill="#d4922a" {MONO}>VIP</text>'
vip = (f'<rect x="440" y="214" width="16" height="16" fill="#12100c"/><text x="362" y="226" font-size="11" fill="#939290" {MONO}>VIP 1/5      3</text>'
       + key(188, 268, 78, "Make VIP") + tag + key(344, 329, 110, "Highlight", "#d4922a", 26))
board([(svg(src, "", 366), "Now", "a member's row opened, as the owner"),
       (svg(src, vip, 366), "With the mod's VIPs", "Make VIP, the VIP mark (tjk), how many, and Highlight")]).save(OUT + "v12_pick_safehouse_vip.png")
