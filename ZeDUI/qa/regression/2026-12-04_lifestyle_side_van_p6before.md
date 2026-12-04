# ZeD-UI regression - 2026-12-04 00:11 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-04 00:11:29 |
| Finished | 2026-12-04 00:13:32 (2 min 3 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_hobbies_van.txt (1 scripts) |
| Result | **1/1 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40629 to 40631 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40630, 40631)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | lifestyle_hobbies_before.lua | lsb | PASS | 13 |  |  |

## Scripts

### 1. lifestyle_hobbies_before.lua (`ZEDQA lsb`) - PASS, 13 s

- go 40629 at 00:12:54

```text
ZEDQA lsb start: 18 steps
[ZeD.QA] run #1 ok=true
ZEDQA lsb PASS the game with Lifestyle: Hobbies alone | ZeD false, the mod's art, jukebox and DJ code true
ZEDQA lsb PASS a painting placed by the character (LS_Painting_6_2_36)
ZEDQA lsb PASS 1. Artwork Details opens the mod's art review window | 1420,730 440x590 on 3840x2160 (whole on the screen)
ZEDQA lsb shot lsbv_01_art_review
ZEDQA lsb 2. the mod's own chain in single player: the piece made yes, its naming window came no (after 3.1 s)
ZEDQA lsb 2. its naming step run as OpenArtworkReview would: AuthorPainting.createPaintingName(0, the piece, LS_Painting_6_2_36)
ZEDQA lsb PASS 2. naming a new piece: the mod's window | 1420,730 440x590 on 3840x2160 (whole on the screen)
ZEDQA lsb shot lsbv_02_art_name
ZEDQA lsb 3. the custom song lists filled the add-on way: 15 styles
ZEDQA lsb PASS a jukebox by the character
ZEDQA lsb PASS 3. Manage Playlists opens the mod's window | 1370,730 645x390 on 3840x2160 (whole on the screen)
ZEDQA lsb shot lsbv_03_playlists
ZEDQA lsb PASS 4. Import Playlist over a playlist with songs asks the mod's question | 1760,950 320x260 on 3840x2160 (whole on the screen)
ZEDQA lsb shot lsbv_04_import_question
ZEDQA lsb PASS a DJ booth by the character (ls_djbooth_01_1)
ZEDQA lsb PASS 5. playing the booth puts up the mod's deck | 1490,1340 860x320 on 3840x2160 (whole on the screen)
ZEDQA lsb shot lsbv_05_dj_deck
ZEDQA lsb end: 9 pass, 0 fail
ZEDQA lsb VERDICT PASS 9
ZEDQA lsb DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    2x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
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
