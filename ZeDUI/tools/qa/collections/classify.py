"""Collections survey, steps 3, 6 and 7: join the scan with the Nov 28 audit and ZeD's support files, settle each
mod's class by the hand checks below, size the work and write the audit CSV and report.

  python classify.py <workdir> <repo>
      workdir  holds top25.json, member_details.json (collect.py) and scan.json (scan.py)
      repo     the ZeD-UI checkout (reads 42/media/lua/client/ZeD and ZeDUI/qa/audits; writes the two audit files)
"""
import csv
import json
import os
import re
import sys
from collections import Counter, OrderedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scan as SC  # noqa: E402

DATE = "2026-12-10"
CLASSES = OrderedDict([
    ("no_ui", "No UI touched"),
    ("passes", "UI that passes through ZeD"),
    ("loses", "UI that ZeD hides or loses"),
    ("overhaul", "UI overhaul (pick one)"),
    ("java", "Java or not testable"),
])
HOURS = {"S": 1.5, "M": 4.0, "L": 8.0, "-": 0.0}

# bridges: one general piece in ZeD that would carry a whole surface for every mod on it
BRIDGES = OrderedDict([
    ("item_rows", ("Item card rows: read the lines mods add to the game's item tooltip (ISToolTipInv render, "
                   "DoTooltip patches, Starlit's tooltip event) and show them on ZeD's card without Alt", 8)),
    ("char_tab", ("Character window tab bridge: a page a mod adds to the game's Character window (addView) "
                  "shown as a ZeD tab, the mod's own panel inside", 8)),
    ("char_page", ("Game page passthrough: the game's own Info, Skills, Protection or Health page, with what mods "
                   "draw on it, opened from ZeD's tab when such a mod is on", 10)),
    ("moodles", ("Extra moodles: Moodle Framework and Moodles in Lua moodles placed by ZeD's moodle layout "
                 "(M.addExtra / setStandIn for the framework itself)", 4)),
    ("side_panel", ("Side panel button bridge: a mod's toggle or popup on a game side-panel button (forage, "
                    "crafting, health, the hand slots) moved to the matching ZeD control", 5)),
    ("exercises", ("Exercises: ZeD's exercise list read from FitnessExercises.exercisesType instead of a fixed "
                   "list", 3)),
    ("inv_window", ("Inventory list marks and container buttons: mods' row marks (ISInventoryPane renderdetails) "
                    "and container-button menus carried into ZeD's lists", 10)),
    ("menu_items", ("Main menu items: buttons and screens mods add to the game's main menu and Mods screen "
                    "offered from ZeD's desk", 5)),
    ("map", ("The game's map on request: mods that hook the game's world map get it (as Custom Map Labels does "
             "already), or their buttons on ZeD's map", 8)),
    ("dash", ("Dashboard extras: what mods draw on the game's dashboard drawn beside ZeD's", 5)),
])

# surface -> (size when a bridge covers it, size alone)
SURF_SIZE = {
    "item_tooltip": ("-", "S"), "char_window": ("S", "M"), "char_pages": ("S", "M"), "health_panel": ("S", "M"),
    "moodles": ("-", "S"), "side_panel": ("S", "S"), "exercises": ("-", "S"), "inventory": ("S", "M"),
    "main_menu": ("S", "M"), "world_map": ("S", "M"), "dashboard": ("S", "S"), "hotbar": (None, "S"),
    "crafting": (None, "L"), "start_screens": (None, "M"), "forage": (None, "M"), "mechanics": (None, "M"),
    "radio": (None, "M"), "info_windows": (None, "M"), "context_draw": (None, "S"), "radial_draw": (None, "S"),
}
SIZE_UP = {"-": "S", "S": "M", "M": "L", "L": "L"}

