# Lifestyle: Hobbies piece 7 (the workbench), Build's hand-over list and punch 285 (the HUD fade) (QA, Dec 4 2026)

On 42.23 (RC2 a394c913e1), Build's punch-nov30 at 2b861287d, at 4K (fullscreen) and 1280x800 (windowed), on the throwaway
save Saves/Sandbox/ZeD-Shots-LsZed (made and deleted by `lifestyle_side_run.ps1`). Reports in this folder:
`2026-12-04_lifestyle_side_zed_285.md` and `..._1280x800_285.md` (the whole round), `..._285b.md` and
`..._1280x800_285b.md` (the second pass of the workbench and the fade alone, after QA fixed its own tests).

## Verdicts

| run | lsw art | lsj playlists | lsd DJ deck | lsi workbench | hf HUD fade |
|---|---|---|---|---|---|
| 4K, the round (_285) | 47/47 | 94/94 | 42/42 | 66/69 (3 the test's) | 72/76 (4 the test's) |
| 1280x800, the round (_285) | 47/47 | 94/94 | 42/42 | 67/69 (2 the test's) | 79/80 (1 the test's) |
| 4K, second pass (_285b) | | | | 69/69 | 80/80 |
| 1280x800, second pass (_285b) | | | | 69/69 | 80/80 |

Also on the same build, at 4K: the game alone's workbench pictures (`lifestyle_workbench_van.txt`, report
`2026-12-04_lifestyle_side_van_285.md`), lsi 11/11; the setting in German at the main menu (`hud_fade_lang.lua`
through `zedqa_menu_mods_run.ps1`, options.ini language=DE for the run and put back), hfl 8/8.

No new errors in any run. Every miss in the round was the test's own, fixed in the tests (below), and the second pass
ran the same build.

### The test's misses, fixed in the tests
- lsi W17 (4K): "the workbench going closes it" waited 15 s. The window looks for its bench every 300 of its updates,
  as the mod's own menu does (LSResearchMenu:update, self.count >= 300), and the game runs a window's update every
  100 ms: about 30 s. The test now waits 35 s and says how long it took (31 to 31.9 s).
- lsi P1, P2 (4K) and P9 (1280x800): the pad lands in the window's update(), every 100 ms; five frames are less than
  that at 1280x800. The test now waits for the landing.
- hf 1 (4K): "9.5 s hands off: still up" and "fades over about a second | 1942 ms". A 4K screenshot holds the game
  about 1.5 s inside the call, so steps timed around a picture slip. The test now reads the clock every frame: the
  lowest alpha before 9.7 s, the first frame under 1 (10014 ms), and the fade's slope (1000 ms from 1 to 0).
- hf 2, the moodle (both sizes): Panic, then Thirst, read 0 again at once. The QA character plays in God Mode (the
  prelude), and the game puts a god's needs back to none on every update (BodyDamage). The test now turns God Mode
  off for the moodle's few seconds and back on after.
- hf 9, the radio knob (4K): the pointer helper's wheel came after the 10 s mark. The test now turns it at about
  6 to 8 s, says when, and checks the fade comes 10 s after the turn.

## Build's hand-over list

1. Piece 7, the Workbench (6830bf545). Pass, 69/69 at both sizes.
   - The workbench's menu (the game's builder, ZeD's menu, the mod's entries): with nothing invented Research and
     Production are off with the mod's reason ("Must invent a complex gadget first.", lsiz_01); after the mod's debug
     Learn All (0 -> 79) both are on (lsiz_02); ZeD's menu tells the mod whose menu it was.
   - Research opens ZeD's window, titled "Invention Workbench" (the mod's name), not the mod's two: Research and
     Production as tabs, three columns (Inventions; Improvements with their levels; the details: effects, skills
     have/need, costs), the time in minutes, Cancel and Start in the band (lsiz_03). 690x403 at 1280x800, whole.
   - A click on another invention changes the middle and the details; a locked improvement can be picked and says why
     in the mod's words, Start off (lsiz_04); one short of skills says so, Start off (lsiz_05).
   - Production: the categories (Gadgets, Curios, Toys, Costumes), the things to make and their details, on the same
     invention; Start on (lsiz_06).
   - Cancel, Escape (the pause menu stays shut), the character getting busy and the workbench going each close it.
   - Start over another project asks the mod's question as ZeD's: the window waits, No keeps it and starts nothing,
     Yes closes it and sets the mod's work up (the walk, then LSIWAddItems) (lsiz_07). Set-up for Inventing over a
     project asks it too; the mod's panel never shows (lsiz_08).
   - The pad: lands on the picked improvement; Down steps and the details follow; where A does nothing the pad's line
     leads with the reason, cut to its room, then B Cancel (lsiz_09); Left to the inventions, A opens another
     (lsiz_10); Up to the tabs, A opens Production (lsiz_11); the pad's Start pauses, the window stays; B cancels; on
     Production A says Start and starts it (lsiz_12).
   - The game alone (`lifestyle_workbench_van.txt`, lsiv_*): the mod's own Research and Production windows and its
     question, for the before pictures.
