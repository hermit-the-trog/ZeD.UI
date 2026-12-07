# Punch 299, the occupation and traits screen, option B (11f19d00c): checked in the game (QA, Dec 6 2026)

Code: main at 11f19d00c. Steam build 42.23.0-RC2.
How: perf292_keep.ps1 (performance mode Off) from a separate game folder with a copy of the ZeD-QA save, the real
Zomboid folder never touched; quit to the main menu, then New game, Apocalypse, Muldraugh, Next to the screen. Fullscreen
4K (1.75x, Small text) and windowed 1280x800 (Small and Large text). The mouse by hand (real clicks, wheel and arrow
keys); the controller simulated through the window's own pad calls (joyDir, joyA, joyX, joyY, joyB) with the pad
drawing forced on, since there is no pad on this machine.
Run reports: 2026-12-06_p299_keep_4k.md and 2026-12-06_p299_keep_1280x800.md.
Pictures: Zomboid/Screenshots/qa_p299 (p299_*, not in the repo), with both runs' console logs.
No Lua errors in either run.

## Result

| Check | Result |
|---|---|
| The layout | pass: three lists on top (occupations; Positive (n) and Negative (n), the headings stay put while the list scrolls), the framed card in three panes under them (the card, Starting skills, the chosen traits), the footer line under the buttons. Fits the window at 4K and at 1280x800, Small and Large |
| Pick an occupation, mouse | pass: a click picks it; the starting skills, the free trait and the points follow (p299_05, p299_07) |
| Arrow keys walk the occupations | pass: Down 15 times from Custom Occupation lands on Lumberjack, the list scrolls to keep it in sight (p299_05) |
| Take a trait | pass: Dextrous taken, 8 to 6 points, Positive (49) to (48), All Thumbs leaves Negative as the game excludes it (p299_04) |
| Give a trait back | pass: a click on Dextrous in the chosen pane gives it back, the points and All Thumbs return (p299_07) |
| A free trait gives nothing back | pass: a click on Ax-pert does nothing, the points and list unchanged (p299_06) |
| Free trait marked from its occupation | pass: "Ax-pert from Lumberjack, Free" under Free; its card ends "From the occupation." (p299_06) |
| The card follows the pointer | pass: a trait under the pointer (Dextrous, First Aider), an occupation not chosen (Burger Flipper: Major Skills and the trait it gives under Free), a chosen trait; else the chosen occupation (p299_03, p299_04, p299_49) |
| The card follows the pad | pass: on a trait the card shows it; on the card or a skill it shows the chosen occupation (p299_21, p299_22, p299_45) |
| Overspent | pass: the title's points turn red ("-2 points"), Next grays and does nothing when clicked, the footer line reads "You'll need to balance out positive traits with negative traits before playing." (p299_05, p299_09) |
| Random | pass: picks an occupation and traits within the points (Construction Worker, 5 traits, 2 points left) (p299_08). One nit, below |
| Reset traits | pass: every trait gone, skills back, "None yet" in the chosen pane (p299_09) |
| Builds: save | pass: Save build... offers the occupation's name in the field; saved as ZeDQA_build, the file reads "ZeDQA_build:constructionworker;" and the menu lists it with a mark and "Delete ZeDQA_build..." (p299_11, p299_12) |
| Builds: load | pass: from Lumberjack, choosing ZeDQA_build brings back Construction Worker (p299_13) |
| Builds: replace | pass: saving the same name asks "Replace the build ZeDQA_build?" in the band, Replace in danger red; the file holds one entry after (p299_14) |
| Builds: delete | pass: asks "Delete the build ZeDQA_build?" in the band; after Delete the file is empty and the menu shows only Save build... (p299_15, p299_16) |
| Return in the name field | pass: Return saves and does not also press Next |
| Next and Back | pass: Next goes to the Character screen; its Back comes home with the occupation and points kept (p299_17, p299_18). Play never pressed |
| Pad: the six panes as a grid | pass: Down in the occupations, Right to Positive, A takes, Right to Negative, Down past its end to the chosen pane, Left to Starting skills, Left to the card, Down past the card to the button row, Up back to the card (p299_20 to p299_24) |
| Pad: A's word | pass: "Choose" on an occupation, "Take" on a trait to take, "Give back" on a chosen trait, none on a free trait, the card or a skill; X Random, Y Builds, B Back always shown |
| Pad: X, Y, B | pass: Y opens Builds with the hand on Save build... and Escape closes it on the same screen (p299_25); B goes back to Spawn and Next returns with the choices kept |
| Three themes | pass: Light, Dark and High contrast read clean at 4K (p299_30_*); Dark at 1280x800 Large (p299_50) |
| Text fit at 1280x800 | pass with one nit: the long "from Fitness Instructor" is cut to "from Fitness In..." with Small text and "from Lumberj..." with Large; everything else fits (p299_43, p299_46) |
| The chosen pane scrolls | pass: 9 traits at 1280x800 Large overflow the pane; a scrollbar shows and the wheel scrolls it (p299_48, p299_49) |
| Next to mockup B | close: p299_32_mockup_vs_game.png (the mockup left, the game in Dark with the mockup's picks right). Differences below |
| Respawn run | not done: it needs a death in a game; the window's Back path for the respawn screens is in the code (MM.respawn) and in respawn_sim |

## For Build

1. A trait's card that is longer than the card cannot be read to the end. Moving the pointer from the trait into the
   card to scroll it switches the card back to the chosen occupation; on the pad, moving to the card does the same.
   With the game's own traits this only shows at 1280x800 Large text, where Bushcrafter's card overflows by 2 pixels
   (246.97 against 245; a scrollbar appears for those 2 pixels, p299_46), but a mod's long trait text would be cut
   off. Maybe keep the last trait's card while the pointer (or the pad) is in the card.
2. Random and loading a build set the occupation list back to the top, so the chosen occupation can be out of sight
   (Construction Worker, the 7th, under Chef; p299_08, p299_13). The arrow keys and the pad already scroll it into
   view; Random and a loaded build could do the same.
3. Small: the pad's pointing hand on the first column hangs over the window's left edge (p299_20, p299_23), and on
   the chosen pane it sits over the end of the skills pane's bars (p299_22). It is where the hand always goes
   (left of the row), so only a look for Hermit.

## Next to the mockup (for Hermit's eye, not faults)

- Back sits with the other buttons at the right; the mockup has it alone at the left. The other ZeD windows (New
  game, Spawn) keep Back at the right too.
- The chosen pane's headings read "Positive" and "Negative"; the mockup has "Positive traits" and "Negative traits".
- The chosen traits' rows are taller with a line between each, so 8 traits already scroll at 4K where the mockup
  fits 9 without lines.
- The card's skill heading is the game's own "Major Skills" (the mockup says "Skill bonuses"). The mockup's
  "Foraging Bonuses" block does not show for Lumberjack because the game's Lumberjack text has no such lines; the
  heading and number column are drawn when a description has them (checked in traits_b_sim).

## Recheck of Build's fixes (87f1a687b, at fb4480ce7)

Windowed 1280x800, Small then Large text, the same way (run report 2026-12-06_p299_fix_keep_1280x800.md, pictures
p299f_*). No Lua errors.

| Fix | Result |
|---|---|
| 3. "from <occupation>" on a second line | pass: "Nutritionist / from Fitness Instructor" and "Keen Cook / from Burger Flipper" each on two lines in a taller row, nothing cut (p299f_01, p299f_02) |
| 2. Random brings the chosen occupation into sight | pass: six presses (Nurse, Doctor, Farmer, Fitness Instructor, DIY Expert, Blacksmith), the chosen row in view each time and the pad's place in the list moved to it (p299f_03) |
| 2. A loaded build brings it into sight | pass: ZeDQA_build (Construction Worker) saved, the list scrolled to Veteran at the bottom, the build loaded: Construction Worker in view (p299f_06); then deleted with the band's question, the file empty after (p299f_07) |
| 1. The card keeps a trait while the pointer is in its frame | pass inside the frame: from Bushcrafter (Large text) straight into the card in one move, the card keeps Bushcrafter and the wheel scrolls it to its end (2 px; p299f_12, p299f_13) |
| 1. Reaching the card with the mouse | fail: there is a 16 px gap between the lists and the card's frame (Positive ends at 321, the frame starts at 337 at 1280x800 Large). A pointer that crosses it, as any real move down does, shows the chosen occupation in the gap, and the card then keeps that (p299f_10, p299f_11: Lumberjack after a slide down from Bushcrafter) |
| 1. Reaching the card with the pad | partly: the last trait of a list carries (Strong, the last Positive: Down to Starting skills, Left to the card, the card still Strong). Any other trait cannot reach the card: Down goes to the next trait, Left to an occupation, Right to a Negative trait, so Bushcrafter's card can't be read to its end on the pad |

Fix 1 matters only when a card is longer than its box: with the game's own traits that is Bushcrafter at 1280x800
Large, by 2 pixels; mods' long trait texts would hit it more.

## Second recheck of fix 1 (b42bf8a63)

Windowed 1280x800, Large text (run report 2026-12-06_p299_fix2_keep_1280x800.md, pictures p299g_*). No Lua errors.

| Check | Result |
|---|---|
| Mouse: slide down from Bushcrafter through the gap into the card | pass: Bushcrafter the last row in sight, a slow slide straight down (1.2 s) through the gap into the skills pane, then left into the card: the card says Bushcrafter all the way, and the wheel scrolls it to its end (p299g_01, p299g_02) |
| Mouse: off the window | pass: the kept trait let go, the card back on the chosen occupation |
| Pad: RB and LB scroll the card from the trait | pass, through the main menu's own button handler (MainScreen onJoypadDown, RBumper / LBumper): on Bushcrafter (44 of 49) RB scrolls the card to its end and LB back to the top, the controller never leaving the trait (p299g_03, p299g_04) |
| Pad: "LB RB Scroll" in the footer | pass: shown on Bushcrafter (its card runs over), gone on Speed Demon (it doesn't) |

All three of QA's punch 299 findings are now fixed.

## Put back

The separate game folder and the save copy removed; options.ini untouched since Dec 5; no perfMode line in
ModOptions.ini and no ZeD_perfmode_was.txt; latestSave.ini still 2026-11-14_09-44-42 / Sandbox; the QA lock free; the
game closed; the real Lua/saved_builds.txt never written (the ZeDQA_build save and delete happened in the separate
folder). The same after the recheck.