# ---------------------------------------------------------------------------------------------------------------------
# hand checks (read in each mod's files, Dec 10 2026): class, surfaces shown, size, note. None keeps the scan's value.
# ---------------------------------------------------------------------------------------------------------------------
HAND = {
    # flagged, checked
    "2875848298": ("loses", None, "M", "Gun stats (ammo picture) drawn beside the game's hand slots, which ZeD's belt "
                   "replaces; its dashboard prerender adds car warnings"),
    "2544353492": ("loses", None, "S", "Read check marks drawn on the game's inventory rows (renderdetails); ZeD's "
                   "own read marks (ReadMarks.lua) already show read books, so only the mod's look is lost"),
    "2847184718": ("loses", None, "M", "Its proximity container button (onBackpackMouseDown) on the game's loot "
                   "page; ZeD's Nearby loot covers the job, the ExtraContainers hook could carry the mod's"),
    "2710167561": ("loses", None, "M", "Its legend panel is a child of the game's world map, which ZeD's map "
                   "replaces (post-1.0 list, Nov 28)"),
    "1299328280": ("loses", None, "-", "Its moodles (alcoholism and others) are Moodle Framework moodles, placed at "
                   "the game column's old spot"),
    "3402491515": ("loses", None, "S", "Library: a dashboard prerender for its vehicles' extra lights and a "
                   "mechanics list draw (doDrawItem)"),
    "2940354599": ("loses", None, "S", "Adds bench press and treadmill to FitnessExercises; ZeD's exercise list is "
                   "fixed"),
    "3378285185": ("loses", None, "-", "Library: its tooltip event (onFillItemTooltip) feeds the game's item "
                   "tooltip, Alt-only in ZeD; every mod on that event comes with the item-rows bridge"),
    "3722064198": ("loses", None, "-", "Chamber-open line patched into HandWeapon.DoTooltip; Alt-only in ZeD"),
    "3290232938": ("loses", None, "M", "Its storage presets sit on the game's container buttons (right-click) and "
                   "prerender; ZeD draws its own container strip"),
    "3610677934": ("no_ui", None, None, "Only wiggles the game's moodles (MoodlesUI wiggle), which ZeD keeps"),
    "3392116408": ("loses", ["moodles"], "-", "A border texture set for Moodles in Lua; follows that mod"),
    "3101668503": ("passes", [], None, "Icons on the hotbar's right-click options (doMenu builds a context menu); "
                   "ZeD's belt menu is its own, the inventory menu's icons still show"),
    "3423660713": ("loses", None, "M", "Its sort button and rules panel sit in the game's Mods screen "
                   "(ModLoadOrderPanel), which ZeD replaces; ZeD's Mods screen has its own load order page"),
    "3782920935": ("loses", None, "-", "Fixes selection in the game's inventory list, which ZeD replaces: nothing "
                   "to carry over"),
    "3780688809": ("loses", None, "S", "Filters right-click options in ISContextMenu:prerender, which ZeD redraws"),
    "3490188370": ("loses", ["side_panel", "crafting"], "M", "Its cooking popup opens from the game's Crafting "
                   "side-panel button (craftingBtn), which ZeD hides; the cooking window itself is its own"),
    "3451167732": ("overhaul", None, "M", "Neat UI family: replaces the moodles with its status indicators and "
                   "patches the Health side-panel button"),
    "3461263912": ("overhaul", None, "M", "Clean HotBar: its own hotbar in place of the game's, the job ZeD's belt "
                   "does"),
    "3437629766": ("overhaul", None, "L", "CleanUI: the game's inventory and loot windows redrawn, the job ZeD's "
                   "windows do"),
    "3778147509": ("passes", [], None, "Adds its own To-Do button to the side column; ZeD keeps the column up for "
                   "a mod's button"),
    "2553809727": ("passes", [], None, "ZeD support file (Kills in the Journal)"),
    "2980583716": ("loses", None, "-", "Km/h on the game's dashboard; ZeD's dash already follows the game's "
                   "Metric option, so nothing to carry over"),
    "3306168142": ("loses", None, "S", "Draws part condition on the game's dashboard (prerender)"),
    "3388721641": ("loses", None, "S", "A Cook tab added to the game's Character window (TchernoLib's AddTab)"),
    "3389605231": ("loses", None, "-", "Library: the Character window AddTab helper its dependents use; the tab "
                   "bridge carries every tab made with it"),
    "3470659758": ("loses", None, "M", "Shortcut buttons in the crafting window's title header, which ZeD's Craft "
                   "tab replaces"),
    "3567084868": ("overhaul", ["main_menu"], None, "A whole mod manager in place of the game's Mods screen: the "
                   "same job as ZeD's Mods screen, the player keeps one"),
    "2972289937": ("loses", None, "M", "Shows the generator's reach while the game's generator info window is "
                   "open; ZeD opens its generator card instead"),
    "2950902979": ("overhaul", None, None, "A paper-doll equipment panel built into the game's inventory window "
                   "(Inventory Tetris family): the job of ZeD's Equip doll and windows, the player keeps one"),
    "3682936016": ("overhaul", None, None, "Equipment UI's stable fork: as Equipment UI"),
    "3780682550": ("overhaul", None, None, "Equipment UI's paper doll: as Equipment UI"),
    "3775513231": ("overhaul", None, None, "Inventory Tetris: the game's inventory window redrawn as grids"),
    "3782313362": ("overhaul", None, None, "A grid inventory in place of the game's inventory window"),
    "3772457854": ("overhaul", None, None, "A tile-grid inventory in place of the game's inventory window"),
    "3825634153": ("loses", ["world_map"], "S", "Its map gate on ShowWorldMap; the 'ISHotbar = true' line is a "
                   "list of names, not a takeover"),
    # unflagged, checked
    "2866258937": ("passes", [], None, "Its own body window; its click opens the game's Health page, which ZeD "
                   "routes to the Health tab"),
    "2313387159": ("no_ui", [], None, "Item categories only (scripts)"),
    "2650547917": ("passes", [], None, "Container control handlers and context menus; ZeD runs the game's handler "
                   "list in its container strip"),
    "3386906181": ("passes", [], None, "In-game sandbox editor of its own, a mod-options page"),
    "2944344655": ("passes", [], None, "Adds to the health page's right-click menu (doBodyPartContextMenu), which "
                   "ZeD's Health tab builds with the game's own function"),
    "2366717227": ("passes", [], None, "Hotbar slot rule (isAllowedToActivateSlot); ZeD's belt uses the game's "
                   "hotbar model"),
    "3750253491": ("passes", [], None, "Health page right-click options, through the game's builder"),
    "3171167894": ("passes", [], None, "Vehicle radial slices and a mechanics menu tooltip; QA Dec 2 found KI5's "
                   "slices on ZeD's wheel"),
    "2757712197": ("passes", [], None, "Mechanics part menu options (doPartContextMenu), which ZeD's Mechanics tab "
                   "calls"),
    "2769706949": ("passes", [], None, "Context menu options and mod options"),
    "3782929173": ("no_ui", [], None, "World logic only (OnTick, chunk events)"),
    "3403490889": ("no_ui", [], None, "Vehicle scripts and global mod data only"),
    "3794207681": ("no_ui", [], None, "World objects on load only"),
    "2713921292": ("no_ui", [], None, "Loot and zombie events only"),
}


