"""1.2 (Dec 12 2026): Nitro Booster (3822785865) on ZeD's dash. The mod's own button sits on the game's dash, which is
hidden under ZeD's, so its state shows as a mark on the plate's top edge (ZeD.Dashboard.addExtra, as Mask Filter
Indicator's): the word and ten blocks, green when ready, blue while it fires, filling back up while it recharges.
The plates are drawn by the real dash code (ZeDUI/tools/dashpx/luacli.py). Writes ZeDUI/mockups/v12_nitro_mark.png."""
import os, sys, glob
from PIL import Image
from zedmock import *

DASHPX = os.path.join(REPO, "ZeDUI", "tools", "dashpx")
sys.path.insert(0, DASHPX)
os.chdir(DASHPX)
import luacli, luatest as LT

MARK = r'''
local BLUE, GREEN = "#5ab0ff", "#58d858"
NITRO_ST = %s
ZeD.Dashboard.addExtra("NitroMock", { state = function() return NITRO_ST end,
  cell = function(st) return "Nitro", "ready" end,
  mark = function(cv, x, y, ink, shadow, st)
    local P = ZeD.Px
    local sh = shadow and P.color(shadow) or nil
    local wc = (st.state == "fire") and P.color(BLUE) or ink
    local w = P.text(cv, "NITRO", x, y, wc, "35", 1, "l", nil, shadow) or 0
    local bx = x + w + 3
    local lit = 10
    if st.state == "cool" then lit = math.floor(st.back * 10) end
    local bc = (st.state == "ready") and P.color(GREEN) or ((st.state == "fire") and P.color(BLUE) or ink)
    for i = 0, 9 do
      if i < lit then
        if sh then P.rect(cv, bx + i * 3 + 1, y + 1, 2, 5, sh) end
        P.rect(cv, bx + i * 3, y, 2, 5, bc)
      else P.rect(cv, bx + i * 3, y, 2, 5, ink, 0.3) end
    end
    return w + 3 + 29
  end })
'''

DID = "van"


def plate(st, k):
    s = dict(LT.STATE_DRIVE); s["radio"] = LT.DZ.DESIGNS[DID][6]; s["hasLightbar"] = False
    rec, *_ = luacli.run(DID, s, k=k, lua_after=(MARK % st) if st else None)
    return rec.image().convert("RGBA")


SHOT = sorted(glob.glob(os.path.join(REPO, "..", "..", "qa_v12", "bind", "*.png")))
SHOT = SHOT[0] if SHOT else None

cv = Canvas()
if SHOT:
    bg = Image.open(SHOT).convert("RGBA").crop((0, 760, 3840, 2160)).resize((1920, 700))
    cv.im.paste(bg, (0, 380))
cv.rect(0, 0, 1920, 380, (20, 20, 20, 255))
fps(cv)

cv.text("Nitro Booster on ZeD's dash", 40, 40, F4, C["head"])
cv.text("The mod's button sits on the game's dash, hidden under ZeD's. Its state shows as a mark on the top edge, as the gas mask's filter does.",
        40, 66, F2, C["text"])
cv.text("Firing stays the mod's own: W twice. On the simple dash the same reads as a line in its readouts: Nitro: ready.", 40, 86, F2, C["text"])

states = (('{state="ready"}', "Ready (green)"), ('{state="fire"}', "Firing (blue)"), ('{state="cool", back=0.4}', "Filling back up"))
x = 40
for st, label in states:
    im = plate(st, 1)
    crop = im.crop((0, 0, 130, 22)).resize((520, 88), Image.NEAREST)
    cv.text(label, x, 130, F2, C["text"])
    lay = cv.layer(); lay.paste(crop, (x, 152), crop); cv.over(lay)
    x += 600

cv.text("Without the mod nothing is added: the edge stays plain.", 40, 270, F2, C["dim"])

full = plate('{state="ready"}', 2)
full = full.resize((full.width * 3 // 4, full.height * 3 // 4), Image.LANCZOS)
dx, dy = (1920 - full.width) // 2, 1080 - full.height - 10
lay = cv.layer(); lay.paste(full, (dx, dy), full); cv.over(lay)
cv.save(os.path.join(REPO, "ZeDUI", "mockups", "v12_nitro_mark.png"))
print("ok", SHOT)
