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

def window(w, h, title):
    im = Image.new("RGB", (w, h), SURF1)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w - 1, 27], fill=SURF2)
    d.line([(0, 28), (w, 28)], fill=BORDER_S)
    d.rectangle([0, 0, w - 1, h - 1], outline=BORDER_S)
    tw = d.textlength(title, font=SANS(15))
    d.text(((w - tw) / 2, 5), title, font=SANS(15), fill=TEXT_HEAD)
    return im, d

def puff(im, cx, cy, r, a):
    lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).ellipse([cx - r, cy - r, cx + r, cy + r], fill=(190, 190, 185, a))
    im.paste(Image.alpha_composite(im.convert("RGBA"), lay).convert("RGB"))

def smoke_mockup():
    im, d = window(900, 330, "Options")
    f2 = SANS(16)
    # the page list, left
    d.rectangle([1, 29, 210, 328], fill=SURF2)
    for i, (t, on) in enumerate((("Display", False), ("Audio", False), ("Mods", True))):
        y = 44 + i * 30
        if on: d.rectangle([2, y - 4, 209, y + 24], fill=(54, 42, 22))
        d.text((16, y), t, font=f2, fill=TEXT)
    x0 = 226
    d.text((x0, 42), "Muzzle Smoke", font=SANS(14), fill=TEXT_DIM)
    d.line([(x0, 64), (880, 64)], fill=BORDER_S)
    # the mod's slider row as ZeD draws it
    y = 74
    d.text((x0 + 26, y + 6), "Smoke amount", font=f2, fill=TEXT)
    cx = 520
    d.rectangle([cx, y + 12, cx + 280, y + 19], fill=SURF3, outline=BORDER_S)
    d.rectangle([cx + 1, y + 13, cx + 279, y + 18], fill=ACCENT)
    d.rectangle([cx + 274, y + 6, cx + 286, y + 24], fill=(60, 60, 60), outline=BORDER_S)
    d.text((cx + 298, y + 5), "100", font=f2, fill=TEXT)
    # the preview row: ZeD's box, the mod's smoke drawn from its own particle functions, the mod's word on a keycap
    y = 112
    bx, by, bw, bh = cx, y + 4, 330, 150
    d.rectangle([bx, by, bx + bw - 1, by + bh - 1], fill=(14, 14, 14), outline=BORDER_S)
    ox, oy = bx + int(bw * 0.15), by + int(bh * 0.55)
    for i in range(14):
        t = i / 13
        puff(im, int(ox + 8 + t * 170), int(oy - 4 - t * 45 - (i % 3) * 5), int(6 + t * 20), int(150 - t * 110))
    d = ImageDraw.Draw(im)
    d.rectangle([ox - 2, oy - 2, ox + 2, oy + 2], fill=ACCENT)
    keycap(d, bx + bw - 84, by + 6, 76, 24, "Preview", SANS(14))
    caption(d, x0, 290, "The mod's preview under its slider: click Preview (or A on the row) to fire a puff at the amount set.")
    im.save(os.path.join(OUT, "v12_muzzle_smoke_preview.png"))

GAME_UI = r"E:\Project Zomboid\steamapps\common\ProjectZomboid\media\ui"

def moodle(name, size, bad=True):
    bg = Image.open(os.path.join(GAME_UI, "Moodles", "64", "_Moodles_BGsolid.png")).convert("RGBA").resize((size, size))
    tint = (150, 60, 50, 255) if bad else (60, 120, 60, 255)
    plate = Image.new("RGBA", (size, size), tint)
    plate.putalpha(bg.split()[3])
    ic = Image.open(os.path.join(GAME_UI, "Moodles", "64", name + ".png")).convert("RGBA").resize((size, size))
    plate.alpha_composite(ic)
    return plate

