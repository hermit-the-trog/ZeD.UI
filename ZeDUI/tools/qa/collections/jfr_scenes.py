"""What the game's own thread ("MainThread"; "main" draws what it handed over) does in a scene, two runs side by side, from Java's flight recorder (Dec 23 2026, Build).

    py -3 whole_run.py 0 --look look_drops --arg town --watch --jfr --nodebug [--game]
    py -3 jfr_scenes.py <run A> <run B> [words of a scene's name] [--most N] [--draw]

For the time a frame spends outside every Lua handler (frame_watch.lua's cuts: "OnTick>OnPostRender"): which of the
game's own Java took it. For each scene both runs have (look_drops.lua's CLOCK lines) it counts that thread's samples
by every method on their stacks, once each, and lists the methods whose share of the time differs most: ms a second in A,
in B, and the difference. A sample is taken every 10 ms at most, so a scene of 15 s tells 2 or 3 ms a second from none.
"""
import collections
import datetime
import os
import re
import subprocess
import sys

JFR = r"E:\Project Zomboid\steamapps\common\ProjectZomboid\jre64\bin\jfr.exe"
args = [a for a in sys.argv[1:] if not a.startswith("--")]
MOST = int(sys.argv[sys.argv.index("--most") + 1]) if "--most" in sys.argv else 40
if "--most" in sys.argv:
    args.remove(str(MOST))
A, B = (os.path.expanduser(x) for x in args[:2])
WORDS = " ".join(args[2:]).lower()
THREAD = "main" if "--draw" in sys.argv else "MainThread"


def scenes(run):
    text = open(os.path.join(run, "console.txt"), encoding="utf8", errors="replace").read()
    return {n.strip(): (int(a) / 1000.0, int(b) / 1000.0) for a, b, n in re.findall(r"ZEDQA lok CLOCK (\d+) (\d+) \| ([^\r\n]+)", text)}


def samples(run):
    for kind in ("jdk.ExecutionSample", "jdk.NativeMethodSample"):
        p = subprocess.Popen([JFR, "print", "--events", kind, "--stack-depth", "128", os.path.join(run, "run.jfr")],
                             stdout=subprocess.PIPE, text=True, encoding="utf8", errors="replace")
        when, th, stack, on = None, None, [], False
        for ln in p.stdout:
            s = ln.strip()
            if s.startswith("startTime = "):
                m = re.match(r"startTime = (\d\d):(\d\d):(\d\d)\.(\d+) \((\d+)-(\d+)-(\d+)\)", s)
                h, mi, sec, fr, y, mo, d = m.groups()
                when = datetime.datetime(int(y), int(mo), int(d), int(h), int(mi), int(sec), int(fr[:3].ljust(3, "0")) * 1000).timestamp()
            elif s.startswith("sampledThread = "):
                th = re.match(r'sampledThread = "([^"]*)"', s)
                th = th.group(1) if th else "?"
            elif s.startswith("stackTrace = ["):
                stack, on = [], True
            elif on and s == "]":
                on = False
                yield kind, when, th, stack
            elif on and s != "...":
                stack.append(re.sub(r"\(.*$", "", re.sub(r"\s+line:.*$", "", s)))
        p.wait()


def count(run):
    sc = scenes(run)
    out = {n: (collections.Counter(), collections.Counter(), collections.Counter(), b - a) for n, (a, b) in sc.items()}
    for kind, t, th, st in samples(run):
        for n, (a, b) in sc.items():
            if a <= t <= b:
                inc, leaf, threads, _ = out[n]
                w = 10.0 if kind.endswith("ExecutionSample") else 20.0
                if kind.endswith("ExecutionSample"):
                    threads[th] += w
                if th == THREAD:
                    for f in set(st):
                        inc[f] += w
                    if st:
                        leaf[st[0]] += w
                break
    return out


a, b = count(A), count(B)
for n in a:
    if n not in b or (WORDS and WORDS not in n.lower()):
        continue
    (ia, la, ta, sa), (ib, lb, tb, sb) = a[n], b[n]
    print("\n== %s (A %.0f s, B %.0f s; ms of a second)" % (n, sa, sb))
    print("   threads A: " + ", ".join("%s %.0f" % (k, v / sa) for k, v in ta.most_common(6)))
    print("   threads B: " + ", ".join("%s %.0f" % (k, v / sb) for k, v in tb.most_common(6)))
    rows = [(ib[k] / sb - ia[k] / sa, ia[k] / sa, ib[k] / sb, k) for k in set(ia) | set(ib)]
    rows.sort(key=lambda r: -abs(r[0]))
    print("      A      B   B-A  with all it calls")
    for d, x, y, k in rows[:MOST]:
        print("  %5.0f  %5.0f %+5.0f  %s" % (x, y, d, k))
    rows = [(lb[k] / sb - la[k] / sa, la[k] / sa, lb[k] / sb, k) for k in set(la) | set(lb)]
    rows.sort(key=lambda r: -abs(r[0]))
    print("      A      B   B-A  by itself")
    for d, x, y, k in rows[:MOST // 2]:
        print("  %5.0f  %5.0f %+5.0f  %s" % (x, y, d, k))
