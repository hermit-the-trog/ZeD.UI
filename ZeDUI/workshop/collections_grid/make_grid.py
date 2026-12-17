"""The 'Works with these collections' picture (Hermit, Dec 17 2026: for when 1.2 is stable). Mockup: each tile's
picture is a stand-in until the collections' own pictures are in pics/<id>.jpg (then they are used)."""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
F = os.path.join(REPO, "ZeDUI", "workshop", "gallery", "fonts")
CJK = "C:/Windows/Fonts/msyh.ttc"
W, H = 1920, 1080
BASE, S1, S2, BORDER, TEXT, SEC, ACC = (26, 26, 30), (34, 34, 38), (42, 42, 46), (70, 70, 76), (212, 212, 216), (150, 150, 156), (212, 146, 42)
def font(name, size): return ImageFont.truetype(os.path.join(F, name), size)
def cjk(size): return ImageFont.truetype(CJK, size)
ROWS = []
for n in range(1, 11):
    d = json.load(open(os.path.join(REPO, "ZeDUI", "qa", "whole", "whole_%02d.json" % n), encoding="utf-8"))
    ROWS.append((d["id"], d["title"], d["members"]))
im = Image.new("RGB", (W, H), BASE)
g = ImageDraw.Draw(im)
g.text((80, 60), "Works with these collections", font=font("FiraSans-SemiBold.ttf", 64), fill=TEXT)
g.text((82, 145), "The ten biggest Build 42 collections, each run whole in the game with ZeD-GUI: every tab, card and menu opened.", font=font("FiraMono-Regular.ttf", 26), fill=SEC)
cols, gap, x0, y0 = 5, 28, 80, 250
tw = (W - 2 * x0 - (cols - 1) * gap) // cols
ph = tw * 9 // 16
th = ph + 150
def wrap(text, f, width, lines=2):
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
for i, (cid, title, mods) in enumerate(ROWS):
    x, y = x0 + (i % cols) * (tw + gap), y0 + (i // cols) * (th + gap)
    g.rectangle([x, y, x + tw, y + th], fill=S1, outline=BORDER)
    pic = os.path.join(HERE, "pics", "%s.jpg" % cid)
    if os.path.isfile(pic):
        p = Image.open(pic).convert("RGB")
        k = max(tw / p.width, ph / p.height)
        p = p.resize((int(p.width * k) + 1, int(p.height * k) + 1))
        l, t = (p.width - tw) // 2, (p.height - ph) // 2
        im.paste(p.crop((l, t, l + tw, t + ph)), (x, y))
    else:
        g.rectangle([x + 1, y + 1, x + tw - 1, y + ph], fill=S2)
        f = font("FiraMono-Regular.ttf", 20)
        s = "the collection's picture"
        g.text((x + (tw - g.textlength(s, font=f)) / 2, y + ph / 2 - 12), s, font=f, fill=SEC)
    f = cjk(24)
    for k, line in enumerate(wrap(title, f, tw - 28)):
        g.text((x + 14, y + ph + 14 + k * 32), line, font=f, fill=TEXT)
    g.text((x + 14, y + th - 44), "%d mods" % mods, font=font("FiraMono-Regular.ttf", 22), fill=ACC)
out = os.path.join(HERE, sys.argv[1] if len(sys.argv) > 1 else "works_with_collections.png")
im.save(out)
print(out)
