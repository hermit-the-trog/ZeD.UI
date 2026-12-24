"""One of the ten biggest collections in the game, whole, without the mods ZeD-GUI replaces (whole.py's "play" list).

The game runs from a folder of its own (~/ZomboidWhole, -cachedir, -nosteam): the mods are copied there, the QA save too,
so no save, setting or Workshop download is touched. Takes QA's game lock and gives it back.

  py -3 whole_run.py <n> [--game] [--all] [--dry] [--prof] [--wait] [--drop id,id] [--mods id,id] [--look name]
      <n>      1 to 10 (qa/whole/whole_NN.json)
      --game   ZeD-GUI off (the bridge's shim in its place): the collection by itself, to tell its own errors and speed
      --all    the mods ZeD-GUI replaces on too
      --dry    the folder made, nothing started
      --mem N  give the game N GB (it has 3 by default): for the lists that run out
      --prof   which of ZeD-GUI's functions the frame goes to (perf_fnprof_now.lua) in place of the smoke
      --mods   these mods in place of the collection's (n: 0)
      --arg    a word handed to the look script (ZEDQA_LOOK_ARG)
      --gclog  Java's own record of its memory clearing and every stop it makes (gc.log in the run's folder)
      --nodebug  the game started without -debug, as players run it (the test bridge's copy in the run's folder told to arm
               anyway). In debug mode the game's Lua keeps a record of every local variable for its debugger, and all
               Lua runs slower for it: times taken with -debug are not the player's.
      --jfr    Java's flight recorder on: what each thread ran and waited on (run.jfr; read with the game's own jre64/bin/jfr.exe)
      --watch  the drop catcher beside whatever runs (frame_watch.lua): every second with 90 frames or fewer and every
               frame of 34 ms and over, with what ran in it; read with drops.py. "--watch named": ZeD's functions too
      --perf   Windows' counters once a second beside the run (perf.csv): every program's processor time, the game's disk use;
               and the graphics card's four times a second (gpu.csv)
      --look   one check in place of the collection's scripts: <name>.lua beside this file, tag lok, ends "ZEDQA lok DONE"
      --gaps   gap_watch.lua beside whatever runs (--look, --rt): every line that stands too close to a button
      --menu   stay at the main menu: no save is loaded, and the look script runs there (OnFETick, no player, no kit)
      --small  in a window of 1280x800, a Steam Deck's screen (that starts the game with -debug)
      --rt     QA's release test (release_test.txt) in place of the collection's scripts, on this worktree's ZeD-GUI
      --gamecam  pictures taken by the game itself, as QA's runs take them: at 4K each stops the game about 1.4 seconds. Without
               it they are taken from outside the game (outcam.py), which goes on at its full speed meanwhile
      --high   the test game at High priority, so the PC's other work (a team's simulations) takes less from its frames
      --wait   QA first: starts once the game has been off and the lock free for four minutes together ("--wait 60": one minute)
      --drop   mods left out of this run
  Report, console and pictures: ~/Zomboid/qa_whole/<NN>_<zed|game|prof>/
"""
import ctypes
import glob
import json
import os
import re
import shutil
import subprocess
import threading
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
REF = sys.argv[sys.argv.index("--ref") + 1] if "--ref" in sys.argv else "HEAD"   # which commit's mod is staged
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "top1000"))
import sweep  # noqa: E402
sys.path.insert(0, HERE)
import outcam  # noqa: E402
sweep.GAME = 23
HOME = os.path.expanduser("~")
Z = os.path.join(HOME, "Zomboid")
QA = os.path.join(Z, "mods", "ZeD-UI", "ZeDUI", "tools", "qa")     # QA's scripts (the runner, the kit, v12_smoke.lua)
STAGE = os.path.join(HOME, "ZomboidWhole")
MARK = os.path.join(STAGE, "made_by_whole_run.txt")
LOCK = os.path.join(Z, "Lua", "zedqa.lock")


def long(p):
    return "\\\\?\\" + os.path.abspath(p)


def running():
    return "ProjectZomboid64" in subprocess.run(["tasklist"], capture_output=True, text=True, errors="replace").stdout