LIMITS = """scan.py reads every Lua file in each mod's Build 42 folders (42, 42.x, common), comments dropped, and looks
for changes to the game screens ZeD hides or replaces: a function of the screen's class replaced or wrapped
(`Class.fn = ...`, `function Class:fn()`, through a local alias too), the class itself replaced, a page added to
the Character window (addView), item tooltip lines (ISToolTipInv, DoTooltip patched through __classmetatables,
Starlit's onFillItemTooltip), exercises added to FitnessExercises, and moodles drawn by Moodle Framework, Moodles in
Lua or by the mod itself beside the game's column. A hook only counts on a function the game itself has (the class's
own, read from the game's Lua at start, or one every panel has); a new function a mod puts on the class is called
from elsewhere. Per screen, functions ZeD still runs as the game's own pass: the health and mechanics right-click
builders (doBodyPartContextMenu, doPartContextMenu) and their menu callbacks, the garment menu, the hair and beard
menus, the inventory's transfer and sort helpers, the hotbar's slot model, update() on the hidden inventory pages.
For the start screens and Options (ZeD reads the game's hidden screen as its engine) only drawing hooks count. A
side-panel hook passes when the mod adds a button of its own (ZeD keeps the column up for it) and loses when it
touches the game's own buttons or hand slots.

Hand checks: 36 flagged mods and 14 unflagged ones were read against the code (hand_checked in the CSV); the rules
above came out of them (first pass: field writes such as `renderDirty = true`, B41-only classes, the right-click
builders ZeD calls and Moodle Framework presence checks were all counted, wrongly).

Known misses:
- Hooks made through a hook library's table (zdk.hook({ ISHealthPanel = { checkItems = ... } })) or through
  string-built names, loadstring or metatables other than __classmetatables are not seen.
- A mod that draws on a vanilla screen from an event (OnPostUIDraw, OnPreUIDraw) with its own positions, without
  hooking the class, is not seen, unless it is a moodle drawer.
- Methods of classes nested in a vanilla one (ModSelector.ModLoadOrderPanel) count only for the panel functions
  every element has.
- It cannot tell whether a lost hook matters in play: a fix of the game's own list (selection, sorting) is lost
  but has nothing to carry over; those are sized '-' where checked by hand.
- Library mods are counted once: their dependents that use them only through the library's API (Starlit's tooltip
  event, TchernoLib's AddTab, Moodle Framework) are flagged only when the call is in their own files.
- Mods that only load with a Java mod (ZombieBuddy, a jar, or a require= of one) are not read for UI: they cannot
  run beside ZeD without the Java loader's hand install, so they are 'Java or not testable'.
- Mods whose ZeD support file exists count as passing even when the support covers only part of them.
- No game was run: a loss here is "the code attaches to a screen ZeD hides"; the size is a guess from the
  surface and the amount of code."""


