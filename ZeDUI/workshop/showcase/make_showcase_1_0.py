"""make_showcase_1_0.py - the 1.0 Workshop description's five pictures, rebuilt from 1.0 captures (Nov 30 2026).

The director, Nov 30: rebuild them from the 1.0 captures we have (Jon Zomboid, the new desk); "Watch, foraging,
dashboard and car radio, don't need reshoots or to be replaced"; "Replace the yellow background captions with the
handwritten white tags that are taped on. But keep the yellow highlighted frames around things."

Same layout as make_showcase.py (the whole screen on top with its parts framed, close-ups under it); the labels are the
gallery's taped paper slips in blue ballpoint (spread.py's scrawl and tape, as pitch.py draws them).

Run from the repo root:  py ZeDUI/workshop/showcase/make_showcase_1_0.py [0 1 2 3 4]
Writes ZeDUI/workshop/showcase/review_1_0/<n>_<name>.jpg; once the director approves, they go into description_img/
under new names (the live page reads that folder on GitHub's main).
"""
import os
import random
import sys

from PIL import Image, ImageDraw

REPO = os.getcwd()
GAL = os.path.join(REPO, "ZeDUI", "workshop", "gallery")
sys.path.insert(0, GAL)
_cwd = os.getcwd()
os.chdir(GAL)                                   # (spread.py loads its fonts and papers relative to the gallery folder)
import spread as S                               # noqa: E402
os.chdir(_cwd)

HOME = os.path.expanduser("~")
STAGE = os.path.join(HOME, "Zomboid", "Screenshots", "gallery_v3_stage")
OLD = os.path.join(HOME, "Zomboid", "Screenshots", "showcase")        # the Nov 18 captures kept (watch, foraging, dash)
PITCH = os.path.join(HOME, "Zomboid", "ZeD_design_refs", "gallery_v1_layout_20261117", "pitch_out_desc")   # the page's copy: no notes on the after side (Hermit, Nov 30)
OUT = os.path.join(REPO, "ZeDUI", "workshop", "showcase", "review_1_0")

W = 1280
BG = (16, 16, 18)
ACCENT = (212, 146, 42)
PAD = 16


def shot(path):
    return Image.open(path if os.path.isabs(path) else os.path.join(STAGE, path)).convert("RGB")


def tag(canvas, d, x, y, text, anchor="lt", size=17, seed=1):
    """A taped paper slip in blue ballpoint, the gallery's hand. anchor: lt, rt, lb, rb (the slip's corner at x, y)."""
    scratch = Image.new("RGB", (2000, 1200))
    bx = S.scrawl(scratch, 40, 40, 360, text, "blu", size, 30)
    w, h = bx[2] - bx[0], bx[3] - bx[1]
    if anchor[0] == "r":
        x -= w + 28
    if anchor[1] == "b":
        y -= h + 16
    x0, y0, x1, y1 = x, y, x + w + 28, y + h + 16
    S.darken(canvas, (x0 + 3, y0 + 5, x1 + 3, y1 + 5), 0.6)
    d.rectangle((x0, y0, x1, y1), fill=S.PRINT_PAPER)
    S.tape(canvas, (x0 + x1) / 2, y0 + 2, 56, 20, random.Random(seed).uniform(-6, 6), seed)
    S.scrawl(canvas, x0 + 14, y0 + 10, 360, text, "blu", size, 30)
    return (x0, y0, x1, y1)


def outline(d, box, width=4):
    x1, y1, x2, y2 = box
    for i in range(width):
        d.rectangle((x1 - i, y1 - i, x2 + i, y2 + i), outline=ACCENT)


def scaled(box, s, ox=0, oy=0):
    return tuple(int(v * s) + (ox if i % 2 == 0 else oy) for i, v in enumerate(box))


def top_shot(name):
    full = shot(name)
    s = W / full.width
    return full.resize((W, int(full.height * s)), Image.LANCZOS), s


def inset_row(canvas, d, y, items, h, seed=10):
    """Close-ups side by side, each cropped from a 4K shot and scaled to height h, centred as a row.
    items: (shot or image, crop box, label, [boxes inside the crop to outline])"""
    pics = []
    for name, crop, label, marks in items:
        im = (name if isinstance(name, Image.Image) else shot(name)).crop(crop)
        s = h / im.height
        pics.append((im.resize((int(im.width * s), h), Image.LANCZOS), s, crop, label, marks))
    total = sum(p[0].width for p in pics) + PAD * (len(pics) - 1)
    x = (W - total) // 2
    for k, (im, s, crop, label, marks) in enumerate(pics):
        canvas.paste(im, (x, y))
        d.rectangle((x - 1, y - 1, x + im.width, y + im.height), outline=(70, 70, 76))
        for m in marks:
            outline(d, scaled((m[0] - crop[0], m[1] - crop[1], m[2] - crop[0], m[3] - crop[1]), s, x, y), 3)
        tag(canvas, d, x + 8, y + h - 6, label, "lb", 12, seed + k)
        x += im.width + PAD


