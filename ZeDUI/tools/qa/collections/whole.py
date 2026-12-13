"""A whole collection turned on at once (Hermit, Dec 13 2026: a player who takes a collection turns all of it on).

For each of the ten biggest collections: the mods that can be on together with ZeD-GUI, in the collection's order with
what they need before them, and why each of the others can't be. Reads mod.info files only; nothing is run.

  py -3 whole.py <top25.json of collect.py> <out folder> [game minor version, 22]
      <out>/whole_NN.json   { id, title, on: [mod ids in load order], off: [{ workshop_id, id, why }] }
      <out>/whole.md        the ten on one page
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "top1000"))
import sweep  # noqa: E402  (its mod.info rules: the folder the game reads, versions, Java mods, requirements)

# takes the place of ZeD's own windows; kept on, since a collection's player has it on
INTERFACES = {"CleanUI", "CleanHotBar", "Neat_Crafting", "Neat_Building", "ModernStatus", "Neat_Rocco",
              "NeatUI_Equipment", "EQUIPMENT_UI", "EQUIPMENT_UI_B42", "EquipmentUI_B42", "ComfyGrid", "IconsInventory",
              "ModManager"}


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
          "| # | Collection | Mods | Can be on together | Off | Interface mods in it that overlap ZeD |", "|---|---|---|---|---|---|"]
    for n, c in enumerate(colls, 1):
        r = whole(c, by_id)
        json.dump(r, open(os.path.join(out, "whole_%02d.json" % n), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        md.append("| %d | %s | %d | %d | %d | %s |" % (n, c["title"].replace("|", "/"), r["members"], len(r["on"]) - 1, len(r["off"]), ", ".join(r["interfaces"])))
        why = {}
        for o in r["off"]:
            k = o["why"] if not o["why"].startswith(("needs", "not for", "says")) else o["why"].split(" ")[0]
            why[k] = why.get(k, 0) + 1
        print(n, r["members"], "on", len(r["on"]) - 1, "off", why)
    open(os.path.join(out, "whole.md"), "w", encoding="utf-8", newline="\n").write("\n".join(md) + "\n")


if __name__ == "__main__":
    main(*sys.argv[1:4])
