import sys, json, re, collections, csv, os
# The top 1,000 separate Build 42 mods (Hermit, Nov 28 2026): Steam's most-subscribed order with the Build 42 tag;
# translations out; titles that say Build 41 only out; each author's vehicle packs one entry; True Music and its packs
# one entry; an item titled add-on folded into its base when the base is in the list. Patches and other add-on-like
# titles are kept and flagged, for Hermit to rule on. Each entry is joined with ZeD's support files and QA's lists.
D = sys.argv[1]
OUT = sys.argv[2]
items = json.load(open(D + "/items.json", encoding="utf-8"))["items"]
ours = json.load(open(D + "/ours.json", encoding="utf-8"))
names = json.load(open(D + "/names.json", encoding="utf-8")) if os.path.exists(D + "/names.json") else {}

TRANS = re.compile(r"tradu|translat|перевод|русск|汉化|中文|简体|繁體|翻訳|日本語|번역|한국어|\bdeutsch\b|español|português|"
                   r"\bpt-?br\b|polski|türkçe|українськ|\[(ru|cn|zh|br|es|de|fr|pl|kr|ko|jp|tr|ua|it)\]", re.I)
B41ONLY = re.compile(r"not\s*b?42|b41\s*only|only\s*b41|\(b41\)\s*$", re.I)
TM = re.compile(r"true\s*music|truemusic", re.I)
ADDON = re.compile(r"add[\s\-]?on", re.I)
PATCH = re.compile(r"\bpatch\b|compatib", re.I)
LIB = re.compile(r"librar|framework|\bcore\b|common|tuning|\bparts?\b", re.I)
# (Nov 28 2026: the Vehicles tag alone caught function mods: Common Sense, Vehicle Repair Overhaul, Faster Hood Opening.
# A vehicle pack carries only a few tags, or has a car-like title; a function word in the title keeps it a mod.)
VEH_OK = {"Vehicles", "Multiplayer", "Military", "Pop Culture", "Silly/Fun", "Textures", "Models", "Realistic", "WIP",
          "Build 40", "Build 41", "Build 42", "Misc"}
CARLIKE = re.compile(r"^\s*(\[[^\]]*\]\s*)*['’`]?\d{2}\s|\b(19[4-9]\d|20[0-2]\d)\b|\b(ford|chevrolet|chevy|dodge|jeep|toyota|nissan|"
                     r"bmw|mercedes|volkswagen|vw|porsche|cadillac|pontiac|buick|lincoln|rover|isuzu|delorean|oshkosh|"
                     r"am general|humvee|hummer|tatra|renault|fiat|lada|gaz|zil|uaz|kamaz|volvo|scania|peterbilt|kenworth|"
                     r"mack|freightliner|honda|mazda|subaru|mitsubishi|suzuki|audi|opel|peugeot|citro[eë]n|jaguar|"
                     r"tank|apc|truck|trucks|van|vans|bus|trailer|trailers|motorcycle|motorbike|bike|bikes|car|cars|"
                     r"pickup|sedan|coupe|wagon|limo|ambulance|firetruck|semi|tractor|atv|helicopter|boat|forklift|"
                     r"vehicle pack|vehicles pack|car pack)\b", re.I)
VEHFUNC = re.compile(r"repair|overhaul|\bfix|faster|tweak|mechanic|physics|\bui\b|menu|librar|framework|common|system|"
                     r"\bkeys?\b|radio|spawn|\bzones\b|military zones|sound|horn|fuel|towing|lockpick|alarm|indicator|"
                     r"hotwire|inventory|storage|condition", re.I)


def is_vehicle(x):
    if "Vehicles" not in x["tags"] or VEHFUNC.search(x["title"]):
        return False
    return set(x["tags"]) <= VEH_OK or bool(CARLIKE.search(x["title"]))


def is_vehicle_of(x, author_packs):
    # (an author with three vehicle packs or more: their other Vehicles-tagged items with no function word join the
    # family too, as Papa_Chad's tanks tagged Weapons and Items)
    return is_vehicle(x) or (author_packs >= 3 and "Vehicles" in x["tags"] and not VEHFUNC.search(x["title"]))
DEPRECATED = re.compile(r"deprecated|\bobsolete\b|no longer (supported|updated)|discontinued|abandoned", re.I)


def words(t):
    t = re.sub(r"\[[^\]]*\]|\([^)]*\)|【[^】]*】", " ", t.lower())
    return [w for w in re.findall(r"[a-z0-9']+", t) if w not in ("b42", "b41", "build", "42", "41", "the", "for", "mod", "and", "of", "a")]


excluded = []          # (item, why)
keep = []
for x in items:
    if "Language/Translation" in x["tags"] or TRANS.search(x["title"]):
        excluded.append((x, "translation"))
    elif B41ONLY.search(x["title"]):
        excluded.append((x, "says Build 41 only"))
    elif DEPRECATED.search(x["title"]):
        excluded.append((x, "says deprecated"))
    else:
        keep.append(x)

