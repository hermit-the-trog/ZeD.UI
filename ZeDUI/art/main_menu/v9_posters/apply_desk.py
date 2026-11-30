"""The 1.0 desk (the director, Nov 29 2026): the game's Project Zomboid poster (his own pixel version, graded into the
room) in place of the night-house poster, the soda can's wrap curved round the can, and the Hevey Dewis poster
restyled. Applied to the desk as it ships, both pictures: desk.png (the light on) and desk_lampdim.png (dimmer). The
dim picture's posters are darkened by the same ratio the old posters had between the two pictures.
    py apply_desk.py <in desk.png> <out.png>
Needs, beside it: hermit_pixel.png (his pixel poster) and hevey_full.png (from hevey.py, full colour).
"""
import sys
import numpy as np
from PIL import Image

HERE = __file__.rsplit("\\", 1)[0] if "\\" in __file__ else "."
A = np.asarray(Image.open(sys.argv[1]).convert("RGBA")).copy()
src = A.copy()
LIT = np.asarray(Image.open(sys.argv[3] if len(sys.argv) > 3 else sys.argv[1]).convert("RGBA")).astype(float)
B4 = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def ratio(x0, y0, x1, y1):
    """How much darker this picture is than the lit desk over a region (1 for the lit desk itself)."""
    a = src[y0:y1, x0:x1, :3].astype(float).mean(); b = LIT[y0:y1, x0:x1, :3].mean()
    return a / b if b else 1.0


# 1. the Project Zomboid poster: the old one down, the wall's own pixels carried through column by column, his pixel
#    poster (69 x 104 blocks, one block one desk pixel, its last 4 rows of street trimmed) graded into the room
PX1, PY0, PY1 = 97, 76, 175
r_pz = ratio(10, 78, 96, 174)
for y in range(PY0, PY1 + 1):
    t = (y - PY0) / (PY1 - PY0)
    ty = 72 if (y - 72) % 2 == 0 else 73
    by = 178 if (y - 178) % 2 == 0 else 179
    for x in range(1, PX1 + 1):
        A[y, x, :3] = src[by, x, :3] if t * 16 > B4[y % 4][x % 4] + 0.5 else src[ty, x, :3]
hp = np.asarray(Image.open(HERE + "/hermit_pixel.png").convert("RGB")).astype(float)
COLS, ROWS = 69, 104
bw, bh = hp.shape[1] / COLS, hp.shape[0] / ROWS
cells = np.array([[hp[int((r + 0.5) * bh), int((c + 0.5) * bw)] for c in range(COLS)] for r in range(ROWS)])[:100]
lumc = cells.mean(2, keepdims=True)
cells = lumc + (cells - lumc) * 0.55
g = (cells / 255) ** 1.3
g = g * np.array([0.30, 0.33, 0.38]) + np.array([0.012, 0.020, 0.045])
g = g * np.linspace(0.95, 1.08, COLS)[None, :, None]
art = np.clip(255 * g, 0, 255)
art[..., 0] = np.clip(art[..., 0] + np.linspace(0, 4, COLS)[None, :], 0, 255)
art = np.clip(art * min(1.0, r_pz), 0, 255).astype(np.uint8)
H, W = art.shape[:2]
x0 = round((8 + PX1 + 1) / 2 - W / 2)
A[PY0 + 1:PY0 + H + 1, x0 + 1:x0 + W + 1, :3] = (A[PY0 + 1:PY0 + H + 1, x0 + 1:x0 + W + 1, :3] * 0.55).astype(np.uint8)
A[PY0:PY0 + H, x0:x0 + W, :3] = art
A[PY0, x0:x0 + W, :3] = np.clip(art[0].astype(int) + 14, 0, 255)

# 2. the soda can: its dark wrap's top edge curves round the can, row 234 at the sides, 3 lower at the middle
X0, X1, SAG = 16, 57, 3
cx, half = (X0 + X1) / 2, (X1 - X0) / 2
for x in range(X0 + 1, X1):
    u = (x - cx) / half
    yn = 234 + int(round(SAG * np.sqrt(max(0.0, 1 - u * u))))
    for y in range(234, 240):
        A[y, x, :3] = src[232 + (y % 2), x, :3] if y < yn else src[238 + (y % 2), x, :3]

# 3. the Hevey Dewis poster, restyled (hevey.py's full-colour picture), graded as hevey.py does, in its frame
r_hd = ratio(398, 8, 466, 114)
hv = np.asarray(Image.open(HERE + "/hevey_full.png").convert("RGB")).astype(float)
g = (hv / 255.0) ** 1.05
g = g * np.array([0.20, 0.21, 0.25]) + np.array([0.006, 0.012, 0.034])
g = g * np.linspace(0.92, 1.06, hv.shape[1])[None, :, None]
A[8:114, 398:466, :3] = np.clip(255 * g * min(1.0, r_hd), 0, 255).astype(np.uint8)

Image.fromarray(A).save(sys.argv[2])
print("done", sys.argv[2], "dim ratios: poster %.2f, Hevey %.2f" % (r_pz, r_hd))
