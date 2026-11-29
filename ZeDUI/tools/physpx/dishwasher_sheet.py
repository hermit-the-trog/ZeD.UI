"""Review: the three dishwasher faces (d_dishwasher.py) in their states at one or more card widths, 2x.
usage: python dishwasher_sheet.py out.png [width ...]   (default 392, the director's 1.75)"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

from physlib import build
import preview as PV
import d_dishwasher as DW


def font(size, bold=False):
    for path in ("/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else ""),
                 os.path.join(os.environ.get("WINDIR", "C:/Windows"), "Fonts", "arialbd.ttf" if bold else "arial.ttf")):
        if os.path.exists(path): return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def render(fn, variants, W, states):
    p, base, sprites = build(fn, variants, W=W)
    return p, [PV.render_state(base, p.parts, sprites, st).convert("RGBA") for st in states]


ROWS = [("ValuTech dishwasher (brown, the value model)", "valutech",
         [("no power", DW.state("valutech", powered=False)),
          ("powered, no water: FILL", DW.state("valutech", water=0)),
          ("running FULL: WASH", DW.state("valutech", running=True, water=4, items=True, phase="phWash", cycle=0.2)),
          ("running WASH only: RINSE", DW.state("valutech", running=True, water=2, items=True, mode="wash", phase="phRinse", cycle=0.7))]),
        ("Premium Technologies dishwasher (metal, the premium model)", "premium",
         [("no power", DW.state("premium", powered=False)),
          ("powered, no water: FILL (shows 1:10)", DW.state("premium", water=0)),
          ("running FULL: WASH, 56 min left", DW.state("premium", running=True, water=4, items=True, phase="phWash", cycle=0.2, left=56)),
          ("running DRY only: DRY, 4 min left", DW.state("premium", running=True, water=5, items=True, mode="dry", phase="phDry", cycle=0.8, left=4))]),
        ("Wash-O-Matic industrial dishwasher", "industrial",
         [("no power, empty", DW.state("industrial", powered=False)),
          ("powered, dishes in, hood up", DW.state("industrial", water=4, items=True)),
          ("running FULL: RINSE, hood down", DW.state("industrial", running=True, water=3, items=True, phase="phRinse", cycle=0.5)),
          ("powered, no water: FILL", DW.state("industrial", water=0, items=True))])]


def main(out, k=2, widths=(392,)):
    f = font(14); fb = font(18, True)
    blocks = []
    for title, kind, sts in ROWS:
        for W in widths:
            p, ims = render(DW.WIDE[kind], DW.VARIANTS[kind], W, [s for _, s in sts])
            if p.warnings: print(title, W, "\n  " + "\n  ".join(p.warnings))
            blocks.append((f"{title} - card {W}, face {p.W} x {p.H}", ims, [t for t, _ in sts]))
    up = lambda im: im.resize((im.width * k, im.height * k), Image.NEAREST)
    Wt = max(sum(up(i).width + 24 for i in ims) for _, ims, _ in blocks) + 40
    Ht = sum(up(ims[0]).height + 80 for _, ims, _ in blocks) + 20
    S = Image.new("RGBA", (Wt, Ht), (30, 31, 34, 255)); d = ImageDraw.Draw(S)
    y = 16
    for title, ims, labels in blocks:
        d.text((20, y), title, font=fb, fill=(230, 230, 224)); y += 28
        x = 20
        for im, t in zip(ims, labels):
            S.alpha_composite(up(im), (x, y)); d.text((x, y + up(im).height + 4), t, font=f, fill=(160, 160, 155))
            x += up(im).width + 24
        y += up(ims[0]).height + 52
    S.save(out); print("wrote", out, S.size)


if __name__ == "__main__":
    ws = tuple(int(a) for a in sys.argv[2:]) or (392,)
    main(sys.argv[1], widths=ws)
