# ZeDUI/tools/qa/mac/mac_compare.py  (Dec 7 2026, QA on the Mac laptop)
# The Mac laptop's run reports (perf_mac_batch.sh) side by side as markdown tables, with the PC's Dec 6 4K numbers
# (perf292_batch.ps1: before / off / on / strong) beside them where asked. Reuses perf292_compare.py's readers.
#   python3 -I mac_compare.py <mac report folder> <name, e.g. mac or mac_stress> [<pc regression folder>]
import importlib.util
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("p292", here.parent / "perf292_compare.py")
src = (here.parent / "perf292_compare.py").read_text(encoding="utf-8")
# (take only the reader functions: the module runs its tables at import)
head = src.split("for size, label in SIZES:")[0].replace("folder, stamp = Path(sys.argv[1]), sys.argv[2]", "")
ns = {}
exec(compile(head, "perf292_compare.py", "exec"), ns)
frames, ui_ms, census, suite, micro, table, f1 = (ns[k] for k in ("frames", "ui_ms", "census", "suite", "micro", "table", "f1"))
SCENES = ns["SCENES"]

folder, name = Path(sys.argv[1]), sys.argv[2]
pc = Path(sys.argv[3]) if len(sys.argv) > 3 else None
MAC = ["before", "off", "lighter", "lightest"]
PC = [("before", "before"), ("off", "off"), ("on", "lighter"), ("strong", "lightest")]


def read(p):
    return p.read_text(encoding="utf-8", errors="replace") if p.exists() else ""


for kind in ["full", "lite"]:
    m = {v: read(folder / f"2026-12-07_{name}_{v}_{kind}.md") for v in MAC}
    have = [v for v in MAC if m[v]]
    if not have:
        continue
    fr = {v: frames(m[v]) for v in have}
    cols, rows = ["Scene"] + [f"Mac {v}" for v in have], []
    pcfr = {}
    if pc:
        for pv, label in PC:
            t = read(pc / f"2026-12-06_p292_{pv}_4k_{kind}.md")
            if t:
                pcfr[label] = frames(t)
        cols += [f"PC 4K {k}" for k in pcfr]
    cell = lambda d, s: f"{d[s][0]:.1f} ({d[s][1]:.0f} / {d[s][2]:.0f})" if s in d else ""
    for s in SCENES:
        rows.append([s] + [cell(fr[v], s) for v in have] + [cell(pcfr[k], s) for k in pcfr])
    table(f"#### {name}, {kind.capitalize()} style: average frame ms (p95 / worst)", cols, rows)
    if kind == "full":
        um = {v: ui_ms(m[v]) for v in have}
        table(f"#### {name}: ZeD's UI ms a frame (PROF sumPreRender; the HUD: UIE sum)", ["Scene"] + have,
              [[s] + [f1(um[v].get(s)) for v in have] for s in SCENES])
        ce = {v: census(m[v]) for v in have}
        table(f"#### {name}: draw calls a frame (CEN, LEAN + ISUIElement)", ["Scene"] + have,
              [[s] + [f1(ce[v].get(s)) for v in have] for s in SCENES])
        su = {v: suite(m[v]) for v in have}
        keys = list(dict.fromkeys(k for v in have for k in su[v]))
        if keys:
            table(f"#### {name}: suite_perf ms a tick", ["Tab"] + have,
                  [[k] + [f"{su[v][k]:.2f}" if k in su[v] else "" for v in have] for k in keys])
        mi = {v: micro(m[v]) for v in have}
        mk = ["rect java", "text java", "rect wrapper", "text wrapper", "text lean (ZeD classes)", "Text.width", "ZeD.tr"]
        if any(mi[v] for v in have):
            table(f"#### {name}: perf_micro us a call", ["Call"] + have,
                  [[k] + [f"{mi[v][k]:.2f}" if k in mi[v] else "" for v in have] for k in mk])
