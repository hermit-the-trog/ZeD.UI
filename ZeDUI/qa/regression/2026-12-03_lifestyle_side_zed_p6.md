# ZeD-UI regression - 2026-12-03 23:53 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-03 23:53:15 |
| Finished | 2026-12-03 23:56:09 (2 min 53 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_hobbies_zed.txt (5 scripts) |
| Result | **2/5 pass**, 0 warn, 3 fail, 0 timeout |
| Go numbers | 40601 to 40607 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40606, 40607)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 7 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_art.lua | lsw | **FAIL** | 11 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |
| 4 | lifestyle_playlist.lua | lsj | **FAIL** | 5 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |
| 5 | lifestyle_dj.lua | lsd | **FAIL** | 15 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 7 s

- go 40601 at 23:54:50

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

- go 40602 at 23:55:01

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_art.lua (`ZEDQA lsw`) - FAIL, 11 s

- go 40603 at 23:55:05
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA lsw PASS the game with ZeD's Lifestyle art support and the mod's art code | ZeD art true, cards true, the mod's true
ZEDQA lsw PASS ZeD shows the art (not in its safe mode)
ZEDQA lsw PASS ZeD has the mod's two openers (Artwork Details, a new piece's name)
ZEDQA lsw PASS two paintings placed by the character (the mod's sprite LS_Painting_6_2_36) | null:LS_Painting_6_2_36:LS_Painting_6_2_36:zombie.iso.IsoObject@55ec2b10, null:LS_Painting_6_2_36:LS_Painting_6_2_36:zombie.iso.IsoObject@9bd7b9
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
ZEDQA lsw FAIL N1. finishing a painting (the mod's own chain) asks ZeD's question | no question
ZEDQA lsw PASS N1. the mod's own review window does not show | 0 showing
ZEDQA lsw PASS no new errors | 0 -> 0
ZEDQA lsw end: 21 pass, 1 fail
ZEDQA lsw VERDICT FAIL 1
ZEDQA lsw DONE
```

### 4. lifestyle_playlist.lua (`ZEDQA lsj`) - FAIL, 5 s

- go 40604 at 23:55:20
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #4 ok=true
ZEDQA lsj PASS the game with ZeD's Lifestyle playlists and the mod's jukebox menu | ZeD playlists true, the mod's menu true
ZEDQA lsj PASS ZeD shows the playlists (not in its safe mode)
ZEDQA lsj PASS ZeD has the mod's Manage Playlists and Import
ZEDQA lsj FAIL the mod's Disco songs are there | 0 songs
ZEDQA lsj PASS no new errors | 0 -> 0
ZEDQA lsj end: 4 pass, 1 fail
ZEDQA lsj VERDICT FAIL 1
ZEDQA lsj DONE
```

### 5. lifestyle_dj.lua (`ZEDQA lsd`) - FAIL, 15 s

- go 40605 at 23:55:28
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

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
ZEDQA lsd FAIL K1. every control is on the deck | 2 outside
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
ZEDQA lsd end: 37 pass, 1 fail
ZEDQA lsd VERDICT FAIL 1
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
