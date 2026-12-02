"""Changes the Steam titles of the two ZeD-GUI items only: no files, page, cover or change note (Dec 1 2026, the
director's titles, numbers and dots only):
    3848838351  ZeD-GUI [STABLE] [v1.0]
    3824968485  ZeD-GUI [UNSTABLE] [v<unstable version>]
    py retitle.py 1.0.13          plan only
    py retitle.py 1.0.13 --go     send (the game and the Steam app closed: SteamCMD signs Steam out)
Visibility 0 (Public) is stated, as every vdf must (a vdf without it flips the item's visibility).
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

ZED_ID = "3848838351"
version = sys.argv[1] if len(sys.argv) > 1 else ""
if not re.match(r"^[0-9]+(\.[0-9]+)+$", version):
    raise SystemExit("STOP: give the Unstable version as numbers and dots, e.g. 1.0.13 (got %r)" % version)
go = "--go" in sys.argv[2:]
stable = "ZeD-GUI [STABLE] [v1.0]"
unstable = "ZeD-GUI [UNSTABLE] [v%s]" % version
a = R.vdf("retitle_stable", [("appid", "108600"), ("publishedfileid", ZED_ID), ("visibility", "0"), ("title", stable)])
b = R.vdf("retitle_unstable", [("appid", "108600"), ("publishedfileid", R.BETA_ID), ("visibility", "0"),
                               ("title", unstable)])
print("%s -> %s\n%s -> %s" % (ZED_ID, stable, R.BETA_ID, unstable))
R.run_steamcmd([a, b], go)
