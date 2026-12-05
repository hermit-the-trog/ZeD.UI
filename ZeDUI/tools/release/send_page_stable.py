"""Sends only the stable item's page text (ZeD-GUI, 3848838351) with SteamCMD: no files, no cover, no title, no change
note (Dec 4 2026: Hermit's Testers wanted section at the foot of the page). The page is description_1.0_v3.bbcode with
its id filled, the same text send_stable.py sends. Visibility Public is stated, as every vdf must (a vdf without it
flips the item's visibility). The title is left as Hermit set it on Steam.
    py send_page_stable.py          plan only
    py send_page_stable.py --go     send (the game and the Steam app closed: SteamCMD signs Steam out on this PC)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

ZED_ID = "3848838351"   # ZeD-GUI, the stable item
page = R.fill(R.read(R.ITEMS["zed"]["page"]), ZED_ID, None)
left = R.placeholders(page)
if left:
    raise SystemExit("STOP: the page still holds %s" % ", ".join(left))
if R.nbytes(page) > R.LIMIT:
    raise SystemExit("STOP: the page is %d bytes (limit %d)" % (R.nbytes(page), R.LIMIT))
if chr(34) in page:
    raise SystemExit("STOP: the page holds a straight double quote, where SteamCMD would cut it")
f = R.vdf("stable_page", [("appid", "108600"), ("publishedfileid", ZED_ID), ("visibility", "0"), ("description", page)])
print("Stable page only: item %s, %d characters" % (ZED_ID, len(page)))
R.run_steamcmd([f], "--go" in sys.argv[1:])
