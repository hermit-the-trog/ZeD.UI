# ZeD-UI regression - 2026-12-05 17:03 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-05 17:03:09 |
| Finished | 2026-12-05 17:12:58 (9 min 49 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.20 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_hobbies_zed.txt (7 scripts) |
| Result | **7/7 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 41411 to 41419 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 41418, 41419)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 1 restored)
- keysB42.ini put back byte for byte (the run had changed it)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_art.lua | lsw | PASS | 13 |  |  |
| 4 | lifestyle_playlist.lua | lsj | PASS | 19 |  |  |
| 5 | lifestyle_dj.lua | lsd | PASS | 105 |  |  |
| 6 | lifestyle_workbench.lua | lsi | PASS | 52 |  |  |
| 7 | hud_fade.lua | hf | PASS | 262 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 41411 at 17:04:35

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.20 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 41412 at 17:04:45

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_art.lua (`ZEDQA lsw`) - PASS, 13 s

- go 41413 at 17:04:49

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA lsw PASS the game with ZeD's Lifestyle art support and the mod's art code | ZeD art true, cards true, the mod's true
ZEDQA lsw PASS ZeD shows the art (not in its safe mode)
ZEDQA lsw PASS ZeD has the mod's two openers (Artwork Details, a new piece's name)
ZEDQA lsw PASS two paintings placed by the character (the mod's sprite LS_Painting_6_2_36) | null:LS_Painting_6_2_36:LS_Painting_6_2_36:zombie.iso.IsoObject@710237ad, null:LS_Painting_6_2_36:LS_Painting_6_2_36:zombie.iso.IsoObject@7db013a2
ZEDQA lsw PASS C1. Artwork Details opens the piece's card in the World window | open, World window true
ZEDQA lsw PASS C1. the mod's own Artwork Review window does not show | 0 showing
ZEDQA lsw C. the card's facts: title Sunday at the Strip; made Glasses; beauty 7; quality Excellent; style Pop Art; author Rosa Whitlock; description 101 letters
ZEDQA lsw PASS C2. its title is the piece's name, in the header | Sunday at the Strip
ZEDQA lsw PASS C2. Made as shows the made name, as it differs from the title | Glasses
ZEDQA lsw PASS C2. Beauty | 7
ZEDQA lsw PASS C2. Quality in the mod's words, a good one with the green dot (the header's tag too) | Excellent, positive
ZEDQA lsw PASS C2. Style in the mod's words | Pop Art
ZEDQA lsw PASS C2. Author | Rosa Whitlock
ZEDQA lsw PASS C2. the description under the facts | Cars lined up under a hard sun, painted from the bleachers while the last heat ran. The blue one won.
ZEDQA lsw PASS C2. the World window is whole on the screen | 1929,0 1617x735
ZEDQA lsw shot lswz_01_card_named
ZEDQA lsw PASS C3. Artwork Details on another piece opens its card | true
ZEDQA lsw PASS C3. a piece with no name is titled by its made name, and Made as is left out | title Glasses, made Glasses
ZEDQA lsw PASS C3. no description, none shown | nil
ZEDQA lsw PASS C3. a poor one has the red dot | Poor, danger
ZEDQA lsw shot lswz_02_card_plain
ZEDQA lsw PASS C4. past the mod's 4 tiles the card closes | nil
ZEDQA lsw N0. the mod's own chain in single player (create, its server side, OpenArtworkReview, the name step): whole
ZEDQA lsw PASS N0. in single player the question comes by itself right after the piece is made (no help from the test) | whole
ZEDQA lsw PASS N1. a new piece's name step (the mod's AuthorPainting.createPaintingName) asks ZeD's question | a text question at 1624,970 595x221
ZEDQA lsw PASS N1. the mod's own review window does not show | 0 showing
ZEDQA lsw PASS N1. the title question has the made name filled in | Glasses (1/1) (the item: Glasses (1/1))
ZEDQA lsw PASS N1. 35 letters at most | 35
ZEDQA lsw PASS N1. in the mod's own words | Name this creation:
ZEDQA lsw PASS N1. the question is whole on the screen | 1624,970 595x221
ZEDQA lsw shot lswz_03_q_title
ZEDQA lsw PASS N2. OK goes on to the description question | 1623,921 596x320
ZEDQA lsw PASS N2. 160 letters on 4 lines | max 160, several lines true, lines 4/4
ZEDQA lsw PASS N2. it starts empty
ZEDQA lsw PASS N2. it says the description may be left empty | Describe this piece (you can leave it empty):
ZEDQA lsw PASS N2. the question is whole on the screen | 1623,921 596x320
ZEDQA lsw shot lswz_04_q_description
ZEDQA lsw PASS N3. OK and OK name the piece the mod's way | Night Swim at Rosewood
ZEDQA lsw PASS N3. with its description | Painted the night the pool was still full. The water came out green.
ZEDQA lsw PASS N3. no question left on the screen | nil
ZEDQA lsw PASS N3. once a piece: the name step again for the same piece asks nothing | nil
ZEDQA lsw PASS N4. a second piece asks again | 1624,970 595x221
ZEDQA lsw PASS N4. Cancel on the title asks nothing more | nil
ZEDQA lsw PASS N4. and leaves the piece as made | Glasses (1/1)
ZEDQA lsw PASS N5. a title with the description left empty names it with no description | Kingsmouth Pier, nil
ZEDQA lsw PASS N6. the piece named here shows its name and description on its card | Night Swim at Rosewood
ZEDQA lsw shot lswz_05_card_new
ZEDQA lsw PASS S1. a new sculpture asks ZeD's title question too | 1624,970 595x221
ZEDQA lsw PASS S1. its made name filled in | Garden Giraffe (the item: Garden Giraffe)
ZEDQA lsw shot lswz_06_q_title_sculpture
ZEDQA lsw PASS S2. then its description question | 1623,921 596x320
ZEDQA lsw PASS S3. OK and OK name the sculpture | Tall Order, Clipped from the hedge by the mailbox.
ZEDQA lsw PASS S3. no question left on the screen | nil
ZEDQA lsw PASS N7. every piece asked by itself in single player (four pieces) | whole; whole; whole; whole
ZEDQA lsw N. the mod's chain, piece by piece: whole; whole; whole; whole
ZEDQA lsw PASS no new errors | 0 -> 0
ZEDQA lsw end: 47 pass, 0 fail
ZEDQA lsw VERDICT PASS 47
ZEDQA lsw DONE
```

### 4. lifestyle_playlist.lua (`ZEDQA lsj`) - PASS, 19 s

- go 41414 at 17:05:06

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #4 ok=true
ZEDQA lsj PASS the game with ZeD's Lifestyle playlists and the mod's jukebox menu | ZeD playlists true, the mod's menu true
ZEDQA lsj PASS ZeD shows the playlists (not in its safe mode)
ZEDQA lsj PASS ZeD has the mod's Manage Playlists and Import
ZEDQA lsj the custom song lists filled the add-on way: Disco 15, RB 15, Metal 13, Salsa 19, Pop 74, Beach 21, Classical 16, Country 21, Holiday 10, Jazz 32, Muzak 10, Rap 19, Reggae 9, Rock 35, World 29
ZEDQA lsj PASS the mod's Disco songs are there | 15 songs
ZEDQA lsj PASS a jukebox by the character | recreational_01_0 (the mod's jukebox)
ZEDQA lsj PASS the jukebox is on and powered, as the mod asks
ZEDQA lsj PASS W1. Manage Playlists opens ZeD's window | 1237,548 1365x1064
ZEDQA lsj PASS W1. the mod's own playlists window does not show | 0 showing
ZEDQA lsj PASS W1. titled My Playlists, the mod's words | My Playlists
ZEDQA lsj PASS W1. whole on the screen | 1237,548 1365x1064
ZEDQA lsj PASS W2. four playlist tabs | 4
ZEDQA lsj PASS W2. the 13 styles in the mod's words | CLASSICAL, COUNTRY, DISCO, JAZZ, METAL, POP, RAP, RB&SOUL, REGGAE, ROCK, SALSA, TM/CUSTOM, WORLD
ZEDQA lsj W2. True Music: false
ZEDQA lsj PASS W2. TM/CUSTOM is shut off without True Music | disabled true
ZEDQA lsj PASS W2. it opens on Disco with its songs | Disco, 15
ZEDQA lsj PASS W2. on the first playlist, empty
ZEDQA lsj PASS W2. Cancel and Save in the band, Save the main one
ZEDQA lsj PASS M1. a click picks a song and Add comes on | disco
ZEDQA lsj PASS M2. Add puts it in the playlist and out of the songs | 1 in the playlist
ZEDQA lsj PASS M3. a double click adds | 2 in the playlist
ZEDQA lsj PASS M4. a click picks a playlist song and Remove comes on | disco
ZEDQA lsj PASS M4. Remove takes it out and back to the songs | 1 in the playlist
ZEDQA lsj PASS M5. a double click removes | 0 in the playlist
ZEDQA lsj PASS M6. three songs in the playlist | 3
ZEDQA lsj PASS M7. Listen plays the picked song | disco11, playing true
ZEDQA lsj PASS M7. and the button turns into Stop | Stop
ZEDQA lsj shot lsjz_01_mouse_listening
ZEDQA lsj PASS M7. Stop stops it and turns back into Listen | Listen
ZEDQA lsj PASS M8. Find keeps the songs with those letters | 'disco12': 1 of 12
ZEDQA lsj PASS M8. emptied, all the songs are back | 12
ZEDQA lsj PASS M9. a style shows its songs | Rock, 35
ZEDQA lsj PASS M9. TM/CUSTOM does nothing without True Music | Rock
ZEDQA lsj PASS M9. back to Disco | Disco
ZEDQA lsj PASS M10. the second tab: its name in the box, its songs (none yet) | Playlist2
ZEDQA lsj PASS M10. the name keeps 20 letters | 'Road Trip Mixtape Fo'
ZEDQA lsj PASS M10. two songs in the second playlist | 2
ZEDQA lsj shot lsjz_02_mouse_second_tab
ZEDQA lsj PASS M10. back on the first: its name and its three songs | Playlist1
ZEDQA lsj PASS M11. Save closes the window
ZEDQA lsj PASS M11. Save keeps all four, names and songs (the player's own) | Road Trip Mixtape Fo, 3 and 2 songs
ZEDQA lsj PASS M12. opened again: the saved playlists
ZEDQA lsj PASS M12. Reset is off while nothing changed
ZEDQA lsj PASS M12. Clear empties it and Reset comes on | 0
ZEDQA lsj PASS M12. Reset brings the saved songs back | 3
ZEDQA lsj PASS M13. Cancel closes it and keeps nothing | 3 songs kept
ZEDQA lsj PASS M13. Escape closes it
ZEDQA lsj PASS M13. and the pause menu stays shut
ZEDQA lsj PASS E. the name box takes the typing
ZEDQA lsj shot lsjz_03_escape_typing_name
ZEDQA lsj PASS E. Escape in the name box keeps the window open
ZEDQA lsj PASS E. and lets go of the box
ZEDQA lsj PASS E. the pause menu stays shut
ZEDQA lsj shot lsjz_04_escape_name_let_go
ZEDQA lsj PASS E. a second Escape closes it (the name box)
ZEDQA lsj PASS E. the pause menu stays shut (the name box)
ZEDQA lsj PASS E. Find takes the typing
ZEDQA lsj PASS E. Escape in Find keeps the window open
ZEDQA lsj PASS E. and lets go of the box
ZEDQA lsj PASS E. the pause menu stays shut
ZEDQA lsj shot lsjz_05_escape_find_let_go
ZEDQA lsj PASS E. a second Escape closes it (Find)
ZEDQA lsj PASS E. the pause menu stays shut (Find)
ZEDQA lsj PASS M13. the close box closes it
ZEDQA lsj PASS P1. the pad lands on the first song | songs 1
ZEDQA lsj PASS P1. its prompts: A Add, X Listen, B Cancel | A Add, X Listen, B Cancel
ZEDQA lsj shot lsjz_06_pad_first_song
ZEDQA lsj PASS P1. the pad's Start pauses the game (the pad's own pause), the window stays | pause calls 1
ZEDQA lsj PASS P2. Down steps to the next song | 2
ZEDQA lsj PASS P3. A adds it | disco12
ZEDQA lsj PASS P4. Right goes to the playlist's songs | pl 2
ZEDQA lsj PASS P4. A Remove there | A Remove, X Listen, B Cancel
ZEDQA lsj PASS P5. X listens to it | disco1
ZEDQA lsj shot lsjz_07_pad_playlist_listening
ZEDQA lsj PASS P5. X again stops it
ZEDQA lsj PASS P6. A takes it out of the playlist | 3 left
ZEDQA lsj PASS P7. Left goes back to the songs | songs
ZEDQA lsj PASS P7. Left again goes to the styles | styles 2
ZEDQA lsj PASS P8. Down along the styles reaches TM/CUSTOM | 12
ZEDQA lsj PASS P8. its reason on the help line (the mod's words) | True Music mod not found
ZEDQA lsj PASS P8. the reason leads the pad's line | True Music mod not found
ZEDQA lsj PASS P8. cut to its room, clear of the prompts | note 268 px, room 1213 px
ZEDQA lsj PASS P8. no A there (it does nothing) | [True Music mod not found], B Cancel
ZEDQA lsj shot lsjz_08_pad_tm_reason
ZEDQA lsj PASS P8. A on it does nothing without True Music | Disco
ZEDQA lsj PASS P9. Up off the styles reaches the tabs | tab1
ZEDQA lsj PASS P9. A Select on a tab | A Choose, B Cancel
ZEDQA lsj PASS P9. A opens that playlist | 2
ZEDQA lsj PASS P10. Up from the first song reaches Find | find
ZEDQA lsj PASS P10. A Keyboard on it | A Keyboard, B Cancel
ZEDQA lsj PASS P10. A brings the pad keyboard to Find | 1
ZEDQA lsj PASS P11. Right from Find reaches the name | name
ZEDQA lsj PASS P11. A brings the pad keyboard to the name | 1
ZEDQA lsj shot lsjz_09_pad_name
ZEDQA lsj PASS P12. B is Cancel: closed, nothing kept | 3 songs kept
ZEDQA lsj PASS I1. Import over a playlist with songs asks ZeD's question | 1638,927 566x306
ZEDQA lsj PASS I1. the mod's own panel does not show | 0 showing
ZEDQA lsj PASS I1. with the mod's lines and the playlist's name | About to overwrite existing playlist: / Playlist1 / Previous music selection will be replaced / Are you sure?
ZEDQA lsj PASS I1. whole on the screen | 1638,927 566x306
ZEDQA lsj shot lsjz_10_import_question
ZEDQA lsj PASS I2. No keeps the playlist as it was | 3 songs, 0 halo lines
ZEDQA lsj PASS I3. Yes copies the jukebox's songs | 4 songs
ZEDQA lsj PASS I3. the mod's two halo lines say how many | New playlist imported with / 4 songs
ZEDQA lsj PASS I4. into an empty playlist: no question (the mod's own)
ZEDQA lsj PASS I4. the songs copied and the halo lines | 4 songs, 2 halo lines
ZEDQA lsj PASS no new errors | 0 -> 0
ZEDQA lsj end: 94 pass, 0 fail
ZEDQA lsj VERDICT PASS 94
ZEDQA lsj DONE
```

