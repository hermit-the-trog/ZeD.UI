"""Punch 313 (Dec 11 2026): the right-click rows the audit (ZeDUI/qa/audits/2026-12-11_context_icons.md) found with two
letters, a borrowed first-word icon or the game's own picture, as ZeD's strip shows them today and with the proposed
icons. Writes ZeDUI/mockups/v12_context_icons.png.
Run: python review_313.py"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import allicons  # noqa: F401
from kit import render
from review import cell, PAPER, ACC
from review_row import drawing_for, tinted, P, BG, LABEL, HEAD

ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "ZeDUI", "mockups", "v12_context_icons.png")
FONTS = os.path.join(ROOT, "ZeDUI", "workshop", "gallery", "fonts")


def ff(name, px):
    try: return ImageFont.truetype(os.path.join(FONTS, name), px)
    except OSError: return ImageFont.load_default()


SANS, SANS_H, MONO = ff("FiraSans-SemiBold.ttf", 13), ff("FiraSans-SemiBold.ttf", 19), "FiraMono-Regular.ttf"
DIM = (170, 170, 160)

# (words the game shows, today: "L" two letters / "G" the game's own picture / an id ZeD borrows, the new id)
STRIPS = [
    ("Another player, on a server", "Medical Check already had its stethoscope; Check Stats is an admin's; Wake up shows in debug only", [
        ("Medical Check", "stethoscope", "stethoscope"), ("Trade with bob", "L", "swap"), ("Check Stats", "L", "skills"),
        ("Wake up bob", "L", "alarm"), ("Walk to", "walk", "walk"), ("Tools", "G", "bug")]),
    ("An admin's Tools, on a server (on every right-click)", "the game marks them as its debug rows: its beetle picture becomes ZeD's bug", [
        ("Tools", "G", "bug"), ("Teleport", "L", "pin"), ("Remove item tool", "minus", "trash"), ("Spawn Vehicle", "L", "car"),
        ("Horde Manager", "L", "group"), ("Trigger Thunder", "trap", "lightning"), ("Make noise", "L", "bullhorn"),
        ("Remove All Zombies", "minus", "skull"), ("Vehicle:", "L", "car"), ("Door", "L", "door")]),
    ("... inside Make noise, Vehicle: and Door", "Set Door Key ID (n) and Set force lock (yes / no) carry a number: they keep their letters", [
        ("Radius: 10", "L", "bullhorn"), ("HSV & Skin UI", "L", "paint"), ("Blood UI", "blood", "blood"),
        ("Get Door Key", "L", "key"), ("Door Lock", "padlock", "padlock"), ("Door Unlock", "padlock_open", "padlock_open"),
        ("Set Door Building Key ID", "gears", "key"), ("Set Door Random Key ID", "gears", "key")]),
    ("A bed (on a server or not), the safehouse", "the bed's row drew a cut piece of the bed's own sprite; a chair's row keeps its picture", [
        ("Double Bed", "G", "bed"), ("Rest", "sit_seat", "sit_seat"), ("Sleep", "bed", "bed"),
        ("View Safehouse", "safehouse", "safehouse"), ("Claim Safehouse", "safehouse_claim", "safehouse_claim")]),
    ("Doors, windows, ladders", "Force drew the game's crowbar picture, the ladders its ladder picture, Plumb its pipe wrench", [
        ("Door", "L", "door"), ("Window", "L", "window"), ("Curtain", "L", "curtains"), ("Force", "G", "crowbar"),
        ("Climb Ladder", "G", "ladder"), ("Climb Down Ladder", "G", "ladder"), ("Plumb Sink", "G", "pipe")]),
    ("Traps, notes, radios, guns, crafting", "", [
        ("Disarm and take Bear Trap", "L", "trap"), ("Arm and set Pipe Bomb", "L", "trap"), ("Link to Remote", "L", "link"),
        ("Write Note on Notebook", "G", "pencil"), ("Device Options", "G", "gears"), ("Unjam Pistol", "L", "unjam"),
        ("Create Omelette", "L", "craft"), ("Check Back Cover", "L", "magnifier"), ("Refill container", "L", "fill")]),
    ("Farming, animals, hair, the car", "", [
        ("Compost (take 10%)", "L", "compost"), ("Full (Watering Can)", "L", "watering_can"), ("Mildew", "L", "spray"),
        ("Get Bones from Cow's skeleton", "L", "skull"), ("Check Zone Daisy", "G", "magnifier"), ("Feed", "L", "pet_bowl"),
        ("Kill", "L", "knife"), ("Hair", "L", "comb"), ("Beard", "L", "razor"), ("Tie Hair into Bun", "L", "comb"),
        ("Trim Beard into Goatee", "L", "razor"), ("Inflate Tire", "L", "tire"), ("Focusing up", "L", "headlight_on")]),
    ("ZeD's own rows: a map mark, the admin's map switches, the espresso machine", "Change color borrowed the rotate arrows of its first word", [
        ("Change color", "rotate", "paint"), ("Sharing", "L", "group"), ("Show cell grid", "L", "view_grid"),
        ("Show tile grid", "L", "view_grid"), ("Show the whole map", "L", "map"), ("Make espresso", "L", "coffee_pot")]),
]


def letters(name):
    """drawContextCell's two letters: the first two letters or digits, the first upper, the second lower"""
    clean = "".join(ch for ch in name if ch.isalnum())
    return (clean[:1].upper() + clean[1:2].lower()) or "?"


