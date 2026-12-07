# ZeD-UI regression - 2026-12-07 14:01 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 14:01:16 |
| Finished | 2026-12-07 14:03:32 (2 min 15 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\al_manifest.txt (2 scripts) |
| Result | **1/2 pass**, 1 warn, 0 fail, 0 timeout |
| Go numbers | 42489 to 42492 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42491, 42492)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | al_check.lua | al | WARN | 26 | zqa_al_1_unsearched.png, zqa_al_2_mouse_searching.png, zqa_al_2_mouse_after.png, zqa_al_2_pad_searching.png, zqa_al_2_pad_after.png, zqa_al_2_key_searching.png, zqa_al_2_key_after.png, zqa_al_5_bag.png | 2 ERR line(s) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 42489 at 14:02:35

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. al_check.lua (`ZEDQA al`) - WARN, 26 s

- go 42490 at 14:02:41
- 2 ERR line(s)
- screenshots: zqa_al_1_unsearched.png, zqa_al_2_mouse_searching.png, zqa_al_2_mouse_after.png, zqa_al_2_pad_searching.png, zqa_al_2_pad_after.png, zqa_al_2_key_searching.png, zqa_al_2_key_after.png, zqa_al_5_bag.png

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #2 ok=true
ZEDQA al start: the mod true (SearchAPI true), ZeD's support true, the mod on true
ZEDQA al words: empty 'Not searched.', not searched 'Not searched', waiting 'Waiting to search', searching 'Searching...', button 'Search'
ZEDQA al crates down: carpentry_01_16, carpentry_01_16, carpentry_01_16, carpentry_01_16
ZEDQA al PASS the four crates are on the World strip (4)
ZEDQA al PASS crate 1 starts unsearched (the mod's own answer)
ZEDQA al PASS crate 2 starts unsearched (the mod's own answer)
ZEDQA al PASS crate 3 starts unsearched (the mod's own answer)
ZEDQA al PASS crate 4 starts unsearched (the mod's own answer)
ZEDQA al PASS 1 crate 1: the ? chip on its strip button (1796680963187)
ZEDQA al PASS 1 crate 1: unsearched (unsearched)
ZEDQA al PASS 1 crate 1: lists nothing (0)
ZEDQA al PASS 1 crate 1: the empty line (Not searched.)
ZEDQA al PASS 1 crate 1: the weight line (Not searched)
ZEDQA al PASS 1 crate 1: no Take all, Same type or To floor (obj:AL_bek_2026_Search,al:search)
ZEDQA al PASS 1 crate 1: Search in the band (obj:AL_bek_2026_Search,al:search)
ZEDQA al FAIL 1 crate 1: one Search in the band (not the mod's own as well) (obj:AL_bek_2026_Search,al:search)
ZEDQA al PASS 1 crate 1: showing it started no search ()
ZEDQA al PASS 2 mouse: the search went through (4469 ms)
ZEDQA al PASS 2 mouse: the driver did the input (ok)
ZEDQA al PASS 2 mouse: 'Waiting to search' or 'Searching...' showed (waiting 0 ticks, searching 163)
ZEDQA al PASS 2 mouse: 'Searching...' with a rising bar (163 samples, 0.01 to 1.00)
ZEDQA al PASS 2 mouse: the mod searched this crate (false)
ZEDQA al PASS 2 mouse: all three listed after (3)
ZEDQA al PASS 2 mouse: Take all back, Search gone (take,same,floor)
ZEDQA al PASS 2 mouse: the ? chip gone (1796680969405)
ZEDQA al PASS 6 mouse: the game's loot window never showed (0 ticks)
ZEDQA al PASS 2 mouse: ZeD started the mod's search from its band (search)
ZEDQA al pad: the focus on Search
ZEDQA al PASS 2 pad: the search went through (4694 ms)
ZEDQA al PASS 2 pad: 'Waiting to search' or 'Searching...' showed (waiting 0 ticks, searching 186)
ZEDQA al PASS 2 pad: 'Searching...' with a rising bar (186 samples, 0.00 to 1.00)
ZEDQA al PASS 2 pad: the mod searched this crate (false)
ZEDQA al PASS 2 pad: all three listed after (3)
ZEDQA al PASS 2 pad: Take all back, Search gone (take,same,floor)
ZEDQA al PASS 2 pad: the ? chip gone (1796680976309)
ZEDQA al PASS 6 pad: the game's loot window never showed (0 ticks)
ZEDQA al PASS 2 pad: ZeD started the mod's search from its band (search)
ZEDQA al key: the mod's key 44 (Z); the game's loot page on crate 4 before it: true
ZEDQA al PASS 2 key: the search went through (4344 ms)
ZEDQA al PASS 2 key: the driver did the input (ok)
ZEDQA al PASS 2 key: 'Waiting to search' or 'Searching...' showed (waiting 0 ticks, searching 198)
ZEDQA al PASS 2 key: 'Searching...' with a rising bar (198 samples, 0.00 to 1.00)
ZEDQA al PASS 2 key: the mod searched this crate (false)
ZEDQA al PASS 2 key: all three listed after (3)
ZEDQA al PASS 2 key: Take all back, Search gone (take,same,floor)
ZEDQA al PASS 2 key: the ? chip gone (1796680982993)
ZEDQA al PASS 6 key: the game's loot window never showed (0 ticks)
ZEDQA al PASS 3 key: ZeD put the loot page on what the World window shows as the key went down (1796680978723)
ZEDQA al PASS 3 key: crate 4 (where the page was left) still unsearched
ZEDQA al PASS 4 the mod's pad prompt hook is in place (ISButtonPrompt.getBestInteractButtonAction) (no pad is bound here, so the prompt itself cannot show; joypad bind -1)
ZEDQA al bags on the Character window strip (? = unsearched): Bag_ALICEpack_Army?, Bag_FannyPackBack?, Bag_Satchel_Leather?
ZEDQA al PASS 5 bag: a worn bag on the Character window strip is unsearched
ZEDQA al PASS 5 bag: the ? chip on its Character window button (1796680985787)
ZEDQA al PASS 5 bag: on show in the Character window
ZEDQA al PASS 5 bag: Search in its band (al:search)
ZEDQA al PASS 5 bag: one Search in its band (al:search)
ZEDQA al PASS 5 bag: lists nothing (0)
ZEDQA al crates and bag taken away
ZEDQA al RESULT FAIL 1
ZEDQA al DONE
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
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
