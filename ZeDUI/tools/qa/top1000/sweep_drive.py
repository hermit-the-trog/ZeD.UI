import sys, os, json, subprocess, threading, time, datetime
# Drives the top-1,000 sweep overnight (Nov 28 2026, QA): for each batch of sw/plan.json in turn, its prep (downloads;
# the next batch's prep runs while this one plays), the in-game run with ZeD (the scratchpad's sweep_chain.ps1), the
# console read (sweep.py parse), and when that run logged Lua errors the same list again with ZeD off (-Base) and the
# read again with both. One line per event to stdout (the caller tees it to a log a monitor watches).
#   sweep_drive.py <scratchpad> [first_batch] [last_batch]
S = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
SW = os.path.join(os.path.dirname(HERE), "sw")
PY = sys.executable
plan = json.load(open(os.path.join(SW, "plan.json"), encoding="utf-8"))
names = [b["batch"] for b in plan["batches"]]
first = sys.argv[2] if len(sys.argv) > 2 else names[0]
last = sys.argv[3] if len(sys.argv) > 3 else names[-1]
names = names[names.index(first):names.index(last) + 1]


def say(s):
    print(datetime.datetime.now().strftime("%H:%M:%S"), s, flush=True)


preps = {}


def prep(b):
    if os.path.isfile(os.path.join(SW, b + "_prep.json")) and os.path.isfile(os.path.join(SW, b + ".lua")):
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


def chain(b, base=False):
    args = ["pwsh", "-NoProfile", "-File", os.path.join(S, "sweep_chain.ps1"), "-Batch", b] + (["-Base"] if base else [])
    logp = os.path.join(S, "sweep_%s%s.log" % (b, "_base" if base else ""))
    with open(logp, "w", encoding="utf-8") as f:
        r = subprocess.run(args, stdout=f, stderr=subprocess.STDOUT, text=True)
    out = open(logp, encoding="utf-8", errors="replace").read().splitlines()
    keep = [l.strip() for l in out if any(k in l for k in ("VERDICT", " end:", "STOP", "TIMEOUT", "EXCEPTION", "GUARD", "copied", "removed", "not starting"))]
    return r.returncode, keep


def errors(b):
    try:
        return json.load(open(os.path.join(SW, b + "_errors.json"), encoding="utf-8"))
    except Exception:
        return None


for k, b in enumerate(names):
    start_prep(b)
    th, box = preps[b]
    th.join()
    say("%s prep: %s" % (b, box.get("out")))
    if k + 1 < len(names):
        start_prep(names[k + 1])
    if not os.path.isfile(os.path.join(SW, b + ".lua")):
        say("%s SKIPPED: no script (prep failed)" % b)
        continue
    rc, lines = chain(b)
    for l in lines:
        say("%s   %s" % (b, l))
    con = os.path.join(S, "console_%s.txt" % b)
    subprocess.run([PY, os.path.join(HERE, "sweep.py"), "parse", b, con], capture_output=True, text=True)
    e = errors(b) or {}
    w = e.get("with_zed") or {}
    say("%s errors with ZeD: %s" % (b, ", ".join("%s x%d%s" % (m, v["n"], " (ZeD in trace %d)" % v["zed_in_trace"] if v["zed_in_trace"] else "") for m, v in w.items()) or "none"))
    if w or e.get("loadfail_with"):
        rc2, lines2 = chain(b, base=True)
        for l in lines2:
            say("%s_base   %s" % (b, l))
        subprocess.run([PY, os.path.join(HERE, "sweep.py"), "parse", b, con, os.path.join(S, "console_%s_base.txt" % b)], capture_output=True, text=True)
        e = errors(b) or {}
        wo = e.get("without_zed") or {}
        say("%s errors without ZeD: %s" % (b, ", ".join("%s x%d" % (m, v["n"]) for m, v in wo.items()) or "none"))
    say("%s DONE" % b)
say("SWEEP ALL DONE")
