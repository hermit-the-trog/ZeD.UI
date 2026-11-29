"""Heap probe: how much Java memory the running game holds at named moments, measured with the game's own JDK
tools (a JDK's jcmd.exe: the game's jre64 has none; nothing installed).

    python ZeDUI/tools/qa/heap_probe.py watch OUTDIR          measure at every [ZEDMEM] mark the game prints
    python ZeDUI/tools/qa/heap_probe.py now OUTDIR NAME       measure once, now
    python ZeDUI/tools/qa/heap_probe.py diff A.hist B.hist    the classes that grew most from A to B
    python ZeDUI/tools/qa/heap_probe.py table OUTDIR...       one row per mark: heap used after a full GC

watch: an in-game script prints "[ZEDMEM] <name>" (zedmem_census.lua's ZeDMem.mark does) and waits for the answer.
At each mark the probe runs a full GC, saves GC.heap_info as <n>_<name>.heap and the class histogram as
<n>_<name>.hist, then writes the name to Zomboid/Lua/zedmem_ack.txt, which the script reads to go on.
A ZeD-off and a ZeD-on run with the same marks, then `diff`, show what ZeD itself keeps.
"""
import os, re, subprocess, sys, time

PZ = r"E:\Project Zomboid\steamapps\common\ProjectZomboid"
# (the game's jre64 ships no jcmd; a JDK's jcmd reads the Java 25 game fine: QA, Nov 29)
JCMD = next((p for p in (os.path.join(PZ, "jre64", "bin", "jcmd.exe"), r"C:\Program Files\Java\jdk-19\bin\jcmd.exe")
             if os.path.exists(p)), "jcmd")
HOME = os.path.join(os.path.expanduser("~"), "Zomboid")
CONSOLE = os.path.join(HOME, "console.txt")
ACK = os.path.join(HOME, "Lua", "zedmem_ack.txt")
MARK = re.compile(r"\[ZEDMEM\] ([A-Za-z0-9_.-]+)")


def game_pid():
    out = subprocess.run([JCMD, "-l"], capture_output=True, text=True, errors="replace").stdout
    for line in out.splitlines():
        if "zombie" in line.lower() or "MainScreenState" in line:
            return line.split()[0]
    # (the game's launcher exe may not show in jcmd -l: its PID from tasklist, as QA's watcher does)
    tl = subprocess.run(["tasklist", "/fo", "csv", "/nh"], capture_output=True, text=True, errors="replace").stdout
    for line in tl.splitlines():
        cells = [c.strip('"') for c in line.split('","')]
        if len(cells) > 1 and cells[0].lower().startswith("projectzomboid"):
            return cells[1]
    raise SystemExit("no running game found by jcmd -l:\n" + out)


def jcmd(pid, *args):
    return subprocess.run([JCMD, pid, *args], capture_output=True, text=True, errors="replace", timeout=600).stdout


def used_mb(heap_text):
    # ZGC: "ZHeap   used 1234M, capacity ..."; G1: "garbage-first heap   total 3145728K, used 1234567K"
    m = re.search(r"used\s+(\d+)([KMG])", heap_text)
    if not m:
        return None
    n, u = int(m.group(1)), m.group(2)
    return round(n / 1024 if u == "K" else n * 1024 if u == "G" else n, 1)


def measure(pid, outdir, n, name):
    os.makedirs(outdir, exist_ok=True)
    jcmd(pid, "GC.run")
    time.sleep(1)
    jcmd(pid, "GC.run")   # (a second pass: what the first freed late)
    heap = jcmd(pid, "GC.heap_info")
    hist = jcmd(pid, "GC.class_histogram")
    base = os.path.join(outdir, "%02d_%s" % (n, name))
    open(base + ".heap", "w", encoding="utf-8").write(heap)
    open(base + ".hist", "w", encoding="utf-8").write(hist)
    print("%02d %-28s %s MB used" % (n, name, used_mb(heap)), flush=True)


def watch(outdir):
    pid = game_pid()
    print("game pid", pid, "- watching", CONSOLE, flush=True)
    f = open(CONSOLE, encoding="utf-8", errors="replace")
    f.seek(0, 2)
    n = 0
    while True:
        line = f.readline()
        if not line:
            time.sleep(0.25)
            if subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower().find("projectzomboid") < 0:
                print("game closed", flush=True)
                return
            continue
        m = MARK.search(line)
        if not m:
            continue
        n += 1
        name = m.group(1)
        if name == "end":
            open(ACK, "w").write(name)
            print("end", flush=True)
            return
        measure(pid, outdir, n, name)
        open(ACK, "w").write(name)


def read_hist(p):
    rows = {}
    for line in open(p, encoding="utf-8", errors="replace"):
        m = re.match(r"\s*\d+:\s+(\d+)\s+(\d+)\s+(\S+)", line)
        if m:
            rows[m.group(3)] = (int(m.group(1)), int(m.group(2)))
    return rows


def diff(a, b, top=40):
    A, B = read_hist(a), read_hist(b)
    d = []
    for k in set(A) | set(B):
        ia, ba = A.get(k, (0, 0))
        ib, bb = B.get(k, (0, 0))
        d.append((bb - ba, ib - ia, k))
    d.sort(reverse=True)
    tot = sum(x[0] for x in d)
    print("total change %+.1f MB" % (tot / 1048576))
    print("%10s %10s  class" % ("MB", "count"))
    for db, di, k in d[:top]:
        print("%+10.1f %+10d  %s" % (db / 1048576, di, k))


def table(dirs):
    for d in dirs:
        print("==", d)
        for f in sorted(os.listdir(d)):
            if f.endswith(".heap"):
                print("  %-34s %8s MB" % (f[:-5], used_mb(open(os.path.join(d, f), encoding="utf-8").read())))


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a:
        print(__doc__); sys.exit(1)
    if a[0] == "watch":
        watch(a[1])
    elif a[0] == "now":
        measure(game_pid(), a[1], 0, a[2])
    elif a[0] == "diff":
        diff(a[1], a[2], int(a[3]) if len(a) > 3 else 40)
    elif a[0] == "table":
        table(a[1:])
    else:
        print(__doc__); sys.exit(1)
