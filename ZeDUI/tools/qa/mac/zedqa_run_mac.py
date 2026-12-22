# ZeDUI/tools/qa/mac/zedqa_run_mac.py  (Dec 7 2026, QA on the Mac laptop)
# A small macOS stand-in for zedqa_run.ps1: runs a manifest's scripts through the QA bridge in a SEPARATE game folder
# (-cachedir, the route of perf292_batch.ps1), so the real ~/Zomboid (options, ZeD settings, saves) is never touched.
# Same rules as the PC runner: the FPS readout and the window reset go in front of every script, a script ends at its
# "ZEDQA <tag> ... DONE" after the bridge's own "[ZeD.QA] run #" line, the game is quit through the bridge, never killed.
# What it cannot do: the "click to start" click. It prints "CLICK" (and writes <zdir>/Lua/zedqa_needclick.txt) and waits
# up to 10 minutes for the bridge to arm in game; a person or a computer-use session clicks the game's window.
# Run (Apple's python3, no packages):
#   python3 -I zedqa_run_mac.py --zdir ~/ZomboidStaged --manifest ../perf292_full.txt --report out.md [--keep-open]
import argparse
import os
import re
import subprocess
import sys
import time
from pathlib import Path

QA = Path(__file__).resolve().parent.parent
APP = Path.home() / "Library/Application Support/Steam/steamapps/common/ProjectZomboid/Project Zomboid.app"

# (copied from zedqa_run.ps1, Dec 7 2026: lines 171 and 181)
RESET = ('pcall(function() if ZeD_Window and ZeD_Window.resetLayout then ZeD_Window.resetLayout(); '
         'print("[ZeD.QA] windows reset (R)") end end); ')


def fps_prefix():
    src = (QA / "zedqa_run.ps1").read_text(encoding="utf-8", errors="replace")
    m = re.search(r"^\$FpsPrefix = '(.*)'\s*$", src, re.M)
    if not m:
        sys.exit("no $FpsPrefix in zedqa_run.ps1")
    s = m.group(1).replace("''", "'")
    # (Dec 22 2026: the runner counts the game's own frames; its $FpsFix pairs change the line after it)
    for old, new in re.findall(r"^    @\('(.*?)', '(.*?)'\),?\s*$", src, re.M):
        s = s.replace(old, new)
    return s


def note(s):
    print(time.strftime("%H:%M:%S"), s, flush=True)


def game_running():
    r = subprocess.run(["pgrep", "-f", "Project Zomboid.app/Contents/MacOS/JavaAppLauncher"], capture_output=True)
    return r.returncode == 0


def read(p):
    try:
        return Path(p).read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def write(p, s):
    Path(p).write_text(s, encoding="utf-8")


def read_manifest(path):
    items = []
    for raw in Path(path).read_text(encoding="utf-8").splitlines():
        line = re.sub(r"\s+#.*$", "", raw).strip()
        if not line or line.startswith("#"):
            continue
        parts = [x.strip() for x in line.split("|")]
        it = {"rel": parts[0], "tag": "", "timeout": 180, "noreset": False}
        for i, p in enumerate(parts[1:], 1):
            m = re.match(r"^timeout\s*=\s*(\d+)$", p)
            if m:
                it["timeout"] = int(m.group(1))
            elif p == "noreset":
                it["noreset"] = True
            elif i == 1 and re.match(r"^\w+$", p):
                it["tag"] = p
        it["path"] = (Path(path).parent / it["rel"]) if not Path(it["rel"]).is_absolute() else Path(it["rel"])
        if not it["path"].exists():
            it["path"] = QA / it["rel"]
        if not it["tag"]:
            m = re.search(r'"ZEDQA (\w+)[^"\r\n]*\bDONE\b', it["path"].read_text(encoding="utf-8", errors="replace"))
            it["tag"] = m.group(1) if m else "?"
        items.append(it)
    return items