# vehicle families: an author's Vehicles-tagged items; an author whose items here are 80 percent vehicles or more
# folds the rest in too (KI5's "that DAMN Library")
by_creator = collections.defaultdict(list)
for x in keep:
    by_creator[x["creator"]].append(x)
veh_family = {}
for c, xs in by_creator.items():
    v = [x for x in xs if is_vehicle(x)]
    if not v:
        continue
    # (Nov 28 2026: only an author's library or framework joins their cars, so a weapons mod by a car author stays
    # its own mod)
    whole = len(v) >= 3 and len(v) / len(xs) >= 0.8
    for x in xs:
        if is_vehicle_of(x, len(v)) or (whole and LIB.search(x["title"])):
            veh_family[x["id"]] = c

# add-on bases: an add-on title's leading words matched to another kept item's title words
base_of = {}
titles = {x["id"]: set(words(x["title"])) for x in keep}
for x in keep:
    if TM.search(x["title"]) or not ADDON.search(x["title"]):
        continue
    lead = words(re.split(ADDON, x["title"])[0])
    if not lead:
        continue
    best = None
    for y in keep:
        if y["id"] == x["id"] or ADDON.search(y["title"]):
            continue
        if set(lead) <= titles[y["id"]] and (best is None or y["rank"] < best["rank"]):
            best = y
    if best:
        base_of[x["id"]] = best["id"]

entries, by_key = [], {}


def add(key, x, label, kind):
    if key in by_key:
        e = by_key[key]
        e["members"].append(x)
        return
    e = {"key": key, "label": label, "kind": kind, "rank": x["rank"], "members": [x]}
    by_key[key] = e
    entries.append(e)


tm_lead = next((x for x in keep if TM.search(x["title"])), None)
for x in keep:
    if x["id"] in veh_family:
        c = veh_family[x["id"]]
        add("veh:" + c, x, "Vehicles by " + names.get(c, c), "vehicle family")
    elif TM.search(x["title"]):
        add("tm", x, "True Music and its packs", "add-on family")
    elif x["id"] in base_of:
        b = base_of[x["id"]]
        if b in by_key:
            by_key[b]["members"].append(x)
            by_key[b]["kind"] = "add-on family"
        else:
            # the base comes later in Steam's order: the base's entry takes this one when it is reached
            add(b, x, None, "add-on family")
    else:
        if x["id"] in by_key:          # an add-on reached first opened this entry for its base
            e = by_key[x["id"]]
            e["members"].insert(0, x)
            e["label"], e["rank"] = x["title"], min(e["rank"], x["rank"])
        else:
            add(x["id"], x, x["title"], "patch" if PATCH.search(x["title"]) else ("add-on (base not in the list)" if ADDON.search(x["title"]) else "mod"))

for e in entries:
    if e["label"] is None:
        e["label"] = e["members"][0]["title"] + " (its base mod is beyond the list)"
entries.sort(key=lambda e: e["rank"])
top = entries[:1000]


def status(e):
    sup, tested, inst = set(), set(), False
    for m in e["members"]:
        for s in ours["support"].get(m["id"], []):
            sup.add(s)
        for l in ours["tested"].get(m["id"], []):
            tested.add(l)
        if m["id"] in ours["ws_mods"]:
            inst = True
    if sup:
        return "supported", sorted(sup), sorted(tested)
    if tested:
        return "tested", [], sorted(tested)
    if inst:
        return "installed, untested", [], []
    return "not installed", [], []


rows = []
for n, e in enumerate(top, 1):
    st, sup, tested = status(e)
    lead = e["members"][0]
    subs = max((m["subs"] or 0) for m in e["members"])
    rows.append({"n": n, "steam_rank": e["rank"], "name": e["label"], "kind": e["kind"], "items": len(e["members"]),
                 "workshop_id": lead["id"], "subscribers": subs, "status": st, "zed_support": "; ".join(sup),
                 "qa_lists": "; ".join(tested[:4]) + (" (+%d)" % (len(tested) - 4) if len(tested) > 4 else ""),
                 "tags": ", ".join(t for t in lead["tags"] if t not in ("Build 42", "Build 41", "Build 40")),
                 "members": " | ".join(m["title"] for m in e["members"][1:]) if len(e["members"]) > 1 else ""})

with open(OUT + ".csv", "w", encoding="utf-8-sig", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader()
    w.writerows(rows)
json.dump({"rows": rows, "excluded": [{"rank": x["rank"], "title": x["title"], "id": x["id"], "why": why} for x, why in excluded],
           "last_steam_rank": top[-1]["rank"] if top else None},
          open(OUT + ".json", "w", encoding="utf-8"), ensure_ascii=False, indent=0)
c = collections.Counter(r["status"] for r in rows)
k = collections.Counter(r["kind"] for r in rows)
print("entries:", len(rows), "reaching Steam rank", top[-1]["rank"])
print("status:", dict(c))
print("kinds:", dict(k))
print("excluded:", collections.Counter(why for _, why in excluded))
