"""The Hevey Dewis and the Reporters poster, restyled after a 1983 album cover (the director, Nov 29 2026: "use them as a
style guide"): a pale cinder-block wall, one man's portrait from the shoulders up in a light blue shirt, and the band's
name top right in slanted lettering over a dashed triangle, with a small boxed line under it. The face is invented and
drawn by hand: flat shapes and every feature placed, no photo traced.
    py hevey.py <desk.png> <out.png>      the picture is 68 x 106, inside the frame at x 398-465, y 8-113
"""
import sys
import numpy as np
from PIL import Image

W, H = 68, 106
P = {  # full-strength colours; graded into the room afterwards
    "wall": (138, 144, 148), "wall2": (146, 152, 156), "mortar": (112, 118, 124),
    "hair0": (52, 36, 24), "hair1": (96, 68, 40), "hair2": (150, 116, 66),
    "skin0": (128, 84, 66), "skin1": (186, 136, 108), "skin2": (222, 176, 146), "skin3": (238, 200, 172),
    "eye": (232, 232, 228), "iris": (76, 120, 168), "brow": (64, 44, 30), "lip": (150, 88, 76), "mouth": (92, 52, 46),
    "shirt0": (88, 132, 172), "shirt1": (126, 176, 212), "shirt2": (160, 202, 228),
    "ink": (30, 30, 36), "dash": (70, 72, 78), "paper": (236, 238, 236),
}
img = np.zeros((H, W, 3), np.uint8)
yy, xx = np.mgrid[0:H, 0:W]


def fill(mask, c): img[mask] = P[c]