def read(p):
    try:
        return open(p, encoding="utf-8", errors="replace").read()
    except OSError:
        return ""


def zed_support(repo):
    """mod ids and Workshop ids ZeD has its own support for"""
    zed = os.path.join(repo, "42", "media", "lua", "client", "ZeD")
    ids, wids = set(), set()
    for f in os.listdir(os.path.join(zed, "ModSupport")):
        t = read(os.path.join(zed, "ModSupport", f))
        ids.update(re.findall(r"MOD_IDS?\s*=\s*\"([^\"]+)\"", t))
        wids.update(re.findall(r"Workshop (\d{9,10})", t[:3000]))
    sa = read(os.path.join(zed, "ZeD_StepAside.lua"))
    blk = sa[sa.find("SA.SUPPORTED = SA.SUPPORTED"):sa.find("function SA.support")]
    ids.update(re.findall(r"\"([^\"]+)\"", blk))
    for root in (repo, os.path.join(os.path.dirname(repo), "ZeD-UI")):
        p = os.path.join(root, "ZeDUI", "workshop", "collection", "supported_collection.md")
        if os.path.isfile(p):
            t = read(p)
            wids.update(re.findall(r"\((\d{9,10})\)", t[:t.find("Left out")] if "Left out" in t else t))
            break
    return ids, wids


