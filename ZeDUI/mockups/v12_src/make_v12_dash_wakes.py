"""v12 #10 (Dec 11 2026): with the HUD faded (left alone), the dash comes back up when the car needs a look: fuel
under 15%, the battery flat with the key on, the engine stopping, the engine's condition falling under 30% or a hit
that takes a tenth off it at once. Writes ZeDUI/mockups/v12_dash_wakes.png."""
import os
from PIL import Image
from zedmock import *

SHOT = os.path.join(REPO, "ZeDUI", "qa", "archive", "dash_r6", "four_dashes_k1.png")
dash = Image.open(SHOT).convert("RGBA").crop((0, 196, 800, 372))     # the Franklin, from QA's dash shots


def scene(main, X0, with_dash, lamp):
    cv = Canvas(960, 1080)
    ground(cv, 480, 300, span=30, seed=11, tw=64, th=32, road=(5, 9))
    x0 = 0
    # the car on the road, seen from above at an angle
    cx, cy = x0 + 470, 520
    cv.poly([(cx - 70, cy), (cx + 10, cy - 40), (cx + 90, cy), (cx + 10, cy + 40)], fill=(140, 30, 30, 255), outline=(40, 10, 10, 255))
    cv.poly([(cx - 20, cy), (cx + 10, cy - 15), (cx + 40, cy), (cx + 10, cy + 15)], fill=(40, 60, 80, 255))
    if with_dash:
        dx, dy = 80, 1080 - dash.height - 10
        l2 = cv.layer(); l2.paste(dash, (dx, dy), dash); cv.over(l2)
        if lamp:   # the fuel gauge's needle near E and its lamp lit
            cv.frame(dx + 205, dy + 30, 56, 56, C["warning"], 2)
            cv.text("Fuel under 15%", dx + 233, dy - 18, F2, C["warning"], "ma")
    main.im.paste(cv.im, (X0, 0))


cv = Canvas()
scene(cv, 0, False, False)
scene(cv, 960, True, True)
cv.rect(959, 0, 2, 1080, (0, 0, 0, 255))
fps(cv)
cv.rect(20, 30, 900, 44, (12, 12, 12, 210))
cv.text("Left alone 10 seconds: the HUD has faded, the dash with it (as now).", 36, 52, F2, C["text"], "lm")
cv.rect(980, 30, 920, 160, (12, 12, 12, 210))
cv.text("The car needs a look: the dash comes back up, the HUD with it, then fades again.", 996, 52, F2, C["text"], "lm")
y = 80
for s in ("Fuel under 15% (the fuel lamp lights)", "The battery flat with the key on",
          "The engine stops: a stall, or turned off", "The engine under 30% (its lamp goes red), or a hit that takes a tenth off it"):
    dot(cv, 1000, y + 4, C["warning"])
    cv.text(s, 1016, y + 7, F2, C["text"], "lm")
    y += 24
cv.save(os.path.join(REPO, "ZeDUI", "mockups", "v12_dash_wakes.png"))
print("ok")
