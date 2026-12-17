"""Changes the stable item's Steam title only (Hermit, Dec 17 2026: "ZeD-GUI - UI Overhaul"): no files, page, cover or
change note. Visibility 0 (Public) is stated, as every vdf must. retitle.py is the Dec 1 two-item version: it would set
the Unstable item public, so it is not used.
    py retitle_stable.py          plan only
    py retitle_stable.py --go     send (the game and the Steam app closed: SteamCMD signs Steam out)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

TITLE = "ZeD-GUI - UI Overhaul"
f = R.vdf("retitle_stable", [("appid", "108600"), ("publishedfileid", "3848838351"), ("visibility", "0"), ("title", TITLE)])
print("stable title: %s" % TITLE)
R.run_steamcmd([f], "--go" in sys.argv[1:])
