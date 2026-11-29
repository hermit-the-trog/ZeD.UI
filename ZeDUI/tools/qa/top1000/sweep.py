import sys, os, re, json, csv, subprocess, time, urllib.request, html as H
# The top-1,000 sweep (Nov 28 2026, QA; Hermit: "if I woke up in the morning and everything was all QA'd and the list
# was accurate for which is compatible and which is supported, I would be delighted"). Every entry of the audit's CSV
# not in the "Works best with ZeD-GUI" collection run, in batches, each batch on at once with ZeD last, in game
# (bx_mods.lua's checks, generated per batch); a batch whose run logged Lua errors runs again with ZeD OFF
# (sw_base.lua) so a mod's own error is told from ZeD's. Steamcmd anonymous for what is not on this machine (Hermit's
# OK, Nov 28 2026); E:'s Workshop folder (the director's subscriptions) is only ever read.
#   sweep.py plan                 -> sw/plan.json (batches of the CSV's entries, most subscribed first)
#   sweep.py prep <batch>         -> downloads, picks each item's mod, its requirements, writes sw/<batch>* files
#   sweep.py parse <batch> <console> [base_console]  -> sw/<batch>_result.json (per mod: on, errors, ZeD in trace)
#   sweep.py clean <batch>        -> deletes the batch's steamcmd downloads (not requirements other batches use)
QA = os.path.expandvars(r"%USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa")
SW = os.path.join(QA, "sw")
CSV = os.path.expandvars(r"%USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\qa\audits\2026-11-28_top1000_b42.csv")
E_WS = r"E:\Project Zomboid\SteamApps\workshop\content\108600"
C_WS = r"C:\steamcmd\steamapps\workshop\content\108600"
ROOTS = [E_WS, C_WS]
STEAMCMD = r"C:\steamcmd\steamcmd.exe"
GAME = 22
BATCH = 45
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)", "Accept-Language": "en-US,en;q=0.9"}
os.makedirs(SW, exist_ok=True)


def jload(p, d=None):
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return d


