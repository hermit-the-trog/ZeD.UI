import sys, os, re, json, glob
# What ZeD supports and what QA has tested, keyed by Workshop id. Writes ours.json.
out_dir = sys.argv[1]
REPO = os.path.expandvars(r"%USERPROFILE%\Zomboid\mods\ZeD-UI")
WS = r"E:\Project Zomboid\SteamApps\workshop\content\108600"
QA = os.path.join(REPO, "ZeDUI", "tools", "qa")


def read(p):
    try:
        return open(p, encoding="utf-8", errors="replace").read()
    except Exception:
        return ""


# 1. installed Workshop items: Workshop id -> mod ids (every mod.info under it, 42/ and common)
ws_mods, mod_ws = {}, {}
for wsid in os.listdir(WS):
    ids = set()
    for mi in glob.glob(os.path.join(WS, wsid, "mods", "*", "**", "mod.info"), recursive=True):
        m = re.search(r"^\s*id\s*=\s*(.+?)\s*$", read(mi), re.M)
        if m:
            ids.add(m.group(1).strip())
    ws_mods[wsid] = sorted(ids)
    for i in ids:
        mod_ws.setdefault(i, set()).add(wsid)

# 2. ZeD's mod-support files: the Workshop ids each names
support = {}
for f in glob.glob(os.path.join(REPO, "42", "media", "lua", "client", "ZeD", "ModSupport", "*.lua")):
    name = os.path.splitext(os.path.basename(f))[0]
    for wsid in set(re.findall(r"\b(2\d{8,9}|3\d{9})\b", read(f))):
        support.setdefault(wsid, []).append(name)
    # (a file that names only mod ids: map them through the installed items)
    for mid in set(re.findall(r'"([A-Za-z0-9_\-\.]+)"', read(f))):
        for wsid in mod_ws.get(mid, ()):
            if name not in support.get(wsid, []):
                support.setdefault(wsid, []).append(name)

# 3. QA's lists: every *_mods.txt and mods list file names mod ids (one a line)
tested = {}
for f in glob.glob(os.path.join(QA, "*mods*.txt")) + glob.glob(os.path.join(QA, "archive", "*mods*.txt")):
    lst = os.path.basename(f)
    for line in read(f).splitlines():
        mid = line.strip().strip(",")
        if not mid or mid.startswith("#") or " " in mid:
            continue
        for wsid in mod_ws.get(mid, ()):
            tested.setdefault(wsid, set()).add(lst)

# 4. compat reports that name Workshop ids or mod ids (COMPAT_*.md)
reports = {}
for f in glob.glob(os.path.join(REPO, "ZeDUI", "qa", "COMPAT_*.md")):
    t = read(f)
    for wsid in set(re.findall(r"\b(2\d{8,9}|3\d{9})\b", t)):
        reports.setdefault(wsid, set()).add(os.path.basename(f))

out = {
    "installed": len(ws_mods),
    "ws_mods": ws_mods,
    "support": support,
    "tested": {k: sorted(v) for k, v in tested.items()},
    "reports": {k: sorted(v) for k, v in reports.items()},
}
json.dump(out, open(os.path.join(out_dir, "ours.json"), "w", encoding="utf-8"), indent=0)
print("installed Workshop items:", len(ws_mods))
print("ZeD mod-support files cover:", len(support), "Workshop items")
print("in QA's test lists:", len(tested), "Workshop items")
print("named in COMPAT reports:", len(reports))
