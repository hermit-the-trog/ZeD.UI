"""A whole collection turned on at once (Hermit, Dec 13 2026: a player who takes a collection turns all of it on).

For each of the ten biggest collections: the mods that can be on together with ZeD-GUI, in the collection's order with
what they need before them, and why each of the others can't be. Reads mod.info files only; nothing is run.

  py -3 whole.py <top25.json of collect.py> <out folder> [game minor version, 22]
      <out>/whole_NN.json   { id, title, on: [mod ids in load order], off: [{ workshop_id, id, why }],
                             play: on without what ZeD-GUI replaces, replaced: { id: what does it } }
      <out>/whole.md        the ten on one page
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "top1000"))
import sweep  # noqa: E402  (its mod.info rules: the folder the game reads, versions, Java mods, requirements)

# what ZeD-GUI does in full or in place of it: off in a player's list (Hermit, Dec 13 2026: "Identify which mods we fully
# replace, turn those ones off, and then see how the collection runs"). FULL: nothing is lost (call "full" in
# qa/audits/2026-12-11_mods_zed_replaces.csv). WINDOW: the mod's whole job is a window or bar that ZeD's own stands in for;
# the small extras each has are the last word here.
FULL = {"MapLegendUI": "the Map card's Key button", "NicksInventorySelectionFix": "ZeD's lists keep their own selection",
        "MutiesContextMenuIcons": "ZeD's own icons on the right-click menu", "ModFolders": "folders on the Mods screen",
        "Mad_EasySetAlarm": "the watch's alarm", "FluidUIStay": "the fluid card",
        "EquipmentUI_B42": "the Equipment tab's doll"}
WINDOW = {"CleanUI": "the inventory and loot windows (its own colors and sizes)",
          "Neat_Crafting": "the Craft tab (crafting chains, batches up to 1000)",
          "Neat_Building": "the Build tab", "Neat_Rocco": "the tabs of both windows (its own look)",
          "EQUIPMENT_UI": "the Equipment tab's doll (a panel of its own)",
          "EQUIPMENT_UI_B42": "the Equipment tab's doll (a panel of its own)",
          "NeatUI_Equipment": "the Equipment tab's doll (saved outfits: ZeD-GUI: Loadouts)",
          "ComfyGrid": "the lists as a grid (its stack inspector)", "IconsInventory": "the lists as a grid",
          "CleanHotBar": "the belt (a blade's sharpness, on and off marks)"}
REPLACED = dict(FULL, **WINDOW)
# what is left with nothing to do once those are off
ADDONS = {"Neat_Building_AddonXP": "Neat_Building"}
# a shared library no player has a use for by itself
LIBRARIES = {"NeatUI_Framework"}
INTERFACES = set(REPLACED) | {"ModernStatus", "ModManager"}


def without_replaced(r, by_id):
    """The list with what ZeD replaces off, and with it what needs those mods and a library nothing else there uses."""
    gone, on = {}, list(r["on"])
    need = {i: by_id[i][1]["require"] if i in by_id else [] for i in on}
    for i in on:
        if i in REPLACED:
            gone[i] = "ZeD-GUI does it: " + REPLACED[i]
    again = True
    while again:
        again = False
        for i in on:
            if i in gone:
                continue
            hit = [q for q in need[i] + [ADDONS.get(i)] if q in gone]
            if hit:
                gone[i] = "an add-on for %s" % hit[0]
            elif i in LIBRARIES and not any(i in need[x] for x in on if x not in gone):
                gone[i] = "a library only those used"
            again = again or i in gone
    return [i for i in on if i not in gone], gone


def whole(coll, by_id):
    off, picked = [], []
    for w in map(str, coll["members"]):
        mods = sweep.item_mods(w)
        if not mods:
            off.append({"workshop_id": w, "id": None, "why": "not downloaded"})
            continue
        m = sweep.pick(mods, "")
        if not m:
            off.append({"workshop_id": w, "id": None, "why": "; ".join(sorted({x.get("why") or "no id" for x in mods}))})
        else:
            picked.append((w, m))
    here = {m["id"]: (w, m) for w, m in picked}
    on, state = [], {}

    def add(mid, chain=()):
        if mid in state:
            return state[mid]
        if mid in chain:
            return None
        rec = here.get(mid) or by_id.get(mid)
        if not rec:
            return "needs %s, which is not in the collection or on this PC" % mid
        w, m = rec
        why = None
        if m.get("java") or "ZombieBuddy" in m["require"]:
            why = "Java mod (needs ZombieBuddy, installed by hand)"
        for r in m["require"]:
            if why:
                break
            x = add(r, chain + (mid,))
            if x:
                why = x if x.startswith("needs") else "needs %s: %s" % (r, x)
        if not why:
            for o in on:
                om = (here.get(o) or by_id.get(o))[1]
                if o in m["incompatible"] or mid in om["incompatible"]:
                    why = "says it can't be on with %s" % o
                    break
        state[mid] = why
        if not why:
            on.append(mid)
        return why

    for w, m in picked:
        why = add(m["id"])
        if why:
            off.append({"workshop_id": w, "id": m["id"], "why": why})
    return {"id": coll["id"], "title": coll["title"], "members": len(coll["members"]), "on": on + ["ZeD_UI"], "off": off,
            "interfaces": [i for i in on if i in INTERFACES]}


def main(top, out, game=22):
    sweep.GAME = int(game)
    os.makedirs(out, exist_ok=True)
    colls = json.load(open(top, encoding="utf-8"))[:10]
    by_id = {}
    for r in sweep.ROOTS:
        for w in (os.listdir(r) if os.path.isdir(r) else []):
            for m in sweep.item_mods(w) or [] if os.path.isdir(os.path.join(r, w, "mods")) else []:
                if m.get("b42") and m.get("id"):
                    by_id.setdefault(m["id"], (w, m))
    md = ["# The ten biggest collections, each turned on whole (42.%s)" % game, "",
          "From `ZeDUI/tools/qa/collections/whole.py`: mod.info files read, nothing run. ZeD-GUI loads last.", "",
          "| # | Collection | Mods | Can be on together | Off | ZeD-GUI replaces | Left on | Replaced |", "|---|---|---|---|---|---|---|---|"]
    for n, c in enumerate(colls, 1):
        r = whole(c, by_id)
        r["play"], r["replaced"] = without_replaced(r, by_id)
        json.dump(r, open(os.path.join(out, "whole_%02d.json" % n), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        md.append("| %d | %s | %d | %d | %d | %d | %d | %s |" % (n, c["title"].replace("|", "/"), r["members"], len(r["on"]) - 1, len(r["off"]), len(r["replaced"]), len(r["play"]) - 1, ", ".join(r["replaced"])))
        why = {}
        for o in r["off"]:
            k = o["why"] if not o["why"].startswith(("needs", "not for", "says")) else o["why"].split(" ")[0]
            why[k] = why.get(k, 0) + 1
        print(n, r["members"], "on", len(r["on"]) - 1, "off", why)
    open(os.path.join(out, "whole.md"), "w", encoding="utf-8", newline="\n").write("\n".join(md) + "\n")


if __name__ == "__main__":
    main(*sys.argv[1:4])
