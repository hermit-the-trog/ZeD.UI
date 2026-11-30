"""The 1.0 Hevey Dewis poster (Nov 30 2026): the same wall, name, triangle and box as hevey.py, with QA's in-game
headshot of an invented character (light blue shirt, feathered hair, facing you) pixelized in place of the hand-drawn
face. The director picked it over the drawn face.
    py hevey_photo.py <headshot.png> <out_full.png>
"""
import os
import sys
import numpy as np
from PIL import Image

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hevey.py")   # hevey.py beside this file
s = open(SRC, encoding="utf-8").read()
head = s[:s.index("# the shirt:")]
fontdefs = s[s.index("# the name: HEVEY"):s.index("# the portrait moves")]
name = s[s.index("# the name at twice"):s.index('Image.fromarray(img).save("hevey_full.png")')]
g = {}
exec(head, g)
img, W, H, P = g["img"], g["W"], g["H"], g["P"]

# the headshot: the figure cut from its plain gray backdrop, head and shoulders, box-filtered to the poster's pixels
ph = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(float)
bg = np.median(np.concatenate([ph[:40].reshape(-1, 3), ph[:, :40].reshape(-1, 3)]), 0)
mask = (np.abs(ph - bg).sum(2) > 30).astype(float)
ys, xs = np.nonzero(mask)
top = ys.min()
rows = np.nonzero(mask[top:top + 1200].sum(1) > 0)[0]
head_cols = np.nonzero(mask[top:top + 300].sum(0) > 0)[0]
hcx = (head_cols.min() + head_cols.max()) / 2                     # the head's middle, from its top 300 rows
TOP_Y, FOOT_Y, HEAD_X = 40, H, 25                                  # where the head sits on the poster
SPAN = min(ph.shape[0] - top, 1480)                                # head to mid-chest
k = (FOOT_Y - TOP_Y) / SPAN
ph = ph[:top + SPAN]; mask = mask[:top + SPAN]                         # one poster pixel per this many photo pixels
cw = int(round(W / k))
x0 = int(round(hcx - HEAD_X / k))
crop = np.zeros(((ph.shape[0] - top), cw, 3)); cm = np.zeros(crop.shape[:2])
sx0, sx1 = max(0, x0), min(ph.shape[1], x0 + cw)
crop[:, sx0 - x0:sx1 - x0] = ph[top:, sx0:sx1]; cm[:, sx0 - x0:sx1 - x0] = mask[top:, sx0:sx1]
ph_h = FOOT_Y - TOP_Y
pix = np.asarray(Image.fromarray(crop.astype(np.uint8)).resize((W, ph_h), Image.BOX)).astype(float)
cov = np.asarray(Image.fromarray((cm * 255).astype(np.uint8)).resize((W, ph_h), Image.BOX)).astype(float) / 255
# undo the backdrop's tint at the edges, then a small palette like the rest of the desk's pixel art
pix = np.where(cov[..., None] > 0.05, (pix - bg * (1 - cov[..., None])) / np.maximum(cov[..., None], 0.05), pix)
pix = np.clip(pix * 1.08, 0, 255)
q = Image.fromarray(pix.astype(np.uint8)).quantize(14, method=Image.MEDIANCUT).convert("RGB")
pix = np.asarray(q)
on = cov > 0.5
img[TOP_Y:FOOT_Y][on] = pix[on]

g2 = {"img": img, "W": W, "H": H, "P": P, "np": np}
exec(fontdefs, g2)
exec(name, g2)
Image.fromarray(g2["img"]).save(sys.argv[2])
print("wrote", sys.argv[2], "scale 1 px =", round(1 / k, 1), "photo px")
