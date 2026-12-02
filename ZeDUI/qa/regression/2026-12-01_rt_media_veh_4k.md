# ZeD-UI regression - 2026-12-01 19:25 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-01 19:25:45 |
| Finished | 2026-12-01 19:28:34 (2 min 48 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rt_media_veh_only.txt (4 scripts) |
| Result | **4/4 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39466 to 39471 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39470, 39471)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rt_media.lua | rt_media | PASS | 28 |  |  |
| 4 | rt_vehicles.lua | rt_veh | PASS | 28 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39466 at 19:27:00

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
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

- go 39467 at 19:27:06

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rt_media.lua (`ZEDQA rt_media`) - PASS, 28 s

- go 39468 at 19:27:10

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rt_media start (163 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rt_media PASS the media modules are loaded (RtvFace, RadioTab, RadioOps, TwoWayFace, MapNotes, MapsTab, JournalReaders)
ZEDQA rt_media PASS the radio: given (Base.RadioRed)
ZEDQA rt_media PASS the radio: in hand, the Character window's Radio tab opens on it from the strip
ZEDQA rt_media PASS the radio: its own face draws in the tab | face radio_red, want radio_red
ZEDQA rt_media PASS on screen (the radio's face in the Radio tab): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS the radio: the face has its power control (power)
ZEDQA rt_media PASS the radio: a click on power turns the set on (the game's device data)
ZEDQA rt_media PASS the radio: the face has its tuning knob
ZEDQA rt_media PASS the radio: TUNE's right half tunes up one step | 93200 -> 93400
ZEDQA rt_media PASS the radio: TUNE's left half tunes back down | now 93200, want 93200
ZEDQA rt_media PASS the radio: power again turns it off
ZEDQA rt_media PASS the radio: the pad's first stop on the face is power | radio:tw:power
ZEDQA rt_media PASS the radio: A on the power stop turns it on
ZEDQA rt_media PASS the radio: A again turns it off
ZEDQA rt_media PASS the radio: the face has its pop-out button
ZEDQA rt_media PASS the radio: the pop-out button pops its face out
ZEDQA rt_media PASS on screen (the radio's face popped out): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_media PASS the radio: Escape puts the popped face away | Escape
ZEDQA rt_media PASS the radio wheel: Radio has its slices for the set in hand | 3 slices
ZEDQA rt_media PASS the radio wheel: its power slice turns the set on
ZEDQA rt_media PASS the radio wheel: Next station moves the channel | 93200 -> 94200
ZEDQA rt_media PASS the radio wheel: the power slice again turns it off
ZEDQA rt_media PASS the two-way: given (Base.WalkieTalkie2)
ZEDQA rt_media PASS the two-way: in hand, the Character window's Radio tab opens on it from the strip
ZEDQA rt_media PASS the two-way: its own face draws in the tab | face walkie_valutech@180, want walkie_valutech
ZEDQA rt_media PASS on screen (the two-way's face in the Radio tab): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS the two-way: the face has its power control (vol)
ZEDQA rt_media PASS the two-way: a click on power turns the set on (the game's device data)
ZEDQA rt_media PASS the two-way: the face has its tuning knob
ZEDQA rt_media PASS the two-way: TUNE's right half tunes up one step | 107600 -> 107800
ZEDQA rt_media PASS the two-way: TUNE's left half tunes back down | now 107600, want 107600
ZEDQA rt_media PASS the two-way: power again turns it off
ZEDQA rt_media PASS the CD player: given (Base.CDplayer)
ZEDQA rt_media PASS the CD player: in hand, the Character window's Radio tab opens on it from the strip
ZEDQA rt_media PASS the CD player: its own face draws in the tab | face cd_player, want cd_player
ZEDQA rt_media PASS on screen (the CD player's face in the Radio tab): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS the CD player: the face has its power control (power)
ZEDQA rt_media PASS the CD player: a click on power turns the set on (the game's device data)
ZEDQA rt_media PASS the CD player: VOL raises the volume (0.50 -> 0.60; it has no tuner)
ZEDQA rt_media PASS the CD player: power again turns it off
ZEDQA rt_media PASS a free room square with room for the TV beside it is found
ZEDQA rt_media PASS the TV's room has grid power (the grid turned on for the test)
ZEDQA rt_media PASS a TV is placed beside the character
ZEDQA rt_media PASS the World window's Radio list has the TV
ZEDQA rt_media PASS the World window's Radio tab opens from the strip
ZEDQA rt_media PASS the World window's Radio tab: a click on the TV's own tab picks it among the radios | idx 1, want 1 of 2
ZEDQA rt_media PASS the TV: its own face draws in the tab | face tv_black@392
ZEDQA rt_media PASS on screen (the TV's face in the World window): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS the TV: on the grid and off to start with
ZEDQA rt_media PASS the TV's face has its power key
ZEDQA rt_media PASS the TV: a click on power turns it on
ZEDQA rt_media PASS the TV's face has CH up
ZEDQA rt_media PASS the TV: CH up tunes the next channel | 1 -> 2
ZEDQA rt_media PASS the TV: power again turns it off
ZEDQA rt_media PASS the TV: a click on it in the world pops its face out |
ZEDQA rt_media PASS on screen (the TV's face popped out): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_media PASS the TV: a second click on it puts its face away
ERROR: General f:1196 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
ZEDQA rt_media back at 925,13040
ZEDQA rt_media PASS the World window's Maps tab opens from the strip
ZEDQA rt_media PASS the Maps tab draws its map
ZEDQA rt_media PASS on screen (the Maps tab): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS survey: the map restyles and draws | style survey
ZEDQA rt_media PASS survey: the map's own place labels show | 8 label layers, strongest alpha 255
ZEDQA rt_media PASS survey: the note hand keeps its ink | alpha 255
ZEDQA rt_media PASS color: the map restyles and draws | style color
ZEDQA rt_media PASS color: the map's own place labels show | 8 label layers, strongest alpha 255
ZEDQA rt_media PASS color: the note hand keeps its ink | alpha 255
ZEDQA rt_media PASS paper: the map restyles and draws | style paper
ZEDQA rt_media PASS paper: the map's own place labels are hidden (the paper prints its own) | 8 label layers, strongest alpha 0
ZEDQA rt_media PASS paper: the note hand keeps its ink | alpha 255
ZEDQA rt_media PASS the note tool arms from the Maps header
ZEDQA rt_media PASS a note placed at the cursor lands once in the game's own map marks | marks 10 -> 11
ZEDQA rt_media PASS the cursor finds the note
ZEDQA rt_media PASS ZeD's menu on the note offers Delete
ZEDQA rt_media PASS on screen (the menu on a map note): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS Delete takes the note off the map | marks now 10
ZEDQA rt_media PASS zoom: the map is up
ZEDQA rt_media PASS zoom: the mouse wheel zooms the map | 16.00 to 16.13
ZEDQA rt_media PASS zoom: the pad's trigger zooms it (gpZoom)
ZEDQA rt_media PASS pan: the pad's cursor at the map's edge pans it (gpMoveCursor) | 735.1 to 87.0
ZEDQA rt_media SKIP pan: a drag pans the map (the pointer could not be moved on this run)
ZEDQA rt_media PASS unfold: the Maps header has its unfold button
ZEDQA rt_media PASS unfold: the map opens in a window of its own and draws there
ZEDQA rt_media PASS unfold: the live map is the pop-out's
ZEDQA rt_media PASS on screen (the unfolded map): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_media PASS fold: the drawer shows the fold-back place
ZEDQA rt_media PASS fold: a click on the drawer folds the map back into the tab
ZEDQA rt_media PASS survey: MapsSurvey is loaded and the map is up
ZEDQA rt_media PASS survey: opening Survey raises no Lua error and trips no fault | errors 0 -> 0
ZEDQA rt_media PASS on screen (the Survey map): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS survey colors: the roads, water and buildings in the theme's palette | light
ZEDQA rt_media PASS survey colors: the map keeps the palette it drew | light
ZEDQA rt_media PASS survey woods: the forest layer carries the theme's tree-mark tile | 1 texture stops, media/textures/ZeD/map/woods_light.png
ZEDQA rt_media PASS survey lakes: a lake layer per lake, just above the water, in the lake blue | 59 lakes, water at 2
ZEDQA rt_media PASS survey recolor: a status-colour change recolors it once, no new layers | light:cb, 1 restyles, layers 85 -> 85
ZEDQA rt_media PASS survey recolor: the status colours put back, the palette follows
ZEDQA rt_media PASS survey grid: lines and letters drawn, all on the map | 9 lines, 5 letters, 0 off the map
ZEDQA rt_media PASS survey scale: the bar is its metres x px per square, boxed at the foot | want 186 px for 2 km; bar true, box true, label true, N true
ZEDQA rt_media PASS survey places: MapsSurveyData has places
ZEDQA rt_media PASS survey places: a badge at each place in view from zoom 15 | zoom 15, 15 badges of 19 px, 15 places in view
ZEDQA rt_media PASS survey places: no place badges below zoom 15 | zoom 14.899999618530273, 0 badges
ZEDQA rt_media PASS survey shields: MapsSurveyData has route shields
ZEDQA rt_media PASS survey shields: every shield drawn carries its number, 110 px apart, off the town names | zoom 14, 3 shields, 3 numbered, 0 too close, 0 on a town name
ZEDQA rt_media PASS survey bridges: MapsSurveyData has bridges
ZEDQA rt_media PASS survey bridges: a bridge in view gets its two lines, wholly on the map | zoom 16, 30 marks by it, 0 off the map
ZEDQA rt_media PASS survey towns: MapsSurveyData has a city (size 3)
ZEDQA rt_media PASS survey towns: a dot per town in view, a filled square for a city | zoom 12, 3 dots and 1 squares for 4 towns (1 cities)
ZEDQA rt_media PASS survey zone: MapsSurveyData has the map's bounds
ZEDQA rt_media PASS survey zone: magenta bars inside the edge, its label wholly on the map | 210 bars, 0 outside the bounds, label true
ZEDQA rt_media PASS survey key: the Maps band has the Key button
ZEDQA rt_media PASS survey key: the Key button opens Survey's key with its two pages
ZEDQA rt_media PASS survey key: Symbols turns the page; the key fits on the map | symbols, panel 812x424.15234375 on a 840x456 map
ZEDQA rt_media PASS on screen (the map key, Symbols): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS survey key: Colors turns it back; the key fits on the map | colors
ZEDQA rt_media PASS on screen (the map key, Colors): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS survey key: its close box shuts it
ZEDQA rt_media SKIP Light map switch on the Maps tab (theme light, toggleLight true)
ZEDQA rt_media PASS a flyer and a notebook are given
ZEDQA rt_media PASS the Character window's Journal tab opens from the strip
ZEDQA rt_media PASS Papers lists the flyer carried
ZEDQA rt_media PASS the flyer has its row on the page
ZEDQA rt_media PASS on screen (the Journal's Papers page): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS Papers: a click on the flyer's row opens it on the page | ustoreitmuldraugh
ZEDQA rt_media PASS on screen (the flyer open on the Papers page): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS Papers: Back on the open flyer returns to the list
ZEDQA rt_media PASS Notebooks lists the notebook carried, with its row
ZEDQA rt_media PASS a click on the notebook's row picks it
ZEDQA rt_media PASS on screen (the Journal's Notebooks page): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_media PASS light to write by (noon set for the test)
ZEDQA rt_media PASS the quick note's Write button is live
ZEDQA rt_media PASS the line written from the quick note is kept on the notebook's page (ZeD_WriteNoteAction)
ZEDQA rt_media PASS the notebook's Open full button is live
ZEDQA rt_media PASS Open full opens the notebook in ZeD's reader
ZEDQA rt_media PASS the reader opens it to write (a pencil carried)
ZEDQA rt_media PASS the reader shows the written line on its first page
ZEDQA rt_media PASS on screen (the reader): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_media PASS Done keeps the second page's text as written
ZEDQA rt_media PASS Done keeps the first page's line
ZEDQA rt_media PASS Done closes the reader
ZEDQA rt_media PASS the Journal page draws its write box and tag picks
ZEDQA rt_media PASS on screen (the Journal page): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_media PASS a click on a tag pick ticks it (news)
ZEDQA rt_media PASS the Journal page has its Save
ZEDQA rt_media PASS Save writes the entry at the top of the log | ZEDQA rt log: the water tower is dry (2 entries, were 1)
ZEDQA rt_media PASS the entry keeps the ticked tag
ZEDQA rt_media PASS Save clears the box and the ticks
ZEDQA rt_media PASS Recipes: the page draws its recipe rows | 1172 rows
ZEDQA rt_media PASS on screen (the Journal's Recipes page): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_media PASS Recipes: a list of one group draws no fold head
ZEDQA rt_media PASS book: the guide opens as the book, at its first spread
ZEDQA rt_media PASS on screen (the guide book): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_media PASS book: its strip has Next page
ZEDQA rt_media PASS book: Next page turns a page (mouse) | 2
ZEDQA rt_media PASS book: the wheel turns back | 1
ZEDQA rt_media PASS book: RB turns on (its own pad handler) | 2
ZEDQA rt_media PASS book: the right arrow key turns on | 3
ZEDQA rt_media PASS book: its strip has Contents
ZEDQA rt_media PASS book: Contents opens the contents spread | 2, want 2
ZEDQA rt_media PASS book: the contents spread lists its chapters
ZEDQA rt_media PASS book: a contents row opens its chapter | 4, want 4
ZEDQA rt_media PASS book: its strip has the start-up box
ZEDQA rt_media PASS book: the start-up box flips the game's own option
ZEDQA rt_media PASS book: a second press puts the option back
ZEDQA rt_media PASS book: a click on a spoiler bar shows its numbers | SurvivalGuide_treat_water_title#1
ZEDQA rt_media PASS book: that bar is gone from the page
ZEDQA rt_media PASS book: opening the guide again hides the spoilers again
ZEDQA rt_media PASS book: A on the pages shows every spoiler on the spread
ZEDQA rt_media PASS Escape closes the book (and the pause menu stays shut)
ZEDQA rt_media PASS B closes the book (its own pad handler)
ZEDQA rt_media PASS F1: with the Health tab open the guide's topic is First aid | SurvivalGuide_first_aid_title
ZEDQA rt_media PASS F1: the key opens the book on that topic, past its first spread | 21
ZEDQA rt_media PASS on screen (the guide book opened by F1): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_media PASS F1: the key again closes the guide
ZEDQA rt_media PASS the Simple look opens the guide window
ZEDQA rt_media PASS on screen (the guide window): every ZeD window and pop-up inside 3840x2160 | 9 seen
ZEDQA rt_media PASS Escape closes the guide window
ZEDQA rt_media PASS Health: its fill blocks draw their heads
ZEDQA rt_media PASS Health: a click on a fill block's head is taken
ZEDQA rt_media PASS Health: a fill block's head folds or opens its block | moodles: false -> true
ZEDQA rt_media PASS Health: pressed again, the block is back as it was
ZEDQA rt_media PASS Thermal: the region grid draws its cells
ZEDQA rt_media PASS Thermal: a click on a grid cell picks that region | Head, want Head
ZEDQA rt_media PASS on screen (the Thermal tab): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_media PASS Hair and beard: the Identity tab draws the section's part switch
ZEDQA rt_media PASS Hair and beard: a click on the switch changes the part | beard, want beard
ZEDQA rt_media PASS Hair and beard: a click on a row picks it | h:untie:FabianCurly
ZEDQA rt_media PASS Hair and beard: Cut is live for the picked row
ZEDQA rt_media PASS Hair and beard: Cut queues the game's haircut (ISCutHair)
ZEDQA rt_media PASS Hair and beard: stopped at once, the hair is as it was | Grungey
ZEDQA rt_media PASS put back: the character is where it started | 925,13040
ZEDQA rt_media PASS put back: the hands hold what they held
ZEDQA rt_media end: 188 pass, 0 fail, 2 skipped
ZEDQA rt_media VERDICT PASS 188
ZEDQA rt_media DONE
```

### 4. rt_vehicles.lua (`ZEDQA rt_veh`) - PASS, 28 s

- go 39469 at 19:27:41

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rt_veh start (48 steps)
[ZeD.QA] run #4 ok=true
ZEDQA vp rt_veh player=925,13040 grid=19 chunks (152 tiles) loaded x 848-1000 y 12968-13120 sq=917,13030 dist=13.5 chunk=true inMap=true car=Base.ModernCarLightsMeadeSheriff at 917.0,13030.0 dist=13.5 vehicles=32
ZEDQA car rt_veh Base.CarLightsPolice spawned on spot 11 (917,13030)
ZEDQA rt_veh PASS a police car spawned beside the character, the character in the driver's seat | nil
ZEDQA rt_veh PASS dash: ZeD's dash shows in the car
ZEDQA rt_veh PASS dash: the game's own dash is not shown beside ZeD's
ZEDQA rt_veh PASS dash: it has a design for the car | police
ZEDQA rt_veh PASS dash: its design has gauges | 5 needles
ZEDQA rt_veh PASS dash: its design has lamps | 9 lamps
ZEDQA rt_veh PASS on screen (the dash): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_veh PASS dash: a click on the ignition puts the key in
ZEDQA rt_veh PASS dash: key on, engine off: the bulb check lights the lamps | check true, battery true, engine true, oil true
ZEDQA rt_veh PASS dash: a second click on the ignition starts the engine (the game's start) | 0 retries
ZEDQA rt_veh PASS dash: running: the rev needle is up | rpm 754
ZEDQA rt_veh PASS dash: the fuel needle reads the full tank | fuel 1.00
ZEDQA rt_veh PASS dash: running: the bulb check is over (oil lamp dark) | false
ZEDQA rt_veh PASS on screen (the dash, engine running): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_veh PASS dash: it has its headlight switch | tripReset lights lock trunk ignition lbar siren temp heat fan ac def vol radio chup chdn mem mic mute tune
ZEDQA rt_veh PASS dash: a click on the headlight switch flips the headlights | false -> true
ZEDQA rt_veh PASS dash: a second click puts the headlights back | false
ZEDQA rt_veh PASS radio: ZeD's hook is on the wheel's Device Options
ZEDQA rt_veh PASS radio: Device Options brings the car radio up close | ham
ZEDQA rt_veh PASS on screen (the car radio): every ZeD window and pop-up inside 3840x2160 | 9 seen
ZEDQA rt_veh PASS radio: it has a power control | vol chup chdn mem mic mute tune
ZEDQA rt_veh PASS radio: the click turns it on (the game's radio action)
ZEDQA rt_veh PASS radio: with the engine running it plays
ZEDQA rt_veh PASS radio: it has a tuning knob | vol chup chdn mem mic mute tune
ZEDQA rt_veh PASS radio: a click on TUNE's right half moves the frequency | 99600 -> 99800
ZEDQA rt_veh PASS radio: TUNE's left half tunes it back | 99600
ZEDQA rt_veh PASS radio: Device Options again puts it away
ZEDQA rt_veh PASS seats: ZeD's hook is on the seat key
ZEDQA rt_veh PASS seats: a car the cabin cannot lay out gets ZeD's seat chooser | ZeD_SeatChooser
ZEDQA rt_veh PASS seats: it lists every seat of the car | 4 of 4
ZEDQA rt_veh PASS seats: the driver's seat is yours | you
ZEDQA rt_veh PASS on screen (the seat chooser): every ZeD window and pop-up inside 3840x2160 | 9 seen
ZEDQA rt_veh PASS seats: it closes
ZEDQA rt_veh PASS seats: in Lite the seat key opens the cabin pop-out | pop-out true, chooser false
ZEDQA rt_veh PASS on screen (the seat pop-out): every ZeD window and pop-up inside 3840x2160 | 9 seen
ZEDQA rt_veh PASS seats: the cabin pop-out closes
ZEDQA rt_veh PASS siren: the police car has a lightbar
ZEDQA rt_veh PASS siren: ZeD's hook is on the wheel's Lightbar
ZEDQA rt_veh PASS siren: the Lightbar brings the siren controller up close
ZEDQA rt_veh PASS siren: its plate is loaded (SirenPlate, PhysPx)
ZEDQA rt_veh PASS on screen (the siren controller): every ZeD window and pop-up inside 3840x2160 | 9 seen
ZEDQA rt_veh PASS siren: LIGHTS has its 1 position | lights:0 lights:1 lights:2 lights:3 lights:knob siren:0 siren:1 siren:2 siren:3 siren:knob
ZEDQA rt_veh PASS siren: a click on LIGHTS 1 turns the bar on (the game's command) | 1
ZEDQA rt_veh PASS siren: the dash's lightbar lamp follows | true
ZEDQA rt_veh PASS siren: a click on its OFF puts the bar back | 0
ZEDQA rt_veh PASS dash: a click on the ignition shuts the engine off
ZEDQA rt_veh PASS vehicle: the game's Vehicle Mechanics inspects the car and opens the World window's Vehicle tab
ZEDQA rt_veh PASS dash: out of the car, ZeD's dash is put away | in a car false, dash false
ZEDQA rt_veh PASS vehicle: the tab lists the car's parts | 41 of 41
ZEDQA rt_veh PASS vehicle: the parts' rows are drawn | 41
ZEDQA rt_veh PASS on screen (the Vehicle tab): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_veh PASS vehicle: a click on a part's row opens its card | Muffler (want Muffler)
ZEDQA rt_veh PASS vehicle: the same row again closes the card | nil
ZEDQA home rt_veh moved from 916,13027,0 to the drag strip
ZEDQA car rt_veh took away a car an earlier spawn left behind
ZEDQA vp rt_veh player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=910,13037 dist=15.9 chunk=true inMap=true car=Base.Trailer_Livestock at 910.0,13037.0 dist=15.9 vehicles=40
ZEDQA car rt_veh Base.Trailer_Livestock spawned on spot 12 (910,13037)
ZEDQA rt_veh PASS trailer: an animal trailer spawned beside the character | nil
ZEDQA rt_veh PASS trailer: ZeD's hook is on the game's Check Animals
ZEDQA rt_veh PASS trailer: Check Animals opens the Vehicle tab on the trailer's page | tab vehicle, trailer true
ZEDQA rt_veh PASS on screen (the trailer's page): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_veh PASS put back: the character out, the key taken back, the car removed
ZEDQA rt_veh end: 58 pass, 0 fail, 0 skipped
ZEDQA rt_veh VERDICT PASS 58
ZEDQA rt_veh DONE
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
