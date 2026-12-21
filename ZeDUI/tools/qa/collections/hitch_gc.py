"""hitch_gc.py <run folder>: for each slow frame of look_hitch whose time went past the game's events (">end"), what Java's own record (gc.log) says in that window."""
import sys, re, os, datetime
d = sys.argv[1]
lok = [l.split("ZEDQA lok ", 1)[1].rstrip() for l in open(os.path.join(d, "console.txt"), encoding="utf-8", errors="replace") if "ZEDQA lok " in l]
t0 = int(next(l for l in lok if l.startswith("T0 ")).split()[1])
gc = []
for l in open(os.path.join(d, "gc.log"), encoding="utf-8", errors="replace"):
    m = re.match(r"\[(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3})([+-]\d{4})\]\[([\d.]+)s\]\[([^\]]*)\] (.*)", l)
    if m:
        ts = datetime.datetime.strptime(m.group(1) + m.group(2), "%Y-%m-%dT%H:%M:%S.%f%z").timestamp() * 1000
        gc.append((ts, m.group(4).strip(), m.group(5).rstrip()))
want = sys.argv[2] if len(sys.argv) > 2 else ">end"
for l in lok:
    m = re.match(r"HIT (\w+) (.*?) \| (\d+) ms \| T\+(\d+) \| at (.*?) \|.*?gaps: (.*?) \|", l)
    if not m or want not in m.group(6):
        continue
    end = t0 + int(m.group(4)); start = end - int(m.group(3))
    print("== %s %s | %s ms | %s | %s" % (m.group(1), m.group(2), m.group(3), m.group(5), m.group(6)))
    for ts, tag, txt in gc:
        if start - 150 <= ts <= end + 150 and ("safepoint" in tag or "Pause" in txt or "Stall" in txt and not txt.rstrip().endswith("0") or "Relocation Stall" in txt or "Collection" in txt):
            print("   %+5d ms [%s] %s" % (ts - start, tag, txt[:170]))
