"""Sends a staged build to the stable item (ZeD-GUI [STABLE], 3848838351) with SteamCMD (Dec 3 2026: the first stable
update after 1.0, carrying the 42.23 work and the mod support from Unstable 1.0.1 to 1.0.16, after QA's overnight
stress run on frozen code). Modeled on send_unstable.py.

Files from Zomboid/Workshop/ZeD-GUI/Contents (stage_workshop.ps1 -ItemFolder ZeD-GUI -Version <version>), the stable
animated cover, the stable page (description_1.0_v4.bbcode, its id filled) with Hermit's support block brought up to
date, the change note named on the line, and visibility Public stated (a vdf without it flips visibility).
    py send_stable.py changenote_1.0.17.txt 1.0.17          plan only
    py send_stable.py changenote_1.0.17.txt 1.0.17 --go     send (the game and the Steam app closed; the director's go)

The support block (Hermit, Dec 2 2026: "42.23 is the one that will change when stable updates"): the build that runs
on 42.23 turns its "Build 42.23 RC" row to Yes, and Version names the build. After a good send, put the same two
changes into description_1.0_v4.bbcode and release_1_0/zed_page.bbcode so the saved page matches the live one.
The version is numbers and dots only (the director, Dec 1 2026). The title is not sent: Hermit sets it on Steam (Dec 4 2026).
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402

ZED_ID = "3848838351"   # ZeD-GUI 1.0, the stable item
note_name = sys.argv[1] if len(sys.argv) > 1 else ""
version = sys.argv[2] if len(sys.argv) > 2 else ""
if not re.match(r"^[0-9]+(\.[0-9]+)+$", version):
    raise SystemExit("STOP: give the version as numbers and dots, e.g. 1.0.17 (got %r)" % version)
TITLE = "ZeD-GUI stable %s (title kept as Hermit set it on Steam)" % version
go = "--go" in sys.argv[3:]
content = os.path.join(R.WS, "ZeD-GUI", "Contents")
if not os.path.isdir(os.path.join(content, "mods", "ZeD-UI", "42")):
    raise SystemExit("STOP: nothing staged at %s (stage_workshop.ps1 -ItemFolder ZeD-GUI -Version %s)" % (content, version))
info = os.path.join(content, "mods", "ZeD-UI", "42", "mod.info")
staged = re.search(r"^modversion=(.*)$", open(info, encoding="utf8").read(), re.M)
if not staged or staged.group(1).strip() != version:
    raise SystemExit("STOP: the staged mod.info says %r, not %s (stage again with -Version %s)"
                     % (staged and staged.group(1).strip(), version, version))
if ("id=" + ZED_ID) not in open(info, encoding="utf8").read():
    raise SystemExit("STOP: the staged mod.info's url is not the stable item's page (%s)" % ZED_ID)
cover = R.ITEMS["zed"]["gif"]


def swap(text, pattern, new):
    found = len(re.findall(pattern, text))
    if found != 1:
        raise SystemExit("STOP: the stable page should hold %r once (found %d)" % (pattern, found))
    return re.sub(pattern, lambda m: new, text)


# (the saved page already says Yes and 1.0.17 after the Dec 3 2026 send; any later version is named here)
page = R.fill(R.read(R.ITEMS["zed"]["page"]), ZED_ID, None)
# (Dec 14 2026: the page reads "Build 42.23: Yes", the game's Stable; the RC row and its swap are gone)
page = swap(page, r"Version: \[b\][0-9.]+\[/b\]", "Version: [b]%s[/b]" % version)
left = R.placeholders(page)
if left:
    raise SystemExit("STOP: the page still holds %s" % ", ".join(left))
if R.nbytes(page) > R.LIMIT:
    raise SystemExit("STOP: the page is %d bytes (Steam's limit less the game's foot lines: %d)" % (R.nbytes(page), R.LIMIT))
note = R.read(os.path.join(R.WSD, note_name))
if not note.startswith(version + ":"):
    raise SystemExit("STOP: the change note should start with '%s:'" % version)
f = R.vdf("stable_build", [("appid", "108600"), ("publishedfileid", ZED_ID),
                           ("contentfolder", R.fwd(content)), ("previewfile", R.fwd(cover)),
                           ("visibility", "0"),   # no title row: the title is set apart (retitle_stable.py; Dec 17 2026, "ZeD-GUI - UI Overhaul")
                           ("description", page), ("changenote", note)])
print(TITLE + ": item %s, files from %s, cover %s, page %d characters, change note %s (%d characters)"
      % (ZED_ID, content, os.path.basename(cover), len(page), note_name, len(note)))
R.run_steamcmd([f], go)
