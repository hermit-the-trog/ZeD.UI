"""Build the stitching mockup as one file: stitching_src.html with ZeD-GUI's own body figure pictures inlined.

Run from anywhere:  python build_mockup.py
Writes ZeDUI/mockups/zed_cu_stitching_v1.html (the page to open or send).
Only ZeD-GUI's own art goes in; nothing of Casualties Undead's.
"""
import base64
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
BODY = REPO / "42" / "media" / "textures" / "ZeD" / "body"
OUT = REPO / "ZeDUI" / "mockups" / "zed_cu_stitching_v1.html"

PICTURES = {
    "bgDark": BODY / "fig-bg-m-dark.png",
    "bgLight": BODY / "fig-bg-m-light.png",
    "skeleton": BODY / "m-skeleton.png",
    "skin1": BODY / "wounds" / "m-wrist-r-skin1.png",
    "skin1b": BODY / "wounds" / "m-wrist-r-skin1b.png",
    "markDeep": BODY / "wounds" / "mark-deep.png",
    "markStitch": BODY / "wounds" / "mark-stitch.png",
    "markBleed": BODY / "wounds" / "mark-bleed.png",
}


def main():
    images = {k: "data:image/png;base64," + base64.b64encode(p.read_bytes()).decode("ascii") for k, p in PICTURES.items()}
    src = (HERE / "stitching_src.html").read_text(encoding="utf-8")
    marker = "/*@IMAGES@*/{}"
    if marker not in src:
        raise SystemExit("marker missing in stitching_src.html")
    OUT.write_text(src.replace(marker, json.dumps(images)), encoding="utf-8", newline="\n")
    print(f"wrote {OUT} ({OUT.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