def put(p, t):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w", encoding="utf-8", newline="").write(t)


def read(p):
    return open(p, encoding="utf-8-sig", errors="replace").read()


def folders(ids):
    out = {}
    for r in sweep.ROOTS:
        for w in sorted(os.listdir(r)):
            for m in (sweep.item_mods(w) or []):
                if m.get("b42") and m.get("id") in ids and m["id"] not in out:
                    out[m["id"]] = os.path.join(sweep.where(w), w, "mods", m["folder"])
    return out


GCLOG, GCFILE = False, "zedqa_gc.log"
PERF = [r"\Process(*)\% Processor Time", r"\Process(ProjectZomboid64)\IO Write Bytes/sec", r"\Process(ProjectZomboid64)\IO Read Bytes/sec",
        r"\Process(ProjectZomboid64)\Page Faults/sec", r"\Processor Information(*)\% DPC Time", r"\Processor Information(*)\% Interrupt Time",
        r"\PhysicalDisk(_Total)\Disk Write Bytes/sec", r"\PhysicalDisk(_Total)\Disk Read Bytes/sec", r"\Memory\Pages/sec"]
GPU = "timestamp,utilization.gpu,clocks.gr,clocks.mem,pstate,power.draw,temperature.gpu,memory.used,clocks_throttle_reasons.active"
JFR, JFRFILE = False, "zedqa.jfr"
NODEBUG = False
WATCH = None


