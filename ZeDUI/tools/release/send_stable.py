"""Sends a staged build to the stable item (ZeD-GUI, 3848838351) with SteamCMD, from the checkout on main:

    pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -ItemFolder ZeD-GUI -Version 1.1.8
    py ZeDUI/tools/release/send_stable.py changenote_1.1.8.txt 1.1.8          the plan, nothing sent
    py ZeDUI/tools/release/send_stable.py changenote_1.1.8.txt 1.1.8 --go     send (on Hermit's go; the game and the Steam app closed)

Its page stays as it is on Steam, only the Version row says the new version. --send-page sends the saved page
(description_1.0_v4.bbcode) instead, and stops when words on the live page would be lost; --page-reviewed says they are
meant to go; --keep-page sends no page at all. The title is Hermit's (retitle_stable.py). What stops a send, and what
comes after it: release_1_0.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

if __name__ == "__main__":
    R.send_build("stable", sys.argv[1:])