2. The DJ deck (5162d1d11). Pass, lsd 42/42 at both sizes: the hand's pass runs on the deck and the pointing hand
   draws at the pad's control (lsdz_03 Kick, lsdz_05 Close, lsdz_06 the left platter); every mark ends inside the deck,
   the platters' too (all end by 317 of 320); Close is named in the strip.
3. Playlists and the deck's mark (496e185ef). Pass, lsj 94/94 at both sizes: Escape in the name box or in Find lets go
   of the box and keeps the window, the pause menu shut (lsjz_03 to 05); a second Escape closes it; the pad's Start
   pauses the game and the window stays; the deck's mark is not below the deck (lsd M2).
4. Single-player naming (cdadf0d9c). Pass, lsw 47/47 at both sizes: in single player the question comes by itself right
   after the piece is made, four pieces of four; the title (the made name filled in) then the description, once a
   piece (lswz_03, 04); a sculpture too (lswz_06); Cancel on the title asks nothing more. Multiplayer not run.

## Punch 285, the HUD fading when left alone (`hud_fade.lua`, hf; German: `hud_fade_lang.lua`, hfl)

Build's eight checks, each at both sizes:
1. Hands off 10 s: the watch, belt, moodles, hints, the action bar and the driver's dash fade out. Up at 9.7 s (lowest
   alpha 1.00), the fade starts 10014 ms after the last use and takes 1000 ms (its slope); at 12 s all gone and taking
   no clicks (hf_01 shown, hf_02 half-way, hf_03 faded; the dash hf_20, hf_21).
2. Wakes on: a moodle coming on (Thirst; one going away does not wake it) (hf_14); a right-click menu, mouse and pad;
   the pointer resting about half a second where the belt sits (the helper rests 250 ms before it reports, the wake
   came 256 to 297 ms after) (hf_06), while a sweep across the belt, quick or slow,
   does not; the dash's radio knob turned while driving starts the count over (hf_22); the pad on the belt and a D-pad
   wheel hold it up (hf_07, hf_08).
3. The Character window, the World window open hold it up (hf_09, hf_10); a rolled-up window does not (hf_11); the
   count starts when the window closes (the fade 10 s after).
4. Pause: speed 0 and the pause menu each stop the count (hf_12, hf_13); played again, the rest of the time runs.
5. A new message while faded shows its balloon only; the rest stays faded and nothing wakes (hf_04).
6. While faded the belt lets the pointer through: a real right-click where the belt sits opens the world's menu
   (hf_05); back up, the belt takes clicks again from about half (alpha 0.51 after 508 ms at 1280x800).
7. Off, 30 seconds and 1 minute each take effect after Apply (hf_15 to hf_19); Off stays up 12.5 s (hf_16); a pick
   left without Apply (Back, then Discard) changes nothing; the setting goes back to 10 seconds.
8. German: the setting's name, its three times and its help line read in German, letter for letter from the DE file
   (hfl_01).

## Sightings for Build (one list, no fix-retest loop)

- a. At 1280x800 on a controller, the DJ deck's pad strip (Kick: A Press, X Record Loop, B Close) sits on the screen's
  foot and runs about 4 px past it: the buttons' circles and the letters' tails are cut (lsdz_03, 05, 06 at 1280x800).
  The deck is at the screen's foot there (piece 6, sighting e); the strip under it has no room. The same in piece 6's
  pictures (p6b_deck), so not new in 5162d1d11; QA missed it then.
- b. WB.CLOSE_EVERY and WB.BENCH_EVERY say "frames"; they count the window's updates, 10 a second: the walked-off check
  every half second and the bench check every 30 s, as the mod's own menu. So a workbench that goes leaves the window
  up to 30 s (31 to 31.9 s here). Matches the mod; only the comment is off.
- c. The fade's setting row reads its pick at once while Options is open, before Apply (the NOTE lines in hf 7); the
  stored setting changes only on Apply, and Back with Discard puts the pick back. Nothing to change unless Build
  meant the HUD behind Options to wait for Apply.

## Notes

- New QA files: `lifestyle_workbench.lua` (lsi), `lifestyle_workbench_van.txt`, `lifestyle_rerun_zed.txt`,
  `hud_fade.lua` (hf), `hud_fade_lang.lua` (hfl); `lifestyle_side_run.ps1 -Mouse` starts QA's real pointer
  (release_check_mouse.ps1) for the fade's pointer checks.
- The questions with no place of their own (the workbench's abandon question, the naming questions) open at the
  pointer, as the game's own do (piece 4's call): in the 1280x800 pictures the pointer sat at the bottom right.
- In the game alone's run the parked car at the strip stops drawing from lsiv_05 on (ZeD off, so not ZeD's; not looked
  into). With ZeD it stays in every picture.
- Not covered: a real controller's sticks (the pad is driven by the test), multiplayer (the workbench's split-screen
  ownership is checked by the menu's player number only), the workbench's sparks and sounds.
