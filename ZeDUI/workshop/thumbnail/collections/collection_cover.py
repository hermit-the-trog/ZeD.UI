"""Covers for ZeD-GUI's Workshop collections (Dec 4 2026), drawn like the add-ons' covers (addons/addon_cover.py): the
flag desktop, the menu bar, the ZED-GUI window, the ribbon in the collection's colour, a grey word under it, and the
gold lines on the charcoal. Only the grey word differs from an add-on's ("ADD-ON" there).

usage: python -I collection_cover.py <out-dir> <ribbon word> <grey word> <ribbon r,g,b> <line> [<line> ...]
Writes preview.png (512 x 512, nearest-neighbour)."""
import os
import sys
import importlib.util
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
sys.argv = sys.argv[:1]
spec = importlib.util.spec_from_file_location("ac", os.path.join(HERE, "..", "addons", "addon_cover.py"))
ac = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ac)

if __name__ == "__main__":
    out, word, grey, rib, lines = args[0], args[1], args[2], tuple(int(v) for v in args[3].split(",")), args[4:]
    real_bold = ac.ms.Art.bold

    def bold(self, t, *a, **k):   # the add-on cover's grey "ADD-ON" becomes this collection's word
        return real_bold(self, grey if t == "ADD-ON" else t, *a, **k)
    ac.ms.Art.bold = bold
    os.makedirs(out, exist_ok=True)
    ac.cover(word, rib, lines).resize((512, 512), Image.NEAREST).save(os.path.join(out, "preview.png"))
    print("wrote", out)
