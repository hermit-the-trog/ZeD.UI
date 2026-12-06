# Punch 297 (a watch's card shows its face), punch 298 (the player picks the list columns) and Quick Loot 0.1.0 (QA, Dec 6 2026)

Code: main 1877b40a0 (297 and 298); Quick Loot at mods/ZeD-QuickLoot, branch quick-loot, 2347acc. Steam build 42.23.0-RC2.
How: perf292_keep.ps1 leaves the game open from a separate game folder ($env:USERPROFILE\ZomboidStaged, removed after)
with a copy of the ZeD-QA save, started in the West Point kitchen (qa_keep_kitchen.txt); -Extra adds Quick Loot to the
folder and the save copy's mod list. Checks by hand with gallery_clicks_lib.ps1 (real mouse clicks at game
coordinates) and the game's state read through the QA bridge. No controller on this PC: the pad rows press each stop's
own action the way A does (focus set with Focus.focusWhere) and are marked simulated. FPS readout on.
Pictures: Zomboid/Screenshots/qa_p297_298 (not in the repo).

## Punch 297: a watch's card shows its face

4K fullscreen, UI 1.75x. A Digital Watch worn (the belt watch), "Bag Watch" in the worn backpack, "Floor Watch" on the
floor at the player's square, both set to ring.

| Check | Result |
|---|---|
| A found watch on the floor, ringing: its card shows the face | pass: the card shows the watch face at the top of the body with ALM 14:00 on the display (p297_01) |
| Alarm on that card stops the ring | pass: isRinging true before, false after; the alarm reads off; the ALM line leaves the display (p297_02) |
| Set, the hour keys, Set again | pass: Set opens the setting (ALARM OFF, -1H +1H); +1H from off starts at 0:00 and arms it, again 1:00; -1H back to 0:00; Set again closes it and the display shows ALM 0:00 (p297_03, 04) |
| The light | pass at night: the display darkens with the warm bulb glow (p297_07). By day nothing changes, on the card and on the worn watch alike (pixel compare: only the digits differ); so the same as the wrist, not a 297 fault |
| A found watch in a bag, ringing | pass: the backpack's Bag Watch card; Alarm stops the ring (true to false), Set and the hour keys, Set again and the light all act on that watch (p297_09 to 12) |
| The worn watch's own card | pass: Alarm, Set, +1H twice, Set again, the light, all on the worn watch's item (p297_13 to 15) |
| The belt watch stays unchanged | pass: while the card was in its setting mode and lit, the belt watch kept showing the time, never opened its setting and never lit (p297_14, 15). The alarm itself is the watch's, so the belt shows the new ALM time, as it should |
| The 480 card | pass: the Equip tab opens the worn watch's card at full width (840 px at 4K) with the face twice as large; the keys sit below the window's foot until the card scrolls; scrolled, Alarm, Set, -1H, +1H, Set and the light all work, the belt watch unchanged (p297_18 to 20) |
| The controller's A on each key (simulated) | pass: each key is a stop in the card's zone (equipcard:watch_light, _alarm, _set, _speed, _start, and _setup / _setdn while Set is open); A on each did its job: alarm off and on, Set open, +1H, +1H, -1H, Set closed, the light, Speed stepped the game speed (put back to 1 after) (p297_21, 22). The focus mark itself is not drawn without a controller, so the hand on the key was not seen |
| Known gap: ZeD setup's Simple watch | not checked (Build's known gap) |
| 1080p | see below |

## Punch 298: the player picks the list columns

4K fullscreen, UI 1.75x, the same game (relaunched once after the blocker below).

| Check | Result |
|---|---|
| **Blocker: a Weight sort, then Weight unticked** | **fail, fixed in 729017b18 and rechecked (below)**: with the Character window's list sorted by Weight (heading clicked), unticking Weight made the next draw throw "Object tried to call nil in listSort" (InventoryRenderer.lua:485) every frame, and Safe mode stepped ZeD aside for the session (the game's own interface came back with the "ZeD-GUI stepped aside" note) (p298_09). Cause: `ZeD.InventoryRenderer.listSort` (line 481) calls `containerKeyOf`, a local declared later (line 1494), so it is the nil global there. The call came with 1916f88ab (Nov 22, the hidden Status sort), so a Status sort while Status is folded by width likely trips it the same way; 298's Weight branch makes it easy to reach. Sent to Build |
| The window menu's List columns | pass: Category, Status, Weight, each with a tick; each untick changes the lists in both windows at once (the setting is one for all) (p298_02 to 05) |
| Category off at 372 units | pass: Status shows where Category stood, in both windows (p298_03) |
| All three off | pass: the name alone, taking the room (p298_05) |
| A narrow list still folds Status, then Category | pass: World window list at 711 units shows Category and Status; at 368 Status folds; at 200 Category folds too (p298_10, 11) |
| The ZeD wheel's List columns slice (simulated) | pass: no controller here, so the slice was run from code (ZeD.DpadWheels.Z.listColsWheel, the items the wheel shows): its second line lists the columns on ("Weight"), and each item flips its column; the lists follow (p298_07) |
| The Weight sort with Weight on | pass: ascending and descending by weight (stacks by their total) |
| L3 skips unticked columns (the sort step run from code, as L3 calls it) | pass for Weight: with Weight off the steps go name, cat, name (no wt). Status is skipped while folded by width. Category off: L3 still visits Category, as the code's note says ("Category stays, its headings say it"). Build confirmed this is meant: a Category sort still groups the rows under headings, and the punch list says "L3 steps past unticked Status and Weight" |
| ZeD setup > Windows: a row of three check boxes | pass: "List columns: Category, Status, Weight" (Find "column") (p298_13) |
| Setup matches the menu after each change | pass both ways: Status unticked in setup shows unticked in the menu; Weight unticked in the menu shows unticked in setup (p298_14 to 20) |
| Defaults ticks all three | pass: Reset to defaults ticks all three; Discard changes put them back as they were (p298_21 to 23) |
| The Loot list (Loot columns, two containers side by side) | pass: narrow columns show the name and weight; Weight off leaves the name; widened, Category shows; Category off puts Status in its place (p298_26 to 29) |
| Small note | with the window menu open over the list, the item hover box (M9 Pistol) drew over the menu's submenu while the pointer was on the menu (p298_19) |

