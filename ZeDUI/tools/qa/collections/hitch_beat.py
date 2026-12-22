"""hitch_beat.py <run folder>: the stops look_beat.lua (or look_hitch.lua) wrote, beside what Windows was doing then.
  console.txt     the BEAT lines, or look_hitch's HIT lines whose time went past the game's events (">end")
  perf.csv        Windows' counters once a second (whole_run.py --perf): the System process and the busiest others
  poke.log        beat_poke.ps1's askings, when there
  wmi_starts.txt  Windows' record of its hardware providers starting (wmi_starts.ps1 writes it after the run)
For each stop: what started or was asked in the 1.5 s before it. For each asking and each start: the stop that followed."""
import sys, re, os, csv, datetime
d = sys.argv[1]
def hms(ms): return datetime.datetime.fromtimestamp(ms / 1000).strftime("%H:%M:%S.%f")[:-3]
lok = [l.split("ZEDQA lok ", 1)[1].rstrip() for l in open(os.path.join(d, "console.txt"), encoding="utf-8", errors="replace") if "ZEDQA lok " in l]
t0 = int(next(l for l in lok if l.startswith("T0 ")).split()[1])
stops, span = [], [t0, t0]
for l in lok:
    m = re.match(r"BEAT (.*?) \| (\d+) ms \| T\+(\d+) \| gaps: (.*)", l)
    if m:
        stops.append((t0 + int(m.group(3)) - int(m.group(2)), int(m.group(2)), m.group(1), m.group(4)))
        continue
    m = re.match(r"HIT (\w+) (.*?) \| (\d+) ms \| T\+(\d+) \| at (.*?) \|.*?gaps: (.*?)(?: \||$)", l)
    if m:
        span[1] = max(span[1], t0 + int(m.group(4)))
        e = re.search(r">end (\d+)", m.group(6))
        if e and int(e.group(1)) >= 100:
            stops.append((t0 + int(m.group(4)) - int(m.group(3)), int(m.group(3)), m.group(2) + ", " + m.group(5), m.group(6)))
    m = re.match(r"PART .* (?:starts|ends) T\+(\d+)", l)
    if m:
        span[1] = max(span[1], t0 + int(m.group(1)))
stops.sort()
marks = []      # (ms, what)
f = os.path.join(d, "poke.log")
if os.path.isfile(f):
    for l in open(f, encoding="utf-8-sig", errors="replace"):
        m = re.match(r"POKE (\d+) (\d+) \| (.*)", l.strip())
        if m:
            marks.append((int(m.group(1)), "asked: %s (%d ms)" % (m.group(3), int(m.group(2)) - int(m.group(1)))))
f = os.path.join(d, "wmi_starts.txt")
if os.path.isfile(f):
    for l in open(f, encoding="utf-8-sig", errors="replace"):
        m = re.match(r"(\d+) (.*)", l.strip())
        if m:
            marks.append((int(m.group(1)), "Windows started its provider: " + m.group(2)))
marks = sorted(x for x in marks if span[0] - 2000 <= x[0] <= span[1] + 2000)
perf = []
f = os.path.join(d, "perf.csv")
if os.path.isfile(f):
    rows = list(csv.reader(open(f, encoding="utf-8", errors="replace")))
    hdr = [re.sub(r"^\\\\[^\\]+\\", "", h) for h in rows[0]]
    cpu = [i for i, h in enumerate(hdr) if h.startswith("Process(") and "% Processor" in h and "Idle" not in h and "_Total" not in h]
    for r in rows[1:]:
        if len(r) != len(hdr):
            continue
        try:
            ts = datetime.datetime.strptime(r[0], "%m/%d/%Y %H:%M:%S.%f").timestamp() * 1000
        except ValueError:
            continue
        v = {}
        for i in cpu:
            try:
                v[hdr[i][8:hdr[i].index(")")]] = float(r[i])
            except ValueError:
                pass
        perf.append((ts, v))
def busy(ms):
    # the counters' second that holds this moment (a row is the second before its time)
    for ts, v in perf:
        if ts - 1050 <= ms <= ts:
            top = sorted(((x, n) for n, x in v.items() if not n.startswith("ProjectZomboid") and not n.startswith("typeperf")), reverse=True)[:3]
            return "System %d%%; busiest: %s" % (v.get("System", 0), ", ".join("%s %d%%" % (n, x) for x, n in top))
    return ""
print("%s: the watch ran %s to %s (%d s), %d stops of 100 ms and over" % (os.path.basename(os.path.normpath(d)), hms(span[0]), hms(span[1]), (span[1] - span[0]) / 1000, len(stops)))
print("\nEach stop, and what came in the 1.5 s before it:")
for s, dur, where, gaps in stops:
    near = ["%s, %d ms before" % (w, s - t) for t, w in marks if -200 <= s - t <= 1500]
    print("  %s  %4d ms  %-34s | %s | %s" % (hms(s), dur, where[:34], "; ".join(near) or "nothing recorded", busy(s + dur / 2)))
if marks:
    print("\nEach asking and each provider start, and the stop that followed within 1.5 s:")
    for t, w in marks:
        hit = [(s, dur) for s, dur, _, _ in stops if -200 <= s - t <= 1500]
        print("  %s  %-70s | %s | %s" % (hms(t), w[:70], ("a stop of %d ms, %d ms after" % (hit[0][1], hit[0][0] - t)) if hit else "no stop", busy(t + 500)))
