"""Sends a staged build to the Unstable item (ZeD-GUI [UNSTABLE], 3824968485) with SteamCMD, from the checkout on the
branch it ships from (release_1_0.py, ITEM; bridges-12 while that is 1.2's):

    pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -ItemFolder ZeD-GUI-Unstable -Version 1.2.4
    py ZeDUI/tools/release/send_unstable.py changenote_unstable_1.2.4.txt 1.2.4          the plan, nothing sent
    py ZeDUI/tools/release/send_unstable.py changenote_unstable_1.2.4.txt 1.2.4 --go     send (the game and the Steam app closed)

The title reads ZeD-GUI [UNSTABLE] [v<version>]. Its page stays as it is on Steam, only the Version row says the new
version; --send-page sends the saved one (unstable_1.0.bbcode), as in send_stable.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

if __name__ == "__main__":
    R.send_build("unstable", sys.argv[1:])