# the wall: cinder blocks 16 x 8, every other course shifted half a block, mortar lines, a faint checker
fill(np.ones((H, W), bool), "wall")
fill(((xx + yy) % 2 == 0) & (yy % 8 < 3), "wall2")
fill(yy % 8 == 7, "mortar")
fill((((xx + (yy // 8 % 2) * 8) % 16) == 15) & (yy % 8 != 7), "mortar")
wall_img = img.copy()

# the shirt: shoulders out to the frame at the foot, a collar open at the neck
CX = 28
shirt = (yy >= 88) & (np.abs(xx - CX) <= 13 + (yy - 88) * 2.6)
fill(shirt, "shirt1")
fill(shirt & (xx < CX - 10 + (yy - 88) * 0.3), "shirt0")           # the shadow side
fill(shirt & (xx > CX + 16) & (yy > 92), "shirt2")                 # the lit shoulder
for s_ in (-1, 1):                                                 # the collar's two points
    for i in range(7):
        y = 87 + i
        for x in range(CX + s_ * (4 + i // 2), CX + s_ * (10 - i // 2), s_):
            img[y, x] = P["shirt2"] if s_ > 0 else P["shirt1"]
        img[y, CX + s_ * (10 - i // 2)] = P["shirt0"]

# the neck and the head: a long face with a square jaw, shaded round its curve, lit from the right
neck = (yy >= 78) & (yy <= 92) & (np.abs(xx - CX) <= 7)
fill(neck, "skin1"); fill(neck & (xx < CX - 2), "skin0"); fill(neck & (yy >= 89) & (np.abs(xx - CX) <= 3), "skin0")
face = (((xx - CX) / 13.5) ** 2 + ((yy - 63) / 18.5) ** 2 <= 1) & (yy <= 81)
face |= (yy >= 70) & (yy <= 81) & (np.abs(xx - CX) <= 12 - np.maximum(0, yy - 75) * 1.2)
fill(face, "skin2")
shade = face & ((((xx - CX - 6) / 13.5) ** 2 + ((yy - 62) / 18.5) ** 2) > 1)        # the far side, round its curve
fill(shade, "skin1")
fill(face & ((((xx - CX - 6) / 9) ** 2 + ((yy - 58) / 12) ** 2) <= 1) & ~shade, "skin3")   # the lit brow and cheek
for s_ in (-1, 1):                                                 # the ears
    ex = CX + s_ * 14
    for y in range(60, 69):
        img[y, ex] = P["skin1"] if s_ > 0 else P["skin0"]

# the hair: a full, feathered 1983 cut, swept back over the ears, parted on his right, light catching the top
hair = (((xx - CX) / 19) ** 2 + ((yy - 50) / 19.5) ** 2 <= 1) & (yy <= 60)
wing = (yy >= 50) & (yy <= 72) & (np.abs(xx - CX) >= 13) & (np.abs(xx - CX) <= 19 - np.maximum(0, yy - 62) * 0.7)
hair |= wing
hair &= ~(face & (yy >= 50 + np.clip((CX + 6 - xx) // 4, 0, 4)))   # the fringe sweeps down to the left
fill(hair, "hair1")
fill(hair & ((((xx - CX - 5) / 19) ** 2 + ((yy - 54) / 19.5) ** 2) > 1), "hair0")    # the dark underside, left (away from the light)
fill(hair & (((xx - yy) % 6) == 0) & (yy < 50) & (xx > CX - 10), "hair2")             # strands swept back
fill(hair & (yy <= 36) & (xx >= CX - 4), "hair2")
fill(hair & wing & (((xx + yy) % 4) == 0), "hair0")                                    # feathered sides
img[50:53, CX + 6] = P["hair0"]                                    # the part

# the face: brows, eyes looking straight out, the nose's shadow, the mouth
for x0, side in ((CX - 10, -1), (CX + 4, 1)):
    for i in range(7): img[57 + (1 if (side < 0 and i < 2) or (side > 0 and i > 4) else 0), x0 + i] = P["brow"]
    img[59, x0 + 1:x0 + 6] = P["skin1"]                            # the lid
    img[60, x0 + 1:x0 + 6] = P["eye"]
    img[60, x0 + 3] = P["iris"]; img[60, x0 + 2] = P["iris"]
    img[61, x0 + 2:x0 + 5] = P["skin1"]
for y in range(60, 71): img[y, CX - 1] = P["skin1"]               # the nose's shade side
img[70, CX - 3:CX + 3] = P["skin1"]; img[71, CX - 3] = P["skin0"]; img[71, CX + 1] = P["skin0"]
img[69, CX] = P["skin3"]
img[75, CX - 6:CX + 5] = P["mouth"]; img[76, CX - 4:CX + 4] = P["lip"]
img[74, CX - 3:CX + 3] = P["skin1"]
img[79, CX - 3:CX + 3] = P["skin1"]                                # under the chin's tip

# the name: HEVEY over DEWIS in slanted capitals, the H's bar run long to the left as a signature stroke
FONT = {"H": ["1.1", "1.1", "111", "1.1", "1.1"], "E": ["111", "1..", "11.", "1..", "111"],
        "V": ["1.1", "1.1", "1.1", "1.1", ".1."], "Y": ["1.1", "1.1", ".1.", ".1.", ".1."],
        "D": ["11.", "1.1", "1.1", "1.1", "11."], "W": ["1...1", "1...1", "1.1.1", "1.1.1", ".1.1."],
        "I": ["1", "1", "1", "1", "1"], "S": ["111", "1..", "111", "..1", "111"],
        "A": ["111", "1.1", "111", "1.1", "1.1"], "N": ["1..1", "11.1", "1.11", "1..1", "1..1"],
        "T": ["111", ".1.", ".1.", ".1.", ".1."], "R": ["11.", "1.1", "11.", "1.1", "1.1"],
        "P": ["11.", "1.1", "11.", "1..", "1.."], "O": ["111", "1.1", "1.1", "1.1", "111"], " ": ["..", "..", "..", "..", ".."]}


def word(text, x, y, c="ink", sc=1, slant=0):
    """slant: each pixel row of the word sits this many rows apart per pixel to the right, the top furthest right."""
    rows = 5 * sc
    for ch in text:
        g = FONT[ch]
        for py in range(rows):
            dx = (rows - 1 - py) // slant if slant else 0
            for px in range(len(g[0]) * sc):
                if g[py // sc][px // sc] == "1": img[y + py, x + px + dx] = P[c]
        x += (len(g[0]) + 1) * sc
    return x


def width(text, sc=1): return sum((len(FONT[c][0]) + 1) * sc for c in text) - sc


# the dashed triangle behind the name
def dashed(p, q):
    n = int(max(abs(q[0] - p[0]), abs(q[1] - p[1])))
    for i in range(n + 1):
        if (i // 2) % 2 == 0:
            x = round(p[0] + (q[0] - p[0]) * i / n); y = round(p[1] + (q[1] - p[1]) * i / n)
            if 0 <= x < W and 0 <= y < H: img[y, x] = P["dash"]


# the portrait moves down and left to make room for a bigger name (the director: "make the logo larger so the
# reporters can be readable")
DX, DY = -4, 9
moved_mask = (img != wall_img).any(2)
port = img.copy()
img[:] = wall_img
ys_, xs_ = np.nonzero(moved_mask)
for y, x in zip(ys_, xs_):
    if 0 <= y + DY < H and 0 <= x + DX < W: img[y + DY, x + DX] = port[y, x]

# the name at twice the size, HEVEY over DEWIS, the H's bar run long to the left; under it a box with AND THE /
# REPORTERS, both lines readable; the dashed triangle behind it all, its point down by his shoulder
A, B, C = (20, 2), (67, 5), (52, 58)
dashed(A, B); dashed(B, C); dashed(C, A)
SL = 3                                                             # one pixel right for every three rows up
hx = W - 4 - width("HEVEY", 2) - 9 // SL
word("HEVEY", hx, 6, sc=2, slant=SL)
for py in (10, 11): img[py, hx - 9 + (9 - (py - 6)) // SL:hx + (9 - (py - 6)) // SL] = P["ink"]   # the H's long bar
word("DEWIS", W - 4 - width("DEWIS", 2) - 9 // SL - 2, 18, sc=2, slant=SL)
bx0, bx1, by0 = 27, 66, 31
img[by0:by0 + 15, bx0:bx1] = P["paper"]
img[by0, bx0:bx1] = P["ink"]; img[by0 + 14, bx0:bx1] = P["ink"]; img[by0:by0 + 15, bx0] = P["ink"]; img[by0:by0 + 15, bx1 - 1] = P["ink"]
word("AND THE", bx0 + (bx1 - bx0 - width("AND THE")) // 2, by0 + 2)
word("REPORTERS", bx0 + (bx1 - bx0 - width("REPORTERS")) // 2, by0 + 8)

Image.fromarray(img).save("hevey_full.png")

# graded into the room, as the old poster sat: its middle and its brightest measured, the navy cast, a warm right
old = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(float)[8:114, 398:466]
lo, lm = old.mean(2), np.asarray(img, float).mean(2)
g = (img / 255.0) ** 1.05
g = g * np.array([0.20, 0.21, 0.25]) + np.array([0.006, 0.012, 0.034])
g = g * np.linspace(0.92, 1.06, W)[None, :, None]
art = np.clip(255 * g, 0, 255).astype(np.uint8)
desk = np.asarray(Image.open(sys.argv[3]).convert("RGBA")).copy()   # the desk to hang it on
desk[8:114, 398:466, :3] = art
Image.fromarray(desk).save(sys.argv[2])
nl = art.astype(float).mean(2)
print("old poster lum p50/p90/max", np.percentile(lo, [50, 90]).astype(int), int(lo.max()),
      " new", np.percentile(nl, [50, 90]).astype(int), int(nl.max()))