def slot0():
    """Before and after: the gallery's first pitch picture (Jon, both sides in the same clothes), at the page's width."""
    im = Image.open(os.path.join(PITCH, "00a_before_after.png")).convert("RGB")
    return im.resize((W, int(im.height * W / im.width)), Image.LANCZOS)


def slot1():
    """Two windows instead of thirty; Your inventory."""
    top, s = top_shot("w_c1_zed/zed_11i_food_card.png")
    inset_h = 300
    canvas = Image.new("RGB", (W, top.height + PAD + inset_h + PAD), BG)
    canvas.paste(top, (0, 0))
    d = ImageDraw.Draw(canvas)
    char_box = scaled(BOX1["char"], s)
    world_box = scaled(BOX1["world"], s)
    outline(d, char_box)
    outline(d, world_box)
    tag(canvas, d, char_box[0] + 8, char_box[3] + 10, "Character window", "lt", 14, 1)
    tag(canvas, d, world_box[2] - 8, world_box[3] + 10, "World window", "rt", 14, 2)
    inset_row(canvas, d, top.height + PAD, [
        ("w_c1_zed/zed_53b_grid_tinted.png", BOX1["grid"], "List or grid", []),
        ("w_c1_zed/zed_11g_food_glance.png", BOX1["glance"], "A glance", [BOX1["glance_mark"]]),
        ("w_c1_zed/zed_11i_food_card.png", BOX1["card"], "The whole card", []),
    ], inset_h, 11)
    return canvas


def slot2():
    """Gadgets and dashboards; Know where you stand. The insets are the Nov 18 ones, kept on the director's word."""
    top, s = top_shot(TOP2)
    inset_h = 240
    canvas = Image.new("RGB", (W, top.height + PAD + inset_h + PAD), BG)
    canvas.paste(top, (0, 0))
    d = ImageDraw.Draw(canvas)
    for k, (key, label, anchor) in enumerate(MARKS2):
        b = scaled(BOX2[key], s)
        outline(d, b, 4 if key in ("health", "radio") else 3)
        if anchor == "below_l":
            tag(canvas, d, b[0] + 8, b[3] + 10, label, "lt", 14, 20 + k)
        elif anchor == "below_r":
            tag(canvas, d, b[2] - 8, b[3] + 10, label, "rt", 14, 20 + k)
        elif anchor == "right":
            tag(canvas, d, b[2] + 12, b[1], label, "lt", 12, 20 + k)
        else:
            tag(canvas, d, b[0] - 12, b[1], label, "rt", 12, 20 + k)
    # what the radio is saying, at the game's own pixels in the dark sky (at a third it can't be read; Hermit, Nov 30)
    says = shot(TOP2).crop(SAYS2)
    says = says.resize((int(says.width * 0.8), int(says.height * 0.8)), Image.LANCZOS)
    sx = (W - says.width) // 2 + 40
    sy = 252                                    # (the dark sky over the house: clear of Jon)
    canvas.paste(says, (sx, sy))
    outline(d, (sx - 6, sy - 6, sx + says.width + 6, sy + says.height + 6), 3)
    tag(canvas, d, sx + 8, sy + says.height + 16, "What it is saying", "lt", 14, 29)
    inset_row(canvas, d, top.height + PAD, [
        (os.path.join(OLD, "sc2_watch_radio.png"), (1420, 1620, 1700, 2010), "Watch", []),
        (os.path.join(OLD, "sc2_forage.png"), (1700, 850, 2250, 1350), "Foraging", []),
        (os.path.join(OLD, "sc2_map_light.png"), (2920, 200, 3760, 1080), "Survey map", []),
        (os.path.join(OLD, "sc2_dash_radio.png"), (1100, 1480, 2700, 2160), "Dashboard and car radio", []),
    ], inset_h, 30)
    return canvas


