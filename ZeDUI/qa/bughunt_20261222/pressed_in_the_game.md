# Part 10: pressed in the running game (QA, Dec 22 2026)

Everything before this part was found by reading and by running files outside the game. Then QA's new scripts pressed the
fixes in the game, on both lines, at 4K with Large text: the mouse, the keys and the controller, a second start of the
game on what the first one left, the main menu, twenty other mods, and a server. This part holds what that found.

**Six small faults, all on both lines, all there before the hunt.** Each has a tried mend in one patch,
`tried_fixes_pressed.patch` (made on 51fed92e4, 9 files, about 50 lines; `git apply --check` says it fits after-1.1.8
too). None of them has to come into 1.1.8 before it goes out. Five are the controller's.

| id | grade | what a player sees | where | the mend in the patch |
|---|---|---|---|---|
| st-1 | B | **With a controller, A on the Station box opens the list and the mark jumps out to the tabs.** The list stays open beside it, Down walks the tabs, and no station can be picked without going back in with Right | Stations.lua `ST.dropdownFocusables`, asked by CraftingCore.lua:5483, StationAppliance.lua, StationGeneral.lua and StationMachine.lua: the list's stops are its drawn rows, and it is drawn a frame after the press. With no stop at all for that frame the tab is no place for the controller any more | `ST.dropdownDrawn(state)`: the list's stops count once it is drawn; the mark then goes to the station he has, else to the first row, and back to the box when the list shuts |
| card-1 | B, the rest of c05-B1 | **Up from Craft in a card taller than its view passes over four rows** and lands on the card's picture, then in the search field. Down is right | CraftingCore.lua `CC.cardFollow`: it scrolls to parts of a px, so the row it stops at can stay cut by less than one px; `CC.cardStopsInView` then takes that row for one out of view and puts it on the line where the other rows out of view stand, less than half a px from the next ones, which SpatialNav does not take for "above" | whole px, away from the edge, in cardFollow; a row counts as out of view when more than 1 px of it is |
| pin-1 | C (note 54 of to_see_in_game.md) | X on a recipe deep in the Craft list: the row goes to Pinned at the top and the mark goes with it, 28,000 px out of the view, while the view stays. The next press of the D-pad throws the list to its top | CraftingCore.lua, the row's `onContextMenu` | the mark stays where it is, on the row after it (or the one before the last), once the list is made anew |
| st-2 | C | An oven with more in it than fits: with the controller the rest of its list can not be read in the Craft tab. What is inside has no stop of its own, and Down stops at the last control | StationAppliance.lua `SA.render` and `SA.buildFocusables` | the view takes part in the D-pad's scroll rule, as Skills and Equipment do since pad-1 (`Focus.stampView`, `Focus.tagScroll`) |
| pop-1 | C, the rest of c19-B3 | The same oven in its own window **without power**: the D-pad does nothing at all. With power it scrolls | StationPopout.lua `moveDir`: an oven with no power has no control, and with none it left before the scroll | with no control to start from it goes on to the scroll |
| win-1 | C | **A Character or World window made narrower than 360 units comes back 360 wide on every open,** its right edge moved by as much, and that is then saved. At 4K with Large text: left 645 px wide, back 700 px wide and 55 px further right | ZeD_CharacterWindow.lua `applyCharState`, ZeD_WorldWindow.lua `applyWorldState`: a new window's least width is the library's `T.minWinW` until its first frame, and setWidth holds it to that | the least width is taken down to the kept width first |

## Proven in the game

Each of the six failed before its mend and passes with it, in the same check at 4K with Large text:

| id | before | with the mend |
|---|---|---|
| st-1 | after A no stop at all, the mark on the tab column | the mark on the station he has, seven presses to the last row, back on the box after |
| card-1 | from Tin Can to the picture, over Ceramic Mortar, Pliers, Snips and the Required heading | all nine stops, down and up |
| pin-1 | the mark 28,084 px over the view | the mark 234 px down a view of 276 px, on the next recipe; the list has not moved |
| st-2 | 70 presses, the list still at its top | 24 presses to its end |
| pop-1 | 60 presses, the list still at its top | 11 presses to its end |
| win-1 | left 645 px wide, back 700 px wide | left and back the same width and right edge, after a new start of the game |

Every sim was run on the patched 1.2: 430 sims, the two that need mods not on this disk set aside, all clean but
`knob_grab_sim`, whose stand-in for Stations.lua lacked the new `dropdownDrawn`; that one line is in the patch. No new sim
for the six is in it: that is Build's, if wanted.

## What the pressing found on each line

- **1.2 (51fed92e4), the patch in:** 331 checks in seven scripts, all right. Every fix of parts 1 to 9 that a script can
  press holds.
- **1.1.8 (753c59983):** the same scripts, 282 right and 17 not. Two of the 17 were
  the script's own, mended; the other 15 are the smaller faults Build has mended since
  for the version after (lists-1, lists-6, maps3-1, cards-2, cards-4, hud1-2, menus-2, animals1-2, animals1-3,
  animals2-2) or the new ones above. **Nothing among them has to hold 1.1.8 back.**
- **Closed and started again:** what is set, dragged, pinned, named, noted and folded in one start (57 checks) is there in
  the next (51). Only win-1 was wrong.
- **The main menu:** 54 checks right on 1.2; two set-ups of the script's own were not (one save only, no key file in the
  test folder), mended, to be run again. On 1.1.8 the same, with five known smaller faults mended since (menu1-3, menu1-4,
  menu2-1, menu2-2, menu2-6).
- **Twenty other mods on together:** 68 checks right. The eraser on a paper map took nothing in the script: the game's
  own hit test passes over any mark under 10 px on the screen, in the drawing mod's own window too, so a thin line can
  only be rubbed out from near. The script zooms in now, and the eraser still took nothing: **that was a fault of ZeD's
  after all, map-1 in after_both_went_out.md.**
