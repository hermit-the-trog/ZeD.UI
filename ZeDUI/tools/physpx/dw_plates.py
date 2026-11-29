"""The Dishes mod's three dishwashers (d_dishwasher.py; director, Nov 15 2026: "start with the three faces") laid over
the plate registry the way rtv_plates lays the laundry machines over it: full card, 336 the base face and 392 / 450 /
562 at the widths that fill the card, `<pid>_n` the 200 px narrow face. Importing this registers:

    dw_valutech     appliances_cooking_01_72..75   ValuTech Dishwasher
    dw_premium      appliances_cooking_01_76..79   Premium Technologies Dishwasher
    dw_industrial   appliances_cooking_01_64..67   Wash-O-Matic industrial dishwasher (drawn now; Dishes does not run it yet)

KINDS is what export_dishwasher.py writes for Code to pick a face by: Dishes.Dishwasher.kind(obj) -> its plate. The
dishwashers stay out of export_rtv's tables: their data is a file of its own, DishwasherPx.lua."""
import plates_336 as P336        # noqa: F401  (the 336 machine plates and the narrow table first)
from plates import reg
import w_plates as WP
import d_dishwasher as DW

FULL = (336, 392, 450, 562)
NW = 200


def at(fn, W0, **fixed):
    return lambda **kw: fn(**{"W": W0, **fixed, **kw})


def st(kind, **kw): return DW.state(kind, **kw)


#        pid              kind          states (the previews: stopped, then running)                                   title                                    uses
SPECS = [("dw_valutech",   "valutech",   [st("valutech", powered=False), st("valutech", running=True, water=4, items=True, phase="phWash", cycle=0.2)],
          "ValuTech Dishwasher",             "appliances_cooking_01_72..75"),
         ("dw_premium",    "premium",    [st("premium", powered=False), st("premium", running=True, water=4, items=True, phase="phWash", cycle=0.2, left=56)],
          "Premium Technologies Dishwasher", "appliances_cooking_01_76..79"),
         ("dw_industrial", "industrial", [st("industrial", powered=False), st("industrial", running=True, water=3, items=True, phase="phRinse", cycle=0.5)],
          "Wash-O-Matic industrial dishwasher", "appliances_cooking_01_64..67")]

KINDS = {kind: pid for pid, kind, _, _, _ in SPECS}
NARROW = {}
PIDS = []

for pid, kind, states, title, uses in SPECS:
    fn = DW.WIDE[kind]
    variants = DW.VARIANTS[kind]
    reg(pid, at(fn, 336), variants, states, title, uses)
    WP.WIDE[pid] = fn
    nid = pid + "_n"
    reg(nid, at(fn, NW), variants, states, title + " (narrow)", uses + " (narrow)")
    NARROW[pid] = nid
    P336.NARROW[pid] = nid
    PIDS += [pid, nid]

_widths0 = WP.widths


def widths(pid):
    if pid in KINDS.values(): return 336, FULL
    return _widths0(pid)


WP.widths = widths
