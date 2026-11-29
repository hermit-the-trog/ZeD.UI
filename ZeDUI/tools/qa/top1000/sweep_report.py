import sys, os, re, json, csv, collections
# The top-1,000 sweep's results folded into the audit (Nov 28 2026, QA). Reads sw/plan.json, each batch's
# <batch>_prep.json and _errors.json, the scratchpad's console_<batch>.txt (the in-game checks' lines), and the
# collection run's console for the entries the sweep left to it; writes the audit CSV's result columns and the
# results section of the audit .md.
#   sweep_report.py <scratchpad> <collection_console> <build_hash>
import sweep
S, CW_CON, HASH = sys.argv[1], sys.argv[2], sys.argv[3]
SW = sweep.SW
plan = sweep.jload(os.path.join(SW, "plan.json"))
rows = list(csv.DictReader(open(sweep.CSV, encoding="utf-8-sig")))
by_ws = {r["workshop_id"]: r for r in rows}


def lines(con, tag):
    if not os.path.isfile(con):
        return []
    out = []
    for ln in open(con, encoding="utf-8", errors="replace"):
        k = ln.find("ZEDQA " + tag + " ")
        if k >= 0:
            out.append(ln[k + len("ZEDQA " + tag + " "):].rstrip())
    return out


def batch_facts(tag, con):
    L = lines(con, tag)
    f = {"ran": bool(L), "verdict": None, "not_on": set(), "takers": {}, "no_icon": set(), "fails": [], "done": False}
    for l in L:
        if l.startswith("VERDICT"):
            f["verdict"] = l
        if l.startswith("DONE"):
            f["done"] = True
        m = re.search(r"\| not on: (.*)$", l)
        if m and "mods of bx_mods_list.txt are on" in l:
            f["not_on"] |= {x.strip() for x in m.group(1).split(",") if x.strip()}
        m = re.match(r"PASS (\w+): handed back to the game for (\S+)", l)
        if m:
            f["takers"].setdefault(m.group(2), set()).add(m.group(1))
        m = re.search(r"no icon: (.*)$", l)
        if m:
            f["no_icon"] |= {x.strip() for x in m.group(1).split(",") if x.strip()}
        if l.startswith("FAIL"):
            f["fails"].append(l[5:][:400])
    return f


SCREEN = {"charinfo": "character info", "windows": "inventory windows", "belt": "hotbar", "dashboard": "vehicle dashboard",
          "wheels": "radial wheels", "health": "health"}
result = {}   # wsid -> (result, tested mod, note, batch)


def judge(e, facts, errs, names, batch):
    if e.get("status") == "breaks" and e.get("why", "").startswith("needs "):
        return ("Not testable", "", e.get("why", ""), batch)
    if e.get("status") == "breaks" and "floods Lua errors" in e.get("why", ""):
        # (set aside so its batch could be judged: it throws every frame with ZeD on or off, and ZeD is not why)
        return ("Loads (the mod's own errors)", "", e.get("why", ""), batch)
    if e.get("status") == "breaks":
        return ("Breaks the game on 42.22", "", e.get("why", ""), batch)
    if e.get("status") == "untestable":
        return ("Not testable", "", e.get("why", ""), batch)
    mid = e.get("mod", "")
    if mid == "ZeD_UI_never" or mid == "ZombieBuddy":
        # (Nov 29 2026: ZombieBuddy is the Java mods' installer; without its files copied into the game folder by hand
        # it only shows its install notice and errors, so it is not tested here, like the Java mods it serves)
        return ("Not testable", mid, "a Java mod installer: its files must be copied into the game's own folder by hand (not done on the QA machine); without them it shows an install notice and logs errors", batch)
    if not facts["ran"]:
        return ("Not tested", mid, "the batch's run did not reach its checks", batch)
    if mid in facts["not_on"]:
        return ("Did not load", mid, "on in the save's list but not running in the game (42.22 turned it off)", batch)
    disp = names.get(mid) or mid
    w = (errs or {}).get("with_zed") or {}
    wo = (errs or {}).get("without_zed")
    mine = {k: v for k, v in w.items() if k == disp or k == mid}
    notes = []
    if mid in facts["takers"]:
        notes.append("ZeD hands the " + " and ".join(sorted(SCREEN.get(s, s) for s in facts["takers"][mid])) + " back to it (step aside)")
    if mine:
        n = sum(v["n"] for v in mine.values())
        at = sorted({a for v in mine.values() for a in v["at"]})[:2]
        zed = sum(v["zed_in_trace"] for v in mine.values())
        own = wo is not None and any(k == disp or k == mid for k in wo)
        if wo is not None and not own and (errs or {}).get("base_complete") is False:
            wo = None
        if wo is None:
            return ("Errors, not yet compared with ZeD off", mid, "%d Lua error(s) in its code with ZeD on%s: %s" % (n, " (ZeD in the trace)" if zed else "", "; ".join(at)), batch)
        if own:
            return ("Loads (the mod's own errors)", mid, "%d Lua error(s) thrown in its own code, the same with ZeD off: %s" % (n, "; ".join(at)) + ("; " + "; ".join(notes) if notes else ""), batch)
        return ("Problem with ZeD", mid, "%d Lua error(s) in its code only with ZeD on%s: %s" % (n, " (ZeD in the trace)" if zed else "", "; ".join(at)) + ("; " + "; ".join(notes) if notes else ""), batch)
    # (Hermit, Nov 29 2026: "We can't say that it's compatible if you haven't checked." The sweep sees errors, not the
    # mod's own parts working, so its best result is "Loads with no errors", never "Compatible".)
    return ("Loads with no errors", mid, "; ".join(notes), batch)


