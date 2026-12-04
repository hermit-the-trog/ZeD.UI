# Lifestyle: Hobbies, punch 284 piece 3: Ambitions as a Journal page (QA, Dec 3 2026)

## Rerun on 636738ce5 (_p3d, 4K and 1280x800): PASS

Build fixed the five sightings below. lss 32/32, lsp 48/48, lsa 44/44 at both sizes, no new errors. New lsa checks: an
opened row comes into view with its row in sight; while it asks, the open part (the hours now at its top) is in view.
- a. The shut verb is a pad stop: the pad lands on it, the help line says "Can change again in 37 hours." and "Every
  slot is taken. Deactivate an ambition first."
- b. "Active Effects: +15% ..." has its space (picture lsaz_04_ask).
- c. "Cannot change this decision for 37 hours" sits under Type and Group, in view above the question (lsaz_04_ask).
- d. The view moves to the opened row at both sizes.
- e. The moodle note layer stands at 80 over Messages at 79; the picture shows the "Awful Noise" balloon over
  Messages (lspz_08). Pictures: Zomboid/Screenshots/p3d_4k and p3d_deck.

The first pass, before the fixes:

Code 4b2a52dc6. Throwaway save ZeD-Shots-LsZed (ZeD_UI and LifestyleHobbies), `lifestyle_side_run.ps1 -Popups`:
lifestyle_side.lua (lss), lifestyle_popups.lua (lsp), then the new lifestyle_ambitions.lua (lsa). Run at 4K
fullscreen and 1280x800 windowed (_p3), then twice more at 4K after fixing the test (_p3b, _p3c). Pictures:
Zomboid/Screenshots/p3_4k, p3_deck, p3b_4k (lsaz_*, lspz_*, lssz_*).

## Verdicts (last run, _p3c, 4K; the Deck run matched on every page check)

| script | result |
|---|---|
| lss, the side by side's steps | 32 pass, 0 fail. With ZeD, Ambitions now opens the Journal page (step 5 changed to expect it). 1b: every Lifestyle moodle has its picture, at both sizes. |
| lsp, the pop-ups | 47 pass, 1 fail: 5c, the moodle balloon is drawn behind open Messages (below). |
| lsa, the Ambitions page | 39 pass, 3 fail: all three are one thing, a shut Activate or Deactivate is not a pad stop (below). |

## Build's eight points

1. Pass. The wheel's Ambitions slice opens the Character window on Journal > Ambitions (page 5, after Recipes; no
   Loadouts in this save). The mod's own window does not show.
2. Pass. One list, one scroll. Active (0) first, then Athletic, Collectibles, Combat, Creativity, Handiness, Survival.
   19 rows for 19 ambitions. 10 hidden ones read "Hidden Ambition" with a dark picture; pressing one opens nothing.
   The tip on hover is not checked by the script (no mouse).
3. Pass. Blade Master opens in place (type and group, its words, its goal "0 out of 40000 Experience Points (while
   active)", Active and Passive Effects, footer); pressing it again closes it.
4. Pass. "0/1 in progress | 0/3 total". Activate asks "Activate this ambition?" in the band; Cancel changes nothing;
   the verb makes it Active, the count goes to 1/1 and 1/3, the cooldown is 36 hours.
5. Partly. Deactivate is shut while it cools down, and with every slot taken Activate is shut on Brushmaster; pressing
   either asks nothing. The help line's reason: not seen, because the pad cannot land on a shut button (point 7).
   By mouse the code gives the reason on hover; not checked by script.
6. Pass. "blade" finds Blade Master alone; "zzqqxx" lists none and says "No ambition matches."
7. Partly. Sections, rows and an open Activate are stops; while the question is up only Cancel then the verb, landing
   on Cancel. A shut Activate or Deactivate is not a stop, so on a controller its reason never shows.
8. Pass. With ambitions off the page leaves the strip (the Journal falls back to Log), the slice is not on the wheel,
   and the mod's call opens its own window. Put back on after.

No new errors in ZeD's error list on any run.

## Sightings for Build

- a. Pad: a shut Activate or Deactivate is not a controller stop (its zone has no press), so the pad never shows why
  it is shut ("Can change again in 36 hours." / "Every slot is taken. ..."). The mouse gets the reason on hover.
- b. "Active Effects:" and "Passive Effects:" have no space before their words ("Active Effects:+15% bladed weapon
  damage"), at both sizes.
- c. The hours a change locks it for ("Cannot change this decision for 36 hours") are drawn at the bottom of the open
  part, which is out of view while the question is up at both sizes (the open part runs below the band).
- d. At 1280x800 the open part of a row is mostly below the fold; the page does not move to show it.
- e. Piece 2 again: the moodle note layer still sits under an open Messages window (layer 73, Messages 80 in the
  game's list, after more than a second of the notice showing); the picture shows "High risk of stress." behind
  Messages at both sizes. 9ee1cbcd7's lift does not take here.
- In passing: the mod's own window lists everything in one list (Brushmaster, Unstoppable, Kentucky Explorer are not
  hidden there or here); ZeD's grouping puts them in their folds. Not a difference.
