"""One sheet of a whole-collection run's pictures, to look through them at once.
  py -3 sheet.py 02_zed     -> ~/Zomboid/qa_whole/02_zed/sheet_1.jpg, sheet_2.jpg ..."""
import glob
import os
import sys
from PIL import Image, ImageDraw
d = os.path.join(os.path.expanduser("~"), "Zomboid", "qa_whole", sys.argv[1])
ps = sorted(glob.glob(os.path.join(d, "*.png")), key=os.path.getmtime)
W, H, N = 960, 540, 9
for s in range(0, len(ps), N):
    im = Image.new("RGB", (W * 3, (H + 22) * 3), "black")
    dr = ImageDraw.Draw(im)
    for i, p in enumerate(ps[s:s + N]):
        x, y = i % 3 * W, i // 3 * (H + 22)
        a = Image.open(p).convert("RGB")
        im.paste(a.resize((W, H)), (x, y + 22))
        dr.text((x + 6, y + 5), os.path.basename(p), fill="white")
    o = os.path.join(d, "sheet_%d.jpg" % (s // N + 1))
    im.save(o, quality=85)
    print(o)