def stage(n, ids, game, prof=False, mem=None):
    if os.path.isdir(STAGE) and not os.path.isfile(MARK):
        raise SystemExit("%s is there and this script did not make it: left alone" % STAGE)
    put(MARK, "whole_run.py, collection %s" % n)
    src = folders(ids)
    lost = [i for i in ids if i not in src]
    if lost:
        raise SystemExit("no folder for " + ", ".join(lost))
    mods = os.path.join(STAGE, "mods")
    os.makedirs(mods, exist_ok=True)
    # a folder a mod, named by its source, so the next collection only copies what is new
    want = {}
    for i in ids:
        p = src[i]
        w = os.path.basename(os.path.dirname(os.path.dirname(p)))
        want["%s_%s" % (w, os.path.basename(p))] = p
    for d in os.listdir(mods):
        if d not in want:
            shutil.rmtree(long(os.path.join(mods, d))) if os.path.isdir(os.path.join(mods, d)) else os.remove(os.path.join(mods, d))
    for d, p in want.items():
        to = os.path.join(mods, d)
        if not os.path.isfile(os.path.join(STAGE, "copied", d)):
            if os.path.isdir(to):
                shutil.rmtree(long(to))
        if not os.path.isdir(to):
            shutil.copytree(long(p), long(to))
        put(os.path.join(STAGE, "copied", d), "")
    for f in glob.glob(os.path.join(Z, "mods", "reset-mods-*.txt")):     # (without it the game clears the list on its first start)
        shutil.copy2(f, mods)
    # everything else of the last run goes (the game closed at once on a folder that had its logs.zip and no Logs)
    for d in os.listdir(STAGE):
        p = os.path.join(STAGE, d)
        if d in ("mods", "copied") or p == MARK:
            continue
        shutil.rmtree(long(p)) if os.path.isdir(p) else os.remove(p)
    if game:
        shutil.copytree(os.path.join(Z, "mods", "ZeDQAShim"), os.path.join(mods, "ZeDQAShim"))
    else:
        z = os.path.join(mods, "ZeD-UI")
        os.makedirs(os.path.join(z, "common"))
        tar = os.path.join(STAGE, "zed.tar")
        subprocess.run(["git", "-C", REPO, "archive", "-o", tar, REF, "42"], check=True)   # (--ref: another branch's mod, the stable line's say)
        subprocess.run([os.path.join(os.environ["SystemRoot"], "System32", "tar.exe"), "-xf", tar, "-C", z], check=True)
    # first in the list: no stop at the Lua debugger on another mod's error (only in debug mode; it held collection 1 at the menu)
    put(os.path.join(mods, "WholeQuiet", "42", "mod.info"), "name=Whole run, quiet\r\nid=WholeQuiet\r\nversionMin=42.0\r\n")
    put(os.path.join(mods, "WholeQuiet", "42", "media", "lua", "shared", "AAWholeQuiet.lua"), "local function off() UIManager.setShowLuaDebuggerOnError(false) end\noff()\nEvents.OnMainMenuEnter.Add(off)\n")   # (the game turns it on after OnGameBoot)
    os.makedirs(os.path.join(mods, "WholeQuiet", "common"), exist_ok=True)
    wf = os.path.join(mods, "WholeQuiet", "42", "media", "lua", "shared", "AAWholeWatch.lua")
    if os.path.isfile(wf):
        os.remove(wf)
    cf = os.path.join(mods, "WholeQuiet", "42", "media", "lua", "shared", "AAWholeCamera.lua")
    if os.path.isfile(cf):
        os.remove(cf)
    if "--gamecam" not in sys.argv:     # (before the drop catcher, which counts the pictures asked for)
        put(cf, outcam.CAMERA_LUA)
    if WATCH:                           # (first in the list, so every event handler of every mod goes through it)
        put(wf, ("ZEDQA_FW_NAMED = true\n" if WATCH == "named" else "") + read(os.path.join(HERE, "frame_watch.lua")))
    save = os.path.join(STAGE, "Saves", "Sandbox", "ZeD-QA")
    shutil.copytree(os.path.join(Z, "Saves", "Sandbox", "ZeD-QA"), save)
    for f in ("options.ini", "version.txt"):
        if os.path.isfile(os.path.join(Z, f)):
            shutil.copy2(os.path.join(Z, f), STAGE)
    os.makedirs(os.path.join(STAGE, "Lua"), exist_ok=True)
    os.makedirs(os.path.join(STAGE, "Screenshots"), exist_ok=True)
    if os.path.isfile(os.path.join(Z, "Lua", "ModOptions.ini")):
        shutil.copy2(os.path.join(Z, "Lua", "ModOptions.ini"), os.path.join(STAGE, "Lua"))
    o = os.path.join(STAGE, "options.ini")
    put(o, re.sub(r"(?m)^vsync=[^\r\n]*", "vsync=false", read(o)))
    lst = ["WholeQuiet"] + ids + ["ZeDQAShim" if game else "ZeD_UI"]
    txt = "VERSION = 1,\r\n\r\nmods\r\n{\r\n" + "".join("    mod = %s,\r\n" % i for i in lst) + "}\r\n\r\nmaps\r\n{\r\n}\r\n"
    put(os.path.join(mods, "default.txt"), txt)
    put(os.path.join(save, "mods.txt"), txt)
    put(os.path.join(STAGE, "latestSave.ini"), "ZeD-QA\r\nSandbox")
    put(os.path.join(STAGE, "Lua", "zedqa.lock"), "free")
    q = os.path.join(STAGE, "qa")
    put(os.path.join(q, "whole_stand.lua"), read(os.path.join(HERE, "whole_stand.lua")))
    put(os.path.join(q, "whole_cost.lua"), read(os.path.join(HERE, "whole_cost.lua")))
    cost = "%s\\whole_cost.lua | wco | timeout=300\n" % q                                                        # (what the frame goes to outside ZeD)
    man = "%s\\whole_stand.lua | wst | timeout=300\n" % q + cost
    if not game:
        # QA's smoke of every tab, card and menu: two things of each mod, not sixteen (hundreds of mods), and more time
        s = read(os.path.join(QA, "v12_smoke.lua")).replace("(per[id] or 0) < 16", "(per[id] or 0) < 2").replace("Q.maxMs = 840000", "Q.maxMs = 1500000")
        head = "ZEDQA_V12 = { set = \"c%s\", mods = { %s } } " % (n, ", ".join(json.dumps(i, ensure_ascii=False) for i in ids))
        put(os.path.join(q, "v12_smoke.lua"), head + s)
        man = "zedqa_prelude.lua | pre | timeout=240\nrt_kit.lua | rtk | timeout=60\n" + man + "%s\\v12_smoke.lua | v12 | timeout=1600\n" % q
        man += "zedqa_pin_windows.lua | pnw | timeout=60\nperf_fnprof_now.lua | pfn | timeout=600\n"      # (where ZeD's share of the frame goes)
    if prof:
        man = "zedqa_prelude.lua | pre | timeout=240\nzedqa_pin_windows.lua | pnw | timeout=60\nperf_fnprof_now.lua | pfn | timeout=400\n" + cost
    put(os.path.join(q, "whole.txt"), man)
    # QA's runner, with the time hundreds of mods need to load
    r = read(os.path.join(QA, "zedqa_run.ps1"))
    for a, b in (("TotalSeconds -ge 90)", "TotalSeconds -ge 900)"), ("{ 240 } else { 120 }", "{ 240 } else { 1200 }"), ("$clicks -lt 5", "$clicks -lt 40")):
        assert r.count(a) == 1, a
        r = r.replace(a, b)
    # (Dec 22 2026, Hermit: "is that syncing to the UI or to the game?" QA's readout counts OnPostUIDraw, and the game
    # draws the interface at its own rate, uiRenderFPS, 60 here, so it said 60 while the game ran at 120 or 200. Here
    # it counts OnRenderTick, once for every frame of the game; the interface's own rate stands at the end)
    # (the runner on main counts the game's frames itself since QA's part 8: that one is left as it is, and brings its
    # own functions' file along)
    lib = os.path.join(QA, "zedqa_lib.ps1")
    if os.path.exists(lib):
        shutil.copy(lib, q)
    m = re.search(r"(?m)^\$FpsPrefix = '.*'\r?$", r)
    own = m is None or "Game FPS" in r
    f = "" if own else m.group(0)
    for x, y in (("Events.OnPostUIDraw.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; local now",
                  "Events.OnRenderTick.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; local now"),
                 ("F.n = 0; F.worst = 0; F.t0 = now end; local eng = 0; pcall(function() eng = math.floor(getAverageFPS() + 0.5) end); ",
                  "F.n = 0; F.worst = 0; F.ui = math.floor((F.un or 0) * 1000 / span + 0.5); F.un = 0; F.t0 = now end end); "
                  "Events.OnPostUIDraw.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; F.un = (F.un or 0) + 1; "),
                 ('local s = "FPS "', 'local s = "Game FPS "'),
                 ('" ms  avg " .. tostring(eng)', '" ms  UI " .. tostring(F.ui or 0)')):
        assert own or f.count(x) == 1, x
        f = f.replace(x, y)
    if not own:
        r = r.replace(m.group(0), f)
    jvm = ["-Xmx%dm" % (int(mem) * 1024)] if mem else []     # (what the game's own launcher takes before a "--": the memory the player gives it in Steam's launch options)
    if GCLOG:                           # Java's own record of every stop it makes to clear memory, written beside the game and moved to the run's folder
        jvm.append("-Xlog:gc*,safepoint:file=%s:time,uptime,tags" % GCFILE)
    if JFR:                             # Java's flight recorder: what each of the game's threads ran, and what it waited on and how long
        jvm.append("-XX:StartFlightRecording=filename=%s,settings=profile,dumponexit=true" % JFRFILE)
    if jvm or NODEBUG:
        a = '{ "-debug -nosteam" } else'
        assert r.count(a) == 1
        r = r.replace(a, '{ "%s%s" } else' % (" ".join(jvm) + " -- " if jvm else "", "-nosteam" if NODEBUG else "-debug -nosteam"))
    if NODEBUG:                          # the bridge arms only with -debug: this run's own copy arms without
        b = os.path.join(mods, "ZeDQAShim", "42", "media", "lua", "client", "ZeDQAShim", "QABridge.lua") if game else os.path.join(mods, "ZeD-UI", "42", "media", "lua", "client", "ZeD", "QABridge.lua")
        t = read(b)
        assert "isDebugEnabled and isDebugEnabled()" in t
        open(b, "w", encoding="utf-8", newline="").write(t.replace("isDebugEnabled and isDebugEnabled()", "true"))
    open(os.path.join(q, "zedqa_run.ps1"), "w", encoding="utf-8-sig", newline="").write(r)


