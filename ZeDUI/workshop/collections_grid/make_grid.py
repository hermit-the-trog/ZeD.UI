"""Works with these collections (Hermit, Dec 17 2026: for when 1.2 is stable; each collection's own picture, and the
page links straight to the collection).

  py -3 -X utf8 make_grid.py        (from this folder)

Makes:
  works_with_collections.png   the gallery picture: the ten collections, their pictures, names and mod counts
  page/coll_NN.png             the page's tiles, five to a row in the description's 647 px; each goes in a [url] to its
                               collection (page_row.bbcode, made here too)

The pictures are the collections' own preview pictures (pics/<id>.raw, from Steam's GetPublishedFileDetails:
details.json), the names their current titles. Mod counts are what ran whole (ZeDUI/qa/whole/whole_NN.json)."""
import json, os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
F = os.path.join(REPO, "ZeDUI", "workshop", "gallery", "fonts")
CJK = "C:/Windows/Fonts/msyh.ttc"
BASE, S1, BORDER, TEXT, SEC, ACC = (26, 26, 30), (34, 34, 38), (70, 70, 76), (212, 212, 216), (150, 150, 156), (212, 146, 42)


def font(name, size): return ImageFont.truetype(os.path.join(F, name), size)
def cjk(size): return ImageFont.truetype(CJK, size)


titles = {x["publishedfileid"]: x["title"] for x in
          json.load(open(os.path.join(HERE, "details.json"), encoding="utf-8"))["response"]["publishedfiledetails"]}
ROWS = []
for n in range(1, 11):
    d = json.load(open(os.path.join(REPO, "ZeDUI", "qa", "whole", "whole_%02d.json" % n), encoding="utf-8"))
    cid = str(d["id"])
    ROWS.append((cid, titles.get(cid, d["title"]), d["members"]))


def pic(cid, side):
    p = Image.open(os.path.join(HERE, "pics", cid + ".raw")).convert("RGB")
    s = min(p.size)
    l, t = (p.width - s) // 2, (p.height - s) // 2
    return p.crop((l, t, l + s, t + s)).resize((side, side), Image.LANCZOS)


def wrap(g, text, f, width, lines=2):
    import re
    toks = re.findall(r"[A-Za-z0-9'+._\-/()|&:]+\s*|\s+|.", text)   # (words whole, CJK a character each)
    out, cur = [], ""
    for t in toks:
        if cur and g.textlength((cur + t).rstrip(), font=f) > width:
            out.append(cur.rstrip()); cur = t.lstrip()
            if len(out) == lines: break
        else: cur += t
    if len(out) < lines and cur.strip(): out.append(cur.rstrip())
    if len(out) == lines and "".join(out).replace(" ", "") != text.replace(" ", ""):
        while g.textlength(out[-1] + "...", font=f) > width: out[-1] = out[-1][:-1]
        out[-1] = out[-1].rstrip() + "..."
    return out


# the gallery picture
W, H = 1920, 1080
im = Image.new("RGB", (W, H), BASE)
g = ImageDraw.Draw(im)
side, gap, cols = 300, 28, 5
x0 = (W - (cols * side + (cols - 1) * gap)) // 2
g.text((x0, 48), "Works with these collections", font=font("FiraSans-SemiBold.ttf", 60), fill=TEXT)
g.text((x0 + 2, 128), "The ten biggest Build 42 collections, each run whole in the game with ZeD-GUI, every mod on.",
       font=font("FiraMono-Regular.ttf", 24), fill=SEC)
y0, th = 196, side + 112
for i, (cid, title, mods) in enumerate(ROWS):
    x, y = x0 + (i % cols) * (side + gap), y0 + (i // cols) * (th + 24)
    g.rectangle([x - 1, y - 1, x + side, y + th], fill=S1, outline=BORDER)
    im.paste(pic(cid, side), (x, y))
    f = cjk(21)
    for k, line in enumerate(wrap(g, title, f, side - 24)):
        g.text((x + 12, y + side + 8 + k * 28), line, font=f, fill=TEXT)
    g.text((x + 12, y + th - 36), "%d mods" % mods, font=font("FiraMono-Regular.ttf", 21), fill=ACC)
im.save(os.path.join(HERE, "works_with_collections.png"))

# the page's tiles: 5 to a row; 129 px each with 6 clear px at the right (the last of a row 123), no spaces between tags
os.makedirs(os.path.join(HERE, "page"), exist_ok=True)
T, CLEAR = 123, 6
links = []
for i, (cid, title, mods) in enumerate(ROWS):
    last = (i % 5) == 4
    t = Image.new("RGBA", (T + (0 if last else CLEAR), T + 22), (0, 0, 0, 0))
    t.paste(pic(cid, T), (0, 0))
    d = ImageDraw.Draw(t)
    s = "%d mods" % mods
    f = font("FiraMono-Regular.ttf", 13)
    d.text(((T - d.textlength(s, font=f)) / 2, T + 4), s, font=f, fill=(200, 200, 204, 255))
    name = "coll_%02d.png" % (i + 1)
    t.save(os.path.join(HERE, "page", name))
    links.append("[url=https://steamcommunity.com/sharedfiles/filedetails/?id=%s][img]https://raw.githubusercontent.com/"
                 "hermit-the-trog/ZeD.UI/main/img/%s[/img][/url]" % (cid, name))
row = "".join(links[:5]) + "\n" + "".join(links[5:]) + "\n"
open(os.path.join(HERE, "page_row.bbcode"), "w", encoding="utf-8", newline="\n").write(row)

# a look at the row as the page lays it out (647 px), on Steam's description color
pv = Image.new("RGB", (655, 2 * (T + 22) + 24), (27, 40, 56))
for i in range(10):
    tile = Image.open(os.path.join(HERE, "page", "coll_%02d.png" % (i + 1)))
    pv.paste(tile, ((i % 5) * (T + CLEAR), 8 + (i // 5) * (T + 22 + 8)), tile)
pv.save(os.path.join(HERE, "page_row_preview.png"))
print("row:", len(row.encode()), "bytes")