def jsave(p, o):
    json.dump(o, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


def where(wsid):
    for r in ROOTS:
        if os.path.isdir(os.path.join(r, wsid, "mods")):
            return r
    return None


def modinfo(folder):
    """The mod.info Build 42.22 reads: the highest 42.x folder not above 42.22, else common/, else none (B41 only)."""
    best, bv, above = None, None, False
    try:
        subs = os.listdir(folder)
    except Exception:
        return None
    for d in subs:
        m = re.match(r"^42(?:\.(\d+))?(?:\.\d+)?$", d)
        if m and os.path.isfile(os.path.join(folder, d, "mod.info")):
            v = int(m.group(1) or 0)
            if v > GAME:
                above = True
                continue
            if bv is None or v > bv:
                best, bv = os.path.join(folder, d, "mod.info"), v
    kind = "42" if best else None
    if not best and os.path.isfile(os.path.join(folder, "common", "mod.info")):
        best, kind = os.path.join(folder, "common", "mod.info"), "common"
    if not best:
        has_root = os.path.isfile(os.path.join(folder, "mod.info"))
        return {"id": None, "b42": False, "why": ("only for a newer 42 than 42.22" if above else ("Build 41 files only" if has_root else "no mod.info"))}
    t = open(best, encoding="utf-8", errors="replace").read()
    g = lambda k: (re.search(r"^\s*%s\s*=\s*(.*?)\s*$" % k, t, re.M) or [None, None])[1]
    # (Nov 29 2026: P.A.R.C gives each requirement its own require= line; the game reads them all)
    allof = lambda k: ",".join(re.findall(r"^\s*%s\s*=\s*(.*?)\s*$" % k, t, re.M))
    req = [r.strip().lstrip("\\") for r in re.split(r"[,;]", allof("require")) if r.strip().lstrip("\\")]
    inc = [r.strip().lstrip("\\") for r in re.split(r"[,;]", allof("incompatible")) if r.strip().lstrip("\\")]
    rec = {"id": (g("id") or "").strip(), "name": (g("name") or "").strip(), "require": req, "incompatible": inc, "b42": True, "from": kind}
    # (Nov 28 2026: Project Viewpoint's versionMax=42.21 made 42.22's save loader drop sw02's whole list; the main menu
    # skips such a mod quietly) the game's own version limits, and Java mods (ZombieBuddy's installer, not done here)
    def v(s):
        m = re.match(r"^\s*(\d+)(?:\.(\d+))?", s or "")
        return (int(m.group(1)), int(m.group(2) or 0)) if m else None
    lo, hi = v(g("versionMin")), v(g("versionMax"))
    if (lo is not None and lo > (42, GAME)) or (hi is not None and hi < (42, GAME)):
        rec["b42"] = False
        rec["why"] = "not for 42.22 (its mod.info: versionMin %s, versionMax %s)" % (g("versionMin") or "-", g("versionMax") or "-")
    if g("javaJarFile") or rec["id"] == "ZombieBuddy":
        rec["java"] = True
    return rec


def item_mods(wsid):
    r = where(wsid)
    if not r:
        return None
    out = []
    p = os.path.join(r, wsid, "mods")
    for d in sorted(os.listdir(p)):
        mi = modinfo(os.path.join(p, d))
        if mi:
            mi["folder"] = d
            out.append(mi)
    return out


def download(ids, log=None):
    ids = [i for i in ids if not where(i)]
    for k in range(0, len(ids), 20):
        part = ids[k:k + 20]
        args = [STEAMCMD, "+login", "anonymous"]
        for i in part:
            args += ["+workshop_download_item", "108600", i]
        args += ["+quit"]
        try:
            r = subprocess.run(args, capture_output=True, text=True, timeout=3600)
            if log is not None:
                for ln in (r.stdout or "").splitlines():
                    if "ERROR" in ln or "Success" in ln:
                        log.append(ln.strip())
        except Exception as e:
            if log is not None:
                log.append("steamcmd: " + str(e))


def page(wsid):
    cache = os.path.join(SW, "pages")
    os.makedirs(cache, exist_ok=True)
    cp = os.path.join(cache, wsid + ".json")
    c = jload(cp)
    if c is not None:
        return c
    try:
        t = urllib.request.urlopen(urllib.request.Request("https://steamcommunity.com/sharedfiles/filedetails/?id=" + wsid, headers=UA), timeout=30).read().decode("utf-8", "replace")
    except Exception as e:
        return {"err": str(e), "requires": [], "title": None}
    k = t.find('id="RequiredItems"')
    blk = t[k:k + 8000] if k >= 0 else ""
    req = [{"id": m.group(1), "title": H.unescape(m.group(2)).strip()} for m in
           re.finditer(r'filedetails/\?id=(\d+)[^>]*>\s*<div class="requiredItem">\s*(.*?)\s*</div>', blk, re.S)]
    tt = re.search(r'<div class="workshopItemTitle">(.*?)</div>', t, re.S)
    gone = ("There was a problem accessing the item" in t) or ("File Not Found" in t and not tt)
    c = {"requires": req, "title": H.unescape(tt.group(1)).strip() if tt else None, "gone": gone}
    jsave(cp, c)
    time.sleep(0.7)
    return c


def index():
    """mod id -> Workshop item, over both Workshop folders (cached; rescanned for items not in the cache)."""
    ip = os.path.join(SW, "index.json")
    idx = jload(ip, {"items": {}})
    for r in ROOTS:
        if not os.path.isdir(r):
            continue
        for w in os.listdir(r):
            if w in idx["items"] or not os.path.isdir(os.path.join(r, w, "mods")):
                continue
            ms = item_mods(w) or []
            idx["items"][w] = [{"id": m["id"], "require": m.get("require", []), "java": bool(m.get("java") or "ZombieBuddy" in m.get("require", []))} for m in ms if m.get("b42") and m.get("id")]
    jsave(ip, idx)
    by = {}
    for w, ms in idx["items"].items():
        for m in ms:
            by.setdefault(m["id"], []).append(w)
    return idx, by


def supported_ids():
    d = os.path.expandvars(r"%USERPROFILE%\Zomboid\mods\ZeD-UI\42\media\lua\client\ZeD\ModSupport")
    out = set()
    for f in os.listdir(d):
        if f.endswith(".lua"):
            t = open(os.path.join(d, f), encoding="utf-8", errors="replace").read()
            for m in re.finditer(r"ZeD\.ModSupport\s*\.\s*([A-Za-z0-9_]+)\s*=|ZeD\.ModSupport\s*\[\s*\"([^\"]+)\"\s*\]\s*=", t):
                out.add(m.group(1) or m.group(2))
    return out


def plan():
    rows = list(csv.DictReader(open(CSV, encoding="utf-8-sig")))
    cw = {l.strip() for l in open(os.path.join(QA, "cw47_ws.txt"), encoding="utf-8") if l.strip().isdigit()}
    todo, done = [], []
    for r in rows:
        mem = set((r.get("members") or "").replace(";", " ").replace(",", " ").split()) | {r["workshop_id"]}
        e = {"n": int(r["n"]), "wsid": r["workshop_id"], "name": r["name"], "kind": r["kind"], "subs": r["subscribers"], "tags": r["tags"]}
        (done if mem & cw else todo).append(e)
    batches = []
    for k in range(0, len(todo), BATCH):
        batches.append({"batch": "sw%02d" % (len(batches) + 1), "entries": todo[k:k + BATCH]})
    jsave(os.path.join(SW, "plan.json"), {"batches": batches, "in_collection_run": done})
    print("entries to sweep:", len(todo), "in", len(batches), "batches;", "already in the collection run:", len(done))


def words(s):
    return {w for w in re.findall(r"[a-z0-9]+", (s or "").lower()) if len(w) > 1 and w not in ("b41", "b42", "42", "41", "mod", "the")}


def pick(mods, title=""):
    """An item's one mod to turn on: the one the others in it require, else one needing nothing else in it, the one
    whose name shares most words with the item's title (a lite or extra variant shares fewer), else the shortest id."""
    ok = [m for m in mods if m.get("b42") and m.get("id")]
    if not ok:
        return None
    tw = words(title)
    bad = ("lite", "addon", "add", "patch", "compat", "optional", "extra", "sandbox", "fix")
    def score(m):
        nw = words(m.get("name")) | words(m["id"])
        same = words(m.get("name")) == tw
        return (0 if same else 1, -len(nw & tw), len(nw - tw), sum(1 for b in bad if b in (m.get("name") or "").lower() or b in m["id"].lower()), len(m["id"]), m["id"])
    ids = {m["id"] for m in ok}
    needed = {}
    for m in ok:
        for q in m["require"]:
            if q in ids:
                needed[q] = needed.get(q, 0) + 1
    if needed:
        top = max(needed.values())
        c = [m for m in ok if needed.get(m["id"]) == top]
        return sorted(c, key=score)[0]
    base = [m for m in ok if not any(q in ids for q in m["require"])]
    return sorted(base or ok, key=score)[0]


def prep(name):
    pl = jload(os.path.join(SW, "plan.json"))
    b = next(x for x in pl["batches"] if x["batch"] == name)
    log = []
    download([e["wsid"] for e in b["entries"]], log)
    sup = supported_ids()
    idx, by = index()
    excl = jload(os.path.join(SW, "exclude.json"), {})
    entries, chosen, reqws = [], [], []
    for e in b["entries"]:
        rec = dict(e)
        if e["wsid"] in excl:
            rec["status"] = "breaks"
            rec["why"] = excl[e["wsid"]]
            entries.append(rec)
            continue
        ms = item_mods(e["wsid"])
        if ms is None:
            pg = page(e["wsid"])
            rec["status"] = "untestable"
            rec["why"] = "not on Steam any more (File Not Found)" if pg.get("gone") else "steamcmd could not download it"
            entries.append(rec)
            continue
        m = pick(ms, e["name"])
        if not m:
            rec["status"] = "untestable"
            whys = sorted({x.get("why") or "?" for x in ms}) or ["no mod folder"]
            rec["why"] = "no Build 42.22 mod in it (" + ", ".join(whys) + ")"
            entries.append(rec)
            continue
        if m.get("java") or "ZombieBuddy" in m["require"]:
            rec["status"] = "untestable"
            rec["why"] = "a Java mod: it needs ZombieBuddy's files copied into the game's own folder by hand (not done on the QA machine)"
            entries.append(rec)
            continue
        # (Nov 29 2026: a percent sign in a mod id was suspected for sw02's dropped list and cleared: 50% metal weight
        # alone loads and runs with ZeD, swmw; the drop was Project Viewpoint's versionMax)
        rec["mod"] = m["id"]
        rec["mods_in_item"] = [x["id"] for x in ms if x.get("id")]
        rec["require"] = m["require"]
        rec["incompatible"] = m.get("incompatible", [])
        entries.append(rec)
        chosen.append(rec)
    # requirements: the batch's own mods, then any Workshop item already here, then the items the pages name
    have = {r["mod"]: r for r in chosen}
    setaside = {}
    for rnd in range(3):
        unmet = {}
        for r in chosen:
            if r.get("status"):
                continue
            for q in r["require"]:
                if q not in have:
                    unmet.setdefault(q, []).append(r)
        if not unmet:
            break
        need_dl = []
        for q, rs in unmet.items():
            if q in by:
                continue
            for r in rs:
                for p in page(r["wsid"]).get("requires", []):
                    if not where(p["id"]):
                        need_dl.append(p["id"])
        if need_dl:
            download(sorted(set(need_dl)), log)
            idx, by = index()
        for q, rs in unmet.items():
            ws = [w for w in (by.get(q) or []) if w not in excl]
            if by.get(q) and not ws:
                setaside[q] = excl[by[q][0]]
                continue
            if ws:
                w = sorted(ws, key=lambda x: (0 if x.startswith("3") else 1, x))[0]
                rm = next((m for m in idx["items"][w] if m["id"] == q), {})
                if rm.get("java") or q == "ZombieBuddy":
                    # (Nov 29 2026: DeadWorks RVs need PZVoxelStudioViewpoint, a Java mod: ZombieBuddy's files by hand)
                    setaside[q] = "a Java mod: it needs ZombieBuddy's files copied into the game's own folder by hand (not done on the QA machine)"
                    continue
                have[q] = {"mod": q, "wsid": w, "require": rm.get("require", []), "is_req": True}
                reqws.append(w)
                chosen.append(have[q])
    # a requirement whose own requirement was found nowhere cannot be turned on either (sw17: an unmet requirement of
    # a requirement made 42.22 drop the save's whole list)
    for r in chosen:
        if r.get("is_req"):
            lost = [q for q in r["require"] if q not in have and q not in setaside]
            if lost:
                setaside[r["mod"]] = "needs %s (not found on Steam's page or here)" % lost[0]
    # what is set aside reaches what needs it, through requirements too (an RV needs a framework needing a Java mod)
    for rnd in range(6):
        for r in chosen:
            if r["mod"] in setaside:
                continue
            hit = [q for q in r["require"] if q in setaside]
            if hit:
                setaside[r["mod"]] = "needs %s: %s" % (hit[0], setaside[hit[0]])
                have.pop(r["mod"], None)
                if r.get("is_req"):
                    r["status"] = "unused"    # (a requirement nothing usable is left to need: not turned on)
    for r in chosen:
        if r.get("is_req"):
            continue
        miss = [q for q in r["require"] if q not in have]
        gone = [q for q in miss if q in setaside]
        if r["mod"] in setaside and not gone:
            gone = [r["mod"]]
        if gone:
            why = setaside[gone[0]]
            r["status"] = "untestable" if "Java mod" in why else "breaks"
            r["why"] = ("needs %s, set aside: %s" % (gone[0], why)) if gone[0] != r["mod"] else why
        elif miss:
            r["status"] = "untestable"
            r["why"] = "needs " + ", ".join(miss) + " (not found on Steam's page or here)"
    # a requirement that itself needs what is missing drops what needs it
    on = [r for r in chosen if not r.get("status")]
    # dedupe: two items holding the same mod id
    seen, final = set(), []
    for r in on:
        if r["mod"] in seen:
            if not r.get("is_req"):
                r["status"] = "untestable"
                r["why"] = "the same mod id (" + r["mod"] + ") as another item in the batch"
            continue
        seen.add(r["mod"])
        final.append(r)
    # order: requirements first (depth-first), else the batch's order
    by_id = {r["mod"]: r for r in final}
    order, mark = [], set()

    def visit(i, depth=0):
        if i in mark or i not in by_id or depth > 30:
            return
        mark.add(i)
        for q in by_id[i]["require"]:
            visit(q, depth + 1)
        order.append(i)
    for r in final:
        if r.get("is_req"):
            continue
    for r in final:
        visit(r["mod"])
    open(os.path.join(SW, name + "_mods_list.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(order) + "\n")
    ws = []
    for i in order:
        w = by_id[i]["wsid"]
        if w not in ws:
            ws.append(w)
    open(os.path.join(SW, name + "_ws.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(ws) + "\n")
    # the in-game script: bx_mods.lua's checks with this batch's LIST
    src = open(os.path.join(QA, "bx_mods.lua"), encoding="utf-8").read()
    a = src.index("local LIST = {")
    bb = src.index("}\n", src.index("    { id = \"SPNCC\"")) + 2
    rows = []
    for i in order:
        r = by_id[i]
        nm = (r.get("name") or i).replace("\\", "\\\\").replace('"', '\\"')
        nm = nm.encode("ascii", "replace").decode("ascii")
        s = ", sup = true" if i in sup else ""
        rows.append('    { id = "%s", name = "%s"%s },' % (i.replace('"', '\\"'), nm, s))
    out = src[:a] + "local LIST = {\n" + "\n".join(rows) + "\n}\n" + src[bb:]
    out = out.replace('RT.make("bx_mods")', 'RT.make("%s")' % name).replace('local TAG = "bx_mods"', 'local TAG = "%s"' % name)
    head = ("-- ZeDUI/tools/qa/sw/%s.lua  (Nov 28 2026, QA; tag %s): GENERATED by top1000/sweep.py from bx_mods.lua: one batch of\n"
            "-- the top-1,000 sweep on at once, requirements first, ZeD_UI last (%s_mods_list.txt). grep \"ZEDQA %s\".\n") % (name, name, name, name)
    open(os.path.join(SW, name + ".lua"), "w", encoding="ascii", errors="replace", newline="\n").write(head + out)
    open(os.path.join(SW, name + ".txt"), "w", encoding="utf-8", newline="\n").write(
        "# ZeDUI/tools/qa/sw/%s.txt (Nov 28 2026, QA): a top-1,000 sweep batch in game (sweep.py)\n"
        "zedqa_prelude.lua | pre | timeout=120\nrt_kit.lua | rtk | timeout=60\nsw/%s.lua | %s | timeout=900\n" % (name, name, name))
    jsave(os.path.join(SW, name + "_prep.json"), {"entries": entries, "requirements": [r for r in final if r.get("is_req")], "order": order, "ws": ws, "steamcmd": log[-40:]})
    nt = sum(1 for e in entries if e.get("status") == "untestable")
    print(name, "| mods on:", len(order), "| untestable:", nt, "| requirement items:", len(set(reqws)))


def probe(name):
    """sw/<batch>_probe.lua: at the main menu, for each mod of the batch's list, does the game know it, is it available
    on 42.22, and is each of its requirements known and available (one unusable mod drops a save's whole list)."""
    order = [l.strip() for l in open(os.path.join(SW, name + "_mods_list.txt"), encoding="utf-8") if l.strip()]
    ids = ", ".join('"%s"' % i.replace("\\", "\\\\").replace('"', '\\"') for i in order)
    lua = ("-- ZeDUI/tools/qa/sw/%s_probe.lua (Nov 28 2026, QA; tag swp): GENERATED by top1000/sweep.py. MAIN MENU ONLY, read-only:\n"
           "-- for each mod of the batch's list, known / available / each requirement known and available. grep \"ZEDQA swp\".\n"
           "local IDS = { %s }\n"
           "local function say(s) print(\"ZEDQA swp \" .. tostring(s)) end\n"
           "local t = 0\n"
           "local function onFE()\n"
           "    t = t + 1\n"
           "    if t ~= 90 then return end\n"
           "    Events.OnFETick.Remove(onFE)\n"
           "    for _, id in ipairs(IDS) do\n"
           "        local mi, avail, reqs, bad = nil, nil, {}, {}\n"
           "        pcall(function() mi = getModInfoByID(id) end)\n"
           "        if mi then\n"
           "            pcall(function() avail = mi:isAvailable() end)\n"
           "            pcall(function()\n"
           "                local r = mi:getRequire()\n"
           "                if r then for i = 0, r:size() - 1 do reqs[#reqs + 1] = tostring(r:get(i)) end end\n"
           "            end)\n"
           "            for _, q in ipairs(reqs) do\n"
           "                local qi, qa = nil, nil\n"
           "                pcall(function() qi = getModInfoByID(q) end)\n"
           "                if qi then pcall(function() qa = qi:isAvailable() end) end\n"
           "                if not (qi and qa) then bad[#bad + 1] = q .. (qi and \" (unavailable)\" or \" (unknown)\") end\n"
           "            end\n"
           "        end\n"
           "        say(\"PROBE \" .. id .. \" | known \" .. tostring(mi ~= nil) .. \" | available \" .. tostring(avail) .. \" | requires \" .. table.concat(reqs, \",\") .. \" | unmet \" .. table.concat(bad, \",\"))\n"
           "    end\n"
           "    local on = {}\n"
           "    pcall(function() local a = getActivatedMods(); for i = 0, a:size() - 1 do on[#on + 1] = tostring(a:get(i)) end end)\n"
           "    say(\"on at the main menu: \" .. #on)\n"
           "    say(\"DONE\")\n"
           "end\n"
           "Events.OnFETick.Add(onFE)\n") % (name, ids)
    open(os.path.join(SW, name + "_probe.lua"), "w", encoding="ascii", errors="replace", newline="\n").write(lua)
    print("probe written for", len(order), "mods")


def probe_read(name, con):
    """The probe's unusable mods: unknown, unavailable or with an unmet requirement -> {mod id: why}."""
    out = {}
    for ln in open(con, encoding="utf-8", errors="replace"):
        m = re.search(r"ZEDQA swp PROBE (.*?) \| known (\w+) \| available (\w+) \| requires ?(.*?) \| unmet ?(.*)$", ln.rstrip())
        if not m:
            continue
        mid, known, avail, req, unmet = m.groups()
        if known != "true":
            out[mid] = "the game does not know it on 42.22 (no usable mod.info)"
        elif avail != "true":
            out[mid] = "the game lists it as unavailable on 42.22 (version or files)"
        elif unmet.strip():
            out[mid] = "needs " + unmet.strip()
    return out


TRACE = re.compile(r"Lua\(\(MOD:(.+?)\)\)\.|Lua\(Vanilla\)\.")


def parse_console(p):
    """Each STACK TRACE block: the mods in its frames, top frame first. Plus Lua files that failed to load."""
    if not p or not os.path.isfile(p):
        return None
    lines = open(p, encoding="utf-8", errors="replace").read().splitlines()
    traces, loadfail = [], []
    i = 0
    while i < len(lines):
        ln = lines[i]
        if ln.strip() == "STACK TRACE":
            fr = []
            j = i + 2
            while j < len(lines) and lines[j].startswith("\t") and "Lua(" in lines[j]:
                m = re.search(r"Lua\(\(MOD:(.+?)\)\)\.(.*)$|Lua\(Vanilla\)\.(.*)$", lines[j])
                if m:
                    fr.append({"mod": m.group(1) or "Vanilla", "at": (m.group(2) or m.group(3) or "").strip()})
                j += 1
            if fr:
                traces.append(fr)
            i = j
            continue
        if "Error found in LUA file" in ln or ("LuaManager" in ln and "ERROR" in ln and ".lua" in ln):
            loadfail.append(ln.strip()[:300])
        i += 1
    return {"traces": traces, "loadfail": loadfail}


def parse(name, con, base=None):
    w = parse_console(con)
    bs = parse_console(base) if base else None
    # (a ZeD-off run that never reached its end: sw03's first sat paused, sw10's drowned in one mod's errors. A mod
    # whose errors show there is still shown to throw without ZeD; a mod that does not show was not compared)
    complete = True
    if bs is not None and "ZEDQA swb end:" not in open(base, encoding="utf-8", errors="replace").read():
        complete = False
        if not bs.get("traces"):
            bs = None
    res = {"with_zed": w, "without_zed": bs}
    jsave(os.path.join(SW, name + "_console.json"), res)
    # per thrower (the top frame's mod), with ZeD in the trace or not
    def tally(x):
        t = {}
        for fr in (x or {}).get("traces", []):
            top = fr[0]["mod"]
            mods = {f["mod"] for f in fr}
            k = t.setdefault(top, {"n": 0, "zed_in_trace": 0, "at": set()})
            k["n"] += 1
            if any(mm.startswith("ZeD-GUI") for mm in mods) and not top.startswith("ZeD-GUI"):
                k["zed_in_trace"] += 1
            k["at"].add(fr[0]["at"][:120])
        return {a: {"n": b["n"], "zed_in_trace": b["zed_in_trace"], "at": sorted(b["at"])[:4]} for a, b in t.items()}
    out = {"with_zed": tally(w), "without_zed": tally(bs) if bs else None, "base_complete": complete if bs else None,
           "loadfail_with": (w or {}).get("loadfail", [])[:20], "loadfail_without": (bs or {}).get("loadfail", [])[:20] if bs else None}
    jsave(os.path.join(SW, name + "_errors.json"), out)
    print(json.dumps(out, indent=1)[:3000])


def clean(name):
    """Deletes this batch's own steamcmd downloads (never E:'s, never a requirement item)."""
    pj = jload(os.path.join(SW, name + "_prep.json"), {})
    reqs = {r["wsid"] for r in pj.get("requirements", [])}
    n = 0
    import shutil
    for e in pj.get("entries", []):
        w = e["wsid"]
        p = os.path.join(C_WS, w)
        if w in reqs or not os.path.isdir(p):
            continue
        shutil.rmtree(p, ignore_errors=True)
        n += 1
    print("removed", n, "steamcmd items of", name)


if __name__ == "__main__":
    c = sys.argv[1]
    if c == "plan":
        plan()
    elif c == "prep":
        prep(sys.argv[2])
    elif c == "parse":
        parse(sys.argv[2], sys.argv[3], sys.argv[4] if len(sys.argv) > 4 else None)
    elif c == "clean":
        clean(sys.argv[2])
    elif c == "probe":
        probe(sys.argv[2])