def strip(items, sc, today):
    """ZeD's context strip: 22-unit paper cells, a 1-unit ink edge, the icon in its 16-unit box; the first cell lit"""
    cw = P(22, sc); gap = P(3, sc); box = P(16, sc); hair = max(1, P(1, sc))
    ink = (20, 20, 20, 255); paper = (242, 242, 242, 255)
    W = len(items) * (cw + gap) + gap
    im = Image.new("RGBA", (W, cw + 2 * gap), (84, 92, 60, 255))
    d = ImageDraw.Draw(im)
    mono = ImageFont.truetype(os.path.join(FONTS, MONO), P(11, sc)) if os.path.exists(os.path.join(FONTS, MONO)) else None
    for i, (words, old, new) in enumerate(items):
        x = gap + i * (cw + gap); y = gap
        d.rectangle([x + 2 * hair, y + 2 * hair, x + cw + hair, y + cw + hair], fill=(0, 0, 0, 255))
        d.rectangle([x, y, x + cw - 1, y + cw - 1], fill=ink)
        d.rectangle([x + hair, y + hair, x + cw - 1 - hair, y + cw - 1 - hair], fill=paper)
        what = old if today else new
        if what == "L":
            t = letters(words)
            tw = d.textlength(t, font=mono)
            d.text((x + (cw - tw) / 2, y + cw / 2 - P(7, sc)), t, fill=ink, font=mono)
        elif what == "G":   # the game's own colored picture: shown as a hatched stand-in
            h = Image.new("RGBA", (cw - 2 * hair, cw - 2 * hair), paper); hd = ImageDraw.Draw(h)
            for k in range(-cw, cw, max(2, P(3, sc))):
                hd.line([(k, h.height), (k + h.height, 0)], fill=(196, 120, 60, 255), width=1)
            im.alpha_composite(h, (x + hair, y + hair))
        else:
            pic = drawing_for(what, box)
            im.alpha_composite(tinted(pic, (20, 20, 20)), (x + (cw - pic.width) // 2, y + (cw - pic.height) // 2))
    return im


def main():
    blocks = []
    for title, note, items in STRIPS:
        out = []
        for sc, z in ((1.0, 2), (1.75, 1)):
            a, b = strip(items, sc, True), strip(items, sc, False)
            if z > 1: a = a.resize((a.width * z, a.height * z), Image.NEAREST); b = b.resize((b.width * z, b.height * z), Image.NEAREST)
            out.append((sc, a, b))
        blocks.append((title, note, items, out))
    W = max(1100, 24 + max(max(a.width, b.width) for _, _, _, o in blocks for _, a, b in o) + 160)
    H = 600 + sum(80 + sum(max(a.height, b.height) * 2 + 40 for _, a, b in o) for _, _, _, o in blocks)
    s = Image.new("RGBA", (W, H), BG + (255,)); d = ImageDraw.Draw(s)
    d.text((24, 16), "Right-click icons (punch 313): the rows with no icon, a borrowed one or the game's own picture", fill=LABEL, font=SANS_H)
    d.text((24, 46), "Today: two letters (no icon), a hatched cell (the game's own colored picture) or the icon ZeD borrowed from the first word.", fill=DIM, font=SANS)
    d.text((24, 64), "New: ZeD's ink icons; two new drawings (below), the rest are drawings the wheels and the menu already have.", fill=DIM, font=SANS)
    # the two new drawings, as the catalogue sheets show them: 16 on paper at 5x, 24 on the accent at 4x, then both at 1x
    y = 96
    d.text((24, y), "The two new drawings", fill=HEAD, font=SANS_H); y += 30
    x0 = 24
    for id_, means in (("crowbar", "Force (a door or window), and its Cannot be Forced and Is Barricaded"), ("lightning", "Trigger Thunder (an admin's Tools)")):
        a = cell(render(id_, 16), 22, PAPER); b = cell(render(id_, 24), 33, ACC)
        s.alpha_composite(a.resize((a.width * 5, a.height * 5), Image.NEAREST), (x0, y + 8))
        s.alpha_composite(b.resize((b.width * 4, b.height * 4), Image.NEAREST), (x0 + 22 * 5 + 18, y))
        xs = x0 + 22 * 5 + 33 * 4 + 36
        s.alpha_composite(a, (xs, y + 10)); s.alpha_composite(b, (xs + 30, y + 4))
        d.text((xs + 80, y + 4), id_, fill=LABEL, font=SANS_H)
        d.text((xs + 80, y + 32), means, fill=DIM, font=SANS)
        y += 33 * 4 + 16
    y += 14
    for title, note, items, out in blocks:
        d.text((24, y), title, fill=HEAD, font=SANS_H); y += 26
        line = ""
        for w in [w for w, _, _ in items]:
            add = (", " if line else "") + w
            if d.textlength(line + add, font=SANS) > W - 60: d.text((24, y), line + ",", fill=LABEL, font=SANS); y += 18; line = w
            else: line += add
        d.text((24, y), line, fill=LABEL, font=SANS); y += 18
        if note: d.text((24, y), note, fill=DIM, font=SANS)
        y += 26
        for sc, a, b in out:
            d.text((24, y + 6), "%gx today" % sc, fill=LABEL, font=SANS); s.alpha_composite(a, (130, y)); y += a.height + 8
            d.text((24, y + 6), "%gx new" % sc, fill=LABEL, font=SANS); s.alpha_composite(b, (130, y)); y += b.height + 24
        y += 10
    s.crop((0, 0, W, y + 10)).convert("RGB").save(OUT, optimize=True)
    print(OUT)


if __name__ == "__main__":
    main()
