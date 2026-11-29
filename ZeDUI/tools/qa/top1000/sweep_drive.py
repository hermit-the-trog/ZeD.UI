import sys, os, re, json, subprocess, threading, time, datetime, shutil, glob
# Drives the top-1,000 sweep overnight (Nov 28 2026, QA): for each batch of sw/plan.json in turn, its prep (downloads;
# the next batch's prep runs while this one plays), the in-game run with ZeD (the scratchpad's sweep_chain.ps1), the
# console read (sweep.py parse), and when that run logged Lua errors the same list again with ZeD off (-Base) and the
# read again with both. A run the game could not load the world for ("World loading could not proceed, there are
# script load errors": a mod's script names something 42.22 lacks) is cleaned up here (the game this driver started is
# closed by its process id, the save put back from the runner's copy, the copied mod folders taken out), the mod whose
# script holds the failing line is set aside in sw/exclude.json ("breaks the game on 42.22") and the batch runs again.
# One line per event to stdout (the caller sends it to a log a monitor watches).
#   sweep_drive.py <scratchpad> [first_batch] [last_batch]
S = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
SW = os.path.join(os.path.dirname(HERE), "sw")
PY = sys.executable
Z = os.path.expandvars(r"%USERPROFILE%\Zomboid")
ROOTS = [r"E:\Project Zomboid\SteamApps\workshop\content\108600", r"C:\steamcmd\steamapps\workshop\content\108600"]
plan = json.load(open(os.path.join(SW, "plan.json"), encoding="utf-8"))
names = [b["batch"] for b in plan["batches"]]
if len(sys.argv) > 2 and sys.argv[2] == "--repair":
    names = sys.argv[3].split(",")      # (batches run before the probe existed: their dropped lists handled now)
else:
    first = sys.argv[2] if len(sys.argv) > 2 else names[0]
    last = sys.argv[3] if len(sys.argv) > 3 else names[-1]
    names = names[names.index(first):names.index(last) + 1]


def say(s):
    print(datetime.datetime.now().strftime("%H:%M:%S"), s, flush=True)


def jl(p, d=None):
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return d


preps = {}


def prep(b, force=False):
    if force:
        for f in (b + "_prep.json", b + ".lua"):
            try:
                os.remove(os.path.join(SW, f))
            except Exception:
                pass
    elif os.path.isfile(os.path.join(SW, b + "_prep.json")) and os.path.isfile(os.path.join(SW, b + ".lua")):
        return "ready (already)"
    r = subprocess.run([PY, os.path.join(HERE, "sweep.py"), "prep", b], capture_output=True, text=True)
    return ((r.stdout or "").strip().splitlines() or ["?"])[-1] + ((" ERR " + r.stderr.strip().splitlines()[-1]) if r.returncode else "")


def start_prep(b):
    if b in preps:
        return
    box = {}
    th = threading.Thread(target=lambda: box.setdefault("out", prep(b)), daemon=True)
    th.start()
    preps[b] = (th, box)


def game_pids():
    r = subprocess.run(["tasklist", "/FI", "IMAGENAME eq ProjectZomboid64.exe", "/FO", "CSV", "/NH"], capture_output=True, text=True)
    return {int(m.group(1)) for m in re.finditer(r'"ProjectZomboid64\.exe","(\d+)"', r.stdout or "")}


def cleanup(logp, before):
    """The game this run started still runs: close it by its id, put the save back, take the copied mods out."""
    mine = game_pids() - before
    for pid in mine:
        subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True)
        say("   closed the game this run started (process %d)" % pid)
    if not mine:
        return
    time.sleep(5)
    txt = open(logp, encoding="utf-8", errors="replace").read()
    m = re.search(r"ZeD-QA copied to (\S+)", txt)
    save = os.path.join(Z, "Saves", "Sandbox", "ZeD-QA")
    if m and os.path.isdir(m.group(1)) and len(os.listdir(m.group(1))) > 5:
        for x in os.listdir(save):
            p = os.path.join(save, x)
            shutil.rmtree(p, ignore_errors=True) if os.path.isdir(p) else os.remove(p)
        for x in os.listdir(m.group(1)):
            src = os.path.join(m.group(1), x)
            (shutil.copytree(src, os.path.join(save, x)) if os.path.isdir(src) else shutil.copy2(src, os.path.join(save, x)))
        say("   the QA save put back from " + m.group(1))
    m = re.search(r"the copied folders stay: (.*)$", txt, re.M)
    n = 0
    if m:
        for d in m.group(1).split(", "):
            d = d.strip()
            base = os.path.basename(d)
            if d.lower().startswith(os.path.join(Z, "mods").lower()) and base not in ("ZeD-UI", "ZeDLoadouts", "ZeDQAShim") and os.path.isdir(d):
                shutil.rmtree(d, ignore_errors=True)
                n += 1
    say("   took out %d copied mod folders" % n)
    # mods.txt back to ZeD's own list (the chain's SetMods ran, but its Guard skipped while the game ran)
    open(os.path.join(save, "mods.txt"), "w", encoding="utf-8", newline="").write(
        "VERSION = 1,\r\n\r\nmods\r\n{\r\n    mod = ZeD_UI,\r\n    mod = ZeDLoadouts,\r\n}\r\n\r\nmaps\r\n{\r\n}\r\n")
    li = os.path.join(Z, "latestSave.ini")
    shutil.copy2(os.path.join(Z, "zed_backups", "latestSave_director_20261114.ini"), li)


