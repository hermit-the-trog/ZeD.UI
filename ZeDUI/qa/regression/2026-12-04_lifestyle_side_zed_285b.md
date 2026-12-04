# ZeD-UI regression - 2026-12-04 11:55 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-04 11:55:30 |
| Finished | 2026-12-04 12:03:50 (8 min 20 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_rerun_zed.txt (4 scripts) |
| Result | **4/4 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40683 to 40688 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40687, 40688)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 2 restored)
- keysB42.ini put back byte for byte (the run had changed it)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 7 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_workbench.lua | lsi | PASS | 56 |  |  |
| 4 | hud_fade.lua | hf | PASS | 261 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 7 s

- go 40683 at 11:57:51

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

- go 40684 at 11:58:01

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_workbench.lua (`ZEDQA lsi`) - PASS, 56 s

- go 40685 at 11:58:05

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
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
ZEDQA lsi PASS W17. the workbench going closes it (within 30 s: the mod's own count) | after 31.9 s
ZEDQA lsi PASS Q0. the window on Production, Start on | production
ZEDQA lsi PASS Q1. Start over another project asks ZeD's question | 1501,961 841x238
ZEDQA lsi PASS Q1. the mod's own panel does not show
ZEDQA lsi PASS Q1. in the mod's words | It seems you may have been working on another project. Are you sure you want to abandon it?
ZEDQA lsi PASS Q1. the window waits under it | true
ZEDQA lsi PASS Q1. the question is whole on the screen | 1501,961 841x238
ZEDQA lsi shot lsiz_07_abandon_question
ZEDQA lsi PASS Q2. No keeps the window | true
ZEDQA lsi PASS Q2. and starts nothing
ZEDQA lsi PASS Q3. Yes closes the window | false
ZEDQA lsi PASS Q3. and sets the mod's work up (the character goes to the workbench) | ISWalkToTimedAction, LSIWAddItems
ZEDQA lsi Q4. Set-up for Inventing in the menu: true, off true (Nothing new to create.)
ZEDQA lsi PASS Q4. Set-up for Inventing over a project asks ZeD's question | 1501,961 841x238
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

### 4. hud_fade.lua (`ZEDQA hf`) - PASS, 261 s

- go 40686 at 11:59:05

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hf start: the HUD fade (punch 285), Build's checks 1 to 7 and 9; the real pointer through release_check_mouse.ps1
[ZeD.QA] run #4 ok=true
ZEDQA hf PASS 0. the setting is at its default, 10 seconds | reads 10, item 2
ZEDQA hf PASS 0. the belt, watch, dash, moodles and hints draw through the fade | ZeD_BeltHUD.prerender ZeD_Watch.prerender ZeD_Dashboard.prerender ZeD_MoodleLayer.prerender ZeD_HintStripHUD.prerender
ZEDQA hf NOTE 0. the scene: belt shown true drawn true; watch shown true; moodles layer true; hint strip true; slot at 1702; screen 3840x2160
ZEDQA hf shot hf_01_shown
ZEDQA hf shot hf_02_half_way
ZEDQA hf PASS 1. hands off, the HUD stays up until 9.7 s | lowest alpha 1.00 over 499 frames
ZEDQA hf PASS 1. it starts to fade 10 s after the last use | after 10014 ms; wakes since: none
ZEDQA hf PASS 1. it fades out over about a second | from its slope: 1000 ms (alpha 0.99 then 0.58 404 ms later); first frame under 1 to the first at 0: 1902 ms, the half-way picture's pause inside
ZEDQA hf PASS 1. 12 s hands off: gone, and it takes no clicks | alpha 0.00, live false
ZEDQA hf PASS 6. faded, the belt lets the pointer through (the game's flag off) | consumes false
ZEDQA hf PASS 6. on the way out it lets go at half | let go at alpha 0.48, the frame before 0.50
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
ZEDQA hf PASS 6. on the way back the belt takes clicks from about half | took them at alpha 0.50 after 503 ms, the frame before 0.49
ZEDQA hf PASS 2. the pointer swept across the belt (1.5 s) does not wake it | wakes none, alpha 0.00
ZEDQA hf PASS 2. swept back slowly (6 s, a few pixels a frame), still no wake | wakes none, alpha 0.00
ZEDQA hf PASS 2. the pointer resting where the belt sits brings the HUD back | after 297 ms from the helper's done (it rests ~250 ms before)
ZEDQA hf shot hf_06_rest_wakes
ZEDQA hf PASS 2. a menu opened on the pad (the input on the pad) brings the HUD back | mode gamepad, ms since a click 29833, wakes menu
ZEDQA hf PASS 2. the pad on the belt brings the HUD back and holds it | pad on it true, alpha 1.00, why belt
ZEDQA hf PASS 2. still held while the pad stays on the belt | alpha 1.00
ZEDQA hf shot hf_07_pad_belt_holds
ZEDQA hf PASS 2. the pad off the belt, the count starts | last use 2562 ms ago
ZEDQA hf PASS 2. a D-pad wheel open brings the HUD back and holds it | wheel true, alpha 1.00, why wheel
ZEDQA hf shot hf_08_pad_wheel_holds
ZEDQA hf PASS 2. the wheel closes again | state nil
ZEDQA hf PASS 3. the Character window (the inventory) opens
ZEDQA hf shot hf_09_character_window_holds
ZEDQA hf PASS 3. the Character window open 13 s holds the HUD up | lowest alpha 1.00, why inventory
ZEDQA hf PASS 3. closed, the HUD stays its full time first | 9 s after the close, alpha 1.00
ZEDQA hf PASS 3. the count starts when it closes: the fade 10 s after | after 9998 ms
ZEDQA hf PASS 3. the World window open brings the HUD back | open true, alpha 1.00, why inventory
ZEDQA hf PASS 3. and holds it while open | lowest 1.00, last use 8 ms ago
ZEDQA hf shot hf_10_world_window_holds
ZEDQA hf PASS 3. a rolled-up window does not hold the HUD | rolled true, highest alpha 0.00, why inventory
ZEDQA hf shot hf_11_rolled_up_no_hold
ZEDQA hf PASS 4. speed 0 pauses the game | isGamePaused true
ZEDQA hf shot hf_12_paused_speed0_holds
ZEDQA hf PASS 4. paused (speed 0) 12 s, 5 s after the last use: it does not fade | lowest alpha 1.00
ZEDQA hf PASS 4. played again, still up 4 s on | alpha 1.00
ZEDQA hf PASS 4. the rest of the time after the pause: it fades about 5 s after playing again | after 5017 ms
ZEDQA hf PASS 4. Escape opens the pause menu and pauses | menu true, paused true
ZEDQA hf shot hf_13_pause_menu_holds
ZEDQA hf PASS 4. the pause menu up 12 s, 3 s after the last use: it does not fade | lowest alpha 1.00
ZEDQA hf PASS 4. the rest of the time after the pause menu: it fades about 7 s after | after 6964 ms, menu shut true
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
ZEDQA hf NOTE 9. the dash's controls: tripReset lights lock trunk cruise(off) ignition ash temp heat fan ac def radio mute seek preset1 preset2 preset3 preset4 preset5 preset6 vol tune
ZEDQA hf shot hf_20_dash_shown
ZEDQA hf PASS 9. hands off, the driver's dash fades with the rest | alpha 0.00, drawn faded: dash true
ZEDQA hf shot hf_21_dash_faded
ZEDQA hf PASS 9. faded, a wheel turn on the radio knob does nothing to it | wakes none, volume 1 -> 1
ZEDQA hf PASS 2. the pointer resting on the driver's dash brings the HUD back | wakes rest
ZEDQA hf PASS 2. turning the dash's radio knob while driving is a use: the count starts over | wakes knob, turned 7955 ms after the rest's wake, volume 1 -> 1
ZEDQA hf PASS 9. so the dash does not fade at the 10 s mark | lowest alpha 1.00 from the turn to 11508 ms after the rest's wake
ZEDQA hf shot hf_22_knob_keeps_it_up
ZEDQA hf PASS 9. then it fades 10 s after the turn | after 10015 ms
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
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "CleaningLiquid001"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Sponge"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Violin"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "RemoteCraftedV1"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Chainsaw"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Geometry"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Materials"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Mesh"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "ObjectCapture"
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
