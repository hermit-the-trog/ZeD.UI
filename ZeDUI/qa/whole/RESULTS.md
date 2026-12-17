# The ten collections in the game, each whole (Dec 14 2026)

whole_run.py: 4K, frame cap off, sound off, the QA save (so map mods load but are not part of that world), the mods
ZeD-GUI replaces off, every other mod on. Shut and open: frames a second with ZeD's two windows shut, then open, and
the worst frame. Memory: in use, of the 3 GB the game has by default. Smoke: every tab, card and menu.

| # | Mods | Result | Shut | Open | Memory | Notes |
|---|---|---|---|---|---|---|
| - | 0, the game alone | runs | 293, 11 ms | 277, 13 ms | 1.6 GB | the released 42.23 |
| - | 0, with ZeD-GUI | runs | 235, 10 ms | 145, 16 ms | 1.7 GB | the released 42.23 |
| 2 | 72 | smoke 150/0 | 184, 14 ms | 102, 21 ms | 2.2 to 2.4 GB | RC4 |
| 3 | 178 | smoke 260/0 | 195, 17 ms | 91, 23 ms | 2.6 GB | RC4; The Shortcut's bar was behind the belt: fixed |
| 6 | 127 | passes | 139, 16 ms | 66, 22 ms | 2.4 to 2.8 GB | RC4; two short stalls as tabs first open, 161 and 175 ms |
| 7 | 61 | smoke 143/0 | 102, 34 ms | 55, 33 ms | 2.3 to 2.4 GB | RC4; 101 / 97 without ZeD |
| 8 | 129 | smoke 213/0 with 8 GB; stops with 3 GB | 26, 181 ms | 25, 63 ms | 3.3 GB | needs more than 3 GB; its own weight, ZeD's share is 0.08 GB. Without ZeD: to run |
| 9 | 102 | smoke 180/0 | 126, 14 ms | 79, 21 ms | 2.4 GB | RC4 |
| 10 | 308 | stops with 3 GB | | | | with 8 GB and without ZeD: to run |
| 1 | 261 | to run | | | | stood at the menu in the Lua debugger twice, before the quiet switch |
| 4 | 348 | every tab, card and menu, with 8 GB | 62, 67 ms | 49, 47 ms | 3.5 GB | no faults; Safehouse & Faction Manager (GeneralMod) does not load: its versionMin reads "42.16.+", which 42.23 refuses |
| 5 | 349 | does not start | | | | Immersive Solar Arrays (ISA) has a script this build refuses (`flags[Destroy]`): the game closes while loading, before any interface. To run without it |

**What opening ZeD's windows costs.** The same in every collection: about 6 ms each time the game draws its interface,
5 ms of it the panels and lists (perf_fnprof_now: the two lists 4.5 ms with no other mods, 4.8 with 61, 5.0 with 129, the
timers included). The game's own windows cost about 1 ms. The frame rate seems to fall further in a big collection
because the game draws its interface 60 times a second here: at 235 frames a second one frame in four carries it, at 100
more than half do. Not a leak, not the memory and not another mod's hook.

**Dec 14, the lists made cheaper (DrawTape.lua).** What is at rest in a list is drawn once and played back: the two lists
3.1 to 1.9 ms a drawn frame, as a grid 5.8 to 3.0 ms (4K, no other mods, look_lists.lua and look_tape.lua), the picture
the same call for call. The rows above this line were run before it.
With ZeD-GUI alone the same stand reads 249 frames a second shut and 171 open, worst 20 ms (before: 235 and 145).

**Dec 14, the lists of mods.** An item that holds several mods had only one of them on. The parts that do the work or have
windows of their own are on from here (PARTS in whole.py): most in 7 (16 more), 10 and 4 (12 or more each). Every row
above was run without them; 1, 2, 4, 5, 7, 8 and 10 run again.

**With the parts on (Dec 14).**

| # | Mods | Result | Shut | Open | Memory | Notes |
|---|---|---|---|---|---|---|
| 10 | 322 | every tab and menu; 39 of 40 cards in the smoke, all 263 in look_cards | 51, 45 ms | 40, 51 ms | 3.7 GB | no ZeD faults, the Maps tab fine; RealismV's watch throws every second (its own, RSF_WatchHUD.lua:460) |
| 2 | 76 | every tab, card and menu | 182, 11 ms | 122, 17 ms | 2.1 GB | 102 open before the lists were cheaper |

