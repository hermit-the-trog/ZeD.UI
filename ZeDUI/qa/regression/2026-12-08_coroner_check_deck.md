# ZeD-UI regression - 2026-12-08 16:02 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-08 16:02:52 |
| Finished | 2026-12-08 16:08:51 (5 min 59 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\coroner_check.txt (2 scripts) |
| Result | **2/2 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 10000 to 10003 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 10002, 10003)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (7 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | coroner_check.lua | cr2 | PASS | 255 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 16:04:03

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=15 inCar=false vehicles=28 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre clock 17.64 -> 11.00 (daylight)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 1280x800
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.25 dir=%USERPROFILE%\ZomboidBranch\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. coroner_check.lua (`ZEDQA cr2`) - PASS, 255 s

- go 10001 at 16:04:12

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA cr2 armed
[ZeD.QA] run #2 ok=true
ZEDQA cr2 start deck 1280x800: TCA true, support true, exam wrapped true, autopsy wrapped true, card section true, errors at start 0
ZEDQA cr2 PASS ZeD's Coroner support is loaded and has wrapped both windows
ZEDQA cr2 PASS the item card has The Coroner's section
ZEDQA cr2 scene: table true (long true), bodies true true
ZEDQA cr2 PASS the examination opens from the menu's handler (Estimate time of death)
ZEDQA cr2 PASS the examination is a ZeD window
ZEDQA cr2 PASS it has a close box
ZEDQA cr2 PASS three tabs (Findings, Wounds, Cheat sheet): 3
ZEDQA cr2 PASS Close and Conclude in the foot band
ZEDQA cr2 help band: nil / Examine the body, then set your range on the timeline.
ZEDQA cr2 PASS no thermometer carried
ZEDQA cr2 PASS the temperature marker shows the danger color with no thermometer
ZEDQA cr2 help on the temperature, no thermometer: nil / You need a thermometer
ZEDQA cr2 SHOT cr2_deck_exam_no_thermometer.png
ZEDQA cr2 PASS the thermometer is seen once carried
ZEDQA cr2 PASS the pad drives the window (stand-in)
ZEDQA cr2 the D-pad reached: zone, bar, btn
ZEDQA cr2 PASS the D-pad walks the markers, the timeline and the keycaps
ZEDQA cr2 findings to do: temp, eyes, jaw, arm, livor, decomp, insects
ZEDQA cr2 test temp finished (a hold, 3011 ms)
ZEDQA cr2 test eyes finished (a hold, 1013 ms)
ZEDQA cr2 pull jaw reached 1.00, A let go
ZEDQA cr2 test jaw finished (a pull, 30 ms)
ZEDQA cr2 pull arm reached 1.00, A let go
ZEDQA cr2 test arm finished (a pull, 34 ms)
ZEDQA cr2 test livor finished (a hold, 1516 ms)
ZEDQA cr2 test decomp finished (a hold, 812 ms)
ZEDQA cr2 test insects finished (a hold, 1210 ms)
ZEDQA cr2 NOTE every finding done by the pad in 10.6 s
ZEDQA cr2 PASS every test done: holds, the thermometer and the pulls (7)
ZEDQA cr2 SHOT cr2_deck_exam_findings_dark.png
ZEDQA cr2 SHOT cr2_deck_exam_findings_light.png
ZEDQA cr2 SHOT cr2_deck_exam_findings_hicon.png
ZEDQA cr2 PASS a range across the whole bar is too wide
ZEDQA cr2 PASS Conclude stays dim (does nothing) while the range is too wide
ZEDQA cr2 PASS the stick moves the low handle (0.00 to 0.22)
ZEDQA cr2 PASS A swaps to the other handle
ZEDQA cr2 PASS the D-pad steps the high handle (1.000 to 0.990)
ZEDQA cr2 PASS a narrow range is fine
ZEDQA cr2 SHOT cr2_deck_exam_timeline.png
ZEDQA cr2 PASS Y goes to the Wounds tab (wounds)
ZEDQA cr2 wound regions: 17
ZEDQA cr2 NOTE every wound region looked at in 21 s
ZEDQA cr2 PASS every wound region done by holding A (17)
ZEDQA cr2 PASS the D-pad picks a cause of death (Infection (bite) to Blunt force)
ZEDQA cr2 SHOT cr2_deck_exam_wounds_dark.png
ZEDQA cr2 SHOT cr2_deck_exam_wounds_light.png
ZEDQA cr2 SHOT cr2_deck_exam_wounds_hicon.png
ZEDQA cr2 PASS Y again: the cheat sheet
ZEDQA cr2 SHOT cr2_deck_exam_guide_dark.png
ZEDQA cr2 SHOT cr2_deck_exam_guide_light.png
ZEDQA cr2 SHOT cr2_deck_exam_guide_hicon.png
ZEDQA cr2 PASS a click on the Findings tab shows it
ZEDQA cr2 PASS Escape closes the examination
ZEDQA cr2 PASS the close box closes it
ZEDQA cr2 PASS X concludes (the window closes on a narrow range)
ZEDQA cr2 after Conclude the queue holds: TCA_ExamResultAction
ZEDQA cr2 PASS a body on the table, undressed
ZEDQA cr2 PASS the autopsy opens from the table's menu handler (a kitchen knife only)
ZEDQA cr2 PASS the autopsy is a ZeD window
ZEDQA cr2 fact: Progress = 0%
ZEDQA cr2 fact: Cuts = 0
ZEDQA cr2 fact: Accuracy = 0%
ZEDQA cr2 fact: Hand = Steady hand
ZEDQA cr2 fact: Tool = Kitchen Knife (less precise)
ZEDQA cr2 PASS the facts rows are there (5)
ZEDQA cr2 PASS a poor tool (the kitchen knife) shows in the warning color
ZEDQA cr2 SHOT cr2_deck_autopsy_poor_tool.png
ZEDQA cr2 incision tool now: Base.Scalpel
ZEDQA cr2 PASS a full push of the stick is too fast: the cut slips, with a note
ZEDQA cr2 the note: Ouch! Too fast
ZEDQA cr2 SHOT cr2_deck_autopsy_slip_note.png
ZEDQA cr2 incision: seg 1 prog 0.00 cutting false st nil | blade 183,185 start 169,181 pointer 183.9652871709812,185.00397011704962 g 0.63 radius 8.9
ZEDQA cr2 after X (try 1): stage incision seg 1 prog 0.00 cutting false pad true pointer 169,181 blade 183,185 start 169,181
ZEDQA cr2 after X (try 1): stage incision seg 2 prog 0.00 cutting false pad true pointer 265,181 blade 225,199 start 265,181
ZEDQA cr2 after X (try 1): stage incision seg 3 prog 0.00 cutting false pad true pointer 217,195 blade 209,197 start 217,195
ZEDQA cr2 NOTE the incision cut by the stick, segment by segment in 2.4 s
ZEDQA cr2 PASS the incision is done: the step strip moves to Open (open)
ZEDQA cr2 PASS no forceps: the help band names the missing tool (Requires forceps or tweezers.)
ZEDQA cr2 SHOT cr2_deck_autopsy_missing_forceps.png
ZEDQA cr2 PASS the forceps are seen once carried
ZEDQA cr2 NOTE one side of the chest pulled open in 1.7 s
ZEDQA cr2 open: left 0, right 1
ZEDQA cr2 PASS B stops the autopsy part way (the window closes)
ZEDQA cr2 PASS the autopsy opens again
ZEDQA cr2 stopped at open (left open false, right true)
ZEDQA cr2 PASS it picks up where it stopped (open, left open false, right true)
ZEDQA cr2 SHOT cr2_deck_autopsy_resumed.png
ZEDQA cr2 NOTE the chest pulled open on both sides in 1.7 s
ZEDQA cr2 PASS on to the ribs (ribs)
ZEDQA cr2 SHOT cr2_deck_autopsy_ribs_dark.png
ZEDQA cr2 SHOT cr2_deck_autopsy_ribs_light.png
ZEDQA cr2 SHOT cr2_deck_autopsy_ribs_hicon.png
ZEDQA cr2 NOTE every rib sawn in 8.3 s
ZEDQA cr2 PASS on to the chest plate (plastron)
ZEDQA cr2 NOTE the chest plate lifted out in 0.9 s
ZEDQA cr2 PASS on to the organs (organs)
ZEDQA cr2 the first organ: heart, the tool over it true
ZEDQA cr2 SHOT cr2_deck_autopsy_organ_card.png
ZEDQA cr2 organs: heart done 0, attaches left 2, cutting false, active nil, drag false, st go, pad 214,212 blade 214,213 start 210,215, scalpel true, msgs 0
ZEDQA cr2 organs: heart done 0, attaches left 1, cutting false, active nil, drag false, st aim, pad 221,213 blade 221,212 start 221,213, scalpel true, msgs 0
ZEDQA cr2 organs: lung_l done 1, attaches left 1, cutting false, active nil, drag false, st held, pad 214,146 blade 215,147 start 225,227, scalpel true, msgs 0
ZEDQA cr2 organs: lung_l done 1, attaches left 0, cutting true, active nil, drag true, st held, pad 233,143 blade 231,143 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organs: lung_r done 2, attaches left 0, cutting true, active nil, drag true, st held, pad 204,153 blade 204,153 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organ cut stalled 3 s: liver attach 1 work 0.00 blade 218,247 line 216,246 to 223,257 g 0.63
ZEDQA cr2 organs: liver done 3, attaches left 0, cutting true, active nil, drag true, st held, pad 195,244 blade 193,243 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organs: stomach done 4, attaches left 1, cutting false, active nil, drag false, st held, pad 236,246 blade 237,247 start 204,274, scalpel true, msgs 0
ZEDQA cr2 organs: stomach done 4, attaches left 0, cutting true, active nil, drag true, st held, pad 226,225 blade 227,224 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organs: intestines done 5, attaches left 2, cutting true, active 1, drag false, st held, pad 198,279 blade 198,279 start 198,279, scalpel true, msgs 0
ZEDQA cr2 organs: intestines done 5, attaches left 0, cutting true, active nil, drag true, st held, pad 242,249 blade 243,250 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organs: pancreas done 6, attaches left 0, cutting true, active nil, drag true, st held, pad 242,249 blade 241,248 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organs: kidney_r done 7, attaches left 0, cutting true, active nil, drag true, st held, pad 201,245 blade 202,245 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organ cut stalled 3 s: kidney_l attach 1 work 0.05 blade 229,271 line 229,272 to 235,261 g 0.63
ZEDQA cr2 organs: kidney_l done 8, attaches left 0, cutting true, active nil, drag true, st held, pad 230,251 blade 230,251 start 217,249, scalpel true, msgs 0
ZEDQA cr2 organs: spleen done 9, attaches left 1, cutting true, active 1, drag false, st held, pad 246,259 blade 246,260 start 246,260, scalpel true, msgs 0
ZEDQA cr2 organs: bladder done 10, attaches left 1, cutting false, active nil, drag false, st held, pad 249,193 blade 249,191 start 212,337, scalpel true, msgs 0
ZEDQA cr2 NOTE every organ cut free and lifted out in 30.6 s
ZEDQA cr2 PASS the autopsy is done (done, organs 11, damage 0)
ZEDQA cr2 SHOT cr2_deck_autopsy_report_dark.png
ZEDQA cr2 SHOT cr2_deck_autopsy_report_light.png
ZEDQA cr2 SHOT cr2_deck_autopsy_report_hicon.png
ZEDQA cr2 PASS A on the report finishes
ZEDQA cr2 after Finish the queue holds:
ZEDQA cr2 items: organ TCA.Organ_heart, beta true, bullet true, corpse Base.CorpseFemale (a human corpse to the mod: true)
ZEDQA cr2 an organ card lines: Appearance: discolored and soft | Intact | Blackened, hardened tissue: typical signs of the infection.
ZEDQA cr2 PASS an organ: the card has a The Coroner section
ZEDQA cr2 SHOT cr2_deck_card_organ_dark.png
ZEDQA cr2 SHOT cr2_deck_card_organ_light.png
ZEDQA cr2 SHOT cr2_deck_card_organ_hicon.png
ZEDQA cr2 a beta blocker card lines: Steadies the hands during an autopsy (4.0 h)
ZEDQA cr2 PASS a beta blocker: the card has a The Coroner section
ZEDQA cr2 SHOT cr2_deck_card_beta.png
ZEDQA cr2 a spent bullet card lines: Undetermined caliber
ZEDQA cr2 PASS a spent bullet: the card has a The Coroner section
ZEDQA cr2 SHOT cr2_deck_card_bullet.png
ZEDQA cr2 a carried corpse card lines:
ZEDQA cr2 PASS a carried corpse: the card has a The Coroner section
ZEDQA cr2 the corpse picture as the card opens: hidden (its well runs past the card's foot)
ZEDQA cr2 SHOT cr2_deck_card_corpse_dark.png
ZEDQA cr2 SHOT cr2_deck_card_corpse_light.png
ZEDQA cr2 SHOT cr2_deck_card_corpse_hicon.png
ZEDQA cr2 NOTE the card scrolled until the corpse's well is in view in 5.3 s
ZEDQA cr2 PASS the corpse shows in its well once all of it is in the card's view (16 notches down)
ZEDQA cr2 PASS the corpse picture is hidden while its well is part way out of view, shown once in
ZEDQA cr2 PASS all of the corpse picture is inside the card (picture 254,133 90x163 in card 222,20 165x278)
ZEDQA cr2 PASS the corpse turns (1 to 3)
ZEDQA cr2 SHOT cr2_deck_card_corpse_well_dark.png
ZEDQA cr2 SHOT cr2_deck_card_corpse_well_light.png
ZEDQA cr2 SHOT cr2_deck_card_corpse_well_hicon.png
ZEDQA cr2 PASS the corpse picture hides at once when the card shows another item (18 ms)
ZEDQA cr2 NOTE the corpse's card again, scrolled to its well in 5.3 s
ZEDQA cr2 PASS the corpse picture back for the close test
ZEDQA cr2 PASS the corpse picture hides at once when the card closes (16 ms)
ZEDQA cr2 PASS with the mod's Corpse preview option off, no corpse picture (card scrolled to its foot)
ZEDQA cr2 the corpse in both hands: true
ZEDQA cr2 PASS the Equipment tab opens
ZEDQA cr2 PASS the Equipment tab shows the corpse's card (Base.CorpseFemale)
ZEDQA cr2 PASS the Equipment tab's card has a The Coroner section
ZEDQA cr2 NOTE the Equipment tab's card scrolled until the corpse's well is in view in 5.7 s
ZEDQA cr2 PASS the corpse shows in the Equipment tab's card (17 notches down)
ZEDQA cr2 PASS all of the corpse picture is inside the Equipment tab's card (picture 156,131 90x163 in card 27,20 360x278)
ZEDQA cr2 SHOT cr2_deck_card_corpse_equip_dark.png
ZEDQA cr2 SHOT cr2_deck_card_corpse_equip_light.png
ZEDQA cr2 SHOT cr2_deck_card_corpse_equip_hicon.png
ZEDQA cr2 PASS the corpse picture hides at once when the Equipment tab's card closes (36 ms)
ZEDQA cr2 safe mode for windows: true
ZEDQA cr2 PASS the examination opens with safe mode for windows on
ZEDQA cr2 PASS safe mode for windows: the mod's own window comes back
ZEDQA cr2 SHOT cr2_deck_exam_safe_mode.png
ZEDQA cr2 PASS no new errors in the game's error count (0 to 0)
ZEDQA cr2 65 passed, 0 failed
ZEDQA cr2 DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    2x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    2x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