class Run:
    def __init__(self, zdir):
        self.z = Path(zdir)
        self.lua = self.z / "Lua"
        self.console = self.z / "console.txt"
        self.go = self.lua / "zedqa.go"
        self.counter = self.lua / "zedqa.counter"

    def bump(self):
        t = read(self.counter).strip()
        n = int(t) if t.isdigit() else 9999
        n = max(n, 9999) + 1
        if read(self.go).strip() == str(n):
            n += 1
        write(self.counter, str(n))
        write(self.go, f"{n}\n")
        return n

    def log(self):
        return read(self.console).replace("\0", "")

    def wait_for(self, rx, secs, since=0, every=2):
        t0 = time.time()
        while time.time() - t0 < secs:
            t = self.log()
            if re.search(rx, t[since:]):
                return True
            if not game_running():
                return False
            time.sleep(every)
        return False

    def launch(self):
        write(self.lua / "zedqa.autoload", "1")
        args = ["open", "-n", str(APP), "--args", "-debug", "-nosteam", f"-cachedir={self.z}"]
        subprocess.run(args, check=True)
        note("started the game: -debug -nosteam -cachedir=<the staged folder>")
        time.sleep(10)
        if not self.wait_for(r"game loading took", 600):
            raise SystemExit("the game never reached 'game loading took'")
        time.sleep(4)
        write(self.lua / "zedqa_needclick.txt", "1")
        note("CLICK: the world is loaded; click the game's window to pass 'click to start'")
        if not self.wait_for(r"\[ZeD\.QA\] bridge armed \(in game", 600):
            raise SystemExit("the bridge never armed in game")
        try:
            (self.lua / "zedqa_needclick.txt").unlink()
        except OSError:
            pass
        m = re.search(r"Loading WorldDictionary:([^\r\n]*)", self.log())
        where = m.group(1) if m else ""
        if not re.search(r"Saves[\\/]+Sandbox[\\/]+ZeD-QA[\\/]", where):
            raise SystemExit("the loaded save is not ZeD-QA: " + where)
        note("the bridge armed in game on Saves/Sandbox/ZeD-QA")
        time.sleep(3)

    def script(self, it, fps):
        body = it["path"].read_text(encoding="utf-8", errors="replace")
        if not it["noreset"]:
            body = RESET + body
        if fps:
            body = fps + body
        write(self.lua / "zedqa.lua", body)
        frm = len(self.log())
        t0 = time.time()
        n = self.bump()
        ran = done = False
        rebumped = False
        tag = re.escape(it["tag"])
        while time.time() - t0 < it["timeout"]:
            time.sleep(1)
            t = self.log()[frm:]
            if not ran and re.search(r"\[ZeD\.QA\] run #\d+", t):
                ran = True
            if re.search(r"\[ZeD\.QA\] (run #\d+ ok=false|compile error|zedqa\.lua missing)", t):
                break
            if ran:
                after = t[re.search(r"\[ZeD\.QA\] run #\d+", t).end():]
                # (as Test-DoneLine: "ZEDQA <tag> ... DONE", or "ZEDQA <tag> done" as the suites print it)
                if re.search(r"ZEDQA\s+" + tag + r"\b.*\bDONE\b", after) or \
                        re.search(r"(?i)ZEDQA\s+" + tag + r":?\s+done\b", after):
                    done = True
                    break
            if not ran and not rebumped and time.time() - t0 > 20 and len(t) == 0:
                n = self.bump()
                rebumped = True
            if not game_running():
                break
        secs = int(time.time() - t0)
        time.sleep(3)
        lines = [ln for ln in self.log()[frm:].splitlines()
                 if "ZEDQA" in ln or "[ZeD.QA]" in ln or "ERROR" in ln or "Exception" in ln]
        status = "PASS" if done else ("TIMEOUT" if secs >= it["timeout"] else "FAIL")
        if done and any(re.search(r"ZEDQA\s+" + tag + r"\b.*\b(ERR|FAIL)\b", ln) for ln in lines):
            status = "WARN"
        return status, secs, lines

    def quit(self):
        if not game_running():
            return "not running"
        write(self.lua / "zedqa.autoload", "0")
        write(self.lua / "zedqa.lua",
              "-- zedqa_run_mac.py: quit (in game to the main menu, at the menu to the desktop)\n"
              "if MainScreen and MainScreen.instance and not MainScreen.instance.inGame and MainScreen.instance.quitToDesktop "
              "then MainScreen.instance:quitToDesktop() elseif MainScreen and MainScreen.onMenuItemMouseDownMainMenu then "
              "MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) else getCore():quit() end\n")
        frm = len(self.log())
        self.bump()
        t0 = time.time()
        while time.time() - t0 < 60:
            time.sleep(2)
            if not game_running():
                return "quit"
            if "[ZeD.QA] bridge armed (main menu" in self.log()[frm:]:
                break
        time.sleep(4)
        self.bump()
        t0 = time.time()
        again = False
        while time.time() - t0 < 90:
            time.sleep(2)
            if not game_running():
                return "quit to the menu, then to the desktop"
            if not again and time.time() - t0 > 20:
                self.bump()
                again = True
        return "STILL RUNNING: close it by hand"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--zdir", required=True)
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--report", required=True)
    ap.add_argument("--title", default="")
    ap.add_argument("--keep-open", action="store_true")
    ap.add_argument("--no-fps", action="store_true")
    a = ap.parse_args()
    r = Run(os.path.expanduser(a.zdir))
    lock = r.lua / "zedqa.lock"
    if read(lock).startswith("busy"):
        sys.exit("the staged folder's lock says busy")
    if game_running():
        sys.exit("the game is already running")
    items = read_manifest(a.manifest)
    fps = "" if a.no_fps else fps_prefix()
    write(lock, "busy")
    results = []
    started = time.strftime("%Y-%m-%d %H:%M")
    try:
        r.launch()
        for it in items:
            note(f"run {it['rel']} ({it['tag']})")
            st, secs, lines = r.script(it, fps)
            if it["tag"] == "pre" and any("OnTick never ran" in ln for ln in lines):
                note("CLICK: the prelude found the game paused; click the game's window")
                time.sleep(20)
                st, secs, lines = r.script(it, fps)
            note(f"  {st} in {secs} s")
            results.append((it, st, secs, lines))
            if st in ("TIMEOUT",) or not game_running():
                break
    finally:
        q = "kept open" if a.keep_open else r.quit()
        note("quit: " + q)
        write(lock, "free")
        out = [f"# {a.title or Path(a.report).stem}", "",
               f"zedqa_run_mac.py, started {started}, manifest {Path(a.manifest).name}, game folder: a staged copy (-cachedir), "
               f"-debug -nosteam. Quit: {q}.", "",
               "| # | Script | Tag | Status | Seconds |", "|---|---|---|---|---|"]
        for i, (it, st, secs, _) in enumerate(results, 1):
            out.append(f"| {i} | {it['rel']} | {it['tag']} | {st} | {secs} |")
        out.append("")
        for it, st, secs, lines in results:
            out += [f"## {it['rel']} ({it['tag']}, {st})", "", "```"] + lines + ["```", ""]
        Path(a.report).write_text("\n".join(out), encoding="utf-8")
        try:
            (Path(a.report).with_suffix(".console.txt")).write_text(r.log(), encoding="utf-8")
        except OSError:
            pass
        note("report: " + a.report)


if __name__ == "__main__":
    main()
