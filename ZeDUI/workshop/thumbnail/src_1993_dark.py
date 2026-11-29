"""The Workshop thumbnail in the dark theme (the director, Nov 11 2026: "Let's just make the window look like our dark
theme and get rid of the yellow. Keep the green stripe up at the top. And maybe the animations are a little too
much."). Self-contained: the pixel fonts and the drawing are copied from src_1993_y1993.py and src_1993_year2.py.

The window: ZeD Dark (body #1a1a1e, a grey frame, dark pinstriped title bar, the title in the accent orange).
The words: THE YEAR IS white on the green band (kept), 1993 in the text colour on its red shadow, the two lines in white (the director), ALL OF IT. in a brighter red. The desktop, the menu bar and the BETA tape stay.

The animation, calmer: no rainbow cycling, no sparkles, no white flashes, no zoom rectangles, no inverted slam.
The still holds while the tape crawls slowly; then the page clears and builds itself again
(the band wipes in, THE YEAR IS types, 1993 appears digit by digit, the white lines dither in, ALL OF IT. appears).

Usage: python src_1993_dark.py <out-dir>"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw

OUT = sys.argv[1] if len(sys.argv) > 1 else "."
G, K = 128, 8
INK, WHT = (16, 16, 16), (255, 255, 255)
TEAL, TEALD = (31, 122, 98), (18, 78, 62)
# ZeD Dark
BASE, SURF1, SURF3 = (0x1a, 0x1a, 0x1e), (242, 242, 238), (0x33, 0x33, 0x38)   # SURF1: the light title bar
FRAME, STRIPE = (92, 92, 100), (168, 168, 174)                        # the chrome light, as the menu bar (Hermit)
INK2 = (34, 34, 40)
TEXT, ACCENT = (0xd4, 0xd4, 0xd8), (0x47, 0xA1, 0x8C)   # the title in PZ Teal, the default accent (Dark set; the director, Nov 11 2026)
GREEN, GREEND = (0x44, 0x88, 0xCC), (0x2F, 0x5F, 0x8E)   # the band: ZeD's Blue accent, text white (the director, Nov 11 2026)
BLUE = (110, 160, 255)          # 6.7:1 on the body (the old primary blue was 2.4:1)
RED = (236, 72, 64)             # 4.6:1 (was 3.3:1)
SHADOW_RED = (196, 36, 44)      # 1993's shadow
SHADOW_INK = (6, 6, 8)          # ALL's shadow, a shade under the body
TAPE, INKT = (246, 206, 38), (20, 20, 20)
FLAG_R, FLAG_W, FLAG_B = (178, 34, 52), (236, 236, 236), (60, 59, 110)   # Old Glory red, white, blue

F35 = {'A': ["010", "101", "111", "101", "101"], 'B': ["110", "101", "110", "101", "110"], 'C': ["011", "100", "100", "100", "011"],
       'D': ["110", "101", "101", "101", "110"], 'E': ["111", "100", "110", "100", "111"], 'F': ["111", "100", "110", "100", "100"],
       'H': ["101", "101", "111", "101", "101"], 'I': ["111", "010", "010", "010", "111"], 'J': ["001", "001", "001", "101", "010"],
       'L': ["100", "100", "100", "100", "111"], 'M': ["10001", "11011", "10101", "10001", "10001"], 'N': ["1001", "1101", "1011", "1001", "1001"],
       'O': ["010", "101", "101", "101", "010"], 'P': ["110", "101", "110", "100", "100"], 'R': ["110", "101", "110", "101", "101"],
       'S': ["011", "100", "010", "001", "110"], 'T': ["111", "010", "010", "010", "010"], 'U': ["101", "101", "101", "101", "111"],
       'V': ["101", "101", "101", "101", "010"], 'W': ["10001", "10001", "10101", "10101", "01010"], 'Y': ["101", "101", "010", "010", "010"],
       'Z': ["111", "001", "010", "100", "111"], ' ': ["00", "00", "00", "00", "00"], '.': ["0", "0", "0", "0", "1"]}
F57 = {'W': ["10001", "10001", "10001", "10101", "10101", "11011", "10001"], 'E': ["11111", "10000", "11110", "10000", "10000", "10000", "11111"],
       'L': ["10000", "10000", "10000", "10000", "10000", "10000", "11111"], 'C': ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
       'O': ["01110", "10001", "10001", "10001", "10001", "10001", "01110"], 'M': ["10001", "11011", "10101", "10001", "10001", "10001", "10001"],
       'T': ["11111", "00100", "00100", "00100", "00100", "00100", "00100"], 'Y': ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
       'U': ["10001", "10001", "10001", "10001", "10001", "10001", "01110"], 'R': ["11110", "10001", "10001", "11110", "10010", "10001", "10001"],
       'I': ["111", "010", "010", "010", "010", "010", "111"], 'S': ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
       'N': ["10001", "11001", "10101", "10011", "10001", "10001", "10001"], 'H': ["10001", "10001", "11111", "10001", "10001", "10001", "10001"],
       'A': ["01110", "10001", "10001", "11111", "10001", "10001", "10001"], 'K': ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
       'B': ["11110", "10001", "10001", "11110", "10001", "10001", "11110"], 'D': ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
       'F': ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
       ' ': ["000", "000", "000", "000", "000", "000", "000"], '.': ["0", "0", "0", "0", "0", "0", "1"]}
BIG = {'1': ["001100", "011100", "111100", "001100", "001100", "001100", "001100", "001100", "111111"],
       '9': ["011110", "110011", "110011", "110011", "011111", "000011", "000011", "110011", "011110"],
       '3': ["011110", "110011", "000011", "000011", "001110", "000011", "000011", "110011", "011110"],
       '.': ["00", "00", "00", "00", "00", "00", "00", "11", "11"]}
HV = {'A': ["011110", "110011", "110011", "110011", "111111", "110011", "110011", "110011", "110011"],
      'L': ["110000", "110000", "110000", "110000", "110000", "110000", "110000", "110000", "111111"]}


class Art:
    def __init__(s):
        s.im = Image.new("RGB", (G, G), TEAL); s.px = s.im.load(); s.d = ImageDraw.Draw(s.im)
    def P(s, x, y, c):
        if 0 <= x < G and 0 <= y < G: s.px[x, y] = c
    def R(s, x0, y0, x1, y1, c): s.d.rectangle([x0, y0, x1, y1], fill=c)
    def text(s, t, x, y, c, font=F35, gap=1, scale=1):
        for ch in t:
            g = font.get(ch, font[' '])
            for j, row in enumerate(g):
                for i, b in enumerate(row):
                    if b == '1': s.R(x + i * scale, y + j * scale, x + i * scale + scale - 1, y + j * scale + scale - 1, c)
            x += (len(g[0]) + gap) * scale
        return x
    @staticmethod
    def tw(t, font=F35, gap=1, scale=1): return (sum(len(font.get(ch, font[' '])[0]) + gap for ch in t) - gap) * scale
    def desktop(s):
        """the desktop is an American flag (the director, Nov 11 2026): 13 stripes from the menu bar to the tape, the
        blue canton at the upper left with a field of white star pixels; only its edges show round the window"""
        for y in range(G):
            for x in range(G):
                st = max(0, min(12, (y - 11) // 9))   # (1.0, Hermit, Nov 28 2026: thirteen even stripes, 9 px each, white at the foot)
                if x < 52 and st < 7:
                    star = (y - 11) % 4 == 1 and (x + (2 if ((y - 11) // 4) % 2 else 0)) % 4 == 1
                    s.px[x, y] = FLAG_W if star else FLAG_B
                else:
                    s.px[x, y] = FLAG_W if st % 2 == 0 else FLAG_R
    def menubar(s, items):
        s.R(0, 0, G - 1, 9, WHT); s.R(0, 10, G - 1, 10, INK)
        x = 4
        s.R(x, 2, x + 5, 2, ACCENT); s.P(x + 4, 3, ACCENT); s.P(x + 3, 4, ACCENT); s.P(x + 2, 5, ACCENT); s.P(x + 1, 6, ACCENT); s.R(x, 7, x + 5, 7, ACCENT)   # (Hermit: the Z in teal)
        x += 12
        for it in items: x = s.text(it, x, 3, INK) + 6
    def window(s, x0, y0, x1, y1, title):
        """a ZeD Dark window: grey frame, dark pinstriped title bar, close box, the title in the accent on a chip"""
        _row = [s.px[x, y0] for x in range(x0, x1 + 2)]                    # the desktop under the top line
        s.R(x0 + 1, y0 + 1, x1 + 1, y1 + 1, INK)                          # the one-pixel drop shadow on the desktop
        s.R(x0, y0, x1, y1, SURF1); s.d.rectangle([x0, y0, x1, y1], outline=FRAME)
        ty = y0 + 1
        # (Hermit, Nov 28 2026: the stripes sat too high) one row lower, centred on the close box and the title (row ty + 5)
        for y in range(ty + 2, ty + 10, 2): s.R(x0 + 2, y, x1 - 2, y, STRIPE)
        s.R(x0, ty + 10, x1, ty + 10, FRAME)
        s.R(x0 + 7, ty + 1, x0 + 15, ty + 9, SURF1); s.d.rectangle([x0 + 8, ty + 2, x0 + 14, ty + 8], outline=FRAME)
        # (1.0, Hermit, Nov 28 2026: "balance the horizontal lines in the title bar") the right end mirrors the left: the
        # stripes stop for a box-wide space before the edge, as the close box's space on the left
        s.R(x1 - 15, ty + 1, x1 - 7, ty + 9, SURF1)
        # (Hermit, Nov 28 2026) an X in the close box, and a box on the right with one line across it
        for i in range(3):                                               # (3 x 3, a pixel clear of the box's frame)
            s.P(x0 + 10 + i, ty + 4 + i, FRAME); s.P(x0 + 12 - i, ty + 4 + i, FRAME)
        s.d.rectangle([x1 - 14, ty + 2, x1 - 8, ty + 8], outline=FRAME)
        s.R(x1 - 12, ty + 5, x1 - 10, ty + 5, FRAME)                     # (clear of the frame too)
        w = s.tw(title) + 8; cx = (x0 + x1) // 2
        s.R(cx - w // 2, ty + 1, cx + w // 2, ty + 9, SURF1)
        s.text(title, cx - s.tw(title) // 2, ty + 3, INK2)               # (the light chrome: the title in ink)
        # (Hermit, Nov 28 2026: the gap over the stripes was a row thicker than the gap under them) the top line one row
        # lower: the desktop shows again where it was
        for k, x in enumerate(range(x0, x1 + 2)): s.px[x, y0] = _row[k]
        s.R(x0, y0 + 1, x1, y0 + 1, FRAME)
        return y0 + 12
    def big(s, t, cx, y, c, shadow, scale=3, gap=2):
        """big numerals; each glyph keeps its own width (the period is narrow). Returns the width and each glyph's
        columns, shadow included, for the rebuild"""
        ws = [len(BIG[ch][0]) for ch in t]
        w = (sum(ws) + (len(t) - 1) * gap) * scale
        x = cx - w // 2
        spans = []
        for dx, dy, col in ((2, 2, shadow), (0, 0, c)):
            xx = x; spans = []
            for ch, cw in zip(t, ws):
                for j, row in enumerate(BIG[ch]):
                    for i, b in enumerate(row):
                        if b == '1': s.R(xx + i * scale + dx, y + j * scale + dy, xx + i * scale + scale - 1 + dx, y + j * scale + scale - 1 + dy, col)
                spans.append((xx, xx + cw * scale + 2))
                xx += (cw + gap) * scale
        s.spans = spans
        return w


WIN = (6, 15, 120, 121)
P90, T90, PU90, Y90, L90 = (238, 52, 150), (0, 158, 150), (138, 72, 230), (236, 168, 0), (130, 236, 60)   # (deepened for the light ground)
# (Hermit, Nov 28 2026: "too much color noise ... just the jazz cup colors and magenta") the 1993 card in teal, purple and
# magenta on the cream: the top lines purple on magenta, the lines below a deep teal on purple
DPURP, NAVY = (66, 24, 108), (22, 34, 98)                             # (Hermit: dark purple above, navy below; the text colours as he set them)
CARD_BG = (248, 244, 234)                                            # a warm 90s cream under the 1993 card (light theme)
BAND90, BAND90D = (0, 168, 160), (0, 110, 106)                     # the card's band: a deep teal
COLORS_90S = [(238, 52, 150), (0, 158, 150), (138, 72, 230), (236, 168, 0), (238, 52, 150)]   # pink, teal, purple, yellow, and the period pink again (Hermit: the four colors only)
SHADOW_90S = (58, 22, 92)
BAND_H = 13


def base_window():
    A = Art(); A.desktop(); A.menubar(["FILE", "EDIT", "VIEW", "SPECIAL"])
    top = A.window(*WIN, "PROJECT ZOMBOID")
    A.R(7, top, 119, 120, BASE)
    return A, top


def jazz90(top):
    """The 1993 card's ground (Hermit, Nov 28 2026: "draw a completely new jazz background that doesn't change ... the
    letters draw over it"): the early-90s paper-cup look on the cream, one broad teal brush stroke sweeping up across the
    card with a dry, ragged edge, a purple squiggle looping over it, and a few small pink and yellow shapes. Soft
    tints of the card's colours, so the words drawn over it read. The same every frame."""
    arr = np.tile(np.array(CARD_BG, np.uint8), (G, G, 1))
    def tint(c, k): return tuple(int(round(c[i] * k + CARD_BG[i] * (1 - k))) for i in range(3))
    TEAL, TEAL2, PURP = tint(T90, 0.42), tint(T90, 0.28), tint(PU90, 0.55)
    r = np.random.default_rng(1991)
    # the brush stroke: low left to high right, its width breathing, its edges dry
    for x in range(7, 120):
        t = (x - 7) / 112.0
        cy = top + 74 - 46 * t + 5 * np.sin(x / 11.0)
        half = 9 + 3 * np.sin(x / 7.0 + 1.3)
        for y in range(int(cy - half), int(cy + half) + 1):
            if not (top <= y <= 120): continue
            edge = abs(y - cy) / half
            if edge > 0.82 and r.random() < 0.55: continue               # the dry edge
            arr[y, x] = TEAL2 if (edge > 0.6 or (y + x // 3) % 7 == 0) else TEAL   # streaks of the bristles
    # the squiggle: a looping purple line over the stroke
    for i in range(0, 1200):
        t = i / 1199.0
        x = 9 + 108 * t
        y = top + 26 + 54 * t + 9 * np.sin(t * 13.0)
        xi, yi = int(round(x)), int(round(y))
        for dx, dy in ((0, 0), (1, 0)):
            if 7 <= xi + dx <= 119 and top <= yi + dy <= 120: arr[yi + dy, xi + dx] = PURP
    # a few small shapes
    PINK, YEL = tint(P90, 0.5), tint(PU90, 0.55)                       # (no yellow: magenta and purple)
    for (x, y, k, c) in ((14, top + 8, 0, PINK), (104, top + 12, 1, YEL), (20, top + 80, 1, YEL), (110, top + 78, 0, PINK),
                         (60, top + 4, 2, PINK), (86, top + 86, 2, YEL), (40, top + 62, 0, YEL)):
        pts = ([(0, 3), (1, 2), (2, 1), (3, 0), (4, 1), (5, 2), (6, 3), (1, 3), (2, 3), (3, 3), (4, 3), (5, 3)] if k == 0 else
               [(0, 0), (1, 1), (2, 2), (3, 1), (4, 0), (5, 1), (6, 2)] if k == 1 else
               [(1, 0), (2, 0), (0, 1), (3, 1), (0, 2), (3, 2), (1, 3), (2, 3)])
        for dx, dy in pts:
            if 7 <= x + dx <= 119 and top <= y + dy <= 120: arr[y + dy, x + dx] = c
    return arr


LEFT = 11                                                                # the 1993 card's left margin


def card():
    """The 1993 card, laid out fresh for the open window (Hermit, Nov 28 2026). A 90s title card that zigzags down the
    window: THE YEAR IS small at the top left, 1993. huge across the middle, SO IS YOUR tucked to the right under it,
    USER INTERFACE. across the width, ALL OF IT. big at the foot. The words are drawn over the card's jazz ground
    (jazz90), each with a drop shadow; no outline (Hermit: the borders round the lettering redone)."""
    A, top = base_window()
    global CARD_GROUND
    CARD_GROUND = jazz90(top)
    arr = np.asarray(A.im).copy(); arr[top:121, 7:120] = CARD_GROUND[top:121, 7:120]
    A.im = Image.fromarray(arr); A.px = A.im.load(); A.d = ImageDraw.Draw(A.im)

    def line(t, x, y, col, shadow=SHADOW_90S, gap=2):
        for dx, dy, c in ((1, 1, shadow), (0, 0, col)):                   # (one pixel: the small lines stay crisp)
            A.text(t, x + dx, y + dy, c, F57, gap=gap); A.text(t, x + 1 + dx, y + dy, c, F57, gap=gap)

    # THE YEAR IS: small, in ink on a pink shadow, from the left
    # (Hermit, Nov 28 2026) THE YEAR IS and 1993. in dark purple on a magenta shadow; the lines below in navy on teal
    line("THE YEAR IS", LEFT, L1993["year"][0], DPURP, shadow=P90)          # (Hermit: teal)         # (Hermit: magenta on top, the dark shadow under it)
    # 1993.: huge, a colour a glyph
    yb = L1993["1993"][0]
    # (Hermit, Nov 28 2026: "make it all left aligned") every line starts at the left margin, x = LEFT
    _w = (sum(len(BIG[ch][0]) for ch in "1993.") + 4 * 2) * 3
    A.big("1993.", LEFT + _w // 2, yb, TEXT, P90, scale=3)
    for (ga, gb), gc in zip(A.spans, [DPURP] * 5):
        for py_ in range(yb, yb + 27):
            for px_ in range(max(0, ga), min(G, gb)):
                if A.px[px_, py_] == TEXT: A.px[px_, py_] = gc
    global DIGIT_SPANS
    DIGIT_SPANS = A.spans
    # (Hermit, Nov 28 2026: "The year is 1993. Shouldn't your user interface be too? ... that text rings much better of the
    # era. Almost like an AT&T commercial.") SHOULDN'T YOUR tucked to the right, USER INTERFACE across, BE TOO? big
    F57["'"] = ["1", "1", "0", "0", "0", "0", "0"]
    F57["?"] = ["01110", "10001", "00001", "00010", "00100", "00000", "00100"]
    t = "SHOULDN'T YOUR"; w = A.tw(t, F57, gap=2) + 1
    line(t, LEFT, L1993["blue1"][0], NAVY, shadow=T90)
    t = "USER INTERFACE"; w = A.tw(t, F57, gap=2) + 1
    line(t, LEFT, L1993["blue2"][0], NAVY, shadow=T90)
    yy = L1993["all"][0]
    t = "BE TWO?"; w = A.tw(t, F57, gap=2, scale=2) + 2                    # (Hermit, Nov 28 2026: "be TWO?", the play on the two windows)
    x = LEFT
    for dx, dy, c in ((2, 2, T90), (0, 0, NAVY)):
        for bx in (0, 1, 2):                                               # (Hermit: "Can BE TWO be bolder?") 3 px of
            A.text(t, x + bx + dx, yy + 2 + dy, c, F57, gap=2, scale=2)      #  weight, the letters still apart
    tape_draw(A, 0)
    return A


# the card's rows (top, bottom with the shadow): the layout above and its rebuild both read them
L1993 = {"year": (32, 39), "1993": (43, 71), "blue1": (77, 84), "blue2": (87, 94), "all": (98, 117)}


def pattern90(arr, y_top):
    """the 1993 card's ground: a regular, muted early-90s TV pattern on the navy, rows of small triangles, zigzags,
    rings and squiggles in pink, teal, purple and yellow, each a little turned from the next"""
    def mute(c): return tuple(int(round(c[i] * 0.42 + CARD_BG[i] * 0.58)) for i in range(3))
    cols = [mute(c) for c in (P90, T90, Y90, PU90)]
    def put(x, y, c):
        if 7 <= x <= 119 and y_top <= y <= 120: arr[y, x] = c
    SHAPES = [
        [(0, 3), (1, 2), (2, 1), (3, 0), (4, 1), (5, 2), (6, 3), (1, 3), (2, 3), (3, 3), (4, 3), (5, 3)],          # triangle
        [(0, 0), (1, 1), (2, 2), (3, 1), (4, 0), (5, 1), (6, 2), (7, 1), (8, 0)],                                  # zigzag
        [(1, 0), (2, 0), (0, 1), (3, 1), (0, 2), (3, 2), (1, 3), (2, 3)],                                          # ring
        [(0, 1), (1, 0), (2, 0), (3, 1), (4, 2), (5, 2), (6, 1), (7, 0), (8, 0)],                                  # squiggle
    ]
    # (Hermit, Nov 28 2026: "randomize the placement so they don't look like they're in a grid ... randomly rotated
    # and thrown all over the place, much like the smooth jazz design of that day") each shape at a random spot, turned
    # a random quarter and maybe mirrored, some drawn double size, none touching another
    r = np.random.default_rng(1993)
    taken = np.zeros((G, G), bool)
    placed, tries = 0, 0
    while placed < 30 and tries < 4000:
        tries += 1
        pts = SHAPES[int(r.integers(0, len(SHAPES)))]
        turn, flip = int(r.integers(0, 4)), bool(r.integers(0, 2))
        sc = 2 if r.random() < 0.25 else 1
        q = []
        for dx, dy in pts:
            if flip: dx = -dx
            for _ in range(turn): dx, dy = -dy, dx
            for sx in range(sc):
                for sy in range(sc): q.append((dx * sc + sx, dy * sc + sy))
        mx, my = min(x for x, _ in q), min(y for _, y in q)
        q = [(x - mx, y - my) for x, y in q]
        w, h = max(x for x, _ in q) + 1, max(y for _, y in q) + 1
        x0, y0 = int(r.integers(8, 120 - w)), int(r.integers(y_top + 1, 121 - h))
        if taken[max(0, y0 - 3):y0 + h + 3, max(0, x0 - 3):x0 + w + 3].any(): continue
        c = cols[int(r.integers(0, 4))]
        for x, y in q: put(x0 + x, y0 + y, c)
        taken[y0:y0 + h, x0:x0 + w] = True
        placed += 1
    return arr


def confetti90(A, y_top):
    """the early-90s TV look in the empty dark of the card: zigzags, triangles, squiggles and dots in pink, teal,
    purple and yellow, never within two pixels of a word"""
    arr = np.asarray(A.im).copy()
    busy = np.any(arr != np.array(CARD_BG), axis=-1)
    near = busy.copy()
    for d in (1, 2, 3):                                                  # (3 up and down, 7 across: never between words)
        near[d:, :] |= busy[:-d, :]; near[:-d, :] |= busy[d:, :]
    wide = near.copy()
    for d in range(1, 8):
        wide[:, d:] |= near[:, :-d]; wide[:, :-d] |= near[:, d:]
    near = wide
    def put(x, y, c):
        if 8 <= x <= 118 and y_top + 1 <= y <= 119 and not near[y, x]: A.px[x, y] = c
    cols = [P90, T90, PU90, Y90]
    r = np.random.default_rng(1993)
    for i in range(46):
        x, y = int(r.integers(9, 117)), int(r.integers(y_top + 2, 119)); c = cols[i % 4]; kind = i % 5
        if kind == 0:                                                    # a zigzag
            for j in range(9): put(x + j, y + (j % 4 if j % 4 < 2 else 3 - j % 4), c)
        elif kind == 1:                                                  # a small triangle
            for j in range(4):
                for k in range(j + 1): put(x + k - j // 2, y + j, c)
        elif kind == 2:                                                  # a squiggle
            for j in range(10): put(x + j, y + int(round(1.5 * np.sin(j * 0.9))), c)
        elif kind == 3:                                                  # a dot
            put(x, y, c); put(x + 1, y, c); put(x, y + 1, c); put(x + 1, y + 1, c)
        else:                                                            # a little ring
            for dx, dy in ((1, 0), (2, 0), (0, 1), (3, 1), (0, 2), (3, 2), (1, 3), (2, 3)): put(x + dx, y + dy, c)


TY0, TY1 = 116, 127


def tape_draw(A, off):
    return   # 1.0 (Hermit, Nov 28 2026): the BETA tape is gone; the flag desktop shows under the window
    A.R(0, TY0, 127, TY1, TAPE)
    for y_ in range(TY0 + 1, TY1):
        for x in range(128):
            if ((x + y_ + off) // 4) % 2 == 0: A.P(x, y_, INKT)
    A.R(0, TY0, 127, TY0, INKT); A.R(0, TY1, 127, TY1, INKT)
    A.R(0, TY0 + 1, 127, TY0 + 1, (255, 232, 120))
    for cx in (32, 96):
        w = A.tw("BETA", F57) + 1
        x0 = cx - w // 2 - 5
        A.R(x0, TY0 + 2, x0 + w + 9, TY1 - 1, TAPE)
        A.text("BETA", x0 + 5, TY0 + 3, INKT, F57)


FINAL_ART = card()
FINAL = np.asarray(FINAL_ART.im).copy()
Image.fromarray(FINAL.astype(np.uint8)).resize((512, 512), Image.NEAREST).save(os.path.join(OUT, "card_1993.png"))   # (the finished card, for review)
os.makedirs(OUT, exist_ok=True)
FINAL_ART.im.resize((G * K, G * K), Image.NEAREST).save(os.path.join(OUT, "year_1993_dark_1024.png"))
FINAL_ART.im.resize((512, 512), Image.NEAREST).save(os.path.join(OUT, "year_1993_dark_512.png"))
_e, _top = base_window()
EMPTY = np.asarray(_e.im).copy()
EMPTY1 = EMPTY.copy(); EMPTY1[_top:121, 7:120] = CARD_GROUND[_top:121, 7:120]   # the jazz ground, there before the words


def tape(img, off):
    """the tape at offset off, over a frame (numpy)"""
    A = Art(); A.im = Image.fromarray(img.astype(np.uint8)); A.px = A.im.load(); A.d = ImageDraw.Draw(A.im)
    tape_draw(A, off)
    return np.asarray(A.im).copy()


ROWS = dict(L1993)                                                       # (the 1.0 layout's rows)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])


def dissolve(img, rows, t):
    y0, y1 = rows
    yy, xx = np.mgrid[y0:y1 + 1, 0:G]
    m = (BAYER[yy % 4, xx % 4] + 0.5) / 16 < t
    reg = img[y0:y1 + 1]; reg[m] = FINAL[y0:y1 + 1][m]
    return img


def cursor(img, on):
    if on: img[106:114, 112:116] = TEXT
    return img


# ------------------------------------------------------------------ scene 2 (the director, Nov 11 2026: "The next
# screen should say supercharged vanilla UI upgrade. Maybe with some flames.")
F57['G'] = ["01111", "10000", "10000", "10011", "10001", "10001", "01111"]
F57['P'] = ["11110", "10001", "10001", "11110", "10000", "10000", "10000"]
F57['-'] = ["000", "000", "000", "111", "000", "000", "000"]
F57['V'] = ["10001", "10001", "10001", "10001", "10001", "01010", "00100"]
FL_TIP, FL_RED, FL_ORA, FL_YEL, FL_HOT = (150, 24, 32), (220, 52, 44), (240, 128, 30), (250, 204, 56), (255, 240, 170)
FL_BOTTOM = 120   # (1.0: no tape, the fire from the window's foot)


MARK_GOLD = (255, 255, 254)                                              # SUPERCHARGED's marker, made gold by goldify
MARK_RWB = (255, 254, 255)                                               # ALL-IN-TWO's marker, made red, white and blue by rwbify


# (Hermit, Nov 28 2026: "Make the button a little taller and a little bit wider, and move the text and the button down
# a little") the button 24 rows, from 76 to 99, between SUPERCHARGED (its foot at 68) and UI UPGRADE (its top at 108):
# 7 rows above it, 8 below; Vanilla in its middle, 4 rows over the letters and 4 under
BTN_Y0, BTN_Y1, BTN_TXT = 76, 99, 81


def scene2_art():
    """ALL-IN-ONE on the band (was THE ONE MOD) (the director, Nov 11 2026: "the one mod, supercharged vanilla UI upgrade"), then
    SUPERCHARGED, VANILLA big in the text color on a red shadow, UI UPGRADE, all white like scene 1's lines"""
    A, top = base_window()
    # (1.0, Hermit, Nov 28 2026: no ribbon; "THE ... all-in-one, just like the Ohio State") THE on a line of its own,
    # then ALL-IN-ONE, SUPERCHARGED, VANILLA, UI UPGRADE, the five filling the window
    t = "THE"; w = A.tw(t, F57, gap=3) + 1; x = 63 - w // 2
    A.text(t, x, 34, WHT, F57, gap=3); A.text(t, x + 1, 34, WHT, F57, gap=3)
    # (Hermit, Nov 28 2026: "all is red, in is white, one is blue")
    t = "ALL-IN-ONE"; w = A.tw(t, F57, gap=3) + 1; x = 63 - w // 2
    # (Hermit, Nov 28 2026: "more appropriate to say the all-in-2") ALL-IN-2, the 2 in blue
    F57['2'] = ["01110", "10001", "00001", "00010", "00100", "01000", "11111"]
    t = "ALL-IN-TWO"; w = A.tw(t, F57, gap=3) + 1; x = 63 - w // 2   # (Hermit: "TWO", spelled out)
    # (Hermit, Nov 28 2026: "ALL-IN-TWO gets the same motion treatment as DOUBLE FREEDOM") drawn in a marker, made
    # red, white and blue letter by letter, marching, in add (rwbify)
    for part, col in (("ALL", MARK_RWB), ("-IN-", MARK_RWB), ("TWO", MARK_RWB)):
        A.text(part, x + 1, 48, col, F57, gap=3); x = A.text(part, x, 48, col, F57, gap=3)
    t = "SUPERCHARGED"; w = A.tw(t, F57, gap=2) + 1; x = 63 - w // 2
    A.text(t, x, 62, MARK_GOLD, F57, gap=2); A.text(t, x + 1, 62, MARK_GOLD, F57, gap=2)   # gold (goldify, in add)
    # (Hermit, Nov 28 2026, after the game's own buttons: "the text in the button is supposed to be white, and it is
    # sentence case") Vanilla, in the mixed-case face (lc_font, as the add-on covers' captions), white
    import importlib.util as _ilu
    _sp = _ilu.spec_from_file_location("lc_font", os.path.join(os.path.dirname(os.path.abspath(__file__)), "lc_font.py"))
    _lc = _ilu.module_from_spec(_sp); _sp.loader.exec_module(_lc)
    MIXF = _lc.face(F57)
    t = "Vanilla"; w = A.tw(t, MIXF, gap=2, scale=2); x = 64 - w // 2
    # (1.0, Hermit, Nov 28 2026: "make the vanilla text look like Project Zomboid colors, default colors") drawn as the
    # game's own button (ISButton: a black fill, a 0.7 grey frame, white words), no ZeD shadow
    # (Hermit, Nov 28 2026: "the highlight green ... of the default vanilla green box") the game's accept button: its good
    # highlight colour (0, 1, 0 by default) as a 25 percent fill over the window and a solid border, white words
    VG = (0, 255, 0); fill = tuple(int(round(VG[i] * 0.25 + BASE[i] * 0.75)) for i in range(3))
    PADB = 12                                                              # (Hermit: the button wider each side of Vanilla)
    A.R(x - PADB, BTN_Y0, x + w + PADB, BTN_Y1, fill); A.d.rectangle([x - PADB, BTN_Y0, x + w + PADB, BTN_Y1], outline=VG)
    for dx in (0, 1):
        A.text(t, x + dx, BTN_TXT, WHT, MIXF, gap=2, scale=2)
    t = "UI UPGRADE"; w = A.tw(t, F57, gap=3) + 1; x = 63 - w // 2
    A.text(t, x, 108, WHT, F57, gap=3); A.text(t, x + 1, 108, WHT, F57, gap=3)
    return A


S2 = np.asarray(scene2_art().im).copy()
# (Hermit, Nov 28 2026: "the text and the button are the same color and they transition the same") VANILLA's letters in
# the button's green; S2W keeps the white letters for their shapes (the letters that fly out of the blast)
S2W = S2.copy()
_vgb = np.all(S2 == np.array((0, 255, 0)), axis=-1); _vys, _vxs = np.nonzero(_vgb)
_vin = S2[_vys.min() + 1:_vys.max(), _vxs.min() + 1:_vxs.max()]
# (Hermit, Nov 28 2026: the letters white, as the game's own buttons; the green and the red are the button's only)
S2_ROWS = {"the": (34, 40), "word": (48, 54), "super": (62, 68), "vanilla": (BTN_Y0, BTN_Y1), "upgrade": (108, 114)}


def flames(img, phase, grow=1.0):
    """hot-rod fire licking up from the window's foot: yellow at the root, orange, red, dark red at the tips"""
    for x in range(7, 120):
        h = 11 + 6 * np.sin(x * 0.42 + phase * 0.8) + 4 * np.sin(x * 0.16 - phase * 0.5) + 2.5 * np.sin(x * 1.1 + phase * 1.3)
        h = int(max(2, min(28, h)) * grow)
        top = FL_BOTTOM - h
        for y in range(top, FL_BOTTOM + 1):
            d = y - top
            if tuple(img[y, x]) == BASE:                                 # behind the words, never over them
                img[y, x] = FL_TIP if d < 2 else FL_RED if d < 5 else FL_ORA if d < 9 else FL_YEL if d < 15 else FL_HOT
    return img


frames = []
# (1.0, Hermit, Nov 28 2026: "change the supercharged color to the same color as the gold ZeD-GUI ... gold and
# shimmering ... help break up the blob of words when it compresses together") SUPERCHARGED is drawn in a marker colour
# and turned gold here on every frame it shows: lighter at the top of its letters, deeper at the foot (however big it
# has grown), with the same slanting glint as ZeD-GUI's, sweeping every couple of seconds
G_TOP, G_MID, G_LOW, G_GLINT = (255, 214, 92), (230, 172, 46), (178, 120, 26), (255, 250, 214)
_gold = {"n": 0}


def goldify(img):
    m = np.all(img == np.array(MARK_GOLD), axis=-1)
    if not m.any(): return img
    out = img.copy()
    ys, xs = np.nonzero(m)
    y0, y1 = ys.min(), ys.max()
    h = max(1, y1 - y0)
    _gold["n"] += 1
    glint = (_gold["n"] % 26) * 9 - 30
    r = (ys - y0) / h
    col = np.where((r < 0.3)[:, None], np.array(G_TOP), np.where((r < 0.7)[:, None], np.array(G_MID), np.array(G_LOW)))
    d = xs + (ys - y0) - glint
    col[(d >= 0) & (d < 3)] = G_GLINT
    col[((d >= 3) & (d < 5)) | ((d >= -2) & (d < 0))] = G_TOP
    out[ys, xs] = col.astype(out.dtype)
    return out


_rwb = {"n": 0}


def rwbify(img):
    """ALL-IN-TWO's marker turned red, white and blue a glyph at a time (each run of columns), the colours stepping one
    glyph along every fourth frame, as DOUBLE FREEDOM's"""
    m = np.all(img == np.array(MARK_RWB), axis=-1)
    if not m.any(): return img
    out = img.copy()
    _rwb["n"] += 1
    step = _rwb["n"] // 4
    cols = np.nonzero(m.any(axis=0))[0]
    gi, prev = -1, -10
    for c in cols:
        if c != prev + 1: gi += 1
        prev = c
        rows = np.nonzero(m[:, c])[0]
        out[rows, c] = (RED, WHT, BLUE)[(gi - step) % 3]
    return out


def add(img, ms): frames.append((rwbify(goldify(img)).copy(), ms))


# the slant (the director, Nov 11 2026: "Can all of it have an animated slant? Like go from regular to italic?"): each
# line of words leans over on its own middle, background left in place; the flames and the tape stay upright
LINES1 = [(95, 115, BASE)]   # only ALL OF IT. (the director: "Only the word all and all of it gets the animated italic to regular")
LINES2 = [(30, 36, GREEN), (45, 51, BASE), (56, 73, BASE), (77, 83, BASE)]
SLANT = 0.28


def italic(img, k, lines):
    if k <= 0: return img
    for y0, y1, bg in lines:
        mid = (y0 + y1) / 2
        for y in range(y0, y1 + 1):
            sh = int(round(k * (mid - y)))
            if sh == 0: continue
            row = img[y, 7:120].copy()
            content = np.any(row != np.array(bg), axis=-1)
            new = np.tile(np.array(bg, dtype=row.dtype), (row.shape[0], 1))
            xs = np.nonzero(content)[0]; nx = xs + sh; ok = (nx >= 0) & (nx < row.shape[0])
            new[nx[ok]] = row[xs[ok]]
            img[y, 7:120] = new
    return img


def ramp(i, n, up0, up1, down0, down1):
    """0 upright, 1 italic: upright until up0, leaning over to up1, italic until down0, back upright by down1"""
    if i < up0 or i >= down1: return 0.0
    if i < up1: return (i - up0 + 1) / (up1 - up0 + 1)
    if i < down0: return 1.0
    return 1 - (i - down0 + 1) / (down1 - down0 + 1)

# the hold: the still, the tape crawling one pixel every other frame (no cursor: it sat on IT.'s period)
off = 0
# ALL OF IT. (the director, Nov 11 2026): regular, starts moving, leans into italic, exits stage right, sliding out behind the
# window's right edge (clipped to the window's inside, so the frame and the flag stay on top)
def slide(img, dx, lines):
    for y0, y1, bg in lines:
        for y in range(y0, y1 + 1):
            row = img[y, 7:120].copy()
            content = np.any(row != np.array(bg), axis=-1)
            new = np.tile(np.array(bg, dtype=row.dtype), (row.shape[0], 1))
            xs = np.nonzero(content)[0]; nx = xs + dx; ok = nx < row.shape[0]
            new[nx[ok]] = row[xs[ok]]
            img[y, 7:120] = new
    return img


# it starts moving first, leans into italic as it picks up speed (the director, Nov 11 2026: "the text needs to start
# moving before it animates to italic"), then zooms off; the fire rises where it was and burns on into scene 2
EXIT = [1, 2, 3, 5, 8, 12, 18, 27, 40, 57, 80, 113]
LEAN = [0, 0, 0.25, 0.5, 0.75, 1, 1, 1, 1, 1, 1, 1]
for i in range(9):                                                      # regular, at rest
    off += 1; add(tape(FINAL, off // 2), 140)
ph = 0
# (1.0, Hermit, Nov 28 2026: the card is no longer tied to the fire, so ALL OF IT. no longer skids off.) A 90s TV
# wipe: diagonal stripes of pink, teal, yellow and purple sweep across the window over the card, then sweep on off it,
# leaving the next card's dark window behind them
WIPE_COLS = [P90, T90, PU90]                                             # (the jazz cup's teal and purple, and magenta)


def wipe(under, front, back):
    """the window's body: stripes from column back to front (diagonal, 6 px each), under them `under`"""
    img = under.copy()
    y0, y1 = _top, 120
    for y in range(y0, y1 + 1):
        for x in range(7, 120):
            d = x + (y - y0) // 2                                        # the stripes lean
            if back <= d < front: img[y, x] = WIPE_COLS[(d // 6) % len(WIPE_COLS)]
    return img


STEPS = [0, 10, 22, 36, 52, 70, 90, 112, 136, 160]
for f in STEPS[1:]:                                                     # the stripes sweep in over the card
    off += 1; add(tape(wipe(FINAL, f, -10), off // 2), 60)
for b in STEPS[1:]:                                                     # and sweep on off it, the dark window behind
    off += 1; add(tape(wipe(EMPTY, 200, b), off // 2), 60)
GONE = EMPTY.copy()


def burn(page, ms):
    """hold page for ms with the fire going: frames of 140 ms or less, the fire moving on each one"""
    global ph, off
    n = max(1, round(ms / 140))
    for _ in range(n):
        ph += 1; off += 1; add(tape(flames(page.copy(), ph), off // 2), ms // n)


def hold(page, ms):
    """hold page for ms, no fire (Hermit, Nov 28 2026: the flames start when VANILLA comes up)"""
    global ph, off
    n = max(1, round(ms / 140))
    for _ in range(n):
        ph += 1; off += 1; add(tape(page.copy(), off // 2), ms // n)


hold(GONE, 280)                                                         # the dark window, a beat
# scene 2: ALL-IN-ONE / SUPERCHARGED build on the dark; the fire comes up with VANILLA and burns under UI UPGRADE
# (Hermit, Nov 28 2026: "THE, timing, all-in-one, timing, supercharged, timing, vanilla, timing, ui upgrade, timing,
# explode vanilla, transition") each line comes up whole on its own beat
BEAT = 560
page = EMPTY.copy(); hold(page, 280)
for key in ("the", "word", "super"):
    y0, y1 = S2_ROWS[key]; page[y0:y1 + 1] = S2[y0:y1 + 1]; hold(page, BEAT)
# (1.0, Hermit, Nov 28 2026: "There should just be an explosion that transitions into the next [scene]. So there's no
# fire at the bottom ... as vanilla is appearing, that's when the explosion happens.") A fireball bursts behind VANILLA
# as it appears, white at the heart, through yellow and orange to a red rim, cooling to smoke as it spreads; UI UPGRADE
# comes up in it, and its smoke fills the window for ZeD-GUI to rise through
SMOKE = [(34, 32, 36), (52, 49, 54), (76, 72, 78)]          # thin, mid, thick: darker (Hermit, Nov 28 2026)
EX_C = (63, 86)                                                          # behind the VANILLA button's middle
EX_R = [3, 8, 14, 21, 29, 38, 48, 58, 68, 78, 88, 98]
_exn = np.random.default_rng(7).random((G, G))


# (Hermit, Nov 28 2026: "more sparks and darker plumes of smoke") the fireball cools into billowing dark plumes (a
# smooth noise picks dark, mid or light smoke for each pixel), and sparks fly out of it past its rim with short trails
_pl = np.asarray(Image.fromarray((np.random.default_rng(11).random((14, 14)) * 255).astype(np.uint8)).resize((G, G), Image.BICUBIC)).astype(float) / 255
PLUME = [(24, 22, 26), (42, 39, 44), (66, 62, 68)]                    # dark smoke: soot, plume, its lit edge
_sr = np.random.default_rng(1945)
SPARKS = [(float(_sr.uniform(0, 2 * np.pi)), float(_sr.uniform(4.5, 9.0)), int(_sr.integers(0, 3))) for _ in range(70)]
SPARK_COL = [(255, 255, 235), (255, 230, 110), (255, 160, 40), (230, 70, 30), (140, 40, 30)]


def explosion(img, k, keep=None):
    """frame k of the blast: the fireball and its plumes on the dark, the sparks over everything but the words"""
    r = EX_R[min(k, len(EX_R) - 1)]
    cool = min(1.0, k / 8.0)                                             # 0 fire, 1 smoke
    yy, xx = np.mgrid[_top:121, 7:120]
    d = np.sqrt((xx - EX_C[0]) ** 2 + ((yy - EX_C[1]) * 1.15) ** 2) / max(r, 1) + (_exn[yy, xx] - 0.5) * 0.22
    reg = img[_top:121, 7:120]
    dark = np.all(reg == np.array(BASE), axis=-1)
    pl = _pl[yy, xx]
    smoke_c = np.where((pl < 0.42)[..., None], np.array(PLUME[0]), np.where((pl < 0.68)[..., None], np.array(PLUME[1]), np.array(PLUME[2])))
    bands = [(0.35, (255, 250, 220)), (0.55, (255, 220, 90)), (0.75, (250, 150, 40)), (0.92, (220, 60, 40)), (1.0, (120, 30, 30))]
    lo = 0.0
    for hi, col in bands:
        m = dark & (d >= lo) & (d < hi)
        c = np.array(col)[None, None, :] * (1 - cool) + smoke_c * cool
        reg[m] = c[m].astype(img.dtype)
        lo = hi
    # the sparks: out from the heart, slowing, cooling from white to a dull red, gone after a while
    keep = keep if keep is not None else np.zeros(img.shape[:2], bool)
    for ang, v, lag in SPARKS:
        t = k - lag
        if t < 1 or t > 9: continue
        dist = v * (1 - np.exp(-t / 3.0)) * 6
        col = SPARK_COL[min(4, t // 2)]
        for tr in (0.0, 0.18, 0.34):                                     # the spark and its trail
            dd = dist * (1 - tr)
            px = int(round(EX_C[0] + dd * np.cos(ang))); py = int(round(EX_C[1] + dd * np.sin(ang) + t * t * 0.08))
            if 7 <= px <= 119 and _top <= py <= 120 and not keep[py, px]:
                img[py, px] = col if tr == 0 else SPARK_COL[min(4, t // 2 + 1)]
    return img


# (1.0, Hermit, Nov 28 2026: "the letters [of VANILLA] appear to destruct. So they explode out with the explosion ...
# tilt differently, zoom out differently ... look like that's where the explosion happened") VANILLA comes up, a beat,
# then the button is gone in the blast and its seven letters fly out from the heart of it, each its own way: a spin, a
# speed, growing as it comes at you or shrinking as it goes, falling a little
y0, y1 = S2_ROWS["vanilla"]
before = page.copy()                                                     # the card without the button
page[y0:y1 + 1] = S2[y0:y1 + 1]
hold(page, BEAT)                                                         # VANILLA, a beat
# (Hermit, Nov 28 2026: "have a cursor pointer come on screen, stage right, click on vanilla while the button is green,
# and then exit stage right") the arrow pointer slides in from the right, settles on the button, clicks it (the
# button's fill lights up while it is down) and slides back out to the right; then the button turns red
POINTER = ["B.........",
           "BB........",
           "BWB.......",
           "BWWB......",
           "BWWWB.....",
           "BWWWWB....",
           "BWWWWWB...",
           "BWWWWWWB..",
           "BWWWWWWWB.",
           "BWWWWBBBBB",
           "BWWBWWB...",
           "BWB.BWWB..",
           "BB..BWWB..",
           "B....BWWB.",
           ".....BWWB.",
           "......BB.."]


def pointer(img, x, y):
    """the arrow over everything, its tip at (x, y)"""
    img = img.copy()
    for j, row in enumerate(POINTER):
        for i, ch in enumerate(row):
            px, py = int(round(x)) + i, int(round(y)) + j
            if ch != "." and 0 <= px < G and 0 <= py < G:
                img[py, px] = (0, 0, 0) if ch == "B" else (255, 255, 255)
    return img


_gb = np.all(page == np.array((0, 255, 0)), axis=-1); _gys, _gxs = np.nonzero(_gb)
_gf = np.array([int(round(0 * 0.25 + BASE[i] * 0.75)) if i != 1 else int(round(255 * 0.25 + BASE[1] * 0.75)) for i in range(3)])
PRESSED = page.copy()                                                    # the button held down: its fill lit
_pr = PRESSED[_gys.min() + 1:_gys.max(), _gxs.min() + 1:_gxs.max()]
_pr[np.all(_pr == _gf, axis=-1)] = [int(round(255 * 0.5 + BASE[1] * 0.5)) if i == 1 else int(round(BASE[i] * 0.5)) for i in range(3)]
TIP = (84.0, 88.0)                                                       # on the button, between the letters' feet
IN0, OUT1 = (131.0, 108.0), (131.0, 70.0)                                # off the right edge


def glide(a, b, n, ms, img, ease):
    global ph, off
    for k in range(1, n + 1):
        t = k / float(n); e = 1 - (1 - t) ** 2 if ease == "out" else t * t
        add(pointer(img.copy(), a[0] + (b[0] - a[0]) * e, a[1] + (b[1] - a[1]) * e), ms)   # (ph and off untouched: the
                                                                         #  smoke after it, and the approved still, unchanged)


def still(img, ms):
    global ph, off
    add(pointer(img.copy(), TIP[0], TIP[1]), ms)


glide(IN0, TIP, 8, 60, page, "out")                                      # in from stage right
still(page, 200)                                                         # it settles
still(PRESSED, 80); still(PRESSED, 80)                                   # click: the button down (two frames, so the
                                                                         #  palette, read from every other frame, sees it)
still(page, 200)                                                         # and up
glide(TIP, OUT1, 6, 60, page, "in")                                      # out stage right
add(page.copy(), 140)
# (1.0, Hermit, Nov 28 2026: "the game's positive button transitioning with grid lines to ... red, the negative color")
# the button turns from the game's accept green to its cancel red (bad highlight, 1, 0, 0 by default) on its scan
# lines: the even rows sweep red down the button, then the odd rows fill in, the border turning red midway
VG, VR = np.array((0, 255, 0)), np.array((255, 0, 0))
_bx = np.all(S2 == VG, axis=-1)                                          # the green border
_bys, _bxs = np.nonzero(_bx)
BX0, BX1, BY0, BY1 = _bxs.min(), _bxs.max(), _bys.min(), _bys.max()
GF = np.array([int(round(0 * 0.25 + BASE[i] * 0.75)) if i != 1 else int(round(255 * 0.25 + BASE[1] * 0.75)) for i in range(3)])
RF = np.array([int(round(255 * 0.25 + BASE[0] * 0.75)), int(round(BASE[1] * 0.75)), int(round(BASE[2] * 0.75))])
CW, CH = 6, 4                                                            # the grid's cells
RED_BTN = page.copy()
_reg = RED_BTN[BY0:BY1 + 1, BX0:BX1 + 1]
_reg[np.all(_reg == GF, axis=-1)] = RF
_reg[np.all(_reg == VG, axis=-1)] = VR


def scan_frame(even, odd, border):
    """the button turning red on its scan lines (Hermit, Nov 28 2026: "scan lines, not grid lines"): the even rows
    turned red down to `even` (0..1) of its height, then the odd rows down to `odd`; its border red if border"""
    img = page.copy()
    iy0, iy1 = BY0 + 1, BY1 - 1
    h = iy1 - iy0 + 1
    for r in range(h):
        done = (r % 2 == 0 and r < h * even) or (r % 2 == 1 and r < h * odd)
        if done:
            row = img[iy0 + r, BX0 + 1:BX1]
            row[np.all(row == GF, axis=-1)] = RF
            row[np.all(row == VG, axis=-1)] = VR                           # (the letters turn with it)
    if border:
        reg = img[BY0:BY1 + 1, BX0:BX1 + 1]; reg[np.all(reg == VG, axis=-1)] = VR
    return img


for k in range(1, 6):                                                    # the even lines sweep down
    off += 1; add(tape(scan_frame(k / 5.0, 0.0, k >= 3), off // 2), 60)
for k in range(1, 6):                                                    # then the odd lines fill in between
    off += 1; add(tape(scan_frame(1.0, k / 5.0, True), off // 2), 60)
page = RED_BTN.copy()
hold(page, 280)                                                          # red, a beat
u0, u1 = S2_ROWS["upgrade"]; page[u0:u1 + 1] = S2[u0:u1 + 1]; before[u0:u1 + 1] = S2[u0:u1 + 1]
hold(page, BEAT)                                                         # UI UPGRADE, a beat, then VANILLA blows
_vw = np.all(S2W[BTN_TXT:BTN_TXT + 15] == np.array(WHT), axis=-1)                        # its letters' white, in the button
_cols = np.nonzero(_vw.any(axis=0))[0]
LETTERS = []
_runs = []
for c in _cols:
    if _runs and c == _runs[-1][1] + 1: _runs[-1][1] = c
    else: _runs.append([c, c])
_lr = np.random.default_rng(2026)
for a, b in _runs:
    m = _vw[:, a:b + 1]
    ys = np.nonzero(m.any(axis=1))[0]
    spr = np.zeros((ys.max() - ys.min() + 1, b - a + 1, 4), np.uint8)
    spr[m[ys.min():ys.max() + 1]] = (255, 255, 255, 255)                 # (white: the button's words, as the game's)
    cx, cy = (a + b) / 2.0, BTN_TXT + (ys.min() + ys.max()) / 2.0
    dx, dy = cx - EX_C[0], cy - EX_C[1] - 6
    n = max(1e-3, (dx * dx + dy * dy) ** 0.5)
    LETTERS.append({"img": Image.fromarray(spr, "RGBA"), "x": cx, "y": cy, "vx": dx / n * float(_lr.uniform(5, 9)),
                    "vy": dy / n * float(_lr.uniform(4, 7)) - float(_lr.uniform(1.5, 3.5)),
                    "spin": float(_lr.uniform(14, 38)) * (1 if _lr.random() < 0.5 else -1),
                    "zoom": float(_lr.uniform(-0.07, 0.16))})


def letters(img, t):
    """VANILLA's letters t frames into the blast, over everything in the window"""
    if t < 0: return img
    base = Image.fromarray(img.astype(np.uint8))
    for L in LETTERS:
        z = max(0.25, 1 + L["zoom"] * t)
        im = L["img"]
        im = im.resize((max(1, int(round(im.width * z))), max(1, int(round(im.height * z)))), Image.NEAREST)
        im = im.rotate(L["spin"] * t, resample=Image.NEAREST, expand=True)
        x = L["x"] + L["vx"] * t; y = L["y"] + L["vy"] * t + 0.35 * t * t
        px, py = int(round(x - im.width / 2)), int(round(y - im.height / 2))
        lay = Image.new("RGBA", base.size, (0, 0, 0, 0)); lay.paste(im, (px, py), im)
        arr = np.asarray(lay); m = arr[..., 3] > 0
        m[:_top, :] = False; m[121:, :] = False; m[:, :7] = False; m[:, 120:] = False
        out = np.asarray(base).copy(); out[m] = arr[..., :3][m]
        base = Image.fromarray(out)
    return np.asarray(base).copy()


# (1.0, Hermit, Nov 28 2026: "As vanilla explodes, the all-in-one supercharged UI upgrade come together and get
# larger, occupying the space where vanilla just exploded as it's transitioning out to the next scene.") The four other
# lines leave their places, close up into one stack on the blast's heart and grow as they come; the smoke then takes them
GATHER = []
for key in ("the", "word", "super", "upgrade"):
    r0, r1 = S2_ROWS[key]
    band = S2[r0:r1 + 1]                                                  # (each line keeps its own colours as it grows)
    m = np.any(band != np.array(BASE), axis=-1); m[:, :7] = False; m[:, 120:] = False
    cols = np.nonzero(m.any(axis=0))[0]
    c0, c1 = cols.min(), cols.max() + 1
    spr = np.zeros((r1 - r0 + 1, c1 - c0, 4), np.uint8)
    spr[..., :3] = band[:, c0:c1]; spr[..., 3] = np.where(m[:, c0:c1], 255, 0)
    im = Image.fromarray(spr, "RGBA")
    z = min(2.0 if key == "the" else 1.6, 108.0 / im.width)               # as large as the window lets it
    GATHER.append({"img": im, "y": (r0 + r1) / 2.0, "z": z})
_gh = [g["img"].height * g["z"] for g in GATHER]
_gy = EX_C[1] - (sum(_gh) + 3 * (len(_gh) - 1)) / 2.0                     # the stack, centred on the blast
for g, h in zip(GATHER, _gh):
    g["ty"] = _gy + h / 2.0; _gy += h + 3


def gather(img, e):
    """the four lines e of the way (0..1) from their places to the stack, growing as they come"""
    base = Image.fromarray(img.astype(np.uint8))
    for g in GATHER:
        z = 1 + (g["z"] - 1) * e
        im = g["img"].resize((max(1, int(round(g["img"].width * z))), max(1, int(round(g["img"].height * z)))), Image.NEAREST)
        y = g["y"] + (g["ty"] - g["y"]) * e
        base.paste(im, (int(round(63.5 - im.width / 2)), int(round(y - im.height / 2))), im)
    return np.asarray(base).copy()


def ease(t): return t * t * (3 - 2 * t)


KEEP = np.zeros((G, G), bool); KEEP[:_top] = True
page = EMPTY.copy()                                                      # the lines are drawn moving, over the blast
for k in range(12):
    e = ease(min(1.0, k / 8.0))
    ph += 1; off += 1
    add(tape(letters(gather(explosion(page.copy(), k, KEEP), e), k), off // 2), 60 if k < 6 else 90)
BLAST = gather(explosion(page.copy(), 11), 1.0)                          # the stack in the smoke it leaves
hold(BLAST, 700)

# ------------------------------------------------------------------ scene 3 (the director, Nov 11 2026: "The flames
# turn into smoke and ZeD-GUI ... comes rising from the smoke ... animate upward through the smoke from below")
F57['Z'] = ["11111", "00001", "00010", "00100", "01000", "10000", "11111"]
F57['e'] = ["00000", "00000", "01110", "10001", "11111", "10000", "01111"]
SMOKE = [(34, 32, 36), (52, 49, 54), (76, 72, 78)]          # thin, mid, thick (darker, Hermit Nov 28 2026)
BODY = (27, 120)   # (1.0: no tape, the window's body to its foot)


def lerp(a, b, t): return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def cooling(img, phase, t):
    """the fire cooling: the same flames, their colours drawn toward smoke grey by t (0 fire, 1 grey)"""
    fl = flames(np.tile(np.array(BASE, dtype=img.dtype), img.shape[:2] + (1,)), phase)   # flames alone, to find them
    for col in (FL_TIP, FL_RED, FL_ORA, FL_YEL, FL_HOT):
        m = np.all(fl == np.array(col), axis=-1) & np.all(img == np.array(BASE), axis=-1)
        grey = SMOKE[1] if col in (FL_TIP, FL_RED) else SMOKE[2]
        img[m] = lerp(col, grey, t)
    return img


_rng = np.random.default_rng(1993)
_NOISE = [_rng.random((40, 24)), _rng.random((40, 24))]               # two octaves of value noise, wrapped


def _vnoise(R, x, y):
    h, w = R.shape
    x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int); fx = x - x0; fy = y - y0
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
    a = R[y0 % h, x0 % w]; b = R[y0 % h, (x0 + 1) % w]; c = R[(y0 + 1) % h, x0 % w]; d = R[(y0 + 1) % h, (x0 + 1) % w]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def smoke(img, phase, top, thin=0.0, floor=0):
    """dithered smoke billowing up over the body from row `top`; thinned by `thin`; `floor` keeps a low haze
    (the ashes) in the bottom rows whatever the thinning"""
    y0, y1 = BODY
    yy, xx = np.mgrid[y0:y1 + 1, 7:120].astype(float)
    n = 0.65 * _vnoise(_NOISE[0], xx / 9.0 + np.sin(yy / 13.0 + phase * 0.3) * 0.6, (yy + phase * 2.2) / 7.0) \
        + 0.35 * _vnoise(_NOISE[1], xx / 4.0, (yy + phase * 3.5) / 3.5)
    edge = np.clip((yy - top) / 16.0, 0, 1)
    d = np.clip(n * 1.25 * edge - thin, 0, 1)
    if floor:
        haze = np.clip((yy - (y1 - floor)) / floor, 0, 1) * n * 1.5
        d = np.maximum(d, haze)
    th = (BAYER[yy.astype(int) % 4, xx.astype(int) % 4] + 0.5) / 16
    reg = img[y0:y1 + 1, 7:120]
    for lvl, col in ((0.30, SMOKE[0]), (0.50, SMOKE[1]), (0.70, SMOKE[2])):
        reg[d > lvl + (th - 0.5) * 0.25] = col
    return img


EMBER = [(240, 128, 30), (250, 204, 56), (220, 52, 44)]


def embers(img, phase, k=7):
    """a few sparks in the ashes, blinking"""
    r = np.random.default_rng(phase)
    for _ in range(k):
        x = int(r.integers(9, 118)); y = int(r.integers(111, 120))
        img[y, x] = EMBER[int(r.integers(0, 3))]
    return img


SUB = {"on": False, "words": 2}
GOLD_TOP, GOLD_MID, GOLD_LOW = (255, 214, 92), (230, 172, 46), (178, 120, 26)
GLINT = (255, 250, 214)
SHIM = {"n": 0}
SHIM_EVERY, SHIM_STEP = 26, 7                                        # a sweep of about 20 frames, then a rest


def logo(img, y):
    """ZeD-GUI, big: the text colour on the red shadow, clipped to the body"""
    A = Art(); A.im = Image.fromarray(img.astype(np.uint8)); A.px = A.im.load(); A.d = ImageDraw.Draw(A.im)
    t = "ZeD-GUI"; SC, GP = 3, 2                                        # 3x letters, 2 pixels apart
    w = sum(len(F57[c][0]) * SC for c in t) + GP * (len(t) - 1); x0 = 62 - w // 2   # (Hermit: centred in the window, its shadow counted)
    layer = Image.new("RGB", (G, G), (0, 0, 0)); L = Art(); L.im = layer; L.px = layer.load(); L.d = ImageDraw.Draw(layer)
    for dx, dy, col in ((2, 2, SHADOW_RED), (0, 0, TEXT)):
        x = x0
        for c in t:
            L.text(c, x + dx, y + dy, col, F57, scale=SC); x += len(F57[c][0]) * SC + GP
    # (1.0, Hermit, Nov 28 2026: "Can the ZeD-GUI text be gold and kind of shimmer?") The letters' face in gold, lighter
    # at the top and deeper at the foot, and a bright glint that slants across them every couple of seconds
    arr = np.asarray(layer).copy()
    face = np.all(arr == np.array(TEXT), axis=-1)
    SHIM["n"] += 1
    glint = (SHIM["n"] % SHIM_EVERY) * SHIM_STEP - 24              # the glint's place along the name
    for (yy, xx) in zip(*np.nonzero(face)):
        r = (yy - y) / 20.0                                          # 0 at the letters' top, 1 at their foot
        col = GOLD_TOP if r < 0.3 else GOLD_MID if r < 0.7 else GOLD_LOW
        d = (xx + (yy - y)) - glint
        if 0 <= d < 3: col = GLINT
        elif 3 <= d < 5 or -2 <= d < 0: col = GOLD_TOP
        arr[yy, xx] = col
    # (1.0, Hermit, Nov 28 2026: "Double Freedom under ZeD-GUI") in white on a red shadow; it comes in after the name
    # has risen, with a burst of fireworks (SUB["on"], set by the reveal below)
    if not SUB["on"]:
        out = img.copy()
        m = np.any(arr != 0, axis=-1); m[:BODY[0], :] = False; m[BODY[1] + 1:, :] = False; m[:, :7] = False; m[:, 120:] = False
        out[m] = arr[m]
        return out
    sub = Image.new("RGB", (G, G), (0, 0, 0)); U = Art(); U.im = sub; U.px = sub.load(); U.d = ImageDraw.Draw(sub)
    st = "DOUBLE FREEDOM"; sg = 2
    sx = 63 - (U.tw(st, F57, gap=sg) + 1) // 2; sy = y + 29   # (centred, its shadow counted)
    # (Hermit, Nov 28 2026: "stagger, double appears first and then freedom") each word in its own place in the line
    words = [("DOUBLE", sx)]
    if SUB["words"] >= 2: words.append(("FREEDOM", sx + U.tw("DOUBLE ", F57, gap=sg) + sg))
    # (Hermit, Nov 28 2026: "red, white, and blue, each letter ... transition through each color ... like marching ants of
    # color") each letter red, white or blue in turn, the colours stepping one letter along every other frame
    RWB = (RED, WHT, BLUE)
    step = SHIM["n"] // 4                                                # (Hermit: slower, one letter every fourth frame)
    li = 0
    for wt, wx in words:
        x = wx
        for ch in wt:
            col = RWB[(li - step) % 3]
            U.text(ch, x + 1, sy + 1, SHADOW_INK, F57, gap=sg); U.text(ch, x + 2, sy + 1, SHADOW_INK, F57, gap=sg)
            U.text(ch, x + 1, sy, col, F57, gap=sg); x = U.text(ch, x, sy, col, F57, gap=sg)
            li += 1
    sa = np.asarray(sub); sm = np.any(sa != 0, axis=-1)
    # (Hermit, Nov 28 2026: "After DOUBLE FREEDOM are both on screen, they grow just a tad bit larger") once FREEDOM is
    # up, the line grows to GROW_TO over GROW_N frames, eased, about its own middle, and stays that size
    if SUB.get("g") is not None:
        k = min(1.0, SUB["g"] / float(GROW_N)); k = k * k * (3 - 2 * k)
        z = 1 + (GROW_TO - 1) * k
        SUB["g"] += 1
        if z > 1.001:
            ys_, xs_ = np.nonzero(sm)
            y0_, y1_, x0_, x1_ = ys_.min(), ys_.max() + 1, xs_.min(), xs_.max() + 1
            spr = np.zeros((y1_ - y0_, x1_ - x0_, 4), np.uint8)
            spr[..., :3] = sa[y0_:y1_, x0_:x1_]; spr[..., 3] = np.where(sm[y0_:y1_, x0_:x1_], 255, 0)
            im = Image.fromarray(spr, "RGBA")
            im = im.resize((int(round(im.width * z)), int(round(im.height * z))), Image.NEAREST)
            cx_, cy_ = (x0_ + x1_) / 2.0, (y0_ + y1_) / 2.0
            lay = Image.new("RGBA", (G, G), (0, 0, 0, 0))
            lay.paste(im, (int(round(cx_ - im.width / 2.0)), int(round(cy_ - im.height / 2.0))), im)
            la = np.asarray(lay); sm = la[..., 3] > 0; sa = la[..., :3]
    arr[sm] = sa[sm]
    out = img.copy()
    m = np.any(arr != 0, axis=-1); m[:BODY[0], :] = False; m[BODY[1] + 1:, :] = False; m[:, :7] = False; m[:, 120:] = False
    out[m] = arr[m]
    return out


for i in range(1, 9):                                                    # the blast's smoke billows and fills the window
    ph += 1; off += 1
    add(tape(smoke(BLAST.copy(), ph, 120 - i * 12), off // 2), 110)
EMPTY3 = EMPTY.copy()
LOGO_Y = 58
RISE = [118, 108, 98, 89, 81, 74, 68, 63, 60, 58]                        # rising, slowing as it arrives
RISE_START = len(frames)                                                 # (1.0, Hermit: the loop starts here, ZeD-GUI rising from the smoke)
for n, y in enumerate(RISE):                                             # ZeD-GUI rises from below through the smoke
    ph += 1; off += 1
    img = logo(EMPTY3, y)
    img = smoke(img, ph, 0, thin=0.12 + 0.06 * n, floor=14)                    # the smoke over it, thinning as it comes up
    add(tape(img, off // 2), 110)
# a bald eagle soars across behind it, rising low left to high right (the director, Nov 11 2026), clipped to the
# window. The sprite is eagle_px_64.png, drawn by eagle_build.py in this picture's pixel style on the form of the
# director's photo (eagle_photo.jpg), facing right
# 1.0 (Hermit, Nov 28 2026): two eagles, one close and one far, both on screen at once but never in step. The close one
# (eagle_px_88.png, eagle_build.py at 88) crosses fast from low left; the far one (eagle_px_44.png, at 44, a shade
# toward the window's dark) crosses slowly from low right, setting off a little later
_HERE = os.path.dirname(os.path.abspath(__file__))
EAGLE = np.asarray(Image.open(os.path.join(_HERE, "eagle_px_112.png")).convert("RGBA"))   # wide enough to span ZeD-GUI


# the second eagle (1.0, Hermit, Nov 28 2026: "a second eagle from the lower right, staggered so they aren't synced"):
# the same sprite facing left, rising from low right to high left
EAGLE2 = np.asarray(Image.open(os.path.join(_HERE, "eagle_px_58.png")).convert("RGBA"))[:, ::-1].copy()
EAGLE2[..., :3] = (EAGLE2[..., :3] * 0.8 + np.array(BASE) * 0.2).astype(np.uint8)     # the distance: a shade of the dark


def eagle(img, x, y, spr=None):
    spr = EAGLE if spr is None else spr
    h, w = spr.shape[:2]
    for j in range(h):
        yy = y + j
        if yy < BODY[0] or yy > BODY[1]: continue
        for i in range(w):
            xx = x + i
            if xx < 7 or xx > 119 or spr[j, i, 3] == 0: continue
            img[yy, xx] = spr[j, i, :3]
    return img


# small fireworks in the sky behind it, red, white and blue, as the eagle flies (the director, Nov 11 2026)
FW_COL = {"red": [(255, 120, 110), (236, 72, 64), (150, 30, 34)], "white": [(255, 255, 255), (220, 220, 214), (130, 130, 128)],
          "blue": [(170, 205, 255), (110, 160, 255), (50, 80, 160)]}
BURSTS = [(30, 40, 1, "red"), (98, 34, 5, "white"), (60, 95, 9, "blue"), (22, 92, 12, "white"), (96, 90, 15, "red"),
          (64, 33, 17, "blue")]                                         # (x, y, frame it launches, colour)


def firework(img, x, y, age, col, big=1.0):
    """age 0-2 the shell climbs (a spark and its trail), 3-9 it bursts: twelve spokes of dots spreading, then fading"""
    c = FW_COL[col]
    def put(px, py, cc):
        for qx, qy in (((0, 0), (1, 0), (0, 1), (1, 1)) if big > 1.2 else ((0, 0),)):   # a big shell's sparks are 2 x 2
            if 7 <= px + qx <= 119 and BODY[0] <= py + qy <= BODY[1]: img[py + qy, px + qx] = cc
    if age < 0 or age > 9: return img
    if age <= 2:
        sy = y + (2 - age) * 5
        put(x, sy, (255, 236, 170)); put(x, sy + 1, (200, 140, 60)); put(x, sy + 3, (120, 80, 40))
        return img
    k = age - 3                                                          # 0..6
    r = [1, 3, 5, 6, 7, 7.5, 8][k] * big
    tone = c[0] if k < 2 else c[1] if k < 5 else c[2]
    spokes = 20 if big > 1.2 else 12
    for a in range(spokes):
        ang = a * 2 * np.pi / spokes + (np.pi / spokes if a % 2 else 0)
        put(int(round(x + r * np.cos(ang))), int(round(y + r * np.sin(ang) + (k * k) * 0.08)), tone)
        if 1 <= k <= 4:
            put(int(round(x + (r - 2) * np.cos(ang))), int(round(y + (r - 2) * np.sin(ang))), c[1] if k < 3 else c[2])
            if big > 1.2:                                                # a big shell: a third ring of dots between
                put(int(round(x + (r * 0.55) * np.cos(ang + np.pi / 12))), int(round(y + (r * 0.55) * np.sin(ang + np.pi / 12))), c[0] if k < 3 else c[1])
    if k == 0:
        put(x, y, (255, 255, 255))
        if big > 1.2:                                                    # a big shell flashes white at its heart
            for fx in range(-2, 3):
                for fy in range(-2, 3):
                    if abs(fx) + abs(fy) <= 2: put(x + fx, y + fy, (255, 255, 230))
    return img


FLIGHT = 18                                                              # frames for the crossing
EAGLE_FIRST = int(os.environ.get("EAGLE_FIRST", "9"))   # (1.0, Hermit: ZeD-GUI with the eagle first; the eagle beside the name)
SKY = {"t": None}


# (Hermit, Nov 28 2026: "First, the small one further in the distance, and then the closer one, big enough to fit
# behind all of ZeD-GUI, slows down when it passes behind ZeD-GUI, and then flies off.")
BIG_LAG = 12                                                             # frames after the far one sets off
FLIGHT1, FLIGHT2 = 30, 26                                                # the close one (eased), the far one (steady)
BIG_MID = 15                                                             # the close one's frame at the name: the still


def glide(t):
    # its place along the path: quick, slowing to a fifth of its speed behind the name at the middle, quick again
    k = 0.8
    return t + k * np.sin(2 * np.pi * t) / (2 * np.pi)


def stand(i, n, ms, flight=None, flight2=None):
    global ph, off
    ph += 1; off += 1
    img = smoke(EMPTY3.copy(), ph // 3, 0, thin=0.4 + 0.08 * min(i, 8), floor=14)   # the ashes drift slowly (and keep the file small)
    img = embers(img, ph // 2)
    if SKY["t"] is not None:
        for bx, by, start, col in BURSTS: firework(img, bx, by, SKY["t"] - start, col)
        SKY["t"] += 1
    if REV["t"] is not None:                                             # the big shells that bring the words
        for bx, by, start, col in REVEAL: firework(img, bx, by, REV["t"] - start, col, big=3.0)
    if flight2 is not None:                                              # the far one: behind everything
        t = flight2 / (FLIGHT2 - 1)
        img = eagle(img, int(round(128 - t * 174)), int(round(96 - t * 126)), EAGLE2)
    if flight is not None:                                               # the close one: centred on the name midway
        u = glide(flight / (FLIGHT1 - 1))
        h, w = EAGLE.shape[:2]
        cx, cy = -64 + u * 256, 100 - u * 94                             # its middle: low left, the name (64, 58: the head just over it), high right
        img = eagle(img, int(round(cx - w / 2)), int(round(cy - h / 2)))
    img = logo(img, LOGO_Y)
    add(tape(img, off // 2), ms)


# (1.0, Hermit, Nov 28 2026: "Double Freedom should appear after the GUI rises ... with fireworks ... explosion,
# fireworks, double freedom.") Three big shells go up under the name, red, white and blue, a beat apart; as they burst
# DOUBLE FREEDOM appears among them
# (Hermit, Nov 28 2026: "The word double should be synced to the first eagle. The word freedom should be synced to the
# second eagle.") The words and their shells now come with the eagles, below: DOUBLE as the small far eagle passes the
# name, with the red shell; FREEDOM as the big one slows behind it, with the white shell and then the blue
REV = {"t": None}
GROW_AFTER, GROW_N, GROW_TO = 5, 10, 1.14                                # (a tad: 14 percent, over 10 frames)
for i in range(7):                                                       # it stands proud over the ashes
    stand(i, 7, 140)
SKY["t"] = 0
DOUBLE_AT = 13                                                           # the small eagle at the middle of its crossing
FREEDOM_AT = BIG_LAG + BIG_MID                                           # the big eagle slowing behind the name
REVEAL = [(26, 84, DOUBLE_AT - 3, "red"), (102, 82, FREEDOM_AT - 3, "white"), (64, 100, FREEDOM_AT - 1, "blue")]
for f in range(max(FLIGHT2, BIG_LAG + FLIGHT1)):                         # the far one, then the close one, out of step
    f1 = f - BIG_LAG
    REV["t"] = f
    if f == DOUBLE_AT: SUB["on"] = True; SUB["words"] = 1                 # DOUBLE, with the small eagle
    if f == FREEDOM_AT: SUB["words"] = 2                                   # FREEDOM, with the big one
    if f1 == BIG_MID: STILL_AT = len(frames)                             # (the still: the close eagle at the name)
    if f == FREEDOM_AT + GROW_AFTER: SUB["g"] = 0                         # both words up a moment: they start to grow
    stand(8, 0, 80, f1 if 0 <= f1 < FLIGHT1 else None, f if f < FLIGHT2 else None)
REV["t"] = None
for i in range(4):                                                       # and it stands on
    stand(8, 0, 140)
# (1.0, Hermit, Nov 28 2026: "The transition between ZeD-GUI DOUBLE FREEDOM and the year is 1993 should be a monitor
# turning off, like we do with the main menu screen when loading into a game.") The main menu's power off
# (ZeD_MainMenu.lua MM.drawPowerOff, 170 / 150 / 180 ms): the picture squeezes to the middle row, brightening to the
# phosphor; the line draws in from both ends; the dot fades. Then the 1993 card builds on the window
PHOS = np.array((219, 240, 255))
_last = frames[-1][0].copy()
_bx0, _bx1, _by0, _by1 = 7, 120, _top, 121                                # the window's body (its glass)
_bw, _bh = _bx1 - _bx0, _by1 - _by0
_cy = _by0 + _bh // 2


def body_black(img):
    out = img.copy(); out[_by0:_by1, _bx0:_bx1] = (0, 0, 0); return out


for i in range(1, 5):                                                    # the picture squeezes, brightening
    k = i / 4.0
    bh = max(1, int(_bh * (1 - k * k)))
    pic = np.asarray(Image.fromarray(_last[_by0:_by1, _bx0:_bx1].astype(np.uint8)).resize((_bw, bh), Image.NEAREST)).astype(float)
    pic = pic * (1 - (0.15 + 0.75 * k)) + PHOS * (0.15 + 0.75 * k)
    img = body_black(_last); y = _cy - bh // 2
    img[y:y + bh, _bx0:_bx1] = pic.astype(img.dtype)
    off += 1; add(tape(img, off // 2), 45)
for i in range(1, 4):                                                    # the line draws in from both ends
    k = i / 3.0
    lw = max(2, int(_bw * (1 - k * k)))
    img = body_black(_last); x = 63 - lw // 2
    img[_cy - 1:_cy + 2, x:x + lw] = (PHOS * 0.3).astype(img.dtype)
    img[_cy, x:x + lw] = PHOS.astype(img.dtype)
    off += 1; add(tape(img, off // 2), 50)
for i in range(4):                                                       # the dot fades
    a = 1 - i / 4.0
    img = body_black(_last)
    img[_cy - 2:_cy + 3, 61:66] = (PHOS * 0.3 * a).astype(img.dtype)
    img[_cy - 1:_cy + 2, 62:65] = (PHOS * a).astype(img.dtype)
    off += 1; add(tape(img, off // 2), 45)
off += 1; add(tape(body_black(_last), off // 2), 300)                    # the glass dark, a beat
# back to 1993: the window builds itself again
page = tape(EMPTY1, off // 2); add(page, 400)
off += 1; add(tape(page, off // 2), 280)                                # (no ribbon: THE YEAR IS types straight on)
_yr = slice(ROWS["year"][0], ROWS["year"][1])
xs = [c for c in range(7, 120) if (FINAL[_yr, c] != EMPTY1[_yr, c]).any()]   # (its letters, whatever their colour)
x_start, x_end = min(xs), max(xs) + 1
for x in range(x_start, x_end + 8, 8):                                 # THE YEAR IS types
    y0, y1 = ROWS["year"]
    page[y0:y1 + 1, :min(x, x_end)] = FINAL[y0:y1 + 1, :min(x, x_end)]
    off += 1; add(tape(page, off // 2), 90)
for a, b in DIGIT_SPANS:                                               # 1993., a glyph at a time
    y0, y1 = ROWS["1993"]
    page[y0:y1 + 1, a:b] = FINAL[y0:y1 + 1, a:b]
    off += 1; add(tape(page, off // 2), 220)
for i in range(1, 6):                                                  # the white lines dither in
    img = page.copy(); dissolve(img, ROWS["blue1"], i / 5); dissolve(img, ROWS["blue2"], max(0, (i - 1) / 4))
    off += 1; add(tape(img, off // 2), 90)
page = img.copy(); page[ROWS["blue1"][0]:ROWS["blue2"][1] + 1] = FINAL[ROWS["blue1"][0]:ROWS["blue2"][1] + 1]
off += 1; add(tape(page, off // 2), 400)
y0, y1 = ROWS["all"]; page[y0:y1 + 1] = FINAL[y0:y1 + 1]            # ALL OF IT. appears
off += 1; add(tape(page, off // 2), 300)

# 1.0 (Hermit, Nov 28 2026): ZeD-GUI with the eagle is the first part, not the last. The loop is turned to start on the
# eagle beside the name; the rest follows as before (it stands on, 1993 builds, the fire, the smoke, ZeD-GUI rises, the
# eagle crosses back to here). Frame 1, the still, is that eagle frame.
_still = Image.fromarray(frames[STILL_AT][0].astype(np.uint8))         # the poster keeps the eagle behind the name
frames = frames[RISE_START:] + frames[:RISE_START]                       # (Hermit, Nov 28 2026: start where ZeD-GUI rises)
_still.resize((512, 512), Image.NEAREST).save(os.path.join(OUT, "zed_poster_512.png"))
_still.resize((G * K, G * K), Image.NEAREST).save(os.path.join(OUT, "year_1993_dark_1024.png"))
_still.resize((512, 512), Image.NEAREST).save(os.path.join(OUT, "year_1993_dark_512.png"))

# the GIF: 512, one palette, looping; frame 1 is the still (what Steam shows before it plays)
S = 4
pal = Image.fromarray(np.vstack([f for f, _ in frames[::2]]).astype(np.uint8)).quantize(colors=128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
imgs = [Image.fromarray(f.astype(np.uint8)).resize((G * S, G * S), Image.NEAREST).quantize(palette=pal, dither=Image.Dither.NONE) for f, _ in frames]
durs = [ms for _, ms in frames]
path = os.path.join(OUT, "year_1993_dark_animated.gif")
imgs[0].save(path, save_all=True, append_images=imgs[1:], duration=durs, loop=0, optimize=True, disposal=1)
print(len(imgs), "frames,", sum(durs) / 1000, "s,", os.path.getsize(path) // 1024, "KB")
sheet = Image.new("RGB", (8 * 130, ((len(frames) + 15) // 16) * 130 + 10), (20, 20, 20))
for i, (f, _) in enumerate(frames[::2]):
    sheet.paste(Image.fromarray(f.astype(np.uint8)), ((i % 8) * 130, (i // 8) * 130))
sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST).save(os.path.join(OUT, "year_1993_dark_frames.png"))
