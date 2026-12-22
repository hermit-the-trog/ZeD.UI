"""Sends a staged build to the Unstable item (ZeD-GUI [UNSTABLE], 3824968485) with SteamCMD (Nov 30 2026: the
42.23 build, 1.0.1 Unstable 1). Files from Zomboid/Workshop/ZeD-GUI-Unstable/Contents (stage_workshop.ps1
-ItemFolder ZeD-GUI-Unstable), the UNSTABLE animated cover, the Unstable page (unstable_1.0.bbcode, its 1.0 link
filled), the change note named on the line, and visibility Public stated (a vdf without it flips visibility; Hermit made Unstable public again, Dec 17 2026).
    py send_unstable.py changenote_unstable_1.0.14.txt 1.0.14          plan only
    py send_unstable.py changenote_unstable_1.0.14.txt 1.0.14 --go     send (the game and the Steam app closed)
The version is numbers and dots only (the director, Dec 1 2026); the title reads ZeD-GUI [UNSTABLE] [v<version>].
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

ZED_ID = "3848838351"   # ZeD-GUI 1.0, the stable item the page links to
note_name = sys.argv[1]
version = sys.argv[2] if len(sys.argv) > 2 else ""
if not re.match(r"^[0-9]+(\.[0-9]+)+$", version):
    raise SystemExit("STOP: give the version as numbers and dots, e.g. 1.0.14 (got %r)" % version)
TITLE = "ZeD-GUI [UNSTABLE] [v%s]" % version
go = "--go" in sys.argv[3:]
content = os.path.join(os.path.expanduser("~"), "Zomboid", "Workshop", "ZeD-GUI-Unstable", "Contents")
if not os.path.isdir(os.path.join(content, "mods", "ZeD-UI", "42")):
    raise SystemExit("STOP: nothing staged at %s (stage_workshop.ps1 -ItemFolder ZeD-GUI-Unstable)" % content)
cover = os.path.join(R.WSD, "thumbnail", "year_1993_dark_unstable_animated.gif")
page = R.fill(R.read(os.path.join(R.WSD, "unstable_1.0.bbcode")), ZED_ID, None)
page = page.replace("UNSTABLE_VERSION", version)   # (the support block's Version: the build's, Hermit's block, Dec 2 2026)
note = R.read(os.path.join(R.WSD, note_name))
if "ZEDGUI_LINK" in page or "UNSTABLE_VERSION" in page:
    raise SystemExit("STOP: the page still holds a placeholder")
# --keep-page: the page as it is on Steam (Hermit edits it there himself, Dec 17 2026: "Leave it")
keep = "--keep-page" in sys.argv[3:]
rows = [("appid", "108600"), ("publishedfileid", R.BETA_ID),
        ("contentfolder", R.fwd(content)), ("previewfile", R.fwd(cover)),
        ("visibility", "0"), ("title", TITLE)]   # 0 = Public (Hermit, Dec 17 2026; Dec 4 he had made it Unlisted, 3)
if not keep:
    rows.append(("description", page))
rows.append(("changenote", note))
f = R.vdf("unstable_build", rows)
if keep:
    print("the page on Steam is left as it is")
print(TITLE + ": item %s, files from %s, cover %s, page %d characters, change note %s (%d characters)"
      % (R.BETA_ID, content, os.path.basename(cover), len(page), note_name, len(note)))
R.run_steamcmd([f], go)
