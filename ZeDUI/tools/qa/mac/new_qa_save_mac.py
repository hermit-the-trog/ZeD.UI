# ZeDUI/tools/qa/mac/new_qa_save_mac.py  (Dec 7 2026, QA on the Mac laptop)
# Builds Saves/Sandbox/ZeD-QA in a staged folder (stage_mac.sh) with zedqa_new_qa_save.lua: at the main menu, then once
# in game after "click to start" (printed as CLICK), then quits through the bridge (to the menu saves the world).
#   python3 -I new_qa_save_mac.py --zdir ~/ZomboidStaged_base
import argparse
import os
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from zedqa_run_mac import APP, QA, Run, note, write, game_running  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("--zdir", required=True)
a = ap.parse_args()
r = Run(os.path.expanduser(a.zdir))
if game_running():
    sys.exit("the game is already running")
script = (QA / "zedqa_new_qa_save.lua").read_text(encoding="utf-8")
write(r.lua / "zedqa.autoload", "0")
write(r.lua / "zedqa.lock", "busy")
try:
    subprocess.run(["open", "-n", str(APP), "--args", "-debug", "-nosteam", f"-cachedir={r.z}"], check=True)
    note("started the game at the main menu")
    time.sleep(10)
    if not r.wait_for(r"\[ZeD\.QA\] bridge armed \(main menu", 600):
        sys.exit("the bridge never armed at the main menu")
    time.sleep(5)
    write(r.lua / "zedqa.lua", script)
    frm = len(r.log())
    r.bump()
    note("ran the new-save script at the main menu")
    if not r.wait_for(r"game loading took", 600, since=frm):
        sys.exit("the new world never finished loading")
    time.sleep(4)
    write(r.lua / "zedqa_needclick.txt", "1")
    note("CLICK: the world is loaded; click the game's window to pass 'click to start'")
    if not r.wait_for(r"\[ZeD\.QA\] bridge armed \(in game", 600, since=frm):
        sys.exit("the bridge never armed in game")
    time.sleep(5)
    frm = len(r.log())
    write(r.lua / "zedqa.lua", script)
    r.bump()
    if not r.wait_for(r"ZEDQA ns moved", 120, since=frm):
        note("no 'moved' line")
    for ln in r.log()[frm:].splitlines():
        if "ZEDQA ns" in ln:
            note(ln.strip())
finally:
    note("quit: " + r.quit())
    write(r.lua / "zedqa.lock", "free")
    print("save:", (r.z / "Saves/Sandbox/ZeD-QA").exists(), flush=True)