def slot3():
    """Built for the controller; Made to be read."""
    top, s = top_shot("w_b_zed/g1_65_help_pad.png")
    row1_h = 260
    themes = [shot("w_c3/%s.png" % t).crop(BOX3["theme"]) for t in ("theme_dark_orange", "theme_light_blue", "theme_hicon_teal")]
    tw, th = themes[0].size
    strip = Image.new("RGB", (tw * 3 + 2 * 24, th), BG)
    for i, t in enumerate(themes):
        strip.paste(t, (i * (tw + 24), 0))
    row2_h = int(th * (W - 2 * PAD) / strip.width)
    canvas = Image.new("RGB", (W, top.height + PAD + row1_h + PAD + row2_h + PAD), BG)
    canvas.paste(top, (0, 0))
    d = ImageDraw.Draw(canvas)
    for k, (key, label, anchor) in enumerate(MARKS3):
        b = scaled(BOX3[key], s)
        outline(d, b, 3)
        if anchor == "right":
            tag(canvas, d, b[2] + 12, b[1], label, "lt", 12, 40 + k)
        else:
            tag(canvas, d, b[0] + 8, b[3] + 10, label, "lt", 14, 40 + k)
    inset_row(canvas, d, top.height + PAD, [
        ("w_b_zed/g1_63_now_wheel.png", BOX3["wheel"], "D-pad wheels", []),
        (os.path.join(OLD, "sc3_buttonmap.png"), (20, 440, 1760, 1660), "Button map and test", []),
        (os.path.join(OLD, "sc3_language.png"), (0, 130, 1180, 740), "27 more languages", []),
    ], row1_h, 50)
    inset_row(canvas, d, top.height + PAD + row1_h + PAD, [
        (strip, (0, 0, strip.width, strip.height), "Dark, Light and High contrast", []),
    ], row2_h, 60)
    return canvas


def slot4():
    """The main menu (the desk, the mod manager), from today's run with the new posters."""
    top, s = top_shot("m_ch8/zed_08a_mods_folders.png")
    inset_h = 200
    canvas = Image.new("RGB", (W, top.height + PAD + inset_h + PAD), BG)
    canvas.paste(top, (0, 0))
    d = ImageDraw.Draw(canvas)
    for k, (key, label, anchor) in enumerate(MARKS4):
        b = scaled(BOX4[key], s)
        outline(d, b, 4 if key != "profile" else 3)
        if anchor == "below_r":
            tag(canvas, d, b[2] - 8, b[3] + 10, label, "rt", 12, 70 + k)
        elif anchor == "above":
            tag(canvas, d, b[0] + 8, b[1] - 8, label, "lb", 14, 70 + k)
        else:
            tag(canvas, d, b[0] + 8, b[3] + 10, label, "lt", 14, 70 + k)
    inset_row(canvas, d, top.height + PAD, [
        ("m_menus/desk_05_trash_computer.png", BOX4["desk"], "A 1993 desk", []),
        ("m_menus/mm4_08_profiles.png", BOX4["profiles"], "Profiles and load order", []),
        ("m_menus/mm4_03_mods_conflict.png", BOX4["files"], "Fixed file by file", []),
    ], inset_h, 80)
    return canvas


# Boxes in 4K source pixels (first pass: the Nov 18 boxes; refit by eye)
BOX1 = {"char": (4, 4, 798, 738), "world": (2658, 4, 3836, 738), "grid": (20, 40, 790, 560),
        "glance": (880, 0, 1870, 600), "glance_mark": (1558, 165, 1857, 350), "card": (3240, 60, 3780, 700)}
TOP2 = "w_c2/g14_radio_black.png"
# picture 2's top: the 1.0 radio in Jon's hand (no 1.0 screen holds health, radio, note and moodle at once)
BOX2 = {"radio": (84, 42, 465, 705)}
MARKS2 = [("radio", "A radio you can hold", "below_l")]
SAYS2 = (1680, 650, 2670, 700)        # the radio's line, pasted at full size
BOX3 = {"theme": (2424, 354, 3816, 1080), "card": (1868, 160, 2175, 245),
        "prompts": (1146, 693, 1779, 732), "wheel": (1640, 800, 2120, 1330)}
MARKS3 = [("card", "A glance at what the hand is on", "below"), ("prompts", "Your controller's buttons", "below")]
BOX4 = {"tabs": (1014, 372, 1365, 426), "clash": (1020, 540, 1875, 1755), "buttons": (2175, 2010, 2700, 2058),
        "desk": (0, 0, 3840, 2160), "profiles": (1010, 350, 2250, 1000), "files": (1905, 690, 2760, 1110)}
MARKS4 = [("tabs", "On and off, counted", "above"), ("clash", "Your mods in folders", "below"),
          ("buttons", "Folders, profiles and load order", "below_r")]

SLOTS = {0: ("before_after", slot0), 1: ("two_windows", slot1), 2: ("gadgets", slot2), 3: ("controller", slot3),
         4: ("mod_manager", slot4)}


def main():
    os.makedirs(OUT, exist_ok=True)
    for n in [int(a) for a in sys.argv[1:]] or list(SLOTS):
        name, fn = SLOTS[n]
        im = fn()
        p = os.path.join(OUT, "%d_%s_1_0.jpg" % (n, name))
        im.save(p, "JPEG", quality=90, optimize=True, progressive=True)
        print(p, im.size, os.path.getsize(p) // 1024, "KB")


if __name__ == "__main__":
    main()
