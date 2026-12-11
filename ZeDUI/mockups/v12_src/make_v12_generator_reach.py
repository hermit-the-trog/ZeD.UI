"""v12 #6 (Dec 11 2026): the squares a generator powers, outlined on the ground of the floor you stand on, while
its card is open; the card's new Reach row with its switch. Writes ZeDUI/mockups/v12_generator_reach.png."""
import os
from zedmock import *

R = 20
cv = Canvas()
OX, OY = 640, 520           # the generator's tile on screen (zoomed out: 32 x 16 tiles)
ground(cv, OX, OY, span=70, house=(-9, -6, 3, 4), road=(13, 15))

# the powered squares: the game's test, distance from the centres squared <= R * R
def powered(x, y):
    return x * x + y * y <= R * R
ring = [(x, y) for y in range(-R - 1, R + 2) for x in range(-R - 1, R + 2)
        if powered(x, y) and not (powered(x - 1, y) and powered(x + 1, y) and powered(x, y - 1) and powered(x, y + 1))]
tiles(cv, ring, OX, OY, C["positive"], 120)

# house walls (a plain outline), the generator outside its side, the survivor beside it
pts = [iso(-9, -6, OX, OY), iso(4, -6, OX, OY), iso(4, 5, OX, OY), iso(-9, 5, OX, OY)]
for i in range(4):
    a, b = pts[i], pts[(i + 1) % 4]
    cv.poly([a, b, (b[0], b[1] - 40), (a[0], a[1] - 40)], fill=(150, 140, 125, 120), outline=(90, 80, 70, 255))
gx, gy = iso(6, 0, OX, OY)
cv.poly([(gx - 10, gy - 4), (gx + 10, gy - 4), (gx + 10, gy - 20), (gx - 10, gy - 20)], fill=(170, 40, 30, 255))
cv.rect(gx - 10, gy - 22, 20, 3, (60, 60, 60, 255))
px, py = iso(7, 2, OX, OY)
person(cv, px, py)
fps(cv)

# ---- the World window, the generator card --------------------------------------------------------
WX, WY, WW, WH = 1300, 120, 560, 840
window(cv, WX, WY, WW, WH, "World")
x0, w = WX + 14, WW - 28 - 40
strip = WX + WW - 40
cv.rect(strip, WY + 25, 39, WH - 26, C["surf2"])
divider(cv, strip, WY + 25, 1, True)
for i in range(6):
    cv.frame(strip + 8, WY + 36 + i * 36, 24, 24, C["borderS"])
cv.rect(strip + 8, WY + 36, 24, 24, C["accent"][:3] + (90,))

y = WY + 34
cv.frame(x0, y, 22, 22, C["borderS"]); cv.text("<", x0 + 11, y + 11, F2, C["text"], "mm")
cv.rect(x0 + 30, y + 3, 16, 16, (170, 40, 30, 255))
cv.text("Generator", x0 + 54, y + 11, F4, C["head"], "lm")
pw = cv.tw("Running", F1) + 22
px0 = x0 + 62 + cv.tw("Generator", F4)
cv.frame(px0, y + 2, pw, 18, C["borderS"]); dot(cv, px0 + 6, y + 8, C["positive"])
cv.text("Running", px0 + 16, y + 11, F1, C["text"], "lm")
y += 34
bx = x0
for word, prim, dis in (("Turn off", True, False), ("Add fuel", False, True), ("Fix", False, True),
                        ("Disconnect", False, True), ("Take", False, True)):
    bx += button(cv, bx, y, word, primary=prim, disabled=dis) + 6
y += 34
divider(cv, x0, y, w)
y += 10
pw_, ph_ = cv.paste(os.path.join(TEX, "physpx", "gen_red@450.png"), x0 + (w - 450) // 2, y)
y += ph_ + 6
# run time | fuel
half = w // 2
cv.text("Run time left", x0, y + 4, F1, C["accent"]); cv.text("33:20 hrs", x0 + half - 8, y + 4, F3, C["text"], "ra")
cv.text("Fuel", x0 + half + 8, y + 4, F1, C["accent"]); cv.text("6.4 of 10 L", x0 + w, y + 4, F3, C["text"], "ra")
y += 26
divider(cv, x0, y, w)
y += 8
cv.text("Condition", x0, y + 2, F1, C["accent"]); cv.text("82%", x0 + w, y + 2, F3, C["text"], "ra")
fillbar(cv, x0 + 120, y + 2, w - 170, 0.82, C["positive"])
y += 26
divider(cv, x0, y, w)
y += 8
# the new row: Reach | 20 tiles | Off On
rowh = 30
fx = x0 + w - (2 * (max(cv.tw("Off", F2), cv.tw("On", F2), 14) + 16) + 2)
cv.rect(x0 - 4, y - 2, w + 8, rowh + 2, C["accent"][:3] + (26,))
cv.text("Reach", x0, y + rowh // 2, F1, C["accent"], "lm")
cv.text("20 tiles", fx - 8, y + rowh // 2, F2, C["text"], "rm")
switch(cv, fx, y + 4, True)
cv.frame(fx - 2, y + 2, x0 + w - fx + 4, 26, C["accent"], 2)      # the controller's focus mark
y += rowh
divider(cv, x0, y, w)
y += 14
cv.text("Powering", x0, y, F1, C["accent"]); cv.text("3", x0 + w, y, F1, C["dim"], "ra")
y += 18
divider(cv, x0, y, w)
for name, val in (("Fridge", "0.0800 L/h"), ("Light switch", "0.0020 L/h"), ("Generator", "0.0200 L/h")):
    y += 4
    cv.text(name, x0 + 4, y + 10, F2, C["text"], "lm"); cv.text(val, x0 + w - 2, y + 10, F3, C["text"], "rm")
    y += 20
    divider(cv, x0, y, w)
y += 6
cv.text("0.1020 L/h", x0 + w - 2, y + 10, F3, C["text"], "rm")
cv.text("Total", x0 + w - 2 - cv.tw("0.1020 L/h", F3) - 12, y + 10, F3, C["text"], "rm")
helpband(cv, WX + 1, WY + WH - 27, WW - 42, "Reach",
         "Outlines the squares this generator powers on the floor you stand on.")

# ---- the caption (not part of the game) ----------------------------------------------------------
cv.rect(24, 1000, 1240, 56, (12, 12, 12, 210))
cv.text("While the generator's card is open: the edge of its reach outlined on this floor (green running, grey off).",
        40, 1014, F2, C["text"])
cv.text("Upstairs or in the basement: the same outline wherever its power reaches; 'Not this floor' where it does not.",
        40, 1034, F2, C["dim"])
cv.save(os.path.join(REPO, "ZeDUI", "mockups", "v12_generator_reach.png"))
print("ok")
