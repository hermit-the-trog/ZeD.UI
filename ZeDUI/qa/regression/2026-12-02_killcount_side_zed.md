# ZeD-UI regression - 2026-12-02 12:02 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 12:02:47 |
| Finished | 2026-12-02 12:04:45 (1 min 58 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\killcount_side_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39865 to 39869 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39868, 39869)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | killcount_side.lua | kcs | PASS | 11 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39865 at 12:04:01

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 39866 at 12:04:07

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. killcount_side.lua (`ZEDQA kcs`) - PASS, 11 s

- go 39867 at 12:04:11

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA kcs PASS the game is a throwaway copy with the mod | ZeD-Shots-KcZed, ZeD true
ZEDQA kcs PASS KillCount is loaded
ZEDQA kcs seeded: 203 kills through the mod (197 weapon, 6 vehicle), fire 4, explosion 2; game count 205
ZEDQA kcs weapon types the game doesn't know: none
ZEDQA kcs the game's character window shown: false
ZEDQA kcs PASS the Journal tab is in the strip
ZEDQA kcs PASS the Journal tab shows, Kills open | journal
ZEDQA kcs ZeD total 209
ZEDQA kcs shot kcsz_01_journal_kills
ZEDQA kcs PASS ZeD's KillCount support is on
ZEDQA kcs PASS the Journal's data carries the mod's tree (data.kc)
ZEDQA kcs PASS the head total stays ZeD's | 209
ZEDQA kcs PASS the rows add up to the total with no Not counted row | 209 in rows, 0 extra
ZEDQA kcs PASS Fire and Explosion are ZeD's own (4 and 2) | Fire 4, Explosion 2
ZEDQA kcs PASS the Axe row: 46 with its weapons | Axe 46: Firefighter Axe 30, Hatchet 12, Wood Axe 4
ZEDQA kcs PASS the Blunt row: 38 with its weapons | Long Blunt 38: Baseball Bat 25, Crowbar 9, Spade 4
ZEDQA kcs PASS the LongBlade row: 21 with its weapons | Long Blade 21: Machete 21
ZEDQA kcs PASS the SmallBlade row: 14 with its weapons | Short Blade 14: Hunting Knife 9, Kitchen Knife 5
ZEDQA kcs PASS the SmallBlunt row: 9 with its weapons | Short Blunt 9: Claw Hammer 9
ZEDQA kcs PASS the Spear row: 11 with its weapons | Spear 11: Wooden Spear 11
ZEDQA kcs PASS the Firearm row: 52 with its weapons | Firearm 52: M9 Pistol 30, JS-2000 Shotgun 22
ZEDQA kcs PASS the Unarmed row: 6 with its weapons | Unarmed 6: Bare Hands 6
ZEDQA kcs PASS the Vehicles row: 6 with its weapons | Vehicle 6: Chevalier Nyala 4, Chevalier D6 2
ZEDQA kcs PASS the Other row is there at 0 with nothing to open
ZEDQA kcs PASS the pad stops on the groups with weapons and skips Other
ZEDQA kcs PASS a click on the Axe row opens it | 43,435.9296875
ZEDQA kcs shot kcsz_02_journal_kills_axe_open
ZEDQA kcs shot kcsz_03_journal_kills_all_open
ZEDQA kcs scrolled
ZEDQA kcs shot kcsz_04_journal_kills_all_open_lower
ZEDQA kcs PASS the write box is not drawn while it runs past the log | out true, shown false
ZEDQA kcs PASS ten kills the mod never saw: a Not counted by KillCount row of 10, the total 219 | 219, Not counted by KillCount 10
ZEDQA kcs shot kcsz_05_journal_kills_not_counted
ZEDQA kcs PASS the Player list: own name first, the dead left out | AngelCross,Kate
ZEDQA kcs PASS Include dead characters adds Bob.1 | AngelCross,Bob.1,Kate
ZEDQA kcs PASS the Server line is the mod's sum over everyone | 404 (want 404)
ZEDQA kcs PASS Kate picked: her rows, her total 176 | 176
ZEDQA kcs PASS isClient is the game's own again
ZEDQA kcs PASS step aside hands nothing back for KillCount | nothing handed back
ZEDQA kcs end: 29 pass, 0 fail
ZEDQA kcs VERDICT PASS 29
ZEDQA kcs DONE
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