def menu_only(p):
    """--menu: the run's own copy of the runner stops at the main menu and works there."""
    r = read(p)
    for a, b in (('Write-Text $AutoFile $(if ($Mp) { "0" } else { "1" })', 'Write-Text $AutoFile "0"'),
                 ("} else { 'game loading took' })) { $loaded = $true; break }", "} else { '\\[ZeD\\.QA\\] bridge armed \\(main menu' })) { $loaded = $true; break }"),
                 ("if ($Mp) { Join-MpServer; return }", "return"),
                 ("(& $LaunchWin -NoSteam -Width $Width", "(& $LaunchWin -MainMenu -NoSteam -Width $Width"),      # (--small)
                 ("if ($all -match '\\[ZeD\\.QA\\] bridge armed \\(in game') { break }", "if ($all -match '\\[ZeD\\.QA\\] bridge armed \\(main menu') { break }"),
                 ("if ($Mp) { $isQa = $true }", "$isQa = $true"),
                 ("|Events\\.OnFETick'", "'")):              # (a script for the main menu is what is wanted here; the other refusals stay)
        assert r.count(a) == 1, a
        r = r.replace(a, b)
    open(p, "w", encoding="utf-8-sig", newline="").write(r)


def screen():
    """The game can't start without a screen (the TV off): GLFW finds no video mode and it closes at once, with no console."""
    ctypes.windll.kernel32.SetThreadExecutionState(0x80000003)      # and neither the PC nor the screen sleeps while this runs
    class Dd(ctypes.Structure):
        _fields_ = [("cb", ctypes.c_uint32), ("n", ctypes.c_char * 32), ("s", ctypes.c_char * 128), ("f", ctypes.c_uint32),
                    ("id", ctypes.c_char * 128), ("k", ctypes.c_char * 128)]
    for i in range(8):
        d = Dd()
        d.cb = ctypes.sizeof(Dd)
        if ctypes.windll.user32.EnumDisplayDevicesA(None, i, ctypes.byref(d), 0) and d.f & 1:
            return True
    return False


