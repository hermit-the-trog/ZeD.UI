# Lifestyle: Hobbies, punch 284 piece 5: the Lifestyle folder on the desk (QA, Dec 3 2026)

## Recheck on 0ceac6358 (_p5f, 4K and 1280x800): PASS

lsf 47/47 at both sizes, no new errors. Pictures: Zomboid/Screenshots/p5f_4k and p5f_deck.
- c. Fixed. The pointer went from Disco, with the folder playing, onto the resting ball. The mod's slideshow played
  (menuPlay slow4LOOP), and afterwards Escape, Close, Load and the pad's Close each gave the volume back at 0.7.
- a. Still fixed at both sizes (deck lsfz_07: the mod's Disco slideshow from the ball).
- Still open, not for QA: b (the note over Documents at 1280x800, Hermit's design call) and whether the music is
  audible (Hermit's ear).
- Dec 4: b stays (Hermit's call). On the music, Hermit's answer to the report's question 2 is "You don't: Build
  looks into it." Sent to Build with the first thing to rule out: the game's own Music option on this machine is 0
  (Zomboid/options.ini musicVolume=0), which alone keeps the menu silent, ZeD or not. lsf raises the sound manager's
  volume for its run, but a run with the option itself raised before launch has not been done.

## The music with the game's Music option raised (Dec 4, Build's request)

options.ini musicVolume=7 before launch (and ambientVolume=0 for the meter runs), put back after: musicVolume=0 and
ambientVolume=5 again, checked with the game closed.
- The option is the gate. At 0 the game's playMusic plays nothing at all (Build's read: DoMusic returns early). At 7
  it plays: lsf 50/50 with ZeD (42.22.2; its straight playMusic probe now reports slow4LOOP playing) and lsm 8/8 with
  ZeD off both report the mod's song GuitarAcoustic06MyOldKentuckyHomeLOOP playing, with the music volume at 0 (the
  mod sets 0 before playMusic). The folder and the mod alone behave the same.
- Heard or not: not settled by measuring. lifestyle_music_probe.lua (tag lsq, ZeD off, 42.23.0-RC2) makes the mod's
  calls one at a time with a clock line before each, while audio_meter.ps1 reads Windows' own peak meter on the
  speakers every 50 ms. A run with the song was set against a run without it (CONTROL = true, the same timeline).
  The game reports the song playing both the mod's way (volume 0) and with the volume up.
- Where neither run plays the song, the two runs still differ by -0.08 to +0.14 per half second (peak, 0 to 1; rms
  0.043): the menu's own sound under it is not the same twice. The song's stretches rise by at most +0.10 the mod's
  way and about +0.035 with the volume up, both inside that. So the meter can say neither heard nor silent, even
  with the volume up.
- What decides it is the code: whether the song's sound goes through the music mixer that setMusicVolume(0) turns
  down. Build's look (Hermit's call 2). Scripts: tools/qa/lifestyle_music_probe.lua, tools/qa/audio_meter.ps1.
- Build's answer from the code (Dec 4, no ZeD change): the mod's menu songs are file clips that the game's DoMusic
  plays on a channel of their own, at the clip's volume times the player's volume; setMusicVolume(0) turns down only
  the game's own menu music mixer, not that channel. So the song is heard whenever the game's Music option is above 0
  (at 0 DoMusic plays nothing). The disco song (slow4LOOP) is soft by design: the mod gives it volume 0.2 in
  Disco_sounds_DJBooth.txt; the guitar song is 1.0. QA's probe used the guitar song. For Hermit: the song plays,
  quietly for the disco one, and only with the game's Music volume above 0 (it is 0 on this PC).

## Recheck on cfd09839b (1280x800, _p5e): a fixed; a new sighting c

lsf 43/47. Pictures: Zomboid/Screenshots/p5e_deck.
- a. Fixed. The pointer on the resting ball plays the mod's own slideshow (isMouseOver true, the frame shows;
  lsfz_07). The mod's frame opens at its own place, which at 1280x800 is over the folder window.
- c. New: the music volume stays at 0 after the ball's slideshow. The pointer went from Disco, with the folder
  playing, straight onto the resting ball. From then on every "leaving gives the volume back" check read 0 instead of
  0.7: Escape, Close, Load and the pad's Close, four fails. The mod's own Music bubble in Lite then also left it at 0.
  Reading the code: the folder sets the volume to 0 while it plays and keeps 0.7 to give back. The mod's player
  started on the ball while the folder still had it at 0, so the mod kept 0 as its volume to give back. The folder
  then gave back 0.7, and the mod, stopping later, gave back 0. At 4K (_p5d) the two went in the other order and it
  passed, so it depends on which runs first in that frame. The menu music would stay silent until restart.

The first pass, on 81ec558f8:

