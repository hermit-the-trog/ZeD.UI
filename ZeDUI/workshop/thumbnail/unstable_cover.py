"""The Unstable channel's animated cover (Nov 30 2026; the director: "the 1.0 cover, but we need to put the beta strip
at the bottom, or unstable"). Every frame of the 1.0 animation (year_1993_dark_animated.gif) gets the beta's caution
tape back along the bottom (src_1993_dark.py's tape_draw: yellow, black stripes that crawl a step a frame, the word in
a yellow box), reading UNSTABLE. Drawn on the cover's 128-pixel grid, 4 screen pixels a grid pixel.
    py unstable_cover.py          writes year_1993_dark_unstable_animated.gif and its still beside this file
"""
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "year_1993_dark_animated.gif")
OUT = os.path.join(HERE, "year_1993_dark_unstable_animated.gif")
K = 4                                             # screen pixels per grid pixel (512 / 128)
TY0, TY1 = 116, 127                               # the tape's rows on the grid (src_1993_dark.py)
TAPE, INKT, HI = (246, 206, 38), (20, 20, 20), (255, 232, 120)
WORD = "UNSTABLE"
F57 = {                                           # 5 x 7 capitals, the cover's tape lettering
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "E": ["11111", "10000", "11110", "10000", "10000", "10000", "11111"],
}


def px(d, x, y, c):
    d.rectangle((x * K, y * K, x * K + K - 1, y * K + K - 1), fill=c)


def rect(d, x0, y0, x1, y1, c):
    d.rectangle((x0 * K, y0 * K, x1 * K + K - 1, y1 * K + K - 1), fill=c)


def word_w(text):
    return sum(len(F57[ch][0]) + 1 for ch in text) - 1


def text(d, s, x, y):
    for ch in s:
        g = F57[ch]
        for r, row in enumerate(g):
            for c, bit in enumerate(row):
                if bit == "1":
                    px(d, x + c, y + r, INKT)
        x += len(g[0]) + 1


def tape(frame, off):
    d = ImageDraw.Draw(frame)
    rect(d, 0, TY0, 127, TY1, TAPE)
    for y in range(TY0 + 1, TY1):
        for x in range(128):
            if ((x + y + off) // 4) % 2 == 0:
                px(d, x, y, INKT)
    rect(d, 0, TY0, 127, TY0, INKT)
    rect(d, 0, TY1, 127, TY1, INKT)
    rect(d, 0, TY0 + 1, 127, TY0 + 1, HI)
    w = word_w(WORD)
    for cx in (32, 96):
        x0 = cx - w // 2 - 3
        rect(d, x0, TY0 + 2, x0 + w + 5, TY1 - 1, TAPE)
        text(d, WORD, x0 + 3, TY0 + 3)


def main():
    src = Image.open(SRC)
    frames, durations = [], []
    for i in range(src.n_frames):
        src.seek(i)
        f = src.convert("RGB")
        tape(f, i)                                # (the stripes crawl a grid pixel a frame, as the beta's did)
        frames.append(f)
        durations.append(src.info.get("duration", 110))
    pal = [f.quantize(colors=64, method=Image.MEDIANCUT, dither=Image.NONE) for f in frames]
    pal[0].save(OUT, save_all=True, append_images=pal[1:], duration=durations, loop=0, optimize=True, disposal=1)
    frames[0].save(os.path.join(HERE, "year_1993_dark_unstable_512.png"))
    print(OUT, len(frames), "frames", os.path.getsize(OUT) // 1024, "KB")


if __name__ == "__main__":
    main()