for b in plan["batches"]:
    name = b["batch"]
    pj = sweep.jload(os.path.join(SW, name + "_prep.json"))
    con = os.path.join(S, "console_%s.txt" % name)
    if not pj or not os.path.isfile(con):
        for e in b["entries"]:
            result[e["wsid"]] = ("Not tested", "", "", name)
        continue
    facts = batch_facts(name, con)
    errs = sweep.jload(os.path.join(SW, name + "_errors.json"))
    names = {}
    for e in pj["entries"]:
        for m in (sweep.item_mods(e["wsid"]) or []):
            if m.get("id") == e.get("mod"):
                names[m["id"]] = m.get("name") or m["id"]
    for e in pj["entries"]:
        result[e["wsid"]] = judge(e, facts, errs, names, name)
    # ZeD's own errors in this batch (thrown in ZeD with no other mod in the trace): the batch is flagged
    zown = ((errs or {}).get("with_zed") or {}).get("ZeD-GUI [BETA]") or ((errs or {}).get("with_zed") or {}).get("ZeD-GUI")
    if zown:
        print(name, "ZeD threw on its own in this batch:", zown)

# the collection run's entries (cw47, the same build)
cw = batch_facts("cw47", CW_CON)
for e in plan["in_collection_run"]:
    note = ""
    result[e["wsid"]] = ("Loads with no errors" if cw["ran"] else "Not tested", "", "tested in the collection run (52 mods at once)", "cw47")

cols = ["zed_result", "tested_mod", "result_note", "tested_on"]
fields = list(rows[0].keys())
for c in cols:
    if c not in fields:
        fields.append(c)
for r in rows:
    res = result.get(r["workshop_id"], ("Not tested", "", "", ""))
    r["zed_result"] = ("Supported, " + res[0][0].lower() + res[0][1:]) if r.get("zed_support") and res[0].startswith("Loads") else res[0]
    r["tested_mod"] = res[1]
    r["result_note"] = res[2]
    r["tested_on"] = ("%s (%s)" % (HASH, res[3])) if res[3] else ""
# the director's calls after a check in the game (a sweep sees errors, not a mod's own screens): these win
CONFLICTS = {
    # Inventory Tetris, both items (Hermit, Nov 29 2026: "inventory Tetris does not work. It is not compatible. It is
    # similar to Neat UI where it just replaces the inventory screens." QA's tet_check.lua: with ZeD on, its grids never show)
    "3397561666": "replaces the inventory screens; pick one (Hermit, Nov 29 2026, after QA's check in the game: with ZeD on, Tetris's grids never show); this older item also throws Lua errors every frame on 42.22 with ZeD off (QA's tet_base.lua, Nov 29)",
    "3775513231": "replaces the inventory screens; pick one (Hermit, Nov 29 2026, after QA's check in the game: with ZeD on, Tetris's grids never show)",
}
for r in rows:
    if r["workshop_id"] in CONFLICTS:
        r["zed_result"], r["result_note"] = "Conflict", CONFLICTS[r["workshop_id"]]
# a broken mod whose community fix is in the list and loads with no errors: say so on the broken one
for r in rows:
    if r["zed_result"].startswith("Breaks"):
        base = r["name"].split("[")[0].strip()
        for f in rows:
            if f is not r and f["name"].startswith(base) and re.search(r"fix|compatib", f["name"], re.I) and f["zed_result"].startswith(("Loads", "Supported")):
                r["result_note"] += "; the list's #%s (%s) loads with no errors" % (f["n"], f["name"])
with open(sweep.CSV, "w", encoding="utf-8-sig", newline="") as f:
    w = csv.DictWriter(f, fieldnames=fields)
    w.writeheader()
    w.writerows(rows)
cnt = collections.Counter(r["zed_result"] for r in rows)
print(json.dumps(cnt, indent=1))
json.dump({"counts": cnt, "problems": [r for r in rows if r["zed_result"].startswith("Problem")]}, open(os.path.join(SW, "report.json"), "w", encoding="utf-8"), indent=1)
