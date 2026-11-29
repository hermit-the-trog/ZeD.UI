import sys, os, re, json, subprocess, time, urllib.request, html as H
# A set of Workshop items (one id a line) made ready for a -nosteam run: each item found in Steam's Workshop folder or
# steamcmd's (downloaded there when missing, steamcmd anonymous: Hermit's OK, Nov 28 2026), each mod folder's id and
# requirements read from its Build 42 mod.info (the highest 42.x folder not above the game's 42.22, else 42, else the
# root), each item's Workshop required items read from its page. Writes <out>.json and prints what is missing: a
# requirement no mod in the set provides drops a save's whole mod list on Build 42 (QA, Nov 28 2026).
IDS, OUT = sys.argv[1], sys.argv[2]
GAME = (42, 22)
ROOTS = [r"E:\Project Zomboid\SteamApps\workshop\content\108600", r"C:\steamcmd\steamapps\workshop\content\108600"]
STEAMCMD = r"C:\steamcmd\steamcmd.exe"
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)", "Accept-Language": "en-US,en;q=0.9"}


def where(wsid):
    for r in ROOTS:
        p = os.path.join(r, wsid, "mods")
        if os.path.isdir(p):
            return os.path.join(r, wsid)
    return None


def download(ids):
    if not ids:
        return
    args = [STEAMCMD, "+login", "anonymous"]
    for i in ids:
        args += ["+workshop_download_item", "108600", i]
    args += ["+quit"]
    subprocess.run(args, capture_output=True, text=True, timeout=1800)


def ver(name):
    m = re.match(r"^42(?:\.(\d+))?(?:\.\d+)?$", name)
    return (42, int(m.group(1) or 0)) if m else None


def modinfo(folder):
    best, bv = None, None
    for d in os.listdir(folder):
        v = ver(d)
        if v and v <= GAME and os.path.isfile(os.path.join(folder, d, "mod.info")) and (bv is None or v > bv):
            best, bv = os.path.join(folder, d, "mod.info"), v
    # (Nov 28 2026: some Build 42 mods keep their only mod.info under common/: Auto Loot, Better Auto Mechanics)
    for alt in ("mod.info", os.path.join("common", "mod.info")):
        if not best and os.path.isfile(os.path.join(folder, alt)):
            best = os.path.join(folder, alt)
    if not best:
        return None
    t = open(best, encoding="utf-8", errors="replace").read()
    g = lambda k: (re.search(r"^\s*%s\s*=\s*(.*?)\s*$" % k, t, re.M) or [None, None])[1]
    req = [r.strip().lstrip("\\") for r in (g("require") or "").split(",") if r.strip()]
    return {"id": g("id"), "name": g("name"), "require": req, "from": os.path.relpath(best, folder), "b42": bv is not None}


def page_requires(wsid):
    try:
        t = urllib.request.urlopen(urllib.request.Request("https://steamcommunity.com/sharedfiles/filedetails/?id=" + wsid, headers=UA), timeout=30).read().decode("utf-8", "replace")
    except Exception as e:
        return None, str(e)
    k = t.find('id="RequiredItems"')
    blk = t[k:k + 6000] if k >= 0 else ""
    out = []
    for m in re.finditer(r'filedetails/\?id=(\d+)[^>]*>\s*<div class="requiredItem">\s*(.*?)\s*</div>', blk, re.S):
        out.append({"id": m.group(1), "title": H.unescape(m.group(2)).strip()})
    tt = re.search(r'<div class="workshopItemTitle">(.*?)</div>', t, re.S)
    return out, (H.unescape(tt.group(1)).strip() if tt else None)


ids = [l.strip() for l in open(IDS, encoding="utf-8") if l.strip().isdigit()]
missing = [i for i in ids if not where(i)]
print("in the set:", len(ids), "| not on this machine, downloading:", len(missing), missing, flush=True)
download(missing)
items = []
for i in ids:
    root = where(i)
    rec = {"wsid": i, "root": root, "mods": []}
    if root:
        for d in sorted(os.listdir(os.path.join(root, "mods"))):
            mi = modinfo(os.path.join(root, "mods", d))
            if mi:
                mi["folder"] = d
                rec["mods"].append(mi)
    rec["page_requires"], rec["title"] = page_requires(i)
    time.sleep(1.0)
    items.append(rec)
provided = {m["id"] for r in items for m in r["mods"] if m["id"]}
set_ids = set(ids)
report = {"items": items, "missing_files": [r["wsid"] for r in items if not r["root"]], "unmet": [], "page_missing": [], "multi": []}
for r in items:
    if len(r["mods"]) > 1:
        report["multi"].append({"wsid": r["wsid"], "title": r["title"], "mods": [m["id"] for m in r["mods"]]})
    for m in r["mods"]:
        for q in m["require"]:
            if q not in provided:
                report["unmet"].append({"wsid": r["wsid"], "mod": m["id"], "requires": q})
    for p in (r["page_requires"] or []):
        if p["id"] not in set_ids:
            report["page_missing"].append({"wsid": r["wsid"], "title": r["title"], "needs": p})
json.dump(report, open(OUT + ".json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("files missing after download:", report["missing_files"])
print("items holding more than one mod (a choice which to turn on):", len(report["multi"]))
for x in report["multi"]:
    print("  ", x["wsid"], x["title"], x["mods"])
print("mod.info requirements nothing in the set provides:", len(report["unmet"]))
for x in report["unmet"]:
    print("  ", x)
print("Workshop required items not in the set:", len(report["page_missing"]))
for x in report["page_missing"]:
    print("  ", x["wsid"], x["title"], "needs", x["needs"]["id"], x["needs"]["title"])
