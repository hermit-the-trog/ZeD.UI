# ZeD-UI regression - 2026-12-04 00:04 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-04 00:04:49 |
| Finished | 2026-12-04 00:07:51 (3 min 2 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_hobbies_zed.txt (5 scripts) |
| Result | **5/5 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40615 to 40621 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40620, 40621)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 7 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_art.lua | lsw | PASS | 16 |  |  |
| 4 | lifestyle_playlist.lua | lsj | PASS | 14 |  |  |
| 5 | lifestyle_dj.lua | lsd | PASS | 16 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 7 s

- go 40615 at 00:06:17

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 40616 at 00:06:28

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_art.lua (`ZEDQA lsw`) - PASS, 16 s

- go 40617 at 00:06:32

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA lsw PASS the game with ZeD's Lifestyle art support and the mod's art code | ZeD art true, cards true, the mod's true
ZEDQA lsw PASS ZeD shows the art (not in its safe mode)
ZEDQA lsw PASS ZeD has the mod's two openers (Artwork Details, a new piece's name)
ZEDQA lsw PASS two paintings placed by the character (the mod's sprite LS_Painting_6_2_36) | null:LS_Painting_6_2_36:LS_Painting_6_2_36:zombie.iso.IsoObject@342efd8e, null:LS_Painting_6_2_36:LS_Painting_6_2_36:zombie.iso.IsoObject@167a3cac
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
ZEDQA lsw the mod's chain stopped before its name step (the piece made yes, its name step reached no): the test runs the name step with the piece, as OpenArtworkReview does
ZEDQA lsw N0. the mod's own chain in single player (create, its server side, OpenArtworkReview, the name step): the piece made yes, its name step reached no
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
ZEDQA lsw the mod's chain stopped before its name step (the piece made yes, its name step reached no): the test runs the name step with the piece, as OpenArtworkReview does
ZEDQA lsw PASS N4. a second piece asks again | 1624,970 595x221
ZEDQA lsw PASS N4. Cancel on the title asks nothing more | nil
ZEDQA lsw PASS N4. and leaves the piece as made | Glasses (1/1)
ZEDQA lsw the mod's chain stopped before its name step (the piece made yes, its name step reached no): the test runs the name step with the piece, as OpenArtworkReview does
ZEDQA lsw PASS N5. a title with the description left empty names it with no description | Kingsmouth Pier, nil
ZEDQA lsw PASS N6. the piece named here shows its name and description on its card | Night Swim at Rosewood
ZEDQA lsw shot lswz_05_card_new
ZEDQA lsw N. the mod's chain, piece by piece: the piece made yes, its name step reached no; the piece made yes, its name step reached no; the piece made yes, its name step reached no
ZEDQA lsw PASS no new errors | 0 -> 0
ZEDQA lsw end: 39 pass, 0 fail
ZEDQA lsw VERDICT PASS 39
ZEDQA lsw DONE
```

### 4. lifestyle_playlist.lua (`ZEDQA lsj`) - PASS, 14 s

- go 40618 at 00:06:52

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
ZEDQA lsj PASS M13. the close box closes it
ZEDQA lsj PASS P1. the pad lands on the first song | songs 1
ZEDQA lsj PASS P1. its prompts: A Add, X Listen, B Cancel | A Add, X Listen, B Cancel
ZEDQA lsj shot lsjz_03_pad_first_song
ZEDQA lsj PASS P2. Down steps to the next song | 2
ZEDQA lsj PASS P3. A adds it | disco12
ZEDQA lsj PASS P4. Right goes to the playlist's songs | pl 2
ZEDQA lsj PASS P4. A Remove there | A Remove, X Listen, B Cancel
ZEDQA lsj PASS P5. X listens to it | disco1
ZEDQA lsj shot lsjz_04_pad_playlist_listening
ZEDQA lsj PASS P5. X again stops it
ZEDQA lsj PASS P6. A takes it out of the playlist | 3 left
ZEDQA lsj PASS P7. Left goes back to the songs | songs
ZEDQA lsj PASS P7. Left again goes to the styles | styles 2
ZEDQA lsj PASS P8. Down along the styles reaches TM/CUSTOM | 12
ZEDQA lsj PASS P8. its reason on the help line (the mod's words) | True Music mod not found
ZEDQA lsj shot lsjz_05_pad_tm_reason
ZEDQA lsj PASS P8. A on it does nothing without True Music | Disco
ZEDQA lsj PASS P9. Up off the styles reaches the tabs | tab1
ZEDQA lsj PASS P9. A Select on a tab | A Choose, B Cancel
ZEDQA lsj PASS P9. A opens that playlist | 2
ZEDQA lsj PASS P10. Up from the first song reaches Find | find
ZEDQA lsj PASS P10. A Keyboard on it | A Keyboard, B Cancel
ZEDQA lsj PASS P10. A brings the pad keyboard to Find | 1
ZEDQA lsj PASS P11. Right from Find reaches the name | name
ZEDQA lsj PASS P11. A brings the pad keyboard to the name | 1
ZEDQA lsj shot lsjz_06_pad_name
ZEDQA lsj PASS P12. B is Cancel: closed, nothing kept | 3 songs kept
ZEDQA lsj PASS I1. Import over a playlist with songs asks ZeD's question | 1638,927 566x306
ZEDQA lsj PASS I1. the mod's own panel does not show | 0 showing
ZEDQA lsj PASS I1. with the mod's lines and the playlist's name | About to overwrite existing playlist: / Playlist1 / Previous music selection will be replaced / Are you sure?
ZEDQA lsj PASS I1. whole on the screen | 1638,927 566x306
ZEDQA lsj shot lsjz_07_import_question
ZEDQA lsj PASS I2. No keeps the playlist as it was | 3 songs, 0 halo lines
ZEDQA lsj PASS I3. Yes copies the jukebox's songs | 4 songs
ZEDQA lsj PASS I3. the mod's two halo lines say how many | New playlist imported with / 4 songs
ZEDQA lsj PASS I4. into an empty playlist: no question (the mod's own)
ZEDQA lsj PASS I4. the songs copied and the halo lines | 4 songs, 2 halo lines
ZEDQA lsj PASS no new errors | 0 -> 0
ZEDQA lsj end: 77 pass, 0 fail
ZEDQA lsj VERDICT PASS 77
ZEDQA lsj DONE
```

### 5. lifestyle_dj.lua (`ZEDQA lsd`) - PASS, 16 s

- go 40619 at 00:07:10

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA lsd PASS the game with ZeD's Lifestyle deck support and the mod's DJ booth | ZeD deck true, the mod's true
ZEDQA lsd PASS ZeD looks after the deck (not in its safe mode)
ZEDQA lsd PASS ZeD has the mod's deck
ZEDQA lsd the mod's moodles on the character: true; Music level 0
ZEDQA lsd a controller joined to the character: false
ZEDQA lsd PASS a DJ booth by the character (the mod's ls_djbooth_01_1)
ZEDQA lsd PASS the mod's DJ playing queued (a slow track) | slow1
ZEDQA lsd PASS D1. playing the booth puts up the mod's deck | 860x320
ZEDQA lsd D1. the mod's own spot: y 1340, its foot 1660 on a screen 2160 tall (on the screen)
ZEDQA lsd PASS D1: the deck is whole on the screen | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D1: clear of the character (under the feet) | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D1: under the feet, where it fits | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd shot lsdz_01_deck_up
ZEDQA lsd D2. zoom 1.00 -> 1.50
ZEDQA lsd PASS D2. the camera zoomed | 1.00 -> 1.50
ZEDQA lsd PASS D2 zoomed out: the deck is whole on the screen | deck 1490,1145 860x320; screen 3840x2160; feet y 1117, head y 1038; under the feet
ZEDQA lsd PASS D2 zoomed out: clear of the character (under the feet) | deck 1490,1145 860x320; screen 3840x2160; feet y 1117, head y 1038; under the feet
ZEDQA lsd PASS D2 zoomed out: under the feet, where it fits | deck 1490,1145 860x320; screen 3840x2160; feet y 1117, head y 1038; under the feet
ZEDQA lsd shot lsdz_02_deck_zoomed
ZEDQA lsd D2. zoom back 1.00 (was 1.00)
ZEDQA lsd PASS D2 zoomed back: the deck is whole on the screen | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D2 zoomed back: clear of the character (under the feet) | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS D2 zoomed back: under the feet, where it fits | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS K1. the deck has its 51 controls | 51: arrows 4, discs 2, switches 5, lights 6, small 17, right pads 8, left pads 8, close 1
ZEDQA lsd PASS K1. ZeD found them all | 51
ZEDQA lsd PASS K1. every control is on the deck (its middle) | all 51
ZEDQA lsd K1. controls whose box runs past the deck's edge (the deck 860x320): Disc Scratch 5 at 0,70 220x290; Disc Scratch 6 at 640,70 220x290
ZEDQA lsd K1. controls with no name for the strip: close 51
ZEDQA lsd PASS K2. the D-pad reaches every control from where it lands | 51 of 51
ZEDQA lsd PASS K2. the pad lands on the Kick pad | 44 (Kick 44)
ZEDQA lsd PASS P0. no controller here: the deck takes none and the mouse works it | nil
ZEDQA lsd PASS P1. the first D-pad lands on the Kick pad | 44
ZEDQA lsd PASS P1. the strip names it in the mod's words | Kick
ZEDQA lsd PASS P1. the prompts: A Press, X Loop record, B Close | A Press, X Record Loop, B Close
ZEDQA lsd shot lsdz_03_pad_kick
ZEDQA lsd PASS P2. the D-pad walks: Right, Up, Up, Right | Electric Kick > Electric Snare > Clap > Snap
ZEDQA lsd shot lsdz_04_pad_walked
ZEDQA lsd P2. the pad on the left platter: Disc Scratch at 0,70 220x290; prompts A Press, B Close
ZEDQA lsd shot lsdz_05_pad_disc
ZEDQA lsd PASS P3. A on the song arrow is the mod's click on it | Change the song: the song key true
ZEDQA lsd PASS P4. A on a pad is its click | clicks 1, right clicks 0, lit true
ZEDQA lsd PASS P4. X on a left pad is its right click (the mod's loop record) | right clicks 1; loop 0 -> 0; Music level 0, the record needs 5
ZEDQA lsd PASS P4. X on a right pad does nothing | clicks 0
ZEDQA lsd PASS P5. B closes the deck
ZEDQA lsd P5. after B the playing goes on: true (the mod's own Close is the same)
ZEDQA lsd PASS E0. the playing stopped
ZEDQA lsd PASS E1. playing again puts the deck up again
ZEDQA lsd PASS E1: the deck is whole on the screen | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS E1: clear of the character (under the feet) | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS E1: under the feet, where it fits | deck 1490,1164 860x320; screen 3840x2160; feet y 1136, head y 1017; under the feet
ZEDQA lsd PASS E2. when the playing stops, the deck goes
ZEDQA lsd PASS no new errors | 0 -> 0
ZEDQA lsd end: 38 pass, 0 fail
ZEDQA lsd VERDICT PASS 38
ZEDQA lsd DONE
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