### 5. lifestyle_dj.lua (`ZEDQA lsd`) - PASS, 105 s

- go 41415 at 17:05:28

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA lsd PASS the game with ZeD's booth (punch 287) and the mod's DJ booth | ZeD's booth true, its plate true, the mod's true
ZEDQA lsd PASS ZeD looks after the deck (not in its safe mode)
ZEDQA lsd PASS ZeD has the mod's deck
ZEDQA lsd PASS the plate is 776x358 with 41 controls | 776x358, 41
ZEDQA lsd the character's Music level 0; the mod's moodles true
ZEDQA lsd a controller joined to the character: false
ZEDQA lsd PASS a DJ booth by the character (the mod's ls_djbooth_01_1)
ZEDQA lsd PASS the mod's DJ playing queued (a slow track) | slow1
ZEDQA lsd PASS A1. playing the booth puts up ZeD's booth | 1552x744
ZEDQA lsd A1. the mod's deck read Music 0; the character goes to Music 10 now (see the head)
ZEDQA lsd PASS A1: the plate at a whole multiple with the close box's lid over it | 1552x744 at 2x (the scale's own 2, root 1.75); the lid 28; screen 3840x2160
ZEDQA lsd PASS A1: the scale's own multiple, a step smaller only where it would not fit | 1552x744 at 2x (the scale's own 2, root 1.75); the lid 28; screen 3840x2160
ZEDQA lsd PASS A1: the booth is whole on the screen | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS A1: clear of the character (under the feet) | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS A1: 16u under the feet, where it fits | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS A1: an ordinary window, not always on top | always on top false (ZeD's mark nil); under the feet
ZEDQA lsd PASS A2. no mod art: the mod's pictures and buttons are all hidden | 0 of 66 shown
ZEDQA lsd PASS A2. the booth's 41 controls, each with the mod's control behind it (the bank keys once a mode is on) | 41 controls; none behind: none
ZEDQA lsd PASS A3. the close box is drawn at the booth's top left, in its lid over the plate | 0,0 23x23; the lid 28; drawn 17
ZEDQA lsd PASS A2. two frames drawn: the booth's plate and its state pictures, none of the mod's art | 18 of the booth's (the plate 2 times), 0 of the mod's; first djbooth/booth.png; other none
ZEDQA lsd the plate on the screen: 1144,1192 1552x716 (2x)
ZEDQA lsd A2. the plate: speed_1 nofloor arm_0 arm_1
ZEDQA lsd shot lsdz_01_booth_up
ZEDQA lsd PASS B1. both records turn while it plays, the arms down on them | frames 2,2 -> 6,6; speed_1 nofloor arm_0 arm_1
ZEDQA lsd PASS B1. the mixer's meters move | 6,7
ZEDQA lsd PASS D2. the camera zoomed | 1.00 -> 1.50
ZEDQA lsd PASS D2 zoomed out: the booth is whole on the screen | booth 1144,1145 1552x744; screen 3840x2160; feet y 1117, head y 1038; under the feet
ZEDQA lsd PASS D2 zoomed out: clear of the character (under the feet) | booth 1144,1145 1552x744; screen 3840x2160; feet y 1117, head y 1038; under the feet
ZEDQA lsd PASS D2 zoomed out: 16u under the feet, where it fits | booth 1144,1145 1552x744; screen 3840x2160; feet y 1117, head y 1038; under the feet
ZEDQA lsd PASS D2 zoomed out: an ordinary window, not always on top | always on top false (ZeD's mark nil); under the feet
ZEDQA lsd shot lsdz_02_booth_zoomed
ZEDQA lsd D2. zoom back 1.00 (was 1.00)
ZEDQA lsd PASS D2 zoomed back: the booth is whole on the screen | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D2 zoomed back: clear of the character (under the feet) | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D2 zoomed back: 16u under the feet, where it fits | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D2 zoomed back: an ordinary window, not always on top | always on top false (ZeD's mark nil); under the feet
ZEDQA lsd PASS W1. the Character window closed before it opens over the booth | open at the start true
ZEDQA lsd PASS W1. the Character window opens
ZEDQA lsd PASS W1. the Character window over the booth's half, clear of the character | the window 1134,1168 777x735 (its own place 1134,0); over the booth 767x735; the booth always on top false; drawn over the booth: ZeD_Window 1134,1168 777x735 (list 68)
ZEDQA lsd PASS W1. the Character window opened over the booth covers it (the booth an ordinary window) | the window 1134,1168 777x735 (its own place 1134,0); over the booth 767x735; the booth always on top false; drawn over the booth: ZeD_Window 1134,1168 777x735 (list 68)
ZEDQA lsd shot lsdz_03_char_window_over
ZEDQA lsd PASS W1. the Character window back as it was (open at its own place, or closed) | open at the start true; now 1134,0
ZEDQA lsd PASS C1. disc_A (Disc Scratch): a click on the record is the mod's scratch (its key 79, its disc turned over) and rocks it | keys 79; UI sounds none; world sounds scratch5; the mod's disc 1 -> 2; rock 7
ZEDQA lsd PASS C1. disc_B (Disc Scratch): a click on the record is the mod's scratch (its key 79, its disc turned over) and rocks it | keys 79; UI sounds none; world sounds scratch4; the mod's disc 1 -> 2; rock 7
ZEDQA lsd PASS C1. drum_0 (Kick) plays the mod's key 45, its sound, and sinks | keys 45; UI sounds none; world sounds kickdrum
ZEDQA lsd PASS C1. drum_1 (Electric Kick) plays the mod's key 44, its sound, and sinks | keys 44; UI sounds none; world sounds electronickick
ZEDQA lsd PASS C1. drum_2 (Safari Kick) plays the mod's key 46, its sound, and sinks | keys 46; UI sounds none; world sounds safarikick
ZEDQA lsd PASS C1. drum_3 (Snare) plays the mod's key 48, its sound, and sinks | keys 48; UI sounds none; world sounds snare
ZEDQA lsd PASS C1. drum_4 (Electric Snare) plays the mod's key 47, its sound, and sinks | keys 47; UI sounds none; world sounds electronicsnaredrum
ZEDQA lsd PASS C1. drum_5 (Snap) plays the mod's key 49, its sound, and sinks | keys 49; UI sounds none; world sounds percussionsnap
ZEDQA lsd PASS C1. drum_6 (Clap) plays the mod's key 50, its sound, and sinks | keys 50; UI sounds none; world sounds electronicclap
ZEDQA lsd PASS C1. drum_7 (Open Hat) plays the mod's key 51, its sound, and sinks | keys 51; UI sounds none; world sounds openhat
ZEDQA lsd PASS C1. bank_A with no loop mode on: the mod's error sound | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. bank_B with no loop mode on: the mod's error sound | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. bank_C with no loop mode on: the mod's error sound | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. bank_D with no loop mode on: the mod's error sound | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. mode_0 (key 1, Music 2) below its level: the mod's error sound, its lamp dark | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the deck's Music 0
ZEDQA lsd PASS C1. mode_1 (key 2, Music 4) below its level: the mod's error sound, its lamp dark | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the deck's Music 0
ZEDQA lsd PASS C1. mode_2 (key 3, Music 6) below its level: the mod's error sound, its lamp dark | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the deck's Music 0
ZEDQA lsd PASS C1. mode_3 (key 4, Music 8) below its level: the mod's error sound, its lamp dark | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the deck's Music 0
ZEDQA lsd PASS C1. STOP is the mod's Stop Loop (its key 41, its sound) | keys 41; UI sounds JukeboxTurnOff; world sounds none
ZEDQA lsd PASS C1. CUSTOM with nothing recorded: the mod's error sound | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. REC below Music 5: the mod's error sound, REC dark | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the deck's Music 0
ZEDQA lsd PASS C1. TEMPO down (Slow down) is the mod's slow down | keyUP nil, keyDOWN true, keyLEFTRIGHT nil; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS C1. TEMPO up (Speed up) is the mod's song change (at speed 1 with Music 0; faster needs Music 3) | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS C1. fx_0 (Rewind) plays the mod's key 80, its sound, and sinks | keys 80; UI sounds none; world sounds rewind1
ZEDQA lsd PASS C1. fx_1 (Woosh) plays the mod's key 81, its sound, and sinks | keys 81; UI sounds none; world sounds woosh1
ZEDQA lsd PASS C1. fx_2 (Impact) plays the mod's key 75, its sound, and sinks | keys 75; UI sounds none; world sounds impact5
ZEDQA lsd PASS C1. fx_3 (Crowd) plays the mod's key 76, its sound, and sinks | keys 76; UI sounds none; world sounds crowd1
ZEDQA lsd PASS C1. fx_4 (War) plays the mod's key 77, its sound, and sinks | keys 77; UI sounds none; world sounds war3
ZEDQA lsd PASS C1. fx_5 (Synth) plays the mod's key 71, its sound, and sinks | keys 71; UI sounds none; world sounds synth1
ZEDQA lsd PASS C1. fx_6 (Airhorn) plays the mod's key 72, its sound, and sinks | keys 72; UI sounds none; world sounds airhorn2
ZEDQA lsd PASS C1. fx_7 (Sirens) plays the mod's key 73, its sound, and sinks | keys 73; UI sounds none; world sounds siren1
ZEDQA lsd PASS C1. light rocker 1 with no Disco Floor: the mod's error sound, every lamp red | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. light rocker 2 with no Disco Floor: the mod's error sound, every lamp red | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. light rocker 3 with no Disco Floor: the mod's error sound, every lamp red | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. light rocker 4 with no Disco Floor: the mod's error sound, every lamp red | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. light rocker 5 with no Disco Floor: the mod's error sound, every lamp red | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. light rocker 6 with no Disco Floor: the mod's error sound, every lamp red | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS C1. track_0_prev (Change the song) is the mod's song change and CD half 1 counts 1 -> 9 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the half reads 9; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS C1. track_0_next (Change the song) is the mod's song change and CD half 1 counts 9 -> 1 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the half reads 1; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS C1. track_1_prev (Change the song) is the mod's song change and CD half 2 counts 1 -> 9 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the half reads 9; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS C1. track_1_next (Change the song) is the mod's song change and CD half 2 counts 9 -> 1 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the half reads 1; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS C1. every pad came back up | none sunk
ZEDQA lsd PASS C3. a right click on a drum pad below Music 5: the mod's error sound, nothing records | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the deck's Music 0
ZEDQA lsd PASS C3. a right click on an effects pad below Music 5: silent, nothing records | keys none; UI sounds none; world sounds none
ZEDQA lsd C2. record B scratched: keys 79; UI sounds none; world sounds scratch2
ZEDQA lsd PASS C2. the scratch rocks record B back and forth, then it turns on | 8 moves in 600 ms; the rock left 0
ZEDQA lsd PASS X1. a press on the close box, then a click on Kick: Kick plays and the booth stays (no hold left over) | the box held true; keys 45; UI sounds none; world sounds kickdrum
ZEDQA lsd PASS X2. a click on the close box closes the booth
ZEDQA lsd X2. after the close box the playing goes on: true (the mod's own Close is the same)
ZEDQA lsd PASS S2. the first playing stopped
ZEDQA lsd PASS S2. the character's Music is 10 (it was 0) | 10
ZEDQA lsd PASS S2. a Disco Floor by the booth (the mod's LS_Disco_0, its master tile) | Disco Floor
ZEDQA lsd PASS S2. the playing again
ZEDQA lsd PASS S2. the booth is up again
ZEDQA lsd PASS S2. the mod's deck reads Music 10 | 10
ZEDQA lsd PASS S2. the mod found the floor: the light lamps are not red | the mod's floor true; speed_1 arm_0 arm_1
ZEDQA lsd PASS T1. TEMPO up: the mod's speed 1 -> 2, the tempo digit reads 2 | keyUP true, keyDOWN nil, keyLEFTRIGHT nil; keys none; UI sounds UIActivateButton; world sounds none; speed_2 arm_0 arm_1
ZEDQA lsd PASS L1. at Music 4 key 2 (DREAM, Music 4) switches on: its lamp, the mod's sound, the LCD reads DREAM:- | keys 41; UI sounds JukeboxTurnOn; world sounds none; LCD DREAM:-
ZEDQA lsd PASS L1. at Music 4 key 3 (ELECTRO, Music 6) refuses: the mod's error sound, its lamp dark | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd PASS L2. key 1 switches to DRUMS (DREAM goes off), the LCD reads DRUMS:- | keys 41; UI sounds JukeboxTurnOn; world sounds none; LCD DRUMS:-
ZEDQA lsd PASS L2. BANK A plays the DRUMS loop A (the mod's key 2), the LCD reads DRUMS:A | keys 2; UI sounds none; world sounds none; LCD DRUMS:A
ZEDQA lsd PASS L2. BANK B plays the DRUMS loop B (the mod's key 3), the LCD reads DRUMS:B | keys 3; UI sounds none; world sounds none; LCD DRUMS:B
ZEDQA lsd PASS L2. BANK C plays the DRUMS loop C (the mod's key 4), the LCD reads DRUMS:C | keys 4; UI sounds none; world sounds none; LCD DRUMS:C
ZEDQA lsd PASS L2. DRUMS has no D: the error sound, the LCD keeps DRUMS:C | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; LCD DRUMS:C
ZEDQA lsd PASS L3. key 2 then BANK D: the DREAM loop D (the mod's key 8), the LCD reads DREAM:D | keys 8; UI sounds none; world sounds none; LCD DREAM:D
ZEDQA lsd PASS L3. key 4 (LOFI, Music 8) then BANK A: the LOFI loop A (the mod's key 19), the LCD reads LOFI:A | keys 19; UI sounds none; world sounds none; LCD LOFI:A
ZEDQA lsd PASS L4. key 3 on, then again: ELECTRO off (no lamp, the LCD blank), as the mod's own key | speed_2 arm_0 arm_1
ZEDQA lsd PASS L4. key 3 then BANK B: the ELECTRO loop B (the mod's key 10), the LCD reads ELECTRO:B | keys 10; UI sounds none; world sounds none; LCD ELECTRO:B
ZEDQA lsd shot lsdz_04_electro_b
ZEDQA lsd PASS G1. with a floor, rocker 4 (ELEC 1) lights and the booth's light style is the mod's electronic1 (what the floor shows) | keys none; UI sounds UI_Button_SELECT; world sounds none; style electronic1; speed_2 mode_2 lcd_ELECTRO:B light_3 arm_0 arm_1
ZEDQA lsd PASS G1. another rocker straight after: the mod's error sound (its rest between changes), ELEC 1 stays lit | keys none; UI sounds UI_DJBooth_ERROR; world sounds none; the mod's rest 100
ZEDQA lsd G1. the floor after ELEC 1 (the mod's own state): on on, mode rippleElec1, main light 3
ZEDQA lsd PASS G2. after the mod's rest, rocker 2 (DISCO) lights, ELEC 1 goes out, the style is disco | keys none; UI sounds UI_Button_SELECT; world sounds none; style disco; speed_2 mode_2 lcd_ELECTRO:B light_1 arm_0 arm_1
ZEDQA lsd G3. the floor after DISCO (the mod's own state): on on, mode wavyCheckersDisco, main light 3; its square has power false
ZEDQA lsd PASS G3. the floor's scheme follows the rocker: ELEC 1 then DISCO | rippleElec1 -> wavyCheckersDisco
ZEDQA lsd PASS R1. a right click on Kick records (the mod's Record Loop): REC lit, the LCD reads REC, MEMORY 1 lit | keys none; UI sounds UI_Button_SELECT; world sounds none; LCD REC; memory 1
ZEDQA lsd shot lsdz_05_recording
ZEDQA lsd PASS R1. REC again stops the recording: REC out, MEMORY 1 stays lit, the LCD back to ELECTRO:B | keys none; UI sounds UI_Button_SELECT; world sounds none; LCD ELECTRO:B; memory 1
ZEDQA lsd R1. played while recording: keys 44; UI sounds none; world sounds electronickick / keys 48; UI sounds none; world sounds snare
ZEDQA lsd PASS R2. a right click on an effects pad (Rewind) at Music 10: silent, nothing records, MEMORY 1 alone | keys none; UI sounds none; world sounds none; LCD ELECTRO:B; memory 1
ZEDQA lsd PASS R2. a right click on a drum pad (Safari Kick) records the second loop: REC lit, MEMORY 2 lit | keys none; UI sounds UI_Button_SELECT; world sounds none; LCD REC; memory 2
ZEDQA lsd PASS R2. REC stops it: MEMORY 1 and 2 stay lit | keys none; UI sounds UI_Button_SELECT; world sounds none; LCD ELECTRO:B; memory 2
ZEDQA lsd R2. the plate like the mockup: speed_2 mode_2 lcd_ELECTRO:B mem_2 light_1 arm_0 arm_1
ZEDQA lsd the plate on the screen: 1144,1192 1552x716 (2x)
ZEDQA lsd shot lsdz_06_like_mockup
ZEDQA lsd PASS R3. CUSTOM plays the recordings: the LCD reads CUSTOM | keys none; UI sounds JukeboxTurnOff; world sounds none; LCD CUSTOM
ZEDQA lsd PASS R3. the recording plays back by itself: the mod's pad keys, and their pads sink | keys 49; sunk drum_5
ZEDQA lsd shot lsdz_07_custom
ZEDQA lsd PASS R4. STOP: the playback stops and the MEMORY lamps go out (the mod's Stop Loop) | keys 41; UI sounds JukeboxTurnOff; world sounds none; LCD ELECTRO:-; memory 0
ZEDQA lsd PASS T2. TEMPO up: the mod's speed 2 -> 3, the tempo digit reads 3 | keyUP true, keyDOWN nil, keyLEFTRIGHT nil; keys none; UI sounds UIActivateButton; world sounds none; speed_3 mode_2 lcd_ELECTRO:- light_1 arm_0 arm_1
ZEDQA lsd shot lsdz_08_tempo_3
ZEDQA lsd PASS T3. TEMPO down: the mod's speed 3 -> 2, the tempo digit reads 2 | keyUP nil, keyDOWN true, keyLEFTRIGHT nil; keys none; UI sounds UIActivateButton; world sounds none; speed_2 mode_2 lcd_ELECTRO:- light_1 arm_0 arm_1
ZEDQA lsd PASS T4. TEMPO down: the mod's speed 2 -> 1, the tempo digit reads 1 | keyUP nil, keyDOWN true, keyLEFTRIGHT nil; keys none; UI sounds UIActivateButton; world sounds none; speed_1 mode_2 lcd_ELECTRO:- light_1 arm_0 arm_1
ZEDQA lsd PASS T5. TEMPO down from 1 (the house mix): the mod's speed 1 -> 1, the tempo digit reads 1 | keyUP nil, keyDOWN true, keyLEFTRIGHT nil; keys none; UI sounds UIActivateButton; world sounds none; speed_1 mode_2 lcd_ELECTRO:- light_1 arm_0 arm_1
ZEDQA lsd PASS K1. TRACK forward on the left CD half: the mod changes the song and CD half 1 reads 2 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the song slow4 -> slow2; the half 2; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd NOTE K2. TRACK forward again during the mod's rest (its keyPause true): the song stayed, the left half reads 3; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS K3. TRACK back on the right CD half: the mod changes the song and CD half 2 reads 9 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the song slow2 -> slow4; the half 9; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd shot lsdz_09_tracks
ZEDQA lsd PASS M1. a miss (the mod's fail sound plays): MISS lit, both arms up | fail track_0_3 track_1_9 mode_2 lcd_ELECTRO:- light_1
ZEDQA lsd PASS M1. a pad during the miss: the mod's error sound, no beat | keys none; UI sounds UI_DJBooth_ERROR; world sounds none
ZEDQA lsd shot lsdz_10_miss
ZEDQA lsd PASS M1. the records stand still in the miss | frames 5,5 -> 5,5; the miss true
ZEDQA lsd PASS M2. the next song: MISS out, the arms down again | speed_1 track_0_3 track_1_9 mode_2 lcd_ELECTRO:- light_1 arm_0 arm_1
ZEDQA lsd the real pointer: move 1393 1849
ZEDQA lsd PASS Q1. the real pointer over CLAP: the booth has it (the hover wash on CLAP) | over true, under it drum_6
ZEDQA lsd shot lsdz_11_hover
ZEDQA lsd the real pointer: left 1393 1849
ZEDQA lsd PASS Q2. a real click on CLAP plays the mod's Clap (key 50) and sinks it | keys 50
ZEDQA lsd the real pointer: right 1479 1849
ZEDQA lsd PASS Q3. a real right click on OPEN HAT records: REC lit, the LCD reads REC | speed_1 track_0_3 track_1_9 mode_2 lcd_REC mem_1 rec light_1 arm_0 arm_1
ZEDQA lsd the real pointer: left 1609 1859
ZEDQA lsd PASS Q3. a real click on REC stops it | speed_1 track_0_3 track_1_9 mode_2 lcd_ELECTRO:- mem_1 light_1 arm_0 arm_1
ZEDQA lsd the real pointer: left 1155 1175
ZEDQA lsd PASS Q4. a real click on the close box closes the booth
ZEDQA lsd PASS S3. the second playing stopped
ZEDQA lsd PASS S3. the playing again (for the pad)
ZEDQA lsd PASS S3. the booth is up again
ZEDQA lsd PASS P0. no controller here: the booth takes none and the mouse works it | nil
ZEDQA lsd PASS P0: the plate at a whole multiple with the close box's lid over it and the strip under it | 1552x786 at 2x (the scale's own 2, root 1.75); the lid 28, the strip 42; screen 3840x2160
ZEDQA lsd PASS P0: the scale's own multiple, a step smaller only where it would not fit | 1552x786 at 2x (the scale's own 2, root 1.75); the lid 28, the strip 42; screen 3840x2160
ZEDQA lsd PASS P0 with the strip: the booth is whole on the screen | booth 1144,1164 1552x786; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS P0 with the strip: clear of the character (under the feet) | booth 1144,1164 1552x786; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS P0 with the strip: 16u under the feet, where it fits | booth 1144,1164 1552x786; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS P0 with the strip: an ordinary window, not always on top | always on top false (ZeD's mark nil); under the feet
ZEDQA lsd PASS P1. the first D-pad lands on Kick | drum_0
ZEDQA lsd PASS P1. the strip names it in the mod's words | Kick
ZEDQA lsd PASS P1. the prompts: A Press, X Record Loop, B Close | A Press, X Record Loop, B Close
ZEDQA lsd shot lsdz_12_pad_kick
ZEDQA lsd PASS P1. every control has its name for the strip (the pads the mod's words, the arrows ZeD's) | all 41
ZEDQA lsd PASS P2. the D-pad reaches every control from Kick | 41 of 41
ZEDQA lsd PASS P2. the D-pad walks the plate: Right, Left, Down, Up, Up (the record), Down (the pad under its middle) | Right drum_1, Left drum_0, Down drum_4, Up drum_0, Up disc_A, Down drum_2
ZEDQA lsd PASS M3. the pad's mark is drawn on every control | 41 of 41
ZEDQA lsd PASS M3. no mark runs below the plate into the strip | all end by 737, the plate's foot 744
ZEDQA lsd PASS M3. no mark runs past the booth's sides | none
ZEDQA lsd PASS M3. the hand's pass runs on the booth (its overlay, after the controls draw) | 74 passes
ZEDQA lsd PASS P3. A on Kick plays it and sinks it | keys 45; UI sounds none; world sounds kickdrum
ZEDQA lsd PASS P4. X on a drum pad (Electric Kick) records: REC lit, the LCD reads REC | keys none; UI sounds UI_Button_SELECT; world sounds none; LCD REC
ZEDQA lsd PASS P4. A on REC stops it | keys none; UI sounds UI_Button_SELECT; world sounds none
ZEDQA lsd PASS P4. on an effects pad (Woosh): the prompts A Press, B Close (no X), and X is silent with no REC | prompts A Press, B Close; keys none; UI sounds none; world sounds none; LCD nil
ZEDQA lsd shot lsdz_13_pad_fx
ZEDQA lsd PASS P5. on a loop key: no X prompt, and X does nothing | prompts A B; keys none; UI sounds none; world sounds none
ZEDQA lsd PASS P5. A on key 1 switches DRUMS on | keys 41; UI sounds JukeboxTurnOn; world sounds none; LCD DRUMS:-
ZEDQA lsd P6. the pad on record A: Disc Scratch; prompts A Press, B Close
ZEDQA lsd shot lsdz_14_pad_disc
ZEDQA lsd PASS P6. B closes the booth
ZEDQA lsd PASS S4. the third playing stopped
ZEDQA lsd PASS S4. the playing again (for safe mode)
ZEDQA lsd PASS S4. the booth is up again
ZEDQA lsd PASS S4. ZeD's booth (the mod's pictures hidden) | 0 of 66 shown
ZEDQA lsd PASS Z1. safe mode for windows gives back the mod's deck: all its pictures and buttons, its own size | switch 2; 66 of 66 shown; 860x320 at 1144,1164
ZEDQA lsd PASS Z1. in safe mode the mod's deck is an ordinary window, not always on top | always on top false (ZeD's mark nil)
ZEDQA lsd PASS Z1. ZeD's plate is not drawn over the mod's deck | 0 of the booth's pictures drawn
ZEDQA lsd shot lsdz_15_safe_mod_deck
ZEDQA lsd PASS Z2. safe mode off again: ZeD's booth comes back | switch 1; 0 of 66 shown; 1552 wide at 2x
ZEDQA lsd PASS Z2 back in ZeD: the booth is whole on the screen | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS Z2 back in ZeD: clear of the character (under the feet) | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS Z2 back in ZeD: 16u under the feet, where it fits | booth 1144,1164 1552x744; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS Z2 back in ZeD: an ordinary window, not always on top | always on top false (ZeD's mark nil); under the feet
ZEDQA lsd shot lsdz_16_back_zed
ZEDQA lsd PASS E1. when the playing stops, the booth goes
ZEDQA lsd Music put back to 0 (was 0)
ZEDQA lsd PASS no new errors | 0 -> 0
ZEDQA lsd end: 167 pass, 0 fail
ZEDQA lsd VERDICT PASS 167
ZEDQA lsd DONE
```

### 6. lifestyle_workbench.lua (`ZEDQA lsi`) - PASS, 52 s

- go 41416 at 17:07:16

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #6 ok=true
ZEDQA lsi PASS the game with the mod's invention workbench and ZeD's window for it | the mod's true, ZeD's true
ZEDQA lsi PASS ZeD looks after the workbench (not in its safe mode)
ZEDQA lsi PASS an empty invention workbench by the character (the mod's LS_Inventions_5) | its names Invention / Station
ZEDQA lsi the character's Inventing level 0; the mod's moods true
ZEDQA lsi PASS M1. the workbench's menu has the mod's Research and Production | Research true, Production true
ZEDQA lsi M1. inventions known at the start: 0
ZEDQA lsi PASS M1. with nothing invented both are off | Research off true, Production off true
ZEDQA lsi PASS M1. Research says why (the mod's words) | Must invent a complex gadget first.
ZEDQA lsi shot lsiz_01_menu_nothing_known
ZEDQA lsi PASS M2. the mod's debug entry Learn All is there (debug game)
ZEDQA lsi PASS M2. Learn All taught the inventions | 0 -> 79
ZEDQA lsi PASS M2. then Research and Production are on | Research off false, Production off false
ZEDQA lsi shot lsiz_02_menu_known
ZEDQA lsi PASS M3. ZeD's menu tells the mod whose menu it was (split screen: set before the entry runs) | 0
ZEDQA lsi PASS W1. Research from the menu opens ZeD's workbench window | 1115,615 1610x929
ZEDQA lsi PASS W1. the mod's own windows do not show | 0 showing
ZEDQA lsi PASS W2. titled with the workbench's name (the mod's) | Invention Workbench
ZEDQA lsi PASS W3. Research and Production as tabs, Research open | 2 tabs, open research
ZEDQA lsi PASS W4. three columns side by side inside the window | left 21+368, middle 410+508, details 939+650; window 1610
ZEDQA lsi PASS W4. the columns' heads in words | Inventions, Improvements, Categories, Things to make
ZEDQA lsi PASS W5. the left column lists the inventions | 5 (known 5)
ZEDQA lsi PASS W5. the middle lists the picked one's improvements, each with its level | 10 rows, the first Cheaper Procedures 0/10
ZEDQA lsi PASS W6. the details are the picked improvement's | Cheaper Procedures
ZEDQA lsi W6. its details' parts: Skills Required, Estimated Costs; time ~58.33 min
ZEDQA lsi PASS W6. the time in minutes (the mod's word) | ~58.33 min
ZEDQA lsi PASS W7. the band has Cancel and Start
ZEDQA lsi PASS W8. the window is whole on the screen | 1115,615 1610x929
ZEDQA lsi shot lsiz_03_research
ZEDQA lsi PASS W9. a click on another invention changes the middle and the details | Cheaper Procedures -> Fuel Efficiency
ZEDQA lsi W10. a locked improvement at 1,7, one short of skills at 1,1
ZEDQA lsi PASS W10. a locked improvement can be picked | Fuel Recirculator
ZEDQA lsi PASS W10. its details say why (the mod's words) | Special Improvement Research more improvements to unlock. - 3 improvement(s) at research level 3 or higher (any) - Fuel Efficiency (improvement) at research level 5 or higher - Special Limit: 1
ZEDQA lsi PASS W10. Start is off, for that reason | false
ZEDQA lsi shot lsiz_04_locked_improvement
ZEDQA lsi PASS W11. one short of skills: Start is off and says so | Your skills are not high enough for its next level yet.
ZEDQA lsi PASS W11. its skills show have/need with a status square | 2 short
ZEDQA lsi shot lsiz_05_skills_short
ZEDQA lsi PASS W12. the Production tab opens | production
ZEDQA lsi PASS W12. the categories down the left (the mod's words) | Gadgets, Curios, Toys, Costumes
ZEDQA lsi PASS W12. the things to make and the picked one's details | 5 things; Thinking Cap
ZEDQA lsi PASS W12. on the same invention as Research | NeuralHat -> NeuralHat
ZEDQA lsi PASS W12. Start is on for a thing to make | Start production on the selected item.
ZEDQA lsi W12. the band's time: Time: ~37.04 min
ZEDQA lsi shot lsiz_06_production
ZEDQA lsi PASS W13. the Research tab opens again | research
ZEDQA lsi PASS W14. Cancel closes it
ZEDQA lsi PASS W15. Escape closes it
ZEDQA lsi PASS W15. and the pause menu stays shut
ZEDQA lsi PASS W16. the character getting busy (sneaking, as the mod counts it) closes it
ZEDQA lsi W17 probe: the window holds the bench the test placed: true; RemoveTileObject ran; still on its square: false, the mod's isObjOnSqr false, isValidObj true, ZeD's benchGone true
ZEDQA lsi PASS W17. the workbench going closes it (within 30 s: the mod's own count) | after 30.8 s
ZEDQA lsi PASS Q0. the window on Production, Start on | production
ZEDQA lsi PASS Q1. Start over another project asks ZeD's question | 734,1054 841x238
ZEDQA lsi PASS Q1. the mod's own panel does not show
ZEDQA lsi PASS Q1. in the mod's words | It seems you may have been working on another project. Are you sure you want to abandon it?
ZEDQA lsi PASS Q1. the window waits under it | true
ZEDQA lsi PASS Q1. the question is whole on the screen | 734,1054 841x238
ZEDQA lsi shot lsiz_07_abandon_question
ZEDQA lsi PASS Q2. No keeps the window | true
ZEDQA lsi PASS Q2. and starts nothing
ZEDQA lsi PASS Q3. Yes closes the window | false
ZEDQA lsi PASS Q3. and sets the mod's work up (the character goes to the workbench) | ISWalkToTimedAction, LSIWAddItems
ZEDQA lsi Q4. Set-up for Inventing in the menu: true, off true (Nothing new to create.)
ZEDQA lsi PASS Q4. Set-up for Inventing over a project asks ZeD's question | 734,1054 841x238
ZEDQA lsi PASS Q4. the mod's own panel does not show | 0 showing
ZEDQA lsi shot lsiz_08_setup_question
ZEDQA lsi PASS Q4. No starts nothing
ZEDQA lsi PASS P1. the pad lands on the picked improvement | mid 1
ZEDQA lsi PASS P2. Down steps, and the pick and the details follow | Cheaper Procedures -> Fuel Efficiency
ZEDQA lsi P3. the pad's line: [Your skills are not high enough for its next level yet.], B Cancel; Start false (Your skills are not high enough for its next level yet.)
ZEDQA lsi PASS P3. where A does nothing, the reason leads the pad's line | Your skills are not high enough for its next level yet.
ZEDQA lsi PASS P3. cut to its room, clear of the prompts | note 537 px, room 1458 px
ZEDQA lsi PASS P3. B Cancel ends the line | [Your skills are not high enough for its next level yet.], B Cancel
ZEDQA lsi shot lsiz_09_pad_note
ZEDQA lsi PASS P4. A on an improvement Start is off for does nothing | true
ZEDQA lsi PASS P5. Left goes to the inventions | left 1
ZEDQA lsi PASS P5. its prompts: A Select, B Cancel | A Choose, B Cancel
ZEDQA lsi PASS P5. A opens another invention | 1 -> 2
ZEDQA lsi shot lsiz_10_pad_inventions
ZEDQA lsi PASS P6. Up off the inventions reaches the tabs | tab1
ZEDQA lsi PASS P6. the pad on Production | tab2
ZEDQA lsi PASS P6. A opens Production | production
ZEDQA lsi shot lsiz_11_pad_production
ZEDQA lsi PASS P7. the pad's Start pauses the game (the pad's own pause), the window stays | pause calls 1
ZEDQA lsi PASS P8. B cancels
ZEDQA lsi PASS P9. on Production the pad lands on the thing picked, A says Start | mid; A Start, B Cancel
ZEDQA lsi shot lsiz_12_pad_start_on
ZEDQA lsi PASS P9. A starts it (the character goes to the workbench) and the window closes | ISWalkToTimedAction, LSIWAddItems
ZEDQA lsi PASS no new errors | 0 -> 0
ZEDQA lsi end: 69 pass, 0 fail
ZEDQA lsi VERDICT PASS 69
ZEDQA lsi DONE
```

### 7. hud_fade.lua (`ZEDQA hf`) - PASS, 262 s

- go 41417 at 17:08:11

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hf start: the HUD fade (punch 285), Build's checks 1 to 7 and 9; the real pointer through release_check_mouse.ps1
[ZeD.QA] run #7 ok=true
ZEDQA hf PASS 0. the setting is at its default, 10 seconds | reads 10, item 2
ZEDQA hf PASS 0. the belt, watch, dash, moodles and hints draw through the fade | ZeD_BeltHUD.prerender ZeD_Watch.prerender ZeD_Dashboard.prerender ZeD_MoodleLayer.prerender ZeD_HintStripHUD.prerender
ZEDQA hf NOTE 0. the scene: belt shown true drawn true; watch shown true; moodles layer true; hint strip true; slot at 1702; screen 3840x2160
ZEDQA hf shot hf_01_shown
ZEDQA hf shot hf_02_half_way
ZEDQA hf PASS 1. hands off, the HUD stays up until 9.7 s | lowest alpha 1.00 over 500 frames
ZEDQA hf PASS 1. it starts to fade 10 s after the last use | after 10005 ms; wakes since: none
ZEDQA hf PASS 1. it fades out over about a second | from its slope: 1000 ms (alpha 1.00 then 0.59 401 ms later); first frame under 1 to the first at 0: 1864 ms, the half-way picture's pause inside
ZEDQA hf PASS 1. 12 s hands off: gone, and it takes no clicks | alpha 0.00, live false
ZEDQA hf PASS 6. faded, the belt lets the pointer through (the game's flag off) | consumes false
ZEDQA hf PASS 6. on the way out it lets go at half | let go at alpha 0.49, the frame before 0.51
ZEDQA hf PASS 1. the belt and the moodles were drawn faded | ZeD_BeltHUD ZeD_ErrorNotice ZeD_HintStripHUD ZeD_MoodleLayer ZeD_MoodleNote ZeD_Watch
ZEDQA hf PASS 1. the watch was drawn faded | ZeD_BeltHUD ZeD_ErrorNotice ZeD_HintStripHUD ZeD_MoodleLayer ZeD_MoodleNote ZeD_Watch
ZEDQA hf PASS 1. the hint strip was drawn faded
ZEDQA hf shot hf_03_faded
ZEDQA hf shot hf_04_message_balloon
ZEDQA hf PASS 5. a new message while faded: its balloon shows | 0 -> 1 balloons
ZEDQA hf PASS 5. the rest stays faded and nothing wakes | highest alpha 0.00, wakes none
ZEDQA hf PASS 6. faded, a real right-click where the belt sits reaches the world: the world's menu opens | menu up true
ZEDQA hf PASS 2. a right-click menu (the mouse) brings the HUD back | wakes menu
ZEDQA hf shot hf_05_rightclick_world_menu
ZEDQA hf PASS 6. back up, the belt takes the pointer again | alpha 1.00, consumes true
ZEDQA hf PASS 6. shown, the belt takes a right-click on its slot: no world menu | world menu at nil
ZEDQA hf PASS 6. on the way back the belt takes clicks from about half | took them at alpha 0.51 after 509 ms, the frame before 0.49
ZEDQA hf PASS 2. the pointer swept across the belt (1.5 s) does not wake it | wakes none, alpha 0.00
ZEDQA hf PASS 2. swept back slowly (6 s, a few pixels a frame), still no wake | wakes none, alpha 0.00
ZEDQA hf PASS 2. the pointer resting where the belt sits brings the HUD back | after 329 ms from the helper's done (it rests ~250 ms before)
ZEDQA hf shot hf_06_rest_wakes
ZEDQA hf PASS 2. a menu opened on the pad (the input on the pad) brings the HUD back | mode gamepad, ms since a click 29982, wakes menu
ZEDQA hf PASS 2. the pad on the belt brings the HUD back and holds it | pad on it true, alpha 1.00, why belt
ZEDQA hf PASS 2. still held while the pad stays on the belt | alpha 1.00
ZEDQA hf shot hf_07_pad_belt_holds
ZEDQA hf PASS 2. the pad off the belt, the count starts | last use 2628 ms ago
ZEDQA hf PASS 2. a D-pad wheel open brings the HUD back and holds it | wheel true, alpha 1.00, why wheel
ZEDQA hf shot hf_08_pad_wheel_holds
ZEDQA hf PASS 2. the wheel closes again | state nil
ZEDQA hf PASS 3. the Character window (the inventory) opens
ZEDQA hf shot hf_09_character_window_holds
ZEDQA hf PASS 3. the Character window open 13 s holds the HUD up | lowest alpha 1.00, why inventory
ZEDQA hf PASS 3. closed, the HUD stays its full time first | 9 s after the close, alpha 1.00
ZEDQA hf PASS 3. the count starts when it closes: the fade 10 s after | after 9997 ms
ZEDQA hf PASS 3. the World window open brings the HUD back | open true, alpha 1.00, why inventory
ZEDQA hf PASS 3. and holds it while open | lowest 1.00, last use 13 ms ago
ZEDQA hf shot hf_10_world_window_holds
ZEDQA hf PASS 3. a rolled-up window does not hold the HUD | rolled true, highest alpha 0.00, why inventory
ZEDQA hf shot hf_11_rolled_up_no_hold
ZEDQA hf PASS 4. speed 0 pauses the game | isGamePaused true
ZEDQA hf shot hf_12_paused_speed0_holds
ZEDQA hf PASS 4. paused (speed 0) 12 s, 5 s after the last use: it does not fade | lowest alpha 1.00
ZEDQA hf PASS 4. played again, still up 4 s on | alpha 1.00
ZEDQA hf PASS 4. the rest of the time after the pause: it fades about 5 s after playing again | after 5010 ms
ZEDQA hf PASS 4. Escape opens the pause menu and pauses | menu true, paused true
ZEDQA hf shot hf_13_pause_menu_holds
ZEDQA hf PASS 4. the pause menu up 12 s, 3 s after the last use: it does not fade | lowest alpha 1.00
ZEDQA hf PASS 4. the rest of the time after the pause menu: it fades about 7 s after | after 6975 ms, menu shut true
ZEDQA hf PASS 2. a moodle coming on (Thirst) brings the HUD back | wakes moodle, thirst 0.00 -> 0.30, its moodle level 0 -> 2, God Mode true -> false
ZEDQA hf shot hf_14_moodle_wakes
ZEDQA hf PASS 2. a moodle going away does not wake it | wakes none, alpha 0.00, thirst's moodle level 0
ZEDQA hf PASS 7. not applied: Options opens from the pause menu
ZEDQA hf PASS 7. not applied: ZeD setup has the Fade when left alone row
ZEDQA hf PASS 7. not applied: a pick left without Apply (Back, then Discard) changes nothing | stored item 2 (was 2), reads 10 s (0 s while picked); Back asked: back
ZEDQA hf PASS 7. Off: Options opens from the pause menu
ZEDQA hf PASS 7. the row has its four choices (Off, 10 seconds, 30 seconds, 1 minute) | items 4, label UI_ZeD_Settings_HudFade
ZEDQA hf PASS 7. Off: ZeD setup has the Fade when left alone row
ZEDQA hf shot hf_15_options_Off
ZEDQA hf NOTE 7. Off: picked, before Apply the setting reads 0 s (the row's pick shows at once) and the stored item is still 2
ZEDQA hf PASS 7. Off: Apply is there and on
ZEDQA hf PASS 7. Off: after Apply the setting is stored and reads 0 s | stored item 1 (was 2), reads 0 s
ZEDQA hf PASS 7. Off: Options and the pause menu close, the game goes on | paused false
ZEDQA hf PASS 7. Off: 12.5 s hands off and the HUD stays, taking clicks | lowest alpha 1.00
ZEDQA hf shot hf_16_off_stays
ZEDQA hf PASS 7. 30 seconds: Options opens from the pause menu
ZEDQA hf PASS 7. 30 seconds: ZeD setup has the Fade when left alone row
ZEDQA hf shot hf_17_options_30_seconds
ZEDQA hf NOTE 7. 30 seconds: picked, before Apply the setting reads 30 s (the row's pick shows at once) and the stored item is still 1
ZEDQA hf PASS 7. 30 seconds: Apply is there and on
ZEDQA hf PASS 7. 30 seconds: after Apply the setting is stored and reads 30 s | stored item 3 (was 1), reads 30 s
ZEDQA hf PASS 7. 30 seconds: Options and the pause menu close, the game goes on | paused false
ZEDQA hf PASS 7. 30 seconds: still up after 12.5 s hands off | lowest alpha 1.00
ZEDQA hf PASS 7. 30 seconds: up at 29.5 s left alone, gone at 31.5 s | alpha 1.00 then 0.00
ZEDQA hf PASS 7. 1 minute: Options opens from the pause menu
ZEDQA hf PASS 7. 1 minute: ZeD setup has the Fade when left alone row
ZEDQA hf shot hf_18_options_1_minute
ZEDQA hf NOTE 7. 1 minute: picked, before Apply the setting reads 60 s (the row's pick shows at once) and the stored item is still 3
ZEDQA hf PASS 7. 1 minute: Apply is there and on
ZEDQA hf PASS 7. 1 minute: after Apply the setting is stored and reads 60 s | stored item 4 (was 3), reads 60 s
ZEDQA hf PASS 7. 1 minute: Options and the pause menu close, the game goes on | paused false
ZEDQA hf PASS 7. 1 minute: up at 59.5 s left alone, gone at 61.5 s | alpha 1.00 then 0.00
ZEDQA hf PASS 7. 10 seconds: Options opens from the pause menu
ZEDQA hf PASS 7. 10 seconds: ZeD setup has the Fade when left alone row
ZEDQA hf shot hf_19_options_10_seconds
ZEDQA hf NOTE 7. 10 seconds: picked, before Apply the setting reads 10 s (the row's pick shows at once) and the stored item is still 4
ZEDQA hf PASS 7. 10 seconds: Apply is there and on
ZEDQA hf PASS 7. 10 seconds: after Apply the setting is stored and reads 10 s | stored item 2 (was 4), reads 10 s
ZEDQA hf PASS 7. 10 seconds: Options and the pause menu close, the game goes on | paused false
ZEDQA vp hf player=925,13040 grid=19 chunks (152 tiles) loaded x 848-1000 y 12968-13120 sq=917,13030 dist=13.5 chunk=true inMap=true car=Base.CarNormal at 917.0,13030.0 dist=13.5 vehicles=32
ZEDQA car hf Base.CarNormal spawned on spot 11 (917,13030)
ZEDQA hf PASS 9. in the driver's seat, ZeD's dash shows
ZEDQA hf NOTE 9. the dash's controls: tripReset lights lock trunk cruise(off) ignition ash temp heat fan ac def radio vol tune slot eject preset1 preset2 preset3 preset4 preset5 preset6 scan seek mute play
ZEDQA hf shot hf_20_dash_shown
ZEDQA hf PASS 9. hands off, the driver's dash fades with the rest | alpha 0.00, drawn faded: dash true
ZEDQA hf shot hf_21_dash_faded
ZEDQA hf PASS 9. faded, a wheel turn on the radio knob does nothing to it | wakes none, volume 1 -> 1
ZEDQA hf PASS 2. the pointer resting on the driver's dash brings the HUD back | wakes rest
ZEDQA hf PASS 2. turning the dash's radio knob while driving is a use: the count starts over | wakes knob, turned 7948 ms after the rest's wake, volume 1 -> 1
ZEDQA hf PASS 9. so the dash does not fade at the 10 s mark | lowest alpha 1.00 from the turn to 11510 ms after the rest's wake
ZEDQA hf shot hf_22_knob_keeps_it_up
ZEDQA hf PASS 9. then it fades 10 s after the turn | after 10010 ms
ZEDQA hf PASS 7. the setting is back at 10 seconds | item 2
ZEDQA hf PASS no new errors | 0 -> 0
ZEDQA hf end: 80 pass, 0 fail
ZEDQA hf VERDICT PASS 80
ZEDQA hf DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "CleaningLiquid001"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Sponge"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Violin"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "RemoteCraftedV1"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Chainsaw"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Geometry"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Materials"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Mesh"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "ObjectCapture"
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
