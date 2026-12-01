"""Sends a staged build to the Unstable item (ZeD-GUI [UNSTABLE], 3824968485) with SteamCMD (Nov 30 2026: the
42.23 build, 1.0.1 Unstable 1). Files from Zomboid/Workshop/ZeD-GUI-Unstable/Contents (stage_workshop.ps1
-ItemFolder ZeD-GUI-Unstable), the UNSTABLE animated cover, the Unstable page (unstable_1.0.bbcode, its 1.0 link
filled), the change note named on the line, and visibility Public stated (a vdf without it flips visibility).
    py send_unstable.py changenote_unstable_1.0.1-u1.txt          plan only
    py send_unstable.py changenote_unstable_1.0.1-u1.txt --go     send (the game and the Steam app closed)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

ZED_ID = "3848838351"   # ZeD-GUI 1.0, the stable item the page links to
note_name = sys.argv[1]
go = "--go" in sys.argv[2:]
content = os.path.join(os.path.expanduser("~"), "Zomboid", "Workshop", "ZeD-GUI-Unstable", "Contents")
if not os.path.isdir(os.path.join(content, "mods", "ZeD-UI", "42")):
    raise SystemExit("STOP: nothing staged at %s (stage_workshop.ps1 -ItemFolder ZeD-GUI-Unstable)" % content)
cover = os.path.join(R.WSD, "thumbnail", "year_1993_dark_unstable_animated.gif")
page = R.fill(R.read(os.path.join(R.WSD, "unstable_1.0.bbcode")), ZED_ID, None)
note = R.read(os.path.join(R.WSD, note_name))
if "ZEDGUI_LINK" in page:
    raise SystemExit("STOP: the page still holds a placeholder")
f = R.vdf("unstable_build", [("appid", "108600"), ("publishedfileid", R.BETA_ID),
                             ("contentfolder", R.fwd(content)), ("previewfile", R.fwd(cover)),
                             ("visibility", "0"), ("title", "ZeD-GUI [UNSTABLE]"),
                             ("description", page), ("changenote", note)])
print("Unstable %s: files from %s, cover %s, page %d characters, change note %s (%d characters)"
      % (R.BETA_ID, content, os.path.basename(cover), len(page), note_name, len(note)))
R.run_steamcmd([f], go)
