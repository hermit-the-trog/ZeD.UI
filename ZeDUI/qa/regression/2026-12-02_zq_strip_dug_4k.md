# ZeD-UI regression - 2026-12-02 09:07 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 09:07:01 |
| Finished | 2026-12-02 09:09:03 (2 min 1 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zq_strip_dug.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39830 to 39834 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39833, 39834)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zq_strip_dug.lua | zq_strip_dug | PASS | 10 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39830 at 09:08:18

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

- go 39831 at 09:08:24

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zq_strip_dug.lua (`ZEDQA zq_strip_dug`) - PASS, 10 s

- go 39832 at 09:08:28

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA zq_strip_dug start (12 steps)
[ZeD.QA] run #3 ok=true
ZEDQA zq_strip_dug NOTE before: 249 grass squares with something attached in the field
ZEDQA zq_strip_dug NOTE dirt at 924,13006: blends_natural_01_38 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 924,13019: blends_natural_01_39 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 925,13000: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13001: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13002: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13003: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13004: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13005: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13006: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13007: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13008: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13009: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13071: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13072: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13073: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13074: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13075: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13076: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13077: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13078: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 925,13079: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 925,13080: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 926,13002: blends_natural_01_38 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 927,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13001: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13002: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13003: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13004: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13005: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13006: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13007: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13008: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13009: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13021: blends_natural_01_55 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 927,13071: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13072: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13073: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13074: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13075: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13076: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13077: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 927,13078: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13079: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 927,13080: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13000: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46 blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 929,13001: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 929,13002: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 929,13003: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 929,13004: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13005: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13006: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42 blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 929,13007: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13008: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 929,13009: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46 blends_natural_01_87
ZEDQA zq_strip_dug NOTE unnamed object at 929,13047: IsoObject Swamp Sunflower
ZEDQA zq_strip_dug NOTE dirt at 929,13071: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13072: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13073: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13074: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13075: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 929,13076: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13077: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13078: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13079: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 929,13080: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE unnamed object at 930,13007: IsoObject Wild Geranium
ZEDQA zq_strip_dug NOTE dirt at 930,13030: blends_natural_01_37 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE unnamed object at 930,13041: IsoObject Swamp Sunflower
ZEDQA zq_strip_dug NOTE dirt at 931,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13001: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13002: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13003: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13004: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13005: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13006: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13007: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13008: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13009: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42 blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 931,13071: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13072: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13073: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13074: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13075: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13076: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13077: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13078: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 931,13079: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 931,13080: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 932,13002: blends_natural_01_39 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 932,13008: blends_natural_01_32 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 933,13000: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13001: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13002: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 933,13003: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13004: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13005: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 933,13006: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 933,13007: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13008: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13009: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE unnamed object at 933,13043: IsoObject Purple Coneflower
ZEDQA zq_strip_dug NOTE unnamed object at 933,13045: IsoObject Wild Columbine
ZEDQA zq_strip_dug NOTE dirt at 933,13071: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 933,13072: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 933,13073: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 933,13074: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13075: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13076: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13077: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13078: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13079: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 933,13080: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13001: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13002: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13003: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 935,13004: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13005: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13006: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 935,13007: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13008: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 935,13009: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13071: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13072: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13073: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13074: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 935,13075: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13076: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13077: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13078: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 935,13079: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 935,13080: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13001: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13002: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13003: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13004: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13005: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13006: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13007: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13008: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13009: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13071: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13072: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13073: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13074: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13075: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13076: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13077: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13078: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 937,13079: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 937,13080: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13001: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13002: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13003: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13004: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13005: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13006: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13007: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13008: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13009: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13071: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13072: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13073: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13074: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13075: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13076: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13077: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13078: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 939,13079: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 939,13080: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 940,13008: blends_natural_01_37 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE unnamed object at 940,13078: IsoObject Blazing Star
ZEDQA zq_strip_dug NOTE dirt at 941,13000: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13001: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13002: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13003: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13004: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13005: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE unnamed object at 941,13005: IsoObject Wild Columbine
ZEDQA zq_strip_dug NOTE dirt at 941,13006: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13007: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13008: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13009: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46 blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 941,13071: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13072: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13073: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13074: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13075: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13076: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 941,13077: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13078: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13079: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 941,13080: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE unnamed object at 942,13006: IsoObject Butterfly Weed
ZEDQA zq_strip_dug NOTE unnamed object at 942,13009: IsoObject Joe-Pye Weed
ZEDQA zq_strip_dug NOTE unnamed object at 942,13079: IsoObject White Beard-tongue
ZEDQA zq_strip_dug NOTE dirt at 943,13000: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13001: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13002: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13003: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13004: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13005: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13006: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13007: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13008: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13009: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE unnamed object at 943,13046: IsoObject Purple Coneflower
ZEDQA zq_strip_dug NOTE dirt at 943,13071: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13072: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13073: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13074: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13075: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13076: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13077: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13078: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 943,13079: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 943,13080: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13001: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13002: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13003: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13004: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13005: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13006: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13007: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13008: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13009: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE unnamed object at 945,13045: IsoObject Wild Columbine
ZEDQA zq_strip_dug NOTE dirt at 945,13071: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13072: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13073: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13074: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13075: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13076: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13077: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13078: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 945,13079: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 945,13080: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13000: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13001: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13002: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13003: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13004: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13005: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13006: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13007: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13008: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13009: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13032: blends_natural_01_55 + blends_natural_01_87
ZEDQA zq_strip_dug NOTE dirt at 947,13071: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13072: blends_natural_01_53 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13073: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13074: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13075: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13076: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE dirt at 947,13077: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13078: blends_natural_01_54 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13079: blends_natural_01_48 + blends_natural_01_41 blends_natural_01_42
ZEDQA zq_strip_dug NOTE dirt at 947,13080: blends_natural_01_55 + blends_natural_01_45 blends_natural_01_46
ZEDQA zq_strip_dug NOTE unnamed object at 948,13058: IsoObject Wild Ginger
ZEDQA zq_strip_dug NOTE picture Zomboid/Screenshots/zq_strip_dug_before.png | the field east of the drag strip before the dug squares are cleared
ZEDQA zq_strip_dug NOTE cleared: 249 squares
ZEDQA zq_strip_dug PASS no grass square in the field still carries dirt | 0 left of 249
ZEDQA zq_strip_dug NOTE picture Zomboid/Screenshots/zq_strip_dug_after.png | the field east of the drag strip after the dug squares are cleared
ZEDQA zq_strip_dug end: 1 pass, 0 fail, 0 skipped
ZEDQA zq_strip_dug VERDICT PASS 1
ZEDQA zq_strip_dug DONE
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
