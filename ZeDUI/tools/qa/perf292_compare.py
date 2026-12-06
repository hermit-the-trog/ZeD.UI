# ZeDUI/tools/qa/perf292_compare.py  (Dec 6 2026, QA; punch 292): the numbers of perf292_batch.ps1's reports side by
# side as markdown tables: perf_now's FRAME (avg / p95 / worst), PROF sumPreRender (UI ms a frame), CEN draw calls a
# frame; suite_perf's ms a tick; perf_micro's text and rect costs. Run:
#   python -I ZeDUI/tools/qa/perf292_compare.py <regression folder> <stamp, e.g. 2026-12-06>
import re
import sys
from pathlib import Path

folder, stamp = Path(sys.argv[1]), sys.argv[2]
VARIANTS = ["before", "off", "on", "strong"]
SIZES = [("4k", "4K"), ("deck", "1280x800")]
SCENES = ["hud", "pair_loot", "card", "maps", "craft", "health", "skills", "equip"]


def read(v, size, kind):
    p = folder / f"{stamp}_p292_{v}_{size}_{kind}.md"
    return p.read_text(encoding="utf-8", errors="replace") if p.exists() else ""


def frames(t):
    out = {}
    for m in re.finditer(r"FRAME\|(\w+)\|frames=\d+\|avgMs=([\d.]+)\|p95=([\d.]+)\|worst=([\d.]+)", t):
        out[m.group(1)] = (float(m.group(2)), float(m.group(3)), float(m.group(4)))
    return out


def ui_ms(t):
    out = {}
    for m in re.finditer(r"PROF\|(\w+)\|frames=\d+\|frameMs=[\d.]+\|sumPreRender=([\d.]+)", t):
        out[m.group(1)] = float(m.group(2))
    m = re.search(r"UIE\|hud\|.*?sum=([\d.]+) ms/frame", t)
    if m:
        out["hud"] = float(m.group(1))
    return out


def census(t):
    out = {}
    for m in re.finditer(r"CEN\|(\w+)\|frames=\d+\|LEAN draw calls per frame=([\d.]+)\|ISUIElement draw calls per frame=([\d.]+)", t):
        out[m.group(1)] = float(m.group(2)) + float(m.group(3))
    return out


def suite(t):
    return {f"{m.group(1)} {m.group(2)}": float(m.group(3))
            for m in re.finditer(r"ZEDQA perf (char|world) (\w+) avg=([\d.]+)ms/tick", t)}


def micro(t):
    return {m.group(1): float(m.group(2)) for m in re.finditer(r"MIC\|([^|]+)\|([\d.]+) us per call", t)}


def table(title, head, rows):
    print(f"\n{title}\n")
    print("| " + " | ".join(head) + " |")
    print("|" + "---|" * len(head))
    for r in rows:
        print("| " + " | ".join(r) + " |")


def f1(x):
    return "" if x is None else f"{x:.1f}"


for size, label in SIZES:
    for kind in ["full", "lite"]:
        data = {v: read(v, size, kind) for v in VARIANTS}
        if not any(data.values()):
            continue
        fr = {v: frames(data[v]) for v in VARIANTS}
        table(f"#### {label}, {kind.capitalize()} style: average frame ms (p95 / worst)",
              ["Scene"] + VARIANTS,
              [[s] + [(f"{fr[v][s][0]:.1f} ({fr[v][s][1]:.0f} / {fr[v][s][2]:.0f})" if s in fr[v] else "") for v in VARIANTS]
               for s in SCENES])
        if kind == "full":
            um = {v: ui_ms(data[v]) for v in VARIANTS}
            table(f"#### {label}: ZeD's UI ms a frame (PROF sumPreRender; the HUD: UIE sum)",
                  ["Scene"] + VARIANTS, [[s] + [f1(um[v].get(s)) for v in VARIANTS] for s in SCENES])
            ce = {v: census(data[v]) for v in VARIANTS}
            table(f"#### {label}: draw calls a frame (CEN, LEAN + ISUIElement)",
                  ["Scene"] + VARIANTS, [[s] + [f1(ce[v].get(s)) for v in VARIANTS] for s in SCENES])
            su = {v: suite(data[v]) for v in VARIANTS}
            keys = list(dict.fromkeys(k for v in VARIANTS for k in su[v]))
            table(f"#### {label}: suite_perf ms a tick", ["Tab"] + VARIANTS,
                  [[k] + [f"{su[v][k]:.2f}" if k in su[v] else "" for v in VARIANTS] for k in keys])
            mi = {v: micro(data[v]) for v in VARIANTS}
            mk = ["rect java", "text java", "rect wrapper", "text wrapper", "text lean (ZeD classes)", "Text.width", "ZeD.tr"]
            table(f"#### {label}: perf_micro us a call", ["Call"] + VARIANTS,
                  [[k] + [f"{mi[v][k]:.2f}" if k in mi[v] else "" for v in VARIANTS] for k in mk])
