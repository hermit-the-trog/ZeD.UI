"""v12 #8 (Dec 11 2026): the action bar's fill red to yellow to green as the job goes, a ZeD setup choice (Action
bar fill: Accent, the default as now, or Red to green). Writes ZeDUI/mockups/v12_action_bar_ryg.png."""
import os
from PIL import Image, ImageDraw
from zedmock import *

K = 3   # the bar's pixel art at 3x (the 1080p root scale x the game's bar size option)
TRACK, SEG, FRAME = (0x1A, 0x1A, 0x1E, 255), (0x33, 0x33, 0x38, 255), hx("#383838")
DANGER, WARN, POS = hx("#C45A2A"), hx("#C49A2A"), hx("#7A9A34")


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)


def ryg(f):
    return mix(DANGER, WARN, f * 2) if f < 0.5 else mix(WARN, POS, (f - 0.5) * 2)


def units(cv, x, y, w, h, c):
    cv.rect(x, y, w * K, h * K, c)


def pixtext(cv, s, x, y, px, c):
    """The bubble's capitals (the game draws them in its 5 x 7 and 3 x 5 pixel faces), K times up."""
    cv.text(s, x, y, font("mono", int(px * K * 1.25)), c)


def detailed(cv, x, y, f, fill, label, count, item):
    W = 84
    cv.rect(x - 4 * K, y - 4 * K, (W + 8) * K, 32 * K, (20, 20, 20, 245))
    cv.frame(x - 4 * K, y - 4 * K, (W + 8) * K, 32 * K, (200, 200, 200, 255), K)
    for i, (dx, dy, s) in enumerate(((30, 30, 5), (26, 37, 4), (23, 43, 3))):   # the trail of small bubbles
        cv.rect(x + dx * K, y + dy * K, s * K, s * K, (20, 20, 20, 245))
        cv.frame(x + dx * K, y + dy * K, s * K, s * K, (200, 200, 200, 255), K)
    pixtext(cv, label, x, y - 2 * K, 7, C["accent"])
    pixtext(cv, count, x + (W - 14) * K, y - 2 * K, 7, C["text"])
    pixtext(cv, item, x, y + 9 * K, 5, (170, 170, 170, 255))
    by = y + 18 * K
    units(cv, x, by, W, 6, TRACK)
    fw = max(2, int((W - 2) * f + 0.5))
    units(cv, x + K, by + K, fw, 4, fill)
    for i in range(1, 12):                                       # the queue's notches, 12 sheets
        cv.rect(x + K + int((W - 2) * i / 12) * K, by + K, K, 4 * K, SEG)
    cv.frame(x, by, W * K, 6 * K, FRAME, K)


def simple(cv, x, y, f, fill):
    W, H = 53, 9
    units(cv, x, y, W, H, FRAME); units(cv, x + K, y + K, W - 2, H - 2, TRACK)
    full = int(f * 10)
    for i in range(10):
        sx = x + (2 + i * 5) * K
        units(cv, sx, y + 2 * K, 4, 5, fill if i < full else SEG)
        if i < full:
            units(cv, sx, y + 2 * K, 4, 1, mix(fill, (255, 255, 255, 255), 0.25))


cv = Canvas(bg=(66, 78, 52, 255))
ground(cv, 900, 300, span=40, seed=3, tw=64, th=32)
fps(cv)
cv.rect(40, 40, 1100, 1030, (10, 10, 10, 120))
cv.text("Action bar fill: Accent (as now, the default)", 70, 60, F4, C["head"])
cv.text("Action bar fill: Red to green", 70, 540, F4, C["head"])
for row, (y0, mode) in enumerate(((100, "accent"), (580, "ryg"))):
    for i, f in enumerate((0.25, 0.55, 0.9)):
        x0 = 80 + i * 350
        fill = C["accent"] if mode == "accent" else ryg(f)
        n = int(f * 12)
        detailed(cv, x0 + 10, y0 + 30, f, fill, "RIPPING", "%d/12" % (n + 1), "SHEET")
        person(cv, x0 + 120, y0 + 330, 3)
        simple(cv, x0 + 30, y0 + 370, f, fill)
        cv.text("%d%%" % int(f * 100), x0 + 115, y0 + 405, F2, C["dim"], "ma")
cv.text("The Detailed bar (Full) and the Simple one (Lite) take the same fill. Done stays green, stopped grey.", 70, 1040,
        F2, C["text"])

# ---- ZeD setup, the HUD group ---------------------------------------------------------------------
WX, WY, WW, WH = 1180, 260, 700, 460
window(cv, WX, WY, WW, WH, "ZeD setup")
y = WY + 40
cv.text("HUD", WX + 16, y, F1, C["accent"]); y += 22
divider(cv, WX + 12, y, WW - 24, True); y += 6
rows = (("Moodles", ("Right", "Left", "Bottom"), 0), ("Watch", ("On the belt", "In the corner"), 0),
        ("Fade when left alone", ("Off", "10 s", "30 s", "60 s"), 1), ("Action bar fill", ("Accent", "Red to green"), 1))
for name, items, pick in rows:
    hl = name == "Action bar fill"
    if hl:
        cv.rect(WX + 12, y, WW - 24, 34, C["accent"][:3] + (26,))
    cv.text(name, WX + 24, y + 17, F2, C["text"], "lm")
    rx = WX + 250
    for j, it in enumerate(items):
        cv.frame(rx, y + 11, 12, 12, C["borderS"])
        if j == pick:
            cv.rect(rx + 3, y + 14, 6, 6, C["accent"])
        cv.text(it, rx + 18, y + 17, F2, C["text"] if j == pick else C["dim"], "lm")
        rx += 34 + cv.tw(it, F2)
    if hl:
        cv.frame(WX + 12, y, WW - 24, 34, C["accent"], 2)
    y += 34
    divider(cv, WX + 12, y, WW - 24)
helpband(cv, WX + 1, WY + WH - 27, WW - 2, "Action bar fill",
         "Red to green: the bar fills red, then yellow, then green as the job goes.")
cv.text("Default: Accent", WX + WW - 16, WY + WH - 50, F2, C["dim"], "ra")
cv.save(os.path.join(REPO, "ZeDUI", "mockups", "v12_action_bar_ryg.png"))
print("ok")