## 1080p (windowed 1920x1080, UI 1x, ZeD alone)

| Check | Result |
|---|---|
| 297: a ringing floor watch's card | pass: the 220 card shows the face; Alarm stops the ring (true to false); Set, +1H twice (0:00, 1:00), -1H (0:00), Set again, the light; the worn watch (put on for this run) unchanged throughout, its setting never opened, never lit (p297_1080_01 to 04) |
| 298: the window menu's List columns | pass: at 372 px (372 units at 1x) Category off puts Status in its place in both windows; all three off leaves the name (p298_1080_01 to 03) |

## Quick Loot 0.1.0 (mods/ZeD-QuickLoot, branch quick-loot, 2347acc)

4K fullscreen, UI 1.75x, ZeD plus Quick Loot (-Extra), the West Point kitchen. The rows are the add-on's
QA_CHECKS.md. Pictures: Zomboid/Screenshots/qa_quickloot (ql_*). Moving things between rows (refilling the counter,
putting the player back after a walk, making a corpse) was done by code and is setup, not a check.

| Row | Result |
|---|---|
| ZeD alone: nothing changes | pass: with the add-on off, no `ZeDQuickLoot` global and a click opens ZeD's World window on the container as before |
| Without ZeD: the add-on is off | not done (needs a launch with ZeD out of the mod list) |
| Click a container: the list opens | pass: a click on the counter beside the player opens the list on that counter; the game's loot page and ZeD's World window stay shut. Only containers the game itself lets a click reach open it (about one square): a counter two squares off did nothing, as the game's own click does |
| The list: names, counts, weights | pass: "Nails (24)", "Claw Hammer (2)", name order, 12 rows then ZeD's scroll bar and the wheel (ql_09). Small note: whole weights drop the decimal ("9", "3", "1") beside "0.1", "1.2" |
| The words | the add-on's words merge with ZeD's; the console says "overrides" for them at load, which reads like a warning but is the merge |
| The load line | pass, with a note: "Load 0.0 / 8 kg" and "After: 9" red when over (ql_08, 09). The 0.0 is the QA character's own value: the game's getCapacityWeight reads 0 for him (God mode or not), and ZeD's Inventory header and the game's own page read the same; so the line agrees with both. Small nit: "After: 24.15" shows two decimals where the load shows one (ql_35) |
| Take one row | pass: a click on a row takes it (the Apple row, 7 apples); the cursor goes to the nearest row left |
| Take all | pass: everything but the plank marked unwanted came out (the band's button and R). The lone heavy thing to the hands was not tried |
| Store all | pass: 46 things went in; the 20 kept on the player are the worn clothes, the held knife, the belt (hotbar) things and the favorite pistol; grayed when nothing qualifies (ql_09, 21). (My first click missed: the window had shrunk after Take all and I clicked where its band used to be) |
| Empty | pass: all 47 things landed on the floor by the player (ql_10); grayed on a body |
| Open: the full windows | pass: the list closes and ZeD's pair opens, the World window on the cupboard with its 53 things (ql_12) |
| Keys | pass with real key presses: E took the cursor's row, R Take all, K Store all, Delete Empty, I Open, Up and Down moved the cursor (3, then 2), Esc closed the list and the pause menu stayed shut; W, A, S and D still walked with the list up (ql_13 to 16) |
| Pad: Y near containers opens it | not done (needs a real controller). The pad's way in (`around`) was used from code below: the container ahead first, 3 in reach at the counter, 8 mid-kitchen with the body first |
| Pad: away from containers Y is ZeD's | not done (needs a real controller) |
| Pad: next container | pass with the real Left and Right keys: "1 of 3", counter, then microwave "2 of 3" (ql_19), then the third counter; wraps at both ends. A click opens only the clicked container, so the stepping comes with the pad's way in |
| Pad: B closes, the pad goes back | B closes the list (simulated); the pad going back needs a real controller, not done |
| Pad buttons and the D-pad (simulated) | pass: with `qaJoy` the key hints turn to pad glyphs (A Take, X Take all, Y Store all, B Close); D-pad down from the last row lands on Open, left to Empty, right stops at Take all, up back to the last row; A took that row, X Take all, Y Store all, B closed (ql_35, 36). The focus mark on a band button is not drawn without a controller, so it was not seen |
| Walking away closes it | pass: walking with the real keys, the list stayed at 1 and 2 squares and closed at 3 (ql_17) |
| One spot, kept | pass: a drag of the title bar moves it and the next opening comes back there (ql_20); the window menu's "Reset this window" puts it back right of the middle (0.62, 0.28 of the screen) (ql_22). The spot is saved in Zomboid/mod_storage/zedquickloot/ZeD_QuickLoot.txt (the game keeps a mod's files there), not Zomboid/Lua as the check list says. After a restart: see 1080p below |
| Text size and themes | pass: Large from the window menu grows the list (630 to 724 wide at 4K) with nothing overlapping (ql_24); Light, Dark and High contrast take ZeD's colors (ql_25) |
| A click on another container | pass: with the list up, a click on a second counter shows that one (8 things), then back to the first (53) (ql_27, 28) |
| Safe mode and split screen | Safe mode pass: with ZeD stepped aside (tripped by hand, then taken back), a click on the counter opens the game's own loot page and no list (ql_32, 33). Split screen not done |
| A body | pass: a police zombie's corpse (made by code) is first in the pad's list; a click on its first row took the badge; Take all emptied it (11 things); Empty grayed (ql_30, 31) |
| Ovens and fridges with ZeD's face pop-out | finding for the director: a click on the oven opens both at once, ZeD's oven face pop-out and the list (on an empty oven) (ql_29) |
| 28 languages | partly: all 28 UI.json files read as JSON and have all 18 keys, none empty. Not seen on screen in another language |
| Frame cost | pass: over a counter with 53 things, the list open against closed: 119.6 to 120.0 and 116.2 to 119.6 fps (a first try, 108.5 to 119.7, had a screenshot in it) |
| Multiplayer | not done |
| Look: the empty list | small finding: "Nothing inside." sits flush against the window's left edge and right under the title bar, with none of the padding the load line has (ql_29) |
| Errors | none from Quick Loot in console.txt through the whole run |

