"""Changes the stable item's Steam title only (Hermit, Dec 17 2026: "ZeD-GUI - UI Overhaul"): no files, page, cover or
change note. (The Unstable title goes up with each build: send_unstable.py.)

    py ZeDUI/tools/release/retitle_stable.py          the plan, nothing sent
    py ZeDUI/tools/release/retitle_stable.py --go     send (the game and the Steam app closed)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

TITLE = "ZeD-GUI - UI Overhaul"

if __name__ == "__main__":
    f = R.vdf("stable_title", "stable", [("title", TITLE)])
    print("stable, its title only: %s" % TITLE)
    R.run_steamcmd(f, "--go" in sys.argv[1:])