Code 81ec558f8. Main menu with ZeD_UI and LifestyleHobbies (`lifestyle_zed_mods.txt`), the new test
`ZeDUI/tools/qa/lifestyle_folder.lua` (tag lsf) through `zedqa_menu_mods_run.ps1`, the real cursor through
`release_check_mouse.ps1`. 4K fullscreen and 1280x800 windowed. Pictures: Zomboid/Screenshots/p5d_4k and p5d_deck
(lsfz_*); the earlier tries are p5_*, p5b_*, p5c_*.

## Verdicts

| size | lsf |
|---|---|
| 4K | PASS 47/47 |
| 1280x800 | 45/47: the two checks of the pointer on the resting ball (sighting a) |

Three music checks are not counted at either size (see "The music"). No new errors in ZeD's error list.

## Build's seven points

1. The desk. Pass. The mod's four bubbles do not show. Lifestyle is in the left column right after In Memoriam
   (pasties, CletusWorks, mail, In Memoriam, Lifestyle, Documents), and the ZeD menu lists it with the apps.
2. The folder. Pass. A real double-click on the icon selected it but did not open it in the test's timing (the icon's
   open was used then). The window reads Lifestyle: Hobbies, 4 items; Music Update, Disco Update, Homestead Update,
   Art Update in a row in the mod's order; the picture box; Close in the band. Nothing plays until one is pointed at.
3. Pointing. Pass, the music aside. The real pointer on Music starts its slideshow in the box, and it moves on to new
   pictures. Home takes over from Music. On Close it all stops and the music volume is back. The help line reads
   "Lifestyle: Hobbies - Music Update".
4. Art. Pass. The mod's count starts at 0, so the secret picture comes on the twelfth click, not the eleventh: after
   11 real clicks Art is still its own picture, and the twelfth turns it (bubble_ee). The same as the mod's own.
5. Disco. Pass at 4K; the ball's hover fails at 1280x800 (sighting a).
   - A real click throws the mod's ball out from Disco's picture. It falls and draws over the desk, and Disco's
     picture dims.
   - It comes to rest at the screen's foot, below the folder (not over the band at either size).
   - A real press grabs it, it goes with the pointer and it falls again when let go. Disco again kicks it up from
     where it lies.
   - At 4K the pointer on the resting ball plays the mod's own slideshow in its frame at the right (lsfz_07), and the
     folder's player stays quiet meanwhile.
   - The ball takes a long time to settle: 17 to 30 s after a throw at 4K, 10 to 20 s at 1280x800, the game at about
     8.4 ms a frame. It bounces and rolls by the mod's own numbers.
6. Leaving. Pass. Escape (a real key), Close (a real click) and another view (Load) each close or leave the folder,
   stop the music and give the volume back. Starting a game was not run (LM.guard is there for it).
7. The pad. Pass. It starts on Music and plays it. Right goes to Disco: the prompt reads A Throw, B Close, and the
   help line says what A does. Down onto Close stops it, and B closes the folder.
8. Lite. Pass. No Lifestyle icon; the mod's four bubbles show over the desk's main view, and the mod's own hover
   works there (its slideshow in its frame, lsfz_10). Put back, the bubbles hide again (the ball stays out).

## The music (Build's question: is it audible)

Not answerable here; it needs Hermit's ear. What the game reports (Dec 3, with the option at 0; Dec 4's run with it
raised is above):
- This machine's music volume is 0. The test sets 0.7 for the run and puts it back.
- The game's own playMusic, called straight at the menu with the volume at 0.7, reports nothing playing
  (isPlayingMusic false, no name). So the folder's music checks are not counted.
- The mod's own bubble in Lite reports the same: its player is on, the volume is 0 (the mod sets 0 before
  playMusic), and no music is reported. The folder does exactly what the mod does.

## Sightings for Build

- a. At 1280x800 the ball at rest gets no slideshow under the pointer. The mod gives each bubble a hover label
  (setMouseOverText, "Lifestyle: Hobbies - Disco Update"). With the ball on the screen's foot the label is pushed up
  over the ball itself, takes the pointer, and the mod's hover never sees it (deck lsfz_07: the dark label over the
  ball). At 4K the label falls clear and the hover works. The label is the mod's own, but ZeD has no tooltips and the
  folder's help line already says it.
- b. At 1280x800 the desk's sticky note covers the Lifestyle label's foot and hides Documents completely (deck
  lsfz_01). The new icon pushed Documents down under the note. At 4K the column has room.

## Notes

- lifestyle_menu.lua (lsm) still expects the bubbles over the desk with ZeD; with piece 5 that is lsf's job. lsm stays
  right for the ZeD-off menu (-NoZeD).
- Not covered: the real double-click opening the folder (selected, not opened, in the test's timing), starting a game
  with music on, whether the music is audible.
