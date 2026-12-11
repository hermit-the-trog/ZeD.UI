# ZeDUI/tools/qa/v12_sets.py  (Dec 10 2026, QA): which mods go on together for 1.2's game checks (v12_run.ps1).
# Reads the SteamCMD downloads' mod.info files, finds each item's mod ids and what they need, and writes v12_sets.json:
#   set -> { mods: [ids, needed ones first], folders: { id: folder }, missing: [what is not on disk], items: [numbers] }
#   python v12_sets.py            writes the file and prints a line a set
import glob, json, os, re
W = "C:/steamcmd/steamapps/workshop/content/108600"
HERE = os.path.dirname(os.path.abspath(__file__))
# set: (what it is, [Workshop numbers], V12_CHECKS items)
SETS = {
    "rows": ("marks and work on the lists", [2544353492, 2881764317, 3734639991, 3662387304, 3739168410, 3641048285, 3650035249, 3682702613, 2877535263], "2, 21, 24"),
    "storage": ("containers and dragging", [2901962885, 3290232938, 2847184718, 3828392514, 3557515648], "1, 16, 21"),
    "carts": ("containers mods add", [3812497744, 3841311674], "1"),
    "guns": ("guns on the lists and the cards", [3820183693, 3847371025, 3761077099, 3776949545], "21"),
    "cards": ("the item card's lines", [3639628777, 3721829036, 3423984426, 3604080281, 3692027888, 3080644670, 3822813865, 3819509915, 3800202984, 3806020504], ""),
    "map": ("the Map card", [2928660831, 3656190498, 3794379457, 3799499804, 3675740871, 3787835610, 3775160975, 3676995511, 3794687247, 3794041246, 3409035433], "20"),
    # Common Sense 2875848298 stops the world loading on 42.23 (its recipe asks for the fluid Alcohol): the two fixed copies instead,
    # Common Sense-42.17 FIX 3714335263 (BB_CommonSenseRoy, the same mod with the fix) and Common Sense 3750253491 (VB_CommonSense, reworked)
    "dash": ("the belt and the dash", [3714335263, 3306168142, 3438126404, 3520758551, 3688576740], "15, 23, 25"),
    "dashvb": ("the belt and the dash, the other Common Sense", [3750253491, 3306168142, 3438126404, 3520758551, 3688576740], "15, 23, 25"),
    "dashes": ("a whole dashboard of a mod's", [3739256322], "3"),
    "dashes2": ("another", [3743082626], "3"),
    "dashes3": ("another", [3635591071], "3"),
    "stations": ("windows of a mod's own", [3784677588, 3793403177, 3596827035, 3725497089, 3736555309, 3432399223, 3439305933], "22, 28"),
    "body": ("health, moodles and exercise", [3580276809, 3173649443, 3781941980, 3768745256], "24, 28, 29"),
    "exercise": ("another exercise mod", [3790614739], ""),
    "moodles": ("Plain Moodles", [3772979228, 3740052292], "8"),
    "hud": ("another mod's HUD", [3818297469], "15"),
    "craft": ("crafting and building", [3813053718, 3538602374, 3470659758, 3715296334, 3390169945, 3805628478], "5, 26, 27"),
    "practice": ("Practice Crafting Skills", [3765795716], "5"),
    "menus": ("the right-click menu", [3422220305, 3780688809], "7, 24"),
    "words": ("texts of traits, occupations and skills", [3387957272, 3404956403, 3802917504], "29"),
    "words2": ("another of them", [3623919908], ""),
    "horse": ("horses", [3784003967], "11, 24"),
    "wear": ("clothes and tools", [3522680786, 3589758717, 3197857648, 2903771337], "6, 28"),
    "power": ("generators, stoves and cars", [3576056135, 3526968739, 3635856965, 3470852353], "4, 10, 11, 12"),
    "media": ("radio, weather and TVs", [3631572046, 3582891045, 3776747895], "13"),
    "bind": ("Bag and Bind", [3825634153], ""),
}
# an item with several mods in it: the ones to use (else every one whose needs are on disk)
PICK = {3743082626: ["RetroDashboardDigital"], 3765795716: ["CraftingSkillsPractice"], 2881764317: ["KnownAndCollected"], 3631572046: ["TrueMusicRadio42"], 3682702613: ["SunshiCS"],
        3806020504: ["thisIsMe-Traits"], 3439305933: ["FunctionalGutters"], 3820183693: ["GoMExtensionGunsOfTien"], 3557515648: ["vac_mod_b42_utils"]}

def info(path):
    d = {}
    try: t = open(path, encoding="utf-8-sig", errors="replace").read()
    except OSError: return d
    for l in t.splitlines():
        m = re.match(r"\s*(\w+)\s*=\s*(.*?)\s*$", l)
        if m and m.group(1).lower() not in d: d[m.group(1).lower()] = m.group(2)
    return d

def vkey(n):
    m = re.fullmatch(r"42(?:\.(\d+))?(?:\.(\d+))?", n)
    return (int(m.group(1) or 0), int(m.group(2) or 0)) if m else None

def read(folder):
    """the mod.info the game takes: the highest 42.x it is past, else common's, else the folder's own"""
    subs = sorted((vkey(n), n) for n in os.listdir(folder) if vkey(n) is not None and vkey(n) <= (23, 99))
    for _, n in reversed(subs):
        d = info(f"{folder}/{n}/mod.info")
        if d.get("id"): return d
    for f in (f"{folder}/common/mod.info",):
        d = info(f)
        if d.get("id"): return d
    return {}

index, items = {}, {}
for item in os.listdir(W):
    for f in glob.glob(f"{W}/{item}/mods/*/"):
        f = f.replace("\\", "/").rstrip("/")
        d = read(f)
        if not d.get("id"): continue
        need = [x.strip().lstrip("\\") for x in re.split(r"[,;]", d.get("require", "")) if x.strip()]
        e = {"id": d["id"].lstrip("\\"), "folder": f, "need": need, "name": d.get("name", ""), "item": item}
        index.setdefault(e["id"], e)
        items.setdefault(item, []).append(e)

def main():
    out = {}
    for key, (what, nums, checks) in SETS.items():
        ids, folders, missing = [], {}, []
        def add(i, why, trail=()):
            if i in ids or i == "ZeD_UI" or i in trail: return i in ids or i == "ZeD_UI"
            e = index.get(i)
            if not e: missing.append(f"{i} (for {why})"); return False
            ok = all([add(n, i, trail + (i,)) for n in e["need"]])
            if not ok: missing.append(f"{i} left out: it needs the above"); return False
            ids.append(i); folders[i] = e["folder"]; return True
        for n in nums:
            es = items.get(str(n), [])
            if n in PICK: es = [e for e in es if e["id"] in PICK[n]]
            if not es: missing.append(f"{n} not on disk for this game build")
            for e in es: add(e["id"], str(n))
        names = {}
        for i in list(ids):
            b = os.path.basename(folders[i])
            if b in names: missing.append(f"{i}: folder {b} twice")
            names[b] = i
        out[key] = {"what": what, "checks": checks, "mods": ids, "folders": folders, "missing": missing, "items": nums}
        print(f"{key}: {', '.join(ids)}" + (f"\n    MISSING {'; '.join(missing)}" if missing else ""))
    with open(f"{HERE}/v12_sets.json", "w", encoding="utf-8", newline="\n") as f: json.dump(out, f, indent=1)

main()
