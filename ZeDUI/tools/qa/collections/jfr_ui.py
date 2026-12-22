"""What the interface's draw goes to, from Java's flight recorder (Dec 21 2026, Build; the steady-frame hunt).

    py -3 whole_run.py 0 --look look_hitch --arg open60 --jfr
    py -3 jfr_ui.py ~/Zomboid/qa_whole/00_look_hitch_open60 [--all]

Reads run.jfr with the game's own jre64/bin/jfr.exe. Keeps the samples taken between the look's WINDOW line (the scene's
start and end by the clock; --all: the whole recording) whose stack holds UIManager.render: the interface being drawn.
Lua's own function names are not in a Java stack (Kahlua runs every Lua function in one loop), so the cut is by what
the Lua code asked of Java:
  LUA      the interpreter itself (its loop, table reads and writes, calls)
  STDLIB   Lua's own library in Java (string.format, pairs, pcall ...), by function
  JAVA     a game method called from Lua (drawRect, getTexture ...), by method, with the cost of the call itself
           (finding the method, converting the arguments) counted apart as "the call"
and the memory taken, by what was made and by which of those made it.
"""
import collections
import datetime
import os
import re
import subprocess
import sys

JFR = r"E:\Project Zomboid\steamapps\common\ProjectZomboid\jre64\bin\jfr.exe"
run = os.path.expanduser(sys.argv[1])
ALL = "--all" in sys.argv
MARK = "zombie.ui.UIManager.render"


def window():
    if ALL:
        return None
    for name in ("report.md", "console.txt"):
        p = os.path.join(run, name)
        if os.path.exists(p):
            m = re.search(r"ZEDQA lok WINDOW (\d+) (\d+)", open(p, encoding="utf8", errors="replace").read())
            if m:
                return tuple(datetime.datetime.fromtimestamp(int(x) / 1000.0) for x in m.groups())
    raise SystemExit("no WINDOW line in the run's report (give --all for the whole recording)")


def events(kind):
    out = subprocess.run([JFR, "print", "--events", kind, "--stack-depth", "220", os.path.join(run, "run.jfr")],
                         capture_output=True, text=True, encoding="utf8", errors="replace").stdout
    for block in out.split("\n\n"):
        if kind not in block:
            continue
        t = re.search(r"startTime = (\d\d):(\d\d):(\d\d)\.(\d+) \((\d+)-(\d+)-(\d+)\)", block)
        th = re.search(r"(?:sampledThread|eventThread) = \"([^\"]*)\"", block)
        st = re.search(r"stackTrace = \[\n(.*?)\n\s*\]", block, re.S)
        if not (t and st):
            continue
        h, mi, s, frac, y, mo, d = t.groups()
        when = datetime.datetime(int(y), int(mo), int(d), int(h), int(mi), int(s), int(frac[:3].ljust(3, "0")) * 1000)
        frames = [re.sub(r"\s+line:.*$", "", f.strip()) for f in st.group(1).split("\n") if f.strip() and f.strip() != "..."]
        cls = re.search(r"objectClass = (\S+)", block)
        w = re.search(r"weight = ([0-9.]+) (\w+)", block)
        weight = 0.0
        if w:
            weight = float(w.group(1)) * {"bytes": 1, "kB": 1e3, "MB": 1e6, "GB": 1e9}.get(w.group(2), 1)
        yield when, (th.group(1) if th else "?"), frames, (cls.group(1) if cls else None), weight


def short(f):
    f = re.sub(r"\(.*$", "", f)
    parts = f.split(".")
    return ".".join(parts[-2:]) if len(parts) >= 2 else f


GLUE = ("java.lang.reflect.", "jdk.internal.reflect.", "java.lang.invoke.", "se.krka.kahlua.integration.", "se.krka.kahlua.converter.")