def survival_hud_mockup():
    W, H = 1280, 720
    out = Image.new("RGB", (W * 2 + 20, H + 60), SURF1)
    d = ImageDraw.Draw(out)
    for i, (title, both) in enumerate((("Before: hunger and thirst twice", True), ("After: ZeD leaves the mod's needs to its icons", False))):
        ox = i * (W + 20)
        scr = Image.new("RGB", (W, H), (58, 66, 52))
        sd = ImageDraw.Draw(scr)
        for yy in range(0, H, 40): sd.line([(0, yy), (W, yy + 20)], fill=(64, 72, 57))
        # ZeD's moodle column, right edge, centred
        names = (["Status_Hunger", "Status_Thirst"] if both else []) + ["Mood_Stressed", "Status_Wet", "Mood_Bored"]
        y = H // 2 - len(names) * 42 // 2
        for n in names:
            scr.paste(moodle(n, 36, n != "Mood_Bored"), (W - 50, y), moodle(n, 36, n != "Mood_Bored")); y += 42
        # the mod's needs icons, bottom right (stand-in rings with the game's pictures)
        x = W - 15 - 5 * 52
        for n in ("Status_Hunger", "Status_Thirst", "Mood_Sleepy", "Status_TemperatureLow", "Mood_Ill"):
            sd.ellipse([x, H - 15 - 48, x + 48, H - 15], fill=(30, 30, 30), outline=(200, 200, 200), width=3)
            ic = Image.open(os.path.join(GAME_UI, "Moodles", "64", n + ".png")).convert("RGBA").resize((30, 30))
            scr.paste(ic, (x + 9, H - 15 - 39), ic); x += 52
        # ZeD's belt, bottom centre
        sd.rectangle([W // 2 - 220, H - 54, W // 2 + 220, H - 10], fill=SURF2, outline=BORDER_S)
        out.paste(scr, (ox, 50))
        d.text((ox + 4, 14), title, font=SANS(20), fill=TEXT_HEAD)
    out.save(os.path.join(OUT, "v12_survival_hud_moodles.png"))

def map_ink_mockup():
    im, d = window(760, 590, "World")
    # the Map card: its band, the map, ZeD's own marks
    d.rectangle([1, 29, 758, 60], fill=SURF2)
    d.text((12, 36), "Map", font=SANS(16), fill=TEXT_HEAD)
    for i, t in enumerate(("Key", "Survey", "Marks")):
        keycap(d, 470 + i * 92, 34, 84, 22, t, SANS(13))
    mx, my, mw, mh = 1, 61, 758, 498
    d.rectangle([mx, my, mx + mw - 1, my + mh - 1], fill=(206, 200, 180))
    for k in range(0, mw, 60): d.line([(mx + k, my), (mx + k + 120, my + mh)], fill=(170, 166, 150), width=6)
    d.line([(mx, my + 250), (mx + mw, my + 220)], fill=(150, 146, 132), width=10)
    for bx, by in ((200, 150), (260, 180), (420, 320), (520, 140), (600, 380)):
        d.rectangle([bx, by, bx + 44, by + 30], fill=(160, 150, 140), outline=(120, 112, 104))
    # the mod's ink: freehand strokes in its pens' colors, the width following the zoom
    import math
    pts = [(180 + i * 6, 300 + 30 * math.sin(i / 4)) for i in range(40)]
    d.line(pts, fill=(30, 50, 150), width=4, joint="curve")
    d.ellipse([500, 120, 590, 200], outline=(170, 30, 30), width=4)
    d.line([(470, 330), (560, 300), (585, 330)], fill=(20, 20, 20), width=3)
    # a ZeD note mark stays as it was
    d.rectangle([610, 250, 626, 266], fill=ACCENT, outline=(0, 0, 0))
    caption(d, 12, 564, "Project Writing's freehand ink on ZeD's Map card, the drawer and the unfolded window, and on paper maps.")
    im.save(os.path.join(OUT, "v12_project_writing_ink.png"))

PIX35 = {"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001011001111",
         "4": "101101111001001", "5": "111100111001110", "6": "011100111101111", "7": "111001010010010",
         "8": "111101111101111", "9": "111101111001110"}

def pix_text(im, x, y, text, ink, sh, k):
    d = ImageDraw.Draw(im)
    def dot(px, py, c): d.rectangle([px * k, py * k, px * k + k - 1, py * k + k - 1], fill=c)
    for ch in text:
        if ch == ":":
            rows = ["0", "1", "0", "1", "0"]
        else:
            g = PIX35[ch]; rows = [g[i * 3:i * 3 + 3] for i in range(5)]
        for r, row in enumerate(rows):
            for c, b in enumerate(row):
                if b == "1":
                    dot(x + c + 1, y + r + 1, sh); dot(x + c, y + r, ink)
        x += len(rows[0]) + 1
    return x

def claims_mockup():
    k = 2
    src = Image.open(os.path.join(ROOT, "42", "media", "textures", "ZeD", "dashpx", "dash_wagon__v_walnut.png")).convert("RGBA")
    W, H = src.width * k, src.height * k
    out = Image.new("RGB", (W + 40, H + 150), SURF1)
    pl = src.resize((W, H), Image.NEAREST)
    ink, sh = (236, 222, 190), (40, 28, 20)
    # the mark: a padlock (7 wide) then the time left, days:hours:minutes, on the top edge's left end
    lock = ["0111110", "0100010", "1111111", "1110111", "1111111"]
    d = ImageDraw.Draw(pl)
    x0, y0 = 30, 2
    for r, row in enumerate(lock):
        for c, b in enumerate(row):
            if b == "1":
                d.rectangle([(x0 + c + 1) * k, (y0 + r + 1) * k, (x0 + c + 1) * k + k - 1, (y0 + r + 1) * k + k - 1], fill=sh)
                d.rectangle([(x0 + c) * k, (y0 + r) * k, (x0 + c) * k + k - 1, (y0 + r) * k + k - 1], fill=ink)
    pix_text(pl, x0 + 10, y0, "02:13:45", ink, sh, k)
    out.paste(pl, (20, 40), pl)
    od = ImageDraw.Draw(out)
    od.text((20, 10), "ZeD's dash in a claimed car: the claim's time left on the top edge", font=SANS(16), fill=TEXT_HEAD)
    # the simple dash's Readouts row
    od.rectangle([20, H + 60, 20 + 420, H + 92], fill=SURF2, outline=BORDER_S)
    od.text((30, H + 66), "Claim Remaining: 02:13:45", font=SANS(15), fill=TEXT_HEAD)
    caption(od, 20, H + 110, "Simple dash: the same in its Readouts row. Claim and unclaim stay on the vehicle wheel.")
    out.save(os.path.join(OUT, "v12_vehicle_claims_dash.png"))

def rfm_mockup():
    im, d = window(420, 330, "Character")
    TEXT, DIM = (214, 214, 206), (140, 140, 134)
    y = 40
    d.text((12, y), "v Channels (3)", font=SANS(15), fill=TEXT_HEAD); y += 26
    for i, (n, f) in enumerate((("Automated Emergency Broadcast", "89.4"), ("KnoxTalk Radio", "93.2"), ("Survivor net", "101.6"))):
        if i == 1: d.rectangle([1, y, 418, y + 23], fill=(70, 52, 22))
        d.text((18, y + 3), "Ch %d: %s" % (i + 1, n), font=SANS(14), fill=TEXT)
        d.text((372, y + 3), f, font=SANS(14), fill=TEXT); y += 24
    # the mod's row: its own words, the whole row presses (hover wash shown)
    d.rectangle([1, y, 418, y + 23], fill=(44, 44, 44))
    d.text((18, y + 3), "Open RFM", font=SANS(14), fill=TEXT); y += 34
    d.text((12, y), "v Heard (1)", font=SANS(15), fill=TEXT_HEAD); y += 26
    d.text((18, y + 3), "Nothing heard on this channel yet", font=SANS(14), fill=DIM); y += 34
    d.text((12, y), "v Power", font=SANS(15), fill=TEXT_HEAD); y += 26
    d.text((18, y + 3), "Battery", font=SANS(14), fill=TEXT); d.text((372, y + 3), "84%", font=SANS(14), fill=TEXT)
    caption(d, 12, 300, "Radio tab: the mod's Open RFM row ends Channels.")
    im.save(os.path.join(OUT, "v12_radio_frequency_manager.png"))

def mech_picture_mockup():
    # the Mechanics tab, right column, a modded motorbike ZeD has no figure for: the mod's own diagram at k 0.7
    im, d = window(560, 540, "Vehicle")
    TEXT, DIM = (214, 214, 206), (140, 140, 134)
    d.rectangle([1, 29, 200, 539], fill=SURF2)
    for i, n in enumerate(("Battery", "Engine", "Front wheel", "Rear wheel", "Muffler", "Gas tank")):
        d.text((12, 40 + i * 26), n, font=SANS(14), fill=TEXT)
    k = 0.7; ox = 200 + (360 - int(290 * k)) // 2; oy = 36
    good, worn, bad = (96, 168, 72), (214, 170, 52), (200, 70, 50)
    slots = [(18, 90, 126, 96, good, "88%", "Battery"), (156, 90, 126, 96, worn, "52%", "Engine"),
             (18, 366, 126, 96, good, "97%", "Front wheel"), (156, 366, 126, 96, bad, "12%", "Rear wheel"),
             (18, 476, 264, 78, good, "75%", "Muffler")]
    d.text((ox + 150 * k - 50, oy + 42 * k), "Service diagram", font=MONO(11), fill=TEXT)
    # the mod's side profile, a stand-in drawing
    px0, py0 = ox + 12 * k, oy + 202 * k
    d.ellipse([px0 + 10, py0 + 50, px0 + 60, py0 + 100], outline=DIM, width=3)
    d.ellipse([px0 + 130, py0 + 50, px0 + 180, py0 + 100], outline=DIM, width=3)
    d.line([(px0 + 35, py0 + 75), (px0 + 80, py0 + 40), (px0 + 140, py0 + 40), (px0 + 155, py0 + 75)], fill=DIM, width=3)
    for x, y, w, h, c, st, n in slots:
        x0, y0 = ox + x * k, oy + y * k
        d.rectangle([x0, y0, x0 + w * k, y0 + h * k], fill=(18, 18, 18), outline=c)
        d.rectangle([x0 + 6, y0 + 6, x0 + 32, y0 + 32], fill=(60, 60, 60))
        d.text((x0 + w * k * 0.68 - 12, y0 + 20 * k), st, font=MONO(11), fill=c)
        d.text((x0 + w * k / 2 - len(n) * 3, y0 + h * k - 27 * k), n, font=MONO(11), fill=TEXT)
    d.line([(201, oy + 600 * k + 10), (558, oy + 600 * k + 10)], fill=BORDER_S)
    d.text((212, oy + 600 * k + 18), "Overall", font=SANS(14), fill=TEXT); d.text((500, oy + 600 * k + 18), "68%", font=SANS(14), fill=TEXT)
    caption(d, 212, 512, "No ZeD figure: the mod's own picture.")
    im.save(os.path.join(OUT, "v12_vehicle_mod_picture.png"))

def bbg_mockup():
    im, d = window(420, 300, "Character")
    TEXT, DIM = (214, 214, 206), (140, 140, 134)
    # the container strip: main inventory, the worn rifle pack (picked)
    keycap(d, 10, 38, 120, 24, "Inventory", SANS(13))
    keycap(d, 136, 38, 140, 24, "Rifle carry pack", SANS(13), on=True)
    d.line([(1, 70), (418, 70)], fill=BORDER_S)
    # the band: no Transfer all, no moves while the pack is zipped
    d.text((12, 78), "Rifle carry pack", font=SANS(15), fill=TEXT_HEAD)
    d.line([(1, 102), (418, 102)], fill=BORDER_S)
    d.text((12, 150), "Set the bag down to unzip it", font=SANS(14), fill=DIM)
    caption(d, 12, 270, "A carried BBG pack lists nothing, takes nothing.")
    im.save(os.path.join(OUT, "v12_bbg_pack_locked.png"))

def creation_controls_mockup():
    im, d = window(520, 330, "New character: looks")
    TEXT, DIM = (214, 214, 206), (140, 140, 134)
    y = 40
    d.text((12, y), "Body", font=SANS(15), fill=TEXT_HEAD); y += 30
    d.text((24, y + 3), "Skin color", font=SANS(14), fill=TEXT)
    for i, c in enumerate(((236, 200, 170), (210, 160, 120), (170, 120, 80), (120, 80, 50), (80, 52, 34))):
        d.rectangle([220 + i * 26, y + 2, 240 + i * 26, y + 22], fill=c, outline=(0, 0, 0))
    y += 32
    # a mod's own buttons from the game's screen, one row each, its label on the first
    for i, t in enumerate(("S", "M", "L")):
        if i == 0: d.text((24, y + 3), "Bust", font=SANS(14), fill=TEXT)
        keycap(d, 220, y, 44, 24, t, SANS(13)); y += 32
    d.text((12, y + 6), "Hair", font=SANS(15), fill=TEXT_HEAD); y += 36
    d.text((24, y + 3), "Hair style", font=SANS(14), fill=TEXT)
    d.rectangle([220, y, 400, y + 24], fill=SURF2, outline=BORDER_S); d.text((228, y + 3), "Bob", font=SANS(14), fill=TEXT)
    caption(d, 12, 300, "A mod's own buttons on the game's screen, as rows in ZeD's.")
    im.save(os.path.join(OUT, "v12_creation_mod_controls.png"))

def menu_background_mockup():
    # ZeD's desk (1920 x 1080, the desk picture at 4x): a main menu background mod's picture as the tube's desktop,
    # one more choice beside the painting, the game's video and the patterns. Mockup only, no code.
    k = 4
    desk = Image.open(os.path.join(ROOT, "42", "media", "textures", "ZeD", "mainmenu", "desk.png")).convert("RGBA")
    out = desk.resize((desk.width * k, desk.height * k), Image.NEAREST)
    tx, ty, tw, th = 120 * k, 30 * k, 240 * k, 180 * k
    # a stand-in for the mod's background (not its art): a dusk street and figures, dimmed as the wallpaper is
    bg = Image.new("RGB", (tw, th), (40, 22, 20))
    bd = ImageDraw.Draw(bg)
    for yy in range(th):
        c = int(30 + 60 * yy / th)
        bd.line([(0, yy), (tw, yy)], fill=(c + 20, c // 2, c // 3))
    bd.rectangle([0, th * 0.62, tw, th], fill=(26, 20, 18))
    for i in range(9):
        x = 60 + i * 100 + (i % 3) * 13
        bd.ellipse([x, th * 0.5, x + 22, th * 0.5 + 22], fill=(12, 10, 10))
        bd.rectangle([x + 2, th * 0.5 + 20, x + 20, th * 0.5 + 90], fill=(12, 10, 10))
    bg = Image.blend(bg, Image.new("RGB", (tw, th), (0, 0, 0)), 0.45)
    out.paste(bg, (tx, ty))
    d = ImageDraw.Draw(out)
    # ZeD's windows sit on the tube as on any desktop: the menu column, left
    d.rectangle([tx + 24, ty + 40, tx + 300, ty + 420], fill=SURF1, outline=BORDER_S)
    d.rectangle([tx + 25, ty + 41, tx + 299, ty + 68], fill=SURF2)
    d.text((tx + 120, ty + 45), "ZeD", font=SANS(18), fill=TEXT_HEAD)
    for i, t in enumerate(("Continue", "New game", "Load", "Options", "Mods")):
        keycap(d, tx + 44, ty + 90 + i * 56, 236, 40, t, SANS(16))
    # the Desktops choice in Options, the new entry picked
    ox, oy = tx + 440, ty + 300
    d.rectangle([ox, oy, ox + 460, oy + 300], fill=SURF1, outline=BORDER_S)
    d.text((ox + 14, oy + 10), "Desktop", font=SANS(18), fill=TEXT_HEAD)
    for i, (t, on) in enumerate((("Painting", False), ("Title video", False), ("Pattern", False), ("Main menu mod's background", True))):
        y = oy + 52 + i * 56
        if on: d.rectangle([ox + 1, y - 6, ox + 459, y + 38], fill=(70, 52, 22))
        d.text((ox + 24, y + 4), t, font=SANS(17), fill=TEXT_HEAD)
    caption(d, 20, 1040, "Mockup only: a main menu background mod's picture as one more desktop on ZeD's tube (L4D2 Zombie Siege background and its kind).", 22)
    out.convert("RGB").save(os.path.join(OUT, "v12_menu_background_on_desk.png"))

if __name__ == "__main__":
    menu_background_mockup()
    creation_controls_mockup()
    bbg_mockup()
    mech_picture_mockup()
    rfm_mockup()
    claims_mockup()
    tv_mockup()
    smoke_mockup()
    survival_hud_mockup()
    map_ink_mockup()
