"""drops.py <a run's folder> [--all] [--long N]: what the drop catcher (frame_watch.lua, whole_run.py --watch) wrote down.

A drop: a second in which the game drew 90 frames or fewer of its 120 (Hermit, Dec 22 2026: "catch drops over 30 frames").
Counts them by the test script they fell in and by what took the time, then lists them. Seconds in which a test took a
picture are counted apart: a picture at 4K stops the game for about a second, and no player takes one.
  --all     every drop, not the worst forty
  --long N  the longest single frames too (N of them)
"""
import collections
import os
import re
import sys

d = os.path.expanduser(sys.argv[1])
ALL = "--all" in sys.argv
LONG = int(sys.argv[sys.argv.index("--long") + 1]) if "--long" in sys.argv else 25
src = os.path.join(d, "console.txt")
lines = [l.split("ZEDQA fw ", 1)[1].rstrip("\n").rstrip("\r") for l in open(src, encoding="utf-8", errors="replace").read().replace("\0", "").split("\n") if "ZEDQA fw " in l]
start = next((int(re.search(r"T\+(\d+)", l).group(1)) for l in lines if l.startswith("the game starts")), 0)
beats, drops, longs = [], [], []
for l in lines:
    f = [x.strip() for x in l.split(" | ")]
    m = re.match(r"(\w+) T\+(\d+)", l)
    if not m:
        continue
    t = int(m.group(2))
    if m.group(1) == "BEAT":
        beats.append((t, int(re.search(r"(\d+) s", l).group(1)), int(re.search(r"fps (\d+)", l).group(1)), int(re.search(r"lowest second (\d+)", l).group(1)), int(re.search(r"redraws (\d+)", l).group(1))))
    elif m.group(1) == "DROP":
        g = dict((k, v) for k, v in (re.match(r"(fps|slowest|pictures|squares|second:|worst:|at|redraws) ?(.*)", x).groups() for x in f if re.match(r"(fps|slowest|pictures|squares|second:|worst:|at|redraws) ?(.*)", x)))
        drops.append(dict(t=t, fps=int(g["fps"]), slow=int(g["slowest"]), pics=int(g.get("pictures", 0)), sq=int(g.get("squares", 0)), sec=g.get("second:", ""), worst=g.get("worst:", ""), at=g.get("at", "")))
    elif m.group(1) == "LONG":
        ms = int(re.search(r"\| (\d+) ms", l).group(1))
        longs.append((ms, t, f[1], f[-1]))
game = [b for b in beats if b[0] > start]
secs = sum(b[1] for b in game)
print("the game started at T+%d; %d seconds counted since, %d frames a second on the whole, the interface redrawn %d times a second" % (
    start, secs, sum(b[2] * b[1] for b in game) / max(1, secs), sum(b[4] * b[1] for b in game) / max(1, secs)))
inn = [x for x in drops if x["t"] > start + 3000]
pic = [x for x in inn if x["pics"]]
play = [x for x in inn if not x["pics"]]
print("seconds of 90 frames or fewer: %d (%d with a picture taken, %d without)" % (len(inn), len(pic), len(play)))
print("single frames of 34 ms and over: %d (%d with a picture)" % (len([x for x in longs if x[1] > start + 3000]), len([x for x in longs if x[1] > start + 3000 and "picture" in x[2]])))


def tag(x):       # (look_drops.lua says its scene: "lok AT <scene> / <step>")
    m = re.match(r"(\w+) AT ([^/]+?)(?: /| \+)", x["at"])
    return m.group(1) + ": " + m.group(2) if m else x["at"].split(" ")[0]


print("\nwithout a picture, by script:")
for k, v in collections.Counter(tag(x) for x in play).most_common():
    print("  %3d  %s" % (v, k))
cause = collections.Counter()
for x in play:
    for k, ms in re.findall(r"([^,]+?) (\d+)(?:, |$)", x["sec"]):
        cause[k.strip()] += int(ms)
print("\nwhat the time of those seconds went to, all together (ms; what is not named is the game's own Java):")
for k, v in cause.most_common(40):
    print("  %6d  %s" % (v, k))
print("\nthe drops, worst first:")
for x in sorted(play, key=lambda x: x["fps"])[: None if ALL else 40]:
    print("  T+%-7d %3d fps, slowest %4d ms%s | at %s\n        second: %s\n        worst:  %s" % (x["t"], x["fps"], x["slow"], ", squares %d" % x["sq"] if x["sq"] else "", x["at"][:130], x["sec"][:330], x["worst"][:420]))
print("\nthe longest frames without a picture:")
for ms, t, what, at in sorted([x for x in longs if x[1] > start + 3000 and "picture" not in x[2]], reverse=True)[:LONG]:
    print("  T+%-7d %s | %s" % (t, what[:330], at[:120]))
