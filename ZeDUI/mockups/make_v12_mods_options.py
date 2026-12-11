"""1.2 mockups (Dec 11 2026): the Mods screen's Sort (A to Z, kind, newest added, last updated; kind grouped under
headings) and Options' Find (several words, accents ignored, a section's or mod's name shows all its options, a count
per page). Dark theme, PZ Teal, Small text, at 1920x1080. Run from the repo root; writes
ZeDUI/mockups/v12_mods_sort.png and ZeDUI/mockups/v12_options_find.png."""
import os
from PIL import Image, ImageDraw, ImageFont

FONTS = os.path.join("ZeDUI", "workshop", "gallery", "fonts")
SANS = os.path.join(FONTS, "FiraSans-SemiBold.ttf")
MONO = os.path.join(FONTS, "FiraMono-Regular.ttf")
W, H = 1920, 1080


def hexc(s):
    return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))


def mix(a, b, t):
    return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3))


# Tokens.lua, dark + teal (alphas laid over the surface they sit on)
BACK = (18, 26, 34)
SURF1, SURF2, SURF3 = hexc("#141414"), hexc("#1C1C1C"), hexc("#242424")
BORDER, BORDER_S = hexc("#202020"), hexc("#383838")
ON_BAND = hexc("#030303")
TEXT, HEAD = (218, 218, 218), (212, 212, 212)
DIM = mix(SURF1, (161, 161, 161), 0.65)
ACCENT = hexc("#47A18C")
WARN, DANGER, POS, INFO = hexc("#C49A2A"), hexc("#C45A2A"), hexc("#7A9A34"), hexc("#5A8A9A")
SEL = mix(SURF1, ACCENT, 0.30)

F1 = ImageFont.truetype(SANS, 14)
F2 = ImageFont.truetype(SANS, 17)
F3 = ImageFont.truetype(MONO, 15)
FT = ImageFont.truetype(MONO, 16)


def tw(d, s, f):
    l, t, r, b = d.textbbox((0, 0), s, font=f)
    return r - l


def text(d, x, y, s, f, c, h=None):
    # y: the top of a line of height h (centered), or the text's top
    if h is not None:
        asc, desc = f.getmetrics()
        y = y + (h - (asc + desc)) // 2
    d.text((x, y), s, font=f, fill=c)


def rect(d, x, y, w, h, fill=None, line=None):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=fill, outline=line)