def cut(frames):
    """(kind, name, in the call itself?) for a stack, leaf first."""
    loop = None
    for i, f in enumerate(frames):
        if "KahluaThread.luaMainloop" in f:
            loop = i
            break
    if loop is None:
        return "OTHER", short(frames[0]), False
    inner = frames[:loop]          # what the innermost Lua code asked for, leaf first
    if not inner:
        return "LUA", "the loop itself", False
    inv = [i for i, f in enumerate(inner) if "LuaJavaInvoker.call" in f or "MethodCaller.call" in f or "LuaJavaInvoker" in f]
    if inv:
        target = None
        for f in reversed(inner[:inv[0]]):          # from the invoker toward the leaf: the first frame that is not glue
            if not f.startswith(GLUE):
                target = f
                break
        if target is None:
            return "JAVA", "(the call itself, target not reached)", True
        return "JAVA", short(target), False
    for f in reversed(inner):
        if f.startswith("se.krka.kahlua.stdlib.") or f.startswith("zombie.Lua.LuaManager$GlobalObject"):
            return ("STDLIB" if f.startswith("se.krka.kahlua.stdlib.") else "JAVA"), short(f), False
    return "LUA", short(inner[-1]), False


win = window()
inwin = lambda t: win is None or (win[0] <= t <= win[1])
secs = (win[1] - win[0]).total_seconds() if win else None

threads = collections.Counter()
ui = other = 0
kinds, names, leafs, calls = collections.Counter(), collections.Counter(), collections.Counter(), collections.Counter()
for when, th, frames, _, _ in events("jdk.ExecutionSample"):
    if not inwin(when):
        continue
    threads[th] += 1
    if not any(MARK in f for f in frames):
        if th == "main":
            other += 1
        continue
    ui += 1
    k, n, glue = cut(frames)
    kinds[k] += 1
    names[(k, n)] += 1
    leafs[short(frames[0])] += 1
    if k == "JAVA" and (glue or frames[0].startswith(GLUE)):
        calls[n] += 1

print("window: %s" % ("the whole recording" if not win else "%s to %s (%.0f s)" % (win[0].time(), win[1].time(), secs)))
print("samples by thread: " + ", ".join("%s %d" % kv for kv in threads.most_common(6)))
print("main thread: %d drawing the interface, %d doing the rest" % (ui, other))
if not ui:
    raise SystemExit("no sample holds " + MARK)
print("\nthe interface's draw, by what Lua asked of Java (share of its samples):")
for k, v in kinds.most_common():
    print("  %-7s %5.1f%%" % (k, 100.0 * v / ui))
for k in ("LUA", "STDLIB", "JAVA", "OTHER"):
    rows = [(n, v) for (kk, n), v in names.most_common() if kk == k][:22]
    if rows:
        print("\n%s:" % k)
        for n, v in rows:
            extra = "  (of it the call itself: %.1f%%)" % (100.0 * calls[n] / ui) if calls[n] else ""
            print("  %5.1f%%  %s%s" % (100.0 * v / ui, n, extra))
print("\nwhere the samples sat (the innermost method):")
for n, v in leafs.most_common(28):
    print("  %5.1f%%  %s" % (100.0 * v / ui, n))

total = 0.0
byclass, bywho = collections.Counter(), collections.Counter()
for when, th, frames, cls, weight in events("jdk.ObjectAllocationSample"):
    if not inwin(when) or not any(MARK in f for f in frames):
        continue
    total += weight
    byclass[cls] += weight
    k, n, _ = cut(frames)
    bywho[(k, n)] += weight
if total:
    print("\nmemory taken while drawing the interface: %.0f MB%s" % (total / 1e6, " (%.1f MB a second)" % (total / 1e6 / secs) if secs else ""))
    print("by what was made:")
    for c, w in byclass.most_common(12):
        print("  %5.1f%%  %s" % (100.0 * w / total, c))
    print("by what made it:")
    for (k, n), w in bywho.most_common(22):
        print("  %5.1f%%  %s %s" % (100.0 * w / total, k, n))