Quick Loot at 1080p (windowed 1920x1080, UI 1x, a fresh game start from a new copy of the save, the spot file from
the 4K run put in the new folder before the first click):

| Check | Result |
|---|---|
| One spot, kept after a restart | pass: the first click in the new game opened the list at 690, 201, the spot dragged at 4K (0.3594, 0.1870 of the screen) (ql_1080_01) |
| The look at 1x | pass: 360 wide; rows, the load line, the band and the key hints all fit, nothing clipped (ql_1080_02) |
| Store all | pass: the 12 plain things went in (in this fresh copy nothing was held or marked favorite, so the knife and the pistol went too, as they should) |

## Punch 298 blocker, rechecked after Build's fix (729017b18)

4K fullscreen, ZeD alone, main at 729017b18 (a new launch; the Quick Loot runs above had started from the older main).

| Check | Result |
|---|---|
| A Weight sort, then Weight unticked | pass: both lists sorted by Weight (the heading underlined), then Weight unticked: the lists sort by Name, the Name heading underlined, no error in console.txt, Safe mode stays off (p298_fix_01, 02) |
| A Status sort while Status is folded by width | pass: the same windows (Status folded at their width), Status sort set: no error, Safe mode off (p298_fix_03) |

## Put back

The game quit twice (to the menu, then out); $env:USERPROFILE\ZomboidStaged and the save copy removed; the real
Zomboid folder checked: options.ini untouched since Dec 5 (fontSize 3, 3840x2160 borderless, uiRenderFPS 60,
offscreen), no perfMode line in ModOptions.ini, latestSave the director's, the lock free, the game closed.

## For Build

1. The 298 blocker: fixed in 729017b18 and rechecked in the game (above), Weight and Status both.
2. 298: L3 still visits Category when it is unticked: meant (Build, Dec 6), the punch list says Status and Weight.
3. Quick Loot findings (none block): the oven click shows both the face pop-out and the list (the director's call);
   "Nothing inside." has no padding; "After:" shows two decimals where the load shows one, and whole weights drop the
   decimal; the check list says Zomboid/Lua for the spot file, the game puts it in Zomboid/mod_storage/zedquickloot.
4. Not done here: a real controller (Y to open, the pad going back, the focus mark), Quick Loot without ZeD, split
   screen, multiplayer, another language on screen.