def high():
    """--high: the test game's own process at High priority, found by its folder, never another game."""
    for _ in range(40):
        time.sleep(5)
        r = subprocess.run(["pwsh", "-NoProfile", "-Command", "Get-CimInstance Win32_Process -Filter \"Name='ProjectZomboid64.exe'\" | "
                            "Where-Object { $_.CommandLine -match 'ZomboidWhole' } | ForEach-Object { (Get-Process -Id $_.ProcessId).PriorityClass = 'High'; $_.ProcessId }"],
                           capture_output=True, text=True, errors="replace").stdout.strip()
        if r:
            print("the game (process %s) runs at High priority" % r, flush=True)
            return


def main():
    a = sys.argv[1:]
    n, game, prof = int(a[0]), "--game" in a, "--prof" in a
    mem = a[a.index("--mem") + 1] if "--mem" in a else None
    global GCLOG, JFR, NODEBUG, WATCH
    if "--watch" in a:
        i = a.index("--watch") + 1
        WATCH = "named" if i < len(a) and a[i] == "named" else "on"
    GCLOG, JFR, NODEBUG = "--gclog" in a, "--jfr" in a, "--nodebug" in a
    drop = set(a[a.index("--drop") + 1].split(",")) if "--drop" in a else set()
    d = json.load(open(os.path.join(REPO, "ZeDUI", "qa", "whole", "whole_%02d.json" % n), encoding="utf-8"))
    ids = [i for i in d["on" if "--all" in a else "play"] if i != "ZeD_UI" and i not in drop]
    look = a[a.index("--look") + 1] if "--look" in a else None
    if "--mods" in a:
        ids = a[a.index("--mods") + 1].split(",")
    quiet, enough = 0, 240
    if "--wait" in a and a[a.index("--wait") + 1:][:1] and a[a.index("--wait") + 1].isdigit():
        enough = int(a[a.index("--wait") + 1])
    while "--wait" in a and quiet < enough:
        quiet = 0 if running() or (os.path.isfile(LOCK) and read(LOCK).strip() != "free") or not screen() else quiet + 15
        time.sleep(15)
    if running():
        raise SystemExit("a game is running: not started")
    if "--dry" not in a and not screen():
        raise SystemExit("no screen (is the TV off?): not started")
    if "--dry" not in a and os.path.isfile(LOCK) and read(LOCK).strip() != "free":
        raise SystemExit("the lock reads busy: not started")
    print("collection %d, %s: %d mods, %s" % (n, d["title"], len(ids), "the game's own windows" if game else "ZeD-GUI on"), flush=True)
    if "--dry" in a:
        return stage("%02d" % n, ids, game, prof, mem)
    put(LOCK, "busy")
    try:
        stage("%02d" % n, ids, game, prof, mem)
        if look:
            q = os.path.join(STAGE, "qa")
            arg = a[a.index("--arg") + 1] if "--arg" in a else None        # a word for the look script (ZEDQA_LOOK_ARG)
            put(os.path.join(q, "look.lua"), ("ZEDQA_LOOK_ARG = %s\n" % json.dumps(arg) if arg else "ZEDQA_LOOK_ARG = nil\n") + read(os.path.join(HERE, look + ".lua")))
            pj = os.path.join(HERE, look + ".patch.json")                   # marks put into the run's own copy of ZeD's files
            for f, at, side, text in (json.loads(read(pj)) if os.path.isfile(pj) else []):
                zf = os.path.join(STAGE, "mods", "ZeD-UI", "42", "media", "lua", "client", "ZeD", f)
                z = read(zf).replace("\r\n", "\n")
                if z.count(at) != 1:
                    raise SystemExit("patch: %d times in %s: %s" % (z.count(at), f, at[:60]))
                put(zf, z.replace(at, text + at if side == "before" else at + text))
            kit = "" if game or "--menu" in a else "zedqa_prelude.lua | pre | timeout=240\nrt_kit.lua | rtk | timeout=60\n"     # (QA's kit needs ZeD-GUI)
            gaps = "%s\\gap_watch.lua | gpw | timeout=60\n" % q if "--gaps" in a else ""
            put(os.path.join(q, "gap_watch.lua"), read(os.path.join(HERE, "gap_watch.lua")))
            put(os.path.join(q, "whole.txt"), kit + gaps + "%s\\look.lua | lok | timeout=1200\n" % q)
            if "--menu" in a:
                menu_only(os.path.join(q, "zedqa_run.ps1"))
        if "--rt" in a:                  # (Dec 17 2026: the 1.2 line's release test, which the main checkout's game can't load)
            man = [l for l in read(os.path.join(QA, "release_test.txt")).splitlines() if l.strip() and not l.lstrip().startswith("#")]
            if "--gaps" in a:            # (after QA's prelude and kit)
                put(os.path.join(STAGE, "qa", "gap_watch.lua"), read(os.path.join(HERE, "gap_watch.lua")))
                man.insert(2, "%s\\gap_watch.lua | gpw | timeout=60" % os.path.join(STAGE, "qa"))
            put(os.path.join(STAGE, "qa", "whole.txt"), "\n".join(man) + "\n")
        print("folder ready", flush=True)
        out = os.path.join(Z, "qa_whole", "%02d_%s" % (n, ((look + ("_game" if game else "") + ("_" + a[a.index("--arg") + 1] if "--arg" in a else "")) if look else ("rt" if "--rt" in a else "game" if game else "prof" if prof else "zed")) + ("_%sg" % mem if mem else "") + ("_nodebug" if NODEBUG else "") + ({"on": "_watch", "named": "_watchnamed"}.get(WATCH, "")) + ("_" + REF.replace("/", "-") if REF != "HEAD" else "") + ("_gaps" if "--gaps" in a else "") + ("_small" if "--small" in a else "")))
        os.makedirs(out, exist_ok=True)
        env = dict(os.environ, ZEDQA_NOSTEAM="1", ZEDQA_ZDIR=STAGE, ZEDQA_EXTRA_QADIR=os.path.join(STAGE, "qa"))
        perf, gpu = None, None
        if "--perf" in a:               # Windows' own counters, once a second, beside the run (perf.csv): every program's processor time,
            cf = os.path.join(out, "perf_counters.txt")     # the game's reads and writes, the drivers' time
            put(cf, "\r\n".join(PERF) + "\r\n")
            if os.path.isfile(os.path.join(out, "perf.csv")):
                os.remove(os.path.join(out, "perf.csv"))
            perf = subprocess.Popen(["typeperf", "-cf", cf, "-si", "1", "-f", "CSV", "-o", os.path.join(out, "perf.csv"), "-y"],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            smi = shutil.which("nvidia-smi")
            if smi:                     # (and the graphics card's own, four times a second: gpu.csv)
                gpu = subprocess.Popen([smi, "--query-gpu=" + GPU, "--format=csv", "-lms", "250", "-f", os.path.join(out, "gpu.csv")],
                                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if "--high" in a:
            threading.Thread(target=high, daemon=True).start()
        cam = None
        if "--gamecam" not in a:
            cam = outcam.Camera(os.path.join(STAGE, "console.txt"), os.path.join(STAGE, "Screenshots"), lambda s: print(s, flush=True))
            cam.start()
        with open(os.path.join(out, "run.log"), "w", encoding="utf-8") as f:
            subprocess.run(["pwsh", "-NoProfile", "-File", os.path.join(STAGE, "qa", "zedqa_run.ps1"), "-Manifest", os.path.join(STAGE, "qa", "whole.txt"),
                            *(["-Mode", "windowed", "-Width", "1280", "-Height", "800"] if "--small" in a else ["-Mode", "fullscreen4k"]), "-Report", os.path.join(out, "report.md")], env=env, stdout=f, stderr=subprocess.STDOUT)
        for c in (perf, gpu):
            if c:
                c.terminate()
        if cam:
            cam.stop()
        if os.path.isfile(os.path.join(STAGE, "console.txt")):
            shutil.copy2(os.path.join(STAGE, "console.txt"), out)
        if JFR:
            gdir = re.search(r'(?m)^\$GameDir\s*=\s*"([^"]+)"', read(os.path.join(QA, "zedqa_run.ps1")))
            g = os.path.join(gdir.group(1), JFRFILE) if gdir else None
            if g and os.path.isfile(g):
                shutil.move(g, os.path.join(out, "run.jfr"))
        if GCLOG:
            gdir = re.search(r'(?m)^\$GameDir\s*=\s*"([^"]+)"', read(os.path.join(QA, "zedqa_run.ps1")))
            g = os.path.join(gdir.group(1), GCFILE) if gdir else None
            if g and os.path.isfile(g):
                shutil.move(g, os.path.join(out, "gc.log"))
        for p in glob.glob(os.path.join(STAGE, "Screenshots", "*.png")):
            shutil.copy2(p, out)
        for ln in read(os.path.join(out, "run.log")).splitlines()[-14:]:
            print(ln)
        con = os.path.join(STAGE, "console.txt")
        if os.path.isfile(con) and "OutOfMemoryError" in read(con):
            print("Error: the game ran out of memory (%s GB)" % (mem or 3))
    finally:
        for _ in range(30):             # (a game just closed takes a moment to go)
            if not running():
                break
            time.sleep(2)
        if running():                   # this run's own game, stalled (out of memory): stopped by its folder, never another
            subprocess.run(["pwsh", "-NoProfile", "-Command", "Get-CimInstance Win32_Process -Filter \"Name='ProjectZomboid64.exe'\" | "
                            "Where-Object { $_.CommandLine -match 'ZomboidWhole' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"])
            time.sleep(5)
        if running():
            print("THE GAME IS STILL RUNNING: the lock stays busy")
        else:
            put(LOCK, "free")
            print("lock free")


if __name__ == "__main__":
    main()