def button(d, x, y, label, primary=False, w=None):
    # the System 7 keycap: a 1 px outline, a light top-left and a dark bottom-right inside
    bw = w or tw(d, label, F3) + 32
    bh = 30
    rect(d, x, y, bw, bh, fill=SURF3, line=ACCENT if primary else BORDER_S)
    d.line([x + 1, y + 1, x + bw - 2, y + 1], fill=mix(SURF3, (255, 255, 255), 0.10))
    d.line([x + 1, y + 1, x + 1, y + bh - 2], fill=mix(SURF3, (255, 255, 255), 0.10))
    d.line([x + 1, y + bh - 2, x + bw - 2, y + bh - 2], fill=(0, 0, 0))
    d.line([x + bw - 2, y + 1, x + bw - 2, y + bh - 2], fill=(0, 0, 0))
    if primary:
        rect(d, x - 3, y - 3, bw + 6, bh + 6, line=ACCENT)
    text(d, x + (bw - tw(d, label, F3)) // 2, y, label, F3, ACCENT if primary else TEXT, bh)
    return bw


def checkbox(d, x, y, on, sz=15):
    rect(d, x, y, sz, sz, fill=SURF1, line=BORDER_S)
    if on:
        d.line([x + 3, y + 8, x + 6, y + 11], fill=TEXT, width=2)
        d.line([x + 6, y + 11, x + 12, y + 4], fill=TEXT, width=2)


def window(d, x, y, w, h, title):
    rect(d, x, y, w, h, fill=SURF1, line=BORDER_S)
    rect(d, x + 1, y + 1, w - 2, 34, fill=SURF2)
    d.line([x, y + 35, x + w - 1, y + 35], fill=BORDER_S)
    rect(d, x + 14, y + 9, 18, 18, line=DIM)
    d.line([x + 17, y + 12, x + 28, y + 23], fill=DIM)
    d.line([x + 28, y + 12, x + 17, y + 23], fill=DIM)
    text(d, x + 46, y, title, FT, HEAD, 36)


def tabs(d, x, y, w, items, active):
    rect(d, x + 1, y + 1, w - 2, 34, fill=SURF2)
    tx = x + 10
    ty = y + 35 - 28
    for t in items:
        tw_ = tw(d, t, F2) + 28
        on = t == active
        rect(d, tx, ty, tw_, 28 + (1 if on else 0), fill=SURF2 if on else SURF1)
        d.line([tx, ty, tx + tw_ - 1, ty], fill=BORDER_S)
        d.line([tx, ty, tx, ty + 27], fill=BORDER_S)
        d.line([tx + tw_ - 1, ty, tx + tw_ - 1, ty + 27], fill=BORDER_S)
        if not on:
            d.line([tx, ty + 27, tx + tw_ - 1, ty + 27], fill=BORDER_S)
        text(d, tx + 14, ty, t, F2, HEAD if on else DIM, 28)
        tx += tw_ + 4
    d.line([x, y + 35, x + w - 1, y + 35], fill=BORDER_S)


def find_row(d, x, y, w, q, extra_right=0):
    rect(d, x + 1, y, w - 2, 40, fill=SURF2)
    text(d, x + 10, y, "Find", F2, TEXT, 40)
    fx = x + 10 + tw(d, "Find", F2) + 10
    fw = w - (fx - x) - 10 - extra_right
    rect(d, fx, y + 7, fw, 26, fill=SURF1, line=BORDER_S)
    text(d, fx + 8, y + 7, q, F2, TEXT, 26)
    if q:
        cx = fx + 8 + tw(d, q, F2) + 1
        d.line([cx, y + 11, cx, y + 29], fill=TEXT)
    d.line([x, y + 40, x + w - 1, y + 40], fill=BORDER_S)
    return fx + fw


def label_note(d, x, y, s):
    # a mockup's caption, outside the window
    text(d, x, y, s, F2, (200, 200, 200))


# ---------------------------------------------------------------------------
# THE MODS SCREEN: Sort, then the list grouped by kind
# ---------------------------------------------------------------------------
def mod_row(d, x, y, w, on, name, sel=False, chips=(), second=None, rh=42, indent=0):
    if on:
        rect(d, x + 1, y, w - 2, rh, fill=ON_BAND)
    if sel:
        rect(d, x + 1, y, w - 2, rh, fill=SEL)
    d.line([x + 1, y + rh - 1, x + w - 2, y + rh - 1], fill=BORDER)
    checkbox(d, x + 10 + indent, y + (rh - 15) // 2, on)
    ix = x + 10 + indent + 15 + 8
    rect(d, ix, y + (rh - 24) // 2, 24, 24, fill=mix(SURF3, ACCENT, 0.25 if on else 0.08))
    nx = ix + 32
    nc = HEAD if on else DIM
    if second:
        text(d, nx, y + 4, name, F2, nc)
        text(d, nx, y + rh - 21, second, F1, DIM)
    else:
        text(d, nx, y, name, F2, nc, rh)
    cr = x + w - 10 - 16 - 8
    for c, col in chips:
        cw = tw(d, c, F1) + 22
        cr -= cw
        rect(d, cr, y + (rh - 18) // 2, cw, 18, line=BORDER_S)
        rect(d, cr + 5, y + (rh - 6) // 2, 6, 6, fill=col)
        text(d, cr + 15, y + (rh - 18) // 2, c, F1, TEXT, 18)
        cr -= 6


def kind_head(d, x, y, w, name, n, hh=30):
    rect(d, x + 1, y, w - 2, hh, fill=SURF2)
    d.line([x + 1, y + hh - 1, x + w - 2, y + hh - 1], fill=BORDER_S)
    text(d, x + 12, y, name, F2, HEAD, hh)
    text(d, x + 12 + tw(d, name, F2) + 8, y + 1, str(n), F1, DIM, hh)


def mods_window(d, x, y, w, h, sort_label, groups, second_of=None):
    window(d, x, y, w, h, "Project Zomboid  +  Mods")
    pad = 12
    by = y + 36 + pad
    bh = h - 36 - pad * 2 - 62
    lw = int((w - pad * 3) * 0.48)
    # the list's box
    lx = x + pad
    rect(d, lx, by, lw, bh, fill=SURF1, line=BORDER_S)
    tabs(d, lx, by, lw, ["All (214)", "On (63)", "Off (151)", "Starred (4)", "Maps (9)", "Problems (1)"], "All (214)")
    fy = by + 36
    # Find, then Sort and Hide incompatible at its right
    hide = "Hide incompatible"
    sort = "Sort: " + sort_label
    sw = tw(d, sort, F3) + 32
    hw = 15 + 7 + tw(d, hide, F2) + 16
    fe = find_row(d, lx, fy, lw, "", extra_right=sw + 10 + hw)
    button(d, fe + 10, fy + 5, sort, w=sw)
    checkbox(d, fe + 10 + sw + 12, fy + 12, False)
    text(d, fe + 10 + sw + 12 + 22, fy, hide, F2, TEXT, 40)
    ry = fy + 41
    for g in groups:
        if g[0]:
            kind_head(d, lx, ry, lw, g[0], len(g[1]))
            ry += 30
        for r in g[1]:
            on, name = r[0], r[1]
            chips = r[2] if len(r) > 2 else ()
            second = second_of(r) if second_of else None
            mod_row(d, lx, ry, lw, on, name, sel=(name == "Mod Options" and g[0] is not None), chips=chips, second=second)
            ry += 42
            if ry > by + bh - 42:
                break
        if ry > by + bh - 42:
            break
    # the info pane
    px = lx + lw + pad
    pw = w - (px - x) - pad
    rect(d, px, by, pw, bh, fill=SURF1, line=BORDER_S)
    tabs(d, px, by, pw, ["About", "Options", "Files"], "About")
    cy = by + 36 + 14
    rect(d, px + 14, cy, 128, 128, fill=mix(SURF3, ACCENT, 0.25))
    text(d, px + 156, cy + 4, "Mod Options", F2, HEAD)
    text(d, px + 156, cy + 28, "by a modder", F1, DIM)
    kv = [("Kind", "Framework: 7 of your mods need it"), ("Added", "Before ZeD-GUI counted"), ("Version", "1.4"),
          ("Game", "42.12 to any"), ("ModID", "ModOptions"), ("Workshop", "Installed, updated 3 days ago")]
    ky = cy + 146
    for k, v in kv:
        text(d, px + 14, ky, k, F1, ACCENT, 22)
        text(d, px + 14 + 96, ky, v, F2, TEXT, 22)
        ky += 24
    # the band
    sy = y + h - 62
    d.line([x + 1, sy, x + w - 2, sy], fill=BORDER_S)
    button(d, x + pad, sy + 16, "Back")
    button(d, x + pad + 90, sy + 16, "Profiles")
    button(d, x + pad + 210, sy + 16, "Load order")
    button(d, x + w - pad - 100, sy + 16, "Accept", primary=True, w=96)
    # the help band
    return lx, by, lw, bh


def mods_mockup():
    im = Image.new("RGB", (W, H), BACK)
    d = ImageDraw.Draw(im)
    groups = [
        ("Frameworks", [(True, "Mod Options"), (True, "tsarslib"), (True, "Common Sense Library"), (False, "Moodles in Lua")]),
        ("Maps", [(True, "Raven Creek"), (False, "Grapeseed"), (True, "Fort Redstone", (("2 conflicts", WARN),))]),
        ("Vehicles", [(True, "KI5 Vehicles Core"), (False, "Autotsar Trailers")]),
        ("Clothing", [(True, "Authentic Z")]),
        ("Textures", [(False, "Retexture Pack")]),
        ("Gameplay", [(True, "Better Sorting"), (True, "True Music")]),
    ]
    mods_window(d, 60, 50, 1800, 940, "Kind", groups)
    label_note(d, 60, 1006, "Sort cycles: A to Z, Kind, Newest added, Last updated. Kind puts each mod under a heading; "
                             "the info pane says the kind and why.")
    label_note(d, 60, 1032, "Help band on Sort: \"Sort: A to Z, by kind, newest added or last updated. Click for the next.\"")
    p = os.path.join("ZeDUI", "mockups", "v12_mods_sort.png")
    im.save(p)

    # the same list by Last updated: no headings, when under each name
    im2 = Image.new("RGB", (W, H), BACK)
    d2 = ImageDraw.Draw(im2)
    when = {"True Music": "Updated today", "Fort Redstone": "Updated yesterday", "Mod Options": "Updated 3 days ago",
            "Better Sorting": "Updated 2 weeks ago", "Raven Creek": "Updated 5 months ago", "Authentic Z": "Updated 1 year ago",
            "My local mod": "Not from the Workshop"}
    rows = [(True, "True Music"), (True, "Fort Redstone", (("Update", INFO),)), (True, "Mod Options"), (True, "Better Sorting"),
            (True, "Raven Creek"), (True, "Authentic Z"), (False, "My local mod")]
    mods_window(d2, 60, 50, 1800, 940, "Last updated", [(None, rows)], second_of=lambda r: when.get(r[1]))
    label_note(d2, 60, 1006, "Last updated: Steam's date, newest first; mods not from the Workshop last. "
                              "Newest added: when the game first listed the mod, newest first.")
    p2 = os.path.join("ZeDUI", "mockups", "v12_mods_sort_updated.png")
    im2.save(p2)
    print(p, p2)


# ---------------------------------------------------------------------------
# OPTIONS: Find with several words, accents ignored, a count per page
# ---------------------------------------------------------------------------
def options_mockup():
    im = Image.new("RGB", (W, H), BACK)
    d = ImageDraw.Draw(im)
    x, y, w, h = 160, 50, 1600, 940
    window(d, x, y, w, h, "Project Zomboid  +  Options")
    pad = 12
    by = y + 36 + pad
    bh = h - 36 - pad * 2 - 62
    pw = 262
    rect(d, x + pad, by, pw, bh, fill=SURF1, line=BORDER_S)
    find_row(d, x + pad, by, pw, "shadow light")
    pages = [("ZeD setup", 0), ("Display", 2), ("Graphics", 0), ("Audio", 0), ("Controls", 0), ("Accessibility", 0),
             ("Multiplayer", 0), ("Mods", None), ("Better Lighting", 3), ("Mod Options", 0), ("True Music", 0)]
    py = by + 41
    for name, n in pages:
        if n is None:
            text(d, x + pad + 10, py, name, F2, DIM, 30)
            py += 30
            continue
        sub = name in ("Better Lighting", "Mod Options", "True Music")
        tx = x + pad + (26 if sub else 10)
        text(d, tx, py, name, F2, TEXT if n else DIM, 30)
        if n:
            s = str(n)
            text(d, x + pad + pw - 12 - tw(d, s, F2), py, s, F2, ACCENT, 30)
        py += 30
    # the rows
    rx = x + pad * 2 + pw
    rw = w - (rx - x) - pad
    rect(d, rx, by, rw, bh, fill=SURF1, line=BORDER_S)
    ry = by + 8

    def head(t):
        nonlocal ry
        text(d, rx + 14, ry, t, F2, ACCENT, 34)
        d.line([rx + 14, ry + 33, rx + rw - 14, ry + 33], fill=BORDER_S)
        ry += 38

    def row(label, value, hi=False):
        nonlocal ry
        if hi:
            rect(d, rx + 1, ry, rw - 2, 36, fill=SEL)
        text(d, rx + 28, ry, label, F2, TEXT, 36)
        bx = rx + rw - 14 - 300
        rect(d, bx, ry + 5, 300, 26, fill=SURF2, line=BORDER_S)
        text(d, bx + 8, ry + 5, value, F2, TEXT, 26)
        d.polygon([(bx + 300 - 20, ry + 15), (bx + 300 - 10, ry + 15), (bx + 300 - 15, ry + 21)], fill=DIM)
        ry += 36

    head("Display")
    row("Lighting quality", "High", hi=True)
    row("Sun shadows", "On")
    head("Better Lighting")
    row("Light radius", "Normal")
    row("Soft shadows", "On")
    row("Shadow light at dusk", "On")
    # the help band
    hy = by + bh - 70
    rect(d, rx + 1, hy, rw - 2, 69, fill=SURF2)
    d.line([rx + 1, hy, rx + rw - 2, hy], fill=BORDER_S)
    text(d, rx + 14, hy + 10, "Lighting quality: how many lights and shadows the game works out at once.", F2, TEXT)
    sy = y + h - 62
    d.line([x + 1, sy, x + w - 2, sy], fill=BORDER_S)
    button(d, x + pad, sy + 16, "Back")
    button(d, x + pad + 90, sy + 16, "Defaults")
    button(d, x + w - pad - 100, sy + 16, "Apply", primary=True, w=96)
    label_note(d, 160, 1006, "Find: every word must match, in any order; accents and case ignored (lumiere finds Lumière). "
                              "A page's, section's or mod's name matches all its options.")
    label_note(d, 160, 1032, "While Find has words each page shows how many options it found, in the accent; a page with none dims.")
    p = os.path.join("ZeDUI", "mockups", "v12_options_find.png")
    im.save(p)
    print(p)


if __name__ == "__main__":
    mods_mockup()
    options_mockup()