look_cards (10): four things of each of the 75 mods that add any, one at a time: 263 cards and 263 menus open, none
from ZeD threw, the slowest menu 69 ms. The smoke's one card that did not open was timing (350 ms at 30 frames a second).
| 7 | 78 | every tab, card and menu; all 136 in look_cards | 120, 29 ms | 75, 33 ms | 1.9 GB | 102 and 55 before the lists were cheaper; one right-click menu took 153 ms (a welding mask) |

**Where the interface's time goes now** (look_chrome, ZeD-GUI alone, 4K, after the lists and the belt were made cheaper).
The whole interface, the game's included: 1.5 ms a frame with the windows shut (the belt 0.7 of it), 5.9 ms open. Open:
the panels 3.2 (the two lists about 2.1 of it), the belt 0.7, the two windows' frames, title bars, tops and help lines
1.0, the tabs 0.3. With Health in place of Inventory the panels take 4.5: the Health tab alone is about 2.4.
| 5 | 355, without ISA | runs now, with 8 GB; every tab, card and menu | 82, 38 ms | 57, 27 ms | 3.9 GB | no ZeD faults; "all tiles b41" does not load (a Build 41 mod id the game refuses); Willowbrook Bastion! throws while loading (its own); a mod's tooltip line failed on a broken bat and ZeD left it out |
| 8 | 135 | every tab, card and menu, with 8 GB | 26, 187 ms | 26, 52 ms | 3.3 GB | the same as before: the collection's own weight; opening ZeD's windows costs nothing seen |
| 1 | 268 | runs now with 8 GB: every tab, card and menu (348 checks) | 128, 17 ms | 77, 25 ms | 3.5 GB | no ZeD faults; 88 errors while loading, all other mods' own; Banger's dashboard keeps the dashboard (ZeD steps aside) |
| 10 | 322, the game's own windows (ZeD off, the mods it stands in for on) | | 125, 24 ms | 54, 24 ms | 3.5 GB | the 600-frame count later in the same run says 26.2 ms a frame shut and 30.5 open, against ZeD's 19.5 and 25.1: the standing count at the start swings too much to compare on its own |

**The parts at rest** (look_rest, ZeD-GUI alone, 4K, both windows open on Health and Ground, Dec 14): the Health tab
1.24 ms a frame drawn, 0.35 played back; the two title bars 0.39 and 0.19; the two help lines 0.25 and 0.15. In every
scene (at rest, the pointer on a title bar, on the tab, the figure folded, hurt and bleeding with the Treat band,
scrolled, healed again) no frame drew anything unlike.

**ZeD against the game's own windows, the same collection, 600 frames each** (Dec 14, 8 GB): collection 1, 7.4 ms a
frame shut and 12.6 open with ZeD, 10.6 and 16.2 without; collection 8, 32.3 and 36.2 with, 45.1 and 45.2 without;
collection 10, 19.5 and 25.1 with, 26.2 and 30.5 without.

**The last four on the newest build (Dec 17, with the Workshop reports' fixes; 8 GB, 4K).**

| # | Mods | Result | Shut | Open | Memory | Notes |
|---|---|---|---|---|---|---|
| 3 | 184 | every tab, card and menu (264 checks) | 208, 12 ms | 127, 20 ms | 2.4 GB | no errors while loading; 4.5 ms a frame shut, 6.8 open (600-frame count) |
| 6 | 130 | every tab, card and menu (206 checks) | 132, 16 ms | 89, 26 ms | 2.2 GB | 4 errors while loading, all other mods' own; 7.8 and 11.0 ms |
| 9 | 106 | every tab, card and menu (182 checks) | 83, 47 ms | 66, 38 ms | 2.1 GB | 4 errors while loading, other mods' own; 9.8 and 13.2 ms |
| 4 | 360 | every tab, card and menu but one check: Safehouse & Faction Manager (GeneralMod) does not load, as before (its versionMin "42.16.+", which 42.23 refuses) | 68, 39 ms | 52, 43 ms | 3.7 GB | no ZeD faults; 12.6 and 18.8 ms |

All ten collections have now run whole on the 1.2 line with every tab, card and menu opened.