def chain(b, base=False, probe=False):
    before = game_pids()
    args = ["pwsh", "-NoProfile", "-File", os.path.join(S, "sweep_chain.ps1"), "-Batch", b] + (["-Base"] if base else []) + (["-Probe"] if probe else [])
    logp = os.path.join(S, "sweep_%s%s.log" % (b, "_base" if base else ("_probe" if probe else "")))
    limit = 420 if probe else 1800     # (a mod's notice at the main menu stalled a probe: the game it started is closed)
    t0 = time.time()
    with open(logp, "w", encoding="utf-8") as f:
        r = subprocess.Popen(args, stdout=f, stderr=subprocess.STDOUT, text=True)
        killed = False
        while r.poll() is None:
            time.sleep(10)
            started = game_pids() - before
            if started and not killed and time.time() - t0 > limit:
                for pid in started:
                    subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True)
                say("   %s ran past %d s: closed the game it started" % (b, limit))
                killed = True
        r.wait()
    out = open(logp, encoding="utf-8", errors="replace").read().splitlines()
    keep = [l.strip()[:300] for l in out if any(k in l for k in ("VERDICT", " end:", "STOP", "TIMEOUT", "EXCEPTION", "runner stopped", "not starting", "pass,"))]
    cleanup(logp, before)
    return r.returncode, keep


def blocker(con, b):
    """World loading stopped on a script line: the batch's items whose scripts hold that line."""
    if not os.path.isfile(con):
        return None, []
    t = open(con, encoding="utf-8", errors="replace").read()
    if "World loading could not proceed" not in t:
        return None, []
    msgs = re.findall(r"java\.lang\.Exception: (.*?) line: (.*?) at ", t)
    pj = jl(os.path.join(SW, b + "_prep.json"), {})
    hits = []
    for why, line in msgs:
        needle = line.strip()
        for w in pj.get("ws", []):
            for r in ROOTS:
                p = os.path.join(r, w, "mods")
                if not os.path.isdir(p):
                    continue
                for f in glob.glob(os.path.join(p, "**", "scripts", "**", "*.txt"), recursive=True):
                    try:
                        if needle in open(f, encoding="utf-8", errors="replace").read():
                            hits.append((w, "%s (\"%s\" in %s)" % (why, needle, os.path.relpath(f, p))))
                            break
                    except Exception:
                        pass
                break
    return (msgs[0] if msgs else ("?", "?")), hits


def dropped(con, b):
    """The save's whole list was dropped (the in-game check found none of the batch's mods on)."""
    if not os.path.isfile(con):
        return False
    t = open(con, encoding="utf-8", errors="replace").read()
    return ("ZEDQA %s SKIP the whole script (none of the mods is on" % b) in t


def unusable(b):
    """The main-menu probe's unusable mods, mapped to the batch's entries to set aside."""
    subprocess.run([PY, os.path.join(HERE, "sweep.py"), "probe", b], capture_output=True, text=True)
    chain(b, probe=True)
    sys.path.insert(0, HERE)
    import sweep
    pc = os.path.join(S, "console_%s_probe.txt" % b)
    bad = sweep.probe_read(b, pc)
    pj = jl(os.path.join(SW, b + "_prep.json"), {})
    # (a probe a main-menu notice stalled prints nothing: the mods the menu did not load are the suspects)
    if not bad and os.path.isfile(pc):
        loaded = set(re.findall(r"LOG  : Mod +f:\d+> loading (.*)", open(pc, encoding="utf-8", errors="replace").read()))
        loaded = {x.strip() for x in loaded}
        if loaded:
            for mid in pj.get("order", []):
                if mid not in loaded:
                    bad[mid] = "the game skips it at the main menu on 42.22 (its mod.info's version limits or files)"
    out = {}
    for e in pj.get("entries", []):
        if e.get("mod") in bad:
            out[e["wsid"]] = "unusable on 42.22: " + bad[e["mod"]]
    for r in pj.get("requirements", []):
        if r["mod"] in bad:
            for e in pj.get("entries", []):
                if r["mod"] in (e.get("require") or []):
                    out[e["wsid"]] = "needs %s, which is unusable on 42.22 (%s)" % (r["mod"], bad[r["mod"]])
    return bad, out