def main(wd, repo):
    top = json.load(open(os.path.join(wd, "top25.json"), encoding="utf-8"))
    md = json.load(open(os.path.join(wd, "member_details.json"), encoding="utf-8"))
    sc = json.load(open(os.path.join(wd, "scan.json"), encoding="utf-8"))
    audit = {}
    with open(os.path.join(repo, "ZeDUI", "qa", "audits", "2026-11-28_top1000_b42.csv"), encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            audit[row["workshop_id"]] = row
    sup_ids, sup_wids = zed_support(repo)

    inn = Counter()
    for c in top:
        for m in set(c["members"]):
            inn[m] += 1

    # mod id -> Workshop id, and the Java ones, for "needs a Java mod" through require=
    owner, java_ids = {}, set()
    for wid, r in sc.items():
        for m in r["mods"]:
            if m["id"]:
                owner.setdefault(m["id"], wid)
                if r["draft"] == "java":
                    java_ids.add(m["id"])
    changed = True
    while changed:
        changed = False
        for wid, r in sc.items():
            if r["draft"] in ("java", "not_testable", "not_b42"):
                continue
            reqs = set(q for m in r["mods"] for q in m["require"])
            if reqs & java_ids:
                r["draft"], r["draft_note"] = "java", "needs a Java mod: " + ", ".join(sorted(reqs & java_ids))
                java_ids.update(m["id"] for m in r["mods"] if m["id"])
                changed = True

    rows = []
    for wid in inn:
        d = md.get(wid, {})
        r = sc.get(wid, {"present": False, "mods": [], "signals": [], "pass": [], "surf_lines": {}, "draft": "",
                         "draft_note": ""})
        title = d.get("title", "") if d.get("result") == 1 else ""
        subs = int(d.get("subscriptions", 0) or 0)
        mod_ids = [m["id"] for m in r["mods"] if m["id"]]
        supported = bool(set(mod_ids) & sup_ids) or wid in sup_wids
        surfs = sorted(set(s[0] for s in r["signals"]))
        note = ""
        if d.get("result") != 1:
            cls, note = "java", "removed from the Workshop or hidden (the API returns no item)"
        elif not r["present"]:
            cls, note = "java", "not downloaded (SteamCMD anonymous refused it)"
        elif r["draft"] == "java":
            cls, note = "java", r["draft_note"]
        elif r["draft"] == "not_b42":
            cls, note = "java", "Build 41 only (no 42 or common folder)"
        elif supported and r["draft"] in ("loses", "overhaul"):
            cls, note = "passes", "ZeD support file"
        elif r["draft"] == "overhaul" and SC.OVERHAUL_NAME.search(title or ""):
            cls = "overhaul"
        elif r["draft"] == "overhaul":
            # (a Neat-family skin inside a bigger item, VFluid's NeatUI skin: the item itself is not an overhaul)
            cls = "passes" if supported else "loses"
        elif supported and r["draft"] == "loses":
            cls, note = "passes", "ZeD support file"
        else:
            cls = r["draft"] or "no_ui"
        size = ""
        if wid in HAND:
            hc, hs, hz, hn = HAND[wid]
            if cls not in ("java",) or hc == "java":
                cls = hc
            if hs is not None:
                surfs = hs
            if hz:
                size = hz
            note = hn
        if cls == "passes" and not note:
            kinds = sorted(set(p[0] for p in r["pass"]))
            note = ("ZeD support file; " if supported else "") + (", ".join(kinds) if kinds else "its own UI")
        bridge = sorted(set(SC.SURFACES[s]["bridge"] for s in surfs if s in SC.SURFACES and
                            SC.SURFACES[s]["bridge"])) if cls == "loses" else []
        if cls == "loses" and not size:
            sizes = []
            for s in surfs:
                b, alone = SURF_SIZE.get(s, (None, "M"))
                z = b if (b is not None) else alone
                if r["surf_lines"].get(s, 0) > 1500 and z != "-":
                    z = SIZE_UP[z]
                sizes.append(z)
            order = ["-", "S", "M", "L"]
            size = max(sizes, key=order.index) if sizes else "S"
            if len([z for z in sizes if z != "-"]) >= 3:
                size = SIZE_UP[size]
        if cls == "overhaul" and not size:
            size = "-"
        a = audit.get(wid, {})
        rows.append(OrderedDict([
            ("workshop_id", wid), ("title", title), ("subscribers", subs), ("collections", inn[wid]),
            ("mod_ids", "; ".join(mod_ids)), ("class", cls), ("class_name", CLASSES[cls]),
            ("surfaces", "; ".join(SC.SURFACES[s]["label"] for s in surfs if s in SC.SURFACES) if cls in
             ("loses", "overhaul") else ""),
            ("surface_keys", "; ".join(surfs) if cls in ("loses", "overhaul") else ""),
            ("bridge", "; ".join(bridge)), ("size", size if cls == "loses" else ""),
            ("zed_support", "yes" if supported else ""),
            ("nov28_result", a.get("zed_result", "")),
            ("hand_checked", "yes" if wid in HAND else ""),
            ("note", note),
            ("signals", " | ".join("%s %s (%s:%s)" % (s[1], s[2], s[3].split("/")[-1], s[4])
                                   for s in r["signals"][:6])),
        ]))
    rows.sort(key=lambda x: (-x["subscribers"]))
    out_csv = os.path.join(repo, "ZeDUI", "qa", "audits", DATE + "_collections_b42.csv")
    with open(out_csv, "w", encoding="utf-8-sig", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    json.dump(rows, open(os.path.join(wd, "rows.json"), "w", encoding="utf-8"), ensure_ascii=False)
    write_md(repo, top, rows)


def write_md(repo, top, rows):
    cnt = Counter(r["class"] for r in rows)
    loses = [r for r in rows if r["class"] == "loses"]
    bcount = Counter(b for r in loses for b in r["bridge"].split("; ") if b)
    bsubs = Counter()
    for r in loses:
        for b in r["bridge"].split("; "):
            if b:
                bsubs[b] += r["subscribers"]
    one_off = sum(HOURS.get(r["size"], 0) for r in loses)
    bridge_h = sum(BRIDGES[b][1] for b in bcount)
    L = []
    L.append("# The biggest Build 42 collections against ZeD-GUI (%s)" % DATE)
    L.append("")
    L.append("Which mods the 25 biggest Build 42 Workshop collections carry, and which of them lose part of "
             "their interface under ZeD. A static read of each mod's Lua, not a game run: the Nov 28 sweep "
             "(2026-11-28_top1000_b42) checked that the game loads with no errors, this one checks what shows.")
    L.append("")
    L.append("Files: `%s_collections_b42.csv` (one row per mod), tools in `ZeDUI/tools/qa/collections/` "
             "(collect.py, download.py, scan.py, classify.py)." % DATE)
    L.append("")
    L.append("## The 25 collections")
    L.append("")
    L.append("Steam keeps no subscriber count for a collection (its API answers 0 and the browse page's Most "
             "Subscribed sort lists none), so they are ranked by favorites, the nearest public measure. Taken from "
             "the 160 most popular Build 42 collections of all time (Workshop browse, Dec 10), leaving out lists "
             "under 20 items, single-author catalogs (KI5's vehicles, translation packs) and entries that are mods "
             "rather than lists. Java lists (with ZombieBuddy) are kept and marked.")
    L.append("")
    L.append("| # | Collection | Favorites | Visitors | Mods | Java |")
    L.append("|---|---|---|---|---|---|")
    for i, c in enumerate(top, 1):
        L.append("| %d | [%s](https://steamcommunity.com/sharedfiles/filedetails/?id=%s) | %s | %s | %d | %s |" % (
            i, c["title"].replace("|", "/"), c["id"], format(c["favorited"], ","), format(c["views"], ","),
            c["n"], "yes" if c["java"] else ""))
    L.append("")
    L.append("## Totals per class")
    L.append("")
    L.append("%d unique mods across the 25." % len(rows))
    L.append("")
    L.append("| Class | Mods | Subscribers (sum) |")
    L.append("|---|---|---|")
    for k, v in CLASSES.items():
        L.append("| %s | %d | %s |" % (v, cnt[k], format(sum(r["subscribers"] for r in rows if r["class"] == k),
                                                            ",")))
    L.append("")
    jn = Counter(r["note"].split(":")[0] if r["class"] == "java" else "" for r in rows)
    L.append("Java or not testable splits into: " + ", ".join("%s %d" % (k, v) for k, v in jn.most_common() if k) +
             ".")
    L.append("")
    L.append("## Bridges, by how many mods each would cover")
    L.append("")
    L.append("One general piece in ZeD per surface, in place of a support file per mod. Hours are rough build "
             "estimates for the bridge itself; the mods it covers then need a check, and some a small file.")
    L.append("")
    L.append("| Bridge | Mods | Their subscribers | Build (h) |")
    L.append("|---|---|---|---|")
    for b, n in bcount.most_common():
        L.append("| %s | %d | %s | %d |" % (BRIDGES[b][0], n, format(bsubs[b], ","), BRIDGES[b][1]))
    nob = [r for r in loses if not r["bridge"]]
    L.append("| No bridge: one-off work (crafting, mechanics, radio, info windows, hotbar, start screens...) | %d | "
             "%s | - |" % (len(nob), format(sum(r["subscribers"] for r in nob), ",")))
    L.append("")
    L.append("Estimate: bridges %d h, plus one-off files %d h (S 1.5 h, M 4 h, L 8 h; a mod a bridge covers fully "
             "counts 0) = about %d h." % (bridge_h, one_off, bridge_h + one_off))
    L.append("")
    L.append("## The mods that lose part of their interface (biggest subscribers first)")
    L.append("")
    L.append("Size: S under 2 h, M 2 to 6 h, L over 6 h, '-' nothing left once the bridge is in (or nothing to "
             "carry over). Hand-checked rows are marked.")
    L.append("")
    L.append("| Mod | Subscribers | In lists | Surface | Bridge | Size | Note |")
    L.append("|---|---|---|---|---|---|---|")
    for r in loses:
        L.append("| [%s](https://steamcommunity.com/sharedfiles/filedetails/?id=%s) | %s | %d | %s | %s | %s | %s |" % (
            r["title"].replace("|", "/"), r["workshop_id"], format(r["subscribers"], ","), r["collections"],
            r["surfaces"], r["bridge"] or "-", r["size"], (("checked: " if r["hand_checked"] else "") +
                                                          r["note"]).replace("|", "/")))
    L.append("")
    L.append("## UI overhauls (pick one)")
    L.append("")
    for r in [r for r in rows if r["class"] == "overhaul"]:
        L.append("- [%s](https://steamcommunity.com/sharedfiles/filedetails/?id=%s), %s subscribers, in %d lists: %s"
                 % (r["title"], r["workshop_id"], format(r["subscribers"], ","), r["collections"],
                    r["note"] or r["surfaces"]))
    L.append("")
    L.append("## How the scan works and what it misses")
    L.append("")
    L.append(LIMITS)
    open(os.path.join(repo, "ZeDUI", "qa", "audits", DATE + "_collections_b42.md"), "w", encoding="utf-8").write(
        "\n".join(L) + "\n")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
