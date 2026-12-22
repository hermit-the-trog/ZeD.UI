"""Sends only the page text of the Unstable item, Lua Console 93 or an add-on (quickloot, dishes, multislot, loadouts) with SteamCMD: no files, no cover, no title, no
change note (Dec 8 2026: Hermit's page review; the stable page has its own send_page_stable.py). Visibility is stated
as every vdf must (a vdf without it flips the item's visibility): every item is Public, Unstable too (Hermit, Dec 17 2026).
    py send_page.py unstable 1.0.24        plan only (the version fills the Unstable page's UNSTABLE_VERSION)
    py send_page.py lc93                   plan only
    add --go to send (the game and the Steam app closed: SteamCMD signs Steam out on this PC)
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

ZED_ID = "3848838351"   # ZeD-GUI, the stable item the Unstable and add-on pages link to
ZOMBOID = os.path.join(os.path.expanduser("~"), "Zomboid")
ADDONS = {   # the add-on pages (Public), each read from its own repo's workshop/description.bbcode
    "quickloot": (os.path.join(ZOMBOID, "mods", "ZeD-QuickLoot"), "3852772195"),
    "dishes": (os.path.join(ZOMBOID, "Dishes"), "3841270009"),
    "multislot": (os.path.join(ZOMBOID, "ZeD-MultiSlot"), "3841153250"),
    "loadouts": (os.path.join(ZOMBOID, "mods", "ZeD-Loadouts"), "3848812318"),
}
args = [a for a in sys.argv[1:] if a != "--go"]
which = args[0] if args else ""
if which == "unstable":
    version = args[1] if len(args) > 1 else ""
    if not re.match(r"^[0-9]+(\.[0-9]+)+$", version):
        raise SystemExit("STOP: give the Unstable version as numbers and dots, e.g. 1.0.24 (got %r)" % version)
    item, vis = "3824968485", "0"   # 0 = Public (Hermit, Dec 17 2026; from Dec 4 to then it was Unlisted, 3)
    page = R.fill(R.read(os.path.join(R.WSD, "unstable_1.0.bbcode")), ZED_ID, None).replace("UNSTABLE_VERSION", version)
elif which == "lc93":
    item, vis = "3839217454", "0"
    page = R.read(os.path.join(R.REPO, "products", "LuaConsole93", "workshop_description.bbcode"))
elif which in ADDONS:
    folder, item = ADDONS[which]
    vis = "0"   # the add-ons are Public
    page = R.fill(R.read(os.path.join(folder, "workshop", "description.bbcode")), ZED_ID, "3848812318")
    page = page.replace("QUICKLOOT_ID", "3852772195")
else:
    raise SystemExit("STOP: say which page: unstable <version>, lc93, " + ", ".join(ADDONS))
page = page.strip("\r\n").replace("\r\n", "\n")
left = R.placeholders(page) + [p for p in ("ZEDGUI_LINK", "UNSTABLE_VERSION", "ZEDGUI_ID", "QUICKLOOT_ID") if p in page]
if left:
    raise SystemExit("STOP: the page still holds %s" % ", ".join(sorted(set(left))))
if R.nbytes(page) > R.LIMIT:
    raise SystemExit("STOP: the page is %d bytes (limit %d)" % (R.nbytes(page), R.LIMIT))
if chr(34) in page:
    raise SystemExit("STOP: the page holds a straight double quote, where SteamCMD would cut it")
f = R.vdf(which + "_page", [("appid", "108600"), ("publishedfileid", item), ("visibility", vis), ("description", page)])
print("%s page only: item %s, visibility %s, %d bytes" % (which, item, vis, R.nbytes(page)))
R.run_steamcmd([f], "--go" in sys.argv[1:])