def run_batch(b):
    con = os.path.join(S, "console_%s.txt" % b)
    for attempt in range(5):
        rc, lines = chain(b)
        for l in lines:
            say("%s   %s" % (b, l))
        msg, hits = blocker(con, b)
        if msg:
            if not hits:
                say("%s BLOCKED: world loading stopped (%s, line %s) and no item's script holds that line" % (b, msg[0], msg[1]))
                return con
            ex = jl(os.path.join(SW, "exclude.json"), {})
            for w, why in hits:
                ex[w] = "breaks world loading on 42.22: " + why
                say("%s set aside %s: %s" % (b, w, why))
            json.dump(ex, open(os.path.join(SW, "exclude.json"), "w", encoding="utf-8"), indent=1)
            say("%s prep again: %s" % (b, prep(b, force=True)))
            continue
        if dropped(con, b):
            bad, out = unusable(b)
            say("%s DROPPED list; the probe found unusable: %s" % (b, "; ".join("%s: %s" % kv for kv in bad.items()) or "nothing"))
            if not out:
                say("%s BLOCKED: the list drops and the probe names no entry" % b)
                return con
            ex = jl(os.path.join(SW, "exclude.json"), {})
            for w, why in out.items():
                ex[w] = why
                say("%s set aside %s: %s" % (b, w, why))
            json.dump(ex, open(os.path.join(SW, "exclude.json"), "w", encoding="utf-8"), indent=1)
            say("%s prep again: %s" % (b, prep(b, force=True)))
            continue
        return con
    return con


for k, b in enumerate(names):
    if b.endswith(":base"):
        # (a batch whose ZeD-off run never finished: that run alone again, then the read with both)
        b = b[:-5]
        con = os.path.join(S, "console_%s.txt" % b)
        rc2, lines2 = chain(b, base=True)
        for l in lines2:
            say("%s_base   %s" % (b, l))
        subprocess.run([PY, os.path.join(HERE, "sweep.py"), "parse", b, con, os.path.join(S, "console_%s_base.txt" % b)], capture_output=True, text=True)
        e = jl(os.path.join(SW, b + "_errors.json"), {}) or {}
        say("%s errors without ZeD: %s" % (b, ", ".join("%s x%d" % (m, v["n"]) for m, v in (e.get("without_zed") or {}).items()) or "none (or not compared)"))
        say("%s DONE (ZeD-off run again)" % b)
        continue
    start_prep(b)
    th, box = preps[b]
    th.join()
    say("%s prep: %s" % (b, box.get("out")))
    if k + 1 < len(names):
        start_prep(names[k + 1])
    if not os.path.isfile(os.path.join(SW, b + ".lua")):
        say("%s SKIPPED: no script (prep failed)" % b)
        continue
    con = run_batch(b)
    subprocess.run([PY, os.path.join(HERE, "sweep.py"), "parse", b, con], capture_output=True, text=True)
    e = jl(os.path.join(SW, b + "_errors.json"), {}) or {}
    w = e.get("with_zed") or {}
    say("%s errors with ZeD: %s" % (b, ", ".join("%s x%d%s" % (m, v["n"], " (ZeD in trace %d)" % v["zed_in_trace"] if v["zed_in_trace"] else "") for m, v in w.items()) or "none"))
    if w or e.get("loadfail_with"):
        rc2, lines2 = chain(b, base=True)
        for l in lines2:
            say("%s_base   %s" % (b, l))
        subprocess.run([PY, os.path.join(HERE, "sweep.py"), "parse", b, con, os.path.join(S, "console_%s_base.txt" % b)], capture_output=True, text=True)
        e = jl(os.path.join(SW, b + "_errors.json"), {}) or {}
        wo = e.get("without_zed") or {}
        say("%s errors without ZeD: %s" % (b, ", ".join("%s x%d" % (m, v["n"]) for m, v in wo.items()) or "none"))
    say("%s DONE" % b)
say("SWEEP ALL DONE")
