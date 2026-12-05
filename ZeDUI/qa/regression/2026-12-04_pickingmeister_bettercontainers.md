# Picking Meister and Better Containers with ZeD (QA, Dec 4 2026)

A Workshop player (Qadrix Hackin, on the stable page) asked whether these two are safe with ZeD. Hermit's reply on the
page promised a 1.0 check. On 42.23 (RC2 a394c913e1), ZeD from main (the dev copy, newer than the stable 1.0.17), 4K
fullscreen, through `ZeDUI/tools/qa/pmbc_run.ps1` with `pmbc_side.lua` (tag pmbc), one mod a run on a throwaway copy of
the QA save. The mods were copied in from the Steam library already on disk and taken out after.

| run | mods | verdict |
|---|---|---|
| pmz | ZeD + Picking Meister (3422220305, P4PickingMeister, its 42.20 folder) | 18/18 |
| bcz | ZeD + Better Containers (3586216562, EURY_CONTAINERS, its 42.23 folder) | 15/15 |
| bcv | Better Containers alone (ZeDQAShim, ZeD off) | 11/11 |

No Lua error in any run, at load or after (the game's error count 0 throughout). The console's other ERROR lines are the
game's own on every run (fonts, fluid names, map meta, the Dishes and ZeD sandbox names a run without that mod logs).

## Picking Meister
- Its "Unpack Contents" row shows in ZeD's right-click menu on a bag with things in it, with its icon (picture 02).
  Under it: Screwdriver, Nails (6), Unpack all selected, Unpack all; under the nails: Unpack one, Unpack half, Unpack all.
- Unpack One from ZeD's row: one nail out of the bag into the inventory (the mod's own timed action).
- Unpack All from a fresh menu: the other five nails out, the screwdriver stayed in.
- Not checked: its Grab rows (a bag on the ground or in a container: same code, other words), its retrieve-all-ammo
  row on guns, its same-type highlight (hooks the game's inventory window buttons, which ZeD replaces: likely not shown).

## Better Containers
- Loads with no error now, with ZeD and alone. (The beta list said it logged text errors at load; on 42.23 with its
  42.23 folder it logs none.)
- A hammer moved into a bag and back through the game's transfer action (the mod rewrites it): both moves land, no error.
- Its "Change Category" and "Pin Item Type" rows show in ZeD's bag menu with icons (picture bcz 02). Not clicked.
- Its own window parts (categories, the customizer, presets, proximity) live in the game's inventory window, which
  stays hidden with ZeD: they do not show. ZeD's windows sort and filter on their own.

## Pictures
Zomboid/Screenshots/pmbc_pmz_01..03, pmbc_bcz_01..02, pmbc_bcv_01..02; copies in v1_0_x_report as
compat_pickingmeister_menu.png and compat_bettercontainers_menu.png.
