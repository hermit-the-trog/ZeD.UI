# ZeD-UI regression - 2026-12-04 22:34 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-04 22:34:59 |
| Finished | 2026-12-04 22:38:58 (3 min 58 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.19 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_dj_only.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40940 to 40944 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40943, 40944)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 7 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_dj.lua | lsd | PASS | 110 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 7 s

- go 40940 at 22:36:28

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre clock 18.85 -> 11.00 (daylight)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.19 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 40941 at 22:36:39

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_dj.lua (`ZEDQA lsd`) - PASS, 110 s

- go 40942 at 22:36:43

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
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
ZEDQA lsd PASS A3. the close box is drawn at the booth's top left, in its lid over the plate | 0,0 23x23; the lid 28; drawn 20
ZEDQA lsd PASS A2. two frames drawn: the booth's plate and its state pictures, none of the mod's art | 18 of the booth's (the plate 2 times), 0 of the mod's; first djbooth/booth.png; other none
ZEDQA lsd the plate on the screen: 1144,1192 1552x716 (2x)
ZEDQA lsd A2. the plate: speed_1 nofloor arm_0 arm_1
ZEDQA lsd shot lsdz_01_booth_up
ZEDQA lsd PASS B1. both records turn while it plays, the arms down on them | frames 2,2 -> 6,6; speed_1 nofloor arm_0 arm_1
ZEDQA lsd PASS B1. the mixer's meters move | 8,5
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
ZEDQA lsd PASS C1. disc_A (Disc Scratch): a click on the record is the mod's scratch (its key 79, its disc turned over) and rocks it | keys 79; UI sounds none; world sounds scratch9; the mod's disc 1 -> 2; rock 7
ZEDQA lsd PASS C1. disc_B (Disc Scratch): a click on the record is the mod's scratch (its key 79, its disc turned over) and rocks it | keys 79; UI sounds none; world sounds scratch2; the mod's disc 1 -> 2; rock 7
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
ZEDQA lsd PASS C1. fx_0 (Rewind) plays the mod's key 80, its sound, and sinks | keys 80; UI sounds none; world sounds rewind2
ZEDQA lsd PASS C1. fx_1 (Woosh) plays the mod's key 81, its sound, and sinks | keys 81; UI sounds none; world sounds woosh5
ZEDQA lsd PASS C1. fx_2 (Impact) plays the mod's key 75, its sound, and sinks | keys 75; UI sounds none; world sounds impact5
ZEDQA lsd PASS C1. fx_3 (Crowd) plays the mod's key 76, its sound, and sinks | keys 76; UI sounds none; world sounds crowd4
ZEDQA lsd PASS C1. fx_4 (War) plays the mod's key 77, its sound, and sinks | keys 77; UI sounds none; world sounds war4
ZEDQA lsd PASS C1. fx_5 (Synth) plays the mod's key 71, its sound, and sinks | keys 71; UI sounds none; world sounds synth1
ZEDQA lsd PASS C1. fx_6 (Airhorn) plays the mod's key 72, its sound, and sinks | keys 72; UI sounds none; world sounds airhorn3
ZEDQA lsd PASS C1. fx_7 (Sirens) plays the mod's key 73, its sound, and sinks | keys 73; UI sounds none; world sounds siren3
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
ZEDQA lsd C2. record B scratched: keys 79; UI sounds none; world sounds scratch1
ZEDQA lsd PASS C2. the scratch rocks record B back and forth, then it turns on | 7 moves in 600 ms; the rock left 0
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
ZEDQA lsd G1. the floor after ELEC 1 (the mod's own state): on on, mode waveElec1, main light 3
ZEDQA lsd PASS G2. after the mod's rest, rocker 2 (DISCO) lights, ELEC 1 goes out, the style is disco | keys none; UI sounds UI_Button_SELECT; world sounds none; style disco; speed_2 mode_2 lcd_ELECTRO:B light_1 arm_0 arm_1
ZEDQA lsd G3. the floor after DISCO (the mod's own state): on on, mode digitalLightningDisco, main light 3; its square has power false
ZEDQA lsd PASS G3. the floor's scheme follows the rocker: ELEC 1 then DISCO | waveElec1 -> digitalLightningDisco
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
ZEDQA lsd PASS K1. TRACK forward on the left CD half: the mod changes the song and CD half 1 reads 2 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the song slow8 -> slow8; the half 2; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd NOTE K2. TRACK forward again during the mod's rest (its keyPause true): the song stayed, the left half reads 3; keys none; UI sounds UIActivateButton; world sounds none
ZEDQA lsd PASS K3. TRACK back on the right CD half: the mod changes the song and CD half 2 reads 9 | keyUP nil, keyDOWN nil, keyLEFTRIGHT true; the song slow8 -> slow3; the half 9; keys none; UI sounds UIActivateButton; world sounds none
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
ZEDQA lsd PASS M3. the hand's pass runs on the booth (its overlay, after the controls draw) | 85 passes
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
