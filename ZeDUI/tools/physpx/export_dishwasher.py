"""Exports the three dishwasher faces (dw_plates.py, d_dishwasher.py) and nothing else: their pictures into the mod's
physpx texture folder and their data into a file of their own, ZeD/DishwasherPx.lua, which merges into ZeD.PhysPx
when it loads (PhysPx.lua is left alone: the tools have drifted from its other committed art, see export_rtv.py):

    plates      dw_valutech, dw_valutech@392 .. @562, dw_valutech_n, the same for dw_premium and dw_industrial
    widths      { dw_valutech = { [336] = "dw_valutech", [392] = "dw_valutech@392", ... }, ... }
    narrow      { dw_valutech = "dw_valutech_n", ... }
    dishwasher  { kinds = { valutech = "dw_valutech", premium = "dw_premium", industrial = "dw_industrial" } }

It goes through export_fill's `only` path into a scratch folder (out/dishwasher/, cleared first), then copies the
dw_* pictures into the mod (the old dw_* pictures there are removed first, so a face that went away goes too) and
writes DishwasherPx.lua. Run it again after any change to the dishwasher art.
usage: python export_dishwasher.py [mod root]   (default: this checkout's mod, three folders up)"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dw_plates as DWP              # noqa: E402  (registers the faces first)
import export_fill as EF             # noqa: E402
import export_phys as EX             # noqa: E402
from export_lua import to_lua        # noqa: E402

MOD_ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
SCRATCH = os.path.join(HERE, "out", "dishwasher", "ZeD-UI")

HEAD = """-- ZeD-UI/42/media/lua/client/ZeD/DishwasherPx.lua
-- ============================================================================
-- DISHWASHER PIXEL DATA - client; generated data table. Do not edit by hand:
-- ZeDUI/tools/physpx/export_dishwasher.py writes this file and the dw_*
-- pictures (art: d_dishwasher.py, registered in dw_plates.py).
-- The front panels of the Dishes mod's three dishwashers (director, Nov 15
-- 2026): ValuTech, Premium Technologies and the Wash-O-Matic industrial
-- machine, each at the widths that fill the full card (336, 392, 450, 562)
-- and a 200 px narrow face. They live in a file of their own and join
-- ZeD.PhysPx when it loads (plates, widths, narrow, and the dishwasher table:
-- Dishes.Dishwasher.kind(obj) -> its plate), so the shared plate template
-- (ZeD_Plate.lua) draws them like any machine plate.
-- ============================================================================
require "ZeD/PhysPx"
ZeD = ZeD or {}
"""

FOOT = """
local D = ZeD.DishwasherPx

--- Join ZeD.PhysPx (again, if PhysPx.lua was loaded over it since). True once the faces are in.
function D.merge()
    local X = ZeD.PhysPx
    if not X then return false end
    if X.dishwasher == D.dishwasher and X.plates and X.plates[D.dishwasher.kinds.valutech] then return true end
    X.plates = X.plates or {}
    for k, v in pairs(D.plates) do X.plates[k] = v end
    X.widths = X.widths or {}
    for k, v in pairs(D.widths) do X.widths[k] = v end
    X.narrow = X.narrow or {}
    for k, v in pairs(D.narrow) do X.narrow[k] = v end
    X.dishwasher = D.dishwasher
    return true
end

D.merge()
return D
"""


def export(root):
    if os.path.isdir(SCRATCH): shutil.rmtree(SCRATCH)
    out, pictures = EF.export(SCRATCH, DWP.PIDS)
    data = {"plates": {k: v for k, v in out["plates"].items() if k.startswith("dw_")},
            "widths": {k: v for k, v in out["widths"].items() if k.startswith("dw_")},
            "narrow": dict(DWP.NARROW),
            "dishwasher": {"kinds": dict(DWP.KINDS)}}
    src_tex = os.path.join(SCRATCH, "42", *EX.TEXDIR.strip("/").split("/"))
    dst_tex = os.path.join(root, "42", *EX.TEXDIR.strip("/").split("/"))
    os.makedirs(dst_tex, exist_ok=True)
    for f in os.listdir(dst_tex):
        if f.startswith("dw_") and f.endswith(".png"): os.remove(os.path.join(dst_tex, f))
    n = 0
    for f in sorted(os.listdir(src_tex)):
        if f.startswith("dw_") and f.endswith(".png"):
            shutil.copyfile(os.path.join(src_tex, f), os.path.join(dst_tex, f)); n += 1
    path = os.path.join(root, "42", "media", "lua", "client", "ZeD", "DishwasherPx.lua")
    with open(path, "w", newline="\n", encoding="ascii") as f:
        f.write(HEAD + "ZeD.DishwasherPx = " + to_lua(data) + "\n" + FOOT)
    print("dishwasher:", len(data["plates"]), "plates;", n, "pictures into", dst_tex, ";", os.path.getsize(path),
          "bytes of DishwasherPx.lua")
    return data


if __name__ == "__main__":
    export(sys.argv[1] if len(sys.argv) > 1 else MOD_ROOT)
