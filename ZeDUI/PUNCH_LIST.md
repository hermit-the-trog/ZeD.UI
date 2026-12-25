# ZeD-GUI punch list

The handoff between the QA session and the build session (director, Oct 30 2026, "ZeD-GUI QA
overhaul and punch list"). QA writes findings here and never fixes them; the build session works
from it; the director sees everything and decides. The director's notes go here at any time,
even while a check is running. Nothing is dropped: an idea lands here.

Each finding: what is wrong, where, how it was found; the cause in plain words; the ways to fix
it with their trade-offs; then the director's choice. A fix waits for that choice (a "put it
back to spec" for something already locked still waits for a yes).

States: **open** (found, no choice yet), **chosen** (the director picked a fix: build may start),
**fixed** (build says done; QA to confirm), **confirmed** (QA checked it in game).

## Status check, Dec 23 2026 (the Overseer)

On Dec 23 every item of this list, 1 to 346, was read against the code of both lines (main at 2e9873370, `bridges-12` at
68c77d130) and against QA's papers, and the papers were read for what is owed and has no number here. It was a read:
nothing was run in the game for it, so "never seen", "never tried" and the like below mean that no paper was found which
shows it. The rows were then brought up to date for that evening: QA's run on the live builds (db29b7c61), Build's
punches 346 to 350, Hermit's three answers and what QA put into the repo after its run (through e6b1ae60f).

Of the 379 rows (the 346 numbers with their lettered parts) 263 were done and 17 had been closed with nothing left to
build (the last paragraph). The rest stand below by whose move it is, with what the papers owe beyond the list: those
rows are marked S and a number, which is this check's own, so that a session can name one. An item that is not named
below is done. The old headers under "Open" were not rewritten: where a header and this check differ, the check is
newer.

Hermit's word of Dec 8 stands over all of it: no new features, finish the list, keep it fast. A row that would be a new
feature says "best closed" and waits for his yes: it is advice, since he has added to 1.1 and 1.2 himself after that
day. His questions are asked by the Overseer, as choices.

Closed by QA's run of that evening on the live builds: the last presses of 335, 336, 337, 339, 341, 344 and 345. Left
out there on purpose: hud1-3 and menu2-8 (335) and, on 1.2 alone, press-2, rows-2 and rows-3 (336), each for the reason
QA's paper gives (`ZeDUI/qa/CHECK_release_1_2_5_20261223.md`, on main). On 1.2 alone the count in a heading of press-7
(336) was left out too, for the reason at the head of QA's script (`ZeDUI/tools/qa/fx_rest.lua`, on main).

### The next pair, in the making

Hermit, Dec 23: "continue with any punchlist items". Punches 346 to 353 were built that evening and night. QA pressed all
of them on both lines on Dec 24 (`ZeDUI/qa/next_pair_20261223/one_test.md`, on main): what they mended works, and only three
places in Maps were worse than in the live versions, all from the first build of 351. The same day Hermit turned 351 around
(lines out, no added spacing), picked its 14 places from pictures ("All nine", "All five") and put the craft mend of 356 in.
QA's 21 findings are item 358. All of it is on both lines now. What is left is one sitting of QA's on what changed since
its test (`ZeDUI/qa/next_pair_20261223/to_press.md`). No send is asked for yet.

| Item | Where it stands |
|---|---|
| 346 | Built, sims pass and right in Build's own look in the game on both lines (`look_width.lua`) but for the presses its item lists as still to press: a narrow window in Grid view comes back narrow and lists side by side keep their own picks, with what stood beside those two. QA fitted `vk7_listgrid.lua` and `bxr_craft.lua` to the new widths that evening (cb1046476). |
| 347 | Built, sims pass; in the game Build has seen only the radio's and the CD player's line. It is what was left of QA's hunt, id by id. It took in S39, S43 and S54 and parts of S37, S52 and S57 of this check. It also took in two things with no row here: the dead click areas of the right-click menu (6faf43816 and, on 1.2, 164a22411: nothing a player sees changes and item 347 has no line for it) and what QA's first list of the hunt still asked for, which Build went down id by id (what 347 does not name was done already or owed nothing). The three calls it left for the director are answered: the last row of this table. |
| 348 | QA's evening run, first fault (the last piece of 342): in Sandbox options in a running game, with a controller, the question "Apply 1 change to this save?" came with no mark on it and the next A changed the setting back. Built, sims pass, right in Build's look in the game (`look_edges.lua`), with four older faults that second reads found beside it. |
| 349 | QA's evening run, second fault: a dark line one dot wide at the right edge of some tabs. Built for every band, heading, card and tab in every window, sims pass, right in Build's look in the game, with what a second read found beside it. |
| 350 | QA's evening run, third fault: the staff's Log card said "1 commands dropped so far". Built in all 28 languages, with more lines that count one. Not seen in the game yet: it needs a server. |
| 351 | Hermit, Dec 23 in the evening: "Look for divider lines that are drawn too close to buttons—vice versa. Item cards do this with the assignment buttons (⭐️ for example)". First built as a rule of 6 clear units, which made bands and rows taller. He turned that around on Dec 24: a line that bumps a button comes out, and no space is added. Built so on both lines, with the 14 places he picked from pictures: item 351. |
| 347's three calls | Hermit's answers of Dec 23 in the evening, given in the Overseer's session as choices. Saving an outfit or a sandbox preset under a name already in use: he picked "Ask first", the question the Traits page already has. The ten inherited traits of animals that the game does nothing with: he picked "Only what works", so strong comes off an animal's card and it lists the 18 the game acts on. The chat's Name color: he picked "Bring it back", the small palette in the chat menu again, once QA has seen in the game that a picked color is still his after he leaves and comes back; if the game still refuses, Name color keeps opening Options. Built the same evening on both lines: item 352. |
| 353 | QA's read of the pair (`ZeDUI/qa/next_pair_20261223/qa_read.md`): 28 faults, each mended or answered on both lines but A12, which is in the Loadouts add-on, and A16, which waits in 354. Sims pass; what was seen in the game stands in the item. Two of the animals' traits wait for the director. |
| 356, its craft mend | A craft at a bench across the room makes something again. In this pair by Hermit's word of Dec 24. Seen in the game on both lines with the real buttons: nothing made in 1.1.9 and 1.2.5, all of it made with the mend. |
| 358 | The 21 findings of QA's one test, each mended on both lines but the three in Maps, which went with 351's first build. Tests pass; QA presses them in its sitting. |
| 359 | The plain time, 1:20, wherever a span of time stood as a number and a letter. The director's pick, Dec 24. On both lines, in all 28 languages, read twice, every test passes. QA's sitting is next. |
| 360 | On a server, an admin's right-click menu has its Tools row right after joining. For the pair after this one; mended on private copies, tests pass. |

### Build's move: small older ones

| Item | What is left |
|---|---|
| 90 | Four English lines in British spelling: "Grey seamless", "a cool blue-grey", "cancelled the invitation" and, on 1.2 only, "stopped grey". The third, a log line, has a second copy inside the code. |
| 113 | The Zones card shows a code name where the game has no English word. |
| 217 | The timing line written for this item still prints to the log each time the windows are hidden. |
| 262 | The drawn controller under Options, Controls still labels the View button "Layout" beside "ZeD wheel", and a dead sentence about layout sits in the word list. |
| 263 | The Controller map, the form card, the Photo Studio and the console still swallow Start. |
| 228i | The window box cannot be reached by controller on eleven small windows: the guide, the guide book, the Controller map, the seat picker, the console, the form card, the appliance pop-outs, the car radio, the siren, the two-way radio and the Keyboard map. |
| 297 | With the Simple watch setting on, a watch's card still shows the art face. |
| 314 | Mod reset still uses the old file calls, and nobody has pressed Reset on 42.23. On 1.2 the Military Grid support writes that mod's settings file through ZeD's own storage, where the mod may not read it. |
| 328 | With a controller the game's color picker cannot be worked from the admin's Edit item card. |
| S2 | With a controller, Down from Craft goes into the rows of the recipe list. QA asked whether that is meant; nothing answers. |
| S3 | On the Mods screen at 4K the foot line about the menu's picture is cut at "after a r..." (1.2 only). |
| S8 | The Journal's month heading can read "January 0 (1)" for an entry with no year. |
| S9 | A bed's right-click menu was headed with the name of a car parked beside it. |
| S31 | Eight faults of QA's hunt were left unsure: c01-B5, c19-B2, c19-B5, c32-B8, c44-S3, c47-B2, c47-B4 and c53-O4. Say fault or not for each. The last is the lowest game version in `mod.info`: 42.17, though only 42.23 is tested. |
| S47 | Three faults in QA's tools that QA left to Build: `whole_run.py --rt` runs with both release gates off and drops the result; the test bridge continues "the latest save" without looking at which save that is; an empty go file counts as a go. |
| S52 | The two risky right-click rows (drop a named item, smash a car's window) are still told by their first word. Match them whole, for the languages that put the name first. |
| S57 | ZeD treats 14 game calls as refused by the game's version (15 on the live pair), and the released 42.23 holds no such refusal. Try them, or keep the list and say why. |
| S58 | Three stale tool files in the mod's game folder in the repo. Not shipped. |
| S73 | Five lines still tell a player on 42.23 that his files are in the Zomboid/Lua folder: the three of Save setup and the two of the Reset question, in every language. |
| S80 | Trims that change nothing a player sees: the old dash and watch pictures, three unused plate files, the four files of one unused wheel icon (zw_point) and 49 pictures of TV static (8.6 MB). The other wheel icon of the old list, zw_medkit, is the hospital on the Survey map now and stays. |
| S82 | A blank box over "Test Controller": the window's Find field stays on the button map page. **Built Dec 24 in 353 (B11).** |
| S84 | 37 chatty console lines from the controller's focus code. |

Low, parked or left as it is:

| Item | Why |
|---|---|
| 71c | The plate export tool shifts pixels on a second run. A tool, not the mod: mend it before the machine faces are exported again. |
| 219 | Access mode, placing an item from a container in one go: parked by the director on Nov 14. |
| 268 | Seven of the ten smaller controller gaps. Low. |
| 335 | hud1-3, the speed strip in split view: waits for the split view add-on. So do the four spots that work for the first player only (331). |
| 331 | On a server an admin who opens one player's things and then another's sees the first list on the second card for a moment. The hunt asks for no fix: the game's own window has the same limit. |
| 346 | Left by Build, old and small: on a small screen three columns push the Character window right and it stays there; a narrow World window against the screen's right edge has no room for a second list; at 1280x800 an object's card closes the one crate beside the list and it does not come back. |
| S56 | Remove make-up on a server is done on the player's side only: left by Build in 347 with its reason (ZeD makes the game's own calls, and the game's window has the same gap). |
| S59 | Lifestyle's robot is not handled. It can wait: it cannot be built in normal play yet. |

### QA's move: looks and presses that older items still owe

But for the last table of this part, none of these needs a new build: each can be seen on the live pair while Build
works. They are sorted by the sitting they fit. The words are short; the item itself has the whole of it.

In a save, with the mouse and the keys:

| Item | The look |
|---|---|
| 7, 71e, 73c | Rest a real mouse on ZeD's own right-click menu, on a window's box and on its close box: each hint comes up once and stays. |
| 71a | The oven's own card opened while its Craft tab is up: the card draws on top of the tab, not behind it. |
| 72a | The game's own screens by their keys with one switch on: the inventory key with only the windows switch, and the dashboard, the quick wheels and the character page each with its own. |
| 72b | The Lite belt with no slots, one, four and the most; a drag onto a slot with the real mouse; a walk along it with the controller. |
| 73h | The Maps header keeps the ink in use in view on a half card with a pen in use. |
| 109 | The guide's TV schedule page held against a TV on a new save; the guide in its Full look at 1366x768. |
| 113 | From the hands-on list for findings 3 to 18 (`ZeDUI/qa/B9_CHECK_20261108.md`, part 2), of which only the role after a timed ban was ever run: make-up refused once the item is dropped, the odometer in kilometers, the unfolded map over ZeD's windows and the Identity portrait beside an item card. A second controller plugged in needs two real controllers and stays untried unless Hermit's sitting takes it (S13). Restock's weight limit is the Loadouts add-on's now. |
| 136 | Shift+Enter in the scratchpad with posted keys: since Dec 23 `key_post.ps1` can hold one key down while another is pressed (87902a0be). If the game still reads a plain Enter, it goes to Hermit's own keyboard. |
| 158 | A Chinese line the game itself speaks, in the bubble, with the game set to Chinese. |
| 164 | Read a flyer, close it, write in a notebook: no gray box over the paper, at normal size and at 1.75. |
| 166 | The fanned chips while dragging: one item, two kinds, a mixed pick and a whole stack, in both windows, in list and grid, at 4K and at 1280x800. |
| 175g | With the real mouse and the moodles at the right, the left and the bottom: a moodle's note shows with no window over it and does not show once a window is dragged over it; in debug mode, the Furniture chip above the game's position line. |
| 200 | The Disassemble row with a counter, a sink and a coffee table in reach: a picture for the director's eye. |
| 224 | An oven switched on with no power or gas: the food reads Raw and nothing says Cooking. |
| 292 | The corner grip of a window docked the other way around. A slow PC was never tried: none is at hand. |
| 295c, 295d | Escape with a right-click menu open, with the real key; the bar's bag button clicked several times with the real mouse right after a fresh load. |
| 312 | Three that QA could not reach: crafting beside a table, the breed pictures' colors and a real foraging find. |
| 313 | The new right-click icons outside multiplayer: a bed's row on the stable build (seen on 1.2 on Dec 11), Force with the crowbar and the rest of the 75 rows. |
| S10 | On 1.2 only: the sharpness strip on a blade's row, with the window wide enough for the Status column, at 4K and at 1280x800. |
| S35 | Four looks by eye from the hunt: the fishing line on the tension meter; the Place Item keys and the frame figures with the left column away (single player, without debug mode: with it the column never goes); the Button map's labels after a text size change with it open; the oven's window with many things in it at 1280x800. |
| S37 | On 1.2 only: the Mark chip on an item's card in Thai. |
| S87 | Animals, on a farm field with a trailer: the trailer's lid, putting an animal in, giving water and feed, walking up and then opening past the leash. Pressed by QA on 1.1.9 on the evening of Dec 23, 11 of 11 (`ow_animals.lua`, e6b1ae60f); the commit names no run on 1.2.5. |
| S91 | From 306: a mouse button bound in Controls acting in play. |

In a save, with the stand-in controller:

| Item | The press |
|---|---|
| 195 | On a card with actions at its foot (a worn shirt, or a damaged weapon with the thing to mend it carried; the bat of Nov 16 had none): Up from the top button goes to the foot's actions and Up again comes back. |
| 201 | The World window's height on every frame while Y opens the pair many times: no stretch for a frame. |
| 228b | First, with nothing up, the stand-in's right stick rolls the windows up, which shows that it can aim. Then with the on-screen keyboard, a question or the oven pop-out up: it stays and keeps the controller. If the stand-in cannot aim, this goes to the sitting with a real controller (S13). |
| 228f | Closing the siren and the car radio gives the controller back to what opened it. |
| 228h | With both windows open, pick up a radio: the D-pad reaches the Radio tab. |
| 228o | A furniture move started from a menu while a ZeD window holds the controller: A does the move. |
| 228q, 228r | A bottle and an item that drains: two taps of A neither drink nor use, a held A does. |
| 251 | The full watch by controller: the alarm time, the crown and the speed keys. |
| 264 | Closing the seat picker and the seat pop-out gives the controller back. |
| 297 | The controller's presses on a watch card's keys were stood in for, never pressed. |

At the main menu:

| Item | The look |
|---|---|
| 37, 41, 72c | The Mods page with about 1,500 mods sorted into folders and the Load order page with about 1,500 mods on, the frame rate measured on each; a real drag across a separator and the real keys on the grouped list (Shift+F10, the menu key, Page Up and Down, Space, F2, Delete). This PC holds enough mods now. |
| 73j | A on the Workshop form, through the controller's own path (Steam on). |
| 113 | From its hands-on list: Rename in CletusWorks' Documents selects the old name and a fast double-click on a desk icon counts. After a death in a save the desk shows About only. |
| 258 | Scrolled into view by controller: the World, Spawn, letter and preview panes; with Steam on, the Workshop upload pane too. |
| 259 | The load order's info pane scrolled to its last buttons, by the wheel and by the controller. |
| 260 | The Workshop page's Your mods list with more folders than fit, scrolled to its last folder with the mouse and with the controller (Steam on). |
| 261 | B at "Keep these display settings?" answers No. |
| S91 | From 315: the controller's place after the reload, at the server settings with a second mod picked. |
| 334, S33 | Public servers losing "Modded" as a controller passes them: Join, Public, D-pad down ten times at a normal pace (Steam on, with the internet). |

On a server with two players:

| Item | The look |
|---|---|
| 64a | This Is Your Life on the test server. |
| 130 | The role of a moderator who is online is changed: his Player card's badge and its Ban button follow at once. |
| 113 | From its hands-on list: a mail reply quoting the letter, the first-join letter and the server options window. |
| 136 | Phase 4, the Commands page: a plain player sees only what his role allows; the question before a command that cannot be undone; /say goes out as chat. |
| 228j, 266 | With a controller, Up to the chat window's box, A opens its menu and Name color opens its small palette (punch 352). Chat for players 2 to 4 waits for split view. |
| 267 | The rules screen on joining: Enter or Space presses the pick, Escape or Left is Leave. |
| 258 | With the stand-in controller, scrolled into view: the Server tab's Players list, long letters and ticket messages, the staff's Statistics card. |
| 264 | By controller: the Log card's view after Next or Prev; a card opened in the other window takes the controller along. |
| 312 | The medical check on a second player: point at a part and each wound is listed once. |
| 313 | The new right-click icons on a server: the admin's Tools row and its submenu, Trade with and Check Stats on another player (S11's multiplayer rows are this look). |
| 328 | The mouse on the map's Sharing card; a half-written ticket or letter kept when its card is left; Rules and news and roles asking before they are left. |
| S4, S7 | Safehouse & Faction Manager: its maker corrected the copy on the Workshop on Dec 21. Fetch it, see that it loads on 42.23 and see the Safehouse cards and the VIP limit (full, and set by the server) with the real copy. |
| S11 | On 1.2 only, from the run of Dec 11: car names on a server, Vehicle Claims' padlock and time left on the dash and Ping Items' chat lines. |
| S33 | Three looks from the hunt: the Survey map on a server with one town; dying with a trade open; a paper map drawn on and erased, then leave and join again: the map is as it was left; once more with the eraser let go over the chat window. |
| S37 | On 1.2 only, with Safehouse & Faction Manager: the three buttons of a member's opened row in French, Hungarian and Russian. |

With another mod on:

| Item | The look |
|---|---|
| 172 | Skill Recovery Journal: the Transcribe key on the Skills tab, gray with the mod's reason when it cannot run, by controller too. |
| 177 | Summer Car: the wheel slices, the controller handed back, the animal-tow overlay and the push hotkey. The mod is on this PC, in the game's own Workshop folder; the check outside the game finds it only with ZEDSIM_MSC_DIR pointed there. |
| 320, 321, 322 | QA's own look at what Build saw: a mod's animal with its own picture (Companion Dogs), a mod's long line on the Health tab and another mod's broken map check, the last two on the stable build. |
| 332, 334, S36 | You Are Here's colored buildings; Last Ones Standing to the end with people made by hand; Project A-Life's marks (the last two on 1.2 only). |
| 328 | This Is Your Life: the diary asks before a half-written page is lost. |
| S4, S5 | Zone Crafting with the output set to Floor and without Craft Output Destination; the card's lists opened and closed with A and B. And the craft that once ran its full time and made nothing (Dec 14, with Craft Output Destination, right after QA moved the character by script): it did not come back in three more crafts that day. One more try after a move by script, or let it go. |
| S6 | On 1.2 only, both mended in 1.2.1: Better Context Menu Icons' "Set Unwanted" row on the Light theme; with a mod that changes the menu's background on, the note under the "Menu mod" swatch in Settings, Desktop. |
| S11 | From the run of Dec 11: Aviation Core (needs a helicopter mod), TV & Radio ReInvented (needs the mod in Steam's own Workshop folder) and Survival HUD (needs Mod Manager and Moodles in Lua); the controls a mod adds to character creation, with a mod that adds some. Or a line saying which of them the whole collection runs covered. Project Viewpoint stays out: it needs a Java loader, and his word of Nov 5 leaves Java mods untested. |
| S26 | Right-click menus with a big collection on: a car, a door, an item and a zombie, in both looks and by controller. |
| S27 | Lifestyle's ball at the main menu: one throw with the real mouse. |
| S60 | Lifestyle's own windows with ZeD-GUI and without: pictures for the director. |
| S72 | Authentic Z Backpacks+ and Bandits on the 1.2 line. |
| S86 | Rows of the feature ledger (`ZeDUI/tools/qa/FEATURE_MAP.md`) on the stable line never seen: a mod's own clothing window, mods' additions to Mechanics, No Welcome Window, five parts of the add-on hooks, the error box at the main menu and beside the frame graph, This Is Your Life's Riverside survey, KillCount's pop-up on a server and One Eyed Trait. |
| S91 | From 306: a mod's own key bound and acting in play. From 319: with Mod Manager on, a folder's box on the Mods screen turning its mods off. |

Timed, without debug mode, each as two runs of one sitting:

| Item | What to time |
|---|---|
| 120 | Equipment, Thermal, Identity and Skills against Loot on the two live builds. |
| 311, 334, S34 | The Craft tab with thousands of recipes on, and leaving a bench; the worst frame through a room of stations and with about 100 animals; how long Recipes says "No recipes to list."; the Info tab fix in milliseconds. |
| S24 | The one frame of 391 ms seen while driving on Dec 23: the same road twice more. |
| S32 | The speed pairs still missing: stable against Unstable, everything at 1280x800 and everything with collection 6. Build ran Unstable against the game alone at 4K on Dec 23. No page has a number for how much faster 1.2 is, and none gets one until then. |

QA's own tools and papers, and what waits for the next send:

| Item | What |
|---|---|
| S42 | Done on main on Dec 23 (e6b1ae60f): the ledger names `fx_lists.lua` and `fx_craft.lua` as the check for the World window's list and the Craft tab's bars. Still owed on the 1.2 line, which does not hold the scripts yet (S46). |
| S48 | The release test's two HUD fade lines fail without debug mode: empty the bags and set the stats first. |
| S61 | Done on main on Dec 23 (e6b1ae60f): the Lifestyle sim holds QA's further checks and tries the mod's real note too when it is given the mod's folder. The 1.2 line gets it with S46. |
| S100 | Three results with no report file: In Memoriam's desk app (14 of 14), the Workshop window of hotfix 1.0.25.1 (9 of 9 at 4K, never at 1280x800) and 1.1's checks at 1280x800 (Nearby loot, the key, ZeD alone and the five mods: never run). Run each once and keep the report, or strike the mark. |
| S89 | One start of the live build with the RDO mod off and `ModOptions.ini` not put back afterward, so the build takes line 67 of that file apart (that mod's ten settings and ZeD's own Restock and Loadouts run together there). QA's runs put the file back, so no start has mended it yet. |
| S92 | The warming-up clip Hermit asked for on Dec 11 (cold outside, into the cabin, the fire, warming up) was not shot again. QA shows him the place and the plan first. |
| 44, 72d | With 346's test on the next pair: by controller, marks in a side column and in the main list stay apart, and a tap of A on a column row clears every list's marks. |
| S39, S43, S54, S37 | Built in 347 (S39 is the last piece of 334), to see after the next send: the conflict card's words for an old copy a pick still holds, in a long language too; a balloon held open near the screen's edge; the small print on the black radio, the red radio and the CD player; the generator's Reach row in Russian and Ukrainian (1.2 only). |

Parked by the director: 169's shearing (never seen working; on Nov 13 he skipped it, and that round's pass of the
animals ended there, parked unless he asks). The animal looks of S87 and of S34 (about 100 animals, in the timed table)
are other things and are not parked.

### Before 1.2 goes to stable

None of these is done. They are named here so that the day 1.2 goes to stable is not the day they are found.

| Row | Whose | What is owed |
|---|---|---|
| S15 | QA | No whole collection has run on 1.2.4 or 1.2.5: all ten ran on the builds of Dec 14 to 17, before the hunt's fixes. Run at least the two slowest (8 and 10) whole. |
| S29 | QA | Nobody has carried a save and settings from stable into 1.2, which every player does that day: play on 1.1.9, quit, switch to 1.2.5 and load the same save. |
| S30 | QA | No long session and no overnight memory check on either line. The memory probe made for it sits on a side branch. |
| S44 | QA | The release test has no check for anything only 1.2 has: the same 16 scripts run on both lines. |
| S45 | QA | No High Contrast run and no Light theme run with the plain look since Dec 5 (1.0.20): none before any send of 1.1 or 1.2. The lists for both exist. |
| S46 | QA | QA's tools differ between the lines: a release test run from 1.2's own folder would use a kit of Dec 4. |
| S62 | QA | Of Build's 33 checks for 1.2 four have a paper that shows the check itself passed. Run the four that need a mod and have no paper: Better Server Settings (9), the four start maps (14), True Music loaded first and the four beside it (31) and Soundoptions, Hands, Better Crafting and Visible Vehicle Coupling (33). Parts of four more were seen later (5, 15, 25 and 32). The other four with no paper (16, 17, 19 and 30) are pressed by the release test with no other mod on: a line saying so. Say for the 17 that were only loaded which need more; check 8 is one of them (its two mods ran in the group "moodles" on Dec 11). |
| S64 | QA | Build's table cannot tell for 109 mods, and 2 of its 1,148 verdicts come from the game. See the 109 or mark them as not checked. No page calls any of them compatible until QA has seen it in the game. |
| S71 | QA | 69 or more ledger rows that only 1.2 has say "not yet in game" or "by hand". |
| S81 | Hermit, then QA | Checks that Build's 1.0 readiness paper recommended and left to him to pick from (its open call 7), and nobody ran: a first run as a brand new player, a save round trip, every window pictured in German, Russian, Simplified Chinese and Japanese, an ultrawide screen and 1440p. |
| S28 | QA | One read of other mods' own files for the two losses found in ZeD-GUI (the settings of mods that are off lost on a save, and a new game started without the player's mods), or a line on why not. |
| S63 | Build | 35 of the 1,148 mods still lose something with ZeD-GUI on. About 20 are whole interfaces, where a player picks one; the rest are small real losses. Mend each or say on a page what is lost. |
| S65 | Build | 412 mods of the ten collections carry Java code and were never checked. Read or run them, or say so on the page. |
| S66 | the Overseer | `changenote_1.2.txt` says "every mod on at once" and "Over 1,300 mods": not every mod could be on, and the table has 1,148. Its Speed line (faster than the game's own windows in the biggest collections) stays only if QA's pairs of S32 bear it out on the build that goes up. |
| S67 | the Overseer | The add-on guide's section for 1.2: its text was written on Dec 10 and waits (shared notes, `addon_guide_audit_20261210.md`, part B4). The copy of the guide on `bridges-12` is older than main's: bring it up to main's first. |
| S81 | the Overseer | The same readiness paper's note on how support questions get answered was never written. |
| S68 | the Overseer, then Hermit | The stable page has 19 bytes of room and the row of linked collections takes about 1,650, a fifth of the page. From a fresh copy of the live page: choices for him of what goes to make room, since only repeats may be cut from his words without asking. |
| S70 | the Overseer, then Hermit | A line for the Unstable page on raising the game's memory: collections 1, 4, 5, 8 and 10 need more than the game's default 3 GB (8 and 10 were seen to stop there; 1, 4 and 5 used 3.5 to 3.9 GB when given 8), and the weight is the collections' own: ZeD-GUI's share is about 0.08 GB. Collection 5 also does not start until Immersive Solar Arrays is off. |
| S14 | Hermit | The live pair was never tried with Steam on, over the internet or with more than two players. Does he want one such evening, and who plays? |

### Hermit's move

| Item | The question |
|---|---|
| 58a | Bring the 0.5 size step back, or is 0.75 the smallest for good? |
| 68, 87a | Two notes of Nov 5 on the hair and beard error were never sent: one to the maker of Hands-On Interactions and a bug report to The Indie Stone. The ticket list fault (87a) was to be added to the report and never was. Both were written for game 42.22. The mod is at 3.1.5 now and guards against the same error itself, and nobody has tried a haircut with it on 42.23. Best dropped. If he wants them sent, QA tries it on today's game first and the notes are written anew. |
| 83a, S96 | The guide book: its introduction is still Build's stand-in text, in 27 languages since 1.0. His own edit of the five chapters, the halftone in the ad, Survivor's Tips and new clips: still wanted? New clips need a clip encoder installed on the PC, which is his to allow. |
| 93 | Police radar on the police and sheriff dashes, his idea of Nov 6 for a future build. Nothing is built. It would need a sizing, his word on its range and its place and two players on a server. Close it, or keep it for after 1.2 with a sizing first? Best closed. |
| 103 | Should the house ad's coupon say "Publications LLC" too? |
| 121b, 228k, 252, S13 | A sitting with a real controller in his hands, from a short list of presses that QA writes and times first: run and sneak on one button, a knob on a radio or TV, the main menu's on-screen keyboard and the ten ledger rows that say by hand (Start in a running game is one of them). Will he do the presses, or do they stay marked untried? |
| 139 | The pointer that says what a click or a drop will do: parked by him on Nov 10 to research later. Nothing is built. Best closed. |
| 161 | Two containers side by side show name and weight only, as designed. A condition bar there would be a new feature. Best closed. |
| 170 | Since 42.23 the Files tab can only list a mod's files. Close the item, or look for another way? |
| 175d | Fuller use of the thin tabs: Design's ideas stand in its review of Nov 12 (section 4, one line a tab) and nothing was drawn or built from them after his rulings of that day. Best closed. |
| 210 | The audio pops that are left are the game's own. Close? |
| 271 | Multi-Slot's two looks of Nov 17, the Dark theme's tiles at 4K and the pack's half-empty grid. Best closed: by the Multi-Slot repo's record the half-empty pack was in a picture he had retaken twice that morning, the Dark tint was his own pick of Nov 16 and on Nov 18 he had the gallery retaken in the Dark theme. |
| 303 | Three pieces of the fitting he picked for the mod options page were left out by Build as more drawing code for less gain: tick boxes in two columns, buttons sharing a row and end labels on sliders. Build them, or close? |
| 312 | Two looks Build left on purpose: the furniture label beside the tile (ZeD's own) and the doll at its default height, which scrolls with its tab as his rule on scrolling has it. Leave them as they are? With a picture of each. |
| S69 | One line for each of the 25 biggest collections, counted on Dec 11 before 1.2 was built and read from descriptions and code, never posted. Count them again for 1.2 and post them (on the page, in a pinned discussion or as comments on the collections), or drop them? |
| S74 | The lists of Dec 10 for native speakers were never posted. They are in the shared notes, not in the repo. What they say of Simplified Chinese still holds a note on the joke lines he settled on Dec 11, which comes out first. Post them in the Translations thread, or drop them? |
| S76, S78, S79 | Three calls of the 1.0 readiness paper: the game's version mark, its frame rate overlay and, as one call, the war icon and the red server alert. Best left the game's. |
| S77 | "Show growing seasons" still opens the game's own window, the one entry of that menu that does. His rule of Oct 12 says to hook such a window and his word of Dec 8 says no new work: build a ZeD page for it, or leave it? |
| S83 | Design's ten new over-head icon ideas (Nov 17, none built, none on this list): best closed. Two small calls stay: are the pins' plain versions the game's own pins, as Design proposes? And the hint pin: a use for it, or drop it? |
| S90 | PZ Optimization's settings screen (the desk entry of 1.1) was never opened in the game. The mod is Java files that its own installer puts into the game's folder, which a session does not run (he asked on Dec 10 and was told so). Best struck, as his word of Nov 5 on Java mods has it, unless he runs the installer himself. |
| S92 | Two clips he asked for on Dec 11. The foraging clip that went up on Dec 12 shows no hand from the cloud: shoot it again, or leave it? The languages clip (Japanese, Brazilian Portuguese, Mexican Spanish) was for the line Leave no one out, and the quote lines came out of the video that evening: still wanted? |
| S93 | The area icon (on Dec 9 he said he would look when home): the dot in the middle, or the two hexagons alone? Design draws both first and he picks from the picture. |
| S94 | ZeD's own map drawing, his idea of Nov 28 for after 1.0. Nothing is built and Draw On The Map still works with ZeD-GUI. Best closed, or keep it for after 1.2? |
| S99 | Quick Loot's code has no copy on GitHub: may it go up as its own public repository, like Loadouts and Multi-Slot? Casualties is 17 commits ahead of the public copy it already has; its own session pushes those and tags what is live. |

### Design's, the Overseer's and nobody's

| Item | Whose | What |
|---|---|---|
| S55 | Design | The hand-built radio's display: the lower row of letters runs to the edge of the glass. |
| S95 | Design | The mockup of the add-on maker: after 1.2 is stable, not before. |
| S97 | Design | The design system page was last brought up to date on Nov 23. Putting an update up needs Hermit's go. |
| 63 | the Overseer | The Auto Sorter line in the Compatibility thread never said the bar can be dragged aside. Let go: the thread no longer lists mods one by one. |
| S88 | the Overseer | Ledger cells that say "not yet" though a report shows the thing seen. |
| S98 | the Overseer | Work in the main checkout that was never committed: Design's edits of Nov 24 with their art and 1,666 files git does not track, most of them QA's run reports and scripts. QA settled its two changed files on Dec 23 and put the nine run reports that papers name into the repo (a7c00d176). Ask Design; QA says which of the rest can go. A delete is Hermit's yes. |
| 185, 185a, 185b | nobody | Two of Sardines' three reports, the ones with no details: some clothing not recognized and speed with no place named. Best closed unless he writes again. |

### Closed, with nothing left to build

5, 19, 51, 61, 100, 105, 107 (built and switched off: it goes to the split view add-on), 114, 132, 134, 165, 173, 185c,
208, 217 (but for its log line, above), 226 and 243: overtaken, built and then replaced or taken out again (19, 114, 132
and 208), ruled not ZeD's or dropped on purpose. Each item says which: the heads of 5, 19, 61, 100, 105, 165, 208 and
217 say so too since that night. The read counted 139 and 161 here too: they are in Hermit's table.

## Status check, Nov 30 2026 (docs session)

Since that day the list is in use again: the newest punches are at its end, and the bold words at the head of each say
which build it went out in. What follows is from Nov 30.

This list was last edited Nov 17. Since Nov 18 the work has been tracked in `ZeDUI/tools/qa/FEATURE_MAP.md`, the audits
in `ZeDUI/qa/audits/` (the Nov 20 deep tests, the Nov 21 beast day, the KISS audits) and the release test
(`ZeDUI/qa/RELEASE_TEST.md`); no commit since Nov 17 names a punch list number. The table below marks only what a QA
report in the repo shows, with the report as the check. These runs came after the item headers were last written (the
headers, d4cd90bfc, Nov 16 3:11 pm; the reach items 249-268, a9443a4d7, Nov 16 11:16 am), so the headers below still read
"check in game". Every item not in the table stands as its header says.

| Item | Now | The check |
|---|---|---|
| 187, 188, 189, 196, 197, 199, 203, 204, 207, 208, 209, 216, 218, 220, 221, 222, 225, 227b, 229, 238, 239, 247 | confirmed by script at 4K (238 and 239 still want Hermit's hands on a pad) | `ZeDUI/qa/regression/2026-11-16_beta19_round2b_4k.md` (Nov 16, 11:02 pm, beta 19): every check for these items PASS |
| 228e, 228f, 228g, 228i, 228m, 228n, 228p | confirmed by script at 4K | the same report |
| 231 | confirmed by script at 4K | `ZeDUI/qa/regression/2026-11-16_beta19_214_4k.md`: 6 PASS (it failed 3 checks in the earlier round 2 run) |
| 214 | fixed (a8d2cc26e), one check still failing | `2026-11-16_beta19_214_4k.md`: 16 PASS, 1 FAIL (World window: Left from the window box goes back to the bag pin) |
| 195, 224 | still failing at 4K | `2026-11-16_beta19_round2b_4k.md`: 195, the bat's card has no footer verbs to reach; 224, an oven on with no power or gas says Raw, not Cooking |
| 217 | open (the lag on close): the log line the check looks for did not print | the same report |
| 249, 252, 253, 254, 255, 256, 257, 258, 264, 265 | confirmed by script at 4K | `ZeDUI/qa/regression/2026-11-16_beta17_reach_4k_rerun.md` (Nov 16, beta 17, 4/4 PASS). Not run there: 252's Notebooks quick note |
| 250 | partly confirmed: the wheel's Belt slice and "Not now" in the driver's seat | the same report; the pad on the belt and the Start round trip were not run (no controller bound) |
| 251 | not checked: the full watch on the pad was not run (no controller bound) | the same report |
| 278 | confirmed by script on 42.23 at 4K and 1280x800 (Dec 1, on d7d670cbe; on the Unstable item in 1.0.1 Unstable 3) | `ZeDUI/qa/regression/2026-12-01_278_memoriam_4k.md` (36 of 36 checks), `2026-12-01_278_memoriam_deck.md` (33 of 33), `2026-12-01_278_safe_4k.md` (safe mode, 5 of 5) |
| 263 | confirmed by script at 4K for the oven, Messages, the reader, the guide, the seat pop-out, the dash and the car radio; then found again in two new places | the same report; `ZeDUI/qa/audits/2026-11-20_bug_hunt.md` (Nov 20) |

## Open

1. **Right-click broken in t12.** fixed (t13, staged Oct 30) - QA to confirm on the uploaded build.
   How it got through: no script ever right-clicked an inventory row; 19 build the menu by calling
   the game's menu code directly, so the path from the mouse to the row was never used.
2. **The radio drawer is full width; it was designed half width.** fixed (build, Oct 30, 8abb840): a
   walkie tab is the half card at every scale from 0.75 to 2.0 (full only at about 0.64); QA to confirm.
   Write every panel's designed width (half or full) where the tests can measure it in game.
   Cause (build, Oct 30): a walkie's 220 px panel, at a whole zoom plus the scrollbar, is wider
   than the half card at every scale (about 265 units at 1.75 against 220). Since the two-widths
   rule (Oct 29) a drawer is exactly half or full, so it rounds up to the full card; before, it
   opened at the walkie's own width, a third width. Choice: the walkie goes to Design with item 3,
   drawn to fill the half card at every scale (panels 154 / 180 / 206 / 257 px); it stays full
   width until then. Ordinary radios, the CD player and TVs (chosen Oct 30): their own faces from
   Design, radios and the CD player in the half card, TVs in the full card, house radios and TVs on
   the same faces. Request: `docs/handoffs/REQUEST_design_radio_tv_faces_20261030.md`. Washers and dryers
   next; then the pocket watch, alarm clock, timer, remote and pager (ideas, not yet asked for).
   **QA, Oct 30 (in game, 4K, 3ed5369, the director's yes):** passed. A ValuTech walkie in the hand: the
   Radio tab is the half card at 0.75, 1.0, 1.25, 1.5, 1.75 and 2.0 (its 154 / 206 / 257 / 154 / 180 / 206
   face), VOL powers it at each. Equipping it leaves the window on Loot; the Radio tab appears (3ed5369's
   rule). The two-way test (all walkies, ham sets, full view, the controller) passed at 1.75. Ordinary
   radios and the CD player (zedqa_rtv, 90 checks): own face, the half card, power, volume, tuning,
   presets, battery, headphones and the disc list by mouse, POWER the controller's first stop, the simple
   card with faces off; placed sets picked by their tiles, TVs in the full card. Not covered yet: the TVs'
   power, channels, the antique's dial and knob and the screen states (the test set them down outdoors,
   no grid, so it skipped them); a house radio and TV found in the world; the lists with the controller.
3. **Plates at every scale (design first).** fixed (build, Oct 30, 8abb840; Design's
   HANDOFF_plates_fill_20261030.md); QA to confirm, the `@` textures loading first. At 4K on 1.75 the 336
   pixel plates sit small in their cards. Rule: scale scales everything. Choice: each plate re-laid
   at four widths that fill the full card, 336 (0.75, 1.5), 392 (1.75), 450 (1.0, 2.0 and up), 562
   (1.25); the game draws the widest that fits (85-100% between the listed scales); 0.5 dropped;
   the 200 pixel narrow faces stay for Auto on 720 or 800 high screens with the smallest font.
   Request: `docs/handoffs/REQUEST_design_plates_fill_20261030.md`. The test checks the right width loads
   and fills its card, crisp, at every scale.
   **QA, Oct 30 (in game, 4K, 3ed5369, the director's yes; zedqa_plates_fill.lua):** passed but for one
   check. All 142 `<pid>@<W>` textures load. At 0.75, 1.0, 1.25, 1.5, 1.75 and 2.0 the range, both
   microwaves, the generator and the grill draw the face that fills the card (336 at 0.75 and 1.5, 450 at
   1.0 and 2.0, 562 at 1.25, 392 at 1.75) and every press acts: the oven's BAKE 175 START, TIMER 0:30,
   CANCEL; both microwaves' TIMECOOK 1:00 START and STOP; the generator's switch on and off; the grill's
   tank and burner. At 0.64 the narrow faces are drawn and the same presses act. The ham set draws the
   width that fills the drawer at 0.75, 1.0, 1.25, 1.75 and 2.0 and its narrow face at 0.64; at 1.5 the
   World window's Radio tab did not open within the test's wait, so 1.5 is not confirmed for the ham (a
   test timing question, re-run). Not covered: an object card with and without its scrollbar; ham tuning
   and memories at scales other than 1.75. Shots: Screenshots/zqa_pfill_scale<NNN>_<what>.png.
4. **Disclosures:** every one opens and closes properly. open.
5. **Closed: the read of Dec 23 2026 found nothing left to build.** **Screenshots show everything open:** disclosures expanded (Foraging especially). Was: open.
6. **Buttons:** every button clicked, its result checked; a list of every button and its expected
   result. The item card's back key: fixed in t13 (now an X); the rest open.
7. **Hover flicker:** hints and tooltips settle and hold. The window box and close box: fixed in
   t13 (their help was stamped in an update that runs every 100 ms). The ZeD style menu: open,
   cause not yet checked.
8. **Controller only:** every button and tab reachable, focus never lost or stuck. open.
9. **Keyboard:** shortcuts, Escape closes things, typing in fields doesn't trigger game keys. open.
10. **Save and reload:** settings, window positions, themes survive a restart. open.
11. **Themes:** every screen in dark, light and high contrast, no unreadable text. open.
12. **Edge cases:** empty containers, hundreds of items, long names, broken items, full items. open.
13. **Resizing:** windows at their smallest and largest. open.
14. **Errors:** no new console errors after a run. open.
15. **Performance:** no stutter opening big containers. open.
16. **Other mods:** a short run with a few popular mods on. open.
17. **Faces or simple cards (director, Oct 30).** chosen. One switch in ZeD setup, faces by default,
    for the devices shown in cards: radios, TVs, walkie-talkies, ham sets, ovens, microwaves, fryer,
    grill, generators (not the car radio, siren, dashboard or watch). Simple cards exist only for the
    radio tab today; the machines' simple cards are new. Build to write the plain rules and the
    simple cards' layout for the director before building.
18. **Every added feature can be turned off; off by default for a vanilla run (director, Oct 30).**
    chosen. Three presets touch only the additions (never the look: theme, accent, text, scale,
    see-through, hidden actions):
    - **Vanilla** (a new player's start): every addition off.
    - **Vanilla Plus:** every addition on, Restock Casual, faces.
    - **Vanilla Access** (was Accessible; director, Oct 30: "everyone needs access controls"): every addition on, Restock Access, simple cards (item 17, when built).
    - The additions: ammo on the belt, read marks, next level on skill books, dim read items,
      dashboard lamps, moodle notices, Messages (keep notes, toast), put things back, sandbox options
      in game, Loadouts and outfits with Journal lists (new switch). Restock follows Loadouts.
    - Rules: picking a preset sets every addition; changing one by hand makes it Custom; Custom keeps
      the hand picks, so it can be gone back to; Loadouts off hides saved loadouts and outfits,
      never deletes them. Existing players keep their saved settings.
    - **fixed (build, Oct 30, 872b207)** - QA to confirm in game (with the director's yes). Check: the
      four preset words fit as radio buttons in ZeD setup's new Additions group; each preset moves the
      switches, a hand change flips to Custom; Custom brings the hand picks back after Apply and a
      restart (`Zomboid/Lua/ZeD_custom_additions.txt`); a fresh ModOptions.ini starts on Vanilla, all
      off; Loadouts off hides the Equip fold, pickers, Journal tab, item card's Lists mark and menu,
      the wheel's Loadouts ring, restock and its pin, and on brings them back unchanged; the game's
      Mods page stays consistent after Apply. The runner now sets Vanilla Plus for every run.
    - **QA, Oct 30 (in game, 4K, the director's yes):** passed. The four presets fit in one row
      (Vanilla | Plus | Accessible | Custom); Vanilla turns every addition off, Plus every one on with
      Restock Casual, Accessible with Restock Accessible; a hand change (read marks off) reads Custom;
      Vanilla then Custom brings the hand picks back; Apply stores Custom and writes the set to
      ZeD_custom_additions.txt; after a restart the main menu still reads Custom with the same values,
      and Custom comes back from the file with nothing held; a fresh ModOptions.ini starts on Vanilla,
      all off. Loadouts off: the Equip fold, the Loadouts ring and Save to loadout are gone, Restock
      doesn't start and a running one is stopped; on again, all three are back. The settings file and
      the screen agree after every Apply (the game's own Mods page itself was not opened).
      Two notes for the director, not failures: the preset buttons read "Plus" and "Accessible", not
      "Vanilla Plus" / "Vanilla Accessible"; with Loadouts off the Restock row still shows its choice
      (Casual) as if it applied. Screenshot: ZeDUI/qa/archive/Oct30_mouse_pass/qa18_additions_group.jpg.
19. **Closed: built, passed by QA Oct 30, then replaced or taken out again (the read of Dec 23 2026).** **The Restock row dims while Loadouts is off (director, Oct 30: "Yes, dim it").** Was: chosen.
    Found by QA in item 18's check: with Loadouts and outfits off, ZeD setup's Restock row still shows
    its choice (Casual) as if it applied, though Restock does nothing then. Choice: dim the row while
    Loadouts is off (live, as the Loadouts switch is ticked on the screen); its choice is kept and
    comes back when Loadouts is on. Build to write the plain rule (when it dims, whether it can still
    be changed while dim) before building. Still open: the preset buttons read "Plus" and
    "Accessible" rather than the full names (no choice yet).
    Rule (director, Oct 30: "a"): while the Loadouts switch's pick on the screen is Off (before
    Apply too), the Restock row is dimmed and inert: clicks and presses do nothing, the controller
    passes over it, and the help line reads "Turn on Loadouts and outfits to use Restock." Its pick
    is kept; Loadouts on brightens it with that pick. Presets follow the same rule.
    **fixed (build, Oct 30)** - QA to confirm: untick Loadouts, the row dims at once, clicks and
    the controller skip it, the help line shows; tick it, the row comes back with its pick.
    **QA, Oct 30 (main menu Options, ZeD setup, real mouse clicks at 4K, the director's yes):** passed.
    Unticking Loadouts dims the Restock row at once; a click on its Hardcore while dim leaves it on
    Casual; with the pointer on the row the help line reads "Turn on Loadouts and outfits to use
    Restock."; ticking Loadouts brings the row back bright, still Casual. The controller passing over
    it was checked in the code (the pad's row handlers return early for it), not with a pad in game.
    Notes for the director: the dimmed row still lights up under the pointer although it takes no
    click; Restock's third button reads "Access" at this window width (it read "Accessible" in item
    18's shot). Screenshot: ZeDUI/qa/archive/Oct30_mouse_pass/qa19_restock_dim.jpg.
    **QA recheck, Oct 30 at 3ed5369 (in game, items 18 and 19):** the presets, Custom, Apply and Loadouts off /
    on passed again (20 checks); the words now read Vanilla | Vanilla Plus | Vanilla Access and Restock
    Hardcore | Casual | Access. The dimmed row was not in this run's shots (it scrolled past); unchanged
    since item 19's check.
20. **A dimmed row takes no hover highlight (director, Oct 30: "Yes, no highlight").** chosen.
    Found by QA in item 19's check: with Loadouts off, the dimmed Restock row still lights up under
    the pointer although it takes no click. Choice: no hover highlight on a dimmed, inert row (the
    help line still says why when the pointer rests on it). Build to say whether the same goes for the
    other dimmed rows (settings that do nothing with ZeD active). Still open: Restock's "Access" cut
    short at some window widths; the preset buttons' short names (no choice yet).
    Build's note (Oct 30): "Access" is the director's rename (it replaced "Accessible", which was cut
    short), not a cut; the short names were read as kept (Vanilla | Plus | Access | Custom). Waiting:
    the director's pick on whether every dimmed row (the greyed game settings too) loses its highlight.
21. **One header strip and one footer band for every tab card (director, Oct 30).** chosen (every
    tab decided, below). Goal: the same strip sizes and layouts on every tab, actions in a consistent place.
    Draft rule (build): a header strip of one fixed height on every card (left: what the card is, its
    name, browse arrows or sub-tabs; right: tools for its content, search, filters, view switches);
    a footer band of the same height at the card's foot (left: view and mode choices; right: actions,
    the main one last). Decided: a tab with nothing to show or do there has no footer band ("nothing
    to show or do, nothing there"). Today (sheets in ZeDUI/qa/Oct30_tab_strips/, from the short-window
    walk): tops range from none to three rows (Craft: two drop-downs, search, sort strip; Maps: two
    toolbar rows; Furniture: title and five mode buttons); bands only on Craft and Build (recipe pane
    only), Animals, Vehicle and the inventory lists. Next: a clean capture of every tab for the
    review (QA: tall windows, English, the stocked character, the card cropped; about 20 minutes on
    the second screen, the director's yes first), then go through the tabs one by one, Maps first.
    Clean capture done (QA, ZeDUI/qa/Oct30_tab_strips_clean/, measurements.md): the standard header is
    65 px at 1.75, the window's help line 39 px, a card's band 64 px above it.
    - **Maps (director, Oct 30):** header strip: the fold arrow, the six stamps, Aa, the inks, full view
      at the far right; nothing else at the top. Footer band: Survey | Color | Paper on the left, the
      marks list on the right. The second toolbar row goes; the map runs from header to band.
    - **Craft and Build (director, Oct 30):** header strip, one row: Station, Category, Search (Build:
      Category, Search). Footer band, full width: Sort as a pop-up menu ("Sort: Craftable") and Show:
      Ready on the left; the amount (- 1 +) and Craft / Build, last, on the right, shown greyed until a
      recipe is picked so the band never changes shape. The search and sort rows go.
    - **Furniture (director, Oct 30):** the five modes (Pick up, Place, Rotate, Disassemble, Repair) become
      sub-tabs in the header strip, as Animals' Ranch | Butcher; the title line goes. No band (the
      actions are on each piece in the list).
    - **Forage (director, Oct 30):** header strip: the place name left, the category drop-down right.
      The day arc and its readings stay at the top of the body. Footer band: Crouch and Aim on the left
      (read-only status), Searching on the right as the main action (a button: Search / Stop searching).
    - **Radio (director, Oct 30):** header as it is (browse arrows, where, name); the brand strip at the
      bottom goes with the new faces (the brand is on the face). No band.
    - **Rule added (director, Oct 30):** a fold inside a card keeps its own controls; the card's band is
      for actions on the whole card.
    - **Equip (director, Oct 30):** header as it is (Equipped, List | Doll on the right). The Loadouts
      fold keeps its controls inside it. No band.
    - **Health (director, Oct 30):** the body keeps the figure, the injuries and the picked exercise's
      description. Footer band: the exercise as a pop-up menu and Time (- 10 +) on the left, Start on the
      right (pick, then act, as Craft); the seven exercise buttons go.
    - **Thermal (director, Oct 30):** the seven view radio buttons become a pop-up menu in the footer
      band, left ("View: Skin temperature"); the Core / Air / Wind readings move up beside the figure.
    - **Identity (director, Oct 30):** Cut moves into the Hair and beard fold beside Hair | Beard (the
      fold keeps its own controls). No band.
    - **Journal (director, Oct 30):** the five pages become a pop-up menu on the header's left ("Page:
      Journal"), Search on the right: one row, as Craft. Each page's own controls go to the band:
      Journal: Save on the right (the write box stays in the body); Papers: Show (All, News, Flyers,
      On map) as a pop-up on the left; Recipes: Category, Sort and Show on the left, as Craft;
      Loadouts: its buttons on the right.
    - **Skills (director, Oct 30):** no header or band change; its bars follow item 22.
    - **Inventory and Ground (director, Oct 30):** done as they are (container name and List | Grid in the
      header, the container buttons in the band). Animals and Vehicle already follow the rule.
    - **All tabs decided (Oct 30): chosen, ready to build** after the face jobs (they share files).
    - **fixed (build, Oct 30, 656d9f5, merged 5bf1e90)** - QA to confirm, mouse and pad, 4K and 1280x800:
      every pop-up opens (in a band, upward), picks and returns focus to its box; Craft/Build band with
      and without a recipe, alternatives mode, focus stays on Craft after crafting; Maps header row,
      the delete question in the band, down from the map reaches the band; Forage Search toggles, Crouch
      and Aim follow the character, the pad enters on Search; Health Start, greyed with a reason when
      blocked; Identity Cut right after Hair | Beard; Journal pages, Loadouts off while on that page,
      the Delete question; Furniture's five sub-tabs; no dead stops, nothing wider than the card, the
      help line under every band. A new shared control: the pop-up menu (Molecules drawPopupMenu).
      Build's calls, for the director: Craft's Show is a pop-up (Ready / Known / All) rather than the
      old checkbox; the Loadouts band reads "Save loadout" / "Save outfit"; the max beside Craft's
      amount is gone; an exercise you can't do stays in the list and Start greys with the reason;
      Maps' band holds both the Key and the players-and-notes list on the right. Open: the walkie and
      ham faces keep their printed foot (brand, "2-WAY PORTABLE"), part of the face art.
    - **built (Oct 30), not yet seen in game.** Maps, Craft and Build, Furniture, Forage, Health, Thermal,
      Identity and Journal as decided; Radio's drawn chassis lost its brand strip. Not exactly as decided:
      Craft's Show is a pop-up (Ready / Known / All) rather than the old cycling box; the Loadouts band
      uses short words ("Save loadout", "Save outfit": the long ones do not fit the full card); the
      number beside Craft's amount is gone; an exercise you cannot do stays in the list, Start greyed
      with the reason. Open question: the walkies' and ham sets' faces still have their 22u foot with
      the brand and "2-WAY PORTABLE".
    - **QA, Oct 30 (in game at 4c8d951, 4K at 1.75 and 1280x800, the controller simulated; the director's
      yes; zedqa_bands_probe.lua):** passed: every tab's card is the half or the full card at both sizes;
      Craft's and Build's Sort and Show pop-ups (with and without a recipe) open on A, a row picks, the
      list shuts and the focus is back on the box; the Journal's page pop-up the same on its first pages;
      Furniture's five sub-tabs are stops; Identity's Cut comes right after Hair | Beard; the tab and
      controller suites pass. Found (not yet chosen):
      a. Health's exercise list and Thermal's View list (4K): Down from the open list's first row leaves the
         list for the body figure (bodypart:Head / thermalpart:Head), and the list stays open. At 1280x800
         they were right.
      b. The Journal's page list on the Loadouts page (both sizes): the focus starts on the last row; Down
         leaves the open list for the tab strip (tab:journal), and the list stays open.
      c. Health at 1280x800 with Large text: Down from the figure stops on Right Foot; the band (Exercise,
         time, Start) is not reached by Down (at 4K it is: the foot, then the Exercise box).
      d. Identity: Cut's controller stop is not where its button draws (zedqa_hairbeard, both sizes).
      e. The exercise list shuts itself when the tab has not drawn for 300 ms (a hitch, or a screenshot):
         zedqa_exinfo's pop-up checks fail at 4K for that reason and pass at 1280x800.
      f. At 1280x800 the game's own Character Info panel ("Discovered Recipes and Media", "Zombies Killed")
         shows under the ZeD windows in every shot of the run; cause not checked (a script may open it).
      Not covered: the pop-ups with the mouse; the Maps delete question; Forage's Search toggle and Crouch /
      Aim following the character; Start greyed with a reason; the Journal's Delete question and Loadouts
      turned off while on its page; the focus after a craft; alternatives mode; the help line's words under
      each band.
      **Chosen (director, Oct 30: "Fix first"): a to f fixed before t14 goes up.** Build to write the plain
      rules first (an open list keeps the controller inside it until a pick or B; Down from the figure
      reaches the band at every size; Cut's stop on its button; an open list shuts only on a pick, B, a
      click elsewhere or leaving the tab; f: find what opens the game's Character Info panel). Then QA
      checks a to f and the parts not covered, and t14 is staged.
      **fixed (build, Oct 30), a to f, QA to confirm.** The rules built: an open pop-up list holds the
      controller (Up / Down stop at its ends, Left / Right do nothing; A picks, B shuts it; either way
      back on its box), on every pop-up list (Craft and Build's Sort and Show, the Journal's Page list
      and its pages' lists, Health's exercises, Thermal's views, the map's Survey / Color / Paper); a
      list opens on the row chosen now; a list shuts only on a pick, B, a click outside it or leaving
      its tab (the drawer folding or an item card over it counts as leaving), never because a draw
      came late. a, e: the late-draw rule was what shut Health's and Thermal's lists; it is gone. c:
      the body's stops now follow its scroll (Health, Thermal, and Forage's fold too), a stop hidden
      under the band is no stop, and the lowest one shown scrolls the body on, so Down always ends in
      the band. d: Cut's stop is its button, where it is laid out, scrolled or not. f: the game set
      its window showing from the saved layout after ZeD had cleared the start-up flag; now it is
      hidden after that, kept hidden over a game's first seconds, and its saved layout says hidden
      while ZeD is on (layout.ini itself not touched). Scripts updated: zedqa_bands_probe,
      zedqa_exinfo, zedqa_health_padprobe, zedqa_hairbeard, zedqa_charinfo.
      **QA re-check, Oct 30 at ae4b30d (4K, the director's yes): stopped, a blocker. g. Opening the Thermal
      tab throws an error every frame and ZeD's safe mode steps aside ("ZeD-GUI stepped aside (tab
      thermal)"; the game's own interface comes back). Cause: ae4b30d keeps the Thermal body's scroll area
      in win._thermalView (ThermalTab.lua 271), the name that already holds the chosen view (1 to 7), so
      the figure then looks up a view by a table (ThermalTab.lua 549, "attempted index: id of non-table").
      Options: the scroll area under a name of its own (the view keeps its number). Not run after it: the
      1280x800 pass, hairbeard, charinfo, the uncovered parts (zedqa_uncovered21.lua); t14 not staged.**
      **g chosen (director, Oct 30: "Yes, fix it"): the scroll area under a name of its own.** Then QA's
      re-check (asking for the screen), and t14 staged if it passes.
      **QA re-check at fcf5854 (Oct 30, 4K and 1280x800): passed.** a to g hold: the pop-ups hold the
      controller and give the focus back (Health, Thermal, Journal on every page, Craft, Build); Down from the
      Health figure reaches the band at 1280x800 with Large text; Cut's stop on its button; the exercise list
      stays open; the game's Character Info window stays hidden at 1280x800; Thermal draws. And what the
      first check left out: the mouse on the pop-ups (Health, Thermal, Journal, Craft) opens, picks, shuts;
      the Maps delete question is in the band with Cancel and Delete; Forage's Search turns search mode on
      and off; Start sitting down is greyed with "Stand up before exercising."; the Journal's Delete asks in
      the band and Cancel puts it away; the focus stays on the craft key after a craft.
      **The full pass before t14 (fcf5854, 4K; 2026-10-30_t14_fullscreen4k.md): t14 not staged.** Two new
      failures since t13:
      h. Radios and TVs by controller (zedqa_rtv, 19 of 214 fail; all passed at c5090f6): the faces'
         battery, headphone and disc / tape keys are no longer controller stops (the CD player, the black
         TV), and on the antique TV A on the knob and Up on the knob or the dial do nothing. Likely from
         ae4b30d's controller changes; cause not yet checked.
      i. A bag inside a bag (zedqa_wt_bracket): "the pack's column did not open beside the bag" (passed at
         t13). Cause not checked.
      The rest as at t13 (world_pad_take, px_icons, dash_green: the known flakes; restock's lines are the
      game's own "Vehicles.Init.Radio" messages).
      **h and i chosen (director, Oct 30: "Yes, fix both"):** the radio and TV faces' controls are controller
      stops again (A opens their lists, the antique's knob and dial answer), and a bag's pack opens its column
      beside the bag. Then QA re-runs zedqa_rtv and zedqa_wt_bracket and the full pass, and stages t14.
      **QA, Oct 30 at c10d755:** both were the tests (build's notes above); the full pass
      (2026-10-30_t14b_fullscreen4k.md): zedqa_rtv 192 passed, 0 failed (its FAIL mark is the game's own
      NullPointers when a set is placed); zedqa_wt_bracket "char columns 2", held. Two warnings new since t13
      (plates_336's generator start, dash_keys_edge's Cossette key) passed on a re-run alone
      (2026-10-30_2240_fullscreen4k.md). **t14 staged from 75a2e64** (4,277 files, 42.83 MB; 24 untracked
      wheel icons another session made at 23:01, used by nothing yet, taken out of the staged copy);
      description 7,929 + 58; change note in ZeD_workshop.txt; zedqa.lock busy until the upload.
      **h fixed (build, Oct 30): cause in the test, not the game.** zedqa_rtv handed its pad steps the window as
      it stood when the script loaded (zedqa_rtv.lua 318-321, 713-716). In the full pass zedqa_sandbox_ig shuts
      both windows before it and the script opens them in its own steps, so the window was nothing: the step that
      enters the tab threw ("_focusEntryZone of non-table", step 51/131/276), the pad never reached the face, and
      the slot / phones / battery and antique knob checks failed after it. The short runs that passed had the
      windows open already. The pad steps now ask for the window when they run. Nothing in the game changed:
      the stops were there (the same run's "every control is a stop (9)" passed).
      **i fixed (build, Oct 30): cause in the test, not the game.** The Character window reads its bags again
      every 30 of its own frames (ZeD_CharacterWindow.lua 3226, drawn at the UI's rate, uiRenderFPS=60), and the
      test asked for the pack's column a fixed 30 game ticks (up to 120 a second) after putting the pack on: about
      half the wait, so it passed or failed by luck (the run's own capture a moment later shows the pack in the
      strip). zedqa_wt_bracket now waits until the window lists the pack (up to 3 seconds). QA to confirm both.
      **g fixed (build, Oct 30):** the scroll area is win._thermalBodyRect; win._thermalView is the view
      number again. Every field ae4b30d sets was checked against its earlier use: the others
      (_focusIdx, _focusPendingEntry, _navLast) keep their meaning; _thermalPinned is new. QA to confirm.
      Test-side: zedqa_two_widths sees both windows 4 px off after closing a card at 1280x800 (the
      known order flake); zedqa_laundry's dryer dial check failed once at 1280x800; the band probe opened the
      Maps pop-out (not a list) and left it open. Shots: Screenshots/zqa_band_*.png (the 1280x800 run's).
22. **Segmented bars everywhere (director, Oct 30: "keeping it 93; the segments help info at a
    glance").** chosen. Every fill bar (the shared fill bar: list condition, Health, Protection, animal
    food and water, fuel, item cards, Skills ...) becomes a row of 10 separate segments, lit or dark,
    never part-lit. Skills: one segment per level. Rounding is strict: a segment lights only when its
    whole tenth is reached (4% shows none). Pointing at a bar puts the exact value in the help line
    ("Condition 64%", "Fitness 5, 40% to level 6"). Not changed: Thermal's temperature scale with its
    needle, the dash gauges, and progress bands (the action bar, crafting, uploads) stay smooth.
    **QA, Oct 30 (in game, 4K, 1355c3f, the director's yes):** the lit counts pass (64% lights 6, 4% 0,
    100% 10, 0 0, 70% 7, 30% 3, 99.9% 9), ten distinct cells at the narrowest bar (42 px), a skill at 5
    lights 5, the Skills help words ("Fitness 5, 40% to level 6"). The help line under the pointer was
    skipped (the controller's cues were showing). Shots: Skills, the Equip list and doll, Health,
    Thermal (zqa_bars_*.png). Speed: no stutter. Every tab costs what it did at t13 (8.3 to 11.5 ms a
    tick; Thermal 11.5 against 9.7, Equip 10.5 against 12.4); 400 tools on the ground 10.6 ms still and
    10.9 ms scrolling against 8.5 ms empty. The tools stacked into 10 rows of 40, so a list of hundreds
    of separate rows is still to try. The animal pen's bars were not shown (the pen did not register in
    time).
23. **A TV's channel buttons stop at the ends: CH down on channel 1 and CH up on 12 throw an error.**
    chosen (director, Oct 30: "Yes, first options"): (a), wrap round. Found by QA, Oct 30 (zedqa_rtv at 1355c3f): on the black and the widescreen TV, CH down from the
    first channel and CH up from the twelfth do nothing, and the game logs an error in the mod
    (RtvFace.lua, the channel step: "attempted index: freq of non-table"). Cause: the step works out the
    next channel with a remainder, and the game's Lua gives a negative remainder for a negative number
    (other Lua gives a positive one), so "one below the first" comes out as channel 0, which does not
    exist. Options: (a) wrap round, as the test and the design expect (CH down on 1 goes to 12, CH up on
    12 goes to 1); (b) stop at the ends without an error, as the antique's dial does.
    **fixed (build, Oct 30):** the step adds the stop count before the remainder, so it wraps both ways.
    **confirmed (QA, Oct 30, c5090f6, in game):** on the black and the widescreen TV, CH down on 1 goes to
    12 and CH up on 12 goes to 1, no error (zedqa_rtv: 212 passed, 0 failed).
24. **The laundry card opens at half width with the small face.** chosen (director, Oct 30: "Yes, first options"): the card opens full width
    (the face that fills it follows) and the water amount goes after its label. Found by QA, Oct 30
    (zedqa_laundry at 1355c3f): the gears button opens the card, but at the half card (about 430 px at
    4K, 1.75) with the washer's, dryer's and washer-dryer's narrow faces, not the full card with the
    392 face; the header's name is cut to "Whi..."; under the face the water amount ("10000.0 of 10000
    L") is written over its own "Water" label. With no power the meter is dark and the drum still shows
    its water, as asked. The test's power-switch checks fail on all three machines though each is
    seen running afterwards: not yet clear whether that is the test or the switch. Shots:
    zqa_ldy_*_1_open.png. Options: the card opened full width, as the handoff says (the face that fills
    it follows); the value placed after its label.
    **fixed (build, Oct 30). Cause of the "half card": the test.** The card opens at the full card; the
    test measured it, and took the _1_open shots, while the drawer was still sliding open (each frame
    picks the face that fits the room it has then; the later _2_running shots show the full card and
    the 392 face). The test now waits for the drawer to finish. The overlap was real: a card's
    label-and-value pair right-aligned the value with no regard for its label, and a piped machine's
    "10000.0 of 10000 L" ran over "Water". Now a value is cut short before its label (every object
    card), and the laundry card puts Water and Inside on a row each. The power switch is fine: the test
    read the card's buttons from the frame before (just after a power change it saw the old state),
    and it expected DRY to act while already in dryer mode; both fixed in the test.
    **confirmed (QA, Oct 30, c5090f6, in game):** zedqa_laundry passes whole: the full card on the washer,
    the dryer and the washer-dryer, the switch acts with power (and water), not without, WASH / DRY, the
    lamps, the dial, the drum. One new thing, item 26.
25. **The Character window shows a "Tab content - placeholder" drawer.** chosen (director, Oct 30: "Yes, first options"): when the Radio tab goes
    away, the window goes back to Loot with the drawer shut. Found by QA, Oct 30 (a
    zedqa_rtv shot, zqa_rtv_4d_tv_black_triple_n_standby.png): after the radio left the hand while
    its Radio tab was open, the Character window's drawer stayed open with "Loot" and "Tab content -
    placeholder" in it. Cause not checked. Options: the window goes back to Loot with the drawer shut
    when the Radio tab goes away (the rule when a tab's thing leaves); or it stays on an empty Radio tab
    until the player moves.
    **fixed (build, Oct 30). Cause:** when the active tab vanished, the window set the tab to Loot but
    left the drawer open in tab mode, and the drawer drew Loot's missing tab card as the placeholder.
    Now it goes back to Loot exactly as pressing Loot does (drawer shut); an item card stays.
    **confirmed (QA, Oct 30, c5090f6, in game):** the same moment in zedqa_rtv (the radio leaves the hand on
    its Radio tab) now leaves the Character window on Loot with the drawer shut; no placeholder.
26. **On first opening, a laundry card shows only its moving parts for a moment.** open. Found by QA, Oct
    30 (zqa_ldy_washer_1_open.png at c5090f6, taken once the drawer had finished opening): the full card
    shows the water in the drum, the water meter, the drum's mark and the cycle needle, but not the
    machine's body (the white case, the blue panel, the door). A few seconds later (_2_running) the whole
    face is there. Cause not checked: perhaps the face's picture loads a little after the card first
    draws. Not yet known how long it lasts to the eye.
    **QA, Oct 30 (at 4c8d951, 4K):** as chosen: on the first opening the card shows nothing until the face's
    picture is there, then the whole face (zqa_ldy_washer_1_open.png: an empty card, no lit parts alone);
    the next shot, a few seconds on, has the whole face. The wait to the eye was not timed.
    Chosen (director, Oct 30): (b), the face waits for its picture and then appears whole.
    **fixed (build, Oct 30, 80094e3):** every plate face (machines, laundry, radios, TVs, walkies, car radio,
    siren) asks the game whether its picture has finished loading and draws nothing until it has. QA to
    confirm on a first opening, and to see how long the wait is to the eye.
27. **Tabs out of reach at 1280x720, UI scale 2.0, Large text.** Found by QA, Oct 31 (the break-it run):
    both tab columns are taller than the window; Journal, Skills, Radio (Character) and Forage, Animals,
    Radio, Vehicle (World) never came up. Cause: the columns did scroll (the arrow row at their foot, the
    wheel), but nothing brought a tab out of sight into view, so a controller moving down focused tabs
    hidden under the arrow row; the test clicked tabs by position and never scrolled.
    **fixed (build, Oct 31, 37b7af0):** a scrolling column brings the controller's focused tab (else the
    active tab) into view whenever it changes; the arrows and the wheel still look anywhere. The test
    now wheels a hidden tab into view first. QA to confirm with the pad and the mouse.
28. **Pop-up boxes cut to nothing at the same setting.** Found by QA, Oct 31: Health's exercise box read
    "E...", Craft's station box "Station ..". Cause: the words were cut from the end, so the label stayed
    and the choice went. **fixed (build, Oct 31, abd84b2 and 2769824):** when "Exercise: Squats" does not
    fit, the box shows "Squats" (cut short only if even that does not fit), on every pop-up box (Health,
    Thermal's view, Journal's page, Craft and Build's Sort and Show, the lists, the papers); the station
    box leaves out "Station" before the station's name. QA to confirm.
    **Re-run (QA, Oct 31):** Health's box still read "S...", Craft's band Sort and Show were empty (the
    arrow alone) and Craft's Category read "-- A...". Cause: the boxes were narrower than their choice.
    The band shrank Sort and Show by one share of their longest words until neither had room for any
    word; Health's box got only what the time keys left; the header split its row in equal thirds.
    **fixed (build, Oct 31, 3fcdcf7):** a box keeps at least its choice and its arrow ("Squats" v):
    Health drops the time's label, then closes up its spaces; Craft and Build's band closes up its
    spaces and the amount's readout; the header's Station and Category are at least their value
    wide, the search giving the room. Where even that is not enough (Craft's band at this setting),
    each box keeps its first letters and its arrow ("Cr" v, "R" v): nothing empty, nothing
    overlapping. QA to confirm at 1280x720, 2.0, Large text.
    **Question for the director:** at 1280x720, UI scale 2.0, Large text Craft's band cannot hold
    Sort, Show, the amount and Craft in one row with whole words (Sort and Show get about 150 px
    between them; their choices want about 300). Which? (a) at that setting the band wraps to a
    second row (Sort and Show above, the amount and Craft below); (b) Sort and Show become one pop-up
    ("Craftable | Ready", the list holding both choices); (c) the amount's - / + shrink to one
    stepper (a single box with the number, up / down inside it).
29. **The Equip list's names cut short at the same setting ("T-shi... Inner", "Leat... Gloves").** open,
    a design question. Found by QA, Oct 31. Cause: at the half card the list's columns do not fit: the
    name gets its 40-unit minimum, the slot column is as wide as the longest slot name of all, the
    condition bar is half cut and the protection and weight columns are past the card's edge. Which
    gives way at narrow widths? (a) the slot column first (its words cut, "Inn..."); (b) the protection
    and weight columns drop and the name takes their room; (c) the slot column drops (the group heading
    already says where), the name takes its room.
30. **Windows accept any size from code.** Found by QA, Oct 31: a window set to 1920x4320 on a 2160
    screen hung off the bottom; a drag is clamped. A layout saved on a bigger screen, or a screen made
    smaller, could do the same. **fixed (build, Oct 31, 7bf30e1):** after a saved layout is restored and
    on a resolution change, both windows are kept on the screen (no taller than it, no wider, wholly on
    it; the saved width capped at half the screen). A size set by a script mid-game is still taken as
    given. QA to confirm with a resolution change in game.
31. **The item card's "Name this item" box outlived its card.** Found by QA, Oct 31 (the break-it run,
    zqa_bclk_w_vehicle.png): a double click on the card's name opened the box, and it stayed top-left
    through every later tab of both windows, shut cards and a layout reset. Cause: nothing tied the box
    to the card; it went only on OK or Cancel, and a second click opened a second box.
    **fixed (build, Oct 31, b0e9df1):** one rename box at a time (a new one cancels the old), and a box
    opened from a card goes, as Cancel, when that card shuts, shows another item, or its drawer or
    window folds. The item menu's Rename (no card) still waits for OK or Cancel. QA to confirm.
32. **The flyer's full-page reader sat behind both windows.** Found by QA, Oct 31 (zqa_bclk_c_health.png
    onward): a double click in the Loot grid read the Fossoil flyer; the reader opened, then stayed half
    hidden under the Character and World windows until the run quit. Cause: the reader came up on top,
    but each later press on a window raised that window over it.
    **fixed (build, Oct 31, f096c43):** while open, the reader stays over both windows (a menu or prompt
    a window opens still shows over the reader); it already takes the controller, and B or Escape close
    it. QA to confirm, with the mouse and the pad.
    **Question for the director:** should the reader also close when the card (or the Papers page) it was
    opened from closes, or stay open until B, Escape or its close box?
33. **The Character window's title named the wrong tab.** Found by QA, Oct 31 (the break-it run at
    1280x720, UI scale 2.0, Large text): the title read "Angel Cross  +  Equipment" on every tab after
    Equip, Health and Skills included; right at 4K. Cause: the title was written by the inventory side
    of the window, and that side is hidden while a tab card takes the whole window, so the title kept
    the tab open when the side last showed. The World window was built the same way.
    **fixed (build, Oct 31, d59a72e):** both windows write their title themselves every frame (the
    inventory side gives only its part: the bag, the columns, the container), so a click on the
    strip, LB / RB, the D-pad and a script all show. QA to confirm at 1280x720, 2.0, Large text, both
    windows, every tab.
34. **The black TV's screen stayed a plain dark colour (no picture).** Found by QA, Oct 31 (gallery slide
    58, g14_tv_black, and the zedqa_rtv shots). Not the black set itself: its screens, its table entries
    and its pictures on disk are all in order (it drew "Please stand by" in zqa_rtv_4d_tv_black_turbo).
    Cause: the snow between channels, and off the dial, never drew on any TV. The snow picks one of three
    frames from the clock, and the game's Lua gets the remainder wrong on numbers that large, so it asked
    for "snow_7652706499" and found nothing. Every black-set shot happened to land on snow (the gallery
    tunes it off the dial on purpose; the rtv shots caught the next channel change). The same slip kept a
    radio's preset readout from blinking. **fixed (build, Oct 31, 3f1be87):** the frame is worked out
    without that remainder. QA to confirm: zedqa_rtv's tv_black states (snow now moves, three frames),
    and retake slide 58 (g14_tv_black should show snow, not a flat screen).
35. **Skills and Vehicle text run into each other at 1280x720, UI scale 2.0, Large text.** Found by QA,
    Oct 31 (the break-it run, zqa_brk_scale200_large_c_skills / _w_vehicle shots).
    **fixed (build, Oct 31, fa77922, e322052, 5fbb1ba):** a section heading is cut to its own column
    (Skills read "Combat - FirearCombat - Melee"); a label's value is cut to the room after its label,
    never drawn over it (Vehicle read "4Distance"); a header's cut name ends "..." (Vehicle read "Che&":
    the one-character ellipsis drew as "&"); "Not inspected" is cut to the card's edge. Seen the same at the
    Steam Deck's setting (1280x800, UI scale Auto 0.75, Large text, zqa_brk_auto_large_*); the cuts follow
    the room, not the scale, so both settings take them. QA to confirm at both. Note: at both, the Vehicle
    summary column beside the figure is so narrow that Type / Distance / Key keep only their labels (the
    values have no room left and are not drawn); a layout question if it matters.
    **Question for the director:** the Skills rows still cut each skill's name to one letter ("A...") at
    that setting: the level bar and the level number take the room. Which gives way? (a) the bar shrinks
    to its smallest before the name is cut; (b) below a width the bar hides and the level number alone
    shows; (c) at that width the grid goes to one column. Today's look stays until you choose.
36. **Inventory, ID card, Maps and Furniture overlap at 1280x720, UI scale 2.0, Large text (and the
    Deck's 1280x800, Auto, Large).** Found by QA, Oct 31 (break-it E4-E7).
    - Inventory: the heading's "20.4/8kg" sat on the title bar's "20.39 / 8". Cause: the heading's weight
      and item count did not fit its row at that text size, and, centred, ran up over the title bar.
      **fixed (build, Oct 31, 0d8dfa6):** the count goes when both lines do not fit, then the weight; the
      window's foot line still says both.
    - ID card: "Sex" sat on "Male", "Profession" on "Mechanic", the name cut to "Cro". Cause: the rows were
      spaced for smaller text, and nothing kept a field to its column. **fixed (build, Oct 31, 54b9701):**
      every label and value is cut with "..." to its own box, the rows follow the text size, the name ends
      in "...", the weight pill steps aside for the name.
      **Question for the director:** at this setting the photo column leaves the text about 20 units, so
      the fields now read "..." or nothing. Which? (a) the photo shrinks with the card; (b) at narrow
      widths the fields move under the photo, full width; (c) the photo hides at narrow widths.
    - ID card photo: the figure drew below the card, over the window's status line, when the card was
      scrolled or taller than the view. Cause: the figure draws on its own and only its top was kept
      under the tab header. **fixed (build, Oct 31, 93bb7ad):** its top and bottom both stay inside the
      card's view (as the Equip doll's do); it hides when scrolled out.
    - Maps: the header's last stamps, "Aa" and the inks ran under full view. **fixed (build, Oct 31,
      122c060):** nothing passes full view: the stamps close up first, then pinned stamps fold away from
      the end (each is still in the full set under the fold arrow), then inks from the end, then "Aa".
      **Question for the director:** is that the order? At this setting the inks and the note may go
      too, and the ink in use is then not shown on the header. Other choices: (a) the inks become one
      swatch that opens a pop-up of inks; (b) the header keeps only the fold arrow, the note and the
      inks, the stamps all in the fold; (c) a second header row at narrow widths.
    - Furniture: Disassemble and Repair were past the card's edge, out of reach. **fixed (build, Oct 31,
      4603c1f):** the tabs close up, then take the small words; if still too wide the strip scrolls with
      left and right arrows (mouse and pad), the pad's focus and a mode change bring their tab into view.
    QA to re-check all four at both settings, and Furniture's strip with the pad (right past Rotate to
    the arrow, A until the strip ends, focus lands on Repair).

**The break-it pass and t14 (QA, Oct 31 2026, overnight; the director: "Before t14 uploads lets find and fix
the errors. Try to break things ... Unless it involves design input please fix it.")** Found and fixed by build,
each confirmed in game by QA: 27 (tabs out of reach), 28 (pop-up boxes cut; one design question), 30 (window sizes),
31 (the rename box), 32 (the reader behind the windows; one design question), 33 (the title), 34 (TV snow and every
clock-driven blink), 35 and 36 (overlaps at small sizes; design questions). Clean, no errors: windows at 1x1 and
twice the screen; UI scale 0.5 and 2.0, both text sizes; the windows, the tabs and an item card switched every tick;
a real-mouse double-click storm over every tab; 150 random controller presses on every tab; 400 game keys; typing
in the Journal entry, Journal search and Craft search (no game key fires: item 9 for those fields); 300 different
items, a 200-letter name, broken / rotten / full / empty cards, things removed under their open card or column, an
empty inventory. Full pass at 99d3372: 93/97, the rest known (rtv's vanilla NullPointers, px, restock's vanilla
lines, the curtain order fluke, PASS alone). **t14 re-staged from 1e64f9f (game code as 99d3372)**: 4,253 files,
42.8 MB; description 7,929 + 58; change note with tonight's fixes; zedqa.lock busy until the upload.


    **Director's picks (Oct 31 2026, answered in the build session):**
    - **28 (Craft band, smallest screens):** the amount's - / + collapse into one amount control to free room. **built (674ef9f), QA to confirm** (Oct 31 2026, punch list 28/29/35/36): short of room the amount is one box, "< 3 >" (a press on a half, the wheel, or the pad's Left / Right steps it; A steps up, from the most back to 1); normal widths keep - 1 +. QA (Oct 31, 720 2x Large and the Deck Large): Sort and Show still read "Cra..." / "Rea" (720), "Cra..." / "R..." (Deck), and at 720 the box had no pad stop with a most of 1. **fixed again (711fa45):** cause: Craft kept its 60u least and 14u pads, the box, the band's margins and the boxes' pads their usual sizes, so the whole words needed ~576 px of a 508 px band at 720. Short of room now Sort and Show show the choice alone in tight boxes (4u pads), Craft / Build is as wide as its word, the box as its digits, the band's margins and spaces 4u: by the code, 486 of 508 px at 720 with "1" (501 with "10"), 177 of 191 px on the Deck. The missing stop: the World window rebuilt Craft's stops only when their count, ends or scroll changed, and a band changing shape could keep those; the band's shape and the recipe now key it. At a most of 1 the box stays a stop, A changes nothing (Left / Right move on, as at its ends), the help line says "Amount: no more than one can be made now". QA to re-check both settings, with a recipe whose most is 1 and one of 10 or more. QA re-check (c0e43ef): the words fit at both settings; at 720 2x Large the box (AddMotionSensorV3ToBomb, most 1) still had no stop, and the help words read nil on onFocus. **fixed again (98b240d):** cause: 711fa45 keyed the stops' rebuild on state.selected, which changes the moment a recipe is picked, a frame before the draw makes the new zones; that rebuild got the old zones, and the next frame's stops could match the old count and ends. The key is now stamped by the band's draw itself (its shape and the recipe it drew). onFocus puts the help words on the help line when the most is 1. QA to re-check at 720 2x Large. QA re-check (fc3740b): the Deck right; at 720 worldTabContent held only the list's 10 stops, none of the card's or band's. **fixed again (13d56ca):** cause: the World window refreshes the controller's stops in its item list's prerender, and at 720 2x Large the tab drawer takes the whole window, the list is hidden and its prerender never runs, so the stops stayed as they were when Craft opened. The refresh is now a function of its own that the drawer runs while the list is hidden (the 98b240d key was not the cause).
    - **29 (Equip list, half card):** the slot column's words shorten first (e.g. "Gloves" to "Glv"); names stay readable. **built (31441dc), QA to confirm:** Hat, Eyes, Mask, Ears, Scrf, Out, Inr, Vest, Und, Neck, Glv, Wrst, Ring, Arms, Shld, Pnts, Sock, Shoe, Knee, Pri, Sec, Bag, Belt, when the worn names lack room; a width the player dragged stays theirs. QA (Oct 31): the slot words shortened but the names still read "T-shi...", "Leat...", "Sock...", "Milit...". **fixed again (9a50a16):** cause: the columns right of the name (84u condition, three 32u protection, 40u weight, 10u margin) wanted ~270u of the ~205u half card, so the name stayed at its 40u least whatever the slot words freed, and protection and weight drew past the card's edge, unseen. Now in turn: short slot words, the condition bar at its least, protection and weight as narrow as what they hold, then the name keeps its room and the columns that do not fit inside the card are left out from the right. By the code the name gets ~105u at 720 2x Large and ~98u on the Deck (Leather Gloves, Military Boots, JS-2000 Shotgun whole); protection and weight do not show at the half card (they did not before either). A name over ~98u (Deck) still cuts. QA re-check (c0e43ef): names whole at both settings; on the Deck the belt section's heading ran over itself and Detach sat over "JS-2000 Sho... / Back | ...". **fixed again (c88ee8d):** cause: the two heads were drawn at full width from either side, and a belt row's name stopped only at the COND column while the button starts left of it at the half card. The heads are now cut in their own shares; the row's text stops 8u before the button; the condition strip is left out when the button needs its room.
    - **32 (the reader):** it stays open when its card or Papers page closes; it closes only on B, Escape or its close box (as built, no change).
    - **35 (Skills, narrow):** the level bar shrinks to its minimum before the name is cut; the level number stays. **built (e56bc67), QA to confirm.** QA (Oct 31, Deck Large): names read "Ai...", "Rel..."; the bars looked full. **fixed again (85ad16b):** cause: the narrowing works (the shot's bars are 21 px, the least; full is 35 px; Axe's is 28 px); the two ~96u columns leave a name ~36u after the badge, spaces and margin. When even the bar at its least leaves the longest name short, the grid now closes up (badge to its number, 3u spaces, 2u margin): names get 40 of 83 px a column on the Deck (Aiming, Carving, Cooking whole; Reloading 48 px, Maintenance 61 px still cut) and 122 of 221 px at 720 2x Large (Carpentry 126, Maintenance 164 still cut). Whole names for every skill need ~71u a column: one column below a width would do it, a design question for the director. QA to re-check at both settings (the 720 run's Skills shot showed the Equip tab). **Director's pick (Oct 31): one column when narrow. built (e33e972):** when a two-column column (usual spacing, bar at its least) is narrower than the longest name needs (Maintenance; about 130u a column, a card under about 280u), the grid is one column with every name and full bar, and scrolls; the training materials keep two columns. Pad: Down / Up through the column, Left / Right do nothing on a skill row. QA to confirm at 720 2x Large and the Deck, and that a wide card keeps two columns.
    - **36 (ID card):** "make a vertical version of the ID": below a width the card switches to a portrait layout (photo on top, fields below). Build shows the director a screenshot before it ships. **built (4c58d89), QA to confirm and capture for the director:** the portrait card when the side-by-side card's field boxes are narrower than the widest label (content width under about 424 units, about 460 with Large text); ZeD.IdentityTab.qaLayout = "tall" / "wide" forces one.
    - **36 (Maps):** the stamps fold first; the inks stay so the ink in use always shows. **built (5d972bb), QA to confirm:** stamps close up, pinned stamps fold, then Aa (it then leads the full set under the fold arrow), the inks last from the end; the ink in use never folds while one ink fits.
37. **A player asks for Mod Folders support (the first Workshop comment, Oct 31 2026).** open. The comment asks
    for "[B42]模组文件夹" ([B42]Mod Folders by FieClaussell, Workshop 3779201168, about 78,000 subscribers): it adds
    folders to the game's own mod list (up to 99 named folders, collapse, drag to reorder, enable or disable a whole
    folder, multi-select and move), kept in Zomboid/Lua/ModFolders.cfg. ZeD's Mods screen replaces the game's, so
    that mod's folders never show while ZeD is on. Compat round 3 graded it "not needed" (ZeD's categories, search
    and profiles), but a player who already sorted hundreds of mods into folders loses that layout in ZeD.
    Options: (a) ZeD's Mods screen reads ModFolders.cfg and shows the player's folders as groups in the list, and
    folder changes made in ZeD are written back to the same file, so the layout is the same with or without ZeD;
    (b) keep it as it is and answer in the Compatibility thread with what ZeD's Mods screen offers; (c) a folder
    feature of ZeD's own, separate from that file. Credit the maker either way.
    **chosen (director, Oct 31: "Do both? Separators for organizing lists. and folders for organizing mods outside
    of lists." then "Yes, record it"): both, kept apart.**
    - Folders sort the collection: every installed mod, on or off. They read and write Zomboid/Lua/ModFolders.cfg,
      so a player's Mod Folders layout shows in ZeD and stays the same without ZeD. A folder never changes what is on
      or the load order; its on / off button turns its mods on or off, as Mod Folders' own does.
    - Separators sort the load order (MO2-style): headings inside the list of mods that are on, where a mod's place
      under a separator is its place in the order. Saved with each ZeD profile. Turning a separator off turns off
      every mod under it.
    - A mod's folder and its separator are independent; the screen must make clear which list you are in.
    - A new profile can start its separators from the folders with one button.
    - Build to write the plain rules and a mockup for the director before building; credit FieClaussell in the
      Compatibility thread.

    **Spec and mockup (build, Oct 31, 3f0b244):** docs/specs/MOD_FOLDERS_SPEC.md (ModFolders.cfg's format from the
    mod's own code, section 9), ZeDUI/mockups/zed_mod_folders_v1.html + PNGs, credit draft
    ZeDUI/workshop/compat_modfolders_draft.txt (not posted; the Workshop page says FieClaussell, the mod's
    info says Paltia: check before posting). **Director's picks (Oct 31):** a folder's on/off acts at once (Accept
    is the commit); the collection is always grouped by folder once one exists; a newly turned-on mod goes to the
    end of the load order; "Start separators from folders" places only mods that are on. Still worth one short
    run with ZeD off to see how a non-English folder name is written (done: QA ran the mod's own save code in game,
    c8a237b, ZeDUI/ModFolders_sample.cfg; one hex code per UTF-16 unit, 地图 = "5730,56FE", Café = "43,61,66,E9",
    round trips hold; MOD_FOLDERS_SPEC.md section 9 updated). Next: build, after the director's OK.
    **Stage 2 folders built (9b07ada, ced521a, d4a2fc0), QA to confirm.** ZeD_ModFolders.lua keeps
    ModFolders.cfg as its lines: a line ZeD does not change is written back as read (an unchanged file
    round-trips byte for byte, unknown lines stay in place); every change reads the file again first.
    Calls the spec left open: lines ZeD adds go after the last line of their kind (new members by mod id),
    existing lines keep their place rather than the whole file being re-sorted (spec 9.5), so the round
    trip holds; Unfiled's open state is in Lua/ZeD_modfolders.txt; the controller reaches Move to folder
    through Move to folder... in the mod's pane (the main menu's pad has no menu button), X on a folder row
    is its box, A opens / closes; folder drag and Move up / down by drag are not built (stage 1 added no
    drag to the Mods list): Move up / Move down are in the folder's menu and pane; the Load order page's
    "which list" line shows only while folders exist; in a save's own list the folder box leaves on the
    mods the save may hold (their own row asks). QA: zedqa_mods_folders.lua (tag mfo), then by hand:
    right-click menus, Ctrl / Shift-click, Page Up / Down folder to folder, the pad on a folder row and
    the pane's Move to folder..., 1,500 mods with folders (frame rate), Large text and 1280x720.
    - QA, Nov 1 2026: zedqa_mods_folders.lua **36 passed, 0 failed** at 4K (1.75x) and on the Deck (1280x800,
      Auto, Large text) with compat_r4_mods.txt. (The first 4K run failed 9a: the test's outside line was a
      folder named QA and the test then made a second QA, refused as a duplicate; the test now makes "QA new".)
      ZeD off: ZeDUI/tools/qa/modfolders_crossread.lua runs ZeD_ModFolders.lua as shipped and then the mod's own
      loadConfig (copied unchanged) on what ZeD wrote, outside the game (Lua 5.1): **10 passed, 0 failed**
      (folders in order, open / closed, names with & , é, members, next id). Not covered: the mod's own screen
      drawing them.
      **Found (shot zqa_mfo_01_grouped.png, both sizes):** (a) the Chinese folder name 地图 draws "??" (ZeD's Fira
      fonts have no CJK; the first commenter writes Chinese, and Chinese mod names will do the same); (b) the
      count after a name with those letters is drawn over the name ("?? Café(2 | 0 on)", "??(0)"): the name's
      width is measured short; (c) the footer says "1 lines" (one line).
      - (a) and (b) fixed (e93b22b): Fira has no CJK and the engine draws a letter past a font's table as "?"
        and measures it 0 wide. ZeD's font lists now put the game's own Chinese and Japanese faces on two spare
        slots (Cred1, DebugConsole); ZeD.Text.scriptFont (shared/ZeD/Scale.lua) picks, once per string, the face
        that draws its letters, and every ZeD draw and measure of a role font goes through it, so the count lands
        after the name. Limits: the game's Chinese face is a traditional set and lacks some simplified letters
        (图 of 地图 among them: that letter draws blank); Korean and Thai have no free slot. Typed text in ZeD's
        boxes is not covered. Full coverage would need ZeD to ship an open-licence Chinese font (director's call).
      - (c) fixed (96d2beb): one / many keys for the help line and the folder and separator counts.
      Not done yet (needs the screen again): right-click menus, Ctrl / Shift-click, Page Up / Down, the pad on a
      folder row, frame rate with 1,500 mods, 1280x720.
    **Stage 3 separators built (0afb1ac, 8f70121, b828ebb), QA to confirm.** See item 41's note.
    **Simplified Chinese font, director Nov 1 2026: built, QA to confirm.** The director approved shipping Noto Sans
    SC Regular (Google / Adobe, SIL Open Font License 1.1; from github.com/notofonts/noto-cjk,
    Sans/SubsetOTF/SC/NotoSansSC-Regular.otf, 8,331,336 bytes; the OTF is not in the repo). Baked by
    ZeDUI/tools/fonts/bake_sdf_sc.py into the role faces' format (distance field, `type = sdf`) at a 32 px face,
    spread 1.5: 42/media/fonts/sdf/notoSC.fnt + notoSC1-5.png, 4,171 glyphs (ASCII, Latin-1, the 3,755 GB2312
    level-1 letters, GB2312 punctuation and full-width rows, CJK Symbols and Punctuation; no kana), 3.4 MB.
    The EN / PL / RU font lists put it on Cred1 in place of the game's traditional face; ZeD.Text.scriptFont's
    first Cred1 row (em 32, base 38, probe U+56FE) takes it, the game's face row stays as a fallback for a list
    that still names it. Japanese keeps the game's face (DebugConsole). Limit: one face draws a whole string, so
    a letter outside the set (rare or traditional) draws blank unless the Japanese face draws more of that
    string. Licence: 42/media/fonts/sdf/NotoSansSC_OFL.txt; credit in LICENSE section 6, README, the t14
    description's Fonts line. QA: zedqa_sc_font.lua (tag scf, in regression.txt): 地图 / 简体中文 / Café widths,
    the count after the name, kana on the Japanese face, shot zqa_scf_draw.png; and look again at
    zqa_mfo_01_grouped.png's folders (地图 whole, the count after it) at 1080p and 4K.
    - QA, Nov 1 2026: **confirmed.** scf 15 passed, 0 failed at 4K (1.75x) and at 1920x1080 (Auto) (reports
      qa/regression/2026-11-01_0738_fullscreen4k.md, _0739_windowed.md); the drawn sample reads 地图(2), 简体中文(2),
      Café(2) whole, each count right after its name (zqa_scf_draw.png, zqa_scf_draw_2160.png). The Mods page's
      folders at 1080p and 4K (mfo 36 / 0 each; zqa_mfo_01_grouped_1080.png, _2160.png): 地图 whole, "(2 | 0 on)"
      after it, Café and Weapons as before.
38. **Pad stops not refreshed while the drawer fills the window.** Found by QA, Oct 31 2026 (1280x720, UI scale
    2.0, Large text; zedqa_picks_recheck.lua and zedqa_bands_probe.lua, 2026-10-31_2040 / _2049): the World
    window's open recipe had no card, amount box or Craft stops; the Character window's Health, Thermal, Identity,
    Skills and every Journal page had 0 stops (Equip had 33). Cause: each window refreshed its controller stops in
    the inventory list's prerender, and at that size the tab drawer takes the whole window, the list is hidden
    (setVisible(invW > 0)) and its prerender never runs; the stops stayed as the tab-switch sync left them (Equip's
    zone tables were left over from earlier frames, the others were empty). **fixed:** the refresh is a function of
    its own (content._focusRefresh) that the list's prerender runs as before and the drawer's prerender runs while
    the list is hidden, every frame, whatever changed the drawer: World 13d56ca, Character f1ad35e. The probe's
    w_forage reading Maps' 14 stops was not this fault: its shot's title reads "Ground + Maps", so the Forage tab
    never opened (its strip button scrolled out of reach at 720, item 27; the probe clicks the button only). QA to
    re-run the probe at 720 2x Large, opening a tab by setting it when its button is out of reach.
39. **The UI scale stops at what fits the screen.** The director, Oct 31 2026: "NO ONE IS EVER GOING TO PLAY AT
    2X on 720p. It's way too big to fit more than 5 words." **chosen: cap the UI scale to what fits.** On small
    screens ZeD setup's UI scale slider stops at the largest step whose windows still fit; Auto stays the default.
    - Fits: at that step times the text size (Large 1.15), one window at its narrowest useful width (tab strip 36 +
      inventory minimum 200 + full card 480 + container strip 36 = 752 units) fits in half the screen's width, and
      the screen's height holds the title bar + a tab strip of 6 tabs + the help line. Never below the step under
      what Auto picks there, never below 0.5x. (The fixed steps take no engine font-size multiplier, so none is
      applied to them.)
    - The slider, the Mods page's drop-down and the controller's ZeD wheel offer steps up to the cap; the ones above
      are dimmed and inert, the help line saying "Too big for this screen: 1x and up." A saved step above the cap
      (picked on a bigger monitor) draws at the cap ("2x (0.75x here)") and stays saved, so the big monitor gets it
      back. Auto is never capped (it fits everywhere but 1280 wide with Large text, 9 px over: the half card takes
      that already). The QA override is not capped either.
    - Live: from the screen size and the text size every half second and on a resolution change.
    - Cap, Normal / Large text: 1280x720 0.75 / 0.75; 1280x800 0.75 / 0.75; 1920x1080 1.25 / 1; 2560x1440
      1.5 / 1.25; 3840x2160 2 / 2. The 720 2x QA manifests are now marked stress probes only.
    **built (9a3fd5c), QA to confirm.**
    - QA, Oct 31 2026 evening (ZeDUI/tools/qa/zedqa_scalecap.lua, scalecap_manifest.txt; windowed 1280x720,
      1280x800, 1920x1080, fullscreen 4K): **all passed.** The caps match the table at every size and text size. The
      ZeD setup slider and the wheel dim exactly the steps above the cap, and no dimmed wheel step can be picked. The
      help line reads "Too big for this screen: 1x and up." (1.5x at 1080p Normal, 1.25x with Large). A saved 2x stays
      saved: it draws 0.75 at 720 and the Deck, 1.25 at 1080p and 2 at 4K, and the row reads "2x (0.75x here)" /
      "2x (1.25x here)". The cap follows the text size at once (1080p 1.25 -> 1); the drawn scale had updated within
      30 frames. 4K offers every step. Put back afterwards each time. Shots: Zomboid/Screenshots/zqa_cap_<height>_setup_saved2x.png.
      Not covered: a resolution change while the game is running (each run starts at its size), and the Mods page's
      drop-down was only checked by the shared rule (Settings.scaleStepOff), not by a shot.
    - Open with the director: at 720 and the Deck the cap is 0.75 even with Normal text, so 1x can't be picked there.
40. **Immersive Searching support (a Workshop comment by Kable; director, Oct 31 2026: "immersive searching is pretty cool.
    not seen it before. would like to support that one too").** Workshop 3760450908, "Immersive Searching [B42MP]" by
    キツネユキ (yuckyfox), mod ids ImmersiveSearching and OpenAllContainersISCompat (an add-on for Open All Containers),
    ~3,400 subscribers, B42.18+, single and multiplayer. Its page asks that the mod not be altered without permission;
    support goes in ZeD's own code. Subscribed Oct 31 (ledger).
    - What it adds: a container's contents stay hidden until the character searches it, a timed action (rummage sound,
      loot animation, about 1-3 s; longer in the dark, faster with Dextrous, slower with All Thumbs; optional Foraging XP).
      Things appear one by one, heaviest first, from 20% of the way in. A search is remembered per container and per
      player (mod data). Unsearched container buttons get a dark icon with a "?". Its sandbox has a "Search all" key and
      controller button (off by default), a darkness penalty, a weight limit, and which containers to skip.
    - What it hooks: ISInventoryPane:refreshContainer (the list shows only revealed things); ISInventoryPage:selectContainer
      (picking a container starts the search) and :onJoypadDown (search all); the open/close sounds;
      ISInventoryPaneContextMenu.getContainers; shouldBeVisible on the loot window handlers (Take all, Transfer all,
      Move to floor, Remove all, mannequin); OnRefreshInventoryWindowContainers (the "?" icons); clicking a container in
      the world (OnObjectLeftMouseButtonDown) also starts a search. Java-side: InventoryContainer DoTooltip (a bag's
      tooltip shows it empty), ItemContainer hasRoomFor (nothing goes into an unsearched container) and
      getCapacityWeight (0 until searched).
    - QA, Oct 31 2026 (ZeDUI/tools/qa/zedqa_isearch.lua, isearch_manifest.txt; a duffel bag with 6 things put on the
      floor; ZeD on at 4K, report qa/regression/2026-10-31_2323_mods_fullscreen4k.md; ZeD off,
      qa/modload/2026-10-31_2327_is_console.txt). **No errors either way.** ZeD off: the mod works as described
      (0 things listed until the search, 6 after, the "?" icon on the bag's button until then).
      **ZeD on, the mod is bypassed:**
      1. Picking the bag in ZeD's World window starts no search (ZeD sets its own active container and never calls
         ISInventoryPage:selectContainer).
      2. ZeD's list shows all 6 things before and during the search (it reads the container's items itself, not
         through refreshContainer). Shot: zqa_is_zed_3_mid.png.
      3. The footer reads "6 items | 0.0 of 18 kg" while the things are listed (the mod's weight hiding still applies).
      4. No "?" mark: ZeD's container strip doesn't use the vanilla buttons.
      5. Still working with ZeD: a search started the vanilla way (or by clicking the container in the world) runs and
         marks the bag searched, and the "?" goes away on the vanilla buttons. Take all / Transfer all report visible
         after the search. Not checked: that they hide before it in ZeD's row, and that dropping into an unsearched
         container is refused in ZeD.
    - Hooks the build can use: ImmersiveSearching.isSearched(player, container); ImmersiveSearching.Items[container]
      .Searched[itemID] (what is revealed so far, while a search runs); the action ImmersiveSearching_ISSearch:new(player,
      playerNum, object, container, weight, capacity, dark) (its startSearch is local); ImmersiveSearching_isBusy while
      one runs; or press the hidden vanilla loot page's button for the container (selectContainer) so the mod starts its own.
    - For the director (design): how an unsearched container looks in ZeD's strip, what its list shows before and
      while it is searched, and whether "Search all" gets a place on the pad.
    **Director's picks (Nov 1 2026):** an unsearched container shows a small "?" badge on its own pixel icon in
    ZeD's strip (gone once searched); before a search the list reads "Not searched" with a Search button, and during
    one a progress bar runs in the band while items appear in the list as the mod reveals them (heaviest first);
    "Search all" (every container in reach) is a button in the container band, reachable by the pad. Support lives in
    ZeD's own code (the mod's page asks that it not be altered).
    **Built (1c8806e, e31ae4c), QA to confirm.** ModSupport/ImmersiveSearching.lua through a new general hook, ContainerGates.lua
    (a mod's rule on what a container lists, its band and what goes into it; a "container picked" hook). The "?" chip
    on unsearched buttons in both strips; the list shows exactly what the mod has revealed (its Items[container]
    .Searched), "Not searched." before, the weight line "Not searched" / "Searching..." / "Waiting to search"; the band
    leaves the moves out (Take all, Same type, To floor; Transfer all on your side), as the mod hides the game's, and
    shows the bar and Search (main); moves and drops into a container never searched are refused (its hasRoomFor rule).
    A container a ZeD list starts showing starts the search through the game's own page (selectContainer with its
    button, which the mod wraps); a window opening, or a list coming back from under a tab, does not. Search all is in
    the World band for any container on show while one in reach is unsearched, but only when the mod's sandbox
    "Search all" allows it (off by default: no button), corpses only when set so. QA zedqa_immersive_searching.lua
    (tag iss; in regression.txt it checks the mod-off case; with the mod: isearch_manifest.txt + isearch_mods.txt).
    - QA, Nov 1 2026, 4K: **confirmed.** Mod on: iss 28 passed, 0 failed (report qa/regression/2026-11-01_0723_mods_
      fullscreen4k.md; shots zqa_iss_on_*: the ? on the three bags, "Nothing found yet.", "Searching..." with the bar).
      The first run failed "Search all pressed: B and C searches queued": the mod's startSearch queues its
      ISWaitWhileGettingUp first and the search after it, and the later check (both searched) passed; the check now
      accepts either. Mod off (iss_off_manifest.txt): 9 passed, nothing registered, A lists six, picking queues nothing.
      No errors either way.
41. **Load order tools for big mod lists (a Workshop comment by Kable, ~1,500 mods; director, Oct 31 2026: "I want
    the mod manager to really shine, so let's try and accommodate their request").** chosen. Rules
    docs/specs/MODS_LOAD_ORDER_SPEC.md, mockup ZeDUI/mockups/zed_mod_folders_v2.html (7ee6ef4), together with item 37's
    folders and separators as one Mods screen. Director's picks: Find in the load order shows only the matches, with
    their real place numbers and the gaps counted; "Load after..." is kept as a rule (survives Auto and profiles,
    shown on the row, removable); a pin or rule wins over a mod's own load-after wish with no yellow mark
    (requirements are never overridden); pins and rules are kept with the list being edited, profiles or not.
    Audit: Find is on the Mods page only and the pad can't reach it; moves are one place at a time; load-after
    only as a one-time Conflicts fix; ZeD picks is a hidden pin last; the order check runs over the whole list twice
    a frame (fix first for 1,500 mods); the profile writer drops lines it doesn't know.
    **Stage 1 built (d8277fe, 8961de3, 9e587b4), QA to confirm.** Speed: the order check, place numbers and rows
    are worked out once per change and kept; every list draws and makes controller stops only for the rows in sight
    (the Workshop tab also walked every mod for every item every frame: fixed). Find on the Load order page (place
    numbers, gaps, Show in the full list; a controller stop on both pages, Ctrl+F); Load first / Load last with
    carried mods, ZeD picks shown as kept last by ZeD; Load after... / Load before... picker (greyed choices with
    reasons), rules kept through Auto and profile loads, shown on the row, removable; Move to top / bottom, drag,
    keyboard moves, Undo. Pins and rules are kept with the list being edited ([@list ...] sections in
    ZeD_modprofiles.txt), go into a profile with New... / Update... and come back with a load; the profile writer
    keeps lines it does not know. QA: zedqa_mods_order.lua (tag mlo, compat_r4_mods.txt). Calls made where the spec
    was silent: Move up / Move down at a block's edge unpins a pinned mod (spec 2.8) and refuses an unpinned or
    carried one; Move to top / bottom work inside the block until sections exist; LB / RB and Page Up / Down move
    a page; a choice that needs a pin is greyed ("pin it first too") instead of offering Pin first and load
    before; New game's Choose mods keeps its own list ([@list new game]).
    - QA, Nov 1 2026: zedqa_mods_order.lua **24 passed, 0 failed** at 4K (1.75x) and on the Deck (1280x800, Auto,
      Large text). The first run skipped parts 2-5: the compat_r4 mods had been unsubscribed; QA subscribed the 8
      (ledger). Idle: 0 order checks, 0 list builds, 0 layouts over 60 frames.
      **Found (shot zqa_mlo_06_circle.png):** (a) the Load after... picker shows the word "nil" in every row's second
      column, at both sizes (over the end of long names at 4K: "Mod Display" + "nil"); (b) on the Deck with Large
      text the picker is too short: its explanation ("Puts ... just after Knox Packs ... Auto and profile loads keep
      it there.") is drawn over the list's last rows and over its own last line; (c) the picker's top edge leaves
      the list behind it showing through above its title.
      - (a) and (b) fixed (2c26b97): the picker's row stops lacked listRow, so the window drew each as a button
        with no text ("nil"), over the names and below the list over the explanation; the column now shows only
        the short reason on a greyed row (Needs it, Circle, Pinned), and the name is cut before it. (c) fixed
        (2c26b97): the list under the picker is covered edge to edge.
      Not done yet (needs the screen again): the pad and keyboard paths, drag, the right-click menu, the look
      against mockup v2, scrolling 1,500 mods.
    **Stage 3 separators built (0afb1ac, 8f70121, b828ebb), QA to confirm.** Separators on the Load order
    page (ZeD_MainMenuModsSeps.lua): box, collapse, New separator... / Rename... / Delete separator / Move
    up / Move down with its mods, mods cross a separator one step at a time, Move to separator... in the
    row's menu, a separator off turns its mods off (kept in place, dimmed, back on in place; Undo and Back
    put them back), Find shows separators holding a match, Move it up for a need under a later separator,
    Start separators from folders (asks before replacing); kept with the list and each profile as sep= /
    top= lines in ZeD_modprofiles.txt; the Profiles page lists them. Auto sorts inside each section only.
    Calls the spec left open: Start separators from folders is in the Load order band (while there are none)
    and in a separator's menu and pane as Replace separators with folders, not on the Profiles page (Update
    saves the result); Move it up puts the needed mod at the end of the section above (just above the mod
    when the section above is off or there is none); a rule made toward a mod in another section moves the
    mod into that section only when the rule has to move it; a separator is not dragged (Move up / Move
    down, Ctrl+Up / Down, Y / X); a mod new to the list goes under the last separator even when it is off
    (the box then shows the dash); deleting a separator that is off keeps its mods off, dimmed under the
    one above. QA: zedqa_mods_separators.lua (tag msp), then by hand: right-click and A on a separator,
    LB / RB and Ctrl+Page Up / Down separator to separator, a drag across a heading, Find with a
    collapsed separator, 1,500 mods with separators (frame rate), Large text and 1280x720.
    - QA, Nov 1 2026: zedqa_mods_separators.lua **38 passed, 1 failed** at 4K, on the Deck and at 1280x720 (Auto,
      Large text). **Fails 3d: a separator turned off and on again leaves The Only Cure+ (TheOnlyCurePlus) off and out
      of the list**; its requirement The Only Cure, just above it under the same separator, comes back on ("still
      off [TheOnlyCurePlus]; under it now TheOnlyCure;BB_KilometersPerHour;KnoxPacks;ZeD_UI"). The check now prints
      that detail line. Stages 1 and 2 at 1280x720 Large: 24 / 0 and 36 / 0 (as the Deck).
      **Seen at 1280x720 Large (zqa_mfo_04_ask_delete_720L.png):** the Mods page's last tab, Workshop, is cut off
      by the right pane, and the "Changes discarded" note is drawn over it.
      - 3d fixed (1ceb12b): not a requirement. The Only Cure+ declares The Only Cure incompatible; both were on, and
        turning the separator on one mod at a time put The Only Cure on first, so the game refused the other, which
        was then hidden (off under a separator that is on). Turning a separator on is now one batch; mods it turned
        off come back together even if they conflict; otherwise the first in the list wins and the other shows
        dimmed with the reason. A folder's box keeps one at a time (it names the refused mod in the band).
      - Tabs at 720 Large fixed (9e7b950): the tabs tighten to the list's width and, if still too wide, the row
        slides to show the open tab; the note is in the pane's own band and no longer meets the tabs.
      Not done: the checks by hand. The director declined QA control of the game window (Nov 1), so right-click,
      drag, Ctrl / Shift-click, Page Up / Down and the pad wait for the director or another way to drive them;
      frame rate at 1,500 mods also waits (the rig has ~280 mods). Hold script for a by-hand session:
      zedqa_mods_hold.lua (tag mho; opens the Mods page on a test folders file, ends when Lua/zedqa_release.txt
      has text).
    - QA, Nov 1 2026, after the fixes (2c26b97, 96d2beb, e93b22b, 1ceb12b, 9e7b950): **mlo 24 / 0, mfo 36 / 0, msp
      39 / 0 at 4K and on the Deck (Large); mfo 36 / 0 at 1280x720 Large.** Seen fixed: 地图 draws whole (图 too) with
      its count placed after it, at every size; the picker has no "nil", its explanation clear of the rows, nothing
      showing above its title (4K and Deck); the Mods tabs fit at 720 Large (Workshop 273 whole); msp 3d passes (The
      Only Cure+ back on with its separator). Mods-screen text looked normal with the font switch (menu bar, tabs, panes).
      Still open: the scripted hand checks with the handlers the build sent (right-click, keys, clicks, pad), and
      1,500 mods; drag needs the real mouse.

42. **t15 pre-upload fixes (the 4K regression of Nov 1 2026, 95 / 99, and the hand check mhd).** built, waiting for QA.
    - rtv FAIL (product): a mains set with no square (a house tile's CustomItem, a TV item on the floor or in a
      bag) reached DeviceData:canBePoweredHere, which asks its parent's square: a Java NPE every frame (logged
      under -debug even inside pcall). RadioOps.canBePoweredHere / poweredHere guard it (batteries and car parts
      keep vanilla's path); the TV, two-way and old radio displays, the power key and ToggleOnOff use them. The
      antique's "snow (standby)" was the test: its dial test left it on stop 1, so tuning to stop 1 was no change
      (no snow, rightly); the screens pass now starts off the first stop. 312317d
    - p336 WARN (test): no ZeD code on the generator path changed since t14; the staging spot moved (876,13018,
      t14 876,13003) and the generator two squares up could sit across a wall, so the walk to it never ended.
      The spot now needs both steps in reach; a start that never finishes prints the queue. da81d77
    - rst WARN (test): the QA character's load grows run over run (12.5 of 18 at t12, 32.3 at t15: books, CDs);
      all three fails began the run it went over the limit. The test sets aside what is loose and in the worn
      bags for the run. fe7d473
    - px WARN (test): the card step took the first item isEquipped did not count, a worn one, with the Character
      window closed. It now opens the window, uses its own loose screwdriver and checks the card shows it. d94dde2
    - Mods page pad (product): B on the leave question left the focus on nothing (back() named no button).
      setConfirm keeps the stop a question came from; the same on Sandbox, Options, Looks, Traits, Server, Host
      and Workshop. 7bca987
    - mhd (product): Undo after a separator went off lost The Only Cure+ (one mod at a time, the msp 3d cause by
      another path). One shared batch (modsOnBatch / applyOnSet) for the separator box, Undo and Back, the
      folder box, Discard and Undo changes, All on / No mods and loading a profile (exactly). 9133b08
    - rst, second look (product; the 09:17 re-run still had "the Fedora worn" and "casual: done"). Not the
      load: since the additions presets (t14) the regression runs with Put things back on, which noted
      Restock's queue as a run (the hat's move in, then the wear as its main action) and, once the hat was on,
      took it off and back to the crate; Casual kept that job and never finished. Restock queues as ZeD's own
      moves; Put things back leaves on what a run put on or hung on the belt; Casual ends with a reason instead
      of waiting ("Stopped: you carry all you can", "Stopped: the rest in reach could not be taken"). The
      capacity 8.0: god mode skips the game's own working out of it (BodyDamage.UpdateStrength), so a session
      in god mode from the load keeps the starting 8; the test works it out at the fixture (18) and checks a
      Casual run over a lowered limit ends "full". 4509a28
    - px, second look (test): the card opened and drew; the test looked for it at w._drawerPanel._itemCard
      (it is win._itemCard). Its row is selected as a click or A does, and the three mark chips checked on
      the card. b440d12
    - Main menu questions land on the answer that stays (the director's pick, Nov 1): leave-with-changes
      questions (Options, Server, Workshop, Mods, Sandbox's preset load) open on "Keep editing"; Host's Reset /
      Delete, the deletes, Replace profile, Upload and Server's delete page on Cancel. Discard and Save need a
      deliberate move. mmq expects the stay answer. 957474a
    - Traits (product, latent): the column clamp and inStrip() took any id starting with "c" ("confirm:yes",
      "clear") for a column stop; now "^c%d+:". c2f98a9
    - Main menu (product): answers that cleared the question with self.confirm = false left _backFocus stale
      (Sandbox load, Options apply / finish / monitor / restart, Server Save / Back, Workshop Save / Discard /
      Upload); all through setConfirm(false); Mods' profile page changes clear it. fa2b894
    - Workshop pad A dead (product): "__lt not defined" in focusRows' sort; the form's title and note fields
      (and the description editor's blocks and view tabs) were stops with no row. They have rows now, and
      focusRows sorts a missing row or column last instead of throwing. 3de956d
    - Re-run: rtv, p336, rst, px, mhd, msp, mfo, mlo; a pad pass on the main-menu pages' questions.
    - QA, Nov 1 2026 (where things stand, before the director's account switch):
      - Confirmed at 4K: rtv, p336 (2026-11-01_0917); rst, px on 4509a28 / b440d12 (2026-11-01_0950); mhd 78 / 0,
        msp 39 / 0, mfo 36 / 0, mlo 24 / 0. mmq (zedqa_menu_questions.lua, new) at 4K before 957474a: Options,
        Sandbox, Traits, Looks pass; Workshop failed on the pad-A error (since fixed, 3de956d); Server and Host's
        world question SKIP on this rig. **Not yet re-run on 957474a / c2f98a9 / fa2b894 / 3de956d:** rst, px, mmq
        (with its safe-answer expectations) and pad A on the Workshop form.
      - Small screens, full regression on code before 957474a (reports qa/regression/2026-11-01_t15pre_800N,
        _800L; 720N stopped at script 67 of 99 for the account switch, 720L not run): Deck Normal 94 / 99, 5 WARN;
        Deck Large 90 / 100, 10 WARN; no FAIL. Found:
        a. **Deck, Large text: the drawer is 190 px where the full card needs 200.** The ham radios ("the drawer
           holds the whole set (190 px for 200)"), the handbuilt radio and the house TV (half card, "190 px, want
           414"), the microwave and stove ("the tab is the full card" fails; the chrome microwave's full face 200 of
           178 px), and every World tab tww expects as the full card (vehicle, maps, furniture, forage, craft, build,
           animals, Maps pop-out: half). A realistic setting: a layout call for the director (what the full-card
           surfaces do when the full card doesn't fit), then the tests' expectations.
        b. Deck Large: dollv4 pad fails ("A opens the small slot's card (outermost first) | nil item nil layer",
           "Inner steps to layer 2", "Left from Neck steps into the left band"); mnote: "no toolbar button star"
           (the Maps header folds its stamps first: is the star meant to fold away, and where does it go?).
        c. Both Deck runs: wpt "7 Char skills large pad: Down reaches the lowest control ... training:col1_Fishing and
           it is in view" (bottom 250 of 273 Normal, 297 of 320 Large): the last Skills row's stop sits partly
           below the view.
        d. Both Deck runs: wi, every wheel's icons drawn at 12 px (Normal) / 14 px (Large) from 16 px drawings, so
           not pixel for pixel. The pixel icons at Auto 0.75 scale: a design call (a 12 px set, or 16 px with a
           smaller wheel) or the test's expectation.
        e. Deck Normal: tww / cu, the World window comes back 4 to 12 px off where it was after a tab or card
           closes (644 -> 640, 656 vs 644); dke "race / primani key reads start with the key in, engine off; want
           off" (also 800L).
      - Next QA: re-run rst, px, mmq and Workshop pad A on main; the Deck / 720 Normal and Large passes again
        after a.–e.; then stage t15 (drafts ready: tester_changenote_0.2.0-t15.txt; tester_description_0.2.0-t15
        .bbcode at 7,890 + 58).

      - **Build, Nov 1 2026 (causes and the ways to fix a.-e., the director to pick):**
        a. **Cause.** The window is capped at half the screen (640 px on the Deck). A tab gets the full card only
           when the full card, the inventory's 200-unit minimum and the two strips fit inside that cap; otherwise
           the half card, never a width between. With Large text every unit is 0.8625 px on the Deck: full card 414,
           strips 31 + 31, inventory minimum 173 = 649 px, 9 px (about 10 units) over the cap. Normal text (0.75 px
           a unit) needs 585 and fits. So every full-card tab drops to the half card (190 px), and everything built
           for the full card goes with it: the doll's narrow layout without the bands (b., most of the dollv4
           fails), the radios' and machines' narrow faces, the Maps header folding its stamps (b., the star).
           Ways to fix: (1) the inventory gives way first: beside a full card it may go down to 180 units when
           the half screen leaves it no more (it scrolls anyway); below that, the half card as today. The Deck with
           Large text gets the full card everywhere with a 190-unit inventory (164 px); both windows stay side by
           side at half the screen each; the rule is one sentence for the tests. (2) the window may grow past half
           the screen by what the full card needs (649 of 1280 px): with a full card open in both, they overlap by
           18 px. (3) leave it: the Deck with Large text is a half-card experience, the tests learn that. A fourth
           way, a narrower full card, is a third width and is not offered. Build's pick: (1).
        b. The doll (dollv4) and the Maps star (mnote) follow a.: with the full card back the bands show and the
           header has room for all six stamps. The star is not lost when the header is narrow: stamps that fold
           away sit under the fold arrow in the full set (the Oct 31 rule), so the test should click through the
           arrow when the button is not on the strip. The doll's "short" check (a 380 px tall window) is re-run
           after a. before any change.
        c. **Skills, Down stops short (both Deck runs).** Every training row registers its pad stop whether or not
           it is in view (the Oct 29 drawing pass left the stops in), and the pad's move takes every stop in the
           column, so the cause is not a missing stop. The walk stops at the Fishing row while a row below it is
           partly under the view's bottom edge; why Down does not land on it needs the game: a one-minute probe
           on the Deck window printing the Skills column's stops and what Down picks from Fishing. Build writes
           the probe; QA runs it when the director says. Not a design call.
        d. **Wheel icons under 16 px.** The wheel's icon box is 16 units: 12 px on the Deck at Normal text, 14 at
           Large. The icons exist at 16, 24, 32 and 48 px; under 16 the 16 is drawn smaller with nearest
           filtering (the library rule since Oct 27). Ways: (1) Design draws a 12 px set (376 icons; and a 14 px
           set for Large text, or Large uses the 12 too); (2) the wheel never draws under 16: at small scales the
           cell holds the 16 px icon (the cell at rest is 16.5 px on the Deck, so the icon fills it edge to edge;
           pointed, 25 px, the 24 fits); (3) keep the scaled 16 and tell the test so (the enlarged shots from the
           720 run are with the director to judge). Build's pick: (3) for t15, (1) later if the look is not good
           enough on a Deck in the hand.
        e. **World window 4 to 12 px off after a close (cause found).** Opening a full-card tab widens the window
           to the cap; on the Deck the World window sits 4 px right of centre, so the engine pushes it 4 px left to
           keep it on screen. The drawer code remembers that push and gives it back while the drawer animates
           shut. Closing by going to Loot snaps the width in one step and never runs that path, so the push is
           kept (640, not 644) and the remembered amount stays owed: the next animated close pays it out (the
           item card check saw 640 -> 644), and roll / unroll cycles add to it (656). Fix: every snap to Loot
           settles the owed push the same way the animated close does (both windows; the Character window has no
           such counter today because its anchor is its right edge). No design call.
           dke (race, primani: the key read START with the key in): the dash shows START for 0.6 s after an
           ignition press and the test waits 1.2 s, so a START after that means the press cranked the engine (the
           key was already in when the test clicked). A fixture state, not the Deck; QA re-runs the two cars alone
           (ZeD_QA_DKE_ONLY) before anything is changed.
        f. 720 Normal leftovers (stopped at script 67): rst failed at the start ("no grandstand building near
           892,13040", the fixture incomplete): the character was not at the QA home, a prelude question for QA.
           jrd "Too dark to write": the time of day. cu "Loot Character side down with the press" (720 only):
           not looked at yet; it goes with the e. fix's re-run.

      - **Build, Nov 1 2026, the director's picks ("Yes, go") built:**
        a. **fixed (build, Nov 1).** Beside a full card the inventory gives way first, from 200 units down to 180
           (`INV_MIN_BESIDE_CARD` in both windows; the UI scale cap's fit rule, `ZeD.Scale.FIT_W_UNITS`, uses the
           same 180). Alone, the inventory keeps 200. The Deck with Large text now fits the full card by 1 px of
           margin (414 + 31 + 31 + 155 = 631 of 640). QA to confirm: tww, tw, rtv, ap, p336 and dollv4 on the
           Deck at Large text; and that 4K, 1080p and the Deck at Normal text draw exactly what they did (the
           rule only moves the line where a tab drops to the half card).
        b. **follows a.**; QA re-runs dollv4 (the bands, the 49 slots, the "short" check) and mnote on the Deck
           at Large text. zedqa_mapnotes.lua now reaches a stamp folded off a narrow header through the fold
           arrow (the star's step is its own tick, at(80)) and shuts the fold after.
        c. **probe written:** `ZeDUI/tools/qa/zedqa_probe_skills_down.lua` (tag pskd, about a minute, no game
           change). Manifest line: `zedqa_probe_skills_down.lua | pskd | timeout=120`, on the Deck window (1280x800)
           after the prelude; it walks Down through the Skills training rows at the run's text size and at Large,
           prints each landing with the view and scroll, then every training stop below the last one with the
           pad's own cost verdict and the focus manager's dry run of a Down. QA runs it when the director says;
           build reads the print and fixes from it.
        d. **test (build, Nov 1):** zedqa_wheel_icons.lua accepts the 16 px drawing scaled down for a box under
           16 (the Deck's 12 and 14), the library rule since Oct 27. Design may draw a 12 px set later if the
           director does not like the look on a Deck in the hand (the enlarged shots were sent Nov 1).
        e. **fixed (build, Nov 1).** Every snap to Loot in the World window settles the cap push the animated
           close used to give back (`settleCapPush`): the window goes back right by what the engine pushed it,
           and the counters start clean. QA to confirm: tww and cu on the Deck at Normal text (644 stays 644; the
           rolled close lands where it started), and the 4K pair unchanged. dke: QA re-runs race and primani alone
           (ZeD_QA_DKE_ONLY) before anything is changed.
        f. for QA: rst at 720 needs the character at the QA home first; jrd needs daylight; the cu "Loot side
           down" at 720 goes with e.'s re-run.

      - **QA, Nov 1 2026, 1:10 pm (the two Deck re-checks on 645d716 / 0884a2b; reports
        qa/regression/2026-11-01_deck_recheck_800L.md, 11 / 12, and _800N.md, 3 / 7 with 2 warn, 1 timeout, 1 not run):**
        a. **confirmed.** Deck at Large text: every full-card tab is the full card (tww: 414 px on all 13 tab cases,
           the object cards, Craft at an oven and without, the ham set, Maps and its pop-out; the item cards and the
           walkie stay the half card, 190, as designed). tw 21 shots, rtv 31, ap 5, p336 10 pass. Deck at Normal text
           draws what it did (tww: full card 360 px on the same cases, none moved to the half card).
        b. **confirmed.** dollv4 passes at Large (the wide, D-pad, pads, card, narrow and short checks; shot
           zqa_dollv4_1280x800_wide shows the left bands and the slots). mnote passes at Large, the star reached through
           the fold arrow.
        c. wpt passes at both sizes (the Skills Down check included). **Probe print:** the whole "ZEDQA pskd" block is
           the last script in 2026-11-01_deck_recheck_800L.md (section 12). In short: both passes ran at Large (the
           manifest set Large before it, so pass 1 is not a Normal pass; a Normal print needs the probe in the Normal
           manifest). Down walks all 11 col1 rows to Foraging, the last (y 298.9, h 22, view 320: 0.9 px under the
           edge); "training stops below the last one: 0"; the dry run of Down from it is nil. Pass 1 (scrolling as it
           went, 0.617 -> 0.987): **Down 12, 13, 14 from Foraging landed on nil, the focus lost.** Pass 2 (already at
           the bottom): Down 12, 13 stay on Foraging. So on the Deck the last row is reached; the open fault is a Down
           past it that drops the focus when the view was still scrolling, not when it was already at the bottom.
        d. **confirmed (test).** wi passes at both sizes, 31 shots each.
        e. **confirmed, World side.** tww at Normal: the World window is back at 644 after every tab and card (the
           t15pre run had 640 after craft and the oven, 644 after the item card); cu: "tab closed while rolled World
           644,0" (was 656). **New, the Character side, both text sizes:** the first full-card open pushes the
           Character window 4 px right and it keeps it: tww "Character equip: closed, the window is back where and as
           wide as it was (303,0 -> 307,0 at Normal; 253,0 -> 257,0 at Large)", then the end-of-run check. The pair
           starts with the Character's right edge at 636 (the 8 px gap centred on 640); the full card wants 640 wide
           anchored on that edge, so x would be -4 and the engine pushes it to 0; closed, it lands at 307 / 257. Latent
           before today: the t15pre 800N run started tww with the Character already at 307 (an earlier test had pushed
           it), and at Large the full card never opened. Same cause as e., the side Build said has no counter. Ways:
           (1) settle the push on the Character window as the World one does now (a mirrored counter on the right-edge
           anchor); (2) start the pair with the Character's right edge at 640 (no gap on that side, nothing to push);
           (3) leave it, 4 px once per session, not visible in play; the test learns it. Build's call.
           **dke not run:** zedqa_dke_only_race_primani.lua prints its DONE in the same tick the bridge starts it, before
           the "run #6" line, and the runner ignores a DONE that comes before that line (the Oct 23 rule); 30 s TIMEOUT,
           dke skipped. Build: delay the DONE a tick (the deep run does this), then QA re-runs dko + dke alone (the two
           cars, a few minutes, needs the screen).
        f. cu at 800 Normal: **"Loot World side down with the press: rolled false tab loot rods in UI 1"** (one
           curtain rod still in the UI after the press; the roll itself ended and Loot is the tab). The t15pre 800N run
           passed this line on both sides and 720N failed it on the Character side, so it moves between sides and
           runs: a timing suspect (the rod's removal a tick behind the press) before a layout one. Build to look.
           Not run this time: rst at 720, jrd (not in these manifests).
        Next QA (needs the screen): dko + dke alone at 800 Normal after the DONE fix; the 4K pair (tww, cu, about
        5 min fullscreen) to confirm a. and e. changed nothing at 4K; 720 Normal and Large passes when Build says.

      - **Build, Nov 1 2026, afternoon (the second round, on QA's 1:10 pm note):**
        e. **Character side fixed (build, Nov 1; way 1).** The Character window's drawer grows leftwards from its
           anchored right edge; where that would put the window past the screen's left edge the engine pins it at 0,
           and the code read that pin as a drag and moved the anchor 4 px. The pin is now remembered as a push
           (`_drawerCapPush`, the mirror of the World window's counter): the anchor stays, the at-rest anchor is the
           right edge less the push, and a closed drawer owes nothing. QA to confirm: tww at Normal (303 stays 303)
           and at Large (253 stays 253); the end-of-run check.
           **dko fixed:** zedqa_dke_only_race_primani.lua prints its DONE three ticks in (the runner's "run #" rule).
        f. **fixed (build, Nov 1).** Cause (engine, PZAPI Q273): `UIManager.AddUI` and `RemoveElement` are queued and
           applied a frame late, and an add cancels a queued remove of the same element while adding it again, so a
           roll right after an unroll put the curtain rod in the UI list twice and the next unroll took one copy away
           (the sides and runs it showed on depend on whether a roll landed inside that frame). The rod now joins the UI
           manager once (`rod._inUI`) and only hides between rolls; it leaves with its window (C.drop).
           zedqa_curtain.lua counts the rods showing, not the rods in the list. QA to confirm: cu at 800 Normal and
           Large, and at 720.
        c. **probe improved (build, Nov 1):** zedqa_probe_skills_down.lua's pass 1 is Normal text whatever the manifest
           set before it (pass 2 Large), and a Down that lands on "nil" now names the window, the zone and the stop
           the focus went to. The 1:10 print showed the focus leaving the Skills content on Down 12 to 14 from the
           last row in pass 1 only; with the zone named the next print says where it went. Then the fix.
        Manifests: `deck_followup_normal_manifest.txt` (prelude, tww, cu, dko, dke, pskd; -Width 1280 -Height 800)
        and `deck_followup_large_manifest.txt` (prelude, Large, tww, cu). The 4K pair (tww, cu) and the 720 passes as
        QA planned.

      - **QA, Nov 1 2026, 2:00 pm (round two on d118520; reports qa/regression/2026-11-01_deck_followup_800N.md 6 / 6,
        _800L.md 4 / 4, 2026-11-01_pair4k_after_deck.md 3 / 3):**
        e. **confirmed, Character side, both text sizes.** tww: the pair ends where it started (303,0 / 644,0 at
           Normal; 253,0 / 644,0 at Large); cu "tab closed while rolled World 644,0" at both. **dke confirmed:** dko
           passes (1 s), race and primani read off, start, then on with the engine running (6 shots).
        f. **confirmed.** cu: "Loot World side down with the press" and the Character side both "rods in UI 0" at
           Normal and at Large.
        c. **Probe print (Normal pass) in deck_followup_800N.md, section 6:** at Normal text (view 278, row h 20)
           Down walks all 11 col1 rows to Foraging (y 258.98, 0.98 px under the edge); the next Down leaves the
           Skills content: "nil: focus in Char zone charMainInv on invrow:11 (x 0 y 227 w 150 h 23)", then invrow:12,
           13 on the Downs after. At Large (pass 2, view 273, drawer 414) Down past Foraging stays on Foraging. So the
           fault is the Down past the last row at Normal text crossing into the main inventory list, not a row out of
           reach.
        4K unchanged: tww's 47 case lines (every width and both windows' positions) are identical to the last 4K run
        with it (2026-10-31_t14c); cu passes (222 ok). Pskd print at Large unchanged from 1:10 pm.
        Left for QA: the 720 passes at Normal and Large (about an hour each, on request); the Skills fix's re-check
        when Build has it (pskd + wpt on the Deck at Normal).

      - **Build, Nov 1 2026, 2:10 pm (c., the Skills row: cause found, a rule for the director):**
        c. **Cause.** The probe at Normal text: Down walks every training row to the last one, Foraging; the next
           Down leaves the Skills content and lands on the eleventh row of the main inventory list, to the right of
           the drawer. The pad's move looks first in the zone it is in, then in the rest of the window, and in the
           rest of the window it takes a stop that is lower on the screen even when it is off to the side (the
           "half" tier the cone rule allows inside a zone, so that a direction is never blocked). At Normal text an
           inventory row sits a little lower than the last Skills row, so Down goes sideways into the list; at
           Large text none does, and Down stays. The t15pre walk met the same jump one row earlier (Fishing), which
           is why that run read as "a row out of reach". A pad-rules matter (GAMEPAD_SPEC), not a layout one.
           **The rule proposed:** Up and Down leave a zone only for a stop directly above or below (one that lines
           up across), never for one off to the side; inside a zone nothing changes; Left and Right do not change.
           At the end of a column Down does nothing (the director's "directions match the screen"). Edge cases:
           Up from the first inventory row still reaches the container row above it (lined up); Down from the last
           tab in a tab strip stays there (Right takes it into the content, as today); the pad map tool
           (padmap.py) gets the same rule, so the next pad map may list a few expected moves to re-read. Waits
           for the director's yes.

      - **Build, Nov 1 2026, 2:20 pm: c. fixed (the director's yes to the rule).** Up and Down, when they look
        beyond their own zone (the rest of the panel, then the rest of the window), take only a stop lined up
        directly above or below; the "half" tier (off to the side) stays inside a zone and for Left and Right.
        FocusManager's live move and its preview path, the pad map tool (padmap.py) and GAMEPAD_SPEC's D-pad row
        carry the rule. QA to confirm on the Deck at Normal text: pskd (Down past Foraging stays on Foraging,
        no landing in the inventory) and wpt; the pad map at its next run (a few expected moves may read
        differently: a Down that used to leave a column sideways now stays).

      - **QA, Nov 1 2026, 3:25 pm (before staging; reports qa/regression/2026-11-01_deck_skills_compass_800N.md and
        2026-11-01_t15_720_short.md):**
        c. **confirmed (f5e10d0).** Deck at Normal: Down past Foraging stays on Foraging at both text sizes; nothing lands
           in the inventory list. wpt passed its Skills check. (wpt's one warning there, "Right from a row lands on the bag
           on show" with the focus on charTabContent training:col1_Foraging, came right after the probe and looks like the
           probe leaving the Skills tab open: test order.)
        43 **confirmed (0bb6f48):** zedqa_probe_compass.lua (tag cmp): 8 of 8 headings right (E, N, W, S, NE, NW, SW, SE).
        720 short (Build's deck_720_short_manifest, Normal): tww, cu, dollv4 PASS; the pair ends where it started and the
        rolled close lands at 644. **wpt at 720 FAIL (product suspect, new today):** "Right from the Character window's
        right edge: Char charTabContent:health:start" with the window on Loot, so the D-pad never crossed to the World
        window and the 22 checks after it failed with it. This morning's 720N run (older code) and today's 800N run
        (f5e10d0) pass that line. Suspect: "every tab keeps its stops while the tab drawer fills the window": at 720 a closed
        tab's stops (Health's Start) stay live in charTabContent while Loot shows. Build to look; staging waits on it and
        on the About line in UI.json (changed on disk at 3:11 pm, not Build's; the director to say).

      - **QA, Nov 1 2026, 3:50 pm: t15 staged.** 45 **confirmed (e78ddcd):** wpt after cu at 720 Normal passes (the D-pad
        crosses to the World window; 2026-11-01_t15_720_wpt.md). One new line in that run's cu, first cycle only: "cycle1
        World saved: got 853.333,0 want 858.667,0" (5.3 px, 720, cu straight after the prelude; the two earlier 720 runs
        today had cu after tww and passed it). Build to judge; not held for. **Staged from d66f07e:** 4,267 files, 46.45 MB,
        modversion 0.2.0-t15; description 7,889 (+ the game's 58) into workshop.txt, the 37-line change note into
        Lua/ZeD_workshop.txt; zedqa.lock busy until Contents is removed after the upload (the staged copy shadows the dev mod).
        **Uploaded 3:55 pm** (the director; the window consumed the change note). Build tags v0.2.0-t15 on d66f07e, refreshes the D: backup and removes Contents.
        Not run before t15: the full 720 Normal and Large passes (the director: "Short 720, then stage"); they run after
        the upload.

      - **QA, Nov 1 2026, evening: the full 720 passes after the upload** (qa/regression/2026-11-01_t15_720N.md 86 / 99,
        2026-11-01_t15_720L.md 86 / 100). The same thirteen scripts miss at both text sizes; nothing else:
        - **Every vehicle script, one cause (eleven scripts):** cars never settle at 1280x720. sl, rb, sm, tm, t3 FAIL on
          vanilla's onEnterVehicle ("attempted index: isDriver of non-table: null", the vehicle nil at the enter); dash19
          and dpx "car not ready in 90 ticks (not entered)" on every car; dnt "spawn failed ... no ready car" for all seven;
          dgr, dke, dbr "car not settled at the seat step ... square true, chunk true, 7.0 away, physics false" for every
          car. All of them PASS at 4K (t14c) and dke passed at 1280x800 this afternoon. **Build's reading:** the scripts
          wait in ticks for things that happen in wall time (a spawned car's physics, the chunks after the prelude's
          move); a 720 window runs many more ticks a second than 4K, so the waits run out first. A rig fault, not the mod.
          **Probe written** (zedqa_probe_car_ticks.lua, tag pct: one car, wall ms at ticks 30-300 next to its physics)
          to run at 720, 800 and 4K; if 90 ticks is a fraction of a second at 720 and seconds at 4K, the vehicle scripts
          and the prelude move to wall-clock waits (as dke's steps already do).
        - rst FAIL ("no grandstand building near 892,13040; the fixture is incomplete", then ready 0 of 0, ghosts, 14
          Java exceptions): the same cause suspect (the building not streamed in when the fixture looks).
        - jrd WARN "Too dark to write": the time of day. Large only: card_pad "ran twice (re-bump)", the runner.
        Passed at 720 at both sizes: everything else, including tww, cu, wpt, dollv4, the pad suites, the radios, TVs,
        laundry, the plates, the menus and the soak. Main-menu checks (ZeDUI/qa/archive/Nov1_main_menu/): the About menu ends
        inside the glass at 720 and 800; the v4 desk at 1080p lit and dimmed matches Design's preview.

      - **QA, Nov 1 2026, late: the 720 vehicle cluster, two probes.** (1) zedqa_probe_car_ticks.lua at 720, 800 and 4K
        (qa/regression/2026-11-01_car_ticks_*.md): a tick is 8.5-9.3 ms at 720, 8.5-9.1 at 800, 9.4-10.4 at 4K; a car
        spawned beside the character has its physics awake at tick 1 at every size and asleep by tick 180. **The
        tick-against-wall-time reading is out.** (2) Bisect at 720 (2026-11-01_bisect_a_720.md, _b_720.md): prelude + sl
        alone PASS; prelude + rst + sl PASS, and rst itself passed this time with its fixture found. **So neither the 720
        window alone nor rst's failure makes the cluster; it takes more of the full pass's state** (something in scripts
        42-80, or what eighty scripts leave behind: cars not removed, chunk churn) at 720 and not at 4K. Known from
        Build (PZAPI Q274): the loaded chunk grid is 13 across at 720, 15 at 800, 19 at 1080p and 4K, and the vehicle
        simulation follows it. Note: in both passing sl runs the police car entered with physics=false at 8.3-8.5 tiles
        and the lightbar still opened, so "physics false" alone is not the fault; the full pass's "isDriver of
        non-table: null" (the vehicle nil at the enter) is. Next, for the rig, not t15: a longer bisect (prelude + 42-80 +
        sl at 720, about 35 min) or Build's prints (character x,y at the fixture step, chunkGridWidth, each spawned
        car's distance and chunk) in the vehicle scripts, then the rst fixture guarded so a missing building ends the
        script cleanly. The game is closed and the lock free.

43. **Foraging finds: the compass letter is wrong (QA, Nov 1 2026, found while staging the gallery retake).** **[confirmed (QA, Nov 1 2026, the probe; header corrected Nov 2).]** open.
    `ForagingTab.lua`: `angleToBearing` takes a maths angle (0 = east, 90 = north) and reads the COMPASS table from
    N at index 1, so a find due east is labelled N, north-east NE, due north E, and the ring runs the wrong way round
    (N, NE, E, SE... as the angle turns anticlockwise). Seen by reading the code (lines 126-131 and 1302-1304), not yet
    in a capture. A find's "12 tiles NE" in the list would send the player the wrong way. Ways: (1) map the maths angle
    to the compass index (north = 0 at the top, clockwise: index = floor(((90 - deg) mod 360 + 22.5) / 45) + 1); (2)
    drop the letter and keep the distance. Build's call; a QA check can stage a find at a known square after.
    **fixed (build, Nov 1 2026, the director: "fix the letter").** The angle is turned into a heading (north 0, east
    90, clockwise) before the table is read; the eight headings checked by hand (east E, north N, north-east NE,
    south S), the modulo kept positive for Kahlua. QA to confirm: a find staged at a known square (east of the
    character reads E, north reads N).

44. **Controller multi-select in the inventory (the director, Nov 1 2026; for build 16).** open, an idea in his
    words: "I'm thinking about multi-select for inventory with a gamepad. X opens the context menu. What if we hold
    down X and that selects an item, and then you can hold down X on the next item. So holding down the X is what
    allows you to select multiple items. Because if I remember right, holding down A uses the item. But if A selects
    the item, then holding down A should be multi-select. And if X opens the context menu, then holding X should
    use the item. That makes more sense to me." Today (GAMEPAD_SPEC): tap A opens the row's card (focus on Take),
    hold A does what a double-click does (quick use), tap X opens the context menu, hold X is drag mode (the D-pad
    moves the held thing; the container strip uses it). Questions for the design pass: what tap A means on a row
    once "select" exists (open the card, or select with the card on another press); what hold X's drag mode moves
    to; how a multi-selection shows (the list's selection wash) and what acts on it (the context menu, Take, drop);
    how it clears (B, or a tap elsewhere). Not for t15.
    **Rules pass (build, Nov 1 2026 evening, for the director's picks).** What exists: with the mouse a click selects one
    row, Ctrl-click adds or removes one, Shift-click takes the run between; the selection shows as the rows' wash,
    feeds a drag of all of them and the context menu over all of them (the game's own menu for several items: drop
    all, move all), and the card hides while more than one is selected. With the pad: tap A opens the row's card
    and makes it the one selected (Hard Rule 3), hold A is quick use (a double-click), tap X is the row's menu, hold
    X is drag mode, used today only by the container strip to reorder. Proposed rules:
    1. Tap A on a row: as today, its card, that row the one selected.
    2. Hold A on a row: MARK it (the row's wash, as Ctrl-click): a second mark on a marked row unmarks it. While
       A stays held, Up and Down mark the rows passed (Shift-click's run, painted); letting go ends the stroke.
    3. With marks on the list: the card hides (as with the mouse); the help line says "3 marked | X: menu | B: clear
       marks"; tap X opens the game's menu for all marked rows; the band's Take / Drop / Move act on all marked;
       the first B clears the marks and leaves the focus where it is; a stack header marks its whole stack.
    4. Hold X on a row: quick use (the double-click), the director's own trade; the container strip keeps hold X
       for reordering (another element, no clash).
    5. Marks belong to one list: picking another container or tab clears them, as the mouse does. The pattern is the
       same in the World window (parity).
    Questions: (a) tap A on a marked row: open its card and drop the marks (the plain click's way), or keep the marks
    and only move the focus? (b) the painted run while A is held: wanted, or marks one at a time only? (c) hold X as
    quick use on rows: yes, or leave hold X unused on rows for later?
    **The director's picks (Nov 1 2026 evening): (a) drop the marks, (b) paint the run, (c) quick use.** **built (build,
    Nov 1), QA to confirm.** InventoryRenderer: padMark / padPaint / padMarkedItems / padClearMarks / padMarkCount on the
    list's own selection (the main list's or a column's, as Ctrl-click uses); the four row builders (main and columns,
    both windows) give rows hold A = mark, onPaint, hold X = quick use, B = clear marks (its prompt and X's "Menu for
    marked" only while marks exist), and X's menu takes every marked row; FocusManager: a D-pad move while A is held past
    its hold lands as usual and the row landed on takes the stroke's mark (w._gpPaint; the release ends it), and an
    element with no drag may take a one-shot onHoldContext; the help line on a focused row reads "3 marked | X: menu
    for all | B: clear marks"; GAMEPAD_SPEC's A and X rows carry the rules. QA: with the pad on a crate's list, hold A
    on a row (its wash, the card hides), hold A again (unmarked), hold A and Down three rows (four marked), X (the
    game's menu for four: drop all, move all), B (marks gone, focus stays), tap A on a marked row (its card, marks
    gone), hold X on a crate's row (it comes to the main inventory), a stack header (the whole stack marked), the same
    in the Character window and in an extra column; the band's Take with marks takes them all.

    **QA's code read (Nov 1, late) and the fixes (build): six findings, all fixed, and the hook added.** (1) one controller
    mark opened the card (the drawer showed it for exactly one selected): the controller's marks set a flag on the list
    (_padMarks) and the drawer hides the card while it stands; a mouse press, a tap A or the marks going clear it. (2) the
    painted run collapsed because the card's follow-focus replaced the selection: it stays out while A paints (w._gpPaint),
    and the card is hidden anyway. (3)(4) B, its prompt and X's were set when the rows were built and went stale, and the
    footer draws prompts, not help words: the rows' onCancel, promptB, promptX and promptHold are functions the footer
    reads each frame (Organisms: a prompt may be a function; false hides it); B with no marks does nothing (no sound);
    X reads "Menu for 3 marked", hold A "Mark (hold)" or "Unmark (hold)"; the help line is gone. (5) tap A on a marked
    column row cleared the main list's selection: it clears every list's marks first (padClearMarks wipes in place; the
    column tables and the content's alias one another, so the tables stay and empty), and padMarkCount counts a table
    once. (6) the band's Take took everything: with marks the World band's Take is "Take marked" (the marked rows of
    every list) and the Character band's Transfer all is "Move marked", or "Drop marked" to the floor; the band rebuilds
    when the count changes. The hook: Focus.qaButton(name, true / false / nil) overrides a pad button's state, read by
    _btnDown in place of the raw isDown, and the Y / A / X holds run in _holdTicks before the no-pad return. Parsed
    (KCheck), i18n guard passes. QA: zedqa_pad_marks.lua (pmk) at 4K and Deck.
    - **QA, Nov 1 2026, late (zedqa_pad_marks.lua on d87f278 at 4K and the Deck; qa/regression/2026-11-01_t16_marks_4k.md,
      _800.md, the same at both; shots in Screenshots/t16_marks_4k, _800): 33 PASS, the two FAILs the script's own
      staging. The hold was the real one through Focus.qaButton (press, held 450 ms by the clock, release).** Confirmed
      in the Character window's main list: with no marks the hold-A prompt reads "Mark (hold)", B's prompt is hidden and
      B does nothing; hold A marks the row (the wash, count 1) and the card stays hidden; hold A again unmarks; a stack
      header marks its three; held A with Down x3 marks the four rows passed and letting go ends the stroke (the next
      Down leaves the four); with marks the prompts read "Unmark (hold)", "Menu for 4 marked", "Clear marks"; X opens the
      game's menu (11 options) and its Drop holds all 4; B clears the marks with the focus on the same row, B's prompt
      gone, a second B nothing; tap A on a marked row opens its card and the other marks go. World: hold X on a crate
      row is the quick use (the tweezers came to the main inventory); with marks the band's Take reads "Take marked"
      (hint "Take the 3 marked"), moves only the marked rows (2 of 2, the apple left) and clears the marks; the Character
      band's Transfer all reads "Move marked" (hint "Move the 3 marked") and moves only the marked (the corkscrews
      stay), marks cleared. **Not yet run: the column checks** (marks apart between a column and the main list, tap A
      on a column row): the script's second crate did not open as a column (the window already showed it) and the
      World list had no four single rows in a row for the painted run; the staging is being fixed for one more short
      run on the Deck.
    - **QA, Nov 1 2026, later (the staging fix, the Deck; 2026-11-01_t16_marks_800_b.md): 56 PASS, 1 FAIL (staging).**
      The World list now had its four single rows (Apple, Banana, Bandage, Cabbage) and every World check passed as the
      Character ones had: the painted run of four, letting go, the card hidden, the prompts, X's menu with Drop for all,
      B clearing with the focus kept, tap A. Still not reached: the column checks (marks apart, tap A on a column row):
      the column the script opened was not crate B's ("crate B as a column: true" then "no column for crate B (1
      columns)"), with crate A on show. A rig matter for the next session. 44 is confirmed on every rule the director
      picked except the one-list rule for a column, which no run has exercised yet.
45. **Reset windows leaves the old tab's pad stops behind (QA, Nov 1 2026, the 720 short run; build's cause).** **[confirmed (QA, Nov 1 2026; header corrected Nov 2).]**
    open. wpt at 1280x720 Normal, right after cu: with the Character window on Loot, Right from the container
    strip landed on a Health tab stop ("health:start", the exercise Start button) instead of crossing to the World
    window, and the 22 lines after it fell with it. Cause (build): the runner resets both windows before each
    script (Reset windows, the same as the Select wheel's and the window menu's), and the reset sets the tab to
    Loot and the drawer shut without rebuilding the controller's stops; the stops of the tab that was showing
    (Health, where cu ended) stay registered in the content zone until the next tab change. Latent since the
    reset exists; this morning's 720 run passed because another script ran between cu and wpt and left Loot
    showing; 800 passed today because the script before wpt ended on Loot. A player with a pad meets it after
    Reset windows from a tab other than Loot: a Right from the strip lands on a stop that is not drawn. Fix: the
    reset rebuilds each window's stops for Loot (both windows expose their ring sync; ZeD_Window.resetLayout
    calls it after the geometry). A few lines, no design call. Build asks the director whether it goes in t15.
    **fixed (build, Nov 1 2026, the director: "Yes, both"; e78ddcd).** ZeD_CharacterWindow.syncRing and
    ZeD_WorldWindow.syncRing rebuild the stops for the tab on show; ZeD_Window.resetLayout calls both after placing
    the windows. QA to confirm: wpt after cu at 720 Normal (Right from the strip crosses to the World window, lit).

46. **The saved window place keeps the engine's push (QA, Nov 1 2026, the 720 wpt run's cu, first cycle only).** **[confirmed (QA, Nov 2 2026; header corrected Nov 2).]** open,
    not a t15 blocker. cu straight after the prelude: "cycle1 World saved: got 853.333 want 858.667" (5.3 px at 720;
    the two 720 runs with cu after tww passed it). Cause (build): the World window's layout is also saved about once a
    second while it is open (saveWorldStateThrottled), and while a full-card tab holds the window against the
    screen's edge the saved x is the pushed one (640 px), not the window's own place (644). The window itself comes
    back right (items 42 e. and 45), but a Save and Quit with such a tab open reopens the window 4 px left of
    where it was. Fix: saveWorldState (and saveCharState) write the unpushed x, as they already write the unrolled
    x for a rolled side: x + the cap push for the World window, the anchor's x for the Character window. A line
    each; QA re-reads cu's saved lines after. For t16 unless the director says otherwise.
    **Fixed (build, Nov 2 2026), QA to confirm.** saveWorldState writes x + the cap push (the window's own place without
    the engine's push), still less the roll for a rolled side. The Character window needed nothing: it saves from its
    anchor, which a push never moves (the push is kept apart, _drawerCapPush, and the anchor is set less it). QA: the
    720 wpt run's cu straight after the prelude, the World window's saved x the window's own (858.667 at 720), with a
    full-card tab open while the save is written.
    **QA, Nov 2 2026: confirmed at 436dabb (2026-11-02_pl46_pgi_720.md: the prelude then cu at 1280x720).** cycle1 World
    saved 858.667,0 with the Maps card open in the drawer (the window held at 640 by the push); cycle2 858.667 too; the
    Character window 404,0 from its anchor. cu passes.

      - **0.2.0-t15 uploaded Nov 1 2026, 3:55 pm (the director: "Uploaded").** Tag v0.2.0-t15 at d66f07e pushed;
        backup D:\ZeD-UI backup\2026-11-01-t15 (zed_backups, workshop.txt + preview.png, the QA save); Contents
        removed; zedqa.lock free. Next: the full 720 Normal and Large passes (QA, when the director gives the screen),
        the Discord note (ask first), items 44 and 46 for build 16.

47. **The test rig at 1280x720: every vehicle script fails in the full pass, and passes alone (QA, Nov 1 2026).** open,
    rig only, not the mod. In both full 720 passes (Normal 86 / 99, Large 86 / 100) the thirteen same scripts fell:
    every vehicle script (sl, rb, sm, tm, t3 with vanilla's "onEnterVehicle: isDriver of non-table: null", the
    vehicle nil at the enter; dash19, dpx, dnt, dgr, dke, dbr with cars never settling) and rst (its fixture not
    found). Ruled out: frame timing (a tick is 8.5 to 10 ms at every size; a fresh car's physics is awake on tick 1
    at 720, probe pct); 720 alone and rst's failure (bisects a and b at 720: prelude + sl pass, prelude + rst + sl
    pass with the fixture found). Known (PZAPI Q274): the loaded chunk grid is sized from the screen, 13 chunks
    across at 720 against 19 at 1080p and 4K, and the vehicle simulation follows it. What is left: the state eighty
    scripts leave behind at a 13-chunk grid (cars not removed, chunk churn) puts spawned cars outside what the game
    simulates by script 81. Next (a screen slot, about 35 min): prelude + scripts 42-80 + sl at 720, with two prints
    in the vehicle scripts (the character's x,y and IsoChunkMap.chunkGridWidth at the spawn; each car's distance and
    whether its square has a chunk), and rst's fixture guarded so a missing building ends the script cleanly instead
    of 14 exceptions. Build writes the prints and the guard before the next slot.
    **Build, Nov 2 2026: the prints and the guard are in (rig files only).** zedqa_prelude.lua defines ZEDQA_VPROBE(tag, sq,
    v); the eleven vehicle scripts (sl, rb, sm, tm, t3, dash, dpx, dnt, dgr, dke, dbr) call it on the line after their one
    spawn, guarded so a script run alone skips it. One line each, grep "ZEDQA vp": the character's x,y, the chunk grid
    (chunks and tiles across, from the chunk map's own width) and the tiles it covers, the spawn square's x,y, its
    distance from the character, whether it has a chunk and whether it lies in the chunk map, the car's script, place
    and distance, and the cell's vehicle count (cars left behind by earlier scripts show as a growing count). rst prints
    the same line at its fixture step (the square at 892,13040), and a fixture not found (no grandstand, no clear floor,
    or an incomplete build, whose pieces are removed) now ends the script with one ERR line and DONE instead of an error
    in every later step. Parsed (KCheck). Ready for the 35-minute 720 slot.
    **QA, Nov 2 2026: run (2026-11-02_pl47_bisect_720.md: prelude + scripts 42-80 + sl at 1280x720, 40 / 41).** Scripts
    42-80 all pass; sl fails as in the full passes (vanilla's "onEnterVehicle: isDriver of non-table: null" for the police
    car and the van, physics=false at the enter). The probe rules out the cars falling outside the simulated grid:
    "player=964,13078 grid=13 chunks (104 tiles) loaded x 912-1016 y 13024-13128 sq=968,13078 dist=4.1 chunk=true
    inMap=true car=Base.CarLightsPolice ... vehicles=8" (the van the same at 6.0 tiles). Each car is a few tiles from the
    character, on a loaded square in the chunk map; the cell holds 8 vehicles, so earlier scripts left cars behind
    (only sl prints, so where the count grows is not seen). Next: what scripts 42-80 leave that keeps a fresh car's
    physics asleep (the cars left behind, or a vehicle or seat state on the character); a halving of 42-80 at 720
    (about 15 min each) with the probe in a few of them, or a probe line at the start of each script.
    **QA, Nov 2 2026, later: the state line at 242d3a0 errors before every script (2026-11-02_pl47_state_720.md).** Each
    reads "[ZeD.QA] state #n ERR Object tried to call nil in pcall"; Kahlua logs the caught error as a Java exception, so
    the runner marks all 41 scripts FAIL and the run has no state data. sl's own lines unchanged (cars on loaded squares,
    vehicles=8, physics=false). Back to build: which call is nil; QA reruns when it is pushed.
    **QA, Nov 2 2026, later still: the cause found (2026-11-02_pl47_state2_720.md at 22319df, 40 / 41;
    2026-11-02_pl47_moved_sl_720.md).** The state line works; its "missing=get" is the call that broke the run before
    (the cell's vehicle list's get is not reachable as o[m]), so each car's physics is still unseen. Nothing piles up:
    vehicles=8 at the start, 10 or 11 mid-run, 8 again at sl; speed 1, not paused, not in a car. What moves is the
    character: 925,13040 after the prelude, 965,13081 after script 57 (cb), 968,13081 after 61 (bg), 964,13079 after 63
    (ws), there to sl (the save keeps it, so a run also starts there). Decisive: prelude, a move to 964.5,13078.5,0
    (zedqa_move_to.lua), then sl fails exactly as in the full pass. That square is indoors (a room, not outside): sl's
    cars spawn inside a building and their physics never wakes. Not the 13-chunk grid, not leftovers. For build: the
    vehicle scripts start from the drag strip, or the scripts that walk the character away put it back. Not tested:
    why the 1080p full pass passes sl from the same place.
    **QA, Nov 2 2026, evening: the full 720 pass at 3d485cc, 95 / 99, 0 fail (was 86 / 99; 2026-11-02_pl47_full_720.md).**
    Every vehicle script passes: sl, rb, sm, tm, t3, dash, dpx, dnt, dke, dbr, each starting with its "moved ... to the
    drag strip" line. Four warnings: dgr's fire truck never reached 64 km/h (max 0.0; the old drag-strip note under Test
    process); wpt "hold A moved the hammer out of the crate" (the old Eraser-position note); jrd "Too dark to write" (the
    time of day, noted before); and rst, moved from 964,13081 to the strip, then at once "no grandstand building near
    892,13040" and its clean stop. rst's fixture is looked for right after the move, likely before the grandstand's
    cells load (the prelude waits 300 frames after its move). For build: rst waits after ZEDQA_HOME moves it. The vehicle
    part of 47 is done; rst is what is left.
    **QA, Nov 2 2026, evening: rst's wait at afbc5a2 works, its fixture still fails (2026-11-02_pl47_moved_rst_720.md:
    prelude, the move to 964,13078, rst at 720).** "moved from 964,13078,0 to the drag strip", then "the grandstand is
    loaded", then "no clear 9x3 floor in the grandstand" and the clean stop. Earlier at 720 (bisect b, Nov 1) rst straight
    after the prelude found its floor. Either something now stands on the floor (the QA save keeps what runs leave), or
    the floor check differs after a move. For build: name what blocks the floor in the ERR line.
    **QA, Nov 2 2026, evening: what blocks it (f838593, 2026-11-02_pl47_moved_rst2_720.md).** The right building
    (875,12964, x 875-893 y 12964-13122); its footprint tallies "no square" 2829, clear 103, two or three objects 49, not
    free 8, another building or outside 32; the nearest 9x3 (885,13040) is blocked first at 884,13039 by "no square".
    Nothing stands on the floor: most of it is not loaded yet when rst looks. Its wait ends when any one square from 880
    to 892 has its building; the 9x3 it needs loads later. For build: wait until the nearest 9x3's squares all exist (or
    the prelude's 300 frames after a move).
    **QA, Nov 2 2026, evening: rst passes from the moved place (17cb7c7, 2026-11-02_pl47_moved_rst3_720.md, 3 / 3).**
    Moved home, waited for the whole floor patch, fixture found (standing at 885,13029), built, stocked and its checks
    passed. With the full 720 pass at 3d485cc (95 / 99, every vehicle script passing), 47 is done; the three warnings
    left there (dgr, wpt, jrd) are the old rig notes under Test process. Not checked: why the 1080p pass passed sl from
    the same place (the state line at 1080p would show it, if it ever matters).
    **Build's call (Nov 2 2026): the probe, not the halving.** QABridge.lua prints one line before every script it runs,
    grep "[ZeD.QA] state #": the game speed and pause, the character's place and car, the chunk grid, and each vehicle the
    cell holds (up to 12) with its distance, physics on or off, and "remote" if this game does not simulate it. One
    720 run of prelude + 42-80 + sl shows where the vehicle count first grows, whether an old car keeps its physics on
    and whether a fresh car is marked as simulated elsewhere; a halving follows only if that points nowhere. (The
    physics world's own offset, WorldSimulation, is not reachable from Lua, so a stale offset can only be inferred: cars
    on loaded squares, physics off, nothing else wrong.)
    **Cause found (QA, Nov 2 2026) and the fix (build, Nov 2).** QA's state lines and a moved-sl run: scripts 57, 61 and 63
    (cb, bg, ws) leave the character in the grandstand at about 964,13079, indoors; the vehicle scripts spawn their cars a
    few squares from the character, so the cars stand in the building and their physics never wakes ("isDriver of
    non-table" at the enter). Not the 13-chunk grid, not cars left behind (the count stays 8 to 11). At 720 the
    grandstand's west end (892) also falls outside the loaded grid from there, which is rst's "fixture not found". The
    first state line's missing= named the cell vehicle list's get as the call Lua cannot reach (the earlier failure).
    Fix, rig only: zedqa_prelude.lua defines ZEDQA_HOME(tag), the prelude's own move to the drag strip (out of any car,
    when more than 3 squares away, one "ZEDQA home" line when it moves); the eleven vehicle scripts and rst call it first,
    guarded. Parsed. QA: the 720 full pass (vehicle scripts and rst expected to pass); why the 1080p pass passed sl from
    the same place is still open (the state line at 1080p would show where it stands).

48. **The main menu on a Steam Deck and at 720p: readable type, the desk leans in (t16; the director, Nov 1 2026).**
    built (build, Nov 1), QA to confirm. The Oct 29 overflow was the saved 1.75 scale, now held at 0.75 by item 39, so
    the 1080p menu fits the room's monitor at Auto; what was left was the type, 5 to 8 px at 0.75, under Valve's 9 px
    floor. The director's pick ("2" of three): the menu at 1.0 with Design's lean-in (HANDOFF_small_screens_20261029,
    sections 2 to 6), the game staying at 0.75 so the Deck keeps the full card (item 42 a). Built: (1) the menu's
    scale: while the desk is up and no game is loaded the root is at least 1.0 and at most sMax / 4 (4 on a Deck or at
    720p, 6 at 1080p, 12 at 4K: no change at 1080p and up); the game's scale and its fit cap are untouched.
    (2) Two framings behind MM.layout(): the room (as today) and leaning in (the desk at the smallest whole multiple
    whose monitor holds 960 x 720 units, the monitor whole on screen and centred, 10 desk px of the right bezel in
    view). The room is the only framing wherever its monitor holds the menu (every desktop size). Where it does not,
    the main view and the desktop stay in the room in the small layout (the window narrows to the room left of the
    icon block, 456 units on a Deck, and sits at the left edge) and every other view leans in: Load, New game and
    its steps, Mods, Options, and every registered view. If the small layout does not fit (Large text), the main view
    leans in too. (3) The move between framings is a 200 ms dip to black and back; none starts while the power-on,
    the power-off or the wake runs. Section 1 of the handoff (Auto's floor 1.0 in the game, a 1.5x cap, the
    options row text) is superseded by item 39 and not built. QA: at 1280x800 and 1280x720, Auto, Normal and Large:
    the main view in the small layout with nothing past the monitor (Normal), the main view leaned in (Large), every
    page (Options, Spawn, Sandbox, Traits, Looks, Mods, Load, Workshop, Credits) leaned in and fitting the monitor,
    Back leaning out, the dip once each way and never the wrong framing; 1920x1080 and 4K pixel-identical to the
    Nov 1 desk captures (mm_desk_v4). The in-game scale on the Deck unchanged (0.75).

    - **QA, Nov 1 2026, evening: confirmed.** zedqa_menu_lean.lua at 1280x800 and 1280x720, Normal then Large
      (ZeDUI/qa/archive/Nov1_main_menu/README.md, lean/, the game consoles in qa/regression/2026-11-01_menu_lean_*): **47 / 47
      at Normal and 48 / 48 at Large, each size, 0 FAIL.** Root 1.0 at the menu, the game's 0.75 beside it. Normal:
      the main view in the room (desk 3x, monitor 720x540, the window's right edge 750 against the icon block at 764),
      Options, New game with Spawn, Sandbox, Traits and Looks, Mods, Load, Workshop and Credits each lean in (desk 4x,
      monitor 960x720 whole on screen, 40 px = 10 desk px of the right bezel), Back leans out, one dip each way; the
      frame caught 108 / 116 ms into the first dip is black (darkness 0.92 at 800, 0.84 at 720), never the wrong
      framing. Large: the main view leans in too and nothing dips. The 1080p desk after the change: every pixel
      outside the monitor's screen is identical to this afternoon's capture (the differences lie inside
      498-1425 x 129-762, the menu window's own content: the save thumbnail, the Last played time, the clock).
49. **Build and Craft: see what you get before you commit (the director, Nov 1 2026; for t16).** **[confirmed (QA, Nov 1 2026; header corrected Nov 2).]** open, the
    director's words: on the Build tab, clicking the picked recipe's icon in the header could show "a preview of the
    tile in-game, and a short description, if there is something like that"; "item stats, like if I'm going to put a
    fence up or a metal fence up, which one can withstand more damage"; "the same would go for crafting: if I add
    barbed wire to a bat, I want to see what that upgrade will do before I commit". What the game has (build, by
    reading): every built thing has its tile pictures per face (the sprite rows in its SpriteConfig; loadable as
    textures by name, as the object cards already do) and a strength: a fixed health (big metal fence 450, wire fence
    400, log wall 500, brick wall 500 / 800, metal wall 700 / 800, metal frame 100) or a skill-based one (base + the
    character's carpentry through buildUtil.getWoodHealth: log and stick fences 200 + skill; gates 300 skill-based),
    and 135 of the 189 recipes carry a Tooltip key with real words (the big metal fence: "At least you'll see the
    horde before they break in. Pointy weapons can attack through this."). Barricades carry no number in their
    scripts (their strength is in the barricade code). Craft recipes name their output items, and the item card
    already reads a weapon's damage, range, crit chance, tree damage and condition, so an upgrade can show the
    output beside the input with the change. Today the Build header has a description slot that stays empty
    (it reads a method the game does not have; getTooltip is the one). Ways: (1) the header fills in: the
    description under the name, a strength line for the character as they are ("Strength 450" / "Strength 200,
    + your carpentry"), and for a craft the output's key facts; (2) a click on the header's icon opens a preview
    card in the drawer: the tile at twice its size, the face you would build with its rotation, the words, the
    strength, the skill and time, and for a craft the output item's card with the change against the item it
    upgrades ("Damage 0.8 to 1.2 -> 1.0 to 1.5"); (3) hover on the icon, a tooltip with the same. Build's pick: 1
    always on, and 2 for the click. Waits for the director.
    **The director, Nov 1 2026: "2", the preview card on the icon's click.** The header's description slot is fixed
    on the way (build, Nov 1: Build and Craft read the recipe's Tooltip through getText; a plain bug since the slot
    was drawn). **The card's rules, for the director's yes before the build:**
    - Opens on a click on the picked recipe's icon in the header, or A on it with a controller (the icon is a
      stop). It is a card in the drawer, the half card, over the recipe list, the way an item card opens; the list
      stays behind it. B, Back, a click on the icon again or picking another recipe closes it, and the focus goes
      back to the icon.
    - A build recipe's card: the thing's picture at twice its tile size, facing north; where it has four faces,
      Left and Right turn it, and a thing built on several squares (a double gate) shows whole. Under it the
      name, the game's words, then Strength as a number for your character as they stand: a fixed one plain
      ("Strength 450"), a wooden one as its parts ("Strength 200 + 150 from your carpentry": the game gives 50 a
      level and 100 more for Handy), barricades with no number (their strength is each plank's). Then the skill
      it needs and the time. The band at the foot: Build and Back; Build greyed with the reason when you cannot
      yet (the hidden-actions rule as the object cards keep it).
    - A craft recipe's card: the thing you would get, shown as its item card would show it (damage, range, crit,
      condition, weight, and the food label where it is food). When the recipe upgrades one of your own items
      (the input that matches the output's kind, a bat into a spiked bat), a Change strip under the facts: each
      fact that changes, old to new, with the step ("Damage 0.8 to 1.2 -> 1.0 to 1.5, +25%"). The band: Craft
      and Back.
    - Reading is free: the card opens for a recipe you cannot make yet or do not know; only the button at the
      foot says no. A recipe whose result is one of several (a random one) shows the first with "or one of N".
    - The pad: Up and Down walk the card's stops (the facing turn, the band); the card's own Craft or Build
      presses the same as the drawer's; the rest of the drawer is out of reach while the card is up (as with an
      item card). Pattern parity: the same card and rules on the Character window's Journal recipes where a
      recipe shows there.
    **built (build, Nov 1 2026, the director: "Build"), QA to confirm.** ObjectCardPreview.lua, a half-width object card
    kind over the Build or Craft drawer (the World window's object cards learned a half width for it); the header's
    icon is a click and a controller stop (prefix:icon) in CraftingCore; ZeD.itemFacts exports the item card's facts.
    Not built: the Journal's recipes (the Character window has no card drawer of its own). QA, at 4K and on the Deck:
    Build, pick the big metal fence, click the icon: the card with the tiles, Facing with < and > turning it, the
    words, "Strength 450", "Skill Metalworking 3", the Build verb (folded with its need when the parts are not
    in reach); a log fence: "Strength 200 + N from your carpentry"; a plank barricade: no strength line; B closes
    and the focus is back on the icon; picking another recipe closes it. Craft, with a baseball bat carried, pick
    the spiked bat: What you get with the facts, and What changes against the bat (damage, condition, weight); a
    recipe with several possible results shows "or one of N others". The 1080p pair unchanged elsewhere.
    **Second pass (build, Nov 1, on QA's five points from reading the code):** (1, 2) the strength is now the number the
    game sets when the thing is built (ISBuildIsoEntity: the script's health + its bonus at the sandbox's Construction
    Bonus Points multiplier + the highest relevant skill level x the skill base health), shown as the total with its
    parts: "600 (450 + 150 from your Metalworking)"; a log fence reads "200 + N from your Carpentry" through the same
    rule; barricades still none. (3) Condition (the maximum) is a fact on the card and in What changes. (4) The facing
    wraps by hand (Kahlua's % keeps the sign). (5) What changes skips inputs the recipe keeps (tools), so a hammer never
    stands in for the bat. The small page draws no holes, by design. The punch list's expected lines above read as the
    first pass wrote them; QA's scripts (pvc, nbp) carry the second.
    **Third pass (build, Nov 1, on the 4K and Deck runs):** the card opened, closed and focused right; its data threw.
    (a) The engine's build object: BuildLogic.getSelectedBuildObject reads a recipe-to-entity lookup that only
    getAllBuildableRecipes fills; the card now fills it once per card. (b) The craft output: the drawer's pre-bake asks
    a script item for getFullType, which it lacks, so the output types were empty and no item was instanced; the card
    reads the full type as module.name and, for an output written through a mapper (nails on a bat), the mapper's
    results, picking the one whose pattern you carry and comparing against that item. QA re-runs pvc at both sizes.
    **Fourth pass (build, Nov 1, on the second run, 982ac42, where the card read right at both sizes):** the facing
    wraps at the press itself (< from the first face lands on the last, never on 0 between frames); a zero skill part
    reads "200 (200 + more with your Carpentry)" with the skill named (the recipe's highest relevant skill, else its
    first required one, else carpentry: at level 0 the game names none); a thing that is not thumpable (the plank
    barricade) has no strength line. QA to confirm those three; the rest of 49 read right on the second run.

    - **QA, Nov 1 2026, late (zedqa_preview_card.lua at 4K on 4593e3d, then on the Deck at 1e947e2; qa/regression/
      2026-11-01_t16_cards_4k.md, _800.md; shots in Screenshots/t16_cards_4k, _800): FAIL, the card's data path throws.**
      What passes at both: Build tab, the big metal pole fence picked by name; the header's icon is a stop (build:icon)
      with the focus; A opens the preview as the half card over the drawer (Deck: 893,20 165x278, drawer 360), the list
      behind; the focus goes into the card; the game's own words from the Tooltip; the verb Build, folded with its
      need ("a higher skill"); B closes it with the focus back on the icon; A opens it again; picking another recipe
      closes it; the craft tab the same with the spiked bat (craft:icon, A opens). tww unchanged at both.
      **The fault:** every refresh of the card throws, 20 times a run: java.lang.NullPointerException "Cannot invoke
      CraftRecipeComponentScript.getParent() because craftRecipeComponentScript is null" at
      BuildLogic.getSelectedBuildObject(BuildLogic.java:82), from ObjectCards.lua:55 call <- ObjectCardPreview.lua:60
      buildData <- :199 refresh (plus 3x "getScript of non-table", 2x "getName of non-table", 1x "tried to call nil in
      pcall"). So the card has no strength line at all ("Strength nil"), the metal fence shows one face and no Facing
      row, the double gate (DoubleFenceGate, 'Double Tall Metal Pole Gate') shows 1 tile on 1 square, and the craft
      card for the spiked bat has 0 facts in What you get and nothing in What changes; "or one of N others" reads 0.
      Same at 4K on the first pass and on the Deck on the second (1e947e2), so the second pass did not reach it: the
      BuildLogic the card makes has no recipe component set when getSelectedBuildObject runs. Wording: the skill reads
      "Skill Welding 3" (the perk's getName), not "Metalworking"; the test now accepts the game's name. The QA script
      reads the strength against the game's formula (base + bonus x the sandbox multiplier + skill x skill base) and
      prints the parts. Re-run (both sizes, about 10 min each) when the fix is on main.
    - **QA, Nov 1 2026, later (third pass 982ac42, at 4K and the Deck; qa/regression/2026-11-01_t16_cards_4k_b.md,
      _800_b.md; shots in Screenshots/t16_cards_4k_b, _800_b): mostly there, three product points left.** Now right at
      both sizes: the metal pole fence shows two faces with the Facing row, > turns it and < turns it back; "Strength
      500 (450 + 50 from your Welding)" against the game's formula (health 450 + Welding 1 x 50); the double gate shows
      4 tiles on 4 squares, 4x1 facing north and 1x4 facing west; the spiked bat's What you get has 6 facts (Damage
      1.2 - 1.9, Speed, Range, Crit, Tree dmg, Condition 10; weight 2.5) and What changes against the carried Baseball
      Bat reads Damage 0.8 - 1.1 -> 1.2 - 1.9 (+50%), Range 1.2 -> 1.3 (+8%), Condition 15 -> 10 (-33%), Weight 2.0 ->
      2.5; the nail-spiked weapon says "or one of 7 others". Left (product): (1) **< from the first face still lands on
      face 0, "No picture for this one"** at both sizes (the by-hand wrap did not take). (2) **A zero skill part is
      shown with an empty name:** the log fence at Carpentry 0 reads "Strength 200 (200 + 0 from your )"; the log gate
      (health -1, skill base 300) reads "Strength 0" at Carpentry 0, true to the formula but worth a design look (name
      the skill it would grow with, or hide a zero part). (3) **The plank barricade shows "Strength 0"** instead of no
      line. The three Java exceptions left in the run (2x "getName of non-table: null", 1x "tried to call nil in
      pcall") look like the empty perk at level 0. The test now accepts the game's perk name ("Welding"), reads the
      card's own count of other results, and notes rather than fails a zero part.
    - **QA, Nov 1 2026, last run (fourth pass 638baa7, pvc alone on the Deck; qa/regression/2026-11-01_t16_pvc_800_c.md):
      every check of the script passes.** < from the first face lands on the last with its picture; the plank
      barricade has no strength line; the log fence at Carpentry 0 reads "Strength 200 (200 + more with your )" and the
      log gate "Strength 0 (more with your )": **the skill's name is still empty** at level 0 on the Deck (the card's
      fallback to the recipe's first required skill, then carpentry, gave ""; Build to look at ObjectCardPreview.lua
      116-124 with a LogFence at Carpentry 0). The runner's FAIL on the run was three exceptions the test itself logged
      inside pcall under -debug (its own getName on a nil perk twice, a nil getOutputs once); both guarded now, so the
      next run is clean on the rig side. One more pvc-alone run after the name fix closes 49.
    - **QA, Nov 1 2026: confirmed (2f65396, pvc alone on the Deck; qa/regression/2026-11-01_t16_pvc_800_d.md).** Every
      check passes: the metal pole fence "Strength 500 (450 + 50 from your Welding)", the log fence "Strength 200 (200 +
      more with your Carpentry)", the log gate "Strength 0 (more with your Carpentry)", the plank barricade no line, <
      from the first face round to the last, the double gate's four tiles, the spiked bat's What you get and What
      changes, "or one of 7 others". The run's one logged exception is the test's own (a nil call inside its "several
      results" pcall under -debug), fixed on the rig side. 49 closed on the product side.
50. **Notebook paper: the lines were not ruled like paper (the director, Nov 1 2026, with four pictures of the real
    sheet).** **[confirmed (QA, Nov 1 2026; header corrected Nov 2).]** fixed (build, Nov 1), QA to confirm. The Notebooks page (the small page in the Journal's Notebooks
    sub-tab) and the full page in the reader drew their blue rules only to the right of the red margin, from the
    very top, the margin close to the edge, and the full page ran a red line across the head. Now, as the real
    sheet: the rules run edge to edge through the margin, the red margin runs the page's full height about a
    seventh of the width in (104 of 760 units on the full page), a blank band sits above the first rule (one rule
    tall on the small page; the head band with the name and page number on the full page, closed by the first
    rule), nothing red runs across, the binder holes stay. QA: the Notebooks sub-tab's small page with and without
    writing, and Open full, at 4K and on the Deck.

    - **QA, Nov 1 2026, late: confirmed by the pictures (zedqa_notebook_paper.lua at 4K and the Deck; shots
      zqa_nbp_small_blank / _written, zqa_nbp_full_blank / _written in Screenshots/t16_cards_4k, _800).** The full page on
      the Deck: the blue rules run edge to edge through the red margin, 16 rules at a 17 px pitch, the first rule 53 px
      below the page's top with the title and "Page 1 of 10" in that band, the red margin the page's full height about
      0.137 of the width in (a seventh is 0.143), no red line across, three holes at the left; the small page the same
      without holes (by design). The two quick-note lines sit on the rules. The script's own measure (a wrapped drawRect /
      drawText for a few ticks) saw none of the paper's draws, so its four "the paper was drawn" lines are the test, not
      the paper: the paper is drawn by another call; QA fixes the measure next time.
    - **QA, Nov 1 2026, later: confirmed by measure at both sizes (the measure hooks the drawer panel and the reader
      window now; 2026-11-01_t16_cards_800_b.md).** Small page: the paper 335 x 103 units, 5 rules at a 17.5 px pitch,
      the first 1.4 pitches below the top, every rule edge to edge through the margin, the red margin 1 px wide at 0.137
      of the width and the page's full height, nothing red across, both quick-note lines on a rule and right of the
      margin, no holes (by design). Full page: 570 x 339, 16 rules at 17 px, the first 53 px (3.1 pitches) below the
      top with "Page 1 of 10" in that band (y +23), the margin 2 px at 0.137 (the code's 104 of 760) full height, three
      binder holes at x +11 left of the margin, nothing red across; the line counter sits at the foot below the rules
      (y +316), by design. The test's two "sits in the head band" lines were its own (a screen y against a page y).
51. **AI-drafted translations for players to check (the director, Nov 2 2026, from the Workshop comments).** **[superseded by 62.]** open, an
    idea for Build and the director to talk through; nothing started. Turk asked "Bro please add turkish" (Nov 2).
    The director can't read the languages players ask for, so a translation can't be checked here. The idea: ZeD drafts
    the missing languages with AI and posts them in the Translations thread, so a native speaker fixes the phrases the
    draft gets wrong instead of translating all 2,400 from nothing. QA's notes for the talk:
    - The saving is in typing, not reading: a reviewer still reads every phrase to find the wrong ones. Say so in the ask.
    - Drafts stay out of the mod until a speaker signs off (an unchecked language would ship under ZeD's name). They
      live in a drafts folder in the public repo, linked from the Translations thread (Steam threads hold no files).
    - Label them as AI drafts up front; some players feel strongly about AI.
    - Each draft is checked before it is posted: every phrase against its length limit in ZeDUI/i18n/UI_ZeD.context.md,
      the guard test, a look in game with the language on, and the pixel face's capitals for that language's letters
      (Turkish needs Ş, Ğ and İ on the watch, dash and action bar; not checked yet).
    - New phrases in later builds get drafted alone, so reviewers check a short list.
    - Drafts are strongest for the big languages (Turkish, Russian, Chinese, Portuguese, Spanish, German, French, Polish,
      Japanese, Korean) and weaker for the small ones. A pilot with Turkish and Simplified Chinese (the two asked for)
      would show whether reviewers turn up before all 28 are drafted.
    - Reply to Turk is waiting on this (drafts with the director: ask for translators, or also offer an AI draft).

52. **The Sandbox page list does not scroll (a Workshop bug report by Kable, Nov 1 2026; the director, Nov 2: "Sandbox scroll
    fix").** **[confirmed (QA, Nov 2 2026; header corrected Nov 2).]** fixed (build, Nov 2), QA to confirm. Kable's picture showed the Sandbox page list cut off; QA confirmed it
    overnight: with 150 mods the Sandbox step has 42 pages, 22 fall below the list and 10 below the screen even at 4K,
    the wheel does nothing, and the bumpers reach the last page but draw it off screen. For a 1,500-mod list most pages
    could not be reached by mouse. Cause: the page list under Find (one function, ZeD_MMOptions.drawPages, shared by
    Options, the main menu's Sandbox step and the Sandbox window in game) drew every page top to bottom with no box,
    no scroll and no wheel; the wheel handler only listened over the settings rows. The server settings screen had its
    own list that did scroll, but its bumpers did not bring the picked page into view either. Fix: the shared list
    clips to its box, scrolls by the wheel over it (two rows a notch) and by a bar that drags, takes clicks only where
    a row shows, and brings the picked page into view whenever it changes (a bumper, a page opened from elsewhere);
    the in-game Sandbox's change marks ride with their rows; the server list follows the picked page the same way. QA:
    the 150-mod rig at 4K and on the Deck: the wheel over the page list moves it to the last page; the bar drags; RB
    from the first page to the last keeps the picked page in view at every step and LB wraps back to the top; a click on
    a half-hidden row at the box's edge picks it, a click on the Find box above it does not pick a page; the in-game
    Sandbox window the same, its change marks on the right rows after a scroll; Options with many mod pages; the
    server settings' bumpers. Reply to Kable drafted in the Nov 2 morning note (post after the build ships, with the
    director's yes).
    **QA, Nov 2 2026: confirmed at 3050a0d (the 150-mod rig, the main menu at 4K and on the Deck; the in-game window at
    720; new checks zedqa_menu_pagelist.lua and zedqa_sandbox_ig_pages.lua on zedqa_pagelist_lib.lua).** The Sandbox step,
    42 pages: 26 / 26 at 4K (box 1101 px, 21 rows shown) and 26 / 26 on the Deck (box 528 px, 18 rows shown). Every drawn
    row inside the box and the box on screen; a bar when the pages overflow; the wheel over the list reaches the last
    page whole (11 notches at 4K, 13 on the Deck) without changing the picked page, and back up to the first; the bar
    pressed at its end, middle (half way) and top; RB from page 1 to 42 keeps the picked row whole in view at all 41
    steps, RB on the last wraps to the first and LB on the first to the last, both in view; a click on a row cut by the
    box's top or bottom edge picks it, 2 px past either edge picks no page, a click on Find picks none. Pictures: the
    rows clip cleanly at both edges. Options, 9 pages: they fit at both sizes (no bar), bumpers and wraps pass. The
    Sandbox window in game (720): its 12 pages fit, bumpers and wraps pass; a changed setting's mark sits on its page's
    row inside the box, and Undo clears it. Not covered: the wheel by a real mouse (the test points the game's mouse
    reading at the list for each notch: the game reads the desktop cursor every frame; QA's control of the game window
    was not granted with nobody at the PC); the in-game window with a list long enough to scroll, so its marks riding a
    scroll (the in-game run with the 150 mods opened the save without them: one script load instead of three; to look
    at); the server settings' bumpers (no server settings file on this machine). Reports: 2026-11-02_pgl_4k.console.txt,
    2026-11-02_pgl_deck.console.txt, 2026-11-02_pl46_pgi_720.md.
    **QA, Nov 2 2026, later: the real mouse wheel too (Deck, 27 / 27).** The run held at the Sandbox step and QA turned
    the desktop's wheel over the page list (SetCursorPos + mouse_event from PowerShell, the game in front): the list
    scrolled 60 px a notch, 4 s into the hold. The main menu's gap is closed; the in-game scroll with marks and the
    server bumpers stay uncovered.

53. **Immersive Moodles support (QA's compat round 5, Nov 2 2026; the director, Nov 2: "Immersive Moodles").** **[confirmed (QA, Nov 2 2026; header corrected Nov 2).]** built
    (build, Nov 2), QA to confirm. Immersive Moodles (Workshop 3830422267, mod id ImmersiveMoodles, by Krovenox, about
    2,100 subscribers) draws an animated moodle column of its own and parks the game's column off screen every frame;
    ZeD placed the game's column every frame too, so each moodle showed twice, the game's with ZeD's hover note
    (qa/archive/Nov2_compat_r4c/immersive_moodles_twice.png). The Moodle Quarters way (ZeD moves the mod's panel to ZeD's place)
    does not fit: the mod's column wraps to the screen's height, draws bars beside each tile, has its own side and top
    options and its own hover text, and cannot lie in ZeD's row above the belt. So ZeD leaves the moodles to it:
    ModSupport/ImmersiveMoodles.lua tells ZeD_Moodles it draws them in whole (setStandIn, whole = true) while its HUD is
    on for the player, and ZeD then places nothing, draws no row and no note. With the mod's "Show Immersive HUD" off,
    or in ZeD's safe mode, ZeD works as without it. One addition: the mod starts its column below the game's clock,
    which ZeD's watch hides and draws in its place, so on the right its top offset is read as at least the corner
    watch's bottom + 10 (the player's own offset wins when lower). ZeD's Moodles place option (right, left, row) has no
    effect while the mod draws; the mod's own options decide. QA: with the mod on, one set of moodles (the mod's), no
    ZeD note on hover (the mod's own), the game's column nowhere, with ZeD's place at right, left and bottom; the corner
    watch on (a worn watch) with the mod on the right: the first moodle below the watch; the mod's Show Immersive HUD
    off (a new game or reload): ZeD's moodles and note as usual; safe mode on and off; the Compatibility thread's entry
    moves from "Compatible, with a note" to Supported once confirmed.
    **QA, Nov 2 2026: confirmed at e535b7b (2026-11-02_1227_mods_fullscreen4k.md, 47 / 47, at 4K with Immersive
    Moodles alone; new check zedqa_immersive_moodles.lua; pictures in qa/archive/Nov2_pl53).** console.txt: "[ImmersiveMoodles]
    main loaded", "[ZeD] ImmersiveMoodles: support loaded (wrapped true)". Four moodles up (god mode off for the test).
    At ZeD's place right, left and bottom: ZeD's layer hidden, M.rect nil, the game's column at -20000,-20000, the mod's
    HUD on, no ZeD note drawn, and after a hunger level change none either; one column on screen, the mod's, and no row
    above the belt at Bottom. The corner watch (worn, Corner) with the mod on the right: its top offset set 96, read 380,
    the watch's bottom + 10 = 380, and the picture shows the first tile under the watch. Safe mode on: the game's clock
    back, the mod's column under it, no ZeD note; off: as before. The mod's HUD off (simulated as its option does at
    load: hudOff true, its HUD panel removed): ZeD's moodles back on screen with ZeD's note ("Agitated") on a level change;
    HUD back on: ZeD steps aside again. Not covered: the option itself through a real reload (the state was set by the
    test), and a controller. Ready for the Compatibility thread to list Immersive Moodles as Supported (the director's
    call when the build ships).

54. **Hair and beard: a Kahlua error with round 5's nine mods on (QA's compat round 5, Nov 2 2026; the director, Nov 2:
    "Yes, hair and beard").** **[parked: a known issue for the beta (68), still being worked on.]** fixed (build, Nov 2), QA to confirm. On the Identity tab, Hair and beard's tool lookup
    (ZeD_HairBeard.lua tools(), from refresh() from layout(), every few frames) asked the game five times for the first
    razor, scissors, gel, spray and hairdo item through getFirstEvalRecurse, handing it a Lua test that the game calls
    back for every item. With the nine mods of round 5 on together the game's Lua engine threw "NullPointerException:
    Cannot assign field callFrame because a is null at ReturnValues.put" twice a run; the pcall caught it (so a tool was
    likely just not found), but -debug logged it as a Java exception. Each half of the set alone was clean, so no single
    mod is to blame. Fix: one walk over the inventory in Lua (the container's own items first, then each bag's, as the
    game's search goes), each item tested for all five tools; no call back from the game, and one pass instead of five.
    KB Q275. Other ZeD code still hands tests to the game's searches (object cards, the quick wheel, the trailer): none
    has shown the error; they move to the same walk if one does. QA: the nine mods of round 5 on, the nav map
    (zedqa_navmap.lua) over the Identity tab: no "callFrame" lines in console.txt; Hair and beard's tool lines read right
    with a razor in a bag, scissors in the main inventory, gel and spray, and none.
    **QA, Nov 2 2026: not fixed yet (fa00b9c; 2026-11-02_1234_mods_fullscreen4k.md, round 5's nine mods with compat_r5).**
    The callFrame error still comes twice over the Identity tab, now from vanilla: "Lua(Vanilla).hairMenu (ISCharacterScreen
    .lua:410) < harvest (ZeD_HairBeard.lua:255) < buildRows (341) < refresh (478) < layout (972)". ZeD's harvest calls
    vanilla's hairMenu under its pcall to gather the styles, and hairMenu asks containsEvalRecurse(predicateRazor /
    predicateScissors / predicateDoHairdo): the same Java-to-Lua predicate call the fix took out of tools(), one call site
    further on (beardMenu likely the same). The new tools() walk itself logs nothing. Tool lines not checked yet (waits
    for this). Same run: zedqa_moodles fails at "right: the column ... x -20000" and the rest, as expected now: Immersive
    Moodles is one of the nine and ZeD leaves it the moodles (item 53); the compat round 5 manifest should drop mood or
    run it without that mod.
    **QA, Nov 2 2026, second pass at d1dec5a (2026-11-02_1243 and _1248_mods_fullscreen4k.md, the nine mods on).** The
    Identity tab's reading is clean: no callFrame from harvest or tools(). The tool lines read right
    (zedqa_hairbeard_tools.lua): none finds nothing and allows nothing; a razor in a bag allows a shave and a beard trim,
    not a cut; scissors allow a cut and a shave; gel and spray allow the gel / spray styles. But a pick fails: the trim
    and the cut picked from the list throw the same error in vanilla's click path, "onTrimBeard (ISCharacterScreen.lua:539)
    < reason (ZeD_HairBeard.lua:459) < run (588)" and "onCutHair (557) < reason (436) < run (588)" (its
    getFirstEvalRecurse), so no action starts. With these nine mods the same error also hits vanilla code with no ZeD in
    the chain (ProfessionVehicles CheckSwap at a car spawn, corpseStorageCheck) and the QA test's own getAllEvalRecurse:
    one of the nine seems to break Java-to-Lua predicate calls for everyone (each half alone did not, Nov 2 overnight).
    For build: the click path through the same walker (find the tool in Lua and start the game's ISCutHair /
    ISTrimBeard with it). Worth a note in the Compatibility thread once the mod is found (a bisect of the nine with a
    one-line predicate probe).
    **QA, Nov 2 2026, third pass at 3e51a37: still open, and not the cheat menu.** Round 5 without RaxCheatMenu (now out of
    compat_r5_mods.txt, the director's rule) still logs the callFrame error 5 times (2026-11-02_1304_mods_fullscreen4k.md);
    without ImmersiveSleep the same (_1309). The trim picked from the list queues the razor's move out of the bag
    (ISInventoryTransferAction) and HB.run returns false: the error is at vanilla ISBaseTimedAction:begin line 88
    (self.character:StartAction, Java calling the action's Lua back) < ISTimedActionQueue.add < ZeD_PutBack.lua:152 add <
    transferIfNeeded / ZeD_HairBeard cutHair (145, 157). Every failing chain runs through ZeD's Put back wrapper of
    ISTimedActionQueue.add. A plain predicate search in a pcall passes with all nine (zedqa_pred_probe.lua, _1301), so the
    trigger is the action start through that wrapper with these mods on, not searches as such. The tool lines are right
    (16 / 17 in zedqa_hairbeard_tools.lua). The bisect stopped on the director's word; the remaining suspects are ZeD's
    wrapper with the other eight.
    **QA, Nov 2 2026, Build's begin probe (zedqa_begin_probe.lua, round 5 minus the cheat menu; parked until after t16).**
    With the eight mods the trim fails, with ZeD alone it starts (no callFrame line). At ISBaseTimedAction.begin the
    character is an IsoPlayer and self.action a LuaTimedActionNew, for the transfer, the equip and the trim alike; the
    transfer and equip start fine. Inside the trim's start every call is fine: setActionAnim(CharacterActionAnims.Shave),
    getStaticModel ("Base.Razor_Ground"), setOverrideHandModels; its isValid (true), its waitToStart (false) and its
    update (setMetabolicTarget) are fine too. Yet begin still throws the masked NPE after the trim's start returns, and
    the action then throws again every tick while it stays queued (268 lines in one run). So the bad call is in what
    StartAction / LuaTimedActionNew.start does after the Lua start (javap: setWaitForFinished, ActionManager
    .createNetTimedAction, the debug trace), or in a wrapper around it (ZeD_ActionBar wraps ISBaseTimedAction.create,
    perform and stop). None of the eight mods touches ISTrimBeard, CharacterActionAnims, waitToStart or isValid.
    **Second pass (build, Nov 2 2026), after QA's run at fa00b9c.** The tools walk was clean, but the same error came
    from the game's own hairMenu (ISCharacterScreen.lua:410), which ZeD runs to read the styles (harvest, from
    buildRows): per style it asks player:getInventory():containsEvalRecurse(predicateRazor / Scissors / DoHairdo), the
    same call back; beardMenu does too. Now the menu is read with a stand-in character: its getInventory answers
    containsEvalRecurse and getFirstEvalRecurse (and the non-recursive pair) from one Lua walk of the inventory and its
    bags, the calls the game's menus make on the character are written out (getHumanVisual, getVisual, isFemale,
    getPlayerNum, getJoypadBind), anything else a hair mod's menu asks is forwarded to the real character. After the
    read every option's target and params (and a picture mod's lists one level in) get the real character back, so a
    picked style runs on the player as before. The game's own onCutHair / onTrimBeard, run when a style is picked,
    still search the real inventory once, as the game does. QA: the same nine-mod run, no callFrame lines; the tool
    lines; cut, tie, untie and trim a beard from Hair and beard (the actions run on the player).
    **Third pass (build, Nov 2 2026), after QA's d1dec5a run (reading clean, tool lines right, picks failing).** QA
    found the call back failing for everyone with the nine on, ZeD or not (vanilla's car spawn CheckSwap and
    corpseStorageCheck too), so one of the nine breaks the game's Java-to-Lua predicate calls; each half alone is clean.
    The game's onCutHair / onTrimBeard find the tool that way and stop before the action is queued, so a pick did
    nothing. ZeD now does those same steps itself with the tool from its own walk (HB.cutHair: the hat off, the tool in
    hand by the game's rules, ISCutHair; HB.trimBeard: razor or scissors in hand, ISTrimBeard), but only in place of
    the game's own handlers (kept as the file loads): a hair mod that put its own handler in place keeps it. QA: the
    nine-mod run, cut, tie, untie, bald and a beard trim from Hair and beard each start their action with the right
    tool; then the bisect of the nine (QA's one-line predicate probe) to name the mod that breaks the call back, for the
    Compatibility thread (the director's call to post) and a note to its maker.
    **The director, Nov 2 2026: no compat or support work for cheat mods, item or vehicle spawners, or mods that break
    gameplay ("I don't want to waste my credits or resources on things that allow people to cheat ... Those people can
    use their own UI").** The bisect of the nine is cancelled: the set holds Rax's Cheat Menu 2.0 (RaxCheatMenu, whose
    server file fails to compile under -debug), the likely cause, and naming it serves only that mod. What was built
    stays (ZeD finds its own tools and starts its own cut and trim: sound for ZeD on its own). The last check of the
    pick path, if run, uses round 5 without RaxCheatMenu; with no failure there, 54 closes.
    **Build, Nov 2 2026, after QA's 1304 / 1309 runs (still failing without RaxCheatMenu or ImmersiveSleep; every
    failing chain through ZeD_PutBack's ISTimedActionQueue.add wrapper, at ISBaseTimedAction:begin line 88).** The NPE
    is Kahlua masking the real error: LuaJavaInvoker checks a call's self and arguments in prepareCall, and when that
    check fails its cleanup calls ReturnValues.put with a ReturnValues never set (put(null)), which throws "callFrame
    ... a is null". So a Java method is being called from Lua with the wrong self or a wrong argument type: at line 88,
    self.character:StartAction(self.action). QA's next probe prints the action's type, its character's and its
    action's types at begin, to name which (Hands-On Interactions wraps the transfer action's new and start; Immersive
    Sleep wraps the queue's add and adjustMaxTime).

55. **ZeD steps aside instead of a modular release (the director, Nov 2 2026).** **[confirmed (QA, Nov 2 2026; header corrected Nov 2).]** open, an idea for the design pass.
    A player asked for ZeD to be modular (to use only some of it). The director: "instead of doing a modular release,
    just allow our mod to step aside." What exists: every added feature can be switched off (item 18, the Additions
    presets), and ZeD steps aside by itself for one mod today (Immersive Moodles, item 53: while that mod draws the
    moodles, ZeD places none). What does not: ZeD's own screens (the main menu, the Character and World windows, the
    watch, belt, dashboard, moodle placing, the item card) cannot be handed back to the game. To settle with the
    director: whether stepping aside is the player's switch per screen in ZeD setup, automatic when another mod owns
    that screen (as for Immersive Moodles), or both; and which screens come first. One upload either way.
    The comment (LZV-R5, Workshop, Nov 2 2026): "Just one suggestion; Could be a modular selection? Maybe desable the hot
    bar but keep inventory and cars ui, etc." So the ask is per screen: the belt off (the game's hotbar back), the
    windows and the dashboard kept. Build's note: each ZeD screen already has its own hand-back step, the one safe mode
    runs (ZeD.Safe.register: the belt gives back the game's hotbar, the watch the game's clock, the moodles the game's
    column, and so on); a per-screen switch in ZeD setup would run that one screen's step and leave the rest, so the
    work is mostly the switches and their words, not new hand-backs. Reply to LZV-R5 waits until it ships.
    **The director, Nov 2 2026: seven switches ("I'm okay with that"); built (build, Nov 2), QA to confirm, the last
    code for t16.** ZeD setup has a ZeD screens group: Inventory windows, Belt, Watch, Dashboard, Moodle placing, Quick
    wheels, Character info, each a checkbox, On (ZeD's) by default; Off hands that one screen back to the game's own,
    the step safe mode takes for all of them. SafeMode.lua: ZeD.Safe.on(name) is true while safe mode holds or that
    screen is switched off; each hook follows its own switch (sync keeps a per-screen state); every check in the
    seven screens' files names its screen (35 lines). Not additions: the presets leave them alone. QA: each switch off
    and on in game (the game's own screen comes back at once and ZeD's goes; on again, ZeD's returns), two off
    together, safe mode on with switches mixed (everything the game's), and a restart keeps the picks. If Inventory
    windows off shows a fault that is not a quick fix, its row is hidden for t16 rather than fixed late.
    **Moved under Safe mode (the director, Nov 2 2026: "put the switches in the safe mode area. So they read more like,
    yeah, you can turn it off. But why would you want to? In safety").** The seven rows sit in Troubleshooting right
    under Safe mode and read as it does: ticked is the game's own, unticked (the default) is ZeD's. Names "Safe mode:
    belt" and so on, each with a line under it ("The game's own hotbar"). The ZeD screens group is gone.
    **QA, Nov 2 2026: confirmed at d751c3f (2026-11-02_pl55_screens_4k.md, 77 / 79, zedqa_screens.lua; pictures
    qa/archive/Nov2_t16/screens_six.png).** Each of the seven switches ticked: ZeD.Safe.on(name) true and every other screen stays
    ZeD's; the belt gives the game's hotbar back (the picture shows it), the watch the game's clock (y 10, visible), the
    moodles the game's column, the windows close; unticked, each is ZeD's again (the clock parked at y -4000). The console
    says "[ZeD] Screens: <name> handed back to the game" and "is ZeD's again" for all seven. Belt and watch ticked together:
    both the game's. Safe mode on over them: every screen the game's; off again: belt and watch stay the game's (their
    ticks), moodles and windows ZeD's. The ticks are saved: ModOptions.ini holds screenBelt|2 and screenWatch|2. The two
    FAILs are the test's (it reopened ZeD's windows in the same tick the switch went off; the switch is read every half
    second; the later step reopened them fine). Not covered: the game's own inventory windows opened by the I key with
    the windows switch on, the dashboard (no car in the test), the quick wheels and the game's character info by their
    keys; those three were checked by their switch state and console lines only.
56. **A simple belt (the director, Nov 2 2026: "I want to add simple belt for T16").** **[confirmed (QA, Nov 2 2026; header corrected Nov 2).]** Behind the Workshop ask to turn the belt
    off (item 55): give it a simple form, as ZeD already pairs a full and a simple version (the progress bar; the context
    menu strip and the classic menu): one for immersion, one plain. Options and a mockup for the director first.
    **Built (build, Nov 2 2026), QA to confirm.** ZeD setup's HUD group has "Belt: Full | Simple" beside the action
    bar (Full the default). Simple keeps everything the belt does (both hands, every slot in key order, the ammo tab,
    the wrist watch, the Messages note, drag in and out, keys, the controller) and drops the decoration: no leather
    strap, no buckle, the slots evenly spaced (6 units) after the hands, the belt centred on its own width. A change
    applies at once (the layout cache follows the option). QA: Full and Simple at 4K and on the Deck, with 0, 1, 4 and
    the most slots; a gun (the ammo tab), a worn watch on each wrist, the Messages note; drag an item onto a slot and
    off; the number keys; the controller's belt focus; moodles placed at the bottom sit above it.
    **QA, Nov 2 2026: confirmed at 361d0b6 (2026-11-02_pl56_belt_4k.md and _deck.md, 16 / 17 each,
    zedqa_simple_belt.lua; pictures qa/archive/Nov2_t16/simple_belt_rows.png).** Full: strap and buckle. Simple at 4K and on the
    Deck: no strap, buckle, runs or closure; both hands; all 3 slots in key order, 6 units apart, the belt centred
    (4K 1692 + 457 wide, Deck 542 + 197); a pistol in hand shows the ammo tab; a watch on the left and on the right
    wrist shows on the belt; a knife goes onto free slot 2 and off again (B.attach / B.detach, the drag's calls) and slot
    2's key puts it in hand; moodles at Bottom sit above the belt (4K bottom 2013 < 2034; Deck 737 < 746). The one FAIL is
    the test's: the Messages lamp shows only with messages, Full has none either. Not covered: slot counts other than 3
    (0, 1, 4, the most), a real mouse drag, the controller's belt focus under Simple.

## Beta (0.3.0-beta1)

The director, Nov 2 2026 (docs/specs/BETA_DECISIONS.md, from the Cowork session; the questions in
docs/handoffs/HANDOFF_cowork_beta_20261102.md): the build after t16 is the beta. Every item below is chosen. Each carries its
own check, and nothing is done until QA confirms it in the game. QA works in two passes: after each build, only what
that build changed plus the five-minute release check; before a release, the full checklist (rewritten for the beta,
item 74, reviewed by the director first). Regular testing runs at one resolution (4K); Deck and 720p only where an
item says so.

57. **The beta's name, page and thumbnail (the director, Nov 2 2026).** chosen.
    - The version is 0.3.0-beta1 (1.0 is the release). It is the same Workshop item (3824968485), retitled from
      "ZeD-GUI [TEST BUILD]" to "ZeD-GUI [BETA]", and it stays public.
    - A Known issues section sits front and centre on the beta's description. The Hair and beard error with the
      eight-mod set is listed if it is still unsolved (item 68).
    - Thumbnail: find why ours shows a margin and make it fill the whole square. The beta swaps the test build's red
      border and strip for yellow. Red is a test build, yellow the beta, green the release.
    - **Check (QA, at staging):** the staged mod.info reads 0.3.0-beta1; workshop.txt's title reads "ZeD-GUI
      [BETA]"; the description opens with Known issues; preview.png is 256 x 256 with no margin and yellow trim.
    **Thumbnail (build, Nov 2 2026 evening).**
    - The director: "change our preview thumbnail to the bitchin' ZNIX programs book with the ZGUI ... this would
      never be featured in a magazine like that", and "make this clear that this is a total UI rebuild ... a
      complete UI for Project Zomboid". The old monitor picture "doesn't look like our interface at all".
    - Built (759bb9e, 0cdfcbb): ZeDUI/workshop/gallery/thumb_px.py cuts the title card's book (cover_px.py) to 256 x
      256 at 1x. The cover's bullets now read THE WHOLE UI REBUILT | FOR PROJECT ZOMBOID B42 | PAD AND MOUSE. Its
      monitor shows ZeD as it plays: two dark windows with accent tab strips over grey ground, the character and the
      belt with the green ring. The title card (znix_01_cover.png) is redrawn with the same changes; the gallery's
      00_cover on Steam is still the old one until QA replaces it.
    - Two marks to choose from (thumb_compare_beta.png): a yellow BETA strip across the foot (thumb_256_beta.png),
      or a yellow BETA price sticker on the cover (thumb_256_beta_sticker.png). **The director, Nov 2 2026: "the yellow
      strip at the bottom."** thumb_256_beta.png is now ZeDUI/tools/release/preview.png (staging's default), and QA
      replaces the gallery's 00_cover on Steam with the redrawn title card.
    - The margin, found: Steam's item page asks for the preview at 268 x 268 in letterbox mode with a black fill
      (`?imw=268&imh=268&ima=fit&impolicy=Letterbox&imcolor=%23000000`), and the game's uploader insists on exactly
      256 x 256 ("The preview.png file must be exactly 256x256 pixels in size"), so Steam pads every side with 6 px of
      black. It can't be filled from the game. The book's dark desk edges blend with that black; the old cream
      magazine made it stand out.
58. **UI scale: the 0.5 step is still offered (the director, Nov 2: keep the 0.75 cap on the Deck and at 720p; 0.5 was
    dropped because it did not look right; bring it back after the beta).** chosen.
    - Build found it is not gone: ZeD setup's scale list still holds 0.5x (Settings.lua scaleKeys).
    - Fix: 0.5x is not offered in the beta (the slider, the Mods page's drop-down and the controller's ZeD wheel).
      A saved 0.5 draws at 0.75 and reads "0.5x (0.75x here)", as a capped step does. The saved position is kept,
      because combos save by position.
    - **Check (QA, 4K):** no 0.5 step can be picked by mouse or pad; a saved 0.5 draws 0.75 and reads as said.
    **QA, Nov 2 2026, at 4K (zedqa_beta_ig.lua in game, zedqa_menu_beta.lua at the main menu): confirmed but one
    readout.** ZeD setup's slider: Left presses reach Auto; A on Auto steps to 0.75x; Left from 0.75x goes back to Auto
    past 0.5x; Right from Auto lands on 0.75x. The 0.5x step stays in the list (saves keep their place). In game the
    scale wheel reads Auto, 0.75x, 1x, 1.25x, 1.5x, 1.75x, 2x (no 0.5x); with 0.5 saved it draws at 0.75 and the wheel
    shows 0.5x dimmed, "Not offered in this build: it draws at 0.75x.", no pick. **The readout:** at the main menu a
    saved 0.5 reads "0.5x (1x here)", not "0.5x (0.75x here)" (shot mbt_scale_05_saved): scaleReadout prints the main
    menu's own root (1 there), while the game draws it at 0.75. For build: say 0.75x for a retired step, or the game's
    scale.
    **QA, Nov 2 2026, after Build's readout fix: confirmed (2026-11-02_beta_menu_4k_b.md, 11 / 11).** With 0.5 saved
    the main menu row reads "0.5x (0.75x here)".
59. **Every dimmed row loses its hover highlight (the director, Nov 2: "Yes").** chosen. Item 20's rule now covers
    the game's own greyed-out settings too: the ones that do nothing while ZeD runs.
    - **Check (QA, 4K, real mouse):** a greyed game setting and the dimmed Restock row light up for neither the
      mouse nor the pad; the help line still says why.
    **QA, Nov 2 2026: confirmed at 4K for the game's do-nothing settings (zedqa_menu_beta.lua).** The pointer held over
    "Cycle Container Key" (Controls, a game setting that does nothing with ZeD) gives it no hover wash (MM.rowLook's hot
    argument false for that row) and it is not a controller stop; a live row on the same page under the pointer does
    take the wash (the check sees one). Picture mbt_dim_moot_hover for the help line. Not covered yet: the Restock row
    with Loadouts off and a greyed Sandbox option.
60. **Simple versions of every immersive surface (the director, Nov 2: "the beta release is gonna have our vision
    and then a more simplified vision").** chosen.
    - The machines' simple cards from item 17 are in the beta: radios, TVs, walkie-talkies, ham sets, ovens,
      microwaves, the fryer, the grill and generators.
    - Build also lists every other place ZeD shows something in a more immersive or graphic way and proposes a
      simple version for each.
    - Build brings the layout rules and that list to the director before building anything.
    - **Check (QA, after it is built):** the ZeD setup switch flips every listed surface between its two forms, live;
      each simple card does everything its face does, with the mouse and the pad.
    **Proposal and answers (docs/plans/SIMPLE_VERSIONS_PROPOSAL.md; the director, Nov 2 2026: "the rules are right.
    Watch and dashboard go into the beta. Fictional pieces stay simple"):** the six rules stand (nothing lost, ZeD's
    plain parts, one device-card layout, the pad in the face's order, one "Look" group in ZeD setup with a Full /
    Simple row per family and Vanilla Access picking Simple, Full the default). In the beta: group A, the devices
    (radios and TVs, walkies and ham sets, the car radio, ovens / microwaves / fryer, the grill, generators, washers
    and dryers), and group B, the watch and the dashboard with the taxi meter and the siren. Group C keeps its plain
    way in; group D (ID card, notebook paper, balloons, the main menu desk, sleep clock, fishing reel, death alert,
    seat chooser, map pins, the Messages note) stays as it is, with no simple version (build's reading of "stay
    simple"). First: the radio's simple card as a picture for the director, then the rest in that layout.
    **QA, Nov 2 2026: ZeD setup's "Full or simple" group confirmed (zedqa_menu_forms.lua, main menu, 10 / 10).** Right
    after Look; Belt, Action bar, Context menu, Equip view, Devices, Watch, Dashboard in that order; no other group
    shows them; Vanilla Access sets Devices, Watch and Dashboard to Simple, Vanilla Plus to Full; each of the three
    picked by hand makes the Preset read Custom; Discard put everything back.
    **QA, Nov 2 2026: the Simple watch at 4K (zedqa_simple_watch.lua, 20 / 23; pictures for the director in
    qa/archive/Nov2_beta/pl60_simple_watch.png).** Worn, the corner box: the time large with seconds, "WE 21", 79°F, Speed x1,
    Alarm off; Pause / Start pauses and runs the game, Speed steps x2 and x3, Alarm sets and clears the alarm (Alarm
    15:00 with the dot). No watch: Game speed with Pause, x1, x2, x3, each setting the speed. On the belt: the plain
    time box, and the plain watch pops above it. Full brings the watch's art back at once. + and - follow the watch's
    rules (+ with the alarm off arms it at 0:00; - from 0 turns it off). **Three faults, sent to build:** (1) in set
    mode "On/off" leaves set mode instead of switching the alarm (it sends the watch's alarm press, the back press in
    set mode); (2) the buttons' words run past their buttons at 4K ("Pause", "Speed", "Alarm", "On/off"); (3) the set
    mode's help line "Set the alarm hour with ..." runs out of the box (not wrapped).
    **QA, Nov 2 2026, after cb8447cc: the three watch faults are fixed (23 / 23 at 4K and 23 / 23 on the Deck with
    Large text; 2026-11-02_pl60_watch_4k_b.md, _800L.md; the director's picture retaken,
    qa/archive/Nov2_beta/pl60_simple_watch.png).** Every button holds its word (4K box 476 x 212, set mode 518 x 176; Deck
    Large 234 x 103); the set mode's help line wraps in F2 inside the box; On/off ("alarmtoggle") switches the alarm
    and stays in set mode, Done leaves. Note for build: on the Deck the corner box sits over the World window's
    top-right corner (its tab strip's edge).
    **QA, Nov 2 2026: the plain device cards at 4K (zedqa_plain_cards.lua through pl60_plain_run.ps1, 35 / 36; pictures
    for the director in qa/archive/Nov2_beta/pl60_plain_cards.png).** Black radio, red radio, Tactical walkie in the hand: the
    plain card drawn; power switch; the volume stepper's right half raises, left half lowers; the wheel over the
    frequency turns it and a fast spin goes further (2400 against 200 a notch; once in five runs it did not speed up);
    a held preset (right-click) stores and the key recalls; battery and headphones keys queue the game's action; the
    disc key opens the disc list; Play plays a disc put in; MEM pressed stores and held opens the naming box; the
    controller starts on power and the footer is the card's last stop; Devices back to Full gives the face back at
    once. Notes: at 4K the Character window's opening height is shorter than a radio's card (789 in a 585 view), so
    the card scrolls; the test grows the window. The TV and the army ham pictures come from the radio and two-way
    tests run on Simple (the TV is off the air on the QA save's day 6: snow, no programme; the ham was off). **For
    build:** (1) Stop: a second Play press leaves the disc playing; the game's own StopPlayMedia() also leaves
    isPlayingMedia() true straight after, so it is the shared play/stop or the game, not the plain card (no face
    test ever checked Stop); (2) the black radio on NNR Radio reads "Signal None"; (3) the red radio's disc time reads
    0:00 while it plays. Still to do: the Deck pass with Large text, and a TV with a programme on (needs an earlier
    day).
    **QA, Nov 2 2026, after build's radio fixes: all 36 pass at 4K (2026-11-02_pl60_plain_4k_b.md).** Stop stops the
    disc (read through ZeD's own O.playingNow; the game's isPlayingMedia lags by design); the black radio on 98.0 NNR
    reads "Signal Poor", not None; the disc's time runs (0:06 five seconds in). Not yet checked: Stop while the game is
    paused. The fast wheel spin missed its speed-up in two of about seven runs (black radio): intermittent, sent to
    build.
    **QA, Nov 2 2026, after the speed-up fix: 36 / 36 (2026-11-02_recheck_60_77_4k_b.md).** Twelve quick notches after a
    pause give 6400 against 200 a notch: the speed-up starts at the 8th notch (7 at 1x, 5 at 5x), one notch sooner than
    build described; told build.
    **QA, Nov 2 2026: the Simple dashboard on every design at 4K (dash19 with Dashboard on Simple,
    2026-11-02_pl60_dash_4k.md; pictures for the director qa/archive/Nov2_beta/pl60_simple_dash.png).** All 19 cars draw the
    plain strip (1400 x 430 to 483 at 4K, bottom centre): Speed, RPM, Fuel, Volts, Temperature, Oil, Gear, Odometer,
    Clock, Climate; the lamps as status dots; Car, Climate and Radio rows of buttons with the radio's presets; the taxi
    adds Fare, Extras and Meter; the police car Lightbar and Siren. The police car and the Primani did not start in
    this run (the strip read Ignition: Start); the clicks, the meter, the siren card, the pad, a passenger and safe
    mode are still to be checked.
    **QA, Nov 2 2026: the plain appliance, machine-plate and laundry cards (Devices on Simple; zedqa_appliances 22 / 22,
    zedqa_plates_336 and zedqa_laundry run on Simple, 2026-11-02_pl60_devices2_4k.md).** The plain oven card: the
    temperature and timer readouts, the number keys, Bake, Timer, Broil; the plain washer: its cycle (Wash), power,
    "On the water pipes", Inside with Open; no game errors in the run. The face-only checks (face size, zoom, the
    water meter's art) fail there by design. Item 76: seated in a pickup, every World strip button (both seats, the
    glove box, the ground) has the game's own picture; none needed the box (2026-11-02_pl76_strips_4k.md).
    **QA, Nov 2 2026: the car radio on Simple at 4K (pl60_carradio.txt, 4 / 4 PASS; 2026-11-02_pl60_carradio_4k.md).**
    The plain ValuTech card over the dash: frequency and station name, Power, Volume, Seek, Mute, the six presets with
    their names, Frequency, Signal; power, a stored preset (STORE 4) and the ValuTech, makeshift, ham and army sets all
    fit and report. The old CD step made its own disc, which the radio does not count ("No CDs on you"), so insert,
    play and eject did not run here; the plain cards test already plays and stops the character's own CD. No game
    errors from ZeD (the two "Vehicles.Init.Radio" lines are the game's own).
61. **Closed: the read of Dec 23 2026 found nothing left to build.** **The Vehicle tab on small screens (the director, Nov 2: undecided, must be decided before the beta).** Was: open.
    - Beside the car figure, Type, Distance and Key show only their labels at small sizes.
    - **QA first:** one small-screen screenshot of the Vehicle tab with the hood open (1280x720 or the Deck,
      Normal text). The director picks the fix from it.
    **QA, Nov 2 2026 (6515c6e, qa/archive/Nov2_beta/pl61_*):** at 720 Normal, 720 Large and the Deck Large, UI scale Auto,
    Type, Distance and Key show their values ("Standard", "3 tiles", "On you"); the labels-only look came at UI scale
    2.0, item 35's stress setting. The tight spot at 720 is the parts list under the figure: with the hood open only
    "Under Hood (4)" shows above Close Hood. QA told the director that "leave it" now matches what a player sees.
    - **QA, Nov 2 2026: the pictures are in (zedqa_vehicle_small.lua; qa/archive/Nov2_beta/pl61_*; reports
      2026-11-02_pl61_vehicle_720.md, _720L.md, _800L.md).** At 1280x720 Normal, 1280x720 Large and the Deck (1280x800)
      Large, UI scale Auto, both windows open: before the hood is opened, Type, Distance and Key each show their value
      ("Standard", "3 tiles", "On you"); with the hood open the summary (Engine, Quality, Loudness, Weight, Fuel,
      Battery, Key) shows every value. The labels-only look was seen Oct 31 at UI scale 2.0 (item 35's stress
      setting) and at the Deck before the scale cap; at today's real settings it does not happen. What is tight at
      720 is the parts list under the figure: with the hood open one heading row ("Under Hood (4)") shows before the
      Close Hood button, the rest by scrolling. For the director: (c) "leave it" now matches what a player sees.
62. **Machine translations for every language the game supports (the director, Nov 2).** chosen; replaces item 51.
    - AI drafts ship inside the mod. Each is labelled as a machine translation in the language list.
    - Order: Turkish, Simplified Chinese and Brazilian Portuguese first. Russian, Ukrainian, Latin American
      Spanish, Chinese and Japanese are the next big audiences, then the rest.
    - A plain post says these are machine translations and that ZeD wants players to check and correct them before
      the release. One discussion thread collects corrections. Steam comments cap near 8,000 characters, so
      translations never go in comments.
    - **Check (QA, 4K):** each drafted language loads with no missing keys (the i18n guard); its label shows in the
      language list; the Turkish capitals Ş, Ğ and İ and the Chinese faces draw whole on ZeD's text and pixel faces.
    **Built (build, Nov 2 2026):** ZeDUI/tools/i18n/mt.py splits the English with each phrase's context and length,
    checks a draft (placeholders, %%, markup) and merges it. Turkish (TR), Simplified Chinese (CN) and Brazilian
    Portuguese (PTBR) drafts are in Translate/<code>/ (UI, Sandbox, ItemName; every key, 0 check errors; commits
    2d1bc44, 10150ed, 7dd3d7f). ZeD.MACHINE_LANGS in shared/ZeD/Tr.lua marks them, and ZeD's Options language list
    draws "(machine translation, ZeD-GUI)" after their names (the option text stays the game's). Still to do: the other
    24 languages, the plain post asking players to check them, and the corrections thread. Unsure choices the drafts
    flagged (for a checker): Loadouts / Outfits / Restock / Unpack have no game word in any of the three; TR "Etüt" for
    Survey, PTBR "Kits" / "Trajes", CN 配装 / 穿搭.
    **QA, Nov 2 2026: TR, CN and PTBR in game at 4K (lang_run.ps1; 2026-11-02_pl62_lang_TR.md, _CN.md, _PTBR.md; 5 / 5
    each).** The game in each language: the list names it a ZeD machine draft (Türkçe and the others); every ZeD key
    has text (0 with none, 4255 to 4256 keys); the windows, Health, Skills, the belt and the watch draw in the
    language (Turkish İ, ı, Ş, Ç in the windows; the watch's weekday "ÇA" in its LCD letters). These runs started just
    before f37b8b01 (the 141 newest phrases), so 71 to 78 newest keys still read English here; the full pass reruns
    all three on the frozen code. Note: the hand circles' Turkish labels are cut short ("İkincil Do.", "Birincil
    Dona."). Offline: every %1..%4 placeholder matches English in all three.
    **QA, Nov 2 2026: the gallery for 0.3.0-beta1, in Screenshots/gallery_t14 (the old copies in _before_beta).** At 4K:
    the laundry trio indoors (59), the messages toast and radio window (34), the two-way radio pages (37, retaken with
    the debug console hidden: gallery_console_off.lua), and eight new pages: gb_cmap_window, gb_bugreport_wheel,
    gb_bugreport_dialog, gb_simple_watch, gb_simple_belt, gb_plain_radio, gb_forms_setup, gb_plain_dash
    (2026-11-02_gallery_beta_4k.md, _gallery_tw_retake_4k.md). The main menu (gallery_menus_run.ps1, every script
    DONE, everything put back): desk_02, desk_04, desk_05 (46/47) and mm4_01, mm4_02 (48). The one FAIL in the
    first run was the test's own tidy-up asking a washer for radio data (guarded now); its pictures were fine.
    **QA, Nov 3 2026: the first new drafts in game at 4K (lang_run.ps1, now taking every game language; reports
    2026-11-03_pl62_lang_RU/UA/JP/KO/CH/PT/ES.md): all 5 PASS in each.** Each is named a ZeD machine draft in the list,
    every key has text, 6 to 20 lines the same as English (units, button letters, the mod's name). Russian and Ukrainian
    draw in the pixel capitals (action bar ЕДА / ЯБЛОКО, ХАРЧУВАННЯ / ЯБЛУКО; Є, І, Ї and Ґ did not come up in the
    pictures); Korean, Japanese and Traditional Chinese windows draw whole in the game's fonts, and the action bar falls
    back to the regular face as planned. The first Japanese run showed one key with no text: it ran while the Fable
    proofread was being written into the shared checkout; rerun on 9f475791, 5 / 5 (zedqa_lang.lua now names any key
    with no text). RU and UA ran before their proofreads (28a3e944, 83e668e0), which change words only.
    Found: UI_ZeD_MainMenu_Clock12 (021f78b9) is in EN, CN, CH, JP and KO only, so 14 languages show the English time
    pattern; the Spain Spanish off-hand label is cut to "Secundari." (as PTBR's was before "Secund."); in the 5-row
    pixel face Ã reads as a plain A (the tilde merges with the apex: PT and PTBR "MAÇA" for Maçã).
    Build answered (1c3d7e04): the 12-hour clock stays in every language (the 1993 desk's way; a native checker can ask
    for 24-hour); the hand circles now read "Secund." (ES, AR, ES_MX, ES_CL, CA) and "Princip." / "Second." (FR, IT).
    **QA, Nov 3 2026: TH, FR, DE, IT, CA, ES_MX, AR, ES_CL in game at 4K, all 5 PASS each**
    (2026-11-03_pl62_lang_*.md; every key has text, 12 to 28 the same as English). Thai draws in the windows and falls
    back to the regular face on the action bar. Offline, every capital the action-bar lines use in every Latin and
    Cyrillic language (É, Ä, Ö, Ü, Ç, Ñ, À, Ì, l·l, the Cyrillic set) is in both pixel sizes; CJK and Thai have none
    by design (they fall back). Found: the German off-hand circle reads "Nebenhan." (Nebenhand, 9 letters, does not fit
    the smaller off-hand circle; the 9-letter limit holds for the main hand only).
    - **Open (low priority, off the beta path): accented pixel capitals read poorly.** In the 5-row face Ã and Â read as
      a plain A (PT and PTBR "MAÇA" for Maçã, RO "MANCAT" for Mâncat); in the 7-row face the base letter shrinks to make
      room for the accent, so Ö, Í and É read as small letters beside full capitals (FI "SYöMINEN", CS "JEDENí", HU
      "EVéS"). A tweak to ZeDUI/tools/i18n/pixel_glyphs_gen.py; likely Õ, Ñ and the rest of the accented set too.
      **Built (build, Nov 3 2026, 0e8cfcaf): a "57t" face with tall accented capitals for the action bar's first line
      only** (the mark in two rows above the line, a cedilla one row below). **QA, Nov 3 2026: FI, CS, HU, RO rerun at
      4K, 5 / 5 each: SYÖMINEN, JEDENÍ, EVÉS, MÂNCAT read as full capitals, the marks inside the box**
      (2026-11-03_pl62_lang_*_accents.md; picture ZeDUI/qa/review_20261103/action_bar_accents.png). Still open: the
      second line (the item name: RO MĂR, PT MAÇÃ) has one free row, so tall marks there need the action bar 2 px
      taller in every language: the director's call.
      **The director, Nov 3 2026: "Yes, 2 px taller."** Build makes the action bar 2 px taller in every language so the
      second line takes the tall accented capitals too; QA checks it at 4K (PT, RO, DE, EN, and the Simple bar).
      **Built (build, d6f38241): line 2 in "35t", the bar 2 units lower, the box 24 + bar, the bubble 36.** **QA, Nov 3
      2026: PT, RO, DE and EN at 4K** (2026-11-03_pl62_lang_*_taller.md; picture review_20261103/action_bar_taller.png;
      EN's language checks fail by design, it is not a draft). PT reads MAÇÃ whole; DE APFEL and EN APPLE sit with the
      extra row between the lines; the bar clears line 2. Found: RO MĂR reads as MÄR, because the small face's breve is
      the same "101" row as the umlaut dots, which to a Romanian reader is the wrong letter. Not seen: the thought bubble
      (the run uses the plain box) and the Simple bar (its own size, unchanged).
      **QA, Nov 3 2026: the breve fix (a072865c) and the thought bubble at 4K, RO, PT, DE, EN**
      (2026-11-03_pl62_lang_*_bubble.md; picture review_20261103/action_bar_bubble.png). (Correction: the earlier runs did
      show the thought bubble, Verbose being the default; the crops cut its tail.) The bubble is the same in all four: its
      height, the trail of dots and its gap to the head; line 1's marks (MÂNCAT) stay clear of its top edge. RO MĂR now
      reads as Ă (a U one row up, a clear row under line 1). Note: PT Ã's tilde in the small tall face is a flat bar, so
      it reads closer to a macron (Ā) than a wave; readable in context.
      Build (db3512d9): a 3-wide two-row tilde draws as a slash (Ã would read as Á), so Ã and Õ keep the one-row bar;
      Ñ, 4 wide, gets a two-row wave. Not run (no Spanish word with Ñ in the check); closed.
    **Built (build, Nov 3 2026): the other 24 languages drafted (Sonnet), JP/KO/TH/CH/RU/UA proofread (Fable), all in
    ZeD.MACHINE_LANGS; notes for checkers in ZeDUI/i18n/mt_notes/; the main-menu clock is a translatable pattern
    (UI_ZeD_MainMenu_Clock12).** Not in the uploaded beta; ships with the next build. Hand-circle labels fit (off hand 8
    letters: Nebenh., Secund., Másodl.; 958488c3).
    **QA, Nov 3 2026: NL, DA, NO, ID, PL, FI, CS, RO, HU in game at 4K, all 5 PASS each; DE rerun on 958488c3 reads
    "Nebenh."** (2026-11-03_pl62_lang_*.md). All 27 of the game's languages now pass the language check. Norwegian's
    setup script was logged DONE but the runner read the line torn (a TIMEOUT for the prelude only; its checks ran).
    Danish and Norwegian "Sekundær" fills the off-hand circle edge to edge (fits, tight). The Translations thread's 24
    "translate" replies wait for the next upload before they become "check the machine draft" (the beta has none).
63. **Ente's Auto Sorter (the director, Nov 2).** chosen. A note in the Compatibility thread: its button bar sits over
    ZeD's belt, so drag its bar aside. It is not popular enough to special-case. QA adds the line at the next thread
    edit.
64. **This Is Your Life (the director, Nov 2).** open. Build takes a short read of what it adds: hometown postcards,
    Origin Traits and scripted starts, all switchable in sandbox. It reports to the director, who decides.
    **Read (build, Nov 2 2026): ZeDUI/workshop/TIYL_read_20261102.md.** Workshop 3773911887. It overrides the game's
    creator screens in place (TIYLFlow.lua: SandboxOptionsScreen, CharacterCreationProfession, CharacterCreationMain and
    MapSpawnSelect setVisible at class level; TIYLAppearanceSkin replaces CharacterCreationMain's prerender) and adds
    its own postcard and map-board panels, so under ZeD's Spawn, Occupation and Looks windows nothing of it shows and no
    origin is set. Support option (a), about a day: a ZeD hometown picker over `TIYL.Origins` that calls
    `TIYL.Flow.completeOrigin(id)` after Spawn; the in-game parts (origin trait, map reveal, journal, milestones) then
    run as written. The poster stories hand out a weapon, food and in two a repaired car (`addVehicle` + "repair"),
    against the standing rules unless the director says otherwise. Untested: whether ZeD's Spawn window lists its
    hidden "This Is Your Life" region. Waiting: the director's pick, (a) support the hometowns or (b) leave it.
    **Chosen (the director, Nov 2 2026): support it, scripted starts and poster stories included.** "Adding a car at
    the start, that's not really cheating. That's just a backstory or a scenario. What I think of as cheating is like
    spawners." Build: a ZeD hometown picker (the 11 towns with their origin trait and blurb) that hands the pick to the
    mod (`TIYL.Flow.completeOrigin`), the partner start passed through, and the poster stories as a second picker
    (`TIYL.Flow.completePosterStory`); ZeD keeps its own Occupation, Traits and Looks pages. Build brings the pickers'
    layout to the director first. **Check (QA, 4K, the mod on):** a new game through ZeD's creator with a hometown
    spawns there with its origin trait and map reveal; a poster story starts as the mod writes it; with the mod off,
    nothing of it shows; multiplayer is a separate pass.
    **Built (build, Nov 2 2026, feda927; the director: "go with your plan"):** ModSupport/ThisIsYourLife.lua. The mod's
    hidden town "This Is Your Life" stays in ZeD's Spawn list, described; its Next opens the Hometown page
    (ZeD_MMHometown, ZeD's Spawn window subclassed: the 11 hometowns with the origin trait under each blurb, Knox Country
    as Random, then the five poster stories, single player only; the map frames each town's houses and plays its town
    video). Next selects the mod's region and calls TIYL.Flow.completeOrigin / completePosterStory, then vanilla's
    clickNext. A hometown carries on through ZeD's Sandbox, Occupation, Traits and Looks; as Occupation comes up the pick
    is handed over again (the partner start ticked in Sandbox counts). A story lets the mod's own occupation and looks
    screens run (MM.redirectPass, a new hook in MM.redirect): they fill in the name, job and look and press Play. Back
    drops the pick (TIYL.Flow.abandon); any other town drops it too. Not tried in the game yet.
65. **ZeD's version in About (the director, Nov 2: "Yes").** chosen. The desk's About adds a ZeD-GUI row beside the
    game's build, read from ZeD's own mod.info.
    - **Check (QA, 4K):** About reads ZeD-GUI with the staged version and Game with the game's build.
    **QA, Nov 2 2026: confirmed at 4K (zedqa_menu_beta.lua, main menu, ZeD only).** The ZeD menu's About lists
    "ZeD-GUI 0.1.1242300k" above "Game Build 42.22.0" (shot mbt_about); MM.zedVersion equals mod.info's modversion. The
    staged copy's stamped version is checked at the next staging.
66. **Bug reports in two presses (the director, Nov 2).** chosen.
    - Error capture exists: Messages files each mod's errors (12 kept per mod) and has "Copy for a bug report" per
      source.
    - Still to build:
      - Every error gets its own copy.
      - Every copied report starts with ZeD's version, the game's build and the mod list, ready to paste into a
        Workshop thread or a paste site.
      - A Bug report entry in the ZeD menu, where the style options are, copies every error with that header. It
        then says the errors are copied and can be pasted into a Workshop thread or sent to Hermit. No digging
        through files or the console.
    - **Check (QA, 4K):** force an error from a test mod; Messages files it; each copy and the menu's Bug report put
      the expected text on the clipboard (read back); with no errors, Bug report says so.
    **QA, Nov 2 2026 (zedqa_beta_ig.lua, 4K):** confirmed but one fault: the older error's Copy carried the newer
    error's separator and "attempted index" head. Cause: the game writes each error as a separator with its message,
    then the Lua stack, then the exception entry, and readErrors added every non-exception entry to the last error.
    **fixed (build, Nov 2 2026):** a separator entry opens the next error; its head and stack wait and go in front of
    that error's exception. QA to re-check with two errors in a row. (The "at game start" tag on both cards is by
    design: it marks anything in the first real minute after the game loads.)
    **QA, Nov 2 2026, at 4K (zedqa_beta_ig.lua, 31 / 32): confirmed but one fault.** No errors: Bug report counts 0,
    says so, and copies the header plus "No errors were caught this session.". Two errors: the summary card's button is
    "Copy all for a bug report"; the error cards read "1 of 2 kept" then "2 of 2 kept", newest first, each with its own
    Copy; every copy starts "ZeD-GUI 0.1.1242300k | Project Zomboid 42.22.0 ...", "Mods on (1):", a mod a line; Copy
    all holds both; the wheel's Bug report counts 2 and says "2 errors are copied, with ZeD-GUI's version and your mod
    list. Paste them into a thread on ZeD-GUI's Workshop page, or send them to Hermit." (shot zqa_big_bugreport_two);
    the ZeD wheel has Bug report (bullhorn) right after Messages. **The fault:** the older error's Copy also carries the
    newer error's head (its separator lines and "attempted index: qaBetaErrorTwo of non-table: null"): M.readErrors adds
    every entry without "Exception" to the last error, and the game writes the next error's head before its exception
    entry. The newest card's copy is clean. Asked: both cards' heads read "at game start" for errors a minute into play.
    **QA, Nov 2 2026, after 30e99e8: the fault is fixed (2026-11-02_beta_ig_4k_b.md, 32 / 32).** Two errors in a row:
    the older card's Copy holds only its own error (its separator, "attempted index: qaBetaErrorOne ...", its
    java.lang.RuntimeException and stack); the newer error's head is no longer on it. Everything else as above.
67. **The controller map (the director, Nov 2: "has to have it").** chosen. The quick wheel's "Controller map"
    entry ("Coming later.") opens a page showing what each button does in ZeD.
    - Build brings its layout to the director first, and it covers both pad glyph sets.
    - **Layout approved (the director, Nov 2 2026: "The controller map layout is right"):** the gallery's chapter 42
      page brought into a ZeD window: the pixel pad (ZeDUI/workshop/controller_map/pixel_pad.py) with its callouts, the
      button table under it, drawn in the player's chosen button pictures.
    - **Check (QA, 4K):** the wheel opens it; B closes it and focus returns; every role on the page matches the
      gamepad spec; no "coming later" text is left anywhere in ZeD.
    **QA, Nov 2 2026: confirmed (zedqa_cmap.lua through cmap_run.ps1; 32 / 32 at 4K, 32 / 32 at the Deck Large,
    37 / 37 at 720 Large).** The wheel's entry runs the map (no "Coming later."). With Xbox, PlayStation, Deck,
    Nintendo and Off: the full card wide (840 at 4K, 414 at the small sizes), centred, 12 rows, each set's own button
    pictures in the table, Off's names in faint boxes. B, A, Escape and a real click on the close box each close it,
    and no controller focus is left on it. At 4K and at the Deck Large the body fits with no scroll; at 720 Large it
    runs 30 px past: it opens at the top, D-pad Down scrolls to the end and Up back, the wheel scrolls it, the footer
    offers "D-pad: Scroll". Notes sent to build: the window was see-through (build makes it solid); the pad art is
    the same Xbox-lettered pad in every set (by design; the director's call).
    **The director, Nov 2 2026, evening: the bumpers lengthened, straight.** From the director's two sketches: LB and
    RB run out straight until their outer ends meet the start of the curve of the pad's body (the second sketch: no
    bending down over the shoulders); the triggers (with their LT / RT labels) sit above them, nudged 3 art pixels in toward the middle (the director's third ask). The red "ZeD" on the pad is replaced by the computer's maker, the Kentucky Instruments mark (the state and
    "KI", as gen_desk.py draws it on the desk's computer), one art pixel per desk pixel, in the pad's dark trim colour
    (ZeDUI/tools/icons/pad_ki_logo.py; the director's fourth ask). Drawn by QA (ZeDUI/tools/icons/bumpers_long.py,
    from the original art: the bumper's own columns, LB's rounded light end moved out for LB, LB's shaded end with its
    outline and shadow for RB) into controller_map.png; before and after in qa/archive/Nov2_beta/pl67_bumpers_before_after.png.
68. **Hair and beard with the eight-mod set (the director, Nov 2: the beta can ship with it as a known issue; keep
    working on it).** Item 54 continues. If it is unsolved at staging, it goes on item 57's Known issues.
69. **Oct 30's band calls and the radio faces (the director, Nov 2).**
    - The four band calls are kept as built: Craft's Show pop-up, "Save loadout" and "Save outfit", no number beside
      Craft's amount, and an exercise you can't do stays listed with Start greyed and the reason shown. Closes
      item 21's open question.
    - The walkie-talkie and ham radio faces lose their printed foot (the brand and "2-WAY PORTABLE"); the brand is
      already on the graphic. chosen.
    - The Nov 1 About paragraph was the director's edit, and it is kept. Closes item 42's question.
    - **Check (QA, 4K):** the walkie and ham faces at the half and the full card show no printed foot and nothing
      else moved.
    **QA, Nov 2 2026: the radio faces confirmed at 4K (twoway.txt at e4e48d7, 192 / 192;
    qa/regression/2026-11-02_pl69_twoway_4k.md).** Every walkie and ham face is drawn with no printed foot (no brand
    bar, no "2-WAY PORTABLE"); each is still its own face, centred in its panel, the walkies on the half card where a
    width fits, the hams across the drawer, every control on the face, full view and the controller as before (shots
    zqa_tw_*).
70. **The release check and the staging step (beta definition, point 5).** chosen.
    - Release check: the five-minute check before every upload. Right-click opens the menu, both windows open, an
      item moves, the controller works, the watch reads the time.
    - Staging: stage_workshop.ps1 takes the version and writes that build's page text into workshop.txt by itself,
      so the t16 slip can't recur.
    - **Check (QA):** the release check runs and passes on the current build; a dry staging shows the version and the
      new page text.
    **Staging step built (build, Nov 2 2026).** stage_workshop.ps1 takes -Description (bbcode written into
    workshop.txt's description= lines, id, tags and visibility kept; refused past 8,000 - 58 characters; warned when it
    doesn't name -Version), -ChangeNote (written into Zomboid/Lua/ZeD_workshop.txt as the upload window reads it),
    -Title and -Preview. With -Version but no -Description or -ChangeNote it warns that the old text stays. Tested for
    real with the t16 files (lock set busy, files backed up): workshop.txt byte-identical, the change note round-trips;
    Contents removed and the files and lock put back after. The release check is still to build.
    **QA, Nov 2 2026: the five-minute release check is built and passes at 4K (16 / 16, about two minutes from launch
    to quit).** Run: `pwsh -File ZeDUI/tools/qa/release_check.ps1` (it starts release_check_mouse.ps1, runs
    release_check.txt through zedqa_run.ps1 at 4K, stops the helper, prints RESULT). zedqa_release_check.lua checks:
    1 both windows open by the inventory key's call; 2 a test item goes to the floor by the game's transfer, the World
    window lists it, it comes back and the Character window lists it; 4 the controller's focus on its row, A opens its
    card on the primary action (charItemCard:hverb_1), B goes back to the row; 3 a REAL right-click (the helper moves
    the desktop cursor to the row and presses the right button) opens the item menu, and the menu was made for that
    item; 5 a worn watch shows and its face reads the game's hour and minute. It uses the screen while it runs. Part
    of every per-build pass from now on.
    **QA, Nov 3 2026: the release check on the staged 0.3.0-beta1 copy (director: "do what's still open"). All 16 PASS**
    at 4K (ZeDUI/qa/regression/2026-11-03_rc_staged_release_check.md). The staged copy leaves out the QA bridge, so
    QABridge.lua was copied in for the run and taken out after; the staged folder's 4,363 files hash the same before
    and after. The runner refuses a staged copy as before; `release_check.ps1 -Staged` lets it run on one, and only
    while the bridge is in it.
    **QA, Nov 3 2026: the restaged 0.3.0-beta1 (f95db51f): the release check, all 16 PASS at 4K, plus Build's two**
    **changes.** The context menu: options with no icon show Qa, Op, Wx (a capital, then a small letter), drawn by
    ZeD, all 4 PASS (zedqa_ctx_letters.lua). Turkish not settled: names with letters past A-Z typed into the test
    script showed Ek and 0i, but the script file itself may be read in the wrong encoding, so this says nothing about
    the game's real Turkish text; no Turkish run was made. Build settled it from the game's code: Kahlua's %w is
    Java's isLowerCase / isUpperCase / isDigit, so Ç and İ survive the strip, and ZeD.upper handles the Turkish i. The Workshop page on ZeD-UI: the 512 x 512 picture, a green
    dot and "512 x 512: a size the game takes. It must stay under 1000 KB.", nothing blocking the upload, all 5 PASS
    (zedqa_ws_preview.lua through ws_preview_run.ps1; Upload never pressed). The change note box is off the form's
    first screen (the long note makes it tall; it shows once the form is scrolled), as designed. Bridge copied in for
    the runs and taken out; the staged folder's 4,363 files hash the same before and after. Pictures kept local
    (4K): ZeDUI/qa/regression/2026-11-03_rc2_shots.
71. **Loose ends from older notes (beta definition, point 8).** chosen; build looks at each, then QA checks what was
    fixed.
    - The oven's object card drawn behind its Craft tab (Oct 29-30 notes).
    - The oven tab at UI scale 0.5. This is moot once 0.5 goes (item 58); build checks that nothing else at small
      scales shares the cause.
    - The plate export shifting pixels on a re-run (a tool, not the mod).
    - Hair and beard: clicking a picked row should un-pick it, but it stays picked (ZeD_HairBeard.lua near line
      1656, `x and nil or y`). Found by build, Nov 2.
    - The ZeD style menu's hover flicker (item 7), cause unchecked.
    **QA, Nov 2 2026, Hair and beard's un-pick: confirmed at 4K (zedqa_beta_ig.lua).** A click picks a row, a second
    click on it un-picks it (sel nil), a third picks it again. At 4K the Hair and beard rows sit below the ID card in
    the Character window's opening size, so the click went through HB.onClick on a stand-in row zone.
72. **The t16 test gaps (beta definition, point 4).** QA.
    - The game's own inventory opened by its key with the Safe mode windows switch on; the dashboard, the quick
      wheels and the game's character info by their keys.
    - The Simple belt with 0, 1, 4 and the most slots, a real mouse drag and the controller.
    - The load order tools by hand (right-click menus, Ctrl and Shift-click, Page Up and Down, the pad on folder and
      separator rows, drag) and with 1,500 mods.
    - The marks with a container column (item 44's one-list rule).
73. **Fixes built but never confirmed (beta definition, point 2).** QA confirms or reopens each:
    - 1: right-click on an inventory row (the release check covers it).
    - 6: the item card's X.
    - 7: the window box and close box hover.
    - 26: a laundry card's first opening.
    - 28: the Craft amount box at its smallest, with a recipe whose most is 1 and one of 10 or more.
    - 29: Equip names at the half card.
    - 35: the one-column Skills grid, and a wide card keeping two.
    - 36: the portrait ID card, with a screenshot for the director, and the Maps ink in use.
    - 38: the controller stops while a drawer fills the window.
    - 42: the main menu's leave-with-changes question and the pad A on the Workshop form.
    - 43: a forage find staged east reads E.

    The small-screen ones (28, 29, 35, 36, 38) are checked at the Deck size: they exist only there.
    **QA, Nov 2 2026: the Deck pass at 1280x800 with Large text (pl73_deck.txt, 5 / 5 PASS;
    2026-11-02_pl73_deck_800L.md).** Every Character and World tab, the item cards, the object cards, the oven and
    radio cards and the five Journal pages: the two windows never overlap (Character ends at 636 or 640, World starts
    at 640 or 644); Skills opens by its button; the Equip names and the Skills grid fit.
74. **QA's checklist rewritten for the beta (the director, Nov 2).** QA.
    - QA rewrites items 4 to 16 and its regression list in the two-pass shape: a per-build pass of only what changed
      plus the release check, and a full pre-release checklist.
    - The director reviews the full checklist before testing starts, and both sessions refresh it after every build.
    **QA, Nov 2 2026: the draft is written for the director's review: docs/plans/QA_CHECKLIST_BETA.md.** Pass 1 after each
    build: the release check, the build's own checks, and the scripts that cover what changed (a table by area). Pass 2
    before a release: the release check, the full run at 4K, the simple versions, the old items 4 to 16 (each mapped
    to how it is checked now), small screens once, the main menu, the languages, the upload. Three checks are still to
    build (the disclosure walk, the button census, save and reload); QA builds them once the director approves.
    **The director, Nov 2 2026: approved ("thumbs up").** QA builds the three missing checks next (the disclosure walk,
    the button census, save and reload); both sessions refresh the list after every build.
    **QA, Nov 2-3 2026: the full pre-release pass (Pass 2) for 0.3.0-beta1, on the frozen code (b20818cb, then Build's
    two fixes from it: 4dbefe69 the Simple belt, 3abae4c1 the Portuguese hand label). Reports 2026-11-02_rc_*.**
    - A. The release check: 16 / 16 at 4K (2026-11-02_release_check.md); 16 / 16 at the Deck size (_rc_release_800).
    - B. The full run, all 99 scripts at 4K: 97 pass, 2 warn, 0 fail (_rc_full_4k). Both warnings as at t16 and
      test-side: wpt "hold A moved the hammer" (the test expects the old quick use); dke one car's key-start timing
      (race here, dart at t16). No ZeD errors in the log.
    - C. Everything on Simple (zedqa_all_simple.lua, simple_pass.txt; _rc_simple_4k): one finding, the Simple belt's
      slot 1 moved 32 px when the off hand filled; Build fixed it (4dbefe69) and hands_together now passes on Full and
      on Simple (_rc_belt_full, _rc_belt_simple). Test-side: the face-only checks of rtv, tw and ldy on plain cards;
      sbl's Messages lamp (shows only while Messages keeps something) and its "belt is centred" (the fix centres the
      slots, as designed).
    - D. The three new checks: the disclosure walk (zedqa_disclosure_walk.lua) 63 / 67, the 4 misses seen open and
      closed in their pictures (Zombies Killed, the 1993 group, Build's empty All recipes, the ID card; the test's
      layout reading only sees controller stops); the button census (zedqa_button_census.lua) 481 stops, 0 dead,
      45 / 45 (_rc_census); save and reload (reload_run.ps1) 7 / 7: two settings, the Character window's place and
      tab, a loadout, all back after a quit (_rc_reload_a, _rc_reload_b).
    - E. Small screens: the short pass at 1280x800 and 1280x720, 4 / 5 each, the one warning wpt's as above.
    - F. The main menu (zedqa_menu_mods_run.ps1): About DONE; the Full or simple group 10 / 10; the beta menu checks
      11 / 11; Mod folders with compat_r4 36 / 36; the page lists with the long list 26 / 26 at 4K; sandbox pages
      4 / 5, the miss test-side (the mouse never reached the list: it read 1922,1081; the page-list run's wheel
      checks pass). Logs 2026-11-02_rc_menu_*.log.
    - G. Languages on the frozen code: TR, CN, PTBR 5 / 5 each, 4256 keys, 0 with no text. The hand circles: Turkish
      Birincil / İkincil and Chinese fit; Portuguese read "Secundári.", Build shortened it to "Secund." (3abae4c1).
    - The gallery: mm4_03_options_hidden.png (ZeD setup at Windows, the Hidden actions pop-up open) for page 48.
    - QA, Nov 3 2026: Portuguese again on 3abae4c1, 5 / 5; the belt reads "Secund." and "Principal", both whole
      (2026-11-03_rc_lang_PTBR_3abae4c1.md). The pass is complete; Build stages.
75. **Punch list housekeeping (build).**
    - Item headers that still say open or fixed although a later QA paragraph confirms them get their state
      corrected.
    - Confirmed items move under "## Confirmed".
    - The text lost in item 41 near its Stage 3 note is restored from git history.
76. **No letters in the container strips (the director, Nov 2 2026: a container with no icon "just has a letter ... That
    just takes me to modern day, and it throws me out of the immersive 1993").** fixed (build, Nov 2 2026).
    - Cause 1: a car's containers looked their icon up by the part's category, which matched nothing in the game's
      table, so every trunk, truck bed, seat and glove box showed a letter. The game keys its car art by the
      container's own type (TruckBed, GloveBox, SeatFrontLeft ...); ZeD now does the same, then the part id, then the
      category.
    - Cause 2: a container type the game has no picture for drew its first letter; the game itself shows a default.
      Now every strip button with no picture of its own (World and Character windows, the floor and the main
      inventory) shows the game's own box (its cardboard box / crate icon, ZeD.genericContainerTex). The column
      headers already leave the icon out rather than draw a letter.
    - **Check (QA, 4K):** in a car (a trunk, a truck bed, the glove box, the seats) every strip button has the game's
      picture; a container the game has no icon for (a mod's, or one of the rare types) shows the box; no letter
      anywhere in either strip.
    - Related, for the director: the right-click strip draws two letters for an action ZeD has no icon for
      (Molecules drawContextCell's fallback), the same modern tell.
77. **The laundry faces redrawn (design, Cowork; the director, Nov 2 2026: "These are great. I love them.").** built
    (258dc431, 2817d3f1; docs/handoffs/HANDOFF_laundry_redesign_20261102.md). The game model's proportions; the washer a
    top-loader seen from above (backsplash console, lid up, basket and agitator, the load round it, soapy water rising
    through it at the 5 levels: `washer*_soak1..5` with clothes, `washer*_water1..5` without, from ObjectCardLaundry's
    new `waterLoad` / `waterBare` states); the dryer under the matching console; the washer-dryer still a front-loader
    with new clothes and water. PhysPx.lua changed in its 15 laundry entries only (checked).
    - **Check (QA, in game, at a couple of UI scales):** each machine empty and with clothes; the washer at every water
      level with and without clothes; power off and the running lamps; the lid / door click opens the contents; nothing
      cut off, the controls line up with the art. Retake the laundry QA captures, and the gallery's laundry spread (59)
      when convenient.
    - **Build note (design's warning):** export_rtv.py rebuilds every machine plate, and the committed oven, generator,
      grill, ham, walkie and microwave textures and six oven / ham entries in PhysPx.lua are newer than what the tools
      make today. Running it straight into the mod would put older art back; design exported to a scratch folder and
      copied the laundry files only. Build to bring the tools level with the committed art (or guard the exporter to
      named plates) before anyone exports again.
    **QA, Nov 2 2026: confirmed at 4K and on the Deck with Large text (zedqa_laundry.lua, 202 / 202 at each;
    2026-11-02_pl77_laundry_4k.md, _800L.md; pictures for the director qa/archive/Nov2_beta/pl77_laundry_4k.png and
    pl77_washer_soak3_deck.png).** The washer, dryer and washer-dryer through the gears button: the face that fills the
    card at a whole zoom (washer@392 at both sizes), power the primary stop, no power (red lamp, the band says so), no
    water (FILL), running (one phase lamp lit, the cycle dial moving, the next phase later), stopped (lamps dark), the
    door opens the contents, the washer-dryer's WASH and DRY. The washer at every water level as the card reads it:
    water1..5 in the empty tub, soak1..5 among the clothes; the washer-dryer's water1..5. The console controls (cycle
    dial, power, the water meter, the phase lamps) sit on the art; nothing is cut off once the window shows the whole
    face (the test grows it: at 4K the opening height scrolls the face, as the radios do). The levels are given to the
    card's reading: a machine on piped water reports 10000 (always five), and one off the supply would not take water
    from a script. **For build:** (1) a machine on the house supply reads "Water 10000.0 of 10000 L"; (2) the dryer
    shows a "Water 0.0 L" row though it holds none; (3) once in two 4K runs the dryer's card opened blank (the face
    not drawn) for its first picture; it drew in the other run and on the Deck. One test-timing slip: "stopped again:
    lamps dark" read too soon after the stop once (the washer one run, the dryer another).
    **QA, Nov 2 2026, after build's two row fixes (2026-11-02_recheck_60_77_4k.md, 201 / 202).** The plain dryer has
    no Water row now (only Inside): confirmed. The piped washer still reads "Water 10000.0 of 10000 L": the test's
    machine has setUsesExternalWaterSource(false) (the script's own water switch) yet reports 10000, so the
    both-flags rule does not catch it; sent back to build. The dryer's first 4K picture was blank again (the face not
    drawn when the card had just opened); a picture a second later is to be added to tell loading from a fault.
    **QA, Nov 2 2026, after the piped fix: 202 / 202, both row fixes confirmed (2026-11-02_recheck_60_77_4k_b.md).** The
    piped washer reads "Water: On the water pipes"; the plain dryer shows only Inside. The dryer card blank on its first
    4K frame draws its face a second later (its pictures loading, item 26 rule): not a fault.
78. **The main menu desk v5: the joystick ports and the KI pad (design, Cowork; the director, Nov 2 2026: "Desk is
    approved").** chosen, staged, not installed (docs/handoffs/HANDOFF_main_menu_pad_20261102.md). Two 9-pin joystick ports on
    the case front, 1 and 2, the Kentucky Instruments pad's plug pushed into 1 (its cable out of the back and down), 2
    empty with its pins; the pad lying flat on the desk at the bottom right, beige, Super NES thick, edges rounded.
    The art is in ZeDUI/art/main_menu/v5 (gen_desk.py; grade.py reads v5); no code change, the contract is unchanged.
    - **Build:** `py grade.py none 1.0` in ZeDUI/tools/menugrade, check that only desk.png and desk_lampdim.png
      change under 42/media/textures/ZeD/mainmenu, commit with the staged files.
    - **Check (QA):** the menu at 1080p against previews/main_menu_v5_4x.png, the lights blink in place, the lamp
      flicker shows the pad; how much of the pad shows at 1280x800 and 720 (the lean-in) and on ultrawide.
79. **The Vehicle tab in two columns (the director, Nov 2-3 2026: in the beta, "we're just refining the features that
    we already offer").** chosen. Spec: docs/specs/VEHICLE_TAB_SPEC.md. The tab becomes Crafting's layout: the part list on
    the left (By section, a part under the one that comes off first; By condition, greyed until Mechanics level 4 with
    "Mechanics Level 4" from words already translated); the car diagram on the right, lighting the part the pointer or
    the pad's focus is on, clickable; a click or A puts the part's card in its place, the same row again or B brings
    the diagram back; no back arrow, no second screen. Missing parts keep their rows; the card adds the step before
    (with a button to that part), spares and tools in reach, tire pressure / battery / fuel, and where the work is
    done; the footer's verbs lit or greyed with the reason, as on every card.
    - **Build:** MechanicsTab.lua on CraftingCore's split, measures and pad paths; ship with today's baked figures.
    - **Design:** the 13 body diagrams (327 layers) redrawn in ZeD pixel art, same shapes, through MechFigs; they drop
      in when done and do not hold up the build.
    - **QA:** the spec's section 8; QA_CHECKLIST_BETA.md has the Vehicle tab row in its pass 1 table.
    - **Design, Nov 3 2026: the diagrams are redrawn and staged** (the director: "The vehicle mockup looks
      awesome"). All 13 bodies, 314 layers, the same texture names and anchors form: ZeDUI/art/mech_pixel/, from
      tools/mechanics/pixel_mech_figs.py. Build: install per docs/handoffs/HANDOFF_vehicle_diagrams_20261103.md (copy the
      textures and MechFigs.lua; draw the figure at a whole multiple so the pixels stay crisp). QA: its checks there.
    **Built (build, Nov 3 2026, 2cb35519): MechanicsTab.lua on CraftingCore's split (list 240u left, diagram or card
    right, footer with Sort and the part's verbs). By section uses the parts' own install tables: requireUninstalled
    puts a brake or suspension under its tire, a window sits under its door, and the engine bay under the hood. By
    condition is earned at Mechanics 4 (UI_ZeD_Craft_SkillLevel + IGUI_perks_Mechanics). The step before uses
    Tooltip_vehicle_require*, and the work place uses IGUI_AttachedItems_Location. No new words. The diagrams are
    today's baked figures.** Untested in game at the time.
    **QA, Nov 3 2026: section 8 in game, 31 of 33 at 4K, the Deck and 720p (Large text at the two small sizes)**
    (zedqa_mech79.lua through release_check.ps1 -Manifest, the real cursor for hover; reports
    2026-11-03_pl79_*.md; pictures ZeDUI/qa/review_20261103/pl79). Pass: By section (a brake and a suspension under
    their tire, a window under its door), the missing tire keeps its row, every row inside the list column; By
    condition greyed at Mechanics 3 (a press does nothing) and usable at 4; hover on a row lights the part and never
    opens the card; a click opens the card, the same row closes it, another swaps it; no back arrow; the wheel keeps the
    card; a click on the diagram picks a part; a real Uninstall and Install of a tire from the footer, the card staying
    on it; A opens and B closes through the controller's elements; the trailer's animal rows fit the list column. At
    720p with Large text the tire's footer holds Sort, Deflate and Uninstall (the main verb lit).
    - **Fail: no step before on a brake.** The rear left brake (recipe known, Mechanics 4 of 3, tools in the bag, its
      tire still on) shows no Uninstall: the card folds every verb that cannot be done yet into the "With ..." row, and
      the step before is looked for among the shown verbs only, so the line and its button never appear.
    - **Check: the folded row says "With Basic Mechanics (recipe), ..."** though isRecipeKnown is true after
      learnRecipe; the needs use isRecipeActuallyKnown. Whether a learned recipe counts there needs a look.
    - **Cut text:** the folded row ("With Basic Mechanics (recipe), ...", "With Tire Pump you could pum...") is cut at
      every size; "Right Headlig..." in the list at 4K and 1.75x.
    - **Colourblind:** in greyscale the lit Muffler (a thin strip) is the same grey as its neighbours; the outline does
      not make a small part stand out.
    **QA, Nov 3 2026: the fixes (aec72d19) and the pixel-art diagrams (291ed0dd), all 45 PASS at 4K, the Deck and
    720p (Large text at both small sizes)** (2026-11-03_pl79b_*.md; pictures ZeDUI/qa/review_20261103/pl79). The step
    before shows on the brake and its button opens the tire's card; the folded "With ..." row wraps ("With Tire Pump
    you could pump up the tire."); Right Headlight fits the list; in greyscale the lit part's box stands out. A pickup,
    a van, a sports car and a trailer: each inspected, hover on a row lights its part, a click on the diagram picks a
    part; the figures are crisp at 4K and 1.75 (no uneven pixel widths to the eye); a missing headlight shows its hollow
    red mark and "Missing" in the list. Not settled: the recipe line. Reading Laine's Auto Manual in the run did not
    make isRecipeActuallyKnown true within the minute waited, so whether the line is right for a real reader is
    unchecked. The test save is back as it was (recipe unknown, the magazine unread; an earlier run had left it
    marked read, cleared). Build: the recipe line stays the game's own rule (vanilla's doMenuTooltip uses the same
    isRecipeActuallyKnown). **QA, Nov 3 2026: item cards' folded row at 4K and the Deck with Large text**
    (zedqa_morerow.lua; 2026-11-03_morerow_*.md; picture ZeDUI/qa/review_20261103/pl79/item_card_folded_row.png): a
    blunt kitchen knife's card wraps "With a whetstone or a file in your bags you could sharpen it." over three lines,
    the triangle beside the first, nothing over it below. A worn bat and hammer show no folded row (their repair is
    not offered here). A tin of beans, a log and a cigarette pack have none either (their verbs are not care verbs).
80. **A Cooking tab: cook dishes the second way (the director, Nov 3 2026).** chosen; after the beta, before the release
    (it adds a feature, so it stays off the beta code freeze).
    - The rule behind it (the director): "I want to give people two ways to do everything." The right-click menu is
      one way; this tab is the other for the pot and pan dishes, which today are right-click only (the game's
      ingredient-by-ingredient dishes: stews, soups, stir fries, salads, sandwiches, pies, cereal bowls). QA read of the
      code, Nov 3: ZeD's Crafting tab runs the game's craft recipes; these dishes are outside the game's crafting
      system and ZeD keeps the game's right-click options for them.
    - Where: a tab in the Character window that shows up when a cooking vessel (pot, pan, bowl and the like) is in the
      inventory and ingredients are in reach.
    - What: built like ZeD's Crafting tab, the same two-column layout and the same way of working, so it is consistent
      and predictable: it lists the ingredients, and a dish is built from scratch there.
    - Saved recipes: a dish can be saved there to make again.
    - Making several (the director, Nov 3 2026): any dish can be made in multiples, saved or not. Once the
      ingredients are picked, the tab checks what is in the inventory and in reach; when there is enough for more than
      one (ingredients and vessels: e.g. four bowls), a minus and plus button and a count show beside Build, set 3, Build
      ("Otherwise, people will just ask for it anyway"). The count goes no higher than what is there allows, and each
      dish is made by the game's own steps (the same as the Crafting tab's batch count).
    - Sorting: by ingredient, and by kind (condiments and spices and the like).
    - The game's rules stay: the same ingredient limits per pot, pan, bowl and dish, the same results as adding them by
      hand (no conveniences that remove the game's stakes).
    - Design source: ZeD's own Crafting tab only. The director knows other cooking mods exist and wants none of their
      design carried over.
    - Next: Build designs it from the Crafting tab and brings any design questions to the director before building.
    - **QA, Nov 3 2026: built and tested (Build's 8d3b20d8 to 5a59ca55). 47 / 47 at 4K and at the Deck with Large
      text, no Cooking tab errors in the game's log** (qa/regression/2026-11-03_cook80_4k_r6.md, _1280x800L.md;
      zedqa_cook80.lua). The tab comes with a pot of water and vegetables on the character and goes with the pot; a
      stew of three made with Make is one pot holding all three, as by hand (a cabbage is more than one dish takes:
      the game uses part and leaves the rest); two pots and enough for two show the count, it stops at 2, Make 2 gives
      two stews; a stir-fry stops at 4 (Ingredients 4 / 4); saved dishes save, head the Dish list, load, offer Use
      <same kind> for a missing one (none with nothing of its kind), keep Make greyed while one is missing, and Forget;
      the controller's A adds, takes out, opens a list and picks, B shuts it, and only the list's choices and the
      boxes are stops while it is open. At the Deck with Large text the header (Dish, the pot) and the band (Sort,
      the count, Save, Make) fit. Pictures (not committed): qa/review_20261103/pl80/.
    - Found and fixed on the way (Build): Make made extra half stews (the game finishes each added ingredient after
      the next has started; each now takes the dish as it finishes); the count missed items the game lists once; the
      stir-fry was listed three times (one per pan); every vegetable was read as seasoning, so no limit held; an
      error printed at quit.
    - For the director's tuning (the game's own rules, the same as by hand): the tab goes away after Make (the pot
      is now a dish, and only an empty pot or pan starts one); seasoning is not offered for a dish not yet begun;
      frozen food is not listed at all.
    - **QA, Nov 3 2026, the staged 0.3.0-beta2 (0860bd72): the release check 16 / 16, Cooking 47 / 47, the Vehicle
      tab 45 / 45, no errors in the log (qa/regression/2026-11-03_beta2_staged.md). One fault found in the gallery
      pass, open, blocks the upload: the Cooking tab's open lists (Dish, Sort) are hidden behind its two columns;
      only a sliver of each list's frame shows (zedqa_cook_popup.lua; Screenshots/zqa_ckp_3840x2160_*.png). The
      tab's state is right (open, rows placed, a click on a row works blind), so the checks passed: a picture
      caught it.** Sent to Build.
      **Fixed in 9c021c35 (the drawer's clip laid again after each column's own), restaged: both lists draw over
      the columns (zqa_ckp_*_r2 pictures), the release check 16 / 16 and Cooking 47 / 47 on the restaged copy, no errors
      in the log (2026-11-03_cook_popup_r2.md, _beta2_staged_r2.md, _gallery_beta2_cook_r2.md). Beta 2 is ready for the
      director's sign-off.** Gallery pictures for the beta 2 spreads: Screenshots/gallery_beta2/ (not committed).
81. **The Workshop thumbnail: "The year is 1993, and so is the user interface. All of it." (the director, Nov 3 2026:
    "That's the one that goes with the next upload").** done (design). A 1993 window on a dithered desktop, 1993 huge,
    ALL in the heavy face, BETA on pixel caution tape along the foot. It is now `ZeDUI/tools/release/preview.png`
    (what stage_workshop.ps1 copies into the item), `workshop/thumbnail/preview.png` (the page mockup's) and the
    Workshop folder's preview.png; sources and the 1024 in `ZeDUI/workshop/thumbnail/` (src_1993_*.py,
    year_1993_*.png). The desk picture and the book cover are kept as backups beside them.
    - **Build:** do not run `make_preview.py` for a release (it would draw the old desk preview over this one). When
      the beta ends, drop the tape (the last block of card() in src_1993_year2.py) and re-export.
    - **The animated version (the director: "That is banging. Love it.")**: `ZeDUI/workshop/thumbnail/year_1993_animated.gif`
      (512 x 512, 88 frames, about 8 s, 651 KB, under Steam's 1 MB; frame 1 is the still, pixel for pixel; drawn by
      src_1993_anim.py). The game's uploader takes only the PNG, so: upload as usual, then set the GIF as the item's
      preview with SteamCMD (a VDF with appid 108600, publishedfileid, previewfile = the GIF; `workshop_build_item`).
      Logging into SteamCMD logs the Steam client out on that PC. Check the item page, the Workshop grid and the app.
    - **The step (director, Nov 3 2026: "Yes. Write that up"):** `ZeDUI/tools/release/set_preview_gif.ps1`, release
      checklist step 16b, after every Upload (each Upload puts the still back). Item id from workshop.txt, the GIF
      checked (a GIF, square, under 1 MB), a SteamCMD item file with the preview only. The director runs it, or build
      on his word (he signs off every upload). Needs SteamCMD installed at C:\steamcmd and logged in once by hand
      (not done yet). Dry run checked Nov 3 (item 3824968485, 512 x 512, 652 KB).
    - **QA:** the first run on the unlisted test item: the GIF plays on the item page, the grid and the Steam app;
      the item's files, size, title and description are unchanged; then the same on the real item.

82. **The survival guide (F1), the Simple look (the director, Nov 3 2026: "You are go for build").** built, QA to
    check (b641524e). Design: docs/plans/SURVIVAL_GUIDE_DRAFT.md; mockup ZeDUI/mockups/zed_survival_guide_v7.html. Code:
    42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua (HOOK_MAP row 18). A ZeD window in place of the game's guide: the
    game's 15 sections and their topics on the left (Find at the top, sections fold), the topic on the right (the game's
    clip, the game's text, The Rules in Numbers for Skill Books), a band (the game's "Show the guide on startup",
    Previous, Next) and the help line. The game's behaviour kept: F1 and the Help wheel toggle it, it opens by itself on
    a new game while that box is ticked, the game pauses while it is open, the forage window's "?" opens Foraging.
    F1 opens on the active tab's topic (Skills: Skill Books; Health: Health & First Aid; Craft: Crafting Menu; Build;
    Forage; Maps; Vehicle: Mechanics Menu; Animals; Cooking; Thermal: Clothing & Temperature). English text only so far.
    The Full look (the book, "Survive the Apocalypse") comes after this passes.
    - **QA:** F1 opens and closes it (Escape and the close box close it too); the game is paused while it is open and
      runs again after; Find narrows the list ("vault", "book") and clears; sections fold and open; Previous and Next
      walk every topic in order and wrap; each section's clips play (video effects on) and show a still (off);
      long topics scroll (wheel and bar); The Rules in Numbers on Skill Books shows five volumes, their levels
      (1 to 2 ... 9 to 10), x3 to x16, and a last column naming Aiming, Reloading and Long Blade (x1.5 to x8);
      the start-up box saves (a new game opens the guide when ticked, not when cleared); F1 from the Skills tab opens
      Skill Books, from Craft opens Crafting Menu; the controller: Help wheel opens it, D-pad up and down walk the list,
      A opens a section or a topic, Right into the text and up/down scroll it, Down to the band, LB/RB turn topics,
      B closes and gives the controller back; at the Deck with Large text the window fits; no errors in the log.
    - **QA, Nov 3 2026, first run (b641524e): 54 / 57 at 4K and at the Deck with Large text** (qa/regression/
      2026-11-03_guide82_4k.md, _1280x800L.md; zedqa_guide82.lua). Passing: the hooks (the game's guide never opens);
      F1 opens and closes it, Escape and ZeD's Escape taker close it, the Help wheel and the forage window's entry open
      it (on Foraging); the game pauses while it is open and runs after; 15 sections and 81 topics read from the game;
      Find narrows ("vault": Vaulting; "book": 2) and clears; sections fold and open; Next walks all 81 in order and
      wraps; 14 sections' clips play; long topics scroll with a bar; Skill Books' rules (Volume, Levels 1 to 2 ... 9 to
      10, x3 to x16, Aiming, Long Blade, Reloading x1.5 to x8, three notes); the start-up box sets and clears the
      game's option; F1 on Skills opens Skill Books, on Craft Crafting Menu; the pad's D-pad, A, LB / RB, the band and B.
      The window fits at the Deck with Large text. Pictures: qa/review_20261103/pl82/.
    - Found: (1) **Previous on the first topic throws** (ZeD_SurvivalGuide.lua:226, `(at - 1 + d) % #flat` is -1 in
      Kahlua: its % keeps the sign; flat[0] is nil); LB there too. (2) **No still with video effects off**: the game
      ships no stills for its guide clips (media/videos/survival_guide has only .bik), and the topic's thumbnail path
      (media/ui/playstyleIcons/...) loads nothing, so the clip box is an empty black box. The director's game has video
      effects off. (3) Turning video effects on with a topic open keeps the old state until another topic is chosen.
      (4) Notes: the window is see-through (the ZeD option), so the inventory behind shows faintly through the list;
      at the Deck the game's "Game Paused" sits over the guide's title line.
    - **QA, Nov 3 2026, the fixes (40ca0191, e87c0f62): 58 / 59 at 4K, then the stills 4 / 4, no errors in the log.**
      Previous and LB wrap from the first topic to the last; the clip follows the Video effects option at once; with
      it off every one of the 81 topics shows its still (Skill Books: the reading chair), on swaps to the clip and off
      back at once (qa/regression/2026-11-03_guide82_4k_r2.md, _guide82_stills.md; zedqa_guide82_stills.lua). The
      director's pictures, clean, in the gallery look: Zomboid/Screenshots/guide_director/ (Skill Books with its still,
      with the clip playing, scrolled to the whole rules table; Barricading mid-clip; Find narrowed to "book").
      Left open: the Deck with Large text after the stills (the layout did not change).
    - **QA, Nov 3 2026: done (e225e3f9).** At 4K and at the Deck with Large text: g82 60 / 60, the pictures in the
      text 8 / 8 (mouse 21 / 21, controller 22 / 22), the stills 4 / 4, the measure 8 / 8 (351 lines, at most 71
      letters, the longest tenth from 66; no line past the measure; the head line, the clip, the rules table with its
      long headings on two lines, and the band fit; the window fits the screen), no errors in the log (qa/regression/
      2026-11-03_guide82_final_4k.md, _final_1280x800L.md). The director's pictures: Zomboid/Screenshots/
      guide_director/ (Skill Books with its still, with the clip, scrolled to the rules; Barricading mid-clip; Find
      "book"; the Map topic's controller text with its button picture).

83. **The survival guide's Full look: the book, "Survive the Apocalypse" (the director, Nov 3 2026: "The book look").**
    built, QA to check (b1fae517). Mockup ZeDUI/mockups/zed_survival_guide_v7.html (the look settled with the director:
    the 1983 bookstore guide's chapter openers, the 1990 magazine's grey bar, no marks, no drop caps). Code:
    42/media/lua/client/ZeD/ZeD_SurvivalGuideBook.lua; ZeD_SurvivalGuide.lua opens it while ZeD setup's new Full or
    simple row "Survival guide" is Full (the default; the Access preset picks Simple). Chinese, Japanese, Korean and Thai
    keep the window (AR, the game's Argentine Spanish, gets the book since 154; it was read as Arabic). The game's own faces at any size (Old Standard TT, Roberto Sans Bold Italic, Open Sans),
    drawn as the print pages are. One topic a page; a chapter's first topic opens with "Chapter n", the chapter in heavy
    italic capitals, the clip (or its still), an italic caption, a bold Title Case line; a topic with rules has them on
    the next page; a long topic runs on. Front: the title page, the contents (page numbers, dotted leaders) facing the
    introduction with the author's photo (its four paragraphs are Build's placeholder for the director to rewrite).
    - **QA:** F1 opens the book (Full) and the window (Simple), both ways, and closes it; a new game with the start-up
      box ticked opens the book on its title page; F1 from Skills opens the spread with Skill Books and its rules page;
      the strip's Previous page, Contents, Next page and start-up box work; a click on the left page turns back, on the
      right page on; the wheel, the arrow keys, Page Up/Down and Home work; the contents rows and the thumb index jump to
      their chapters and their page numbers match the folios; every chapter opener and topic fits its page (nothing over
      the folio; a run-on page reads "(continued)"); clips play on the page, and the stills show with effects off;
      the Skill Books rules page draws the grey bar, the chart (headings wrap, nothing cut) and the notes; the title
      page and the introduction (photo, text beside it then under it, the signature); the controller (LB/RB turn, Y
      contents, Down to the strip, A presses, B closes); the book fits the Deck with Large text; Russian shows the book
      in Cyrillic; Japanese shows the window; no errors in the log. Pictures for the director: the title page, the
      contents and introduction, a chapter opener mid-clip, Skill Books with its rules page.
    - **QA, Nov 3 2026: passes (da1a99cf).** At 4K and at the Deck with Large text: the book 40 / 40 at both (88 pages,
      44 spreads; F1 on Skills opens Skill Books facing its rules), the real-mouse checks 9 / 9 (a contents row, clicks
      over the text on both pages, a thumb, the strip's Next and start-up box all land through the words), no errors in
      the log; the words crisp on the paper after several reopens (the game's own text atoms, drawn by the book); Aiming
      plays; nothing left on screen after closing; frame time the same as the window look (8.3 ms, 120 fps). The Deck:
      the book fills the screen (unit 1.0), Large text makes the type larger. Found on the way and fixed (Build): the
      chapter decks' Title Case threw (Kahlua's empty capture), ZeD's font lists had no Sdf faces (every one drew as
      Small), the Sdf type drew soft with a halo, the atoms sat under the pages after a reopen, Skill Books' rules
      overleaf. Open, small: at the Deck the game's "Game Paused" box sits over the top of the gutter; justified lines
      spread whole spaces, so some gaps look doubled. Not run: Russian and Japanese. The director's pictures:
      Zomboid/Screenshots/guide_book_director/ (title, contents and introduction, a chapter opener, Skill Books and its
      rules).
    - **QA, Nov 4 2026, the flow pages and translations (5c4a44a0, d085a6fc, 9e0089b5): PASS.** 4K 46/46: 62 pages,
      26 shared by two or more topics, 1 run-on; 15 chapter openers' clips full width, 66 topic clips two-thirds,
      centred (the director: QA found no page was ever shared with full-width clips). Deck Large 46/46: 74 pages, 18
      shared, 4 run-ons, the pause box hidden. Russian and Spanish open the book fully translated (title, introduction,
      rules; names kept); Japanese opens the window translated. Thai: no line past the measure in 81 topics. Japanese
      line breaking (a full stop started a line) fixed in d085a6fc. **Kinsoku, QA Nov 4: PASS** (zedqa_kinsoku.lua,
      every topic in the window): Japanese 314 lines and Chinese (CH) 224 CJK lines, none starting with a closing
      mark, long-vowel mark or small kana, none ending with an opening mark; no line past the measure in either.
      (g8m's "letters per line" count reads 35 in Japanese: it counts characters, and a CJK character is about two
      Latin widths, so that line is not a fault.) The director's pictures retaken on 5c4a44a0 at 4K into
      Zomboid/Screenshots/guide_book_director/ (1 to 4, plus 5_shared_page; Nov 3's set moved to nov3/).

84. **The Mods screen's readability (the director, Nov 4 2026, from FAIV's request in the Suggestions thread; promised
    for the next beta).** Mockup ZeDUI/mockups/zed_mods_readability_v1.html, QA notes
    ZeDUI/qa/archive/2026-11-04_mods_readability.md. Built in 133c0dc4: on rows on a solid band darker than the list, off
    rows' names and icons dimmed; an Off tab; Hide incompatible by Find (with the count); the tab and the box kept
    between visits (ZeD_modsview.txt); a Simple view (ZeD setup, Full or simple: Mods screen); System 7's seven Finder
    labels for folders (the picture tinted; ZeD_modfolders.txt) and separators (name and rules; ZeD_modprofiles.txt),
    picked from a swatch row with None first. No edge stripe (the director: too modern). Open: QA at 4K and the Deck
    Large in every theme, the labels' contrast in every theme and accent; the other 27 languages' 16 new keys.
    - **QA, Nov 4 2026 (133c0dc4): PASS, 33 / 33 at 4K and 33 / 33 at the Deck (1280x800, Large text).**
      zedqa_mods_read.lua (part A, 30) and zedqa_mods_read2.lua (part B after a restart, 3), with compat_r4_mods.txt
      (395 installed, 11 on, 24 off with a problem).
      - **Band and dim:** on rows draw the band and bright names; off names draw dimmed.
      - **Off tab:** 384 rows, all off.
      - **Hide incompatible:** takes out exactly the 24 off mods with a problem; all 11 on mods stay; "24 hidden"
        beside it; the pad stop is there.
      - **Simple:** 30u rows; tabs All / On / Off / Problems; Conflicts falls back to All; no folders; Full again
        after.
      - **Folder labels:** set and None; the folders file byte for byte the same; kept in ZeD_modfolders.txt.
      - **Separator labels:** set; Undo takes it back; the pane's eight swatch stops; Done writes "|cool".
      - **After a restart:** Off, Hide incompatible, the folder label and the separator label all come back.
      - **Files:** the player's ModFolders.cfg untouched.
      - **Contrast:** all seven labels at 4.5:1 or more on the window, the rows and the band in dark, light and high
        contrast, each with orange and blue (worst 6.27:1).
      - **The band against the window:** 1.14 to 1.22:1 as colours. In the pictures (the window is see-through over
        the desk) it reads clearly in dark and high contrast, softer in light.
      - Pictures: Screenshots/zqa_mrd_3840x2160_*, zqa_mrd_1280x800_*, zqa_mrd_themes_sheet.png,
        zqa_mrd_labels_sheet.png.
      - **Design note for the director:** the labels are lifted to 4.6:1 as if they were text, so in dark and high
        contrast they come out pastel: Hot reads pink (#F5BAB9), Personal lavender, Project 2 beige. Swatches, the
        folder picture and the separator's rules are graphics (WCAG asks 3:1), so they could keep System 7's strong
        colours, with only the separator's name lifted.
      - **Small (QA):**
        - Simple's info pane still offers "Move to folder..." though Simple has no folders.
        - At the Deck with Large text the info pane's tab strip runs out (Conflicts cut to "Conf"); not checked
          whether that is new.
    - **QA, Nov 4 2026, other languages (067a0361) at the Deck with Large text: Hungarian, Dutch, Danish**
      (zedqa_mods_lang.lua; pictures Screenshots/zqa_mlg_*, zqa_mlg_strips.png).
      - **FAIL, Hungarian Simple:** Find shrinks to 69 px and its field is drawn over the Hide incompatible box and the
        start of its label ("...zeférhetetlenek elrejtése"). Simple's list column is narrower; the box, label and
        "24 elrejtve" leave Find no room.
      - **Dutch and Danish Simple:** Find is small (69 and 111 px) but nothing overlaps.
      - **Dutch Full:** the tab strip runs past the list (Workshop cut to "Workshop 29"). The Off tab adds to an
        older squeeze.
      - **Dutch Full:** the pane's "Naar map verplaatsen..." button runs past the pane's right edge.
      - **All three:** the box's help line is longer than the band and ends in "..."; the end of the sentence is
        lost.
      - **Hungarian and Danish Full** fit.
    - **QA, Nov 4 2026, recheck on 498ed7ee + f01b8ae8 at the Deck with Large text (English, Dutch, Hungarian,
      Danish): PASS, 8 / 8.**
      - Find keeps 158 px or more in every language, Simple and Full; nothing overlaps.
      - Hungarian Simple shortens the box's label to "Összeférhetetlene..." and drops the count.
      - The list's tabs drop their counts to fit in Dutch.
      - The info pane's four tabs fit in all four.
      - "Move to folder..." sits on its own line in Dutch and Hungarian, and is gone from Simple.
      - The help lines fit in one line.
      - Picture: Screenshots/zqa_mlg_recheck2.png.
    - **QA, Nov 4 2026, strong label colours (09343999, the director: "I think they use strong colors"): PASS, 36 / 36
      at 4K plus 3 / 3 after a restart.**
      - The marks (swatches, folder picture, separator rules) reach 3:1 or more, and the separator names reach 4.5:1
        or more, in dark, light and hicon, each with orange and blue. The worst mark is 4.18:1 (light/orange
        Essential on the band).
      - On dark, Essential, Cool and In Progress stay as System 7 drew them, and Hot moves only a little. Personal,
        Project 1 and Project 2 lift to lavender, sage and tan, as they must to read on black.
      - Picture: Screenshots/zqa_mrd_labels_sheet_strong.png.
    - **QA, Nov 4 2026, ZeD's accent colours as labels (ec4d450c, the director: "we are not System 7"): PASS, 35 / 36
      at 4K plus 3 / 3 after a restart.** The one FAIL was QA's script still looking for "|cool" in the profile file
      (fixed). Part B read "teal" back from that file after the restart.
      - Nine swatch stops in the folder pane and in the separator pane (None and eight colours).
      - Marks reach 3:1 or more, and separator names 4.5:1 or more, in dark, light and hicon with orange and blue.
        The worst mark is 4.19:1 (light/orange teal on the band).
      - Folder red and separator teal both survive a restart.
      - Small: the teal label is named "PZ Teal" (the accent setting's own name, UI_ZeD_Accent_Teal), while the rest
        are plain colour names ("Red", "Pink").
      - Picture: Screenshots/zqa_mrd_labels_sheet_accents.png.
85. **Overhead notes (the director, Nov 4 2026: the game's red and green lines over the head go into ZeD's bubble, and
    every line into Messages; beta 3).** Built in cfd52083 (ZeD_HaloText.lua; ZeD setup: Overhead notes).
    - **QA, Nov 4 2026: PASS at 4K and at the Deck with Large text** (zedqa_halo_notes.lua, halo_notes.txt,
      halo_notes_deck.txt; probe f24a1517). 9 / 10 and 8 / 10; every miss was the test's own (its fade timing counts
      ticks, not seconds; it expected XP before the game's multiplier).
      - A real game line (ISReadABook:doHaloText, "I don't get it...") and a good line ("Learned Make Plank") show in
        ZeD's bubble with their status squares, stacked above the speech bubble. They're gone after the hold.
      - The same line three times is one bubble, and one Messages card reading "3 times".
      - Messages: "From the game" > "Over your head", with Good and Bad tags. The cards are read, so there's no
        unread count.
      - XP (AddXP with the game's halo flag): the game's own green "Carpentry XP" still draws, and Messages keeps one
        summed card, "Carpentry +5.0 XP". It isn't in ZeD's bubble.
      - A level up is logged ("Cooking: level 1").
      - Switched off: nothing goes to the bubble or to Messages.
      - Note: the bubbles are world text, so at the Deck an open World window covers them (the game's own text
        behaves the same).
      - Test note: B42's Carpentry perk is Perks.Woodwork (Perks.Carpentry is nil and threw in AddXP).
      - Pictures: Screenshots/zqa_hln_*, zqa_hln_sheet.png.
86. **The change note on the main menu's corkboard (the director, Nov 5 2026: "one long note, yellow paper, and it's
    the change notes. At the top, it lists the current beta number").** chosen; staged, not installed
    (docs/handoffs/HANDOFF_main_menu_note_20261105.md). A sheet of yellow legal paper replaces the sticky note and the photo
    beside Princess Quest 3. The paper is in the art (ZeDUI/art/main_menu/v6, grade.py reads v6); the menu writes the
    words: the beta from the mod's version in the 5 x 7 face, five short lines from MenuNote.lua in the 3 x 5 face, in
    the note's ink (lit and dimmed).
    - **Build:** grade v6 in, then ZeD_MainMenu.lua writes the heading and the lines per the handoff's contract; add
      MenuNote.lua with beta 4's lines (SERVER TAB, PVP MARKER, CHAT, ADMIN TAB, BOX FIX).
    - **QA:** the handoff's checks (1080p against the preview, the lamp dip, 4K, the lean-in sizes, ultrawide, DEV,
      a long line cut).
    - **Every release:** the five lines updated (release checklist step 4b).
87. **Multiplayer and admin, the full scope (the director, Nov 5 2026: "I want to solve for all these problems ...
    I would rather just have it included").** chosen; design first. docs/specs/MP_ADMIN_SCOPE.md: ZeD ships a server part
    (official Lua); six phases (reports and tickets; admin clarity, players and moderation; safehouses and factions in
    cards; logs; community; opt-in systems off by default); every game pop-up the server surfaces open either moves
    into a card or gets the ZeD skin (the table there).
    - **Design:** Phase 1 mockup (Ask the admins, the Tickets queue, a ticket card) for the director.
      Drawn Nov 5: `mockups/zed_tickets_v1.html`, then `_v2` with the director's word: the six kinds stand,
      "nearby" is 30 tiles, Delete is admins only, moderators (and admins) mark Spam. Also settled Nov 5: names and
      short text are inline fields in the cards, never pop-ups (MP_ADMIN_SCOPE.md, the pop-ups section).
      Phase 3 drawn Nov 5: `mockups/zed_safehouse_faction_v1.html` (safehouse and faction cards, names inline).
      Phase 2 drawn Nov 5: `mockups/zed_admin_tools_v1.html` (Players, the Player card, Roles, Bans, Spawn items).
      Phase 4 drawn Nov 5: `mockups/zed_logs_v1.html`. Phases 5 and 6: `mockups/zed_community_v1.html`. All six
      phases now have a mockup; the director's "looks good, continue" on Phase 2 (Nov 5).
      Held from Build until beta 5 ships (the director, Nov 5).
    - **Build:** the server part's data and messages for tickets, after the mockup is approved.
    - **QA:** each phase on the local server, two players for tickets and invites.
    - **Settled by the director, Nov 5 (the design's E12, E13, E7):** a ticket stays open for replies after it's answered,
      and a player's reply moves it back to In progress. The game's own ticket holds only a stub ("[GRIEF #14] see the
      Tickets queue"), so reports stay private. Timed bans are ZeD's own ban; permanent bans are the game's.
    - **QA on the real server, Nov 5 (settled E5, E6, E11, E14):** dates are UTC, labeled so. Past about 1 MB the game's
      getTickets never replies: any client can cause that with raw addTicket calls (a game fault; ZeD's own filing can't, it
      files stubs). ZeD's queue keeps working, the link to the game's list stops. **To do:** a line for staff when the
      game's list stops answering; add it to the notes for The Indie Stone. Known cost of the stub: a ticket lost in a crash
      with no save comes back with its kind but the words "see the Tickets queue".
    - **E2 settled on the real server, Nov 6:** a wrapped complete runs by the class, no fallback, so refusals work.
      **To do after the regression:** Lo.tap drops any logger whose plain name holds "zed", so "ZedTracker" never shows:
      match the exact plain name instead.

88. **The male skeleton's right arm (the director, Nov 5 2026: the lower arm, the wrist, the forearm, where the
    elbow joint is, "it's either dislocated or very broken. A doctor would probably want to get that person into
    surgery").** The body figure's `m-skeleton.png` (and the `m-bicep-r`, `m-wrist-r`, `m-hand-r` part layers drawn
    from the same bones), made by `tools/physpx/d_skeleton.py`.
    - **What's wrong:** below the elbow the forearm leaves the upper arm at a kink, stepping out sideways instead of
      carrying on from the joint, and the wrist bends out again under it. The code's "r" is the character's right,
      the viewer's left (x < 110); that side is the worst. The other arm has a smaller step at its elbow; fix both
      to one rule so they match.
    - **The fix:** one straight line from the elbow knob through the forearm (radius and ulna side by side) to the
      wrist, the slight outward carry angle only, the elbow a joint the two bones meet at, not an offset. Then the
      wrist and hand on the forearm's line. Check the female figure for the same fault while there.
    - **Design:** redraw in `d_skeleton.py`, export to scratch, copy only the `m-` (and if needed `f-`) body files
      and `ZeD_BodyLayout.lua`'s arm rectangles (the tools may have drifted from the committed art).
    - **QA:** the Health, Thermal and Equipment tabs, both sexes, tinted parts still land on the right bones.
    - **Done in design, Nov 5 2026 (not installed: beta 5 is being assembled).** The cause: the forearm was drawn
      to fill the flesh outline, which bows out at the elbow, so it started off the upper arm's end. Now
      `d_skeleton.py` draws it straight from the elbow joint to the wrist (the ulna toward the body, the radius
      outside; one bone where the arm is too slim). Both arms, both sexes (hers had a smaller step). Only the arm
      layers change, pixel-checked against the committed art: m/f `-skeleton`, `-bicep-l/r`, `-wrist-l/r`, `-hand-l`.
      Staged in `ZeDUI/art/skeleton_arms_88/` with `_layout.lua.txt`.
    - **Build, after beta 5 ships:** copy the 12 PNGs into `42/media/textures/ZeD/body/` and the arm rows of
      `_layout.lua.txt` (the `bicep-r`, `wrist-r`, `wrist-l`, `hand-l` rects and the two hit maps) into
      ZeD_BodyFigure.lua's `M_HITS` / `F_HITS` / `M_HITMAP` / `F_HITMAP`. Don't rerun the whole export into 42/.
    - **Change note (the director's words, Nov 5 2026):** "Both male and female skeletons have had their elbows
      surgically repaired. Both are expected to make full recoveries."
    - **Installed Nov 5 (5876172f). QA PASS:** both figures at 3x, tinted parts on their own bones, the hit walk down each
      arm clean. The tabs ran on the male figure only and the Equip doll wasn't pictured; both draw the same parts.

89. **The Identity tab, Immersive and Simple (the director, Nov 5 2026: "Everything is either immersive or simple").**
    Immersive is the license, Simple is ZeD components (called License and Plain in the notes below and in v1). Design:
    `mockups/zed_identity_v2.html` (v1 before it); the art in `ZeDUI/art/identity/` from `tools/identity/ky_header.py`.
    **Approved as drawn (the director, Nov 5 2026, 6:28 pm: "No changes").** Held from Build until beta 5 ships.
    - **Weight** (the director: "as large as the name ... a plus or minus, depending on if it's going up or down. Both
      cards"): on every card the weight is the name's size and weight, at the name row's right (the narrow license:
      beside the surname; WGT leaves the small rows), then + gaining, ++ gaining fast, - losing, nothing steady, from the
      game's own Nutrition (isIncWeightLot, isIncWeight, isDecWeight), the sign in the accent.
    - **The header, in pixel art** ("the old art style"): 24 art pixels tall, two pieces pinned to the band's ends
      (`ky_head_left.png`: the state, COMMONWEALTH OF / KENTUCKY / OPERATOR'S LICENSE; `ky_head_right.png`: CLASS D and
      the BRAIN DONOR pill, the director's joke kept: "it's a zombie game, not heart donor"), drawn at a whole-number
      scale (the band's height / 24) with nearest filtering (`Atoms` nearest loader), the band filled with KY.blue with a
      lighter top rule and a shade bottom rule. Replaces `Kentucky-dl-head.png`.
    - **The narrow card stays a license**, laid out like Tennessee's vertical card (the director's reference, Nov 5):
      `ky_head_tall.png` (the three lines stacked); a 3:4 photo with OPERATOR / CLASS D, the permit, DL NO, SURVIVED big,
      ISS (the game's start date) and EXP (four years on) beside it; the name big (surname over forename); small rows
      (SEX, WGT, HAIR, STYLE, FACIAL, BODY, PROF, KILLS, FAV); the faded seal and `ky_donor.png` at the foot;
      `ky_bg_tile.png` behind the fields and `ky_watermark.png` (the state, large and faint). Picking the photo fills the
      whole card under the header with the full body; picking it again brings the card back.
    - **Accent** (the director): every colored word on the license, wide and narrow (the labels, the CLASS box, the
      permit, the weight's sign), is the player's accent, darkened for the cream card (62% accent, 38% black) so pale
      accents read. Values stay black, Survived For's and EXP's too (the director, Nov 5: the colored survived value
      "looks weird").
    - **Carry permit by profession** (the director: "veteran, police officer, maybe throw in a couple surprises. Not
      teacher."): Police Officer, Veteran, Security Guard, Park Ranger, Burger Flipper; Burglar's is stamped REVOKED.
      Wide: a rubber stamp over the seal; narrow: a filled box under CLASS D; Plain: a "Carry permit" row. (Kentucky
      only began issuing them in October 1996.)
    - **Plain** (the director: "no graphic, just ZeD components, for vertical and wide"): the avatar on the theme's
      surface, the name and weight, label / value rows (labels in the accent), no rules; a ZeD setup choice (Look,
      Identity card: License / Plain).
    - **Build, after beta 5:** IdentityTab.lua's two card layouts redrawn to the mockup; the tall layout's fields and
      photo replaced; the setting added; the permit table in one place.
    - **QA:** both styles at both widths, 1x and 2x and 1.75x at 4K, all nine accents and the three themes, the full
      body both ways, a long name, each permit profession.
    - **Built Nov 5 (e6188ce4, e453aab6). QA PASS in game:** both styles and widths, the half card at the Deck, weights,
      permits, real mouse on model and sky, the server's ISS. Build added: the photo holds still on this tab (idles off),
      the Equip doll keeps them (not yet seen by QA). For the director's eye: the half card, trait icons gone, the row in Look.

90. **American spelling everywhere players read (the director, Nov 5 2026: "spell color C-O-L-O-R and leave the U over
    in Europe").** color, gray, center, favorite, license, behavior. Design fixed its Nov 5 files (the MP mockups,
    MP_ADMIN_SCOPE.md, VEHICLE_TAB_SPEC.md, ky_header.py). Left for Build after beta 5: five lines in
    `42/media/lua/shared/Translate/EN/UI.json` ("Greyed" twice in UI_ZeD_Order_PickNone*, "colours" in
    UI_ZeD_Mods_HelpLabel, "colour" in UI_ZeD_GCh_zed_look_Text and UI_ZeD_GCh_whatsnew_beta3_Text), and
    `ZeDUI/workshop/license_block.bbcode` ("[h2]Licence[/h2]"; the live page already says License). The game's own
    keys (IGUI_char_Favourite_Weapon) stay as they are. Every change note and description from here on: American.
    **Done Nov 5 (5876172f). QA PASS:** the five keys read American as the game loads them; the license block too.

91. **The radial wheels redesign, for beta 6 (the director, Nov 5 2026, through QA: "Yes, add it").** The spec is the Claude
    doc "ZeD-GUI Radial Wheels: Build & QA Handoff" (https://claude.ai/artifact/4HtFjQfJExmaMQaQcJ8Yj3). Tap a D-pad
    direction to open, the left stick keeps walking, the right stick picks by angle, flick-release takes, the same
    direction or B cancels, four settings (Wheel open, Wheel commit, Wheel toggle mode, Wheel stick dead zone).
    - **Settled by the director, Nov 5:** Left and Right keep today's wheels (same slices, inner wheels, Tabs first),
      only the gesture changes, so chords and spread 44 stand. Stick click ships as an exception to the rule: it counts
      only with a wheel open and that setting chosen. Aim or attack with a wheel up closes the wheel, takes nothing, and
      the attack happens; the bumpers close it and open the windows.
    - **Inner wheels under the new gesture (Build's call):** a flick onto a slice with a corner triangle opens that ring
      in place; a flick there takes; B backs out one level; the same D-pad direction closes all of it.
    - **Read against what's built, Nov 5 (Build).**
      - The doc's "October mapping" is not what shipped. Shipped: GAMEPAD_SPEC (A left click, X right click, B back, Y
        windows, LB and RB the windows). The doc's QA line "A left-clicks, B right-clicks" and its paste-in section get
        corrected to that. "S119 lock" means the same current map.
      - Left and Right are the windows' tabs in the doc. Built: the action wheels of DPAD_WHEELS_SPEC (Character: Tabs,
        Weapons, Eat, Drink, Medicine, Sleep, Clothing, Use; World: Tabs, Map, Vehicle, Animal, Craft and build, Search,
        Lights and power, Zones). Those wheels are the only controller way to much of this: entering a vehicle among it.
      - Tabs do not fit eight slots: Character has 10 (8 + Cooking + Server on a server), World 10 (9 + Admin).
      - "No nesting" removes today's inner wheels: all of Social's gestures, Sit, Game speed, Zoom, View, Help, and every
        list of carried things.
      - Quick action chords (spread 44, QUICK_CHORDS_SPEC.md) find their action by wheel and place ("character:3" is
        Eat), and the default twelve use those places; players' saved chords in ZeD_chords.txt too.
      - Here and Now's open question is already answered by what's built: "Places never move" (DPAD_WHEELS_SPEC 2.6):
        every slice always there, off with its reason when it can't be done.
      - Hold is today's behavior; the setting keeps today's code path.
      - Haptics can't be done: the game has no rumble call and no haptics setting (checked in the game's code).
      - "Stick click" as a commit touches the standing rule that nothing in the world binds to L3 or R3.
      - The Select (ZeD) wheel is not in the doc: it follows the same settings (Build's call).
      - Walking with a wheel up: not yet known if the game itself stops the left stick while a wheel holds the pad.
        QA to settle on a pad. If it does, the wheel stops taking the pad and reads the stick itself.
      - The look isn't changing (the approved wheel, ZeD_Wheel.lua, stays, so mods that add slices keep working), so the
        doc's "mockup before code" step is skipped; the constants get a debug block for tuning on a real pad.
    - **QA:** the doc's checklist, corrected; then spreads 43 and 44 and the controller map if they change. Toggle mode
      goes on the Workshop page's Access list.
    - **Built Nov 5 (merged 5ee11292). QA PASS, scripted:** zedqa_dpad_wheels 147 pass, 0 fail, and ws, wi, wh, pg, qc. No
      real pad yet: the first real tap, walking with a wheel up, cruise control and flick feel are the director's to try.

92. **The dashes for Roadworthy: the missing lamps, an odometer and a trip odometer (the director, Nov 6 2026, from
    Neonvolt's request; QA's `HANDOFF_design_dash_indicators_20261106.md`).** For the next beta, not beta 6. Design done
    in `tools/dashpx/` (build.py clean, 19 dashes); `export_lua.py` not run, so nothing is in `42/` yet. The spec is
    `HANDOFF_design_dash_roadworthy_20261106.md`.
    - **Settled by the director:** a belt lamp on every road car; the race car gets OIL and WATER jewels only; the Dart
      gets a temperature gauge in its empty dial; miles on the plate, the player's units on the Simple dash. Design's
      call: lamps with nothing to show stay dark but for the key-on bulb check.
    - **Drawn:** belt on 7 dashes, hot on 11, oil on 4, the Dart's gauge; mechanical drums (odometer and trip, the
      tenths turning over) on every dial dash with a stem to zero the trip; the VFD and LCD odometers on cossette,
      luxury and dashelite, switching ODO / TRIP.
    - **Build:** export; the `drums` part; the `tripReset` and `odoButton` verbs; `odo` and `trip` on the car's modData
      with a starting mileage for found cars; the hot lamp in the bulb check; the Simple dash's Trip cell; later,
      the lamps wired to Roadworthy's states once QA has it running.
    - **The LCD glass at night (the director, Nov 6: "When it's in the dark, it's glowing white still").** Live today
      on the Dash Elite: its odometer and climate LCDs are redrawn in day gray at night with the key on. Fixed in the
      tools (night.py bakes a dimmer backlight in the bulbs' color; it lights only with the panel lights). Build:
      re-export, and `L.lit` added to the glass condition in ZeD_Plate.lua (the handoff's Night section). Can ship
      ahead of the rest.
    - **QA:** the handoff's nine steps; for the glass, the Dash Elite at night with the lights on and off.
93. **Police radar, a future build (the director, Nov 6 2026: "Cops and robbers. Cops and speeders.").** The police and
    sheriff dashes read the speed of a car in a narrow cone off the hood, for multiplayer roleplay. Nothing built, not for
    beta 6. Read from the game's code, not tested: the car's forward vector and every loaded car are there; time how far
    the target moved between two reads rather than trust getCurrentSpeedKmHour on a car this client doesn't drive. Range
    is capped by the loaded chunks, which shrink with the window, so set one fixed range below that. Check line of sight
    yourself: the game won't stop a reading through a building. Proposed: cars within sight and a short fixed range only
    (the director hasn't ruled on it; reaching past what the player sees would remove the game's stakes). The director
    still decides where the readout sits (on the dash or above the siren controls). Needs two players on a server.
94. **The Dash Elite odometer's unlit figures, after beta 6 (the director, Nov 6 2026: "That's a little problem"; okay
    for this release, no QA round for it now).** At night with the panel lights off, the window's unlit marks read as what
    looks like an E, a single quote, two half pipes, another single quote and another E, in the dark. The director wants
    that fixed; the unlit marks should be four 8s, and QA's picture (ZeDUI/qa/archive/dash_elite_odometer_b_20261106.jpg) shows
    five figure spaces. Look at it with item 92's Dash Elite LCD odometer, which draws six figures, so the figure count
    is settled once.
95. **After beta 6: German cards and clips left over (QA, Nov 6 2026, 101 pictures, no layout breakage).** "Sent as #16.
    You'll see when an admin opens it." is untranslated; "1 x Axe an du" should be "an dich"; the item search says
    "Keine passenden Tickets"; the Bans heading "Jemanden offline bannen" runs into its hint; the player card shows
    English occupation, trait and skill names; dates stay "Nov, 9:14 PM". Also: the Server tab and the ticket cards end
    their draw with one clip more than they start, as the Admin tab did (AdminTab.lua:337-343, ZeD_TicketCards.lua:2331-2339,
    ServerTab.lua:285-316). The World window now clears it for added tabs; move the clear to the tabs themselves and find
    out why the Character window survives it.
    **Build, Nov 7 2026: the clip half is done, for QA (the German half is still open).** The Admin tab, the Server tab and
    the ticket cards each clear their last clip at the end of their draw, and so do the Evolving Traits World, Appearance
    (SPNCC) and Traits as Skills tabs; the join screen's extra clear after a card is gone. The Evolving Traits World and
    Traits as Skills details set one clip, not a second one inside the first, when they scroll. The World window's clear
    after every tab stays as a safety net. Why the Character window got by: the inventory list it draws after the drawer
    starts with one clear of its own, which took off one leftover clip; two would have hidden it (see 97). QA reads, at 4K
    1.75x and Deck 1280x800 Auto: World window > Admin tab (home list, Tickets, an open ticket, a player-list pop-up) and
    Character window > Server tab (list, an open ticket, typing in a card's field), each with and without an item card
    open, for the tab icons on the right, the help line, the inventory list and the footer; the join screen's community
    card, its scrollbar and buttons; in the compat rig, the Evolving Traits World, Appearance and Traits as Skills tabs
    with a row whose details scroll (tab header, Find mark, both scrollbars, tab strip, footer); the Ranch page as a
    regression check. Sims: ticket_cards_sim (every Admin and Server frame ends with the clips it began with),
    tab_drain_sim.

96. **After beta 6: a code review and in-game QA of beta 6 (Claude on the director's Mac, on 42.21, another account,
    Nov 6 2026).** Every finding, with file, line, QA's check and a fix idea: qa/archive/REVIEW_BETA6_EXTERNAL_20261106.md. QA read
    the code and the 42.22.2 jar, no game run. The director's order for the next build, Nov 6: the first seven below. A
    dedicated server throws a font exception about three times a second for as long as it runs (in our own server log);
    safehouse invitations vanish, as the game's safehouse id differs by machine; every armed hit logs a Lua error; muted
    players still talk with /all, /s, /y and /w; safe mode leaves invitations with no answer; clothing cards read 0%
    protection. "Others can't tow" works on 42.22.2 and fails on 42.21: the two-argument call suits both. Any fix must run
    on both versions. Wheel RT: the director is fine with it, no change. Animals tab, confirmed in game at 4K and Deck: the
    Ranch page has no tab icons and no footer, the Admin bug again, since f59ffdc8 (beta 5 and 6). ZeD_WorldWindow.lua:4152
    clears extra clips for added tabs only. Picture: qa/archive/animals_ranch_rail_deck_20261106.jpg.

97. **After the beta 6a hot fix: what the outside review left (Build, Nov 6 2026).** All of 96 went in on main at a60c4472 except these. Too big for a hot fix: split-screen positioning and per-player server state; Death then Restart on ZeD's own windows; the getTextManager proxy. Narrowed: the Steam ID check still lets about 15 neighbors through. Code nothing calls: formatWeaponMeta and formatFluidMeta in ContextMenuRegistry. Small follow-ups: the Character window has coverClear and no drain, so Journal > Recipes under a card may lose its list; send every correctAndSaveModOrder through one filtered helper (Undo changes and Load after throw with an uninstalled mod listed, as in beta 6); clear KillTracker deadLog once a weapon kill counts, as a reused zombie can read as a fire kill; RADIAL_WHEELS_SPEC.md line 58 needs the centered start for Hold with Flick-release. Second-player checks are in the merge note to QA. Build, Nov 7 2026, for QA: the Character window now clears what a tab leaves on after it draws, as the World window does, counting the clips an item card's cover puts back. The fault was real: under a card, Journal > Recipes with a recipe picked left two clips on and the inventory list's one clear took off only one, so the list and all drawn after it would vanish. tab_drain_sim runs both windows' real drain over tabs with 0 to 3 clip pairs, a leftover clip and a throw, with and without a card. QA reads, at 4K 1.75x and Deck 1280x800 Auto: Character window > Journal > Recipes with a recipe picked and an item card open, category dropdown open too (inventory list, container strip and card stay); then Health, Skills, the Journal sub-tabs, Identity, Equip, Radio and Cooking with a card open (nothing beside the drawer flickers or stays gone).

98. **After beta 6: the survival guide's ads (the director, Nov 6 2026: "And with that, the ads are done. We can build
    a handoff").** 34 ads for the Full look's left-over pages and fillers (3 full, 7 half, 12 third, 12 quarter; the
    house ad joins the full-page rotation), each at most once per book, the NOTES block when they run out; Simple gets
    none. The handoff: HANDOFF_design_guide_ads_20261106.md (the Lua list, the slot changes in
    ZeD_SurvivalGuideBook.lua, the seeded deal, QA). The art: ZeD_design_refs/ads/final/ (2x PNGs, ink on
    transparent), to 42/media/textures/ZeD/guide/ads/. The plan and every round of notes: GUIDE_ADS_PLAN.md. Open for
    QA: whether 34 ads cover every slot at each text size.

99. **For the next beta: two small faults (the director, Nov 6 2026: "Wait for the next one. I really want to get this thing uploaded").** Not in beta 6a, as either would want a regression. Locks: padlocks and combination locks open in a full card; they should open in a half card. The Z menu: on the main menu, Z in the toolbar still shows version 0.1.1-something; it should show the current version.

100. **Closed: not ZeD's (the read of Dec 23 2026).** **For later: EquipPacket in the server log (QA, Nov 6 2026).** "Wrong player connection index" repeats during multiplayer runs: 505 lines in one beta 6a run, mostly while teleporting, 302 in one run on Nov 5, so it predates the hot fix. See qa/archive/QA_BETA6A_20261106.md. Build, Nov 7, from the logs and the 42.22.2 jar: the client log has a matching "EquipPacket.set get invalid arguments" warning for each server line (217 each in the 22:56 run), starting seconds after the kit's /teleport. The client builds an equip message without a player (setData wants one IsoPlayer), so the server reads index -1 and drops the packet. ZeD never sends one: no sendEquip or equip packet anywhere in 42/; sendEquip does nothing on a client; the game's own hand update sends only for a local player with the right arguments. So the sender is game code we haven't pinned (IsoGameCharacter.tryPerformDropHeldItem is the one left in the classes read). Proof it isn't ZeD: the same teleport run with ZeD off; if it stays, it's the game's, for the TIS report.

## Test process

- **QA, Nov 2 2026, the t16 pre-upload pass (the mod code at 361d0b6; nothing in 42/ changed after it).** Full 4K
  regression 97 / 99, 0 fail, 0 timeout (qa/regression/2026-11-02_t16_4k.md). Two warnings, both seen before: wpt
  "8 hold A moved the hammer out of the crate" (hold A marks rows now, so the test expects the old quick use), and
  dke's dart "key reads start with the key in, engine off" with "the key never read START" (the same slip hit primani
  and race in t15pre_800L; a timing slip in the test, not the dash). Short 720 and Deck passes 4 / 5 each, the one
  warning the same wpt line (2026-11-02_t16_720_short.md, _800_short.md). Staged with stage_workshop.ps1 into
  Workshop/ZeD-UI (item 3824968485, QABridge and TestInventory left out). The staged Contents folder shadows the dev
  mod: remove it after the upload. **Uploaded Nov 2 2026 (the director); tag v0.2.0-t16 at 6ab5413 (game code as tested at 361d0b6), backup D:\ZeD-UI backup\2026-11-02-t16 (QA save, zed_backups, workshop.txt + preview.png), Contents removed by the build session.** Restaged by the build session with -Version 0.2.0-t16 (the mod list
  read 0.1.1242300k before), and the description's version line now says "shown in Mods" only: the desk's About
  row shows the game's build, not ZeD's. Every upload: stage with -Version 0.2.0-tN, and write that build's
  tester_description into Workshop/ZeD-UI/workshop.txt (staging keeps the old one).
- The release check (before every upload, about 5 minutes, pass or fail): right-click opens the
  menu, both windows open, an item moves, the controller works, the watch reads the time. Not
  built yet.
- The full pass's own problems (found in the t13 run, Oct 30): world_pad_take depends on where
  the Eraser sits in the QA character's bag; two_widths depends on the test before it leaving a
  card open; dash_green's fire truck won't pass 2 km/h at the drag strip; px_icons has a first-run
  fluke. The dashboards take 15 of the pass's 57 minutes. The QA save drifts between runs.
- Washers and dryers (zedqa_laundry, Oct 30 at 3ed5369): not checked. The test sets the machines down two
  squares from the character, outside the World window's reach, so they never appear in its container
  list (the shot shows only Ground) and every check after the first few fails on that. The test needs
  the machines within one square. The game's own messages also show Java errors when a set is placed
  before it has a square (zedqa_rtv; test order, not the mod).
- The QA character has lost its deep-run state (Skills mostly 0, 11 days survived, light bags).
- The QA save's grid (Oct 30 at 1355c3f): ElecShutModifier reads 99999 and the world's power flag reads on
  both before the first script and after the last (zedqa_power_probe.lua, pw0 / pw1). The scripts put back
  what they found, but what they found was already raised: an earlier run left it so, or the save was made
  that way. The save is not at no grid. Restore it from the D: backup's QA save, or set it back once by hand.
- The second pass at 1355c3f: zedqa_laundry and zedqa_rtv now reach their machines and sets (indoors, on
  the grid). rtv: the antique's dial, knob push / pull and the controller pass; the house radio and TV
  resolve to their faces; the battery, headphone and disc / tape lists by controller open and return
  focus. Still not seen: a picture, a sign-off and the station logos (every station was between
  broadcasts at that hour: standby on 2 to 11, bars on 12 and 13). Its 19 Java NullPointers are still
  vanilla's (a set given its device data before it is on a square). zedqa_segbars finishes before the
  bridge logs its run line, so the runner never sees its DONE and stops (a TIMEOUT that is not one).
  Fixed (c5090f6): it now passes.
- The third pass at c5090f6: the segmented bars with 400 different things on the ground (400 rows):
  11.2 ms a tick still, 11.9 ms scrolling, against 8.4 ms empty; one 45 ms frame, no stutter. The
  pen registered this time: its food and water bars are in zqa_bars_animals_zone.png (the pen's
  overview). The 400 included things the game itself cannot draw on the ground (551 of the game's own
  errors while they lay there; zedqa_bars_look should pick tools and weapons only). The grid still reads
  raised at the start and end (ElecShutModifier 99999, power on).
- The QA save's grid switched off (director, Oct 30: "switch it off"; zedqa_grid_off.lua): every backup
  since Oct 28 had ElecShutModifier 99999 (power never shut). Now 0 and the world's power flag off; read
  back after a restart (0, off). Tests that need power raise both for their run and put back "off". The
  D: backup of Oct 30 refreshed with it.

## Confirmed

Items QA has confirmed in the game in full (their history stays in place above; Nov 2 2026, build's tidy, item 75):
2, 3 (one gap: the ham at 1.5), 18, 19, 21, 22, 23, 24, 25, 27, 28, 30, 31, 32, 33, 34, 35, 36 (its first fixes), 37 and
41 (by script; hand checks open), 39, 40, 42 (its a-f), 43, 44 (but the column rule), 45, 46, 48, 49, 50, 52, 53, 55, 56,
65, 67, 69, 70, 77. The beta items' states are on each item under "## Beta".

101. **After beta 6a: the second outside review (QA, Nov 7 2026; qa/REVIEW_BETA6A_EXTERNAL_20261107.md).** Medium: every weapon
    kill filed as an explosion and the Journal header counting it twice (KillTracker.lua:154, JournalTab.lua:393; checked by
    bytecode on 42.22.2). Low: firearm facts throw in formatFirearm (ItemCard.lua:86, AmmoType object); ZeD picks left off
    when ZeD-GUI is switched off and on; a held second Accept says the invitation is gone; a release plus re-claim logged as
    an owner change. Design for the director: Check stats and the Admin tab's other game windows are still the game's UI.
    The director, Nov 7 2026: "Next beta" (no beta 6b for these).

102. **The next beta, built overnight Nov 7 2026 (Build, while the director slept; QA testing each merge).** On main:
    the ads (98) at 9f0c211b; the fixes at a60a0399 (101 in full, 99, 97's leftovers, 95, the book card's Progress row from
    QA); the dashes (92, 94) and the house ad fit at 44df3931. Each part reviewed by separate reviewers; all 20 sims pass.
    Not built: Check stats on a ZeD card (the director's call), police radar (93), Roadworthy wiring (QA hasn't run it).
    - **For the director:** (1) the guide's thirds run short: 19 to 30 third-size feet per book get NOTES, and at Large
      text some halves and quarters go unused and two whole pages get NOTES (QA's counts, 4K, Nov 7): more thirds, or
      let the smaller feet take halves or quarters? (2) The First Days checklist never prints at Small text (no First
      Days page has a third free), as before the ads. (3) Old characters' Explosion kill count (mostly mis-filed melee and
      gun kills from beta 6a) moves to Other once; easy to drop before upload if not wanted. (4) The Identity tab shows the
      game's own kill count (as vanilla's Character Info), which leaves out fire kills; the Journal adds them. (5) The dashes draw the key at OFF while it sits in the lock, but a key in the lock powers the
      electrics (the game has no separate ON), so every lamp lights in the bulb check with the key drawn at OFF (QA, Nov 7):
      draw the key at ON whenever it powers the dash?
    - **The director's answers (Nov 7, morning):** (1) "Sure, use more third size ads": 32 more thirds, lineup in
      GUIDE_ADS_PLAN.md (Batch 5); whole pages with no full ad left now take a half or quarters and a third before NOTES.
      The director also asked whether the contents page runs too long or needs more than one page (measured, see below).
      (2) "I want the text to print": the First Days checklist prints once at every text size. (3) "Do the most
      accurate thing" on old Explosion counts. (4) Identity and Journal kill counts "should match". (5) The key in
      the lock, engine off, is in accessory mode: an ACC position to the left of OFF, the key drawn there; ON when
      running.
    - **Built and on main (Nov 7, 352d9df3), each reviewed twice, all sims pass:** the thirds' pictures wait for
      another day (the director: "Gaps can print as notes as before"). The First Days checklist prints once (a filler
      with room, else its own block at the chapter's end); whole pages past the full ads take a half or pair and a
      third. The contents runs onto as many pages as it needs ("2-3 pages, however many pages it needs"), whole rows,
      long blurbs wrap; with an even count the page before the introduction is the publisher's house ad (the
      director's pick), never dealt again. One total (KillTracker.total) for the Identity tab, the Journal and the
      death screen; old saves' rows rebuilt from the game's count (the old weapon rows were hits, not kills) so they
      add up to it. ACC on all 18 key dashes, the key at ACC with the engine off, ON running, START cranking; the
      Simple dash says ACC (the race car's switch still says Off). The offline card's role row wraps (296d3a91).
      Gallery spread 46 needs a new capture (the contents spread changed). Not yet run in game.
    - **Known gaps:** ZeD picks come back only when ZeD-GUI is turned on by its own row, not through a folder or
      separator box or Turn all off; split-screen's second player doesn't save dash miles on a server; on a server the
      dash ash tray is per player and session; FR and HU month words keep a capital (shared Journal keys; native pass).

103. **The survival guide's copyright page (the director, Nov 7 2026: "I want to do a similar for the survival guide, make
    sure the writing style is the same").** Like the znix manual's title spread: the copyright page left of the title
    page, in the blank's place, the small print set low, line for line the znix page's text with the guide's names;
    "Publications LLC both" (the division gets LLC on the copyright page and the title page); first edition 1984
    ("Copyright © 1984, 1987"). The text, keys and layout: HANDOFF_design_guide_copyright_20261107.md. Open: whether the
    house ad's coupon address takes the LLC too.
104. **The desk's notes and mail (the director, Nov 7 2026, for later, not beta 7).** Two apps on the main menu's desk
    computer. (1) **Notes:** a sticky note on the desktop the player can edit, or text files they make that save on the
    desktop. Doable in Lua alone: ZeD already writes its own files under Zomboid/Lua (getFileWriter), so notes would
    live there, per player, and survive updates. Uses: server addresses and passwords' hints, seeds and sandbox picks,
    mod lists, a run's plan. (2) **Mail, for multiplayer:** players and admins write to each other outside a world.
    Engine limit: Lua has no network of its own, and at the main menu the game is connected to no server, so nothing
    can be sent or fetched from the desk itself. What can work: mail kept on the server, sent from inside the world
    (also to offline players) and handed over when they join; the desk shows the mail last received from each server
    (a copy saved on the player's PC) and queues replies that go out on the next join. Nobody found doing either
    (Build's search, Nov 7: nearest are in-world note mods, a mod-update alert on the main menu, an answering-machine
    mod); design is the director's own either way. The director's picks (Nov 7): notes as both, one sticky note
    always on the desktop plus a notepad whose files sit as icons on the desktop; mail as described (server-kept,
    read on the desk, replies sent on the next join). The director: "email back then, you would dial in to connect,
    to send and receive. So most of it was done offline." So joining a server is the dial-in: the outbox goes and the
    inbox comes on connect (a modem-style send/receive moment is the design's to decide); reading and writing are
    offline on the desk. The notepad's name (the director, Nov 7): **CletusWorks**, after ClarisWorks (1991, the
    all-in-one on every school Mac in 1993): the desktop icon reads CletusWorks with a page-with-writing picture, the
    window title "CletusWorks Notepad", so the joke is there for those who know and the plain word for everyone.
105. **Closed: the read of Dec 23 2026 found nothing left to build.** **The gallery for beta 7 (the director, Nov 7 2026: "Anything out of date there we should update before we upload
    the next beta at 1pm PST"; "Why alt tab to a wiki when you could F1 to live rules and data? That needs to be on the
    46 survival guide").** Before the upload (design, not committed): 52's two arrows that missed since the Nov 6 retake
    now land on Ask the admins and Turn PvP on, its paragraph follows the Server tab's order, and both figure captions
    clear the prints; 46's right-hand sticky is the director's line, and Figure 46-2's caption clears its tape. After
    the upload, QA's retakes: 36 (the taxi with ACC, the odometer and trip), 61 (the Simple dash's Trip cell and ACC),
    05 and 14 (optional), 46 (two pages with ads; the copyright spread once 103 is built), and about 15 captures for new
    multiplayer spreads (tickets, the Player card, the join rules, the safehouse and faction cards, invitations, the
    Log, chat report and mute). Where the new spreads go is the director's call. HANDOFF_gallery_beta7_20261107.md.
106. **The debug Lua console in ZeD's own parts (the director, Nov 7 2026; next in the queue after the current one
    merges).** The game's debug-mode console (only with -debug: run Lua, read errors and output) rebuilt from ZeD's
    atoms and molecules as a ZeD window: the typed line, history, the output and error list, controller parity (the
    pad keyboard), safe mode hands back the game's own. Find the game's console class and what it offers first.
107. **MOVED OUT, Dec 9 2026 (Hermit, after the first TV run): "let's just make the split screen an add-on and fuck with that shit later." Not in 1.0.25; the switch stays off (ZeD.splitWindows false, no ZeD_splitview_on.txt) and the code stays in for the add-on to turn on. The two-player run was never reached: the Steam launch loaded the Workshop copy, which has no RC3 fix.** **Split-screen: ZeD's own windows for every local player (the director, Nov 7 2026: next, before Dec 1).** **Back on for 1.0.24 (the director, Dec 6 2026, after a Workshop comment that the second player gets the game's own interface): "It won't go into 0.22. It'll go into the one after that." Built S0 to S4 plus the per-player highlight and theme, on hold since Nov 13 (cbff40c58) with the switch off (ZeD.splitWindows); first an audit of what landed since for player-1 assumptions, then the switch on and a two-player run.** The Nov 8
    build gives player 2+ the game's own windows (no sharing) and a belt and dash each. Next: FocusManager,
    BumperChord and InputModeDetector per player, then one Character and World window per player placed with
    getPlayerScreen*(pn), then the ~105 no-argument getters; the player-1 map is in the known-issues branch report.
    - **Audit, Dec 7 2026 (Build, after the 1.0.23 upload; d0915d5b9):** four readers went through the 275 files changed since the hold (cbff40c58). Fixed, switch still off, player 1 unchanged: a mouse press no longer closes the second player's lists (ZeD_Popups P.onPress); Focus.modalUp(pn) per player (a prompt on pad 2 no longer stops player 1's pair); Escape takers take only player 1's window (map pop-out, keyboard map, Lifestyle playlist and workbench, TIYL journal); the seat pop-out, PopClear.spot, the keyboard's close question, the keyboard map and the playlist import question sit on their player's part (ZeD.playerRect); the belt's watch box acts only on player 1's belt (the one watch panel is player 1's); the PvP marker opens its own player's Server tab and keeps its state per player; the map's admin menu and Teleport use the map's player; the TIYL journal unpauses only when no other book is open; the workbench's Emote/Shout keys count only for player 1; the paused glass, use-block and pad hold per player (ZeD_PausedLook); the special tip fits player 1's part; Loot-all and the laundry chain kept per player; Lifestyle Ambitions leaves the mod's own window with two players; InventoryPicked passes the player to the grid choice; the item tip card keeps the first asker in a frame (no flicker between two players). split_view_sim 23 -> 32 checks. Left as known limits: one watch panel (player 1's), one chat window, the TIYL milestone opens player 1's journal, two players inspecting one car share the look (MechanicsTab INSP), AnimalsTab zones draw with the mouse. Next: the switch on and a two-player run (keyboard and mouse plus one controller).
108. **A drawn controller for Options > Controls (the director, Nov 7 2026).** The Nov 8 build ships the controller map and
    live test with a plain System 7 box pad; design draws a proper pad in ZeD's pixel art to replace it.
    Mockup v1 (https://claude.ai/artifact/MuRp9cLozPDkPFvq6tczhs, ZeDUI/mockups/zed_controller_v1.html), the director,
    Nov 12 2026: toned-down beige plastic (here and on the quick wheel's Controller map); Xbox pads with the left stick
    up top; the game's actions on each label (the list beside the old drawing goes; a click opens the pull-down); one
    drawing everywhere (the Controller map uses it too). Approved the same day (the director: "controller approved");
    Build is drawing it in the game.
    - **Built (build, Nov 12 2026), QA to confirm.** ZeDUI/workshop/controller_map/pixel_pad_v2.py is the mockup's
      drawing in Python (pixel for pixel against the mockup in headless Edge, every set, layout, plastic and lit state)
      and writes 42/media/textures/ZeD/pad/: the resting pad per button set (188 x 106) and its parts for the live
      test. Xbox and Nintendo pads have the left stick up top, PlayStation and Steam Deck the D-pad (the Deck and
      Nintendo face buttons are dark discs with light letters, as their button pictures; Nintendo's letters where its
      pad has them). ZeD_PadFigure.lua draws it at whole multiples: Button map and test (5 at 4K and 1.75, 2 on the
      Deck) with a label and leader per part (13 stops), the live test in the accent (pressed buttons sunk in, caps
      moving, triggers filling with a percent, the sticks' dials), a click or A opening the actions pull-down (the
      sticks and the D-pad ask which element first; B steps back); the Controller map draws the same pad (4 at 4K, 1
      on the Deck) and controller_map.png is gone. 30 strings in 28 UI.json (machine drafts). Sims: pad_figure_sim
      (new), mainmenu_vanilla_sim. QA: zedqa_run.ps1 -Manifest ZeDUI/tools/qa/pad_figure.txt at 4K and again with
      -Mode windowed -Width 1280 -Height 800; the live test with a controller in hand (the MANUAL lines it prints).
109. **What players leave the game to look up, and what ZeD still owes (the director, Nov 7 2026: "Put the gaps on the
    punch list. This is awesome.").** From the director's research report, RESEARCH_alt_tab_lookups_20261107.md: players
    alt-tab mostly for crafting and the map, then the exact numbers behind the character (moodles, XP, what a skill
    level unlocks), then what the game hides on purpose (the TV schedule, infection odds, loot). Its split is ZeD's
    rule: what the game shows badly, ZeD shows well; what it hides on purpose stays the game's to give. Already done:
    the crafting card names most of Build 42's gates (Known or Unknown with How to learn, Needs, skill level, Use
    station, the Surface badge), skill cards show exact XP, sandbox settings say what a change does, and the guide reads
    its rules live.
    - **What can I make with this,** on the item card: the recipes that use the item. Design found no such list in the
      strings or the client code; Build confirms. It is the feature behind Craft Helper and Neat Crafting, the two
      biggest information mods.
    - **What each skill level unlocks,** on the skill card or a rules page.
    - **Moodle thresholds,** a rules page of the game's own numbers.
    - **The hidden facts open with a find (the director, 6:00 PM):** "I can show you the TV schedule, but you have to
      find the TV magazine first." The guide says what more it could show and what to find for it. The game already has
      the magazine: Magazine: TV Monthly (Base.TVMagazine), on side tables, desks and counters, in closets and bags. By
      preset (the director: "It's the difference between hardcore vanilla and vanilla access"; 6:05 PM: "Vanilla plus
      gates them. Only vanilla access. Vanilla access is a mode with less mechanical barriers and more automation." and
      "It's like accessibility and all access behind the scenes all in one."): Vanilla and Vanilla Plus keep the facts
      behind the find; only Vanilla Access shows them without it; a ZeD setup addition holds the choice for Custom.
      Build finds where the game keeps the schedule (its broadcast scripts) so the page reads it live, like the rules
      pages. Open: whether the find is reading the magazine (as with recipe magazines) or carrying it; which find opens
      the infection odds (prefer what the game already spawns: a new item adds loot, a systems change). Never a live
      "you are infected". Design proposes the same split for where a recipe is learned: Vanilla and Vanilla Plus say
      "Find recipe magazine or schematic", as now; Vanilla Access names the magazine.
    - **The map:** the Maps tab and paper maps keep the game's own reveals; later map work stays to the look, the key
      and readability.
    - **Pause when the window loses focus** (characters die while their player reads the wiki): Build checks whether Lua
      can see the game window's focus; if it can, an opt-in single-player setting in ZeD setup.
    - **For the Workshop page:** on a controller, alt-tabbing means putting the pad down for the mouse, so an in-game
      answer is worth more to pad players. Pairs with spread 46's sticky, "Why Alt-Tab to a wiki when you could F1 to
      live rules and data?"
    - **QA:** the Full-look guide at 1366 x 768 (small screens were the first casualties of the vanilla crafting
      window).
110. **One phrase for the two forms (the director, Nov 7 2026: "can we come up with a common phrase? It seems like each
    has a different word. Some of them have the same, but I think that could confuse some players.").** Today ZeD
    setup's *Full or simple* rows say Full (Belt, Devices, Watch, Dashboard, Survival guide, Mods screen) and Verbose
    (Action bar), the Identity card says Immersive in Look, and Context menu (Icon strip / List) and Equipped items
    (List / Doll) sit in the section too. The director's picks:
    - **Immersive / Simple** on every row drawn either as the thing itself or as a plain card, and the section renamed
      *Immersive or simple*: Belt, Devices, Watch, Dashboard, Survival guide, and the Identity card, moved in from Look.
      All six take the one key UI_ZeD_Settings_Immersive (five borrow UI_ZeD_Settings_BeltFull today), and each help
      line reads "Immersive: ... Simple: ...".
    - **Detailed / Simple** for the two rows whose rich side is more information, not a thing drawn, and both move out:
      the Action bar to HUD (Verbose becomes Detailed), the Mods screen to Windows (Full becomes Detailed).
    - **Context menu and Equipped items** move to Windows, next to Inventory (List / Grid): they choose a layout, not a
      form.
    - **Strings:** UI_ZeD_Options_ZedForms; the Belt, Devices, WatchStyle, Dash, Guide, ActionBar and Mods tips;
      ActionBarVerbose; the guide's ZeD setup chapter (UI_ZeD_GCh_zed_setup_Title and _Text) and the beta 3 what's-new
      line. Every language, as the project's labeled AI drafts. Saved choices keep their values: no option changes its
      place in its list. The presets don't change (Vanilla Access still picks Simple).
    - **Then the gallery (design):** 12, 26 and 31 say Verbose; 46 says Full; 48 lists the sections; 61 is the whole
      spread, with a new capture of the section.
111. **Minimal Sidebar works with ZeD's belt (the director, Nov 8 2026: "Make it work"; after the light week).** QA's
    test of Belisar's three mods (ZeDUI/qa/COMPAT_BELISAR_20261108.md): no errors, nothing handed back, but Minimal
    Sidebar has no effect: ZeD's belt wraps the sidebar render, so the mod's fade never hooks a button (0 of 14). Give
    the belt a hook so the mod's fade (and its settings) apply to ZeD's belt; HOOK_MAP row and a QA script with the
    mod on.
112. **Dual pinning: each half of the Character and World windows rolls up and pins on its own (the director, Nov 8
    2026, from FAIV's report on pinned windows in combat; build now).** "Each window needs to have dual pinning. So each
    half rolls up independently, and each half can be pinned independently on each window. Clicking on a tab, or
    clicking on the inventory tab still folds the tabs in, though." Rulings: a pinned half stays exactly as it is (no
    aim or click override); the inventory side and the tab drawer side each auto-roll with the pointer (2 s after it
    leaves, or on aim) unless that half is pinned; one pin per half, each in its own part of the title bar; on aim the
    unpinned half rolls and the pinned half stays; on a pad both pins are stops in the focus ring, A toggles. Example
    that must work: the World window with the map tab pinned open while its inventory side and the Character window
    roll with the pointer.
113. **Beta 9: the rest of the Mac rig's outside review of beta 8 (the director, Nov 8 2026: "Hotfix the two, then add the
    rest to b9").** ZeDUI/qa/REVIEW_BETA8_EXTERNAL_20261108.md items #3-#18 and its review-only list; #1 and #2 ship
    as hotfix 0.3.0-beta8a. #9 stays (the Nov 7 ruling). #14: Follow Metric (the odometer and trip show km with KM/H;
    display only). Being built on a branch off main.
114. **The main menu desk's sticky note can be dragged and closed (the director, Nov 8 2026, beta 9).** "Being able to
    drag the note around to other spots on the desktop or close it would be nice." Drag it anywhere on the desktop with
    its place kept, a way to close it, and a way to bring it back. Design questions (where the close sits, how it comes
    back, controller) go to the director as multiple choice before building. Ruled Nov 8: a small X close box in the
    note's corner (System 7 style); a 'Show note' item in the desk's menu bar brings it back where it last was; on a
    pad the note is a stop, A picks it up, the D-pad moves it, A puts it down, Y closes it.
    - **Build, Nov 10 2026: done, waiting on QA in the game.** The director, Nov 10: on a pad X writes on the note (A was
      typing; it now picks the note up). Mouse: the note's top strip drags it anywhere on the desktop under the menu
      bar, kept where it is let go; the X box at the strip's right end closes it (pressed and released on the box).
      ZeD menu > Show note (after CletusWorks Notepad, gray while the note shows) brings it back where it last was.
      Pad: the note stays a stop; A picks it up (its shadow lengthens), the D-pad moves it 16 units a press, A puts
      it down, B or Escape puts it back where it was picked up, X writes on it, Y closes it; the foot's prompts say
      so. Keyboard: Enter on the note still writes. The place is kept as fractions of the desktop (so it outlasts a
      change of screen size) in `Zomboid/Lua/ZeD_desk_sticky_place.txt`; a note never moved keeps its spot at the top
      of the left column, and once moved the column closes up under it. ZeD_DeskNotes.lua, ZeD_MainMenuDesktop.lua,
      ZeD_MainMenuNotes.lua. New words: Show note, Pick up, Put down, in all 28 languages as machine drafts (Write and
      Close are existing keys). Sim: desk_sim's "114" section, desk_sim 159/0.
      **Check (QA, Mac):** drag the note by its strip to the desktop's middle, quit to the desktop and start again:
      it's where you left it; drag it past each edge: it stops on the desktop; close it with the box, then ZeD menu >
      Show note: back where it was; on a pad, select it, A, D-pad a few times, A (kept), A, D-pad, B (put back), X
      (keyboard), Y (closed); at 1x and 1.75x.
    - **QA, Mac, Nov 10 2026 (test 2): drag, edge stop, close box, Show note and the place kept after a restart ok;
      one fault.** Dropped in the top left corner it lay under CletusWorks and Mail, which hid it, and its strip could
      not be grabbed again. **Build, Nov 10:** a moved note is laid out after every icon, so it draws over them and its
      hit is the last registered (the desk's pointer takes the last hit under it). desk_sim 161/0 (both new checks fail
      on the test 2 code). Pad, 1.75x, Light and High contrast not run yet. In test 4.
    - **QA, Mac, Nov 10 2026: ok.** Dropped over CletusWorks and Mail it draws on top, and its strip still drags it out.
      Pad, 1.75x, Light and High contrast still to run.
    - **QA, Mac, Nov 10 2026 (1.75x at 4K): drag, edges, Show note and the restart ok; two faults.** (1) A click on the
      close box also lit CletusWorks under it. It was the close moving the selection to the next icon, meant for the
      pad; with the mouse nothing is selected now (desk_sim 162/0; the new check reads cletusworks on the old code).
      (2) The empty note's "Type a note here." stays one large size whatever the scale ("Type a" at 1.75x, "Type" at
      1x), like the Journal's "Search lists...". The game's placeholder keeps its own fixed face; ZeD's entries only
      switched their typed text. **Build:** ZeD draws the placeholder itself (ZeD.Text.ownPlaceholder,
      Overrides/TextScale.lua) in its F2 face at the scale: wrapped on the note, cut with an ellipsis in one-line boxes;
      used by the note, every ZeD search field and the chat box. **Check (QA):** the empty note and the Journal's
      search at 1x and 1.75x: the whole hint, ZeD's size. Also seen: the list menu draws under the debug Lua console
      (only with -debug), not looked into.
    - **Superseded by 142 (Pasties), Nov 10 2026:** the one note became many, made from an icon; Show note is gone.
115. **Bug reports hide the player's account name (the director, Nov 8 2026: "Hopefully yes"; beta 9).** ZeD_Messages.lua
    reportHeader / report / reportOne / reportAll and the Messages window's Copy / Copy all replace the Windows user
    folder (C:\Users\<name>\ and the forward-slash form -> ~\) and the Zomboid folder (getMyDocumentFolder -> ~/Zomboid)
    before copying. Ruled wording ("Plainer"), shown in both places, the copied report's last line and beside Copy:
    "Your user name is taken out of this report. Files like console.txt still have it: look them over before you post
    them." Every language as the project's labeled drafts.
116. **Ellie's Tattoo Parlor V4 with ZeD's Make Up rows (Mac rig compat retest, Nov 8 2026; beta 10 unless the director
    says sooner).** ZeD's Make Up rows read the mirror rule through the game's make-up menu; the mod's patch of that menu
    (ETPMakeUpUIFix.lua:9) errors on ZeD's stand-in item, so ZeD falls back to "needs a mirror". From code reading. Give
    the stand-in what the mod's patch reads, or read the mirror rule without the patched menu.
117. **[B42] Custom Map Labels reads the game's map at start (Mac rig compat retest, Nov 8 2026; beta 10).** One error at
    game start (CustomMapLabels.lua:93): it opens the game's map to read labels, ZeD opens its own map instead, so the
    labels are never read. Let the game's map object exist for a mod that asks, or guard, and show its labels in ZeD's
    map if possible.
118. **Context menu tooltips on brand and sized to their text (the director, Nov 8 2026; beta 10).** "Tooltips in the
    context menu are not on brand. They look like modern web stuff. That and text does not fit in the box." The hover
    tooltips on menu rows (ZeD's strip and list styles, and the game's option tooltips as ZeD draws them) follow System
    7.1.2 Balloon Help per the Visual Catalog v2.0, and the box is sized to the wrapped text measured at the current
    scale and text size, never spilling. Read the Visual Catalog first; a before/after mockup to the director before
    building. QA: every theme, Large text, 4K and 1280x800, long DE and RU strings. Design's before/after mockup and spec (Nov 8): mockups/zed_tooltips_balloon_v1.html, it covers 119 too. Approved by the director Nov 8 ("That's the one") with text-safe status colors (new tokens), the tooltip picture in and a 10-cell tail: HANDOFF_design_tooltips_balloon_20261108.md. Must-fix part (the director, Nov 8:
    "Beta 10, not beta 9"): the requirement tooltip on a greyed-out option (World menu > Disassemble) keeps the game's
    red/green per requirement and its two columns, and shows the list once (ZeD drew it colorless, columns collapsed,
    twice). A fix is prepared on its own branch; it merges after beta 9 ships.
119. **The context menu strip's overflow arrow boxes in the accent color (the director, Nov 8 2026; beta 10).** "The
    color behind those arrows is always black, and it's hard to see. Let's make that box ... the accent color." Both
    end boxes fill with the accent; the arrow is drawn in a contrasting color, readable in every theme and accent.
120. **The heavy drawers draw as cheaply as Loot (the director, Nov 8 2026: "Equipment, thermal, identity, skills,
    twice as long to draw as loot? We should address that. In beta 10.").** At 4K 1.75x with pinned windows they read
    about 16-18 ms per tick against Loot's 9-10 (since about Nov 2). Target: near Loot's ms, measured with pnw before
    and after on the same manifest (ZeDUI/tools/qa/b9_perf.txt). A suite_perf run without pnw is invalid.
121. **Controller: run and sneak on one button, by movement (the director, Nov 8 2026, an idea).** Modeled on Skyrim's
    "Sprint or Sneak for Controller" (Nexus SSE 198488): standing still, hold the button to crouch or stand; moving, hold
    it to run or sprint for as long as it's held; crouched and moving, a hold stands and runs; a tap stays free for
    whatever already uses it. Keyboard unchanged. Before building, design questions to the director as multiple
    choice: which pad button (the game's run/sprint button or sneak), run vs sprint on the hold, the stick-push
    threshold for 'moving', and an on/off switch in ZeD setup. Keep vanilla's stakes (no stamina cheat), nothing that
    changes state on L3/R3, and check the game's own joypad run/sneak handling on 42.21 first.
    The director's answers (Nov 12 2026): the button is the game's own Run button (the controller binding the game
    runs with); a hold while moving RUNS, not sprint (sprint stays where the game has it); "moving" is any clear push
    past the stick's dead zone; a switch in ZeD setup, off by default.
    The director's ruling on the Default layout, first (Nov 12 2026; there Run is a full push of the stick, no Run
    button): use the game's sneak button (L3). It was built (branch commit 5f41c2fd), and then the conflict showed: the
    game's left joystick radial menu (on by default) opens after 250 ms of L3 held, before a 400 ms hold can count, so
    the hold could only work there by keeping the game's menu shut.
    The director's final ruling (Nov 12 2026): ORIGINAL LAYOUT ONLY. On Default (no Run button; the crouch button is
    L3) the feature does nothing at all: no L3 hold, the game's radial menu untouched. Why: ZeD's rule that nothing
    changes state on L3/R3, and the game's own L3 menu stays the game's. Then (Nov 12 2026): not by layout name; the
    rule is "Run is on a real button that isn't a stick click (L3/R3)", so any such layout works, Original or a
    player's own. The help line says it works when Run is on a button, as in the Original layout (Run on the right
    trigger), and does nothing when Run is a full stick push (the Default layout).
    BUILT (Nov 12 2026, beta 12): Input/RunSneak.lua, on OnPlayerUpdate for each local player on a controller (its own
    pad and timing, split-screen ready) with no window or menu holding the pad. It reads the game's own Run binding and
    the game's own dead-zone test. Run held 400 ms (the game's own tap limit, same clock) with the stick at rest
    crouches, or stands when crouched; crouched and moving, it stands up and the game's run carries on while held;
    standing and moving it does nothing, the game already runs. A tap is never touched and no press is swallowed: its
    one call is setSneaking, so the run, its speed, stamina and Sprint stay the game's (no run flag: on Original the
    game's RT already runs while held with the stick pushed). Nothing while aiming, in a car, asleep, sitting, climbing,
    with a bumper held (quick chords) or across a pause; Safe mode turns it off. Where the game's Run is not on a button
    or trigger (Default: a full stick push; or a player's layout with Run on L3 / R3) it does nothing and never reads
    the button; a player's own layout with Run on a button or trigger works as on Original.
    Found on 42.22 (javap): on a pad the game runs only while the stick is past its dead zone AND Run is down
    (CharacterInputComponent.isRunButtonDown), so standing still Run did nothing before; the Original layout (the
    game's default) puts Run on RT and Sprint on B, Default puts Run on a full push of the stick, Crouch on L3 in both.
    Kept for later: each frame the game's input step clears its run flag while "Toggle to run" is off, then
    OnPlayerUpdate fires, then the input is read, so a run flag set on OnTick never holds and one set on OnPlayerUpdate
    does (the dropped Default build used that).
    Switch "Run button also sneaks", ZeD setup > Controls, off (UI_ZeD_Settings_RunSneak / Tip, 28 languages, machine
    drafts). Not an addition: the presets leave it. Sim: run_sneak_sim.lua (Original; a player's own layout with Run
    on B; Run on L3 or R3 refused; Default as no effect at all: no stance change, L3 never read, the radial menu's
    code untouched; the game's frame order modeled); in game:
    zedqa_run_sneak.lua (part A by itself through RunSneak.qaInput, part B by hand with the director's pad, both
    layouts). Not proven in game yet: the real run, stand and crouch on a pad (part B).
    - **Review fixes (Nov 12 2026):** five from an independent review, each with a sim check that failed
      before. A hold that moves is timed from the stick's push, as the game times its own run press (Run with
      the stick), so with Toggle to run on a press is the game's tap or ZeD's hold, never both. Sitting on a
      seat counts as sitting (isSitting). The game's auto-walk with the stick at rest is moving: no crouch and
      no stand-up (the game's Run does nothing there). A walk the game does on its own (hasPath: a walk-to, a
      seat, a car) spends the press. Run on LB or RB is left alone like L3 / R3 (a bumper held starts ZeD's
      quick actions, with no time limit); the help line now says so, in all 28 languages (machine drafts).
      Sim 246 checks; zedqa_run_sneak.lua part A adds the push-timed stand-up, part B steps 6 to 10.
122. **The survival guide stops blasting players at game start (the director, Nov 8 2026; beta 10).** "I love the survival
    guide. I don't like blasting it." Players want to get in, take a breath and look around first. The guide no longer
    opens full screen when a game starts. Instead a speech bubble pops out of the Messages icon on the belt (wording to
    the director, along the lines of "New to Knox County? The survival guide is in your pocket."); clicking it opens the
    guide, and it stays in Messages as a line that opens it. Rulings: it appears about 30 seconds after the game is
    playable; it comes back now and then during the first in-game hour unless opened or dismissed; only the very first
    time anyone starts a game with ZeD. Check how the game's own first-start guide is triggered and keep it from opening;
    controller path to open it from the bubble; split-screen and multiplayer. The director's wording (Nov 8, use as
    written, revised the same day): "New to Knox County? Check out this handy survival guide. Stop alt-tabbing for
    information: click this bubble or press F1 instead. You can dismiss this bubble at any time." Why a bubble: "that
    introduces them to notifications, and it introduces them to the survival guide. Two birds, one notification." On a controller, the key shown follows the guide's device-aware keys, and
    the director sees that variant before it ships.
    BUILT (Nov 8 2026, beta 10): ZeD_GuideBubble.lua. ZeD's start handler no longer opens the guide and the game's is
    off the event. 30 s after player one is playable, a long balloon comes out of the belt's Messages note (bubble text
    UI_ZeD_Guide_Bubble, 28 languages): a click opens the guide, a right-click dismisses it, the line stays in Messages
    with an Open. It comes back every 12 minutes through the first hour of play (real time) until opened, dismissed or
    the line is cleared. Once ever per machine (Zomboid/Lua/ZeD_guidebubble.txt, written at the first showing); skipped
    on a server, in the tutorial, with the game's "Show the guide on startup" unticked, and with balloons off in ZeD
    setup. On a controller the key words are "D-pad Right, then Survival Guide" (the Help wheel), for the director's eye.
    Sim: guide_bubble_sim.lua; in game: zedqa_guide_bubble.lua (manifest guide_bubble.txt).
123. **Ban button says why a protected role can't be banned (QA, Nov 8 2026; beta 10).** Moderator and admin carry the
    game's CantBeBannedByUser, so ZeD's server answers "protected" and no timed ban is made. The Ban button or its
    help line should say so plainly before the press (and the admin docs should note that the end-of-ban role restore
    applies to unprotected roles such as gm). From ZeDUI/qa/B9_HELPER_ROLE_CHECK_20261108.md.
    BUILT (Nov 8 2026, beta 10): the player card's Ban, the ban part's Ban and the Bans screen's typed-name Ban gray out
    with "A player with the %1 role can't be banned. The game protects that role." (UI_ZeD_Adm_BanProtected, 28
    languages), and the player card carries the same line before any press. The users list's IP and Steam ID bans
    already said so with the game's own words. The end-of-ban restore note is in server_helper/README.md. Sim: the
    protected-role section of admin_cards_sim.lua; in-game: the player-protected-* states of mp_admin_cards.lua.
124. **No large bright whites: paper toned down to 70% (the director, Nov 8 2026; beta 10).** "The survival guide, the
    white background is too bright ... like the full screen map ... Snow in this game is just blinding. So we have to
    tone things down a lot more than whites." Standing rule: no large near-white areas. The survival guide's page
    (book and Simple), paper maps, the reader, notes, the Light theme's big panels and tooltip balloons use a paper at
    70% of today's brightness (level C in ZeDUI/mockups/paper_tone/, approved). Text stays fully dark: keep 4.5:1 or
    better on the dimmer paper. Prefer one paper token over per-file color edits; QA pictures at 4K and Deck.

125. **A tab closed while its window is rolled puts the window back 4 px off (QA's staged Deck run, Nov 9 2026).** At
    1280x800 (scale 0.75), zedqa_curtain's "tab closed while rolled" put the World window at 648,0 where it sat at 644,0:
    the unroll restores the saved spot (864 design units x 0.75 = 648) rather than the live one (644, beside the
    Character window). One pixel rule for both: round the saved spot the way the live layout does, or restore the live
    spot. Small; after beta 10.
    - **Build, Nov 10 2026: done, waiting on QA in the game. The cause wasn't the rounding.** QA's own log shows it:
      after ZeD_Window.resetLayout the World window sat at 644 with its saved x at 864 design units (648 px). The push
      the half-screen cap had made earlier in the run (4 px, _drawerCapPush) stayed on the window through the reset,
      was saved on top of the reset's x, and was given back when the next drawer closed. resetLayout now clears both
      windows' push and lost width (_drawerCapPush, _drawerCapLost). Organisms.lua. Sim: reset_cap_push_sim 8/0 (it
      reads the 864 on the old code). **Check (QA, Mac or Deck size):** zedqa_curtain at 1280 x 800: "tab closed
      while rolled" ok at 644.
    - **QA, Mac, Nov 10 2026 (1280 x 800): ok.** "tab closed while rolled" at 644,0; the curtain run's 312 lines have no
      FAIL, no ERR, no Lua error. **Done** but for the Workshop upload.

126. **The Character list slides when its drawer folds at small sizes (QA's staged Deck run, Nov 9 2026; also in
    beta 9).** At 1280x800 (0.75) with Equip's full card open, the half-screen cap costs the window 53 px and pushes it
    4 px past x 0. When the drawer folds, ZeD_CharacterWindow's drawer._onPrerender takes those 53 px back and returns
    to the saved right edge, so the list slides 57 px left under a resting pointer over about 0.25 s. That breaks the
    halves' own rule that nothing moves under the pointer. Rows move only sideways, so only a press during the slide
    misses. Fix idea: while the halves have a folded tab (s.foldTab), skip the give-back (newW = want). Also hold off
    the at-rest clearing of _drawerCapLost and the base-width tracking while folded, or the 53 px get saved as a
    smaller inventory width. Medium risk (the anchor is touched in several places): after the Nov 13 reset.
    - **Build, Nov 10 2026: done as the fix idea says, waiting on QA in the game.** While the drawer is folded
      (ZeD.Halves.foldedTab) the window narrows by the drawer alone: no give-back, the lost width stays owed, the
      at-rest clearing and the base-width tracking hold off. An unfold opens the drawer back to the cap with the
      debt still owed for the real close; a fold that ends with the drawer still shut (another tab, a reset) pays the
      53 px back at once, so the inventory keeps its width. Left: the window opens pinned 4 px past x 0, and as the
      drawer narrows that push runs out, so the list moves 4 px left once (holding it would move the anchor 4 px
      right for good, the bug the push was made to stop). ZeD_CharacterWindow.lua's width model. Sim: fold_slide_sim
      16/0, which cuts the real width model out of the file and runs it frame by frame (on the old code it reads
      the 57 px slide).
      **Check (QA, Deck size, 1280 x 800):** Equip's full card open, the pointer resting on the Character list: let
      the drawer fold in (pointer on the inventory past 2 s): the list moves no more than 4 px; then point at the
      drawer's bar: it comes back where it was; then fold again and pick another tab: the inventory is as wide as
      before the card.
    - **QA, Mac, Nov 10 2026 (1280 x 800, the Firefighter Axe's card in Equipment, the list recorded each frame).**
      First fold ok: the list moved 4 px once (387 to 383), 53 px stayed owed; the drawer's bar brought it back where
      it was. Two more reads: (1) "the second fold", after the inventory half rolled up and came back: the list came
      back at 334 with the debt paid (x 307, 333 wide). That is WindowHalves' instant fold (snapShut): the whole window
      back from rolled-up with the drawer half folded pays the debt on purpose, so the inventory reappears at its full
      width (dual_pin_sim CAP: 444 wide, not 160); the window was rolled up, so nothing slid under a resting pointer.
      Kept as it is. QA saw one frame at 694 first: a flash as the window comes down, not looked into. (2) Another tab
      while folded: with Health open the inventory read 226 with 53 owed. With a drawer open at the Deck size 226 is the
      cap's width, so that read is right, but the debt was a stale one from the fold: had Health been narrower than
      the card, it would have opened 53 px narrower than it could, and the inventory stayed 53 px narrow after Health
      closed. **Build, Nov 10:** a fold that ends any way other than its own tab coming back (another tab, a card, the
      drawer shut) pays the debt at once, so the next drawer opens from the inventory's own width. fold_slide_sim 22/0
      (OTHER fails on the old code: 226 after Health closed). **Trade-off for the director:** while a drawer is folded
      the inventory stays as narrow as the cap made it (53 px at the Deck with the axe's card; with a 480 px drawer it
      would be 284, a very narrow inventory), so the list doesn't move. The alternative is the old way, full width
      while folded with the list sliding. **Check (QA):** fold, pick another tab, close it: the inventory back to 279.
    - **The director, Nov 10 2026: keep the current version** (the inventory stays as the cap made it while folded; the
      list doesn't move).
    - **QA, Mac, Nov 10 2026 (recheck at 1280 x 800, real clicks): ok.** Fold (the list 4 px once), Health opened (226,
      53 owed: right, Health's 360 is over the cap too), Health closed: the inventory back to 279, nothing owed. One
      thing seen: as Health opened from the fold, and as it closed, the list sat 53 px left (383 to 330) for about 10
      frames. That was the fix paying the debt at once while the new drawer slid open. **Build, Nov 10:** the fold's
      debt now rides through the new drawer (kept from the at-rest clearing, _foldDebt) and is paid as that drawer
      closes; the drawer shut (Loot, a reset) still pays at once. fold_slide_sim 27/0 (OTHER at 300 and 360 px reads
      the 330 on the previous code). **Check (QA):** the same steps: the list no more than 4 px as Health opens and
      closes, and 279 after.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **partly:** the list stays put through the fold and while Health opens; the inventory ends at 279,
    nothing owed; but it still moves 53 px as Health closes. **Build answered:** that move is the window going home
    (the list ends where it was before any card opened, the window at its own place), but it went in the close's first
    two frames (the debt paid as fast as the drawer narrowed: 30 px, then 23), so it read as a jump. The fold's debt
    is now paid in step with that drawer's close, what is still owed shrinking with what is left of the drawer: the
    list eases home over the slide in 4 or 5 px steps (8 on the first frame, which also lets go of the 4 px push at
    the screen's edge). A plain close (no fold) is as before. fold_slide_sim 31/0 (its new checks read 25 and 30 px in
    one frame on the old code). **Recheck (QA, Mac, 1280 x 800):** fold, open Health, close it: as Health closes the
    list slides back with it, no jump, and ends where it was before the card, the inventory 279.
    **QA, Mac, Nov 11 2026, on test 6 (8ef6f3a):** **ok:** as Health closes the list eases home, 8 px on the first frame then 3 to 4 px a frame, ending at
    330 with the inventory 279, nothing owed.

127. **The default accent is PZ Teal (the director, Nov 9 2026, via QA: "Change default to PZ Teal with beta 11.").**
    Orange becomes one of the nine like the rest; PZ Teal is "teal" in Tokens.lua (#47a18c Dark, #1a6655 Light).
    Touch points: Settings.lua accentColor's default (line 154, `accentKeys[i] == "orange"`) and the fallback at line 965
    (`accentIdx or 2` and `or "orange"`); Tokens.lua's ZeD.currentAccent, the unknown-key fallback and the boot
    applyTheme("dark", "orange", ...); the hover wash alpha (Orange's 0.22 today: use Teal's); any "Orange is the
    default" text in ZeD setup's help, the survival guide, the Workshop description and the change note; the main
    menu desk if anything there is Orange-fixed; QA scripts that assume Orange (gallery_t14_look's "Dark + Orange").
    Who moves (Build's call): a player whose options file has no ZeD accent yet (a fresh install) starts on PZ Teal.
    A saved Orange stays Orange: PZ's mod options file keeps every option once it's saved, so a player who left
    Orange alone can't be told from one who chose it, and nobody's colors change under them. Not a design change to
    any component, so no mockup; QA pictures the main menu, a window and a balloon in Teal at 4K and Deck.
    - **Build, Nov 10 2026: done, waiting on QA in the game.** `ZeD.DEFAULT_ACCENT = "teal"` in Tokens.lua is the boot
      theme, ZeD.currentAccent's start and applyTheme's fallback for a key that names nothing; Settings.lua's Accent
      color combo marks Teal as its default item, and a missing or out-of-range stored index lands on it too. A saved
      Orange (item 2) stays Orange. Teal's Dark hover wash was already Orange's 0.22, so nothing changed there. No
      player-facing text names Orange as the default (game strings, the beta 11 page). Sim: default_accent_sim 24/0
      (9 of its checks fail on the old code). Left as is: RadioTab.lua's preset "+" button paints a fixed orange (its
      comment says it bypasses the theme on purpose); whether that radio face should follow the accent is the
      director's call. The gallery scripts' "Dark + Orange" look moves to Teal with the retake (129).
      **Check (QA, Mac):** delete `accentColor` from `~/Zomboid/Lua/ModOptions.ini` (or use a clean cachedir), start,
      expect Teal on the main menu, a window and a balloon; set Orange, restart, expect Orange.
    - **QA, Mac, Nov 10 2026 (test 2): ok** on the main menu: a fresh start is Teal, a saved Orange stays after a restart.
      A window and a balloon in Teal not looked at yet.

128. **The gallery book's running head uses a middle dot (QA, Nov 9 2026).** Every left page reads
    "Bitchin' znix Programs · Doidbros & Buzzlord", against the never-"·" rule. The book is a printed prop, so a hyphen:
    "Bitchin' znix Programs - Doidbros & Buzzlord". It's in every spread's "head" (spreads/*.json) and any default in
    spread.py/title_spread.py. Change all at once, then re-render all 70 pictures with the next full gallery refresh,
    not one page at a time.
    **Done, Nov 11 2026 (Build):** every spread's left running head reads "Bitchin' znix Programs - Doidbros &
    Buzzlord" (63 spreads; SPREADS.md's rule too). It shows with the full re-render in 129.

129. **The gallery after beta 11 (QA, Nov 9 2026).** With PZ Teal the default (127), the whole gallery is retaken in
    Dark + PZ Teal once beta 11 ships. The same pass takes the Tier 2 title-bar retakes left from beta 10 (pins at
    each end of the bar, no roll boxes; list view, the gallery_t14 look's window places and blur, the belt in view;
    see ZeDUI/workshop/gallery/B10_RECAPTURE.md) and fixes the running head's middle dot (128). One full re-render of
    all 70 pictures.
    **The director, Nov 11 2026: QA takes the pictures and renders.** Build's list:
    ZeDUI/workshop/gallery/B11_RECAPTURE.md (it replaces B10_RECAPTURE.md): Tier 1, the content beta 11 changed (Cond /
    Amt, the clock-cut rings, five-cell bars, menu marks and icons, the ID's camera button, Pasties on the desk, Liquid
    Facts, the 70% paper), with what each picture must show; Tier 2, the accent and title bars only; what stays (the
    vanilla pictures, the watch plates, the controller map). 09 and 14 keep the story's Blue, 45 each theme by its
    name. Spread 20's text now names the column "Cond / Amt". QA to count the accents for spread 09's "eight colors
    or None". The studio, Pasties, the loot card and Status colors have no picture yet: the director's call.

130. **The Player card keeps a changed role (QA's Mac run, Nov 9 2026; real; beta 11).** After a role change from the
    Player card's Role dropdown, the card (badge and dropdown) still shows the old role, even reopened and after
    ZeD.Admin.refreshRows(); the Users card and the server log have the new one. M.row(user) is built by M.refreshRows
    from the game's cached getUsers(), which nothing refreshes after the change, so Ban stays enabled and the
    "protected role" message (P.banProtected, punch list 123) never shows for an offline moderator or admin. Fix:
    after a role change, update the cached row from the change itself (or ask the server for the user list again and
    rebuild on its answer). Also test an online moderator.
    - **Build, Nov 10 2026: done, waiting on QA in the game.** Two causes. The server: for an account that is off, its
      card and the Players rows read the role saved from the player's last visit (md.players), and a_role never wrote
      it, so both kept the old role, and the client's rows take the server's role over the game's list. Now a_role
      saves the new role on the record. The client: the game's list is a cache only requestUsers refreshes. Now a
      role changed from the card asks for the list again and holds the new role on its row until the game's list and
      the server's rows both show it (two minutes at most). ZeD_ServerAdmin.lua, ZeD_Admin.lua. Sim: admin_sim's "130"
      section (offline and online moderator), 561/0; its checks fail on the old code.
      **Check (QA, Mac, two players on a local server):** an offline moderator: Player card > Role > user > Change
      role: the badge and the box say user at once and after reopening the card; Ban now shows (or, the other way, a
      user made moderator shows the protected-role message). The same with the moderator online.
    - **QA, Mac, Nov 10 2026 (test 2): ok for an offline account, both ways.** user to moderator: the badge at once,
      Ban greyed with the protected-role message; moderator to user: Ban back; both hold after reopening the card. The
      online case needs a second client, which the Mac can't run: still open.

131. **The belt's balloon over the hint strip (QA's Mac run, Nov 9 2026; beta 11).** Hovering Back draws its balloon
    over the "Right Click More" hint strip just above the belt, so they read as one line ("Back | key 1 More"). The
    belt's balloons sit clear of the hint strip (above it), or the strip steps aside while a belt balloon shows.
    - **Build, Nov 10 2026: done (the strip steps aside), waiting on QA in the game.** The hint strip isn't drawn while a
      balloon that is up covers it or comes within 4 units of it, and draws again once the balloon is down (150 ms,
      the balloon's own stale time). Any balloon, not only the belt's: one over the strip leaves it unreadable
      anyway. ZeD_HintStrip.lua (H.covered). Sim: hint_strip_cover_sim 9/0.
      **Check (QA, Mac):** with the hint strip on (always) and something in front of you that gives it words, hover
      Back, a slot and a hand on the belt: the strip is gone while the balloon shows and back when it goes; on a
      controller, focus on a belt slot does the same.
    - **QA, Mac, Nov 10 2026 (test 2): Back and Belt L ok; the hands not.** Primary and Secondary's balloons stand beside
      the strip, not over it, so it stayed. **Build, Nov 10:** the strip now steps aside while any balloon of the belt's
      is up, wherever it stands (the balloon slot's owner is the belt), as well as for any balloon over it.
      hint_strip_cover_sim 12/0 (the belt's balloon off to the side). In test 4.
    - **QA, Mac, Nov 10 2026: ok.** The strip goes while Back, Secondary or Primary shows its balloon and comes back
      after. **Done.**

132. **Strip submenus on rest (QA's Mac run, Nov 9 2026; CLOSED, no change: the director, via QA: "No, click only").** The Strip opens a submenu on a click; resting shows only the balloon. A change note that mentions rest names the List only. In the List style, a submenu opens when
    the pointer rests on its row (beta 9). In the Strip style, resting on Disassemble shows its balloon, but the
    submenu needs a click. Build's read: the strip should match the list (the same 0.18 s rest), since beta 9's note
    didn't name the style. The director left it to Build (Nov 9): the strip matches the list.

133. **Strip scrolling (QA's Mac run, Nov 9 2026; minor).** An overflowing strip scrolls one icon per arrow click and
    leaves the edge icon cut in half. Scroll a page of whole icons per click, and stop on whole icons.
    - **Build, Nov 10 2026: done, waiting on QA in the game.** The cause: an overflowing strip centred its anchor cell,
      and with 10 showing that left half a cell at each end. Now the window holds whole cells, the anchor in the 5th
      slot; each arrow click moves it 10 cells (the selection to the anchor's cell), sliding as before and stopping on
      whole cells. The keyboard's and the pad's one step still move one cell; the bumpers still jump a group; a strip
      of 10 or fewer steps one cell per arrow, as before. Two quick clicks move the view a copy back first, so the
      page never runs off the three copies (nothing moves on screen). ZeD_ContextMenu.lua (page, nextPage, prevPage,
      the layout's whole-cell offset). Sim: strip_page_sim 308/0 (11 to 31 cells at 1x and 1.75x).
      **Check (QA, Mac):** a menu with 15 or more options (a crate of mixed things, or a car's): click the right
      arrow 3 times, then the left 3 times, at 1x and 1.75x: no icon cut at either end, each click shows the next 10
      with none skipped or repeated, and you land back on the first page.
    - **QA, Mac, Nov 10 2026 (test 2): ok at 1x**, paged from the harness (the arrow functions). QA's own clicks on
      the arrow closed the strip, which QA thinks missed the arrow (a click outside the strip's parts closes the
      menu). Recheck by hand at 1x and 1.75x: a click on the arrow pages and never closes.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **wrong:** real clicks on the arrows don't page. The right arrow opened the "Move to" submenu and the
    left one equipped the hammer: the carousel registers a zone for every copy of every cell it lays out, the copies
    scrolled past the strip's edges too, before the arrows register theirs, and the panel's lookup takes the first
    zone that holds the point, so a cell hidden under an arrow took its click. **Build answered:** the strip's own
    hit test (ZeD_ContextMenu:hitZoneAt): the arrows and bumpers win, and a cell counts only inside the strip's box,
    where it shows (which also stops the hover over an arrow selecting a hidden cell). strip_page_sim 314/0: its HIT
    section clicks the arrows over hidden copies (five of its checks fail on the old lookup, "confirm" for an arrow).
    **Recheck (QA, Mac):** real clicks on both arrows at 1x and 1.75x: each pages, never confirms or closes.
    **QA, Mac, Nov 11 2026, on test 6 (8ef6f3a):** **ok** at 1x and 1.75x: each real click on either arrow pages by ten (selection 1, 11, 6, 1 on 15
    options), the strip stays open, nothing fires; resting on an arrow leaves the selection alone. QA's note: with 14
    options three clicks right land on option 3, not the first page (ten at a time round 14). **By design:** the strip
    is a loop and a page is the ten cells shown; three pages of 14 come round to 30 mod 14. Only a count that divides
    into pages of ten lands back on the first.

134. **Custom Map Labels don't draw on ZeD's map (QA's Mac run, Nov 9 2026; investigate).** No error now; the mod
    writes 82 labels into the map symbols at start (Muldraugh and others), but none show on ZeD's map near the player,
    even zoomed out. Check: what the mod writes (text symbols? which layer or style?), whether ZeD's map hides them
    (MapsTab hideLabels in Paper; the text layers; a symbol filter), whether the game's own map hides symbols in
    unexplored cells, and how the same labels look on the game's map without ZeD.
    - **Build, Nov 10 2026: investigated from here; needs one in-game run to settle.** The likeliest cause is ZeD's own
      Paper style: hideLabels (MapsTab.lua) sets every fill stop of the map's place-label text layers (text-town,
      text-place, text-street and the rest) to alpha 0, so Paper's illustration doesn't print names twice. Since 42.11
      a text symbol carries a layer id (WorldMapSymbols addTranslatedText(text, layerID, x, y, r, g, b, a)), and a
      mod that names places would naturally write into those same layers; if it does, Paper hides its labels along
      with the map's own. Survey and Color don't touch the layers, so the labels should show there, unless the mod
      uses a layer ZeD's style never makes (initDefaultTextLayersV3 makes the vanilla set only). The probe:
      zedqa_cml.lua step 4 now reports each label's layer id, its own colour, and, in Survey, Color and Paper, whether
      the map's style has that layer and its fill alpha at each zoom stop, with a shot of each style at a label's
      place. **Check (QA, Mac):** run cml_manifest.txt with a map mod the mod has labels for (or its Vanilla labels
      option on); send the "ZEDQA cml layer" lines and the three shots. **If Paper is the cause:** Paper keeps those
      layers and hides the map's own annotation labels another way (Build to find one that leaves symbols alone), or
      Paper shows mod labels and accepts some doubled names (the director's call).
    - **QA, Mac, Nov 10 2026 (the probe, test 2): Paper is not the only cause.** The labels are visited-only (they
      show only in cells you've seen), sit in the map's own label layers (Paper sets those to alpha 0; Survey and Color
      keep them), and each label's own colour reads rgba 0,0,0,0. In a revealed area of Muldraugh, Survey draws the
      game's street names but none of the mod's labels. **Next (QA):** the same revealed place on the game's own map
      without ZeD (ZeD off, the same mod list): do the mod's labels draw there? If they do, ZeD's map is missing
      something the game's map has (a layer setting, the symbols' colour taken from the layer); if they don't, the mod
      itself doesn't draw them in that place, and it isn't ZeD's.
    - **QA, Mac, Nov 10 2026: not ZeD's.** With ZeD off (only Custom Map Labels and the harness), the game's own map on
      the same revealed Muldraugh area draws its street names and the store holds the same 82 symbols, but none of the
      mod's labels show (Muldraugh, Wrecking Yard, Store-A-Max), at zoom 15 or 13.8. With the labels' own colour fully
      transparent, it points at the mod. **Closed for ZeD**; worth a word to the mod's author (the director's call).

135. **The held item's box (QA's Mac run, Nov 9 2026; director's call, QA asking).** A held axe shows the game's own item
    box (Encumbrance, Sharpness, bars) above ZeD's "Primary" balloon. By design: the balloon spec keeps the game's item
    box over the belt, so tooltip mods' lines still show. Beta 10's note ("Every hover box is now one Balloon Help
    balloon") overclaims. The director (via QA, Nov 9): "Balloon it too". After the Nov 13 reset (too big for the light week):
    the held item's box over the belt is drawn as a ZeD balloon, title the item's name, then the game's lines
    (Encumbrance, Sharpness, condition bars as the balloon's bars). Tooltip mods add lines to the game's item box
    (ISToolTipInv / ObjectTooltip DoTooltip hooks): read the lines they add and carry them in the balloon, so no mod's
    line is lost; QA tests with a tooltip mod or two. Until then the next note doesn't claim every box.
    **The director, Nov 11 2026: "belt tooltips for items is still vanilla game UI. hover over primary with an item in
    primary to see."** Rulings: **the loot card, Alt for the game's** (fast looting's ZeD loot card, 146, rather than a
    balloon copying the game's lines), **in beta 11**. **Built:** the belt's _tooltip (ZeD_Belt.lua) asks ZeD_InvTip's
    card layer for the loot card (IT.want with "above": the card stands above the hovered box and the room its hint
    balloon takes, its tail on the box's column; on the layer above every window); the game's ISToolTipInv only while
    Alt is held, where it stood before, with every line other mods add; neither while a right-click menu is open or an
    item is dragged off the belt; without ZeD_InvTip loaded, the game's box as before. The card reads the belt's own
    player (InvTip's characterOf takes the owner's playerNum when the owner is in no window). belt_mods_sim 149/0 (the
    CARD section; four of its checks fail on the old belt), fast_loot_sim 81/0. **Check (QA, Mac):** hover the main
    hand, the off hand and a belt slot with an item in each: ZeD's card above the box's hint at once (name, condition,
    weight, the item's own figures); hold Alt: the game's box there instead, let go: the card back; with a tooltip mod
    on, its lines under Alt; a right-click menu on the belt: no card; at 1x and 1.75x.
    **QA, Mac, Nov 11 2026, on test 6 (8ef6f3a):** **ok:** ZeD's card at once on the main and off hand at 1x and 1.75x and on a belt slot at 1x; Alt swaps in
    the game's box and letting go brings the card back; the card goes while dragging. Not run: a right-click menu
    open on the belt, a tooltip mod's lines under Alt. **QA asked:** the "Right Click More" hint strip stays up beside
    the belt's card, where under 131 it steps aside for a belt balloon: intended? **Build answered:** no, a slip of
    135's. The strip steps aside while a balloon of the belt's is up; the card is drawn last, on ZeD_InvTip's layer,
    so the balloon that is up was the layer's and the belt's own hint under it no longer counted. ZeD_HintStrip
    (H.covered) now steps aside while the belt has its card asked for (hint_strip_cover_sim 15/0; its new check fails
    on the old code). **Recheck (QA):** hover a held item on the belt: the hint strip gives way while the card is up.
    **QA, Mac, Nov 11 2026, on test 7 (8a409da):** **ok:** the hint strip steps aside while the belt's card is up and comes back after.

136. **The bigger Lua console (the director, Nov 9 2026: "1", a full plan; build after the Nov 13 reset).** Source:
    docs/reference/RESEARCH_console_tooling_20261108.md (the director's research, Nov 8). Rulings: debug mode only
    (no guarded mode for normal players); the server command list is in. Beta 8/9 already did the ZeD window over the
    game's console (parked engine, its output box, history, Tab suggestion, Copy/Clear/Run, drag, the menu on top,
    error frames, the controller). Not attempted (Java-only, per the research): the Java log stream beyond what the
    game's box already shows, custom server commands, a profiler, the Admin Panel's role editor, RCON.
    Phase 0, verify on 42.22 first (the research's open questions): getLuaDebuggerErrors in and out of debug and on a
    save reload; loadstring present; what UIDebugConsole.DebugLog routes; a Lua path that sends a slash command as chat
    does, and what it returns; which reflection helpers list a Java object's methods; whether getFileReader reaches
    console.txt (expected no).
    Phase 1, the log: the output and the F11 error list in one list, filterable by mod, file and kind (print, error,
    warning), with a search field and Export to a .log file in the Lua folder; an error's stack picked whole (exists).
    Phase 2, the scratchpad: a multi-line box beside the one-line command, past 256 characters, Shift+Enter for a new
    line, run with loadstring (a clear message if a hotfix removes it again); history and saved snippets kept on disk
    (getFileWriter .txt), Up/Down through runs.
    Phase 3, discoverability: autocomplete of globals and table fields by walking the environment; Java methods if
    Phase 0 finds a helper; a short Help page in the window (what runs where, the keys).
    Phase 4, the command list: every server slash command (the 78 under 92 names) with its syntax, an example and the
    capability it needs, filtered to the player's role; a click fills the line; in single player each points at its
    debug-menu equivalent. Sending from Lua only if Phase 0 finds the chat path; otherwise it fills the chat box.
    Each phase: mockup first for anything new on screen (System 7 window, ZeD atoms), sims, QA at 4K and Deck,
    controller parity, translations for every new string.
    Mockup v1 (https://claude.ai/artifact/RXAWzEwPMo5Te6a5qaEMPZ, ZeDUI/mockups/zed_console_v1.html), the director, Nov 12:
    a repeated error is one row with a count; the scratchpad opens in place of the line; autocomplete opens by itself
    after two letters; commands above your role are hidden. The other open questions take the mockup's recommendations.
    Phase 0 probe: ZeDUI/tools/qa/zedqa_console_probe.lua (tag con0), CHECK_pl136_phase0.md.
    - **Build, Nov 12 2026: Phase 1, the log.** ZeD_ConsoleLog.lua (logic, no drawing): the box's new lines and the F11
      list's new entries become rows as they come (time | kind | message | mod file:line | count), a repeated error one
      row with its count (the box and the F11 list telling one error count it once), the mod from "| MOD: X" /
      "Lua((MOD:X))" frames or a print's "[Tag]" / "Tag:" naming an active mod, else Game; capped at 5000 rows (FIFO);
      the filters and the search walk the rows only when they change. ZeD_DebugConsole.lua: the page strip (Log;
      Commands and Help show a "coming" line until Phases 3-4), the filter column (KIND / MOD / FILE fold headers,
      ticked rows with counts that follow the search), the search with the magnifier, "shown of total | Errors: n",
      errors shut when the log opens and opening in place, Export (a new file each time, ZeD_console_<date>_<time>.log
      in Zomboid/Lua, the user name scrubbed, the band says where), Copy / Copy all / Clear / Run; controller: the hand
      walks strip, filters, search, log, line, band; A ticks / opens / types / presses, X exports, B closes. New atom
      ZeD.Atoms.drawPxMap (the strip's pictures). 29 strings in 28 UI.json (machine drafts). Sims: console_log_sim
      257/0, debug_console_sim 892/0. **Check (QA, -debug):** `zedqa_run.ps1 -Manifest ZeDUI/tools/qa/console_log.txt`
      (tag conlog: prints, one error x3, filters, search, the stack opened, the export read back, pad zones), then by
      hand at 4K and Deck: the window at its new default size (900 x 480 units), a long session's log scrolling.
    - **Build, Nov 12 2026: Phase 2, the scratchpad.** ZeD_ConsoleScratch.lua (logic, no drawing): runs with
      loadstring(code, "console") and pcall, print swapped for the run (each line a print row from Console at once; the
      box's late copy skipped once, ZeD_ConsoleLog L.output), a "ran" row first ("> first line  (+n lines)"), an error
      row from Console with loadstring's or pcall's words; history (200 runs, FIFO, not twice in a row, the one line's
      runs too) and snippets kept whole in Zomboid/Lua/ZeD_console_history.txt and ZeD_console_snippets.txt ("== name"
      blocks, a code line starting "==" or a backslash escaped). ZeD_DebugConsole.lua: the Scratchpad keycap beside the
      line swaps in the box (numbered lines, past 256 characters, the line's words carried), One line swaps back; the
      meta line (lines | characters, Save snippet, One line); SNIPPETS and HISTORY fold headers in a column beside it
      (click or A loads, right-click or X on a snippet renames); Save snippet asks for a name in the band (the first line
      offered; name field, Cancel, Save; the same name saves over, a rename to a name in use waits). The game's
      multi-line box never calls onCommandEntered (javap, 42.22: Enter puts a newline in): Enter is told from the text
      (one newline more at the cursor, Shift up, not the pad keyboard) and runs; Shift+Enter keeps the newline; Up on
      the first line / Down on the last step the runs (the box's own setCursorPos clamps to the line's length on many
      lines, so cursors are placed with multi-line off). No loadstring: the notice (cut to fit a short window), Run
      grayed, Enter does nothing, One line the default keycap. Controller: Y swaps, A types (pad keyboard; lands on Run)
      or loads, X saves (renames on a snippet), the hand reaches the box, the column and the name band; LB / RB step the
      runs; B cancels the name band. 22 strings in 28 UI.json (machine drafts). Sims: console_scratch_sim 298/0,
      console_log_sim 257/0, debug_console_sim 892/0. **Check (QA, -debug):** `zedqa_run.ps1 -Manifest
      ZeDUI/tools/qa/console_scratch.txt` (tag conscr: Enter and Up as real keys, Kahlua's error words noted, the files
      read back and restored), then by hand at 4K and Deck: Shift+Enter, a long snippet scrolling in the box.
    - **Build, Nov 12 2026: Phase 3, the suggestions and Help.** ZeD_ConsoleComplete.lua (logic, no drawing): globals
      walked once per window open (sorted, a keystroke only looks them up), a table's fields after "." (its keys and
      its metatable's __index chain), methods after ":" (a Java object's metatable __index names, kept per class;
      parameter counts read once per class through getNumClassFunctions / getClassFunction / getMethodParameterCount,
      the name from m:getName() or tostring(m)); the base before "." or ":" is worked out only from names and empty
      get/is calls, never anything else; nothing inside a string or a comment. ZeD_DebugConsole.lua: the pull-down above
      the caret (below near the top), in the line and the box, opening by itself after two letters (a row: name, the
      brackets "(_, _)" when the count is known, status pixel and word function / table / Java / value; the foot
      "Globals | n more"); Tab or Enter takes (the caret inside the brackets unless none), Up/Down move, Esc shuts
      (until the words change), a click takes; no pull-down, Tab is still the game's suggestion. Controller: it shows
      while the pad keyboard types, the hand lands on it when the keyboard goes, D-pad up reaches it, A takes, B shuts.
      ZeD_ConsolePages.lua: the Help page (WHAT RUNS WHERE, KEYS, CONTROLLER, FILES fold headers, scrolling, Back to
      the log); D-pad left from a page goes to the strip. 39 strings in 28 UI.json (machine drafts). Sims:
      console_complete_sim 296/0 (new, on console_sim_harness.lua), debug_console_sim 893/0, console_log_sim 257/0,
      console_scratch_sim 298/0. **Check (QA, -debug, single player):** `zedqa_run.ps1 -Manifest
      ZeDUI/tools/qa/console_complete.txt` (tag concmp: the walk's size and time, the player's method count and how
      many carry a parameter count, real Down/Up/Enter/Esc keys, the pad hand), then by hand at 4K and Deck: the
      pull-down over a long log, in the box near its top, and Tab in the box (does the game's box put a tab in).
    - **Build, Nov 12 2026: Phase 4, the Commands page.** ZeD_ConsoleCommands.lua (logic, no drawing): the game's
      registry read from its class files (zombie.commands.serverCommands, 42.22.2): 64 enabled commands, their other
      names and capabilities, the game's own help key each (UI_ServerOptionDesc_*, translated by the game; ZeD's words
      for the 11 with none), syntax and examples as the game's help writes them; the 3 disabled classes
      (addalltowhitelist, addusertowhitelist, connections) left out; plus the 7 chat channels, /roll and /card. Default
      role levels from Roles.addStatic (42.22 has user, observer, gm, moderator, admin; no overseer). On a server only
      what the role's capabilities allow (Role:hasCapability; the co-op host all); the level beside each the lowest
      server role with it (ZeD.Admin.roles), else the defaults. Send: SendCommandToServer (chat channels through
      ZeD.Chat.send; with no send call the line waits in ZeD's chat box); the server path is unproven in game until
      the multiplayer run. Single player: every command with its debug-menu way; a pick opens Cheats, Items, Player,
      Climate, General or Sandbox (the game's ISDebugMenu buttons) where there is one. ZeD_ConsolePages.lua: search,
      your role, "n of N"; six group fold headers; rows (name, what it does, level pixel and word / the single-player
      way); the detail (syntax, example, other names, does, alone, capabilities, "can't be undone"); the chat line;
      the band Copy / Send, or the question Cancel / Send for removezombies, remove, grantadmin, removeadmin,
      removemapsymbolsforuser, changeoption, quit; single player "Open <window>". Controller: search, list (moving
      shows the detail), line, band; A fills (opens alone), X sends, B answers the question. 64 strings in 28 UI.json
      (machine drafts). Sims: console_commands_sim 278/0 (the list against the registry's names), the other four as
      above. **Check (QA, -debug, single player):** `zedqa_run.ps1 -Manifest ZeDUI/tools/qa/console_commands.txt`
      (tag concmd: the game's help words found, the openers present, /godmode opens Cheats, search, pad); **server, by
      hand** (the script's header): /players answered in chat (the proof the send works), a user role's list, the
      question before /removezombies, /say as chat; then 4K and Deck: the page at the window's smallest.

137. **Responsive Context Menus [B42] support (the director via QA, Nov 9 2026; DONE for beta 11).** Workshop 3783387236,
    mod id ResponsiveUI. ZeD's menu (Strip and List) takes the mod's 250 ms rebuilds in place: same place, submenu path
    and selection, greyed state and balloons refreshed, responsiveUIKeepOpen honoured, and it closes with the mod's
    close and its Escape. ModSupport/ResponsiveUI.lua; responsiveui_sim 47/0; zedqa_responsiveui 30/0 at 4K
    (regression/2026-11-09_1732_mods_fullscreen4k.md). With the mod off nothing changes (menus 3/3). At beta 11: a
    change-note line under Mods ("Responsive Context Menus: menus update in place as you move, light changes or a tool
    comes into reach; options that keep the menu open work"), and the mod goes on the compatibility thread's Supported
    list.
138. **Menu marks and four icons (design, Nov 9-10 2026; the director approved all of it; beta 11).** Handoff:
    `ZeDUI/HANDOFF_design_menu_marks_eat_20261109.md`, sheets and scripts in `ZeDUI/mockups/zed_menu_marks_v1/`
    (moved from the old-history design branch onto main, Nov 10). Build: color marks the difference between paired
    actions, blue `#0B63B0` for the first (add, on, in, open, enter) and red `#C2410C` for the second, on the strip,
    the list menu and the wheels at rest only (a pointed cell draws as today); new Eat (three-tined fork), Sneak and
    Sneak off, and the boarded-up Safehouse with claim and release; `kit.badge` 8 wide at 24 so every 24 plus sits
    centered; the screwdriver turned handle up. Check: the handoff's own QA list (marks read as color at 1.75x and up,
    shape only below; no color left on the pointed cell; nothing outside the tables colored).
    - **Build, Nov 10 2026: the strip and the wheels done, the list menu waiting on the director.** wheelpx: the canvas
      keeps a mark layer (badges, strikes and the hand-marked arrows draw on it too); `marks.py` holds the table (46
      icons) and its check; `export.py --game` writes `zw_<id>_mk.png` at 16/24/32/48 and `ZeD.PxIconMark` at the end
      of ContextPxIcons.lua. `kit.badge` is 8 wide at 24: every 24 badge moved a pixel (31 icons, the 16s untouched;
      `come_here`'s left arrow moved one column in to stay on the icon). New: `eat` (Eat and its parts, and the two
      other "user-eating" rows, Set animal hungry and the hunger fluid property), `sneak` and `sneak_off` (the x top
      left; the 24's x is the new 8-wide one, the mockup had 7), `safehouse`, `safehouse_claim`, `safehouse_release`
      (their rows have picture names of their own in ContextIcons.lua; Reinforce keeps its shield), the screwdriver
      turned handle up. All match the design's PNGs pixel for pixel but that one x. Game: `ZeD.Ctx.markAdd` /
      `markRemove` in Tokens.lua; `ZeD.Atoms.drawPxIcon(..., marks)` draws the mark's picture over the icon in its
      color; the strip's cell (and so the wheels', which now hand it the icon's id) asks for marks at rest only.
      The container pair follows the rule, not the handoff table's ids: in the game `tray_in` is Take / Take Out /
      Loot all (blue) and `tray_out` Put In / Transfer all (red). Sims: menu_marks_sim 504/0 (53 of its checks fail
      on the old code), `python marks.py` 0 problems.
    - **The list menu, Nov 10 2026 (the director: "Shades per theme", then approved the sheet).** The list sits on the
      theme's surface, not the paper, where the paper pair falls to about 3 : 1. Each base theme carries its own pair
      for it (T.marks): Dark and High contrast blue #4491E2 / red #D9572A, Light blue #014E8E / red #872801 (the red
      reads as rust there), all at 4.5 : 1 or more on surface 1, the same hues as the paper pair, and further apart
      under the three kinds of color blindness than the paper pair (Light about the same). Rows at rest only: the row
      the pointer or pad is on, and a row whose submenu is open, keep the whole icon in their words' color.
      menu_marks_sim 513/0. **Check (QA, Mac):** at 1x and 1.75x, Dark, Light and High contrast: the strip, a wheel
      and the list each show blue on Equip / Take / Zoom in and red on Unequip / Put in / Drop / Dispose's lid / a
      strike; the pointed cell or row has no color left; Eat, Sneak and the safehouse rows show the new icons; the
      24 plus sits centred (Equip in a wheel at 1.75x).
    - **The director, Nov 10 2026, on QA's two questions:** Place Item keeps the red Drop arrow (putting a thing down
      in the world is its "leaves you" side); Grab (the floor's, a corpse, an animal from a hutch) takes the Take icon
      with its blue arrow: its own picture name, "grab", so Smash keeps the fist. menu_marks_sim 606/0.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **pass at 1.75x** in Dark, Light and High contrast: blue and red right, the pointed cell one colour (1x
    passed on an earlier build, not rerun). QA couldn't confirm "the 24 plus centred on Equip": Equip drew a blue arrow
    there. **Build answered:** the check's example was wrong, not the icon. The centred plus is the badge on `equip`
    (the open hand), which shows on a plain "Equip" row; a weapon's "Equip Primary" draws the hand with an arrow.
    **Recheck (QA):** at 1.75x, an item's right-click > Save to outfit (the hanger, 140): the plus's bars in the middle
    of its badge, as many pixels above as below.
    **QA, Mac, Nov 11 2026, on test 6 (8ef6f3a):** **ok:** on Save to outfit at 1.75x the plus has 3 pixels above its bar and 3 below; Save to loadout the
    same.

140. **The outfit and loadout icons in the game; the radio's preset "+" follows the accent (the director, Nov 10 2026:
    "Yes, add those. Put them in the game." and "it should follow the accent").** The six list icons drawn Oct 30
    (HANDOFF_list_icons_20261030.md) had never been exported: the game showed the stand-ins (the hanger and the list
    view). Now `L.ICON = { outfit = "outfit", loadout = "loadout" }` (ZeD_Lists.lua), so the Journal, the item card's
    mark strip, the wheels and the menus show the shirt on its hanger and the clipboard; Save to outfit / Save to
    loadout (right-click) and the Equip bar's Save what you wear / carry take the plus versions (L.icon(kind, "add")).
    The plus and minus are marks (blue, red) by 138's rule for a new pair. The minus versions are in the game for a
    take-out row; none uses them yet (a checked list's row takes the item out). RadioTab.lua: the radio face's preset
    "+" button is the accent (bright in assign mode, text on accent), not a fixed orange. Sims: menu_marks_sim 584/0
    (its LISTS checks). **Check (QA, Mac):** an item's right-click > Save to outfit shows the hanger with a blue plus;
    the Journal's Lists page and the item card's Lists mark show the new icons; a radio with presets: its "+" is Teal
    (and follows another accent).

141. **The fill bars' cells spread evenly (the director, Nov 10 2026: "Keep 10, spread evenly", after QA measured the
    Cond column).** The end cells took every pixel left over: 5 and 6 px beside 3 px middle cells at 1x, 9 beside 5 at
    1.75x (punch list 120's "wider end cells"). Now the spare pixels go one a cell to the cells nearest the two ends,
    so no two cells differ by more than a pixel and the bar still meets its frame. Ten cells stay (Skills is one a
    level). A bar draws in at most seven calls (was four): the gaps go in a run per stretch of equal cells. Atoms.lua
    drawSegBar. Sims: seg_bar_spread_sim 31795/0 (4974 fail on the old code); drawer_tabs_perf_sim's bar check now
    reads the new rule, 73/0. **Check (QA):** the Cond column and a skill bar at 1x and 1.75x: cells even; the
    drawers' ms with pinned windows against beta 10's (b9_perf.txt).
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **pass:** ten even cells at both scales. Not run: the drawers' ms against beta 10's.

142. **Pasties: the sticky note becomes an app (the director, Nov 10 2026: "what if sticky was an icon, when clicked it
    creates a new sticky on the desk. Starts with none." and "'Pasties' is the app name").** Rulings, Nov 10: closing
    a note throws it away (one with words asks first: Throw away or Keep); up to 8 on the desk; a new one lands beside
    the icon, each stepped down and right from the last. Built: the Pasties icon heads the desktop's left column (a
    pad of yellow notes, bake_desktop_icons.py); opening it, or ZeD menu > Pasties, sticks a new note (the icon and the
    menu item grey at 8; with the mouse the caret goes in, on a pad the selection does). Each note is 114's note: its
    strip drags it, it lies over the icons, its place kept as fractions; on a pad A carries it, the D-pad moves it, A
    puts it down, B puts it back, X writes, Y throws it away (A / B answer the question). Show note is gone (nothing
    hides now). Model: ZeD_DeskNotes.lua N.pasties (slots 1 to 8: ZeD_desk_pasties.txt for the places,
    ZeD_desk_pastie_<id>.txt for the words); the first read moves the old sticky's words, if any, into Pastie 1 where
    it sat. The desk makes one field a slot, all under the windows. New words: Pasties, "Throw this note away?",
    Throw away, in all 28 languages (Pasties kept as the name); Keep is UI_ZeD_Cl_Keep; UI_ZeD_Desk_StickyShow
    removed. Sims: desk_sim 180/0 (the Pasties sections, the old note's move), desk_notes_sim 63/0;
    zedqa_b8_mp_bob_desk.lua checks Pasties now. **Check (QA, Mac):** a fresh desk has no notes; double-click Pasties
    three times: three notes stepped from the icon, the caret in the newest; type, restart: words and places kept;
    close an empty one (gone at once) and one with words (asks; Keep, then Throw away); make 8: the icon greys; on a
    pad the same with A / X / Y / B; at 1x and 1.75x. A desk that had words on the old note shows them as one Pastie.
    **QA, Mac, Nov 10 2026, on 0d55e59: works end to end; four problems.** Build answered:
    1. *Typed words about 2.5 times the hint's size at 1.75x (right at 1x).* The entry face picker trusted its table's
       26 px for Intro; when that slot draws a far larger face, its measured line height now decides, so 1.75x falls to
       Dialogue (Scale.lua entryFaces; 55e1f2ed). If the words still come out large, a probe of each slot's height next.
    2. *A lower note's words showed over the note on top.* The game's text box draws over every paper, so only the
       note being typed in, or one with no note over it, keeps its box up; a note under another has its words (or its
       hint) drawn by the icon layer in the pile's order. A press on a lower note's words, an open, a pick-up or a drag
       brings that note to the top of the pile (N.raisePastie; the order is kept in the Pasties file).
    3. *A new note opened under the Main menu window, and the typing went into it.* A new note goes beside the icon
       when that is clear of the open window, else the nearest clear place beside the window (right, below, above,
       left: MM.pastieSpot); with no clear place it goes beside the icon with no caret.
    4. *"Throw away" read "Throw ...".* The question's buttons stack, Throw away over Keep, each the note's width.
    desk_sim 194/0 (a new section for the four). **Recheck (QA, Mac):** at 1.75x the typed words the hint's size; two
    notes overlapping: the lower one's words under the upper paper, a press on them brings it up with the caret; with
    the Main menu window open a new note lands beside it and takes the typing; the question's two buttons read whole.
    **QA, Mac, Nov 10 2026, on 12a1890 (the fixes of 103a0144): three of four hold.** The stacked words, the new note
    beside the Main menu window and the whole buttons pass at 1x and 1.75x. The typing at 1.75x was still large; the
    probe of each slot's line height at 4K, ZeD 1.75x: Small 65 px, Large 76, Dialogue 23, Intro 33. Found besides:
    the notes beside the window lay over the Project Zomboid and New game icons; a second note there sat almost on top
    of the first (both against the desk's right edge); pressing Keep on a note brought the note under it to the top;
    an empty note showed no hint while the caret was in it. Build answered:
    1. *The typing.* The picker kept a slot only when it was taller than the one before, so it dropped Dialogue and
       Intro (ZeD's own entry faces) behind the game's 65 and 76 px Small and Large and typed in Small, about 49 px.
       Every slot is measured now, the face nearest the size wins: at 4K 1.75x Intro, ZeD's 26 px face (Scale.lua
       entryFaces). entry_font_sim 16/0 on QA's heights.
    2. *Over the icons, almost on top.* A new note takes the stepped place beside the icon when it is clear, else the
       nearest place clear of the open window, the desktop's icons and nearly on top of another note; failing that,
       clear of the window and the icons; failing that, of the window (MM.pastieSpot).
    3. *Keep went through.* A press is matched to the note whose paper is under it, read from the icon layer's cells:
       an asking note's field is moved off while it asks, so the press went to the note under it. A press on an
       asking note is its question's now.
    4. *No hint while typing.* As every ZeD text box does, the hint shows while the box is empty and not being typed
       in; with the caret in it the hint goes. Unchanged; the director's call if notes should keep it under the caret.
    desk_sim 199/0. **Recheck (QA, Mac):** at 4K 1.75x the typed words the hint's size; with the Main menu window
    open two new notes off the window and the icons, apart; Keep on a note over another leaves the pile as it was.
    **QA, Mac, Nov 10 2026, on 2b7fc27: all pass** (the typing at 4K 1.75x the hint's size; two notes beside the open
    window off it and the icons; Keep leaves the pile as it was). The second note there lands a strip below the
    first, its words covered. **The director, Nov 10: "cascade"**: kept, beside the window as beside the icon.

143. **Status bars take five cells, rounded up (the director, Nov 10 2026: "Skills you want 10 segments because there
    are 10 levels. Conditions should be OK with 5"; then "Every status bar" and "Round up, red at 20%").** Every
    graduated bar (green, yellow, red: item condition in the Cond column, a grid cell, the Equipment card and the
    doll, a vehicle part's and the vehicle's overall, a body part's health, the trailer's animals) draws five cells;
    Skills keep ten (one a level) and every amount bar (food, fluid, power, capacity) ten. A cell lights rounded up,
    so a nearly new item reads full and only a broken one empty; the color goes by cells lit: four or five green
    (over 60%), two or three yellow, one red (20% and under; was 30%). Sims: seg_bar_spread_sim 32824/0 (the STATUS
    checks), belt_mods_sim 141/0, animals_speed_sim 36/0, drawer_tabs_perf_sim 73/0. One rule, ZeD.Atoms.statusColor, now colors
    every reading beside a status bar too (part condition, body health, the HP number, the animals' dots, the belt's
    hand rings, the item card's zones, the old grid's bars), so a bar and its words never disagree. Atoms.lua
    (STATUS_SEGS, statusSegsLit, statusColor), MechanicsTab, MechTrailer, EquipDoll, AnimalsTab, ObjectCardMedic,
    ZeD_Belt, ItemCard, HealthTab, Organisms, ZeD_CharacterWindow. **Check (QA):** the Cond column at 1x and 1.75x
    (five even cells), an item at 95% (full), one near broken (one red cell), the Mechanics parts list.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **pass** at 1x and 1.75x: five even cells; an axe at 92% five green, a hammer at 10% one red. Not
    run: the Mechanics parts list (no car in the save).

144. **Status colors: a color blind option (the director, Nov 10 2026: "Should we change our Good color to the blue we
    use in the context icons? Be color blind friendly?", then, after the swatch page, "Add as an option").** The page
    (ZeDUI/qa/status_colors_swatches.html; published for the director as an artifact) measured today's colors: under
    deuteranopia Dark's green and red differ by 6 (CIELAB), Light's by 5, High contrast's by 12, so they read as one
    color. New in ZeD setup's Look, after Accent: **Status colors, Standard (the default) or Color blind**, also on
    the Mods page. Color blind swaps every good, warning and bad color, not only the bars: good takes the menu marks'
    blue, bad their red-orange, warning a yellow that stands off red by brightness (Dark #4491E2 / #F0D060 /
    #D9572A; Light #014E8E / #8C6E00 / #6E1E00, red a shade darker than the mark; High contrast #5AAEFF / #FFDD33 /
    #E84A22, blue brighter than the mark). Good to bad goes past 80 under deuteranopia; warning to bad 27 to 36. The
    text shades are solved from the new fills as ZeD solves them now (4.6 : 1). Tokens.lua (ZeD.StatusColors,
    ZeD.statusSet; applyTheme and deriveReadable read it), Settings.lua (statusColors; the windows' own palettes are
    rebuilt on a change), ZeD_MainMenuOptionGroups.lua; four words in all 28 languages. Sims: status_colors_sim
    52/0 (the combo, both sets in all three themes, text contrast, the three apart under all three kinds).
    **Check (QA):** ZeD setup > Look > Status colors: Color blind turns the Cond column, a Mechanics part list, the
    Health tab and the crafting card's met / unmet blue, yellow and orange at once, in all three themes, and back.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **pass:** Color blind turns the Cond column and the Health tab blue, yellow and orange in Dark, Light
    and High contrast; Standard puts them back. Not run: a Mechanics part list (no car), the crafting card's met and
    unmet.

145. **The portrait studio (the director, Nov 10 2026: "Add a popout XL avatar option to the ID. Almost full screen
    height so the users can view their character up close and for screenshots. OR! Enter the studio and there are
    pull down backdrops you can choose like the old glamour shots did."; then "Studio has to auto pause the game").**
    Rulings, Nov 10: the studio, in two steps; Build drafts the backdrops and the director refines them; Take photo
    is a clean shot with a flash; built after the Pasties fixes, in beta 11. Then: **single player only** (a client
    cannot stop a server's clock: in multiplayer the way in is grayed, its help line saying it needs a paused game),
    and **a camera button in the ID photo frame's corner** opens it (a click on the photo still switches bust and
    full body). The name stays ZeD's own (Glamour Shots is a real company's).
    - **Step 1: the room.** Entered from the ID card's photo. The character's own 3D figure (ISUI3DModel, as the
      ID photo and the hair menu use) near the screen's full height, over one plain seamless backdrop; drag turns it
      (as now), the wheel and presets frame it (full body, three-quarter, bust). **Entering pauses the game**
      (setGameSpeed 0 and the "Game Paused" box hidden, as the Survival Guide book does) and leaving puts the speed
      back. **Take photo** hides every control and the pointer for a frame, takes the game's screenshot
      (Zomboid/Screenshots), then a shutter flash and the file's name in the help line.
    - **Step 2: the backdrops.** Pull-down backdrops on a roller, chosen and rolled down as a 1990s mall studio's
      were: first drafts of 5 or 6 (mottled blue, sky and clouds, autumn, plain grey seamless, a Knox County one) at
      a size and safe area handed to the director with them. The light is the figure's own (UI3DModel's is fixed),
      so any studio light is painted into the backdrop.
    - **To probe on the Mac first:** whether the figure animates while the game is paused, and which poses beyond
      idle the figure can take (its states and animation variables).
    **The director, Nov 10 2026: "start the studio"; "it needs poses if there are some"; "Props, like a chair to sit
    in. Table with flowers"; "Prop options, set options".** Told: the figure (the game's 3D character, ISUI3DModel) is
    the only 3D thing in the studio and can't hold a 3D chair or table, so props would be painted layers behind and in
    front of it; sitting in a chair needs a sitting pose the figure may or may not take. Rulings: **props held off**;
    **pieces, not sets** (the backdrop and the pose each picked on its own); **the probe first, then the room**.
    The probe: ZeDUI/tools/qa/zedqa_studio_probe.lua (what the figure answers to, every state and emote tried with a
    shot, and whether it moves while the game is paused).
    **Built, step 1, the room** (ZeD_Studio.lua): a camera button in the ID photo's bottom right corner (a pixel
    camera; over the figure, added after it in the Character window, shown with the ID photo; in multiplayer it is
    grey and its help line says the studio pauses the game, so single player only). The studio takes the whole
    screen: a dark room, a plain seamless backdrop (a studio grey in every theme, lighter at the sweep), the
    character's own figure near the screen's full height, idle and turning on a drag. The bar along the foot: Full
    body, Three-quarter, Bust (the ID photo's two framings and one between; the wheel frames by steps), Turn left,
    Turn right, Take photo, Leave, and the help line. Opening pauses the game and hides its paused box; leaving puts
    the speed back as it was (a game paused before stays paused). Take photo: two frames with nothing but the paper
    and the figure, the game's screenshot after the second (zed_portrait_<time>.png in Zomboid/Screenshots), one
    more clean frame, then a white flash and the file's name in the help line. Escape leaves; on a pad A shoots, B
    leaves, LB / RB turn, Up / Down frame. Eleven new words in all 28 languages. studio_sim 36/0. Poses wait on the
    probe. **Check (QA, Mac):** the camera button on the ID photo; the studio: the game paused, the figure tall and
    sharp, the framings, drag and buttons turn it; Take photo: a shot without the bar in Screenshots, the flash;
    Leave and Escape: the game's speed as before; in multiplayer the button grey.
    **QA, Mac, Nov 10 2026, on ec3fb25: the probe and the room.**
    - *The probe:* all 45 shots are the idle stance; every state, emote, sitting variable and anim set ran without an
      error and changed nothing. What does work: the game's own character creation drives this figure by events,
      idle, walk and run (reportEvent); walk gives a stride, run a running lean, both moving loops. No sitting, wave
      or salute by any route tried. Paused, the figure freezes (the two paused shots pixel-identical).
    - *The room:* the camera button in the photo's corner; the studio pauses and keeps the paused box hidden; the
      figure tall and sharp; Full body and Bust right; drag and Turn left turn it; the photo is clean (no bar, no
      flash: the shot reads the clean frame) and the help line names it; Leave and Escape put the speed back, and
      Escape doesn't open the game's pause menu.
    - *Faults:* Three-quarter framed collar to shins, the head cut off; from a game already paused the camera button
      did nothing (the paused windows' glass takes every press).
    - *To decide:* the photo is the whole screen, the dark room either side of the paper in it; in Full body turned
      three-quarters away the shoes are cut flat.
    **Build answered:** the paused glass leaves the camera button bright and passes its press on (ZeD_PausedLook.lua;
    the studio pauses anyway). Three-quarter can't be fixed from here (how the y offset moves the figure at a zoom
    isn't readable in the cloud): the framing probe (zedqa_studio_frame_probe.lua, studio_frame_manifest.txt)
    opens the real studio and shoots zoom 6, 11 and 15 at y 0 to -1.6, and Full body at zoom -2, -1 and 0 turned
    three-quarters, for the shoes. studio_sim 38/0.
    **The director, Nov 10 2026: "Standing only for now"** (no pose picker; revisit if a sitting or wave route turns
    up) **and "Paper fills the screen"**: the backdrop runs edge to edge, in the studio and in the photo, so the
    saved portrait is all studio (ZeD_Studio.lua prerender).
    **QA, Mac, Nov 10 2026, on 9195b95:** the studio opens from a paused game (the button bright under the glass;
    after Leave the game still paused); the photo is 1920 x 1080 with paper in all four corners, no bar, no flash.
    The framing probe and finer steps after it: the head whole with the least paper above it at zoom 6 y -0.6, zoom
    11 y -0.70 (23 px of paper), zoom 15 y -0.79 (35 px); at -0.6, 11 and 15 already cut the head. Found: y 0 is not
    a zero, it sits where about -0.5 would (0 to +0.05 jumped the figure 484 px where the slope gives 44): why
    halfway between the framings cut the head; more negative y moves the figure down, about 880 px per 1.0 at zoom 0,
    2200 at zoom 15; the figure draws only inside its element (rows 47 to 1019 at 1080p). The shoes: whole at every
    zoom facing the camera; turned away or from behind the soles are cut flat at any zoom and offset, and the cut
    moves with the figure: the model itself is clipped there, no framing fixes it.
    **Build answered:** the framings follow QA's picks (ZeD_Studio.lua yAt): full body zoom 0 at the figure's own 0;
    from just past it the y runs -0.5 (zoom 0), -0.6 (6), -0.70 (11), -0.79 (15), -0.875 (19, the ID photo's bust),
    straight between; Three-quarter is zoom 11 at -0.70; the wheel walks the same curve. The shoes from behind stay
    as the game draws them. studio_sim 41/0. **Recheck (QA):** Three-quarter: head whole, a little paper above;
    the wheel from full body to bust: the head never cut.
    **Step 2, the backdrops (the director, Nov 10 2026: "go ahead with those backdrops").** Six: Grey seamless (drawn
    by the studio), and five painted drafts for the director to refine (ZeDUI/tools/studio/make_backdrops.py:
    fractal noise, gradients, glows, bokeh; 1024 x 576 in 42/media/textures/ZeD/studio/backdrop_<id>.png): Mottled
    blue (the mall studio's, a light behind the head), Sky, Autumn (an out-of-focus wood, leaf bokeh), Knox County
    (a sundown over rolling hills, a water tower far off, a white plank fence either side), Lasers (picture day).
    ZeDUI/art/studio_backdrops: each at 1920 x 1080 to paint over, safe_area_1920.png (where the figure stands, where
    the head sits, the bar that covers the foot while setting up), contact_sheet.png. In the studio: each hangs from
    a roller along the top and fills the screen (cover: scaled to fill, the edges cropped on screens of another
    shape); a Backdrop button opens a tray of named swatches above the bar, the hanging one outlined in the accent;
    a pick rolls the hanging paper up into the roller, then the new one down (0.38 s each, a weighted foot on the
    moving edge); no photo while a paper moves; the photo shows the paper alone (no roller); Y on the pad steps to
    the next; the last pick is kept for the session. Seven new words in all 28 languages. studio_sim 55/0.
    **Check (QA, Mac):** the tray, each swatch, the roll up and down; a photo on each backdrop (paper edge to edge,
    no roller); a 16:10 screen: the sides cropped, nothing stretched; Leave and back: the same backdrop.
    **The director, Nov 10 2026, on Knox County:** "just has a floating object on the middle left ... Just a sunset
    would be fine with a field in the background. Doesn't have to be too much." Redrawn: a sunset sky (dusk purple to
    gold at the horizon, the sun's haze low behind the figure) over a plain field with a gentle roll at its edge;
    the water tower and the fence gone.
    **The director, Nov 10 2026: "Can you also add one that is the American flag?"** Added, the seventh: 13 stripes
    and 50 stars at the flag's own proportions (the blue field 7/13 of the hoist high and 0.76 of it wide, nine rows
    of six and five stars), the height filling the screen and the fly cut at the right; draped (a few slow waves, at
    twice the size so the edges stay smooth), shaded along its folds, a little out of focus. The blue field sits at
    the top left, clear of the face. "American flag" in all 28 languages. studio_sim 56/0.
    **QA, Mac, Nov 10 2026, on 8c00041 (the branch's mod files; the zip went to the director's chat, not the Mac):**
    seven named swatches, the hanging one outlined; the rolls (up, a dark wall a moment, down); a clean photo on each
    of the seven, paper to the edges, no bar or tray; Knox County a sunset over a field; the flag's blue field top
    left, just clear of the figure; Three-quarter now hair to hips, the head whole; the action bar names each item in
    a seven-item move (Canned Beans 2/7, Claw Hammer 3/7, Firefighter Axe 5/7). The wheel: three injected ticks did
    nothing (maybe the rig). **Faults:** at 1920 x 1080 the figure's panel lay over the tray's last two swatches, so
    Lasers and the flag couldn't be clicked, and the shoes drew over the flag swatch. **Build answered:** the tray is
    a column down the left side (a second column when the height runs out), clear of the figure, and the backdrop
    changing behind the character shows while picking. studio_sim 57/0 (the new check fails on the old tray).
    **QA, Mac, Nov 11 2026, on 21daa54: both pass.** Lasers and the flag pick with a click from the left column,
    nothing over it; the wheel works (six single ticks step the framing evenly from full body toward the bust, the
    head whole, over the paper and over the figure; the rig sends a many-tick scroll as one event, why it looked dead
    before). Found: the tray shut after each pick. **Build answered:** it stays open, to try the next behind the
    character; it shuts on the Backdrop button, a press on the paper, or Take photo. studio_sim 58/0.
    **The painted canvases (the director, Nov 11 2026, after three sets of references: classic hand-painted portrait
    cloths, warm plasters, a big tan canvas; "go ahead with those"; then "A bit pixelated like the other art we have
    done, but not sooooo heavy").** The references are direction only (one carries a stock site's watermark); what
    ships is ZeD's own painting (make_backdrops.py, one canvas engine: a wall of paint with a light behind the head
    and a darker edge, meeting a floor of the same paint at 0.80 of the height, each picking its palette and its
    textures). Eighteen in all: Grey seamless; seven canvases, Charcoal (granite specks), Sage, Warm tan (the big
    reference), Cream (a dark vignette), Spotlight (a blue pool on black), Dusk (red-violet, brushed across), Drape
    (a hanging brown cloth's folds); five plasters, Rust (speckle and relief), Black stucco (lit relief), Burnt orange
    (brushed), Lavender (cloud), Gold and violet (a slanting wash); two sets, Brick wall (a pool of light from above,
    plank floor) and Old plaster (weathered plaster, a dark baseboard, planks); then Knox County, Lasers and the flag,
    kept. Mottled blue, Sky and Autumn gone (the canvases cover that ground). **The pixel pass:** each painting brought
    to the main menu desk's grid, 480 x 270 art pixels, 96 colours counted by k-means, no dithering (the desk has
    none), a whisper of noise first so a step between two colours wanders as a painted edge does (40 colours turned
    every light into target rings; Build's first try, not shipped); the texture doubles each art pixel (960 x 540,
    sharp under the game's filtering, about 2.6 MB for the 17); the copies in ZeDUI/art/studio_backdrops are exact
    4x pixel art at 1920 x 1080. **The backdrop zooms with the framing:** 1 at Full body to 1.6 at Bust (ST.BD_ZOOM),
    into a point 0.15 down from the top (ST.BD_AT), less than the figure (the cloth is further off): the floor under
    the feet at Full body, its edge out of the frame by Three-quarter, the cloth's light behind the head at Bust; the
    photo shoots what shows; the tray's swatches stay whole. At Bust an art pixel is about 6 screen pixels. The tray at
    1080p: two columns of nine. Fourteen names in all 28 languages, the three dropped ones removed. studio_sim 66/0.
    **Check (QA, Mac):** the tray, two columns, every swatch picks; each backdrop at Full body (the floor under the
    shoes, the junction a soft dark line, not a ruler), Three-quarter (no floor edge) and Bust (the light behind the
    head, the pixels crisp, not blurred, and not heavy); the wheel from Full body to Bust: the backdrop leans in
    smoothly with the figure; a photo at Bust on Brick wall; a 16:10 screen still cropped at the sides.
    **QA, Mac, Nov 11 2026, on bb67bff:** the tray two columns of nine, named, the hanging one outlined; three picks
    in a row (Black stucco, Drape, Brick wall) with the tray open; all 18 at Full body with the floor under the
    shoes and a soft dark band where wall meets floor; Three-quarter no floor edge (Knox County's horizon is its
    picture); Bust the light behind the head; the wheel: the backdrop leans in step by step with the figure; a clean
    Bust photo on Brick wall. **Fault: the pixels blurred** ("the game smooths the texture as it scales it, so there
    is no visible pixel grid"; one row of Brick wall: runs of one colour mostly 1 or 2 screen pixels, where 4x art
    gives multiples of 4). On the art: Drape reads as a satin curtain with strong diagonal folds; Gold and violet as
    a soft wash; Black stucco very dark (red hair and a pale head stand out, black backpack straps nearly vanish;
    dark hair not checked). Not run: 16:10, a pad, 1.75x. Screens: qa/screens/b11studio4/.
    **Build answered:** plain getTexture filters linearly; ZeD's pixel art (the desk, the fishing rod, the mechanics
    figures) is asked for with Texture.getSharedTexture(path, 3), nearest. The studio's paper now is too, at its own
    480 x 270 (the doubled 960 x 540 bought nothing under nearest; indexed, 96 colours, as the Survival Guide's pages
    ship: 1.9 MB for paper and swatches together), so each art pixel lands 4 screen pixels wide at 1080p, about 6 at
    Bust. The tray's swatches draw from their own small smooth copies (backdrop_<id>_sw.png, 256 x 144): nearest
    shrinking a 480-wide painting to 128 drops whole pixels and breaks the lasers' lines. The textures are asked for
    as the file loads, so the first roll isn't blank while they stream in. studio_sim 69/0 (the nearest and swatch
    checks fail on bb67bff). **Recheck (QA, Mac):** Brick wall at Full body and Bust, a 1:1 crop: the mortar lines
    hard-edged, runs in 4s at Full body; the wheel: no shimmer worth noting as the backdrop steps in; the tray's
    swatches smooth, Lasers' lines whole; the first open of the studio after launch: the paper there at once.
    **The director, Nov 11 2026: "Soften the drape folds, keep the other two"** (Gold and violet and Black stucco
    stay as they are). A first softening (fewer, broader, rounder folds) still leaned. **The director: "The problem is
    the drapes are slanted. They should be vertical."** The cause: the folds fanned out toward the floor and their
    wander changed with height, so each one bent. Redrawn so each fold's place, width and depth depend only on how far
    across it is: every fold hangs straight down, five or six across, rounded, varying in width and depth from one to
    the next, running on into the floor. Only Drape's files
    changed. **Check (QA, Mac):** Drape at Full body and Bust: straight hanging folds, soft, no lean, no satin sheen.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **pass.** Brick wall at Full body: every run of one colour a multiple of 4 screen pixels, the mortar
    lines hard-edged at Bust; the tray's swatches smooth, Lasers' lines whole; the paper there at once on the first open
    after launch; Drape's folds hang straight; 1280 x 800 (16:10) fills, nothing stretched.
    **QA, Mac, Nov 11 2026, on test 12, in AR:** one name too long for its swatch, "Bandera estadouni..." (the flag).
    **Build answered:** every backdrop name measured in the tray's own face (ZeD's body .fnt, 13 px at 1x) against the
    swatch: seven over in Latin and Cyrillic, now shorter: the flag "Bandera de EE. UU." (AR, ES, ES_CL, ES_MX),
    "Bandera dels EUA" (CA), "Amerikansk flagg" (NO), "Amerikansk flag" (DA), "Флаг США" (RU), "Прапор США" (UA); Burnt
    orange "Тёмно-оранжевый" (RU), "Теракотовий" (UA); Gold and violet "Золото и лиловый" (RU), "Золото й ліловий"
    (UA). studio_sim 70/0: its new check measures every name and fails one wider than 124 px (the old names fail it).
    **Check (QA):** the tray in Español and in Русский: every name whole.
    **QA, Mac, Nov 11 2026, on test 13 (40b7555): pass.** Español (Argentina): "Bandera de EE. UU." whole, all eighteen
    names whole, the top four included; Русский: "Тёмно-оранжевый", "Золото и лиловый", "Флаг США" and the other
    fifteen whole (the widest, "Чёрная штукатурка" and "Старая штукатурка", fit). Release check 14/16 in AR. Not run:
    Українська and Norsk (each a restart), 1.75x.

146. **Fast looting: stats on hover, a box to select (the director, Nov 10 2026, after watching a vanilla player loot
    on a stream: "They are moving fast through the inventory windows, scrolling, selecting multiples, dragging to
    select, checking item stats and conditions from hover tooltips ... for looting stats need to show quick, without
    a click").** The survey: hovering a ZeD row showed only a help line, the stats were behind a click (the item card),
    a grid cell named its item after 450 ms, and every drag moved items. Ctrl-click, Shift-click, double-click and the
    drag to a container already worked as vanilla's. Rulings, Nov 10: the game's tooltip in ZeD's look; at once, as
    vanilla; a box dragged from empty space; looting before the studio (145).
    - **Hover:** the game's own item tooltip (ISToolTipInv, already restyled by Overrides/Tooltip.lua) on every list
      row and grid cell under the pointer, at once, following the pointer from row to row; so every line other mods
      add to it shows too. Away while items are dragged, while a box is drawn, while a right-click menu is open, while
      that item's card is open, and on a controller. A grid cell's name hint and a readable row's read card give way to
      it (one box at the pointer; the read word stays in the Cond column). ZeD_InvTip.lua; InventoryRenderer.lua asks.
    - **Box select:** a drag from empty space in the list draws a box, and the rows it crosses are selected (Ctrl or
      Shift at the press adds to the selection); in a multi-container view it keeps to its column. A drag from a row
      still moves. The rows on screen only (no scrolling while the box is drawn). ZeD_BoxSelect.lua; both windows.
    - The item card is unchanged: a click, for the thorough look and the repairs.
    Sims: fast_loot_sim 38/0. **Check (QA, Mac):** sweep the pointer down a loot list: the tooltip at once on each row,
    with condition and weight; it goes while dragging and while that item's card is open; a mod that adds tooltip lines
    (if one is on the rig) shows them; drag a box from below the rows over three rows: three selected; Ctrl adds; the
    same in the world window and a multi-container view. Then the timed run: the same kitchen looted in vanilla and in
    ZeD, the clicks and the seconds.
    **QA, Mac, Nov 10 2026, on 2b7fc27: the box and the hiding pass in both windows; the tooltip had one fault.** It
    drew nothing on the first hover of a session, until the pointer had left the lists once: a new ISToolTipInv
    already reports itself visible, so "add it to the screen when it isn't visible" never ran (QA proved it in the
    game: a fresh tooltip says visible, and ZeD's was in no UI list). Once up it changes item within a frame (about
    33 ms), shows the game's lines in ZeD's box (weight, condition, the beans' nutrition), and goes while a row is
    dragged, a box is drawn, or that item's card is open. Not testable on the rig: Ctrl adding to a box (an injected
    Ctrl may not be held through a drag), and the timed run (it needs a person at the mouse). Not checked: the grid
    view, a multi-container view, a mod adding tooltip lines. **Build answered:** ZeD keeps whether the tooltip is on
    screen itself (ZeD_InvTip.lua); fast_loot_sim's stub tooltip now starts "visible" as the game's does, and the old
    code fails it. **Recheck (QA):** the first hover after a load shows the tooltip.
    **The director, Nov 10 2026: "The looting tooltips are vanilla. We need to simplify them and use our parts."**
    Rulings: a compact ZeD card (name and count, status tags, the five-cell condition bar when the item has one,
    weight, two or three figures for its kind); holding Alt swaps in the game's full tooltip, with every mod's lines;
    a mockup first: ZeDUI/qa/loot_hover_card_mockup.html (published for the director as an artifact). The card is
    ZeD's balloon beside the list, its tail on the hovered row, at once; the help line names Alt.
    **The streamer's clip (the director, Nov 10 2026; 49 s of vanilla looting at 2560 x 1440, read frame by frame at
    2 a second, 0 to 36 s and 40 to 44 s, and the select-all moment at 10).** What a fast vanilla player does:
    - His Inventory and the loot window sit side by side across the top of the screen, short (14 rows) and wide
      (about 900 px each); his inventory, unpinned, rolls up to its title bar when the pointer leaves it and opens
      when the pointer or a drag comes over it.
    - Most of the time is hover-reading: the wheel scrolls, a new tooltip about every half second. What he reads: the
      weight and the weight once worn (Encumbrance "3.0 (0.9 equipped)"), and Bite and Scratch Defense against what
      he wears there ("60 (+15)", green better, red worse). A stack shows its Stack Encumbrance; a mod's name closes
      the tooltip ("Mod: Frockin Splendor! Vol.5").
    - Single items: dragged from the loot list into his inventory one after another, never waiting for the transfer.
    - Whole crates: the full list selected in one step (no drag over the rows: most likely a select-all key), then
      dragged onto a container button in the side strip (the Trunk); twice a crate went from 50 to 0 that way.
    - The transfers queue in the rows themselves (a green bar, "Moving to container", "Taking from container") while
      he keeps reading the next items. The next crate is a click on its container button.
    - No right-click menu, no double-click, nothing like the item card in the clip.
    What it says for ZeD: the hover card must carry the weight once worn and the defenses against what is worn there
    (the mockup has neither); a card at the window's edge would sit far from the pointer in windows that wide; ZeD's lists have no
    select-all; and ZeD's rows don't show the queue (nothing in InventoryRenderer reads it). The drop on a container
    button is ZeD's already (handleDrop).
    **The director, Nov 10 2026: all four.** The card: the weight once worn and the defenses against what is worn
    there; the card by the pointer, on the hovered row; Ctrl+A selects every row of a list; items waiting to move show
    it in their rows. The mockup first for the card and the rows.
    **Two more clips (the director, Nov 10 2026; 20 s each, read the same way).** Taking from the ground and storing
    into a crate:
    - Pick while reading: he reads a row's tooltip, Ctrl-clicks it if he wants it, reads the next; eight rows picked
      that way in about six seconds, then one drag moves them all into his inventory. Storing, a Shift-click range of
      his weapons goes into the crate in one drag. The hovered row's tooltip shows whatever is selected.
    - What he reads on weapons: sharpness, condition and damage bars (a hatchet's head and handle condition from a
      mod), "Limited impact when used one-handed"; on books, pages read; on ground items, the search focus. Nearly
      every tooltip ends with a mod's line ("Mod: Bushcraft Gear - Tools", "Mod: Carry Visible Items").
    - Walking off, both windows roll up to their title bars; the pointer over one unrolls it.
    - Twice a small "Drop all | Drop one" choice appears at the pointer as a stack is let go over a container (a mod's
      or the game's: not told by the clip).
    What it adds for ZeD: Ctrl- and Shift-clicks must not open the item card (today the first Ctrl-click opens it,
    one item being selected, and the second closes it: a flash per pick); a blade's card shows its sharpness; with
    that many mod lines on his setup, Alt for the game's tooltip matters.
    **The director, Nov 10 2026: "go ahead, build all five". Built:**
    1. *The loot card* (ZeD_LootCard.lua): ZeD's balloon, at once, by the pointer (its tail on the hovered row where
       the pointer is, the card to the right), in the list and the grid. Title: the name (a grid stack's count after
       it). Body: tags (Broken, Wet, Frozen, Burnt; food Fresh, Stale, Rotten), the condition's five-cell bar and
       percent, the weight, then the kind's figures: a weapon's damage, a blade's sharpness, reach (a gun's rounds);
       food's hunger and thirst; clothing's bite and scratch; a bag's holds and weight reduction; a book's pages; a
       drainable's remaining. Balloon.lua takes a body (content.body: measured and drawn by its maker); Atoms gets
       requestBalloon. Alt held: the game's tooltip as before (ZeD_InvTip.lua), with every mod's lines. The help
       line names Alt (UI_ZeD_Inv_RowHelpLoot). The grid's name hint and the read card give way to it.
    2. *The worn figures:* the weight worn or held when it differs ("0.3 worn", "0.9 held": getEquippedWeight), and a
       piece of clothing's bite and scratch against what is worn in its place (getWornItem of its body location),
       "+15" in the good status color, "-10" in the bad.
    3. *Ctrl+A* (ZeD_BoxSelect.lua): over a list, every row of it (the column under the pointer) selected; the windows
       register their lists (zedSelectAll). The game still hears the A: QA checks the character doesn't step aside.
    4. *The queue in the rows:* an item waiting in the player's timed action queue to move shows "Moving" in place of
       its category and a thin bar along its row's foot (a grid cell's too), filling for the one moving now
       (IT.queued reads ISTimedActionQueue once a frame; InventoryRenderer's queueMark).
    5. *Picks keep the card shut:* Ctrl- and Shift-clicks, and a box, set the windows' "card hidden even at one"
       flag (the controller's marks used it already); a plain click opens the card as before.
    Eleven new words in all 28 languages. Sims: fast_loot_sim 69/0 (the card's facts for clothing, a blade, a broken
    knife, food, a bag; the card without Alt and the game's tooltip with it; the queue; Ctrl+A; the wiring).
    **Check (QA, Mac):** hover rows in a loot list: the card at once by the pointer, following row to row; a jacket
    while wearing one: bite and scratch with +/- against it; an axe: "held" weight, damage, sharpness; hold Alt: the
    game's tooltip; Ctrl-click four rows: no card opens; Ctrl+A over the loot list: all selected (and the character
    doesn't step left); drag the selection onto a container button: the rows say "Moving" and the bar fills down the
    list; the grid view: the card and the bar on cells.
    **QA, Mac, Nov 10 2026, on fb771b1: most of it works; Ctrl+A fails.** Passes: the card at once by the pointer;
    a worse jacket than the worn one shows -10 / -20 in red, a better one +30 / +30 in green (the game's tooltip
    under Alt agrees); an axe shows held weight, sharpness, reach; Alt swaps in the game's tooltip; four Ctrl-clicks
    add four rows and open no card (Ctrl made to read held by the rig, the clicks real); the grid shows the card and
    the bar. Found:
    - *Ctrl+A:* nothing selected (ZeD heard the key on its release, when Ctrl already reads up) and the character
      steps about half a tile (A still walks left with Ctrl down). And with -debug the game's own Ctrl+A (a debug
      spawn) throws a single-player game back to the main menu: Ctrl+A checks need -debug off.
    - *The card clipped* at the window's bottom edge on the last rows (the jacket lost its Scratch line).
    - *The card over the row's own name and category.*
    - *Damage read "0.82.0":* the en dash isn't in the data face.
    - *"Moving" only on the item moving now;* the rows waiting keep their category.
    - *A drop on "the Inventory header button" moved nothing* (the drag showed x8); on the inventory list it worked.
    **Build answered:** the card draws on a layer of its own above every window (ZeD_InvTip.lua), so no window
    clips it; its tail goes past the hovered row's name (IT.nameEnd), and a grid cell's card stands at the cell's
    right edge; Damage reads "0.8 - 2.0". "Moving" only on the one moving matches vanilla (the streamer's clip: one
    green row at a time at 6.5, 7.0, 8.0 s), so it stays. fast_loot_sim 74/0. Open for the director: what replaces
    Ctrl+A, and which button the drop missed.
    **The director, Nov 10 2026: "Double-click empty space"** in place of Ctrl+A: the second press of a double-click
    on a list's empty space (where a box would start) selects every row of it (ZeD_BoxSelect.doubleEmpty); Ctrl+A is
    gone. **The missed drop:** the Character window's container strip names its top button, the main inventory,
    "main_toggle", and the strip's drop target read only numbered containers, so a drop there found nothing (the
    loot window's strip has no inventory button); it takes the main inventory now (InventoryRenderer
    stripDropTarget). fast_loot_sim 79/0. **Recheck (QA, Mac):** double-click below the rows of a loot list: every
    row selected, no card; drag them onto the Character window's top (Inventory) button: they move; the card on the
    last rows of a short window, whole; past the row's name; Damage "0.8 - 2.0".
    **QA, Mac, Nov 10 2026, on 20a8807: all five pass.** The card shows whole past the window's bottom edge, starts
    after the row's name, Damage reads "0.8 - 2.0" (axe) and "0.3 - 0.7" (knife); a double-click below the rows
    selects all eight and opens no card (the rig's control adds about a second a click, so the double-click's 400 ms
    was widened to 5 s from the harness: the 400 ms itself wants a person at a mouse); the eight dropped on the
    Character window's top Inventory button all move in. Seen in passing: during the eight-item move the action bar
    kept the first item's name ("MOVING 2/8 APPLE" while the book moved, "MOVING 8/8 APPLE" with the knife).
    **Build answered:** B42's transfer merges a run of transfers into one action whose item changes at each step; the
    bar kept the name per action, and keeps it per item now (ZeD_ActionBar.lua AB.itemName). action_bar_name_sim 6/0
    (2 fail on the old code). **Still to do by hand:** the double-click at its real 400 ms; the timed kitchen run.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** not run: the real 400 ms double-click and the timed kitchen run need a person at the mouse.

147. **The ID's permit stamp read "CONCEALED CARRY PERMITREVOKED" (the director, Nov 10 2026, from QA's shots of the
    Identity tab at 1x and 1.75x).** drawStamp (IdentityTab.lua) draws the line and the red REVOKED as two pieces with
    a word space between, read as the width of " ": in the stamp's face a lone space measures 0. The space is read
    as "a a" less "aa" now, never under a quarter of the line. **Check (QA):** a revoked permit's stamp at 1x and
    1.75x, "PERMIT REVOKED" with a space.
    **QA, Mac, Nov 11 2026, on test 4 (the branch tip, its mod files):** **pass:** "PERMIT REVOKED" with its space at 1x and 1.75x.

148. **The Health tab cuts a body part's percent at the drawer's edge (QA's Mac run, Nov 11 2026, on test 4, seen in
    passing).** On the Health tab a body part's percent is cut off where the drawer ends. **Open:** QA's picture
    (qa/screens/b11t4/ on the Mac) with the screen size, the scale and the theme, then the fix. Not yet decided for beta
    11.
    **QA, Mac, Nov 11 2026, on test 6 (8ef6f3a):** the picture: 1920 x 1080 windowed, Auto (1x), Dark, the Character window 924 wide and 700 tall; the row
    "Left Forearm" reads "59" with its "%" cut off by the drawer's edge; at the default height those rows are below
    the fold. **Build answered:** the injury list started a pad in from the tab's left but took the tab's whole width,
    so its right edge ran a pad past the content and the right-aligned percent lost its last character to the
    stencil (whenever the injury rows show; scrolled to, at the default height). The list is padded both sides now
    (HealthTab.lua; its badge rows measured at the same width). **Check (QA):** the same window, Health with a few
    injuries scrolled into view: each row's percent whole, "%" and all, at 1x and 1.75x, with and without the
    scrollbar.
    **QA, Mac, Nov 11 2026, on test 7 (8a409da):** **ok:** each row's percent whole at 1x and 1.75x, at 700 tall and at the default height scrolled down.

149. **The belt's hand rings in segments (the director, Nov 11 2026: "segmented bar on primary and secondary circle
    status bar"; then, on Build's first try: "you divide a ring like a pie or a clock from the center to the edge.
    It's not always a straight line because you got a circle. You don't draw a grid. That's how you cut up a tin of
    brownies. Not a donut.").** The rings round the main and off hand showed a condition as one continuous arc; the
    straight condition bars have been five cells since 143. **Built** (ZeD_Belt.lua condRing, ringSegs): a condition
    in the status bar's five cells (statusSegsLit: rounded up, one red cell nearly broken; the status colour, the
    colour-blind set too), a fixed colour's meter (a liquid's) in the fill bar's ten; the dark cells in T.surf3, a
    hairline gap in the well's colour between each two. Cut like a pie: each pixel of the band is the cell its
    middle's angle from twelve falls in, and each gap runs along its radius from the inner edge to the outer (Build's
    first try cut square across the ring, horizontal and vertical bars: never shipped). The lit cells are drawn as
    the fill always was (the ring's picture, cut square where it ends) and the few pixels where that square cut and the
    radius part are put right, with the gaps, from lists worked out once per size: about 15 to 30 more draws a ring
    for a condition. belt_ring_sim 310/0 (the real drawing rasterised and read by angle: LIT, WHOLE, GAP, RADIAL, DARK
    at 1x, 1.75x, 2x and High contrast; the square-cut try fails 71, the old ring 44); belt_mods_sim 149/0 (its SAME
    comparison reads the conditions as none on both sides now: the ring is belt_ring_sim's). **Check (QA, Mac):** the
    main and off hand with items at 92% (five green), 55% (three yellow), 10% (one red) and broken (none): the gaps
    on the radii like a clock's five, the lit cells ending on them, at 1x and 1.75x, Dark, Light and High contrast;
    Color blind's colours; a pot of water in a hand (ten blue cells).
    **QA, Mac, Nov 11 2026, on test 7 (8a409da):** **ok** at 1x and 1.75x in Dark, Light and High contrast and with Color blind: five, three, one and no lit
    cells, the gaps along the radius. QA called "a pot of water: ten blue cells" wrong: a saucepan of water showed five
    green cells. **Build answered:** the check was Build's mistake, not the ring's. ZeD's belt has never read a
    container's liquid: the rings and the slots' strips show the item's condition (the saucepan's own), and the blue
    ten-cell ring comes only from a mod's meter (Item Condition Restored's liquid, ModSupport/ItemConditionRestored.lua;
    belt_mods_sim's ICR section draws it). Nothing to fix. Still to see in the game: a liquid's ring with Item
    Condition Restored on, if the rig has it. QA also saw the pot's card list no water amount: 151.

150. **The inventory narrower where a full card would shift the window (the director, Nov 11 2026: "Make steam deck
    inventory narrower for those resolutions. They lose the condition column, but get rid of the window shifting and
    changing."; rulings: any screen it would shift on, worked out rather than listed; both windows).** At 1280 wide
    the windows are capped at half the screen (640 px): the inventory's 279 px, the strips and a full card (360) came
    to 693, 53 over, so a full card squeezed the inventory and pinned the window against the screen's edge, and it
    moved again as the card closed (125, 126). **Built:** ZeD.Scale.fitInvW (Scale.lua): where the strips, the usual
    372-unit inventory and a full card are wider than the window may grow (half the screen and the room on its side
    of the middle), the window opens at the inventory width that fits beside a full card: 296 units (222 px) at 1280
    x 800 or 720 (0.75), 353 at 1366 x 768 (0.75); unchanged where the usual width fits (1920 and up) and where even
    the 200-unit minimum wouldn't (Large text on the Deck: the squeeze as before). Both windows' fresh open, their
    restore (a saved width wider than that is brought to it, the Character window's right edge and the World window's
    left edge kept) and the reset. A window the player drags wider keeps that width for the session (the old
    behaviour, their choice) and opens narrow again next time. fold_slide_sim 41/0 (NARROW: at 1280 x 800 the full
    card opens and closes with nothing lost to the cap, no push, the list never moving), reset_cap_push_sim 13/0 (the
    reset's narrow width, both windows). **Check (QA, Mac, 1280 x 800):** a fresh open (or Reset both windows): both
    inventories narrower, the Cond column gone; open Equip's full card, Health, then close them: neither window moves
    or changes width, the list never shifts; a World window full card (Crafting) the same; at 1920 x 1080 and 4K the
    windows as before.
    **QA, Mac, Nov 11 2026, on test 7 (8a409da):** **ok.** 1280 x 800: both inventories 222 px (were 279), the Cond column gone; Equip's full card, Health
    and closing them: the list at x 387 every frame, nothing pushed or owed; the World window's full card (Crafting,
    Build) the same. 1366 x 768: 265 px, nothing shifts, the Cond column stays at that width. 1920 x 1080 and 4K as
    before (444 and 777 wide, Cond there). QA's reading of the check: the Character window still grows left as its
    drawer opens (x 360, 276 wide, to x 0, 636 wide), as it always has; what is gone is the shift: its right edge and
    the list stay put, no push, no squeeze. (The check's "neither moves nor changes width" was Build's loose wording.)

151. **The loot card shows no liquid in a container (QA's Mac run on test 7, Nov 11 2026, seen in passing).** A
    saucepan of water's card lists no water amount: ZeD_LootCard.lua reads the older drainables (what is left) but not
    the game's fluid containers (getFluidContainer: pots, bottles, jugs), so a bottle of water shows no amount or kind
    when looting. **Open:** the director's call, beta 11 or after (a line like "Water 0.8 / 1.0 L" in the card's body).
    **The director, Nov 11 2026: "add the water amount in beta 11".** **Built:** the loot card (ZeD_LootCard.lua
    LC.liquidRow) gives any item with a fluid container a row, whatever its kind (a saucepan keeps its condition and
    damage too): the liquid's name ("Water"; the game's "Mixture" for several) and how much of how much ("0.80 / 1.00
    L", the decimals by the container's size), the game's "Tainted" in red where its own tooltip shows it, "Unknown"
    where the game hides the level, and an empty one "Empty" with what it holds. The water card's rules, shared
    (ObjectCardFluid.lua exports ZeD.Fluid: L, liquidsOf, taintedShown, fluidLabel), so the two read the same; the
    game's own words (Fluid_Empty, Tooltip_tainted, Fluid_Unknown, Fluid_Mixture), so nothing new to translate.
    fast_loot_sim 91/0 (LIQUID: eight of its checks fail on the old card). **Check (QA, Mac):** hover a water bottle, a
    saucepan of water, an empty bottle, a gas can and (if the save has one) a bottle of river water: the liquid's
    name and "of" amounts, Empty on the empty one, Tainted in red on the river water where the game's tooltip (Alt)
    says Tainted too.
    **QA, Mac, Nov 11 2026, on test 8 (aa679e4): doesn't pass yet.** In a backpack's list all six right (a part-full
    water bottle "Water 0.80 / 1.00 L", a saucepan's condition, damage and reach then its water, an empty bottle
    "Empty 0.00 / 1.00 L", a gas can "Gasoline 7.5 / 10.0 L", tainted water "Tainted" in red, a wine and water
    "Mixture"), at 1x and 1.75x; in the Ground list none of them showed a liquid. The cause: for an item on the floor
    item:getFluidContainer() is nil; the game keeps the liquid on the world object (item:getWorldItem():
    getFluidContainer()). Gasoline reads Tainted, as the game's own tooltip does under Alt. **Build answered:** one
    lookup for every new liquid read, the item's own container or its world object's (ZeD.ItemMeter.fluidOf): the
    loot card, the list's bar, the item card's facts and its kind. And the design moved on the same day (152): the
    hover card shows the level, the litres went to the item card.

152. **The COND / AMT column: one bar an item, its condition or how full it is (the director, Nov 11 2026: "I think
    the condition column in the inventory should be dual condition / amount ... condition is not always conditioned.
    Sometimes it's how much is in something. At a quick glance that is hovering over something, you're only going to
    be able to look at it and tell by the level ... It's not until you inspect it, that would be clicking the card to
    inspect it, where you see how much is in it"; then "I miscommunicated in a previous session to include that
    column's header right aligned. Change that back to left aligned. Only the weight, since it's a number, will be
    right aligned").** Rulings, Nov 11: one bar, amount wins (not a split: the list's bar is 8 units tall, 2 to 3 px a
    half at 1x and 1 to 2 on the Deck); hovering shows the level, the litres on the item card; amount for liquids and
    use-ups; a condition only for what wears. **Built:** ZeD.ItemMeter (ItemMeter.lua): a liquid container (its own or,
    on the floor, its world object's) its fill, the fill bar's ten cells in the liquid blue; a use-up (a lighter, a
    battery, thread, glue, propane) what is left, ten in the accent; a weapon (any tool, pot or bottle swung), clothing
    or anything below its full condition (a vehicle part) its condition, the status bar's five; anything else no bar
    (a can of beans, a book, a key no longer show a full bar that can't change); the game's hidden level, none. The
    list's rows and the grid cells draw it (InventoryRenderer rowCondition, drawCellCondition; the help line
    "Condition 64%" or "Remaining 50%"), and the column sorts by it (no bar below an empty one). The heading "Cond /
    Amt" (in all 28 languages), left aligned as Name and Category, only Weight at the right (the right edge had
    shipped in beta 10); the column as wide as its heading needs, up to 90 units. The loot card: the item's one bar,
    a liquid a level bar under its name (no number), what runs down a level bar under "Remaining", Tainted a red tag,
    Unknown where the level is hidden. The item card: a Liquid Facts panel, first in the list (ItemFactsPanel
    LiquidFacts): each liquid and its litres, the total in the capacity ("Amount"), Tainted, Empty, Unknown; a
    saucepan's combat facts after its water. New words: Liquid Facts, Amount, the heading, in all 28 languages.
    Sims: item_meter_sim 28/0 (METER, FACTS, COLUMN), fast_loot_sim 94/0 (LIQUID: the level bar, the floor, a
    lighter), inv_model_sort_sim 403/0 (its frozen reference compared with the old condition rule standing in).
    **Check (QA, Mac):** a loot list with a water bottle, a saucepan of water, an empty bottle, a gas can, a lighter, a
    hammer, a jacket, a can of beans and a book, in a bag and on the Ground: the bottle, pan, can and empty bottle
    ten blue cells (the empty one dark), the lighter ten accent cells, the hammer and jacket five status cells, the
    beans and book no bar; the heading "Cond / Amt" at the left, Weight at the right; sort by it both ways; the grid
    view's cells the same. Hover each: the card's level bar under the liquid's name (no litres), Tainted on river
    water. Click one (the item card): Liquid Facts with the litres and "Amount 0.80 L / 1.00 L". At 1x and 1.75x.
    **The director, Nov 11 2026: "yes, belt follows the same rule"** (Build had asked: a water bottle in hand showed
    five full green cells while the inventory showed its water). **Built:** the belt's B.meter reads ZeD.ItemMeter
    after any mod's meter (Item Condition Restored's still first): a liquid's ring and strip in ten blue cells, a
    use-up's in ten in the accent (B.meterColor "uses"), what wears its condition in the status five, anything else
    none; the Equipment tab's belt rows the same (eqCondition takes ItemMeter's kind). belt_mods_sim 156/0 (METER: six
    of its checks fail on the old belt). **Check (QA, Mac):** a water bottle in a hand and on a belt slot: ten blue
    cells to its level; a lighter on a slot: ten accent cells; a hammer: five status cells; a can of beans on a slot:
    no strip; the Equipment tab's belt list the same.
    **The director, Nov 11 2026, on QA's test 8 note (gasoline reads "Tainted", as the game's own tooltip does):**
    "Most people waft or smell gasoline to tell if it's tainted ... That's a tough question. I guess leave it like the
    game." Kept: Tainted shows wherever the game's tooltip shows it, fuel included (ZeD.Fluid.taintedShown).
    **QA, Mac, Nov 11 2026, on test 9 (f3d4302, e8eb779's mod files): pass** on everything that could be run, at 1x and
    1.75x: the list's bars on the Ground and in a bag (ten blue for the liquids, ten dark for the empty bottle, ten
    accent for the lighter, five status for the hammer and jacket, none for the beans and book); "Cond / Amt", the
    sort both ways (no bar together at one end), the grid's strips; the hover card on the Ground (test 8's fault
    fixed) and in the bag (a level bar under Water, Gasoline, Mixture or Empty, no litres; Remaining; Tainted red);
    the item card from the Ground ("Water 0.80 L", "Amount 0.80 L / 1.00 L"; the saucepan's water before its combat;
    the mixture's two; Empty); the belt (a bottle in either hand ten blue, the lighter ten accent, the hammer five on
    its slot, beans none); the Equipment tab's belt list. Release check 14/16 (the right-click step). Not as written:
    no bottle, lighter or beans fits that belt's slots (a saucepan of water on Back for the liquid strip: ten blue,
    seven lit). **Fault, outside the checklist:** the Equipment tab's Equipped list, Held + belt rows: a water bottle
    at 60% and a lighter at 40% showed five full green cells. **Build answered:** that row read the item's condition;
    it reads ZeD.ItemMeter now (worn and held), the kind's bar drawn (item_meter_sim 30/0). Seen in passing: two
    sources side by side show Name and Wt only (the multi-column compact layout, by design since the columns came:
    no bar column there); a stack's row takes its first item's name and bar, so a stack of empty and full bottles
    reads "Empty Plastic Bottle x4" sorted one way and "Water (Plastic Bottle) x4" the other (the game stacks them as
    one type). **Recheck (QA):** the Equipped list's Held rows with a water bottle and a lighter in the hands: ten blue
    and ten accent cells to their levels.
    **QA, Mac, Nov 11 2026, on test 10 (93b4b02), in PZ Teal (tests 7 to 9 ran in the rig's old saved Orange: their colour measurements are Orange's):** **pass** at 1x and 1.75x: the Equipped list's Held rows ten blue and ten accent to the bottle's and the lighter's
    levels, as the belt and the Inventory list. Two notes for the director, not faults: in PZ Teal the liquid's blue
    (T.info) and the accent's teal of a use-up sit close in the Held rows; and a padded (hooded) jacket is listed under
    Head + face as "Hat" (the Equipment tab's slot table puts jackethat, jackethatbulky and sweaterhat in HAT, none in
    the torso's Outer). Not run: another language; test 7's leftovers.
    **The director, Nov 11 2026, on QA's two test 10 notes: "A light neutral"** for what runs down (the accent's teal
    sat close to the liquid blue), and hooded jackets and sweaters **"Torso, as Outer"**. **Built:** a use-up's bar in
    the text's own tone (ItemMeter.style "uses", the belt's meterColor, the loot card), never close to the liquid blue
    or any accent and no status colour; the Equipment tab's slot table moves jackethat, jackethatbulky and sweaterhat
    from Hat to the torso's Outer, as the doll already had them (EquipDoll's outer). item_meter_sim 33/0,
    fast_loot_sim 94/0, belt_mods_sim 156/0. **Check (QA):** a lighter in a list, on the belt and in a hand: ten cells
    in the light neutral, plainly apart from a water bottle's blue, in PZ Teal and one blue accent; a hooded padded
    jacket worn: the Equipped list's Torso, Outer row, the Hat row empty.
    **QA, Mac, Nov 11 2026, on test 11 (f517850), in PZ Teal:** **pass:** a lighter in a list and in a hand, ten light neutral cells, plainly apart from the bottle's blue, in Teal
    and in Blue (a flashlight the same); the hooded padded jacket under Torso, Outer. (No Hat row is drawn while
    nothing is in it: Head + face held only the glasses.) Not run: a lighter on a belt slot (it doesn't fit that
    belt), the hover card's neutral bar, the doll. Release check 14/16.

153. **The item card's "Used to make" rows flush left (the director, Nov 11 2026, after QA's colour note on test 9:
    "flush left with the rest of the card"; the secondary colour stays: "if it's secondary color that is ok").** The
    recipes were drawn as sub rows (ItemCardOrganism drawMakes: drawFactsRow's isSub), indented 14 units under no
    parent row. drawFactsRow takes a flush flag now (Molecules.lua): a sub row's smaller label and secondary colour,
    no indent; the recipes ask for it. card_model_sim 2623/0 (its OLD / NEW drawing logs leave the flag out, so they
    still compare the card's model, and a check of its own reads the recipes drawn flush). **Check (QA):** an item
    card with "Used to make" (a shirt: Rag): the recipe names start at the card's left edge, as the facts above
    them, in the secondary colour.
    **QA, Mac, Nov 11 2026, on test 10 (93b4b02), in PZ Teal (tests 7 to 9 ran in the rig's old saved Orange: their colour measurements are Orange's):** **pass** at 1x and 1.75x: the recipe names flush with the card's left edge, in the secondary colour.

154. **The survival guide's book for AR, the game's Argentine Spanish (found by the session that redrafted the AR file,
    Nov 11 2026; the director: in beta 11).** ZeD_SurvivalGuide.lua's NO_BOOK_LANGS listed AR among the languages the
    book's faces can't draw, read as Arabic; in Project Zomboid AR is Argentine Spanish, so Argentine players got the
    plain window instead of the book. AR is off the list (CN, CH, JP, KO, TH keep the window); the comment, the QA
    probe's (zedqa_book83_lang.lua) and 83's own say so. guide_lang_sim 15/0 (its AR check fails on the old line).
    **Check (QA, Mac):** the game in Español (Argentina), the guide on Immersive: F1 opens the book; its title page,
    contents and a chapter opener read whole in the book's faces; Simple still gives the window.
    **QA, Mac, Nov 11 2026, on test 11 (f517850), in PZ Teal:** **the code passes:** in Español (Argentina) F1 opens the book, Simple the window; the chapter pages read whole
    in Argentine Spanish. But the title page (title, subtitle, some copyright lines), the contents (its heading,
    chapters 1 to 15's descriptions), the author's note and the buttons under the book and the window draw blank or
    as stray dots: this build's AR file still has 279 Arabic strings (63 in the guide's keys), and the book's faces have
    no Arabic glyphs. PR #4's redraft is the fix. **Recheck (QA) after PR #4 merges:** the AR book's title page,
    contents, author's note and buttons whole.
    **QA, Mac, Nov 11 2026, on test 12 (d24cecb, PR #4 merged), in Español (Argentina): pass.** The book whole: the
    title page ("SOBREVIVIR AL APOCALIPSIS", "Segunda edición", the copyright page), the contents ("ÍNDICE", all twenty
    chapters described), the introduction, the buttons ("Página anterior", "Índice", "Página siguiente"); Simple's
    window ("Anterior", "Siguiente"); the studio's names in Spanish, "Cond. / Cant.", "Datos del líquido" (Agua 0.30 L,
    Cantidad 0.30 L / 0.60 L); release check 14/16 in AR. Not run: 1.75x in AR, the in-book ad pages, a native
    reader's check.

139. **The pointer says what a click or a drop will do (the director, Nov 10 2026: an idea; parked for later research).** "If you're
    going to click on something to pick it up or whatever the action is ... it gives some sort of indication of that."
    Prompted by the marks (138). Where it pays: the inventory and loot windows, where a double-click moves or equips
    and a drop's target decides Take, Put in, Equip or Drop, with nothing on screen saying which until it happens. Out
    in the world a plain left click does little (picking up and using go through the menu or a key), so the menus'
    own icons already say it there. The idea: a small icon beside the pointer, drawn by ZeD (as a dragged item's
    picture already follows it), from the menu set with its mark: Take blue, Put in and Drop red, Equip blue.
    Changing the pointer itself (the arrow) needs the game's Java checked first (whether Lua can hide or replace the
    cursor); the icon beside it does not. Controllers have no pointer: nothing changes there. Mockup:
    `ZeDUI/mockups/zed_pointer_hint_v1/pointer_hint_v1.png` (four moments on a Dark list). **Director:** go or not,
    and which moments (hover a row, dragging, both).
    - **The director, Nov 10 2026: the pointer itself changes**, not a badge beside it: "like the hand in the game ...
      if you're dragging to drop something, then that would show the drop to floor icon instead of the finger." Two
      ways, depending on the game: Lua sets the pointer's picture (clean), or Lua hides the pointer and ZeD draws its
      own every frame (can lag a frame, may not draw over the game's own pop-ups). Neither can be checked from the
      cloud session. **The probe:** `zedqa_pointer_probe.lua` (pointer_manifest.txt) lists what Lua reaches on Mouse,
      getCore() and UIManager about the pointer, tries the likely names, hides the pointer for a second if it can
      (two shots), and looks for the game's own pointer pictures. **Check (QA, Mac):** run it, send the "ZEDQA ptr"
      lines and the two shots. Then design: a pointer set in ZeD's pixel style.
    - **The director, Nov 10 2026: a ZeD pixel-art hand at rest, "so the whole set matches".** The set: the resting
      hand, then one pointer per drop (Floor, Put in, Take, Equip), marks coloured as in the menus.
    - **Draft 1, Nov 10 2026:** `ZeDUI/mockups/zed_pointer_v1/pointer_v1.png` (and its script). A 16 px pointing hand
      in ink on paper, hotspot at the fingertip; the drag pointers are the menu icons with their marks and a 1 px paper
      rim (Floor, Put in, Take, Equip, and the warning for a place that takes nothing), hotspot at the top left of the
      live area. Waiting on the director's notes, and on the probe for how it can be shown.
    - **QA, Mac, Nov 10 2026 (probe 1):** Mouse has setCursorVisible / isCursorVisible (the read-back works both ways),
      initCustomCursor, loadCursor and renderCursorTexture; no setCursor / setCursorTexture / setNativeCursor, no cursor
      calls on getCore() but setDisplayCursor / isDisplayCursor; UIManager has getLastMouseTexture / setLastMouseTexture
      and isForceCursorVisible; none of the cursor picture names tried load. The game's screenshots never hold the
      pointer, so the hide was confirmed only by the read-back. **Probe 2** (`zedqa_pointer_probe2.lua`,
      pointer2_manifest.txt) needs a person watching: it calls loadCursor / initCustomCursor with one of ZeD's icons
      and prints each error (to learn their arguments), and puts up big notices while the pointer should be hidden or
      changed. If either call takes a picture, the set can be the game's own pointer swapped (clean); if not, ZeD hides
      the pointer and draws its own.
    - **QA, Mac, Nov 10 2026 (probe 2, two runs, watched): hiding doesn't work on the Mac.** setCursorVisible(false)
      ran and read back false, but the pointer stayed on screen both times, so "ZeD draws its own" would leave the
      system pointer showing under ZeD's. loadCursor takes one argument (a path) and ran; initCustomCursor takes none.
      The custom-picture check never ran: the game's Lua has no next(), and the probe stopped there. isDisplayCursor()
      true. **Probe 2, run 2:** fixed (loops, no next()); adds getCore():setDisplayCursor(false) as a second way to hide
      (notice B) and loadCursor with the full path in the mod's folder as well as the media path (notices C, D), then
      initCustomCursor() to put the game's pointer back (E). If loadCursor takes a picture, the set is a picture swap;
      if nothing hides or swaps it on the Mac, the fallback is the badge beside the pointer (draft from earlier).
    - **QA, Mac, Nov 10 2026 (probe 2, run 2, watched; 42.22.2, -nosteam, 1920 x 1080 window on a 4K screen): nothing
      hides or changes the pointer.** All five ran without an error: setCursorVisible(false) and setDisplayCursor(false)
      left the pointer on screen; loadCursor with the media path and with the full path in the mod's folder left the
      game's own pointer; initCustomCursor() changed nothing. So on the Mac neither the picture swap nor "hide it and
      draw ZeD's own" works; only the badge beside the pointer does. Windows not tried (it may differ). The pixel hand
      (ruled above) only matters if a swap works somewhere. **Director:** the badge on every system, or a Windows run of
      the probe first.
    - **Parked (the director, Nov 10 2026: "research it later ... not that worried about it").** Nothing to build now.
      Later: the director remembers a pointer mod that was a file copied into the game's own folder by hand, which
      would mean the game reads its pointer picture from its install at start, outside the mod system. To check then:
      the game install's pointer pictures (names with cursor or mouse), that mod's install steps, and whether a copied
      file gives ZeD's pixel hand at rest (an optional manual extra; the drop icons would still be the badge). Probes:
      zedqa_pointer_probe.lua, zedqa_pointer_probe2.lua; drafts: zed_pointer_hint_v1, zed_pointer_v1.

## Beta 11, before it ships: the director's notes from the Nov 10 shoot (recorded Nov 11 2026)

From `qa/HANDOFF_director_notes_20261110.md` (QA's Mac), the director's words quoted there. All in beta 11 (the
director, Nov 11: "We're not shipping beta 11 today ... Everything is in beta 11"); beta 11 ships Nov 12. Answers given Nov 11: belt only, Mono Regular, retake the vanilla pictures, textSec values
to be proposed.

155. **The belt's hands as a left and a right hand, icons (the director: "Instead of saying secondary, primary,
    let's just have a left hand and a right hand. Keep it simple. Put icons there.").** The empty rings read
    "Second." and "Primary", cut at 1x. The small left ring is the secondary (left hand), the large right one the
    primary (right hand). Scope: the belt only (the director, Nov 11); the Equipment tab's Held rows and the Equip
    menus keep the game's Primary / Secondary. **Built (944809c):** zw_hand_right / zw_hand_left (the wheelpx kit's open hand and its mirror) in the empty rings, dim; the belt's hint reads the game's Right Hand / Left Hand (IGUI_health_*). belt_hand_icons_check passes. QA: test 14.
156. **The Loot tab's "Coming soon" half card goes (the director: "a blank half card that says loot tab card
    placeholder ... quite a bit").** `renderPlaceholder` in ZeD_WorldWindow.lua, drawn when the Loot drawer is open
    with no item card; the capture scripts pin drawers open. Plan: the drawer folds when it has no card. **Built (a18ad11):** renderPlaceholder is gone; lootDrawerFallback turns a Loot view in tab mode into the item card, the object card, the columns or a folded drawer (a context tab that hides while open, a restored state). loot_drawer_fallback_sim 10/0. QA: test 14. **The Character window's twin (QA's Mac shoot, Nov 11):** it drew an English "Tab content - placeholder" for Loot in tab mode, through the whole gallery; the same lootDrawerFallback there (4ab9b1d), sim 16/0.
157. **An empty list says "Nothing here." (the director: "It's on a ground tile. So it should say nothing here,
    right? And that would also work for any container too.").** `UI_ZeD_Inv_Empty` (EN) "Nothing in here." to
    "Nothing here."; `UI_ZeD_St_InvEmpty` "Nothing in it." to match. ES, DE, FR already say it. **Built (a18ad11):** EN only; `UI_ZeD_St_InvEmpty` (the admin Stats card) left as it is. PTBR still reads "Nada aqui dentro."; the other languages weren't reviewed.
158. **Speech bubbles in lowercase, in Fira Mono Regular (the director: "much easier to read ... much easier on
    dyslexia. People remember shapes of words"; "mono would probably work fine").** `B.clean` in ZeD_Bubbles.lua
    upper-cases every line for the capitals-only 5 x 7 face. Wanted: `T.fontF3` (Mono Regular, the director's pick
    Nov 11), the case as typed. To check: the balloon's size and pitch (`B.LINE = 9`), ZeD_HaloText.lua's head notes
    on the same face, and what CN, CH, JP, KO and TH get today. **Built (b70175b):** B.clean keeps the case; lines measure and draw in ZeD.Font.sdf.stat through ZeD.Text (which swaps the game's faces in for CN, CH, JP, KO, TH and the Dyslexic font); pitch 13 on an 11-unit face. Went further than asked: the head notes and the Messages / guide notices too (same balloon, same B.clean); speech-only is a one-line revert. RtvFace's screens keep the 5 x 7 face. bubbles_mono_sim 29/0. QA: test 14.
159. **Windows jumping and overlapping during the gallery shoot (the director: "The windows are jumping all over the
    place and overlapping other windows ... we'll address that tomorrow").** Not looked into. QA compares new
    captures with their old twins first: the scripts' staging at 1.75x, the Mac stand-in for the runner, or the mod.
160. **Secondary text as bright as body text (the director on "Used to make": "Why vanilla text color?").** It is
    ZeD's `T.textSec`: #CDC3B3 under Orange, #B7C5C2 under Teal, against body #C5C4C3 in Dark, so labels don't read
    as secondary (the hover card's too). Build proposes values with contrast in every theme and accent, before and
    after, for the director to approve. **Measured (Nov 11, Tokens.lua as loaded):** in Dark, body text draws at alpha 0.9, so on screen it is
    #C4C6C5, 10.5 : 1 on the window (QA measured #C5C4C3); textSec is opaque at 7.9 to 10.5 : 1, as bright as body
    text under Orange and Yellow. Light is already apart (9.5 against 7.0 to 8.4). The cause is deriveReadable's ghost
    tier: the faintest colour that passes 4.6 : 1 on every surface over a white world behind the see-through windows
    (the selection wash over snow or daylight is the worst), which pushes it up to the text. **Proposed, A:** Dark's
    textSec at 7 : 1 on the window (4.5 over a white world on the plain surface): Teal #93A7A2, Orange #B2A48D, Blue
    #99A7B5, Red #B9A0A0, Green #93A993, Yellow #ABA485, Purple #A79DB1, Pink #B89DA7. The cost: on a selected row over
    a bright scene it can drop to 3.1 to 4.4 : 1. **B, with A:** body text opaque (12.8 : 1). Sheet:
    `ZeDUI/mockups/zed_textsec_v1/textsec_dark_before_after.png`. **The director, Nov 11: "A plus B". Built:** Dark's
    body text opaque (Tokens.lua), and deriveReadable's ghost tier (textSec, toneLo, accentDim) in Dark at 7 : 1 on the
    window, 4.5 over a white world; Light and High contrast unchanged. Dark's textDim read brighter than textSec (#BABBBA under Teal); the director, Nov
    11: dim the faintest. A neutral grey at 5 : 1 on the window, 4.5 over a white world: about 5.9 : 1 (#919392 under Teal). QA: test 14.
161. **QA: two sources side by side show no Cond / Amt column** (Name and Wt only); the gallery's hero shots are staged
    that way and B11_RECAPTURE.md asks for the column. **Build looked (Nov 11):** by design. Two or more sources side by side set `_compactMode` (InventoryRenderer.lua), which draws Name and Wt only; the narrowing rule isn't involved. B11_RECAPTURE.md now asks for one source open in 01 and 19, so the column shows. Giving the compact layout a bar is the director's call.
162. **QA: a stack's row takes its first item's name and bar** ("Empty Plastic Bottle x4" with a dark bar one way,
    "Water (Plastic Bottle) x4" at 80% the other). The game stacks them as one type, and the row shows the first item's facts. To decide: a stack of mixed levels shows the lowest, the average, or no bar. **The director, Nov 11: the lowest ("Your rec."). Built:** ItemMeter.ofStack, the list's row and the grid's cell; the head's name stays the game's. item_meter_sim 37/0.
163. **QA: no Hat row when it's empty** (the Equipped list draws only filled rows). As designed today; the director's
    call if it should show.
164. **A grey box over the notebook (QA's Mac shoot, Nov 11 2026: all five zqa_nb pictures at 1.75x, a see-through grey
    rectangle over the left 55% of the paper).** zedqa_reader runs just before zedqa_notebook in the same reader window:
    the print's page stayed placed (`_vanillaPage`), notebook mode never cleared it, and render laid the print's paper
    tone at the print's place over the notebook. A player reading a flyer, then writing in a notebook, gets it too.
    **Built:** notebook mode takes the print's page off and render tones only a print. reader_notebook_tone_sim 5/0.
    QA: test 14 (at 1x and 1.75x, a print read first).

165. **Closed: the read of Dec 23 2026 found nothing left to build.** **b11n's first run after load (QA's true staged check of beta 11, Nov 11 2026; for beta 12, test side).** 156 failed
    once in six (the first 4K run after load): the script set the Loot drawer to tab mode while the Character window was
    likely not on screen yet, so no prerender ran to fold it. The fold runs in both windows' prerender (3de432df), so a
    shown window never draws it unfolded; the script should wait for the window to be visible (isReallyVisible) before
    setting tab mode and reading. Also 155's off-ring peek read nil once in six (timing), and 162's list reveal still
    doesn't scroll ("row y 736, list height 650, scroll 0" at both sizes; the grid passes): scroll the list explicitly.

166. **Dragging several items shows several chips (the director, Nov 11 2026; beta 12).** "Instead of it showing just one
    chip with the item the mouse started the drag with ... that chip plus all the other chips cascaded behind it. No
    more than 5 chips, though, or maybe 3." Built: three chips at most, the dragged item's in front with its weight and
    count, two more cascaded up and to the right behind it (other kinds first, then more of the same kind, so a stack
    shows as several), dimmer, their icon only. Picked once at the drag's start (no per-frame cost; about eight extra
    draws a frame while dragging). Molecules.lua ZeD_DragState (pickBehind, drawGhost); every inventory drag goes
    through beginPending. drag_cascade_sim 13/0. QA: drag one item, two of different kinds, a mixed selection and a
    whole stack, in both windows, list and grid, at 4K and Deck; check the chips never cover the drop target under the
    pointer.

167. **The World window's Fishing tab (the director, Nov 11 2026: "The tab!! We made one for the world window" ...
    "Yes, mockup first"; beta 12).** Designed in April (ZeDUI/mockups/zed_two_windows_v1.html: a contextual World tab
    with the rod, the bait and its count and the Fishing skill; the S65 roadmap's contextual tabs Fishing / Forage /
    Animal) but never built: Forage and Animals shipped as tabs, fishing only got the rod-in-hand tension meter
    (Overrides/Fishing.lua). Now: a contextual World tab while holding a rod or by water, showing the rod, line, bait
    and count, Fishing skill and the catch log, with Cast / Reel / bait actions in the band. Mockup first
    (ZeDUI/mockups/zed_fishing_tab_v1.html), the director's approval, then the build with sims, QA at 4K and Deck,
    controller parity and all 28 languages. The gallery's fishing cinema break (40b) waits for it: QA reshoots Laura
    with the tab open.
    Mockup v1: ZeDUI/mockups/zed_fishing_tab_v1.html (3d6f7833; published for the director at
    https://claude.ai/artifact/NCgVMXakMHwL682CSrAPXk). Five states: ready to cast, line in the water, fish on (tension
    block), no bait (what fish take, where to get it, Search for bait opens Foraging on Fish Bait), the catch log.
    The director's rulings, Nov 11: bait ratings like the game (only for species already caught, from Fishing 6); the
    catch log kept for the whole game, newest 20 shown (the section reads as the log, this trip's summary on top); the
    tab opens itself when the line goes out if the World window is open; fish abundance stays hidden.
    The trophy wall (the director, Nov 11: "a button somewhere that is a trophy wall ... the top 10 largest catches
    or the largest fish of each type ... on like a plaque. And you just scroll"): mockup v2
    (ZeDUI/mockups/zed_fishing_tab_v2.html, 2ef6d95d; same link). A Trophy wall keycap in the catch log's header
    opens a full-width card: pixel-art plaques on the window's own surface, no background wall (director) (the fish, a brass plate with the game's catch
    name, weight, date, place and bait), Top 10 / Each kind (all 21 species, "8 of 21"), one scroll, the record band
    under it, D-pad between plaques, B back. Kept all game in the save (at most 10 + 21 records). The director's
    rulings: empty plaques stay a mystery ("Not caught yet", no name, as the game hides uncaught species); wall only,
    no placeable mounted-fish item; Top 10 by weight. Junk and No catch never reach the wall. APPROVED by the director Nov 11 (mockup v2, no background wall); the build starts at once (the director: "building starts now"), and QA first checks that fishing works with ZeD on today.

168. **The inventory Filter button, both windows (the director, Nov 11 2026, from QA's design audit; beta 12).** On every
    early inventory mockup (zed_two_windows_v1.html:660, :724; zed_inventory_equipped_v4, zed_loot_multicontainer_v4;
    Visual Catalog v2.0 M12, O07) beside Sort and List/Grid, never built and never dropped. The old design predates
    today's look, so: a fresh mockup first (ZeDUI/mockups/zed_inventory_filter_v1.html) for the director, then the build
    in InventoryRenderer with the Character and World windows' control rows. Checks: a sim (filter by name and by
    category; the count; clearing; list and grid; stacks; both windows), controller parity, Deck size, all 28 languages,
    QA at 4K and Deck.
    The director's rulings on mockup v1 (https://claude.ai/artifact/TNHssvRqvFywtw9wBx65mW), Nov 11: ONE filter per
    window (it narrows every column in that window), saved per container (as List | Grid is), category chips (pick
    several), and items that don't match are DIMMED in place, not hidden. Build from v1 with those changes.
    **Build (Nov 11 2026):** InventoryFilter.lua (state, matching, the bar) with InventoryRenderer (the funnel button
    left of List | Grid in every column heading; the bar under the heading across the window's list side). One filter
    per window, saved per container: the window's filter is written to every container it narrows (mod data
    ZeD_Filters by container key, as ZeD_GridViews), and a window that starts showing other containers takes the
    first one's saved filter (none: it empties; the bar stays open). Dimmed rows and cells keep their clicks, drags
    and menus; the controller's row is never dimmed; a category row with no match dims; matched letters underlined,
    matched cells edged while text is typed. Count in items ("5 of 79"), "Nothing matches", Clear (X on a pad), the
    Filter button shuts and clears. Matches once per change (text, chips, a model rebuilt). Pad: Filter, field (A:
    the pad keyboard), Clear and chips are stops. inventory_filter_sim 77/0; QA: zedqa_inventory_filter.lua.

169. **Animals quick actions and bulk select (the director, Nov 11 2026, from the audit; beta 12).** The design is in
    zed-animals-v2-fira.html: Frame 1 "Needs Attention" alerts get Milk, Shear and Go to (today an alert is a readout:
    AnimalsTab.lua:1066-1068); Frame 2 the roster's bulk select ("all hungry", "all milkable") with the game's own
    actions run on the selection. Build straight from that design with the game's timed actions. Checks: a sim
    (which alerts offer which action, the selection rules, the queued actions), controller parity, QA in game with
    real animals (milkable cow or goat, shearable sheep) at 4K and Deck. The Hunt mode (AnimalsTab.lua:31) was not in
    the director's pick.
    Built (d06c815b): Milk and Shear call the game's AnimalContextMenu.onMilkAnimal / onShearAnimal; Go to reads the
    game's "Walk to" (luautils.walkAdj). The director, Nov 11: add a Feed button to the bulk band with a food picker
    (the food you carry), feeding each selected animal with the game's own feed action.

170. **The Mods screen's Files tab and the plain-words error cards (the director, Nov 11 2026, from the audit; beta 12).**
    The design is zed_mods_file_switches_v1.html (turn off a single file of a mod; RECOMMEND 2, 3, 5: "Used by N" before
    switching off, errors shown on their file, "1 file off" on the mod's row, "Turn all back on") and zed_errors_v1.html
    (the error manager's plain-words cards; RECOMMEND 5 "Open in Mods" jumps to the Files tab at the file). The answer
    to "a mod broke my game". Build from those designs on the mod manager; how a single file is switched off must be
    safe and reversible and must survive a restart (verify the engine path first and report it). Checks: sims, QA with
    real Workshop mods (a mod with a broken file), controller parity, all 28 languages.
    **Build (Nov 11 2026):** the engine path, from 42.22's code: there is no per-file skip; ZomboidFileSystem.loadMod
    puts each loaded mod's files into activeFileMap by relative path, a later mod's replacing an earlier one's, and
    LuaManager.LoadDirBase runs each path once from that map. So a file is switched off by ZeD picks (already shipped,
    kept last) holding a one-comment copy at that path (ZeD_ModPicks: `off=<path>|<mod id>` in Lua/ZeD_picks.txt);
    the mod's folder is never written; back on falls to load order (the mod's own copy). Never a path the game has too
    (ZeD_VanillaLua.lua, made by ZeDUI/tools/mods/vanilla_lua_index.py: rerun after a game update), never a server's
    list. ZeD_ModFiles.lua (files, used by, errors per file, the jump), ZeD_MainMenuModsFiles.lua (the tab, the card),
    Messages: one card per place, plain words for two certain kinds, Open in Mods (pause window's Mods page, then the
    Mods screen at the menu at that file; places in Lua/ZeD_error_places.txt). Not built: Find in the tab, Find the
    file behind a problem (RECOMMEND 4), Bug report builder, What this usually means. mods_files_sim 75/0; QA:
    ZeDUI/qa/CHECK_pl170_files_tab.md.

171. **Search on the Skills and Equipment tabs (the director, Nov 11 2026, from the audit; beta 12).** Only a line on
    zed-roadmap-s65.html:249, so a mockup first (ZeDUI/mockups/zed_tab_search_v1.html) for the director: where the
    field sits, what it matches (skill names, perk groups; worn item names, slots, body parts), how a match shows, and
    the controller path (the pad keyboard). Then the build. Checks: a sim, controller parity, Deck size, 28 languages.
    The director's rulings on mockup v1 (https://claude.ai/artifact/QHVdDU5uCq6hD9sH4yDH76), Nov 11: rows that don't
    match are DIMMED in place; a matching group name keeps its whole group; the search lasts until the window closes
    (kept across tab switches); the Defense block hides while searching on Equipment. Build from v1 with those changes.

172. **Skill Recovery Journal: a Transcribe button in the Skills tab's key line (the director, Nov 11 2026: "build it",
    from QA's design audit; beta 12).** zed_skill_journal_v1.html's YOUR CALL item: when a Bound Journal is on the
    character, a Transcribe keycap in the key line runs the mod's own Transcribe Into Journal (the same action as the
    item's menu; the mod's own words and checks; ZeD writes nothing itself). Until now ModSupport/SkillRecoveryJournal.lua
    left it on the item (line 24). Checks: a sim (shown only with the mod on and a journal carried; greyed with the mod's
    reason when it can't run; calls the mod's action), controller parity, QA in game with the mod.

173. **Dropped on purpose (the director, Nov 11 2026, from QA's design audit; recorded so they stop showing as gaps).**
    The equipment doll's leader lines from slot to body (zed_equip_doll_v3 "Chosen", zed_equip_doll_v4_loadouts_r2;
    EquipDoll.lua's header "No leader lines point at the body"; commit ee3aa381, the director Oct 30). The container's
    own buttons stay in the bottom row (zed_loot_multicontainer_v4, zed_container_controls_v2; ContainerControls.lua
    :4-6). Neither is to be built.

174. **The dark thumbnail and the new poster, for the beta now in progress (design, the director, Nov 11 2026).**
   The Workshop thumbnail is `ZeDUI/workshop/thumbnail/year_1993_dark_animated.gif` (809 KB; source
   `src_1993_dark.py`, the eagle from `eagle_build.py`): the Dark window on a flag; THE YEAR IS 1993. SO IS YOUR USER
   INTERFACE. ALL OF IT. (ALL OF IT. pulls away into italic as the fire rises); ALL-IN-ONE / SUPERCHARGED / VANILLA /
   UI UPGRADE over the flames; the fire cools to smoke, ZeD-GUI rises from it, a bald eagle soars behind with
   fireworks. Done (not committed): `make_vdf.py` and `set_preview_gif.ps1` point at it, `tools/release/preview.png`
   and `workshop/thumbnail/preview.png` are its first frame, RELEASE_CHECKLIST steps 6 and 17 updated.
   **Done (Build, 106e2892, Nov 12 2026 3:19 pm):** `Zomboid/ZeD_design_refs/thumb/poster_zedgui_eagle.png` is
   `42/poster.png` (the director: ZeD-GUI just after the eagle rises over the G; "Yep, that works."), and the main
   menu's boombox without its antenna (`ZeDUI/art/main_menu/v7/desk.png`, `desk_lampdim.png`) is in
   `42/media/textures/ZeD/mainmenu/` (byte for byte, checked 5:10 pm). Ships with beta 12; QA sees both on the
   main menu at the next run.

175. **Design review of the tab catalog (design, Nov 12 2026; the director: "Yes, punch plus handoff").** All 50
   catalog pictures (4:50 PM Nov 11) and the 14 retakes (8:11 PM) read; the write-up with every finding is
   `ZeDUI/REVIEW_design_tab_catalog_20261112.md`. Before and after: progressive, nothing went backwards. 36 of the 50
   tabs have no picture after the fixes, so "catalog only" findings may already be fixed: check before building.
   a. **Rulings wanted (the director).** One word for unread (A2: "Unread", "Not read yet", "Unread."); one dropdown
      label format (C2: "Sort: Craftable", "Station Hand", "Category -- ALL --", "-- ALL --"); how many section
      heading styles (D6: four today); one way to pick a sub-page (C4: tab strip, pager, "Page:" dropdown); whether
      the item card's top block stays (D4: it repeats the facts below).
      **Ruled (the director, via QA, Nov 12 2026 about 3:30 pm, multiple choice):** A2 "Unread" everywhere, no
      period. C2 every dropdown reads "Label: Value" ("Sort: Craftable", "Station: Hand", "Category: All"). D6 one
      section style, the small fold-open mono line (as on Moodles, Fitness, Presets), plus the tab's title. C4 a tab
      strip for sub-pages everywhere (Radio, Vehicle and Journal move to it). D4 the item card's top block keeps Kind
      and Weight only; everything else shows once, below. Build after the Nov 12 bug-hunt fixes land (same files).
   b. **Build, small.** A1 "Belt 2" tag gets the square. A3 one frequency format for walkie and radio set, the long
      channel name not wrapping to three lines, "Channels" or "Presets". A5 Furniture: "Target" readable on the
      selected row; the pointer label off the version text. A6 no "RMB" in player text (Loadouts). A7 narrow title bar:
      "6 | 0/4500 0 / 19" needs a word. D1 the Category column truncates with room beside it. D2 disabled buttons
      (Restock, Cut, Make, Craft, Build) drop the accent ring. D3 boxed tags left on recipe cards, Skills, Foraging.
      D5 one weight format. D7 Equipped group headers cramped. D8 "unemployed" capitalized. C3 Crafting and Building
      say something when the list is empty. C7 the bare character's "1 item" over "Nothing here.".
   c. **Build, bugs.** Q1 container card "Capacity -1". Q2 Advanced Forge description over the first Required row.
      Q5 Crafting card shows a recipe that is not in the list. Q6 "Worst zone: Head (uncovered)" in a Baseball Cap.
      Q8 Identity: "Hair (24)", "Choose a row", no rows. Q10 Health "Overall 100%" with 6 of 17 injured and Severe
      Bleeding. Also Q3 (hen count), Q4, Q9, Q11 to Q14 in the write-up.
   d. **Density (design, after the rulings).** Papers, Cooking with nothing to cook, Furniture with nothing targeted
      and the item cards are mostly blank; Equipped hides its grade panel below the fold. Proposals in section 4.
   e. **QA.** Rerun the full catalog on today's main so the 36 tabs get an after picture; add Light, High contrast,
      Large text and the controller highlight for a few tabs.
      **Done (QA, Nov 12 2026, ZeDUI/qa/QA_175e_tab_catalog_rerun_20261112.md).** Gone: Q1, Q2, Q4, Q9, D3. Can't
      tell: A3 (the walkie picture has no channel list), Q11 (91.4 F in all 17 regions while insulation moves). Still
      there on 9186a50a, before the bug-hunt fixes merge: the rest; Q3's zone row says "0 animals" while Totals says
      "1 Hen"; Q5's card shows "Add Timer to Bomb"; C2 and C3 are partly done.
   f. **New from QA's rerun.** (1) Large text: the Unread tag shrinks to a bare square and the Cond / Amt column drops
      out. (2) Light: the dimmed unread flier row in Papers is pale gray on pale gray; disabled Restock / Craft labels
      are nearly invisible in Light and High Contrast (with D2). (3) Controller focus outside lists: Crafting and
      Furniture show only the hand, no 0.55 accent fill. (4) A moodle hover note sits at the right edge over the World
      window. (5) Window bodies show the scene through them in Light and High Contrast. **Ruled (the director, Nov 12
      2026, multiple choice): "Solid in Light and HC"**: Light and High Contrast always draw window bodies solid;
      See-through works in Dark only, and its help line says so.
      **Built (Nov 12 2026, the shared look core; theme_look_core_sim):** (5) ZeD.applyTheme draws every surface solid
      in Light and High Contrast (the pick is kept aside and comes back with Dark); the help line says Dark only in all
      28 languages; the Select wheel and the window menu show See-through off with "Dark theme only", ZeD setup dims
      See-through and Solid while in use. (2) grayed labels: disabledAlpha 0.6 in Light (was 2.2 : 1, now 3.3 : 1),
      0.55 in High Contrast (3.7 to 5.2 : 1); Dark unchanged. D2 was already in drawButton (a grayed button is the plain
      keycap). D6: drawSectionHeader is now the small fold-open mono line (no band, F1, T.toneLo) for every caller;
      drawTabHeader stays the tab's title. (4) verified in code (the isMouseOver gate); by-hand QA is 175g. (3) not
      changed here: the shared mark is right (the hand style is the hover wash and the hand by design; lists look
      filled because the focused row is also the selected row); Crafting and Furniture's controls are call sites (G3).
      Fixed (d8d55f6e4): the chat window dims while idle only where See-through works (Dark).
   g. **QA by hand, the moodle note (review of the build's fix to f(4), Nov 12 2026).** The moodle layer no longer
      raises itself; a moodle answers the pointer only while the engine's own picking says nothing above the layer
      holds it (isMouseOver). zedqa_moodles and zedqa_moodle_quarters (and the sims) stand that picking in with the
      pointer, so no script shows it working. In a real run, with the real pointer: put the moodles right, then left,
      then in the bottom row; at each, point at a moodle with no window over it (its balloon shows after the hover
      pause), then drag the Character or World window over that moodle and point at it again (no balloon, no note
      over the window). Same run, under -debug: Furniture's chip at the cursor's tile in the lower right corner sits
      above the game's position line (x: ... y: ...) as well as the version line, with any cheat lines on.
   h. **Built (Build, Nov 12 2026), C4, C1, D6 and C6 for Radio, Vehicle, Journal and Maps.** C4: one sub-page
      strip, ZeD.SubTabs (RadioTab.lua; the library's tab in a row, as Animals and Furniture): Radio has a tab per
      radio (the set's name; two alike carry where each is), Vehicle a tab per vehicle (its type a tag at the right),
      Journal its pages as tabs; the "< Secondary (1) >" pager and the "Page: Journal" pop-up are gone. A strip
      short of room closes up, then cuts the longer names, then shows the tabs round the open one. Pad stops
      radio:tab:n, mech:veh:n, jtab:page (A opens; with one radio or vehicle no stop); the wheel over the radios'
      strip steps. C1: Journal opens with its title (the search at its right), Maps with "Maps" (not in the
      pop-out). D6: Vehicle's and the trailer's card sections, the Maps side list's sections and the Journal's
      kills head are the small mono line (drawCategoryRow); Radio's Channels / Heard / Power already were. C6:
      Maps' icon buttons name themselves in the help line under the pointer and the controller ("Unfold: Open
      the map..."; UI_ZeD_Map_HelpNamed, 28 languages). subpage_tabs_sim. QA: each tab at the Deck and 4K, Normal
      and Large text, mouse and pad; a car lot (several vehicles) and three radios at once.
      **QA's scripts to update (Build, Nov 12 2026; Build does not edit them).** The old stops and fields are gone:
      "jpage" and its "jpage:<n>" rows, w._journalPageBox, w._journalPageOpen and w._journalPageZones (Journal), and
      "mech:prev" / "mech:next" and "radio:browsePrev" / "radio:browseNext" (no QA script uses the last four). New:
      stops "jtab:<page>" (1 Journal, 2 Notebooks, 3 Papers, 4 Recipes), "radio:tab:<n>" and "mech:veh:<n>"; the
      Journal's tab rects are w._journalTabZones (each with .page); ZeD.JournalTab.setPage(win, n) opens a page.
      Scripts that still use the old ones: zedqa_uncovered21.lua line 65 (mousePop on "jpage", waits for
      _journalPageOpen, looks for "^jpage:" rows: make it a click on a jtab), zedqa_bands_probe.lua lines 34 and 43
      ("^jpage$" in POPS, "_journalPageOpen" in the open list: drop both), zedqa_cov_reading.lua lines 616, 734
      and 990-998 (the Page box check: check a click on the Recipes tab sets _journalSubTab to 4 instead). The
      b8n2_regression and b8n4_regression logs show "jpage=1" and a "jpage(U)" stop; a new run shows the jtab
      stops instead (a baseline change, not a fault). gallery_nov1_story.lua's Journal spread is updated (it shows
      the title and the strip; the spread's arrow at the old Page box wants a re-anchor on the next gallery run).
176. **Lua Console 93 Professional Edition: the Lua console as its own mod (the director, Nov 12 2026, via QA: "I want to release this as a
   separate mod. Just the console. Call it like Console Pro 93"; ships with beta 12, the same day, after QA passes
   both).** Debug mode only, for mod makers. Built by ZeDUI/tools/products/build_luaconsole93.py from ZeD's own console
   files (one source: every console fix reaches both), into products/LuaConsole93/42 and, staged, Zomboid/mods/
   LuaConsole93. No clash with ZeD-GUI: its own Lua, texture and font paths (LuaConsole93/), its own Translate keys
   (UI_LC93_*) and globals (LC93); with ZeD-GUI on, every file returns early and ZeD-GUI's console is used. Name
   "Lua Console 93 Professional Edition" (the director, Nov 12), id LuaConsole93, kept in one place in the tool. QA: alone on vanilla, both installed
   in each order, its own release check (ZeDUI/qa/CHECK_luaconsole93.md). Its own Workshop item, gallery and update
   track: the upload is the director's go. Waits on the console fixes from the Nov 12 bug hunt.
   The director, later Nov 12 (via QA): "a brand new workshop item ... our first real mod that's not in beta that
   anyone can use, and you don't have to have our 0-day graphical user interface to use it." So: version 1.0.0, no
   beta wording or BETA tape anywhere; no ZeD-GUI dependency (works on the plain game alone); every console bug from
   the Nov 12 hunt fixed first; QA runs a full release pass on it standalone. Launch plan:
   a. Build: the generator, the guard, the sim, CHECK_luaconsole93.md (in progress).
   b. Art: products/LuaConsole93/workshop/preview.png (512x512, 1993 box art, no tape), poster.png, icon.
      **The director, Nov 12 2026: the box art is being made with design, not Build.** The generator's own
      preview.png and poster.png are stand-ins until design's art arrives; then the generator copies design's files.
      **Design, Nov 12 2026: the art is in.** `ZeDUI/art/lua_console_93/` holds preview.png and poster.png
      (512 x 512, the same picture), icon.png (64 x 64), the box, front and back panels for the gallery, and the
      source; handoff `ZeDUI/HANDOFF_design_lua_console_93_box_20261112.md`. The director approved it ("Awesome.
      Wrap that up for build to use."). Publisher on the box: DOIDBRO & BUZZLORD SOFTWARE, DIVISION OF LANGUAGE
      PROTOCOLS LLC. Version 1.0, no beta wording, no ZeD-GUI named. Build: point the generator at these three files.
      **The director to Build, Nov 12 2026 (multiple choice):** the icon ships ("Ship it"; it is the wheel slice's
      picture too); the box's six middle dots become hyphens ("Hyphens, design re-exports"): design swaps them in
      `lua_console_93_box.html` lines 126 and 128 and exports again (handoff, Open 4).
   c. Page: workshop_description.bbcode (a 1.0 tool for mod makers, debug mode, works alone; with ZeD-GUI on,
      ZeD-GUI's console is used), the director approves the text.
   d. Gallery: QA shoots the log with filters, an error opened, the scratchpad, autocomplete, the Commands page and
      the Deck size, standalone on the plain game; framed like ZeD's gallery only if the director wants.
   e. QA: alone on vanilla, both installed in each order, the release check.
   f. First upload: a new item (no publishedfileid yet). Build stages it and writes its .vdf; the director's SteamCMD
      paste creates the id, which then goes into the generator and the .vdf for every later update. Same day as
      ZeD-GUI beta 12.
177. **Maskarad's Summer Car works with ZeD's Vehicle tab (a Workshop player's report on beta 11, via QA, Nov 12 2026: "The
   engine components window closes immediately after inspecting the engine. Its normal behavior is to open next to the
   car parts window.").** Summer Car (id MaskaradsSummerCar, Workshop 3790160840, version 0.0.1) hangs its engine
   components window off the game's mechanics window (MSC_EngineComponentsWindow.lua: it auto-opens from
   ISVehicleMechanics:prerender, tiles beside it, closes when it is no longer really visible, and swaps the Engine
   part's "Take engine parts" / "Repair engine" for "Inspect engine components"); ZeD never shows that window, so the
   engine window dies at once. **Ruled (the director, Nov 12 2026, multiple choice): "ZeD's Vehicle tab"**: keep ZeD's
   Vehicle tab and fit Summer Car's engine window beside it (not the game's window handed back). The director, later
   that day: "it's a very popular automotive mod, just like Roadworthy. So I would like to support it because it's
   actually a mod that I would like to try whenever I get to play the game." So every part of Summer Car that meets a
   ZeD screen is in scope, checked with the mod on: the engine window, its wheel slices (ECU diagnostics, push), its
   context-menu options (the engine lift and the rest), the animal-tow overlay and the push hotkey. Build: a ModSupport
   file that gives Summer Car what it reads from the mechanics window, from ZeD's Vehicle tab; the Engine part's menu
   in ZeD's tab follows the mod (Inspect engine components; no Take engine parts / Repair engine); the ECU radial and
   the engine lift paths checked; Summer Car in StepAside's supported list; a HOOK_MAP row; a sim that loads the mod's
   own file when it is on disk; a QA script with the mod on. QA: the bug with ZeD on and the mod's normal look with
   ZeD off first, then the after-check. Risk the director accepted: it leans on the mod's insides, so a Summer Car
   update can break it; the QA script is the early warning.
   - **Built (Nov 12 2026, branch worktree-wf_6e622d4f-33c-5):** `ModSupport/MaskaradsSummerCar.lua`: an anchor in place of
     the game's window, really visible while the Vehicle tab shows the inspected car; ZeD runs the mod's own auto-open
     against it (after the World window stands still 150 ms, only where the mod's update would keep the window) and
     closes the engine window with the tab. The player's close lasts through a fold, a roll, another tab or a card (it
     ends with the World window closed, another car, the inspection over, access lost and back, or death); a fold's own
     close comes back with the tab. ZeD's window never moves: with no free side the engine window takes the larger side
     at the mod's widths, and moves again only if the World window grows into it undragged. The pointer on it holds
     the roll-up; a pad handed back goes back. `MechanicsTab.lua` gets a general `addExtras` hook: the Engine's footer
     has Inspect engine components (no Repair engine / Take engine parts), and the mod's own menu option points at
     the anchor. StepAside lists the mod; HOOK_MAP row. Sims `summercar_sim.lua` 2197/0 and `summercar_contract_sim.lua`
     62/0 (the mod's own files); the touched sims unchanged. In the game: `batch_summercar.ps1` (zedqa_summercar.lua),
     not run yet. The Compatibility thread line is a draft for the director
     (`ZeDUI/workshop/steam_threads/supported_summer_car.txt`), not posted.
178. **Two shared row sizes under the title bar (the director, Nov 12 2026, via QA).** "Everything below the toolbar no
   matter what tab you're on or what container you have active, it's all generally in the same row ... one long row,
   and then below it is a sorting row ... So all those sorting bars need to scale consistently." Ruled: "Shared sizes.
   That sounds like the simple answer to an overly complicated question I was trying to ask." Row 1, the strip (text
   and buttons), runs from the tab strip's top cell across the header to the container strip's top cell, in both
   windows. Row 2, the secondary or sorting bar, runs the same full width. Each row has one shared size used by every
   tab, both windows and both side strips, and follows text size and UI scale. Today row 1 is ZeD.Spacing.tabHeaderH = 37
   (UI scale only, not text size: too tall at Small, pinched at Large). Row 2 is scattered: T.sp.colHdrH, T.px(20) in
   CW 1218/3670 and WW 381/3129, Foraging 15/20, Journal 15, Skills 20, a Crafting 60 estimate. Its labels stay tiny at
   Large. Check at Deck size with Large text. Ties to D6 and D7.
179. **Dashboard interior colors (the director, Nov 12 2026, via design).** "We're not changing any looks. We're just
   changing colors." Each civilian dashboard gets three cabin colors by group (station wagon; 70s; 80s; 90s late
   models; sports and luxury leather), public service dashboards all become standard black, and a car's paint sets the
   odds of its interior ("a different color exterior, you might get a chance of getting a different color interior").
   Colors, decade lists and odds approved. Handoff: `ZeDUI/HANDOFF_design_dash_interior_colors_20261112.md`; review
   sheets `ZeDUI/art/dash_colors/`; ramps and table `ZeDUI/tools/dashpx/colors.py` (plates only). For Build: full
   builds per color (sprites and night pictures carry the cabin color), naming and loading, reading the paint color
   (not verified), storing the roll on the car, the plate checks per color. Nothing in `42/` yet.
   **Build, Nov 12 2026:** every color goes through the whole build and the night bake, each passing the tab, mover,
   legend and needle checks; the export stops unless a design's colors give one parts file (the only allowed
   difference, a mark's model-line shadow read off the vinyl, is "cabin" in the parts and per color in the data). A
   picture that differs by color ships as <name>__<cabin>; 626 pictures where there were 272, about 141 MiB if a
   session loaded every color of every dash, at most 3.3 MiB for one car's dash (as before). The paint reads
   (getColorHue / Saturation / Value, as vanilla's paint window does); the bucket and a roll from the key number pick
   the color, the same on every machine, and the car keeps it as ZeD_cab (client its own copy, the server where it
   writes the odometer or the tray), so a repaint never changes it. Unreadable paint takes the silver row. Fleet black,
   plain names. Light brown and the darker beige print the dark legend ink (the 0.42 rule, as the old tan and beige
   did) and get the cocoa key fob. Sims: dash_cabin (odds against this handoff), dash_odo CABIN, vskdash.
180. **Radio and TV faces, round 4 (the director, Nov 12 2026, via design).** The ValuTech (black) radio, the Premium
   Technologies (red) radio, the makeshift radio and the antique television redrawn against the game's models and
   approved. The black radio lost its analog dial; both radios are 14 px taller (an aerial); the makeshift at 257 has a
   wider board, a large speaker and two Spiffo Cell C batteries; the antique TV's control side is black in a chrome
   frame. Control ids unchanged. Handoff: `ZeDUI/HANDOFF_design_radio_tv_faces_round4_20261112.md`; the 19 changed
   plates and review sheets in `ZeDUI/art/rtv_faces_r4/`; designs edited in `ZeDUI/tools/physpx/`. For Build: copy
   the plates, merge their PhysPx entries, fit the taller radios in the card, platesame. Open with the director: the
   makeshift's big speaker exists at 257 only. Nothing in `42/` yet.
   **Build, Nov 12 2026:** row 1 is T.stripH and row 2 T.sortBarH, both from the text size and the UI scale
   (37 and 20 at Small and 1080p, 43 and 24 at Large). The sort bar's words stay F5 at Small, so the narrow
   headings (Cond / Amt in every language, the Equip protection heads) look and fit as before, and are F1 at Large.
   Kept their own height on purpose, not row 2, so not a fault: the station band under the station select (Craft,
   Cooking: a heading and an icon, 28u) and the Animals back bar (a full-size button, 34u); their lines fall below
   the container strip's sort row.

181. **Full-card faces for the radios and the CD player (the director, Nov 13 2026: "If it's a full card, it can only load a full card stereo").** A placed radio opens in the World window's full card, where today its half-card face sits centred with blank space either side (QA, zqa_rtv_4a_radio_red_placed.png). The director chose: design draws full-card faces (336 / 392 / 450 / 562) for radio_black, radio_red, radio_handbuilt and cd_player, ids unchanged. Handoff: ZeDUI/HANDOFF_build_full_card_radios_20261113.md. zedqa_rtv now fails a face that leaves more than about 20 px either side. Design done: item 183 (the three radios; cd_player keeps its half-card face, the director).
182. **Main menu desk: the Lua Console 93 box, and a stereo for the boombox (the director, Nov 13 2026, design).**
   a. "I want to add Lua Console 93 box next to the Sims box on the right side of the Sims box. There's two blank books
   there. Just remove the two books, put the Lua Console 93, the spine of the box ... software boxes were just, there
   was no standard size ... So we can make this one taller." The spine from `ZeDUI/art/lua_console_93/`, taller than
   the boxes beside it.
   b. "Once we're done with the stereo faces, we're going to switch out the boombox for one of those stereos." The faces
   are done (item 183). The director's pick, Nov 13 (corrected at once from the black radio): the homemade radio ("No black radio,
   homemade radio, homemade radio.")
   c. The desk lamp: "This is the lamp I want to replace the one that's currently on the desk in the main menu. So we
   can edit that while we're editing in the Lua console 93 professional edition box." The game's blue-shaded table lamp
   (teal-blue drum shade, thin dark stem, round base); references in `ZeD_design_refs/main_menu_refs_20261113/`.
   Both pictures change (lamp lit and `desk_lampdim`).
   **Drawn, Nov 13 (design): `ZeDUI/art/main_menu/v8/`** (both pictures, `README_v8.md`, the script). As the
   director then ruled: a. the box is in, spine reading LUA CONSOLE 93 / PRO EDITION; b. the **black radio** after all
   ("Let's go with the black radio"), the boombox's handle off the poster; c. **no lamp at all** ("Just get rid of the
   lamp ... It blocks a poster"), the warm light kept as "a light from just off screen". For Build: the boombox's
   meter needle (NEEDLE_C) has nowhere to be and should go. The Project Zomboid poster has a new picture of its own (a navy night: a
   house, a zombie in silhouette stumbling toward it, two trees, the moon; original, not the game's box art).
   **Approved by the director, Nov 13 ("Looks good, thank you."). Ready for Build.**
   Then the soda can, redrawn the same day: a rim, a smaller lid on a tapered neck printed orange, the pull tab at
   ten o'clock and its opening (after the director's photo), the label orange with no white strip, SODA gone, the
   picture lower and ORANGE in white. The director: "it looks great. So, commit."
   Art in `ZeDUI/art/main_menu/v8/` (replaces v7); goes into `42/` with item 174 once QA is clear.
183. **Radio faces, round 5: the full card, and the red radio redrawn (the director, Nov 13 2026, via design).** Answers
   `HANDOFF_build_full_card_radios_20261113.md`. `radio_black`, `radio_red` and `radio_handbuilt` now have
   full-card faces at 336 / 392 / 450 / 562 (the face as wide as its key; bigger sets at 450 and 562). The red radio is
   redrawn on both cards: controls left, one D-shaped speaker, round chrome buttons. No battery door on either store
   radio (the meter stays and is the click area). Approved. Handoff:
   `ZeDUI/HANDOFF_design_radio_faces_round5_full_card_20261113.md`; 30 plates and sheets in `ZeDUI/art/rtv_faces_r5/`;
   designs and the pick table edited in `ZeDUI/tools/physpx/`. Replaces round 4's radio pictures (item 180); the
   antique TV from round 4 stands. `cd_player` gets no full-card face, by the director (Nov 13: "The portable CD player is fine. It was the red
   radio, the black radio, the radios that we just did."). Nothing in `42/` yet.
184. **Controller: A won't place an item (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: done: built in beta 14-15, QA checked in game and the director confirmed.) Was: open - logged only, no work yet (the
   director: "just mark these down as bugs, not to do anything yet"). With an item in place mode (the game's placement
   outline), A does the nearest world action instead: sits on a chair, opens a window. The item can't be placed with the
   pad at all. Likely ZeD's A handling takes the press before the game's placement cursor. Not reproduced by QA yet.
   **The director, Nov 15 2026, playtest on beta 14:** placing an item now works. Still wrong: placing it next to something
   with its own action, like a window, also does that action (the window opened). Logged only, no work yet.
185. **Sardines' Workshop comment (Nov 14 2026): three reports, no details yet.** (Nov 16 2026, QA: question: waiting on Sardines' reply.) Was: open - logged only. (a) some clothing
   not recognized (doll / Equip tab?); (b) "optimisation issues", no place named; (c) an error "concerning the mod menu".
   For (c), Build found today that mods with an interlaced poster.png (CyesPushDoors 3807747522, EN_Newburbs 3520263838)
   log "unsupported interlace method" when picked in the Mods list; the game's own Mods screen does the same, so not
   ZeD's (the director). Replied on the Workshop asking for the items, the place and their mod list; waiting on them.
186. **Controller: D-pad right from the Character window's container strip lands on the World window's Take all button, not its container strip
   (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, QA checked in game (wpt).) Was: open - logged only. With the inventory open, focus on a container icon in the
   Character window's strip, D-pad right should go to the nearest container icon in the World window's strip. Instead it
   crosses to the World window but lands on its Take all button first (the director's correction, same day: not Drop). Breaks the pad rule "natural directions,
   land on the closest thing". Not reproduced by QA yet.

187. **Controller: Start won't pause the game while the inventory is open (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass); beta 17's 263 widened it, checked.) Was: open -
   logged only. With the inventory windows open, pressing Start does nothing; the pause menu doesn't come up. Likely the
   open ZeD window's pad handling takes Start. Not reproduced by QA yet.

188. **Controller: the pause menu loses pad focus, and the D-pad opens the wheels behind it (the director, Nov 14 2026,
   playing).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open - logged only. In the pause menu it is easy to end up with nothing selectable. While stuck that way,
   the D-pad opens ZeD's D-pad wheels instead of moving up and down through the pause menu's buttons, so the only way out
   is the mouse (Resume by hand). Likely the pause menu's pad focus is lost and ZeD's wheels take the D-pad while it is up.
   The trigger (the director, same day): Start to open the pause menu, then Y. After Y the game is in mouse and
   keyboard mode and the controller is not recognized; the D-pad then opens the wheels. Y likely runs ZeD's Y (both
   windows) or switches the input mode while the pause menu is up. Not reproduced by QA yet; may share a cause with 187.

189. **Wearing clothing straight from a world container puts it on, then takes it off and puts it back (the director,
   Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open - logged only. Equip on a garment that sits in a world container (not the character's
   inventory): the character wears it, then unequips it and returns it to the container. Possibly ZeD queues the game's
   transfer-back after the wear (the "put it back" step meant for a cancelled action) or runs equip and a return in the
   wrong order. Not reproduced by QA yet; controller or mouse not noted.

190. **Controller: the ID card (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open - logged only. Two faults:
   a. The pad can't reach the picture: the avatar and the photo button are never focused.
   b. Hair and Beard are hard to move through. A press either closes or opens a disclosure, and the page jumps down to
      the greyed-out hairstyle options instead of staying up where the radio buttons are. The trigger (the director, same day):
      D-pad left or right from Hair and Beard is what makes the page jump. Breaks the pad rules (focus
      stays where you are; disclosures first; no jumps). Not reproduced by QA yet.

191. **Controller: the Journal's tab strip lags the first time (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open - logged only.
   D-pad left/right through the Journal tabs (Journal, Notebooks, Papers, Recipes, Loadouts) lags on the first pass, while
   each tab builds; after that it's fine. The lag lets the press overshoot the wanted tab and land in the inventory.
   Likely each tab's first build runs on the press. Not reproduced by QA yet.
192. **Controller: Training materials' sub-items can't be reached (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open - logged
   only. Opening a group (Blacksmithing) shows its books, but D-pad down goes to the next group (Butchering), not the first
   book (Blacksmithing 1). The opened group's rows aren't in the pad's list. Not reproduced by QA yet.
193. **Moodles above the belt cover the button hints (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14; needs the director's eye (QA never saw it).) Was: open - logged only. With
   the moodles placed above the belt, they sit over the controller button hints. Not reproduced by QA yet.

194. **Controller: the death screen can't be navigated (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open - logged only. After
   the character dies, the pad can't move through or press anything on the death screen. Not reproduced by QA yet.

195. **Controller: long cards make the footer hard to reach (the director, Nov 14 2026, playing).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open - logged only. On
   a card with a lot of content, the pad has to step through every control or row to get down to the footer's actions.
   Not reproduced by QA yet; which cards not noted.

196. **Controller: the Safe mode dialog sticks open (the director, Nov 14 2026, live check).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. The logger shows: Back
   opened the game's Back wheel, then a ZeD_Prompt (the Safe mode dialog) took pad focus; Y while it was up moved focus
   to the Character window and the dialog stayed on screen with nothing focused on it. Y should not leave a dialog: a
   prompt keeps focus until it is answered or closed with B.
197. **Controller: no way into or out of search mode from the D-pad wheels (the director, Nov 14 2026).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. The
   wheels (ISRadialMenu on the D-pad) have no slice to start or stop searching (the game's foraging search mode).

198. **The Journal's Recipes "Sort" pull-up menu has no background; its text can't be read (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open. With the Recipes tab's Sort box opened on the pad, the list that opens above it draws no panel:
   only the dotted focus box of a row and a sliver of teal ("ab", a clipped label) show over the recipe list, and the
   choices themselves can't be read. Picture: %USERPROFILE%\Zomboid\Screenshots\zqa_ptl_now.png (crop
   zqa_ptl_sort_menu_crop.png), 4K. Likely the pull-up's background and rows aren't drawn (clipped by the tab's stencil
   or drawn under the list) when it opens upward.
   Not only Recipes (the director, same day): the World window's sort pull-up menus have the same fault, black text on
   a black background, unreadable. Picture: zqa_ptl_sort2.png. So it is the shared pull-up (dropdown) itself, likely
   its background or text color on the pad / upward path, not one tab.

199. **Controller: A on a paper's Read button does nothing (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. Journal > Papers
   > Knox Knews - July 2 1993 (Read: Not yet): the pad's focus mark is on the Read button, and A was pressed about 20
   times (11:45:28-11:45:48 in the logger: "press A | focus Character", no cursor, not paused). Nothing opened and the
   paper stayed unread. Picture: %USERPROFILE%\Zomboid\Screenshots\zqa_ptl_now2.png. The press reaches the Character
   window; its A on that button doesn't run the Read action.

200. **Disassemble in the context menu shows letters, not the object's picture (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14; needs the director's eye.) Was:
   open. The right-click menu's icon strip (ZeD_ContextMenu, on the pad) lists the objects that can be taken apart with
   two-letter placeholder tiles: "ST" (Steel Counter), "CH" (Chrome Industrial Sink), "ST" again, where the game's own
   icon (the object's sprite) should be. Picture: %USERPROFILE%\Zomboid\Screenshots\zqa_ptl_now5.png (the strip under
   "Disassemble > Steel Counter", script name fixtures_counters_01_39). Likely the menu has no item icon for a world
   object's option and falls back to letters; the object's sprite texture should be drawn instead.
   After 9ba39ad3e (the director, playtest): the sprites show now, but tiny. A tile picture fills only part of its tile
   (a coffee table sits low in a tall tile), so drawn at tile size most of the slot is empty. Dim is right when the
   tools are missing. Wanted: trim each sprite to its drawn pixels (the texture's own offset and size) and scale that up
   to fill the slot. Picture: zqa_ptl_disassemble.png.

201. **Y opens the windows with a one-frame stretch on the World window (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14; needs the director's eye (too short for a picture).) Was: open.
   Pressing Y to open the inventory, most times (not every time, more with quick presses), the World window's inventory
   side draws stretched about halfway down the screen for 1 or 2 frames before it settles. Likely the first frame draws
   before the window's height or roll-up state is set (a frame at the unrolled or default size). Too short for a still;
   a frame-by-frame capture or a per-frame height log on open would catch it.

202. **Controller: D-pad right from the World window's floor container drops into the footer (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open. With focus on the floor (Ground) icon in the World window's container strip, Right should stay in
   that top row and reach the Filter or List/Grid button. Instead it goes down to the footer: the logger reads
   "spatial right -> flat[9/12] (panel) zone=worldCtl [World]", then Right again goes "(cone)" to worldCtl 10/12 and
   "back to worldCtl:take". The row's own buttons (filter, list/grid) aren't the nearest stop to the right in the
   search, or aren't stops at all. Same family as 186 (the strip's neighbors).
   Worse (the director, same day): with the container empty, there is no way at all to reach the header row with the
   Filter and List/Grid buttons on the pad. The stick clicks still work (L3 sorts, R3 switches List/Grid), so
   the functions are reachable; only D-pad navigation up to the header is missing.
   Other direction too (the director, playtest, Nov 14 2026, on b529d4b56): with the container empty, Down from the
   header doesn't reach the footer. That matters most for the oven's controls, which sit in the footer.
   Still failing after f0710337c (the director, playtest): the microwave as the World window's container, empty; on
   its header, Down does nothing, though the footer has the microwave's settings and On buttons. The logger: a dozen
   "press DPadDown | focus World" with no "spatial down" line at all, so the move found no stop.
   **QA, Nov 14 2026, on 80f1fa114 (zedqa_stops_202.lua, 4K): passes.** An empty microwave as the World container (not
   powered: the drag strip is outdoors, so the foot had take / same / floor only). Down from the header's Filter now
   lands on worldCtl:floor, the nearest foot control; Up from there goes back to the Filter. Before the fix (6088f4757)
   the same Down stayed on the Filter. A powered microwave's own foot controls go on the director's playtest list.

203. **Controller: Furniture tab's Pick up loses the chosen square when the windows come back (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. In the World window's Furniture tab, Pick up on the pad: you leave the window and move the cursor
   with the D-pad to the square you want (normal). Then opening the inventory again (Y) snaps the target back to the
   square the character stands on or faces, not the chosen one, so nothing can be picked up. The Furniture tab's cursor
   needs to keep the square chosen while the windows were away, or the tab needs a way to confirm the pick from the
   cursor without reopening the windows.

204. **Controller: in the map, LT zooms out AND does the character's left-trigger action (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. RT zooms in cleanly. LT zooms out, but the character also plays the game's left-trigger world action
   (the shove / push animation) at the same time. The map should take LT alone while it is open.
205. **Controller: aiming no longer closes the inventory windows (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, redone in beta 15 as 237, QA checked in game.) Was: open. Aiming
   with the stick while navigating the World window doesn't close the windows, though it should (the pad's "aim to
   close"). Seen right after 204, in the same session; may share a cause (the windows or map not giving the pad's aim and
   triggers back to the game, or vice versa).

206. **Design: ZeD-style replacements for the search mode graphics (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: open, waiting on Design's pictures and the director.) Was: open, for
   design. When search mode is on, the game draws its own markers: the target graphic, the pin icon, the arrow, and the
   eyeball over the player's head. The director: "That icon and those graphics we need to create replacements for that
   match our style." Needs a design pass (pixel icons in the ZeD set), then Build wires them in place of the game's.

207. **Controller: the World window's Radio tab can't be reached with the D-pad, and the radio's header can't be
   reached back (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. Two faults:
   a. Down the World window's side tab strip, the D-pad stops at Animals; the Radio tab below it can't be focused.
   b. Inside the Radio tab: after going down into the channel list and picking a station, then back up into the face's
      buttons, the pad can't get up to the radio's header (the tab's top row) again.
      Details (the director): Up stops at the face's Power button and goes no higher; Left or Right from there jumps out
      to the next panel or the tab strip, so the header row above the face is never reached.

208. **Closed: built, then replaced or taken out again (the read of Dec 23 2026).** **Turning on an oven from the right-click menu should open its tab (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open,
   a request. Not a bug after all: the oven's controls are reachable on the pad from the inventory window's footer (the
   director found it). But the director wants it easier: choosing the oven and turning it on from the right-click menu
   should open the World window on the tab that holds the oven (the crafting / stations tab), so its controls are right
   there.

209. **Controller: the oven's controls pop-out (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. On the oven's controls
   (Station > Oven > pop-out):
   a. Up and Down move between the controls left and right (the direction doesn't match the layout).
   b. On a control, Left/Right turns its dial (fine), but turning past the end makes the D-pad leave the controls
      window, and then the pop-out can't be closed. A dial at its limit should keep the press (no exit), and B should
      always close the pop-out wherever focus is.
   The only way out today (the director): walking far enough from the oven closes it. Aim-to-close doesn't work (205),
   so with the pop-out stuck there is no controller way to close it in place. Fixing 205 or giving B the close covers it.

210. **Audio pops: short high-pitched clicks and noise during some navigation (the director, Nov 14 2026).** (Nov 16 2026, QA: partly done (the double click, beta 14); the rest is the game's own audio bug: question to the director, close?.) Was: open. Heard
   while playing and while QA ran tests; hard on the ears; not seen in vanilla play on streams, so likely ZeD. Not yet
   tied to one action. QA measured (ZeDUI/tools/qa/zedqa_sound_count.lua, getSoundManager proxied): ZeD asks for exactly
   one UISelectListItem per D-pad move, on the list, the tab strip, 10 fast presses, and the real pad's double dispatch
   (onJoypadDown + onJoypadDirDown in one frame); never more than 1 sound in a frame. So it isn't ZeD stacking its own
   clicks. Still to rule out: the game's own Java-side sounds playing at the same moment as ZeD's (two clicks at once),
   sounds started and cut off in the same frame (stopSound / a sound per draw), or a non-UI cause (the radio's static,
   the modem sound, an emitter on the windows). Needs the director's note of which actions pop, then a log of every
   sound call around them.
   Vanilla too (the director found it, Nov 14 2026): the game's own Bug Reports forum has "[Windows 11] Critical audio
   bug - random blips & extreme volume spikes" (Steam discussion 846244042087945229, Dec 2025): random digital blips, cut-outs
   and loud returns in plain solo play, on some Windows 11 systems, suspected in the game's Java audio backend. That fits
   the two playtest pops with no Lua sound at all. ZeD's part is the quick-repeat click (one pop lined up with clicks
   about 230 ms apart) and the double click on a window switch (fixed in 3484759bc).

211. **A ZeD setup choice for UI sounds: volume, or off (the director, Nov 14 2026).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open, a request. The director
   doesn't like UI sounds but knows some players rely on them. Wanted: in ZeD setup, a way to turn ZeD's UI sounds off
   or lower their volume. ZeD already plays every click through its own calls (the game's UIActivateButton,
   UISelectListItem, UIActivateTab, UIToggleTickBox and so on, from about 90 places, mostly local sound() helpers), so
   one shared helper could read the setting; the default stays on, since the sounds matter to some players.

212. **Bumpers cycle each window's tabs (the director, Nov 14 2026).** (Nov 16 2026, QA: built in beta 14; needs the director's hands with a controller.) Was: open, a change of design. Today LB focuses the
   Character window and RB the World window (switching between them). The director: "it'd be better if the right bumper
   cycled through the world window tabs and the left bumper cycled through the character window tabs." So LB steps
   through the Character window's tabs and RB through the World window's tabs (presumably bringing that window's
   focus with it). Replaces the Oct 23 bumper rule (LB Character, RB World); the controller map, hint strip and the
   survival guide's pad pages change with it. Open questions for the director before building: wrap at the end or stop;
   does the press also move focus into that window; how to cycle backwards.

213. **Controller: the main menu desk can't be navigated outside the Main menu window (the director, Nov 14 2026).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open.
   On the pad, the Main menu window's list works (Continue, New game, Load game, Join a server, Host a game, Tutorial,
   Options, Mods, Credits, Quit). Nothing else on the desk can be reached: the menu bar (ZeD, File, Multiplayer,
   Settings, Debug), the desktop icons (Pasties, CletusWorks, ProtoPOP3 Mail, Documents, Project Zomboid, New game,
   Load game, Join a server, Options, Mods, Trash) and a window's close box. The desktop needs pad stops and a way to
   move between the menu bar, the icons and the open windows (and B or a close stop to shut a window).

214. **Controller: the Character and World windows' title-bar menu can't be reached (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14 for the Character and World windows; other windows still open (228i, beta 18).) Was: open. On the pad the title bar's pins are stops (charTitlePins), but the window's options drop-down
   (the menu button at the title bar's right, "Z options") is not, so its choices are only reachable through the
   radial wheel. The director's rule (saved as a design rule): two ways to do everything. Every action must be doable
   inside the Character or World window itself (unless the game simply isn't built that way), and also a second way
   through a context menu or the radial wheel. So: the title bar's menu needs a pad stop next to the pins, and an audit
   of what is wheel-only or window-only would follow the same rule.
   After 3cbe32515 (the director, playtest): the window box stop works (Up reaches it, A opens the menu, B closes it,
   Left goes to the pin), but it draws no focus mark: nothing shows it is selected, though the hint strip offers A.

215. **Controller: the on-screen keyboard from the inventory filter takes no input (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was:
   open. A on the inventory's filter field (view:fbar:field) brings up the on-screen keyboard, but nothing on it can be
   used and B doesn't dismiss it; only an aim escape clears it. The logger shows every press while it was up still
   going to "focus Character" (D-pad moves in charMainInv, B twice with no effect): the keyboard never takes the pad.
   It needs the pad focus when it opens (and to give it back to the field on close), with B closing it.

216. **The World window's tab for a TV says "Radio" with a radio icon (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. With
   a television open in the World window, the side tab and its label read Radio and show the radio icon, though it is
   clearly a TV. The tab's name and icon should follow what is open: Television (a TV icon) for TV sets, Radio for
   radios; or one name that covers both (the game's "Radio / TV"?) if the tab holds both kinds. Picture:
   zqa_ptl_tvtab.png.

217. **Closed but for its log line, which stands in Build's rows above (the read of Dec 23 2026).** **A lag spike on closing the inventory (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: open (beta 18): only the frame logger exists, no cause found yet.) Was: open. Closing the windows (Y tap,
   "hide pair") gave one large hitch. A frame logger (over 60 ms, with focus and window visibility) is running in the
   playtest to time it.
218. **Controller: A doesn't open a door or a window though the prompt says A (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: open (beta 18): only the logging exists, no fix yet.) Was:
   open. Standing at a door (and a window), the button prompt at the bottom reads A (open), but A does nothing. The
   logger: every A is "focus nil | cursor nil | paused false", then the no-focus path, so the press reaches the game's
   button prompt route (buts:onAPress) with no ZeD window holding the pad; still nothing opens. Suspect ZeD's wrap of
   the prompt's A (the hint strip counts uses then calls the game's onAPress) or a stale prompt target.

219. **Access mode: Place item from a container in one go (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: open, parked: a question to the director (later, unless easy).) Was: open, a later
   request. 184 is confirmed: A places on a controller, the vanilla way: an item in a container is first moved to the
   inventory, the action stops, and Place has to be chosen again. That is right for the normal mode. In Access mode
   the director wants the move and the place done in one go. "We'll work on that at another time, unless it's easy."
   PARKED (Build, Nov 14 2026). Lead: vanilla's ISPlace3DItemCursor:create already queues the transfer and the drop
   together (transferIfNeeded, then ISDropWorldItemAction), so something drops the second action once the first
   finishes; possibly ZeD (Put things back, the queue handling). Needs a game run with the timed-action queue logged.

220. **Controller: the action-strip context menu gets stuck open when you walk away (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. Opening the right-click / X menu (the icon strip) and then moving around in the world without
   choosing leaves the menu up; it is too easy to end up with it stuck open. Staying open while you step away isn't the
   problem in itself; being left with a menu you can't easily get rid of is. Likely fix: close it when the player walks
   out of reach of its target (as vanilla's context menu does) or when the left stick moves the character while it is
   up, and make sure B always closes it.

221. **Controller: the desk's Pasties note leaves the pad on a hidden keyboard (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was:
   open. At the main menu desk: a Pasties note picked up, moved and put down fine; X to type opened the on-screen
   keyboard; typed WOW, RT for Enter, then B closed the keyboard. After that the director was stuck in a blank note.
   The probe: pad focus was ISOnScreenKeyboard (hidden), inMainMenu true, only MainScreen up. So B hid the keyboard
   but the pad never went back to the note (or the desk), the same family as 215 on the desk path; and the note came
   back blank, so the typed text may not have reached it. QA handed the pad back to MainScreen through the bridge to
   free the director.

222. **Cooking progress on the inventory row (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open, a request. With food
   cooking in an oven, the inventory list gives no sign it is cooking or how far along it is; only the item card shows
   it. Wanted: a progress bar on the row, like the bar shown while an item is being moved. (The director ate a raw
   pork chop because nothing showed it wasn't cooked.)

223. **Controller: a one-button transfer between the two windows' open containers (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open, a request. Wanted: a quick action that moves the selected item(s) from the active container in
   one window to the active container in the other, with a single button. (The windows already have a transfer control,
   charCtl:xfer, reached by navigating; this asks for a direct button or chord, under the two-ways rule.)

224. **An oven shows food as "Cooking" but it doesn't cook (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. In the
   restaurant kitchen, one oven was on and the fish sticks in it read "Cooking" in their condition, but they never
   cooked. Moved to the other oven, turned it on: that one cooked, with 222's bar showing. Check whether the first oven
   truly had heat (power, gas, the right "on" state) and whether ZeD reads "on" from the wrong field (the plate or the
   row saying Cooking while the game's oven isn't heating).
225. **Controller: a quick A on a food row eats it, raw or not (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open, a design
   question. Looking for a menu, the director pressed A twice; the first A ran the row's primary action, Eat, and the
   character ate raw crayfish while already sick. A tap of A as Eat is risky for raw, rotten or poisonous food. Options
   for the director: Eat stays the primary but asks or is skipped when the food is raw / unsafe; or A opens the card
   and Eat moves to a hold. 223's quick move would also have helped here.

226. **Desk notes: B saves and closes, not cancel (the director, Nov 14 2026).** (Nov 16 2026, QA: obsolete: replaced by 235.) Was: open, a design change. On the on-screen
   keyboard for a Pasties note, B should save the note and exit, not cancel. If a cancel or reset is kept at all it
   goes on another button; the director doubts it is needed ("It's a post-it note ... people can just delete. It's not
   going to be that many lines."). Follows 221.

227b. **Controller: no item tooltip on the selected row (the director, Nov 14 2026).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open, a request. With the mouse,
   hovering a row shows the item's tooltip for a quick glance; on the pad, the selected row shows nothing, so seeing any
   detail means opening the item card. Wanted: the same tooltip shown for the pad's selected row (after a short pause
   on it, as hover does), so a glance works on the controller too. (Numbered 227b: Build's 227 is the card header.)

228. **Controller pattern audit (QA, Nov 14 2026, code read after the playtest).** (Nov 16 2026, QA: partly done: a-d, h, k, o, q, r built in beta 14; j, p, f (seat) in beta 17; e, f (Messages, siren, car radio, reader), g, i, l, m, n, p (controller map, Hide interface) open for beta 18.) Was: open. Places where today's six
   patterns are probably still present. Paths under 42/media/lua/client/ZeD/. Confidence in brackets.
   Wrong focus:
   a. [high] Focus.held() (Input/FocusManager.lua:509-526) knows only the join window and ZeD_Prompt; with no window
      focused, Y (2350-2368) opens the pair over any other overlay (keyboard, X menu / list, oven pop-out, reader, seat
      chooser, car radio, siren, two-way, Messages, chat, controller map, guide, paper map, belt) and leaves it unfocused.
   b. [high] the aim escape (2580-2587) and the cursor auto-hide (2539) release the pad without checking what holds it:
      a prompt, keyboard (which also blocks movement, ZeD_Keyboard.lua ~165, update 542) or oven pop-out is orphaned.
   c. [high] ZeD_ContextMenu (154-170) and ZeD_ContextList (169-177) never return the pad to menu.origin as vanilla
      does: the belt's menus (ZeD_Belt.lua 2561, 2591), the car radio's CD list (ZeD_CarRadio.lua 444-446),
      RtvFace.lua 772, ModSupport/WoundsOverhaul.lua 188 lose the pad after the menu.
   d. [med-high] the List-style context menu (ZeD_ContextList:update 526) has none of 220's fixes.
   e. [med] prompts with no pad or no way back: VIF_DualRender_B42.lua 217-224 askName; Rename (Overrides/ItemMenu.lua 178)
      and ZeD_DpadWheels.lua 636 set no prevFocus.
   f. [med-low] Messages, seat chooser, siren, car radio and reader close to nil, not back to what opened them.
   g. [low] ZeD_Keyboard.lua 233 falls back to the bare text box.
   Unreachable or unmarked:
   h. [med-high] the Character window's Radio tab stops are built once (ZeD_CharacterWindow.lua 4185): 207a on that
      window (pick up a radio with the windows open: Down stops at Skills).
   i. [med] only Character and World got 214's window box stop; every other ZeD window's box (Messages, chat, reader,
      guide, controller map, seat chooser, console, form card, oven pop-out, keyboard, prompt, map) is mouse-only.
   j. [med] chat's name color is reachable only from that box (ZeD_Chat.lua 544).
   Directions:
   k. [med] radio knobs turn on Up/Down (RadioTab.lua 1036-1042, 1142-1148), blocking vertical moves; D faces use
      Left/Right (1074-1080), so knobs differ between faces. Car radio the same split by look (ZeD_CarRadio.lua 609-612).
      **The director, Nov 15 2026, playtest on beta 14 (a TV):** A grabs a knob, but the D-pad doesn't turn it. And Up
      can't reach the top of the TV: it goes to the tab strip instead. Logged only, no work yet.
      Also (same day): it's very hard to tell what has the focus. The knobs don't get the pointing finger, and the
      highlight ring is almost unreadable.
   l. [med-low] lock dials trap Up/Down (ObjectCardLock.lua 504-510).
   m. [low] the hair-type strip lets Left/Right fall out at its ends (ZeD_HairBeard.lua 1844-1850).
   n. [low] Messages: Up from the first card button goes nowhere; footer Up jumps to the last button (767-777).
      Seat chooser assumes two seats a row (ZeD_SeatChooser.lua 629-634).
   Game code:
   o. [med-low] every furniture cursor counts as the Furniture tab's (FocusManager.lua 1905-1909, FurnitureTab.lua 62):
      a vanilla Pick up / Place / Rotate / Scrap from a menu with a window holding the pad never gets A (like 184).
   One way in only (the two-ways rule):
   p. Copy bug report and the controller map are wheel-only (ZeD_DpadWheels.lua 667-668, 1212-1214); Hide interface is
      wheel-only on a pad; the window placement choices (ZeD_WindowMenu.lua 240-255) only in the window box.
   Risky taps:
   q. [high] A, A on a bottle drinks it: the card's primary for a fluid container is Drink and still a tap (ItemCard /
      ItemCardOrganism.lua 444-447; padIsFood leaves fluids out). Bleach, gasoline or tainted water at two taps.
   r. [low-med] Use on drainables is a tap (ItemCard.lua 966-971).
   Checked fine: no other server-side class is hooked early; Trash's Remove all already asks.
      Fix (Nov 15 2026): a focused knob takes the pointing hand like any key (it had only a faint tint); a TV's screen
      is a stop, so Up from the knobs reaches the top of the set before the tabs, scrolling it into view; a landing
      announced again on the knob already held no longer lets go of it; and the log says each grab, let go and "not
      held" with what was held, so the next playtest shows why the D-pad moved instead of turning. The scripted pass
      already turned it, so the real-pad cause is not proven yet.

229. **Controller: the Photo Studio has no button hints (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, not yet checked in game (QA, beta 18 pass).) Was: open. The ID card's
   Photo Studio works on the pad (A takes the picture, Y changes the backdrop, zoom and rotate the character work), but
   nothing on screen says which button does what; the director couldn't tell what X does. It needs the hint strip (or
   its own prompt line) listing every button it answers: A Take photo, Y Backdrop, X (whatever it is), the zoom and
   rotate controls, B Back.

230. **Tooltips: the pad gets none outside item rows, and the Equip tab has none at all (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open. 227b gives the pad's resting row an item tooltip, but nothing else: a trait (ID card), and
   "pretty much everything" else that shows a tooltip on mouse hover shows nothing when the pad rests on it. Separately,
   the Equip tab's equipped panel shows no hover tooltips at all, with the mouse or the pad. Wanted: every stop that has
   a mouse tooltip shows the same one when the pad rests on it (one shared rule, not per surface), and the Equip panel's
   tooltips work.
   **QA, Nov 14 2026, on c8945162e (zedqa_padfix_h.lua, 4K, pictures zqa_pfh_*_tip.png):** the Equip tab's worn rows
   pass: the pad on Tank Top (equipslot:INR) shows its balloon (name, Condition 100%, Weight 1.0 kg / 0.3 worn) beside
   the row. The trait still fails: on Brave, the last row above the window's foot, the balloon sits beside the row and
   its description ("Less prone to becoming panicked.") is under the window's footer ("87 items"); it doesn't flip
   above. The ID card's balloon may not come from the overlay path c8945162e changed.
   **QA re-check, on 7a4e4d298: passes.** On Brave the balloon now sits higher, its bottom inside the window above the
   footer, and the description line shows whole.

231. **Controller: the Rename box from the item menu doesn't take the pad and gets stuck (the director, Nov 14 2026,
   playtest).** (Nov 16 2026, QA: built in beta 14, the director confirmed Rename works.) Was: open. Rename from an item's context menu opens the name box, but the pad isn't on it; the box stays on
   screen, and aiming doesn't clear it. The director escaped through the pause menu. 228e had named this one (Rename,
   Overrides/ItemMenu.lua 178, sets the pad with no prevFocus) and it was judged not a bug; live, the box never gets the
   pad at all. Needs: the box takes the pad when it opens (and the on-screen keyboard if typing), B closes it, the pad
   goes back to the window after.

232. **Controller: no way to cancel a running action with the windows open (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was:
   open. Eating and drinking work, but while the action runs there is no pad way to stop it. The logger: the director
   pressed B about 15 times, every one "focus Character", so B went to the window (backing out levels) and never
   reached the game's Cancel Action. In vanilla, B with no panel open cancels the action (the pad map lists B as
   "Sprint, Cancel Action, Close Panel ..."). Options: B at the window's top level (nothing left to back out of)
   cancels the running action; or the progress band gets a Cancel stop / hint; under the button grammar, B = back out,
   so cancelling the action fits as the last "back".

233. **Controller: opening a station from the world prompt doesn't give the World window the pad (the director, Nov
   14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open. Facing a coffee maker, the prompt reads "A Coffee Machine"; A opens the World window on
   its crafting tab, but the pad stays outside the window. The logger: "prompt A | aPrompt Coffee Machine", then no
   claim at all (focus stays nil) until the director pressed Y, which claimed the Character window instead. Every
   route that opens a ZeD window or tab from the world (station prompts, the X menu's open options, 208's oven) should
   claim the pad for that window, on its opened tab's first stop.
   **QA, Nov 14 2026, on 6088f4757 (zedqa_padfix_i.lua, 4K): passes.** With nothing holding the pad, the station open the
   prompt uses (ISEntityUI.OpenHandcraftWindow) put the World window on Craft with the pad, on the tab's first stop
   (craft:stDrop). A real station prompt goes on the director's next playtest list.

234. **Controller: Rename opens two name boxes; the second is left stuck (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: done.
   Renaming the key ring: the X menu's Rename; then the director had to D-pad down into the item card's header before
   the rename box appeared; A on its field, typed on the keyboard, B (the keyboard closed and the box showed "keys"),
   then closed the box. The name changed. But a second, identical "change item name" box was left behind with the old
   name, and the pad can't reach or close it. The probe found one ZeD_Prompt up (plus an ISPanel) with the pad on the
   Character window; QA handed the pad to the prompt through the bridge. Looks like Rename runs twice (the menu's
   option and the card's own path, or 231's re-take loop) and opens two boxes, and only one is answered.
   Confirmed by the director: two instances open. Choosing Rename again from the X menu got into the stuck one.
   **QA, Nov 14 2026, on 6088f4757 (zedqa_padfix_i.lua, 4K): passes.** Rename run twice for one bag leaves one box
   (visible, x 1622 y 932, not dead) holding the pad; closing it leaves none. The "D-pad into the header first" part
   didn't show in script: the box was up right away. Next playtest to confirm.
   **Confirmed by the director, Nov 15 2026, playtest on beta 14: Rename works.**

235. **Keyboards: B saves and closes, no question (the director, Nov 14 2026, playtest).** (Nov 16 2026, QA: built in beta 14, QA checked in game.) Was: open, a design change to
   226. The "Close the keyboard? Your changes will be saved." question was too many steps: with Cancel focused the hint
   strip still offered B Cancel, so there were three ways to cancel and one to confirm. The director's answer: B saves
   and closes the keyboard, no question. (The Rename box keeps its own OK / Cancel; that's fine.)
   Refined the same evening (the director): B on the keyboard reads "Back": it only leaves the keyboard, keeping the
   typed text in the field. What owns the field decides saving: a box with OK / Cancel (Rename) asks there; a desk note
   just keeps the text (no dialog).
   **QA, Nov 14 2026, on 6088f4757 (zedqa_padfix_i.lua, 4K): passes.** On the Equip list's Find keyboard, typed "qa"; the
   help line reads "B Back"; B closed the keyboard with no question, the field kept "qa", the pad went back to the
   Character window.

## Beta 15: the director's beta 14 playtest (Nov 15 2026, relayed by QA)

Notes 11 and 15 of the playtest went on 184 and 228k. The rest:

236. **Controller: the Messages window's list can't be reached.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open.
   Fix (Nov 15 2026, 2040cfbd4): the cards panel is a stop; A takes it, Up / Down scroll, A presses a card's button in
   view, B lets go, B again closes. 241 in the same commit: ZeD setup from the wheel takes the pad. Everything else in the window navigates. The
   director's design: the D-pad moves around the window; A on a panel makes it active and the D-pad scrolls it; B
   leaves the panel; B again leaves the window.
237. **Aiming hides every window, the Messages window included.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open. (Notes 2 and 3.)
   Fix (Nov 15 2026): the aim escape fires whether or not a ZeD window holds the pad, on the right stick or the game's
   own aiming (the trigger), and closes the Messages window too (Input/FocusManager.lua _aimHide). Still waits while the
   keyboard, a menu or a prompt holds the pad.
238. **Character creation, controller: the clothing color tiles can't be reached.** (Nov 16 2026, QA: built in beta 15; needs the director's hands with a controller.) Was: open.
   Fix (Nov 15 2026, 9b7cede28, with 239): Left / Right move across item, tint and fabric, A opens it; the palette
   works on the D-pad; swatches are a grid (Up / Down by line), A takes the color. Design changes for the director:
   no live recolor while moving, and Left / Right no longer cycle the clothing item.
239. **Character creation, the hair color list: Up and Down don't move between rows.** (Nov 16 2026, QA: built in beta 15; needs the director's hands with a controller.) Was: open. Only Left and Right
   move through it.
240. **Hide the mouse pointer while the controller is in use.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open. (The director: "can the cursor hide?")
   Fix (Nov 15 2026): the pointer hides when the input turns to the pad or a pad press reaches a ZeD window, and comes
   back when the mouse moves or clicks; shown, it follows the game's Display cursor option (FocusManager _watchPointer).
241. **ZeD setup opened from the controller wheel doesn't take the pad.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open. The foot shows no button hints and
   only the mouse can close it.
242. **A paused notice.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open. With the game paused and a window over the middle of the screen (Options, the
   Survival Guide), show a clear notice that the game is paused; it needn't be big. The watch and time buttons are
   not enough.
   Fix (Nov 15 2026): ZeD_PausedNotice.lua, a small balloon at the top middle of the screen with the game's own
   "Game Paused" words, over every window, while the game is paused (not the pause menu itself) and something covers
   the screen's middle. Takes no clicks.
243. **Question: the "click to start" screen after loading.** (Nov 16 2026, QA: answered: the game's loading screen can't be changed; close.) Was: open. The loader can't change; can ZeD do anything
   with that screen? An answer, not necessarily a change.
   Answer (Nov 15 2026): no. The screen is the game's loading state, drawn by the game itself (Java) before any mod's
   interface runs; mods get no hook into it while it waits (no Lua reaches it, no event fires until the click). The
   pad's version reads "Press A to start". ZeD can't change, restyle or skip it.
244. **A stack of 3 rags: the tooltip and the inventory row write the name and count differently.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open.
   Fix (Nov 15 2026, 493d84e71): both loot cards say "Rag x3" as the row does (the pad's card had a sign Kahlua
   garbles, the mouse's card no count).
245. **Expanded stacks: the first item has no row of its own.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open. The stack's header row stands for item 1 and
   the open list starts at item 2, so the first flyer could only be read by moving the others out. The director's
   decision: keep stacking by type, and the first item gets its own row in the open list.
   Fix (Nov 15 2026, 493d84e71): an open stack lists every item as its own row under a header; the header closes the
   stack (click or A), X moves the whole stack, hold A marks it, right-click gives the stack's menu.
246. **World window, pad: walking away until only the ground is left moves focus up to the Filter button.** (Nov 16 2026, QA: built in beta 15, QA checked in game.) Was: open. It
   should land on the ground container.
   Fix (Nov 15 2026): when the row the focus was on goes with its container and the list has no rows left, the focus
   goes to the container buttons, onto the one showing (the ground), not the list's view button or Filter
   (ZeD_WorldWindow._groundIfNoRows).
247. **The action bubble goes stale.** (Nov 16 2026, QA: built in beta 15, not yet checked in game (QA, beta 18 pass).) Was: open. After smoking, walking about 20 tiles and hopping a short fence with B,
   the bubble said "Done smoking a cigarette", and again later climbing through a window. The director: hopping a
   short fence probably needs no bubble at all.
   Fix (Nov 15 2026, 622a831c5): "Done" flashes only for the action it was drawn from; fence hops and window climbs
   get no bubble. 184's window opening while placing is fixed in the same commit.

248. **Every face keeps a stop at its top: the pop-out button, top right.** (Nov 16 2026, QA: built in beta 16-17 (with 257), QA checked in game; needs the director's hands with a controller.) Was: open. The director (Nov 15 2026): while using a
   controller, put the pop-out button in the top right corner of every face (TV, radio, two-way, appliances, the craft
   tab's oven, object cards), so Up always has something to select at the top and the pad never gets stuck partway down
   a face with its top scrolled away (the shape of 228k's "Up skips the top of the TV").
   QA's read of a531eee3d: the radio tab already draws the header's pop-out button (RadioTab.lua:860) and adds it as a
   stop (RadioTab.lua:1082), and beta 15 added the TV's screen as a look-only stop. To check: the same button is the
   topmost stop on every face that can pop out, and the pad reaches it with Up from the face's lowest control.

## Beta 17: controller and mouse reach audit (Nov 16 2026, QA)

The director asked (Nov 15 2026) for an audit of the code: everything a controller or keyboard and mouse can't reach,
where focus goes after something opens or acts, every panel that can't be scrolled up and down by pad (graphic
panels too), and things built but never wired. Six read-only passes over beta 17's code (8db5bf8e8); QA checked the
items marked "confirmed" in the code. "Check in game" means the code reads that way but the game may cover it.

249. **Trash can's "Remove all": the controller lands on Remove, so a second A deletes everything.** built in beta 17 (Build, Nov 16), check in game.
   Confirmed. ContainerControls.lua:1131 sets the question; the band has only Cancel and Remove (:1054-1055);
   CT.syncFocus (:1188) keeps the old index, clamped to 2 = Remove. Live in beta 16. Focus should land on Cancel.
   Sent to Build ahead of the list.
250. **Belt: its controller code is never called.** built in beta 17 (Build, Nov 16), check in game. Confirmed: B.focus (ZeD_Belt.lua:2466) has no caller since
   D-pad Left opens the Character wheel. The belt's wrist watch (light, set, the full watch face) and other mods'
   belt boxes (B.addBox, e.g. the mask filter) can't be used by pad. GAMEPAD_SPEC.md:31 still describes it.
251. **The popped-up watch has no controller handlers.** built in beta 17 (Build, Nov 16), check in game. Confirmed: ZeD_Watch.lua has mouse handlers only; the
   pad can open it and toggle the alarm from the wheel but can't set the alarm time, crown or speed keys.
252. **Text boxes the controller can't type in.** built in beta 17 (Build, Nov 16), check in game. Confirmed for the first three; the rest read the same way.
   Skills, Equip and the inventory Filter already do it right (a stop whose A opens the on-screen keyboard).
   - Journal: the write box and every Journal search (ZeD_CharacterWindow.lua:4610-4652, JournalTab.lua:1488,
     ZeD_JournalLists.lua:729; the comment at :3006 says text entry stays mouse-only).
   - Craft and Build recipe search, which also filters the alternatives (ZeD_WorldWindow.lua:4075/4094).
   - Main menu: Add server and Add account forms (ZeD_MainMenuJoin.lua:545-889), Public servers' Find, Load Game's
     Find (ZeD_MainMenuSaves.lua:538), the server settings editor's typed fields (ZeD_MainMenuServer.lua:739-1023),
     Host's account name, and the Find box on Options / Sandbox / server settings (ZeD_MainMenuOptions.lua:924).
253. **Animal zones: rename and remove are mouse only.** built in beta 17 (Build, Nov 16), check in game. Confirmed: the rename and remove buttons and their
   Save / Cancel / Reset and Yes / No (AnimalsTab.lua:3446-3805) are not stops, and not in a context menu.
254. **Journal "Into notebook" picker is mouse only.** built in beta 17 (Build, Nov 16), check in game. JournalTab.lua:1087; the jr:into zone is not a stop.
255. **Sorting: the controller can't reverse a sort.** built in beta 17 (Build, Nov 16), check in game. Confirmed: L3 always sets sortAsc = true
   (InventoryRenderer.lua:431-434); the mouse reverses on a second header click. No Z-A, heaviest or worst first by pad.
256. **Category headings can't be folded or unfolded by pad.** built in beta 17 (Build, Nov 16), check in game. ZeD_WorldWindow.lua:5755 (cat: zone) has no stop;
   a category folded with the mouse hides its rows from the pad.
257. **Faces still get stuck partway down (248 only partly fixes it).** built in beta 17 (Build, Nov 16), check in game. The pop-out button is a stop on every
   face, but only the Craft tab's oven / microwave scroll back to the top when Up reaches it (Stations.lua:920).
   - Radio tab radios, CD player and two-way sets: Up from the top control lands on the header and the face stays
     scrolled down (RadioTab.lua:741-757: follow runs only for face controls; the TV is saved by its screen stop).
   - The TV: Up scrolls only to the screen's top edge, so the case above it (antenna) stays clipped (:746-754).
   - Generator, grill and laundry cards: the button is in the fixed card header, follow runs only for body zones,
     and landing on the first control leaves the art above it clipped (ObjectCards.lua:1426-1440, 1612-1626).
   - Craft tab oven: the first Up from a control not under the button lands on the station dropdown, then the button.
   Check in game in a short window with Large text.
258. **Content above the first stop or below the last can't be scrolled into view.** built in beta 17 (Build, Nov 16), check in game. There is no shared pad
   scroll: scrolling only follows focus, and the right stick and triggers are the aiming escape. Where it shows:
   - Item card of anything but clothing: Down goes to the footer verbs, so a long card (facts, ingredients,
     "Used to make") can't be read to the bottom (ItemCard.lua:1802-1827). Check in game.
   - Server tab: the Players list and PvP line are below the last stop (ServerTab.lua:340-345, 535).
   - Mechanics part card: the lines above the first verb (MechanicsTab.lua:2190-2199).
   - Furniture tab: rows outside the view are never stops, so long lists can't be reached (FurnitureTab.lua:340-940).
   - Main menu detail panes that scroll by wheel only: the mod description and profile list (ZeD_MainMenuMods.lua:
     1953, 2351), World, Spawn, Mail letter, Description editor preview, the Workshop upload form.
   - Mail letters and ticket messages longer than the view: one stop per message, so the end never shows
     (ZeD_TicketCards.lua:2383-2410). The Statistics card's middle rows (ZeD_AdminTools.lua:151-226).
   - Traits: the Starting skills block below the chosen traits (ZeD_MainMenuTraits.lua).
259. **Load order info pane cuts off, for both inputs.** built in beta 17 (Build, Nov 16), check in game. Confirmed: ZeD_MainMenuModsOrder.lua:1154 stops drawing
   at the bottom and :1190 / :1211 only make buttons that fit, so "Delete separator" and "Start separators from
   folders" can't be reached at all on a separator with many mods.
260. **"Your mods" folder list on the Workshop page has no scroll.** built in beta 17 (Build, Nov 16), check in game. ZeD_MainMenuWorkshop.lua:475: folders past
   the bottom can't be reached by either input.
261. **"Keep these display settings?": B skips the question.** built in beta 17 (Build, Nov 16), check in game. Confirmed: joyB (ZeD_MainMenuOptions.lua:1970)
   passes the monitor question to back(); Escape answers No (:2020). The 20-second revert may be skipped.
262. **View button "layout in a window" does nothing.** built in beta 17 (Build, Nov 16), taken off the Controller map (nothing defines layout mode); check the Select row wording. Confirmed: layout_mode (ActionMap.lua:101) has no
   dispatcher (FocusManager.lua:2440); the Controller map still tells players it works.
263. **Start doesn't pause while a pop-out or reader holds the pad.** built in beta 17 (Build, Nov 16), check in game. Only ZeD_Window forwards Start
   (Organisms.lua:1797). Face pop-outs, car dash, siren, car radio, guide book, reader, seat picker and chat swallow it.
264. **Focus after an action lands in the wrong place.** built in beta 17 (Build, Nov 16), check in game. Check in game.
   - Journal delete question: after Cancel or Delete the focus goes to a page tab at the top (JournalTab.lua:1286-1306).
   - Equip card: after Unequip or Drop focus goes to the Equipped header and the tab scrolls to the top
     (ZeD_CharacterWindow.lua ~2338-2350); it should land on the next filled slot.
   - Log card: after Next / Prev page the view stays at the foot (ZeD_LogCards.lua:370-380).
   - A card opened in the other window leaves the pad behind: Admin tab's Open safehouse / faction and Server
     options (AdminTab.lua:68-102), a ticket's Player card (ZeD_TicketCards.lua:1788), the world "View safehouse"
     (ZeD_ClaimCards.lua:1568), the belt's PvP marker (ZeD_Belt.lua:1756).
   - Seat picker and seat pop-out close always drop the pad (ZeD_SeatPopout.lua:243, ZeD_SeatChooser.lua:140).
265. **Car dash volume can't be turned down by pad.** built in beta 17 (Build, Nov 16), check in game. ZeD_Dashboard.lua:545-816: A or X step one way only and
   wrap; no "A grabs, D-pad turns" as on the faces. Tune, temp and fan have X for minus.
266. **Chat window: its menu (name color, theme, accent) can't be reached by pad.** built in beta 17 (Build, Nov 16), check in game. ZeD_Chat.lua:544, 945-975.
   Players 2-4 can't open chat by pad (ZeD_Chat.lua:1131 uses players[1]).
267. **Mouse / keyboard only gaps the other way.** built in beta 17 (Build, Nov 16), check in game.
   - "Bug report" (copy caught errors) is only on the Select wheel (ZeD_DpadWheels.lua:671).
   - The community rules / join screen has no key handling (ZeD_CommunityCards.lua ~790-870).
268. **Smaller pad gaps.** partly built in beta 17: the restock pin shows a "A B X Y Stop" strip; the rest still open, low priority (each needs new stops or a mode; X on an empty column not located). Identity photo turn and zoom; Equip column dividers; Spawn map pan and
   zoom; multi-select mods into a folder; Studio backdrop tray and framing; dimmed option rows can't be focused to read
   why (also an add-on group's needsWhy); mod keybind rows can't capture a key by pad; moodle descriptions on demand;
   the restock pin shows no hint that any pad button cancels it; X on an empty container column does nothing.
269. **Built and never called (no player effect).** **done (Dec 1 2026, the director's OK): merged f1bef9696, QA passed it (12-01c), shipped in 1.0.1 Unstable 2; nothing a player sees changes.** cleanup. ZeD_ZoneList.lua (whole file), ZeD_Admin.lua:463
   M.openInventory, TC.mineHelp, L.createWith, R.outfitWorn, CC.renderSortMenu / closeSortMenu / closeShowMenu,
   FishingLog L._resetCarry / _resetScan, MapsTab setPaper / gpCursorStep / isPopoutOpen, the unused organisms
   (ZeD_ScrollList, ZeD_ScrollPanel, ZeD_ItemGrid, ZeD_TabPanel, ZeD_Modal) and other unused draw helpers;
   ActionMap's kbm column (Action.fromKey has no caller), strip_* and inspect; hud._gp read by two ModSupport files.
   Checked fine: context menus and lists return the pad to their opener; the Reader, Guide window, Messages and Prompt
   scroll top to bottom; Craft / Build lists, Fishing, Maps, Foraging, Animals (but 253), Mechanics lists, the main
   menu desk and its confirms (they land on the safe answer), the admin card framework, the add-on hooks' place mode.
   Done: removed ZeD_ZoneList.lua with Molecules' zone row and dock (M15, M16), the organisms ScrollList, TabPanel, ItemGrid, Modal and ScrollPanel (and the Modal's two keys in all 28 languages), M.openInventory, TC.mineHelp, CC.renderSortMenu, MapsTab setPaper and gpCursorStep, ActionMap's keyboard column with fromKey and inspect. Kept, as they have callers: CC.closeSortMenu / closeShowMenu (ZeD.Popups' close hooks), FishingLog _resetCarry / _resetScan (the fishing sims), MapsTab isPopoutOpen (the release test), the strip_* actions (the D-pad's action lists), hud._gp (the belt and the error box read it), Atoms.drawGroove (a gallery script hooks it); L.createWith and R.outfitWorn left with the Loadouts add-on on Nov 23.

## Multi-Slot 0.2 shaped items: QA overnight (Nov 17 2026)

270. **Multi-Slot 0.2: one-square labels covered the picture and spilled into the next square (QA, Nov 17 2026, 4K).** (Nov 17 2026, QA: fixed in 3015e9151, QA checked in game at 4K and Deck.) On a one-square stack the count chip "(10)" / "(30)" was wider than its square and covered the items beside it; on a one-square battery the weight chip and condition bar hid the picture. Now: no weight chip on one-square items (the card has it), the count small at the top right, a slim condition strip at the foot. Still for the director's eye: on the ammo the small "(30)" still covers most of its one-square picture.
271. **Multi-Slot 0.2: calls for the director to look at (QA, Nov 17 2026).** (Nov 17 2026, QA: question to the director, with pictures.) a) A one-wide item's weight sits on its last square beside the condition bar, not the top (Build's call: the top square holds the picture). b) The Dark theme's tiles are deep (lightness 0.17): the shapes, inner lines and outline read faintly at 4K (docs/shots/zms2_theme_dark.png). c) The full-screen capture shows the pack at 88 / 210 squares, so the lower half of its grid is empty.
272. **Multi-Slot 0.2 overnight pass: what was checked (QA, Nov 17 2026).** (Nov 17 2026, QA: checked in game.) Build's zedqa_multislot.lua 21/21 at 4K and Deck; QA's zedqa_zms2.lua 105 checks at 4K and Deck (shapes, the pack's grid, outlines and turns read from ZeD's drag state, place mode, Arrange, Overflow, Sizes shown, Space counts, narrowing, labels, the three themes, old 0.1 spots forgotten once with nothing leaving the bag); the fallback with the Workshop's beta 18 (hook version 1) draws blocks with no errors. Not run: a real mouse drop and a real controller (scripted through the handlers), and "something in the axe's hole" (no free hole square in the staged layout; a test setup matter). Reports: ZeDUI/qa/regression/2026-11-17_zms2_*.md; pictures in ZeD-MultiSlot docs/shots/zms2_*.

## After 1.0: the director's notes (Nov 30 2026)

273. **An opened group in list view shows each item's condition, not its category (after 1.0).** **fixed (d39f83761, merged ef70919cf), QA to confirm.** open, the director's request (Nov 30 2026, relayed by QA). In the inventory's list view, a group opened (the stack's arrow) lists its items one per row, and each row repeats the category the group's own row already shows. The director: "when you open a group of items in list mode. It doesn't show their category. It instead shows their condition, just like the vanilla game does." Wanted: the item rows inside an opened group put the item's condition where the category is (vanilla's opened stack shows each item's own bar there, as in the before and after picture, ZeDUI/workshop/description_img/0_before_after.jpg); the group's own row keeps its category. Not for 1.0. Check: open a group of damaged tools and of fresh and stale food in the list view, in the Character and World windows, at 4K and Deck size; each item row shows its own condition, the group row its category.

274. **Each mod's errors get their own color, on the error card and in Messages (after 1.0).** **fixed (1e84376be, merged ef70919cf), QA to confirm.** open, the director's request (Nov 30 2026). Now the error card that slides up is red when one of ZeD's own errors came in and gray for everything else (ZeD_ErrorBox.lua, E.errorTotals and E.markStep: "ours" or "others"). The director: "Would it be possible to assign a different color for each mod or the vanilla game itself? And add those colors to the message log." It is possible: Messages already files each error under the name of the mod it came from (ZeD.Messages.sources, one line per source), and B.isZeDSource in ZeD_Belt.lua already tells ZeD's from the rest by that name; the game's own errors come in under their own source. Wanted: ZeD keeps red; the vanilla game gets one fixed color; every other mod gets a color of its own, the same one each time (picked from its mod id, so a mod keeps its color across games); the card shows the color of the newest error's mod; when several mods' errors came in at once, the cards stack as a cascade (the director's call, Nov 30 2026): one card a mod, each card behind sits 4 or 5 pixels higher than the card in front of it, so only a 4 or 5 pixel strip of its color shows above the front card; each new mod's card bumps the stack (and the Messages icon above it) up by that strip; the stack has a cap, so it never climbs past a set height on the screen (past the cap, no more strips are added, the newest stays in front); Messages shows the same color as a status dot beside each error line and on its source heading. To work out: a palette with enough colors that still read in all three themes and the four colorblind modes (with a status dot, not color alone, and the mod's name always written); what happens past the palette's size (colors repeat; the name tells them apart). Not for 1.0. Check: load ZeD with two mods that throw errors (and enough mods at once to reach the cascade's cap) (the break-it kit) and force a vanilla error; each source's card and Messages lines show its own color, the same after a restart, at 4K and Deck size, in Dark, Light and High contrast.

275. **On 42.23 a chat color picked in ZeD's chat window is not kept after leaving the game.** **fixed (40d4f7521, merged ef70919cf), QA to confirm.** chosen: way (2) for now, the director (Nov 30 2026: "it opens the option in the settings for now"): the chat's color choice opens Options at the Personal text color row, so the game's own apply saves it; revisit when The Indie Stone answers. (Build, Nov 30 2026, from QA's 42.23 run.) 42.23 refuses Core.saveOptions to mods (ConfigFile.write), and the in-game Exit goes back to the main menu, which reads options.ini again before the desktop quit writes it, so a value ZeD sets on Core is lost (QA: the guide's start-up box, set true, read false after the quit; that box now goes through the game's own SurvivalGuide:onClickShowSurvivalGuide, 2d4d0f93d). The chat color (ZeD_Chat.lua C.setMyColor) has no such handler of the game's: vanilla keeps it only through its Options screen's apply. Set in ZeD's Options window (Personal text color), it is kept, since that goes through the game's own apply. Ways: (1) leave it, and say on 42.23 under the chat's color swatches that Options keeps it; (2) the chat's color choice opens Options at that row; (3) wait for The Indie Stone's answer (ZeDUI/workshop/tis_question_42_23_saves.txt asks about saving options). Check: on 42.23 in a multiplayer game, pick a color in ZeD's chat, exit to the menu and back in; the color is kept (or the note says where to keep it).

276. **ZeD takes its own save pictures (42.23).** **fixed (adbdd68af, merged ef70919cf), QA to confirm.** chosen, the director's decision (Nov 30 2026, relayed by QA): "I don't care about the picture they take. We take our own." 42.23 refuses getTextureFromSaveDir to mods, so the Continue card and the Load list show no picture. ZeD takes one itself at the same moments the game takes its own (the director, Nov 30: "The moment they exit the game, click save, exit to menu, it takes a screenshot, or quit to desktop, it takes a screenshot, attaches it to that save"): save and exit to the menu, and quit to the desktop, keeps it by the save in its own mod storage, and shows it on the Continue card and in the Load list; not the game's thumb.png. What the game allows (javap of 42.23's Core): TakeFullScreenshot(name .. ".png") writes Zomboid/Screenshots/<name>.png at the display's full size, under the name given (QA, from 42.23 runs' files; Build's first read of the code was wrong), so the picture is named after the save and a new save replaces it: one picture per save, about 11 MB at 4K; TakeScreenshot(w,h,..) is the game's own thumbnail. Proved in game (QA, Nov 30 2026, zedqa_4223_thumbprobe): getTexture(absolute path from Core.getMyDocumentFolder()) loads a Screenshots PNG on 42.23 with no refusal; a 4K in-game picture (11 MB) is ready after about 220 ms with one hitch of about 215 ms, so it loads when the Load list opens or per row, never while scrolling; drawTextureScaledAspect draws it. Cost, accepted as the only way: one full-size picture (about 11 MB at 4K) per save in the player's own Screenshots folder; ZeD cannot delete or shrink one when its save is deleted (42.23 refuses image saves to mods, and a mod's writes go to its own mod_storage), so a deleted save's picture stays. Saves made before this, or without ZeD, have no picture until saved through ZeD. Check: Save and Quit on 42.23; the Continue card and that save's Load row show the picture, without ZeD's windows in it; a second save replaces it.

277. **Worn and held items get their own section in the inventory list (after 1.0).** **fixed (906f1ff53, merged ef70919cf), QA to confirm; the list view only (grid and Sort by Category unchanged).** chosen: form (2), the header strip that folds away (the director, Nov 30 2026: "It's a header strip you can fold away"); the director's request (Nov 29 2026; on the list Nov 30, from Build's notes). In the Character window's inventory list, worn and equipped items are mixed in with what is carried, which makes the list hard to read. Wanted: they sit in their own section, apart from what is in the pockets, bags and hands. Two forms the director named: (1) a bold divider line above them, as the game's own inventory does; (2) a header strip with a disclosure, so the section can be folded away. Start from the existing setting "Equipped items" (wornInList, the Windows group of ZeD setup), which already chooses how worn items show. Before building: a mockup of the strip in the browser for the director. Check: list and grid views, Character window, at 4K and Deck size, keyboard and pad (the pad steps over the line or the strip, and A on the strip folds it).

278. **Pay your respects: In Memoriam, a dead character's run as an obituary (after 1.0).** **done (Dec 1 2026; the director approved mockup v1 as is): merged 3b4c25e40 + d7d670cbe, QA passed it on 42.23 at 4K and 1280x800 and in safe mode (bb8a7bd3e), shipped in 1.0.1 Unstable 3.** (mockup: ZeDUI/mockups/in_memoriam_v1.html.) chosen as written (the director confirmed it Nov 30 2026: the button on the left of the death screen's buttons, Life Facts like Nutrition Facts, "all the stats that we're able to provide about that character", and it "tells a little story somehow, like an obituary"); the director's request (Nov 5 2026, asked again Nov 29 for the first release after 1.0; on the list Nov 30, from Build's notes). "If people aren't too upset with the fact that they just died, they can at least click on a button and read through all that they accomplished." A full report of the character's run written like an obituary, with a Life Facts panel (styled like the item card's Nutrition Facts label) holding every stat the text doesn't mention; everything can be copied, so a player can keep a long run's record. What it holds (his list): every skill level, what they unlocked (recipes, traits), how many zombies they killed and with what, how many things they made, "all the cool little stats that someone would want to know". Two ways in: (1) an app on the main menu desk with a gravestone icon, opening the reports of all previous characters, not only the last; (2) a "Pay your respects" button on the death screen, to the left of Restart, Main menu and Quit. To work out first: which stats the game keeps after death (and on 42.23, where ZeD can store each report: its own mod storage), and a mockup of the report and the Life Facts panel for the director. Check: die in a test game with kills, crafts and skills; the button opens the report with true numbers; the desk app lists it; copy gives the whole text; keyboard and pad. **Built (Dec 1 2026):** at death (PostDeath's OnPlayerDeath hook) ZeD_InMemoriam.lua reads the run once and keeps it in ZeD_InMemoriam.txt outside the save (42.22: Zomboid/Lua; 42.23: ZeD's own mod storage), newest first, 100 at most (the oldest goes); only a client's own player, never a server. The report holds what the game and ZeD really count: name, sex, profession, traits, first and last day (the first worked back from the hours survived), days survived, the nearest town on the game's own map (else coordinates), zombies killed in all and by kind (KillTracker), every skill above 0, recipes known, skill books and other reading, weight, the favorite weapon (the game's own Fav count), fish landed (ZeD's fishing log), survivors killed, a fall, infection; anything the game does not give is left out. Things made are not in it: the game's craft history is capped and would undercount, and ZeD counts none. The obituary is written from those facts in short past-tense sentences (two wordings for the job, the days, the kills and the best skill, picked by the name, so one character always reads the same), he or she from the character; no "survived by" line (nothing true to base it on). The Life Facts label is the item card's Nutrition Facts label (Molecules' facts rows) in a 2u frame with the heavy rules, in the theme's colors. The death screen: "Pay your respects" at the left of ZeD's alert row, a plain button (Restart stays the default); it opens the In Memoriam window over the alert (ZeD_InMemoriamView.lua: obituary left, Life Facts right or under on narrow screens, "N of M remembered", Copy and Close; Copy shows the small green check). On the pad Left and Right walk the alert's row and A presses the one walked to; before any walk A, X and B are vanilla's as before. Safe mode's vanilla screen is untouched. The desk: an In Memoriam gravestone icon after Mail (and in the ZeD menu); its window lists everyone, Find by name or profession, Delete asks in the band, Open shows the report in the same window. 82 new keys in all 28 languages; sim in_memoriam_sim.lua.

279. **The Equipment tab's doll: the figure's frame wider, so the moving figure is not cut off at its sides (after 1.0).** **DONE: built (9d0eb2d64) and passed QA at 4K and 1280x800 (34c3b1ca4); shipped in 1.0.1 Unstable 2. Label corrected Dec 8 2026 (it still read open).** Was: **open: chosen as the director asked; Build to say how, then build.** The director's request (Dec 1 2026, relayed by QA): "In the equipment with the doll activated, can the doll's frame, the avatar's frame, be wider without affecting the icons that draw? The left and right side of the avatar clip in certain animated positions." Where: EquipDoll.lua, the figure's rectangle PHOTO = { x = 97, y = 6, w = 140, h = 528 } in doll units (the 3D model, the Identity tab's ISUI3DModel, drawn by CharacterWindow into win._equipDollPhoto). The big slot columns sit at COL_L 5 (to 57 with BOX 52) and COL_R 266, so beside the figure's 140 there are about 40 units free on the left and 29 on the right; in the wide doll (both bands) the figure sits at SPLIT_PHOTO_X with the spare width shared out by S(v). Cause: the model is clipped to its own panel's rectangle, and some animations (idle shifts, arms out) reach past 140 units. Ways to do it, the director's "without affecting the icons" in mind: (a) widen only the model's panel (centred where it is now) into the free space beside it, the slot boxes left where they are: the boxes and their labels are drawn on the drawer under the model, so the model's panel must stay see-through and let clicks and hovers through to the slots it overlaps, and the line layer stays on top; an arm swinging out may then pass over the edge of a slot box for a moment; (b) the same, but only as wide as the free space (about 180 units instead of 140), so nothing overlaps: less room, no overlap; (c) leave the panel and zoom the model out a little: no clipping, but a smaller figure. QA's suggestion: (b) if 180 is enough for the animations that clip, else (a). QA to check after: the figure at its widest poses in the narrow and the wide doll, every slot still clickable and hoverable, at 4K and 1280x800, Dark, Light and High contrast.

280. **The main menu's menu bar: the big Z alone, without the word "ZeD" after it (after 1.0).** **DONE: built (9d0eb2d64) and passed QA at 4K and 1280x800 (34c3b1ca4); shipped in 1.0.1 Unstable 2. Label corrected Dec 8 2026 (it still read open).** Was: **open: chosen as the director asked.** The director's request (Dec 1 2026, relayed by QA): "On the desktop main menu, where it says Z, and then File. I want to remove the word ZED after the big Z. I think the big Z is enough as a menu icon." Where: ZeD_MainMenu.lua, the menu bar's draw (MM.menus(): { key = "zed", logo = true }); the title's width adds textW(logoFont, "ZeD") after the 12 px mark (line 1703) and the word is drawn after the mark (line 1713). The fix: the logo title is the mark alone (its width the mark plus the item padding); the menu, its rows and the About block stay as they are. Also the same title while back at the desk after a death (MM.respawn). QA to check after: the bar's first title is the Z alone, it opens the ZeD menu by mouse and pad (the pad's mark sits round the Z), File moves left to follow, at 4K and 1280x800; any QA check that looks for the word in the bar is updated with it.

## The next mod to support (Dec 2 2026)

281. **Roadworthy (mod id RealisticDrivingOverhaul, Workshop 3828608843): full support, the next mod after Unstable 1.0.15.** **Built Dec 2 2026 from QA's side by side (rw_look, review LB8wcoeu6yo7zTrhQNnUZi): ModSupport/RealisticDrivingOverhaul.lua, the tips as ZeD's balloon (right-click = Don't show again), the plugs and tank names in ZeD's Mechanics, the tank card's engine fuel, the radiator card's coolant by name; QA rechecked: 23 of 23 (d053e91a4). Then the car drawing (Hermit, Dec 2: "Find a spot for anything missing"; approved with the heater on the dash): a Roadworthy column outside the left one, the dash, the seats, the trunk lid and the taillights (pixel_mech_figs.py, MechFigs.parts and cores; review UuQim6MGyDC1tEZF6F347D; on main 8151067ab; the hatch lids and the picker f918276c4; QA's final run passed at 4K, 141 of 141 with Roadworthy and without it, 16 bodies, e7f33f0e5). Refueling at a pump: the action bar's words for Roadworthy's actions (c2acc902c); QA's diesel run 35 of 35.** **DONE: shipped in stable 1.0.17 (Dec 3 2026), QA's runs on 42.23 and 42.22.2 clean (cae9f4367, b706bc93e); on 42.22 the outside wheel at the filler cap opens empty with and without ZeD (the game's own vehicle lookup), the cap's right-click menu works.** was open: the director's call (Dec 2 2026): "After unstable 1.0.15, add roadworthy to the punch list. That is the next mod we will support."** Work starts once 1.0.15 is out, in the order the last two mods took (KillCount, WorldMap Name Symbols): QA's side by side first (the game alone with Roadworthy and Vehicle Kit Library, then with ZeD, at the drag strip), Build's support from what that shows, then QA's rerun. What ZeD has today: its dashes read the mod through Vehicle Kit Library (ModSupport/VSKDash.lua, Nov 6 2026: the needles, the hot, oil, charge, check-engine, belt and fuel lamps it publishes, the gear letter, the Dash Elite's LCD and the Simple strip's odometer; vskdash_sim.lua; zedqa_roadworthy.lua on roadworthy_mods.txt, run on demand only). The dashes are done (the director, Dec 2 2026: "We already built the dashboards to support roadworthy"; the two old ROADWORTHY HOOK notes in ZeD_Dashboard.lua were stale and now say so): the side by side only confirms they still read it. What's left is everything the mod draws or hooks outside the dash (QA's read, Dec 2: its tips box placed from the game's dashboard, its spark plugs row and radiator percentage in the game's Mechanics, its refuel menus and slices) (its own windows, right-click rows, the vehicle's mechanics or radial menu, sandbox and mod options) that ZeD's windows may hide. Check: the side by side's list, every place the mod shows itself, with ZeD looking and working the same as the game alone, at 4K and 1280x800, keyboard and pad.

282. **The car drawing at 1x (1080p and the Deck): five small rear parts can't be lit by pointing at them (after the upload).** **open, not a blocker (QA's final run, Dec 2 2026, e7f33f0e5; reports ZeDUI/qa/regression/2026-12-02_rw_fig_zed_1920x1080.md and _1280x800.md: 136 of 141 at both sizes, 141 of 141 at 4K).** The code was frozen for the upload, so this waits. At 1x the cargo box's spot covers the small rear parts' spots: on the station wagon, pointing at TrunkDoor lights TruckBed; on the SUV, pointing at HeadlightRearLeft and HeadlightRearRight lights TruckBed; on the Van, VanSeats and StepVan, pointing at WindshieldRear lights DoorRear. Each part still lights from its row in the list. Fix in figurePartAt (MechanicsTab.lua) or the art (pixel_mech_figs.py, test_mech_figs.py section 9 at margin 0 and 1x). Check: QA's Roadworthy hover run at 1920x1080 and 1280x800 gets 141 of 141. **Update, Dec 3 2026 (QA's overnight run on 3917e3fdf, cae9f4367):** c2acc902c (small parts get a spot of at least px(4)) fixed four of the five: 1080p is 141 of 141. One is left, the other way round, on the Deck only (1280x800, 140 of 141): the station wagon's TruckBed has no spot of its own, because TrunkDoor's grown spot covers the whole bed. The bed still lights from its row. Not a blocker; after the stable update, under the no-retest rule. Fix: a grown spot never covers another part's real box (figurePartAt tries the real boxes first, then the grown ones), with test_mech_figs.py section 9 checking every part keeps a 2 x 2 spot at 1280x800's scale. **Built Dec 3 2026 (the director: "Fix the wagon's cargo bed while QA works"):** figurePartAt counts a part box at the part's real size where the cursor is on the part itself, and at its grown size only around it, so a grown lid never takes the bed's own pixels while small parts keep their bigger spots. test_mech_figs.py section 9 models it, adds the Deck's px(2)/px(4) of 1 and 3 and a half-pixel panel offset: the old rule fails stationwagon_trunk there (padded 2, at least 4, off 0.5), the new one passes 11072 of 11072. Waits for QA's rw_fig at 1280x800 (141 of 141) and 1080p and 4K.

## Unstable 1.0.18 (Dec 3 2026)

283. **Lifestyle: Hobbies (Workshop 3403870858, mod id LifestyleHobbies): support, the next mod, in Unstable 1.0.18.** **open: the director's call (Dec 3 2026): "Whenever QA is done running the test on 42.22.2, we can button up 1.0.17 and move on to unstable 1.0.18 ... in that we will be working on support for Lifestyles Hobbies mod made by Angry. If it doesn't work for build 42, I'm sure there is an update out there that makes it work."** The item is tagged Build 42 and was last updated Sep 19 2026 (Steam's record, Dec 3); a comment on its page says it still works on the 42.23 pre-release. Work starts after QA's 42.22.2 run closes 1.0.17, in the order the last three mods took (KillCount, WorldMap Name Symbols, Roadworthy): QA's side by side first (the game alone with the mod, then with ZeD; every place the mod shows itself: its own windows, needs and moodles, right-click rows, skills, music and dance actions, sandbox and mod options), Build's support from what that shows (ModSupport/LifestyleHobbies.lua), then QA's rerun at 4K and 1280x800, keyboard and pad. If the Workshop copy does not run on 42.22 or 42.23, find the Build 42 update or fork before starting. The stable page's Compatibility list gains it only after it ships in a stable update. **Build (Dec 3 2026): ModSupport/LifestyleHobbies.lua.** From QA's side by side (f49a4ec85): the action bar names every one of the mod's actions that shows a bar (ZeD's translated words where the game has the same kind of action, English for the rest; the easel reads SETTING UP THE EASEL or TAKING THE PAINTING); the Skills tab hides a Lifestyle skill switched off in the sandbox, as the mod does on the game's page (a new ZeD.SkillsTab.hideHooks list); a workbench gadget's stats (improvements, range, harvest max, tree damage, fuel) show on ZeD's item card. Step aside counts it supported. lifestyle_sim.lua: 137 checks with the mod's TimedActions folder. Open for the director: the main menu bubbles under ZeD's desk, and the mod's windows in ZeD's type. Next: QA's rerun (lifestyle_side_run.ps1). **QA's rerun (5be838efc): all pass at 4K and 1280x800.** **The director's calls (Dec 3 2026): the bubbles "Show them over the desk"; the note "Fit the note".** Build: the main menu's bubbles and their picture are added again over ZeD's desk once it is there, and show only on the desk's main view; the mod's note measures and draws in ZeD's F5 type (Fira Sans Condensed, the player's text size) and is sized by the mod's own steps with it, and starts under ZeD's corner watch when they would touch (QA's 1280x800 note). lifestyle_sim: 152 checks. Next: QA's look rerun (the note's size beside the game alone's 560x223 at 4K; the bubbles over the desk).

284. **Lifestyle: Hobbies in ZeD's own UI, all of it, before Unstable 1.0.18 ships.** **open: the director's call (Dec 3 2026, through QA): "Looks like we are going to need to create UI for all of lifestyle stuff. None of it matches our stuff. It all pops up in its own locations instead of Moodle showing up with our Moodles. Pop-ups and messages being caught. The ambitions and looks menu"; then, with Build's questions: his list's order, Ambitions as a Journal page, Looks in the Character window, and 1.0.18 waits for all of it. On the main menu: "one icon and a folder that opens up to all 4."** Built in this order, each with QA's side by side as it lands:
   1. Moodles: the mod's moodles (LSMoodleManager, its own column; up to 35 at once) show in ZeD's moodle column, and its column is gone.
   2. Pop-ups and messages: LSNote (tutorials, level-ups, LSNoteMng's queue), LSWarn and the ambition notes (LSAmbtNote, LSAmbtBrushmasterNote) are caught into ZeD's messages, with the note's ? (its help) and its don't-show-again kept. This replaces 283's note fit.
   3. Ambitions: a page in ZeD's Journal (LSAmbitionsMenu, LSAmbitionsConfMenu); its confirm (LSAmbtConfirm) as a ZeD question. The emote wheel's Ambitions slice opens the page.
   4. Looks: the beauty score on the Character window's Identity page (LSBeautyScore), the bottom-right icon (LSBeautyScoreIcon) gone; the mirror (LSMirrorMenu) as a ZeD window; the wardrobe question (WardrobeConfirm) as a ZeD question.
   5. Main menu: one Lifestyle app icon on ZeD's desktop; it opens a folder window with music, disco, home and art, each doing what its bubble does (the slideshows with their music, art's picture change, the disco ball thrown). This replaces 283's bubbles over the desk.
   6. Hobby windows: the easel (LSArtMenu), the playlist and its import question (LSPlaylistMenu, PlaylistImportConfirm), the DJ soundboard (DJSoundboardOverlay), the action overlay (LSTAOverlay), the ping pong ball (LSPingPongBall). The director's calls (Dec 3 2026): the art review (looking at a painting, or naming a new one) becomes the artwork's card in the World window, and naming one a ZeD question with Title and Description; the playlists a ZeD window (the 13 styles down the left, the songs with Find, the playlist on the right, its 4 playlists switched at the top, Cancel and Save), the import question ZeD's question; the DJ soundboard stays the mod's deck, drawn as gear, kept clear of the character and made to work on a controller; the workbench's effects (LSTAOverlay) and the ping pong ball stay the mod's: pictures in the world, not windows.
   7. The workbench: research and production (LSResearchMenu, LSResearchInvPanel, LSProductionMenu, LSProductionInvPanel), forgetting (LSInvForgetPanel). The gadget's stats are already on ZeD's card (283).
   The debug windows (LSDebugConfirm, LSDebugBTYConfirm, LSDebugInventions) stay the mod's.
   **Piece 1 built (Dec 3 2026):** ZeD_Moodles.lua takes another mod's own moodles (M.addExtra, M.extrasShown): they follow the game's in the column, row or columns, with ZeD's balloon and notices; under a stand-in or in safe mode they are not asked for. ModSupport/LifestyleHobbies.lua hands over the lit ones in the mod's order (level, picture and words by the mod's own rules; the level written back to its modData as its drawing does) and keeps the mod's 35 elements hidden while ZeD shows them. hud_perf_sim: 63 checks (the extras section, and the before and after copies still identical without extras); lifestyle_sim: 171. Not yet: hovering Beauty no longer opens the mod's beauty window (piece 4 puts beauty on the Identity page).
   **Piece 2 built (Dec 3 2026):** while ZeD keeps other mods' notes (Messages' wouldKeep: the setting on, not safe mode, the mod not one the player lets pop up) the mod's note (LSNote, through LSNoteMng's queue), its workbench warning (LSWarn) and its ambition note (LSAmbtNote) are ZeD's notices: the balloon out of the belt's Messages note (always shown, as it stands in for the mod's pop-up) and a line in Messages under "Lifestyle: Hobbies" with the mod's words. The note's ? and X are the line's buttons in the mod's words: More Info... adds the tutorial to the line, Don't show this again sets it aside for good (LSNoteMng.newExclude). Kept: the mod's queue (a stand-in holds its place for the note's seconds), no two of a kind (a queue type is one line), noSpam once a session, the mod's sounds; 40 of its lines at most. LSAmbtBrushmasterNote is commented out in the mod (nothing to catch). Messages: a notice may carry rich words for its line (opts.rich) and its own buttons (opts.acts). The note's fit (283) stays for when the mod's own note shows. The note's picture (a skill's icon, the painting, the ambition's) is on its line at the words' left, 40 px a side, its shape kept (Hermit, Dec 3 2026: "2", add the picture; Messages' opts.pic). lifestyle_sim: 199; guide_bubble_sim: 188. QA passed piece 2 at both sizes (cad7dab80, 45 of 45 each). From its 1280x800 pictures: a moodle's balloon half hidden behind the Messages window (Messages is put on top as it opens, after the moodle note layer): fixed, the note layer lifts itself back over the windows while a note shows, at most every half second (director_review_fixes_sim 76, theme_look_core's guard narrowed to the moodle layer itself); a Lifestyle moodle drawn once as its backing alone: a picture not found is asked for again a second later instead of given up on (cause not proven); the notice balloon over the right end of the bottom moodle row while it shows: left as it is (Build's call: the balloon is the notice and goes in seconds; keeping the row out of the corner costs a row on small screens) (the real Messages with rich and buttons). Also: the moodle layer draws extras only with the game's count from its own list (director_review_fixes_sim built a list by hand and stopped).
   **Piece 3 built (Dec 3 2026):** the mod's Ambitions window (LSAmbitionsMenu) and its confirm (LSAmbitionsConfMenu) are a page of the Journal, "Ambitions" (the wheel slice's own word), after ZeD's four and Loadouts (ModSupport/LifestyleHobbies_Ambitions.lua, ZeD.JournalTab.addPage). One list under one scroll: Active first, then the mod's groups as folds, each in the mod's order; a row is the ambition's picture, its name and its state (Completed, Active, Passive); a hidden one reads Hidden Ambition, its picture dark, its tip on the help line. Pressing a row opens it in place: type and group, its words, must have and can't have, its goals (a filled square when met, "3 out of 10 trees felled"), its active and passive effects, its footer, the hours until it can change. The band: "1/1 in progress | 2/3 total" (the sandbox's limits) and the open one's Activate or Deactivate, shut with the reason on the help line when every slot is taken or it cools down; pressed, the band asks in the mod's words ("Activate this ambition?") with the hours it then can't change over the band. A change is the mod's onConfirm (an exclusive one resets the ones it rules out; multiplayer sends the data). The emote wheel's slice opens the page; with ambitions off in the sandbox, or ZeD's window not the one in use, the mod's own window. The header's search finds by name. LSAmbtConfirm is the mod's admin test menu (AdminTestCM), so it stays the mod's with the debug windows. Seven new words in English (UI_ZeD_Ambt_*); the rest are the mod's. lifestyle_ambitions_sim: 85. QA's run (4K and 1280x800, b307a3b72): points 1 to 4, 6 and 8 pass; its sightings fixed: a shut Activate or Deactivate is now a pad stop, so the help line says why (A does nothing); "Active Effects:" keeps a space before its words (the measure drops a trailing space); while the band asks, the hours are at the top of the open part, not its foot; a row opened (or asked about) moves the view to show its open part, its top kept in sight. lifestyle_ambitions_sim: 91. And piece 2's balloon under Messages: bringToTop does not move one always-on-top element past another (UIManager.update moves every one to the end in the order they stand; QA: the note layer 73, Messages 80), so the note layer is added to the UIManager again instead, which takes it out and puts it at the end (director_review_fixes_sim and theme_look_core's guard follow).
   **Piece 4 built (Dec 3 2026):** ModSupport/LifestyleHobbies_Looks.lua. The Identity page takes another mod's sections under Hair and beard, above the traits (IdentityTab.addSection: its height, drawing, clicks, pad stops, key, and a once-only scroll into view). Beauty: the mod's bottom-right icon is hidden while ZeD's Character window is in use (its safe mode gives it back); a Beauty section (the mod's word) shows the beauty moodle lit now (its picture, name and line) or a line for none, Show scores (each nearby floor's score, the mod's own overlay, while the page is open; it reads Hide scores while on) and the icon's help folded under How beauty works (the mod's six parts, pictures left out). The pointer on ZeD's Beauty moodle shows the scores again, as on the mod's own moodle (lost in piece 1; ZeD_Moodles.hoveredKey). The mirror: in the Character window, as Looks was asked for, not a window of its own. Change Appearance at a mirror or a medicine cabinet still runs the mod's action, which makes its window with what can be tried; the window is made but never drawn: the Character window opens on Identity with a Change Appearance section in view. One fold per thing that can be changed (Hairstyle, Beard style, Hair color, Beard color, the game's make-up categories, the eight tattoo spots with Ellie's Tattoo Parlor), the game's names for each choice, a dye's color beside its name; a line names what the mod looked for nearby and did not find (its window's seven little icons). A row tries it on the character (the photo shows it); Changed on the fold; Undo this change and Remove (a tattoo's needs the acid brush) in the fold; at the foot Undo all, Discard and Apply. Apply, Discard, Undo and Remove are the mod's own (its Confirm uses the dyes and the brush); a removal put back is restored from the mod's own snapshot. Walking away (the mod's action stops) or closing the Character window discards, as the mod's window does. The skin choice (two looks of the mod's window) has nothing to choose here. The wardrobe's question (WardrobeConfirm) is the game's question, which ZeD draws: the mod's three lines, Yes and No; Yes is the mod's Confirm. 28 new words in English (UI_ZeD_Beauty_*, UI_ZeD_Mirror_*). lifestyle_looks_sim: 119 (the mod's own LSMirrorMenu.lua runs under it). QA passed piece 4 at both sizes (aec62aa23: lsl 57 of 57, lsa, lsp and lss as before). Its sightings: How beauty works opened below the view: fixed, a fold opened with its foot out of view moves the page down, its head kept in sight (a section's takeScroll may say how far down itself); after Apply by pad the pad fell to the last trait at the page's foot: fixed, Apply and Discard by pad land on Beauty's Show scores (the photo when Beauty is off); the wardrobe question steps aside to the bottom-right corner at 1280x800: left as it is: a question asked with no place of its own opens on the pointer (the game's rule, ZeD_Prompt's anchor; a controller centres it), so in play it opens where the wardrobe was right-clicked; the script asked with the pointer in that corner. lifestyle_looks_sim: 127.
   **Piece 5 built (Dec 3 2026):** ModSupport/LifestyleHobbies_Menu.lua. The mod's four bubbles stay hidden on ZeD's desk; one Lifestyle icon in the desktop's left column (after In Memoriam; a folder with the four bubbles' colors peeking out; the ZeD menu lists it with the apps) opens a folder window, Lifestyle: Hobbies, 4 items: the four bubbles in a row with the mod's names (Music Update, Disco Update, Homestead Update, Art Update) and a picture box under them. Pointing at one (the controller: moving onto it) plays it the mod's way: its slideshow in the picture box (a new picture every 31 frames, never one of the last three), its music with the menu's music silenced (Music and Disco loop one song, Home and Art play their pieces one after another), and moving off stops it and gives the menu's music back; the help line reads the bubble's own words. Art's clicks are the mod's counting: past ten its picture turns into the secret one, in the folder too. Disco's click (A) throws the mod's own disco ball out of the folder at ZeD's size: it falls over the desk and bounces, the mouse grabs and throws it as the mod's does, and Disco again throws it up from where it lies (how a controller moves it); Disco's picture dims while its ball is out. Leaving the window, or the desk, stops the music. The mod's shake-to-disco logo is left out: ZeD's desk draws no game logo. In Lite (no desk apps, as the game's menu has none) the mod's bubbles show over the desk as before. Seven new words in English (UI_ZeD_LS_*). lifestyle_menu_sim: 68; lifestyle_sim's menu checks now expect the bubbles hidden and the ball shown once thrown. QA passed piece 5 at 4K (0abb3f1b1: lsf 47 of 47) and at 1280x800 but for one sighting (45 of 47). Art turns on the 12th click, as the mod's own does (its count starts at 0); the ball rests at the screen's foot below the folder at both sizes. The music could not be heard on the test machine with the mod's own bubble either (the mod sets the music volume to 0 before it plays): the folder does what the mod does; Hermit's ear decides. Sightings: a. at 1280x800 the mod's hover label on the resting ball sat over the ball and took the pointer, so its slideshow never came: fixed, the thrown ball has no hover label (ZeD has no tooltips; the folder's help line says it). b. at 1280x800 the new icon moved Documents down under a note QA had stuck on the desk there: a stuck note lies over whatever it is dropped on (Nov 10 2026); the director's call (Dec 3 2026): left as it is, the note is moved to get at the icon. QA's recheck (a25f6824b): a passes; c. the pointer from Disco straight onto the resting ball let the mod's own player start while the folder had the music at nothing, so the mod kept nothing to give back and the menu stayed silent: fixed, when the mod's player takes over the folder hands it the real volume to give back, and stops its own song unless it is the same one. lifestyle_menu_sim: 77. The folder's music (Hermit, Dec 4 2026: Build looks into it), read in the game's Java: playMusic does nothing while the game's own Music option is 0 (SoundManager.DoMusic's first check; this machine's options.ini had musicVolume=0), the game's own music and the mod's bubble included; QA's test raised the mixer level (setMusicVolume), which does not open that check. ZeD's folder makes the mod's calls in the mod's order, so it plays exactly when the mod's bubble does: no change in ZeD. With Music above 0, QA's run reports it playing. Still the mod's own and for the ear: whether the track is heard under the mod's own setMusicVolume(0), how loud each is (each track's script volume; Art's World tracks are 0.1), and Music and Disco playing once (about 3 min 20 s) as the game's playMusic does not loop.
   **Piece 6 built (Dec 3 2026):** three parts, the director's calls. Art review (ModSupport/LifestyleHobbies_Art.lua): Artwork Details opens the piece's card in the World window (the picture beside its facts: Made as when it differs from the title, Beauty, Quality with its dot, Style and Author, then the description; the mod's 4-tile reach), and naming a new piece is two of ZeD's questions in a row, the title (the made name filled in, 35 letters) then the description (four lines, 160 letters, may be left empty); Cancel on the title leaves the piece as made. ZeD's question holds one box, so the mod's one window with two boxes became two questions. Playlists (ModSupport/LifestyleHobbies_Playlist.lua): Manage Playlists opens My Playlists, a ZeD window: the four playlists as tabs at the top, the 13 styles down the left (TM/CUSTOM off without True Music, the mod's reason on the help line), Find and the style's songs in the middle with Listen (Stop while one plays) and Add (or a double click), the playlist's name (20 letters) and songs on the right with Remove (or a double click), Clear and Reset, and the band with the song count, Cancel and Save. On a controller the window holds the pad: it lands on the first song, the D-pad walks what is there (the one in line first), A adds (on a playlist's song it removes, on a style or a tab it opens it, on a box it brings the pad keyboard), X listens or stops, B is Cancel. Import Playlist over a playlist with songs asks ZeD's question with the mod's lines; Yes takes the jukebox's songs and the mod's two lines over the head say how many; into an empty one it is the mod's own. DJ deck (ModSupport/LifestyleHobbies_DJ.lua): the mod's art and sounds as they are; it sits under the character's feet when it fits on the screen, else over the head, else at the screen's foot (the mod's spot, 420 px under the screen's middle, is pushed back onto the screen by the game: at 1280x800 it lay over the hotbar), and follows the zoom. On a controller the deck takes the pad when it goes up (the mod gave it none): the D-pad walks all 51 controls (the one beside it first), A presses as a click, X on one of the 16 pads records a loop (the mod's right click), B closes and the pad goes back to the character (also when the playing stops). ZeD's Controller highlight marks the control and a strip under the deck names it in the mod's words (ZeD's for the arrows: Change the song, Speed up, Slow down) with the pad's prompts. The workbench pictures (LSTAOverlay) and the ping-pong ball stay the mod's. New words in English: 3 for the art, 20 for the playlists, 3 for the deck. lifestyle_art_sim: 49; lifestyle_playlist_sim: 111; lifestyle_dj_sim: 39. QA passed piece 6 at 4K and 1280x800 (ef0cf7b3b: lsw 39 of 39, lsj 77 of 77, lsd 38 of 38; report qa/regression/2026-12-04_lifestyle_piece6.md). Sightings (Dec 4 2026): b. the pointing hand never showed on the deck (the hand is drawn in an overlay pass and the deck had none): fixed, the deck's render, which runs after its controls draw, is its overlay pass; c. the platters' boxes run 40 px past the deck's foot, so a platter's mark reached into the strip: fixed, the mark stops at the deck's edge; d. Close had no name in the strip: fixed, the mod's word (Close); e. a correction to this note: the mod's own spot does not run off the screen in play (the game keeps a window on the screen; alone at 1280x800 the deck shows whole at 210,480, over the hotbar). lifestyle_dj_sim: 42. Put to Hermit in QA's report (Lifestyle in ZeD): naming a new painting in single player (the mod's own step never runs there), the folder's music (his ear), the deck over the belt at 1280x800. Fixed with piece 7's read-over (Dec 4 2026): Escape in the playlists window (the name box or Find lets go of the keyboard first, as the game's chat does; then Escape cancels and the pause menu stays shut); the pad's Start key pauses; on the TM style the pad's line says why A does nothing; the deck's mark ends short enough that the corners and ants looks stay off the strip too. lifestyle_playlist_sim: 118; lifestyle_dj_sim: 42. Hermit's calls on QA's three (Dec 4 2026): 1. naming a new piece in single player: ZeD asks anyway, the title then the description, right after the piece is made. Built: the mod makes the piece on its server side and sends its name-it message (OpenArtworkReview) with the game's sendServerCommand, which only travels in multiplayer; in single player ZeD catches it there and asks; in multiplayer the message still reaches the client and asks there; either way a piece is asked once (paintings and sculptures both come this way). lifestyle_art_sim: 58. 2. The folder's music: Build looks into it (piece 5). 3. The deck over the belt at 1280x800: leave it.
   **Piece 7 built (Dec 3 2026):** the invention workbench, the director's calls (ModSupport/LifestyleHobbies_Workbench.lua). An empty workbench's Research and Production open one ZeD window, titled with the workbench's name, in place of the mod's two picture windows and their picker panels (LSResearchMenu, LSResearchInvPanel, LSProductionMenu, LSProductionInvPanel): Research and Production as tabs at the top (the mod's words; a tab the mod would not open is shut, its reason on the help line: Eureka, Gloomy, a mental block, nothing invented yet), three columns inside and the band at the foot. Research: the gadgets the player invented down the left, the picked one's improvements in the middle in the mod's order with each one's level (2/5), and the picked improvement on the right: its effects and kind, difficulty and level, the skills it needs (have/need with a status square) and the estimated costs by part (an example part's picture, the mod's estimate, a square for how dear the gadget has become, the mod's note on drainables). Production: the categories down the left (Gadgets, then Curios, Toys and Costumes as the player knows them), the things to make in the middle (the newly made on top for three days, as the mod has it), and on the right the picked one's description, the category's note, its stats (level, how many made, category) and its costs. The band says the time the work takes, then Cancel and Start; Start is off with the mod's reason (skills short, fully researched, locked, the workbench taken by someone else). Start is the mod's own: the character walks to the workbench and sets the work up, and the window closes. Moving between the tabs keeps the same gadget. A locked or blocked improvement stays in the list, dim, and can be picked to read why. On a controller the window holds the pad: it lands on the picked improvement, moving along the middle list picks the row under it (the details follow), A on it is Start, A on a gadget, a category or a tab opens it, Up into the tabs lands on the open one, Up and Down scroll details that run long, B is Cancel and the pad goes back. When the player already has a project going, Start asks the mod's abandon question as ZeD's question (No keeps the window, Yes starts); Set-up for Inventing's panel (LSInvForgetPanel) asks the same question, and Yes is the mod's own start. The window closes when the character walks off and when the workbench goes. In safe mode (windows) it is all the mod's. Left to Hermit's eye: the time shows in minutes only (the mod's window could switch to ticks); the example part's picture is the first of its kind, fixed (the mod's cycled through them); a locked improvement can be picked and read rather than skipped. 11 new words in English (UI_ZeD_LSWB_*). Read over before QA (Dec 4 2026: 29 readers, then a check of the fixes) and fixed: while the abandon question is up the window takes nothing (clicks, the wheel, the pad, Escape), and Yes starts what was picked on the tab Start was pressed on; walking off or the workbench going shuts the question with the window, and nothing starts; Escape is Cancel and the pause menu stays shut; the pad's Start key pauses the game, as everywhere in ZeD; coming into a list or the tabs lands on the picked row or the open tab, not the nearest; where A does nothing the pad's line says why on one line, cut to the room its prompts leave (measured as the line measures its button pictures, which run wider than the first guess on the handheld: prompts_note_room_sim); split screen: ZeD's own menus now say which player clicked, as the game's do (ContextMenuRegistry; ctx_reqtip_sim PLAYER), so Research opens for the player who clicked; the Set-up for Inventing question's walk-off watch counts the question's own updates, at the pace the mod's panel kept. Left as it is: Escape cancels such a window whichever player has it, as ZeD's other Escape takers do. lifestyle_workbench_sim: 140.

285. **The HUD goes when you leave it alone: just the game.** **DONE: built Dec 4 2026 (see Built below). Label corrected Dec 8 2026 (it still read open).** Was: **open: the director's call (Dec 3 2026): "in the next beta, I want to add an option for the HUD to fade out after a certain amount of time not interacted with it. So the screen can just be the game. Just the game. No watch, no belt"; then, with Build's questions: all of it goes; it is on for everyone after 10 seconds; it fades over about a second; and on what brings it back: "It needs to disappear while you're walking around just doing things. That's the whole point. It's just a completely hardcore [HUD] with nothing unless a moodle condition changes or you open the inventory or you right click on something or you hover over where the belt should be or on controller you bring up the menu to interact with the [HUD]. You just have to intentionally bring it back, but it can disappear during any scenario, like walking around doing things or just standing there."**
   * What goes: every piece of ZeD's HUD: the watch, the belt (hands, slots, Messages note), the moodles, the action bar, the car dashboard.
   * When: 10 seconds without an intentional HUD use. Walking, running, fighting, working and standing still all count as leaving it alone. ZeD setup has the choice (Off, 10 seconds, 30 seconds, 1 minute); 10 seconds for everyone, new and old.
   * What brings it back: a moodle coming on or changing level; the inventory opening (the Character or World window); a right-click on something (a menu opening); the pointer where the belt sits; on a controller, the menus that work the HUD (the belt and the D-pad wheels).
   * How: it fades out over about a second and fades back in the same way (the director's call; the one soft motion in ZeD).
   * Never by accident (the director, Dec 3 2026: "It needs to be easy enough to bring back without accidentally bringing it back."): the pointer brings it back only when it rests where the belt sits (about half a second), not when it passes over on its way somewhere; a right-click only when a menu really opens; keys, walking, aiming and attacking never do. Each trigger is one plain thing a player does on purpose.
   Planned for the next unstable update, with 284.
   **Built (Dec 4 2026):** ZeD_HudFade.lua, with the director's four answers: the hint strip fades with the rest; an open Character or World window (or the game's inventory) holds the HUD up; the count waits while paused (a wake while paused still shows it); a new message shows its balloon only. ZeD setup, Fade when left alone: Off, 10 seconds (default, for everyone), 30 seconds, 1 minute. Each piece draws at the fade's alpha through a stand-in for its Java object; a faded piece lets clicks and the wheel through to the world and takes them again once it is half back. What wakes it: a moodle coming on or changing level, a counted right-click menu (the mouse's within 1.5 s of a right press, or the pad's), the pointer resting 500 ms within 4 px where the belt or the driver's dash sits, a turn of the dash's radio knob, the pad's belt and wheels. Read over by four reviewers before QA (engine, player, regressions, spec); fixed: the knob turn counts as a use, a woken HUD takes no clicks until half up, a rest has to be a real rest (moving across the belt never wakes it), the error rethrow keeps Kahlua's trace, sharper sim checks. Left as built: a fade-in already started keeps rising while paused (so a wake while paused shows the HUD); the help text keeps its shorter wording for the band's 300 letters. hud_fade_sim: 245. All 27 languages have the five new words (machine drafts, Dec 4).

## After Unstable 1.0.18 (Dec 4 2026)

286. **The desk's computer screens: the stripes only in the window's title bar.** **DONE: built and passed QA Dec 4 2026 (see below). Label corrected Dec 8 2026 (it still read open).** Was: **open: the director's call (Dec 4 2026): "remove the stripes behind the window on the desktop screens. It should only be in the toolbar."** On the main menu's desk screens a window shows stripes behind it as well as in its title bar; the stripes belong to the title bar alone (ZeD's window chrome: striped title bar, flat body). First step: on a 4K and a 1280x800 picture of each desk screen, find where the stripes show past the title bar (behind the window, around it, or as the screen's ground), and fix that in the desk's code (ZeD_MainMenuDesktop.lua, ZeD_MainMenuDesktops.lua) without touching the player's wallpaper choices. Waits for the 1.0.18 upload (the code is frozen for its release test). Check: QA's desk pictures show stripes only in title bars, in all three themes.

   Built (Dec 4 2026): the stripes were the monitor glass's scanlines (MM.drawGlass, ZeD_MainMenu.lua: a dark line every 3 units over the whole tube, over the desktop and every window) and the same lines behind the kicked or disconnected screen's window (ZeD_LeftScreen.lua). Both are gone; the tube's dark edges stay, and the only stripes left are ZeD's window title bars' own. The wallpaper choices are untouched (Pinstripe and Fine are the player's own picks). Check: QA's desk pictures at 4K and 1280x800, all three themes, the painting and a pattern desktop.

   Passed QA (Dec 4 2026, on 9af3b79c8, 56/56 at 4K and at 1280x800; ZeDUI/qa/regression/2026-12-04_desk_stripes_286.md): no scanline in any theme or desktop, the title bars keep their stripes, Pinstripe as before, switch-on and power-off play, the kicked desk clean. The window body measures 0.00 against about 20 on the old code.

287. **Lifestyle's DJ deck as ZeD's own gear: the booth.** **DONE: built, checked in the game and QA's notes fixed (see below). Label corrected Dec 8 2026 (it still read open).** Was: **open: the director's calls (Dec 4 2026), through Design: "can we mockup a new DJ booth for Lifestyle support? in our own pixel graphic appliance plate look"; the mockup he passed (ZeDUI/HANDOFF_design_dj_booth_20261204.md, ZeDUI/art/dj_booth_20261204/); then, to Build: "A record on both decks."** This replaces piece 6's call to keep the mod's deck art (punch 284). ZeD draws one plate: a black tolex road case with two Teknique TK120 turntables (a record on each, deck A's label red, deck B's blue), the Audiotronica DM-27 mixer with the Dennon CD controller under it, and on the case's lip the Rowland PD-8 drum pads, the Rowland MS-5 sampler, the Yamada RY-14 rhythm programmer and the light rockers. Every control of the mod's deck has a place on it and calls the mod's own control (its sounds, Music levels, misses and recorded loops stay the mod's); the plate shows the mod's state (loop lamps, the LCD, REC, MEMORY, tempo, MISS, the lit rocker, red lamps without a Disco Floor). Where it sits, the pad's walk, the strip and safe mode stay as piece 6 built them. The art: ZeDUI/mockups/make_dj_booth_v2.py, then its pack step, writes media/textures/ZeD/physpx/djbooth/ and ModSupport/LifestyleHobbies_DJBoothPx.lua. Check: QA's look at 4K and 1280x800, mouse and pad, beside the mockup.

   QA's look (Dec 4 2026, ZeDUI/qa/regression/2026-12-04_lifestyle_booth_287.md): passed at both sizes but two. Fixed: (1) the effects pads no longer offer Record Loop and a right click or X there does nothing, as in the mod's own deck (its loop keeps drum hits alone); a drum pad's record now reaches the mod's recorder by the pad's own handler, not the game's empty one. (2) At the screen's foot (1280x800: no room under the feet or over the head) the booth covers the HUD's bottom row, so it stays on top there, as the journal book does, and no HUD button draws over it; clear of the HUD it is an ordinary window again. Check: QA's look at 1280x800 (the rocker clear, an effects pad's right click silent, a drum pad's right click records).

   Passed: QA's recheck on main 519ffcb1e at 1280x800 and 4K, 167/167 each (c6e44dcf6); then the booth waits for every state picture the first time it opens (907c4507e, QA note b). The director, shown QA's pictures beside the mockup (Dec 4 2026): "Looks right".

288. **The DJ booth's look, the director's notes.** **open: the director's calls (Dec 4 2026), on the booth's pictures: the records' labels lose "the line and the noodle shape" ("1 and 3": an American flag on deck A, the blue label with cream print too small to read on deck B); the road case's ball corners "need to be full circles"; the CUSTOM key "needs to be wider so it fits the label"; the badge's q gets its tail; one maker on the turntables and the mixer, Audiotronique ("Number 1"; the turntables become the AT-120); and the sampler dressed like Yamaha's gold RY9 from his photo ("The plastic color, the button colors. I like that blue and red button and the beige yellow buttons"): a champagne case printed in black, beige-yellow BANK keys, black rubber pads with white numbers for the loop modes, a blue CUSTOM key, a red STOP key printed white ("Make the stop button red. White label text."), and REC a round red button that lights while it records.** Built in ZeDUI/mockups/make_dj_booth_v2.py and packed (113 state pictures, 41 controls; the CUSTOM and REC boxes changed size with their keys); the director saw the test renders: "Yep, that's it." lifestyle_dj_sim: 87 of 87. Check: QA's booth look at 4K and 1280x800 (the labels turning with the records, the REC button's light, the CUSTOM and REC keys pressed by mouse and pad, the first open with no blink, 907c4507e), folded into the one final test of Unstable 1.0.19.

## After Unstable 1.0.19 (Dec 5 2026)

289. **A drag opens a blank drawer.** **Done: QA passed it at 4K and 1280x800 with real pointer drags (ZeDUI/qa/regression/2026-12-05_289_drag_check.md, f29f276e4); goes out in 1.0.20.** Built (Build, 7db4e3f43, Dec 5 2026). A plain press on a row not picked now waits for the release before the card opens; the drag's start no longer hides the card; after a drop or a cancelled drag the picks from before the press come back and the card follows them (the open card stays, a dragged card's row let go shuts it). Both windows; the release outside the list updates the card too. Sim: ZeDUI/tools/qa/drag_card_289_sim.lua 31/31. Was: **open: the director's call (Dec 5 2026), shown QA's gallery clips: "Yes, fix it."** Found by QA while shooting the moving gallery pictures (Dec 5 2026, 4K, ZeDUI/qa/regression/2026-12-05_gallery_clicks_keep2.md; the raw frames in Zomboid/Screenshots/gallery_clicks/belt/raw and drag/raw). When an item is pressed and dragged out of either window's list (the Baseball Bat from the Character window to the belt's hand; the Mug from the cupboard in the World window into the bag), that window's drawer slides open on the press and stays empty for the whole drag: the drawer's background, no card. It is the same when the item's card was already open before the press (QA clicked the bat, its card showed, then dragged it: the card went blank). After the drop it can stay open and blank (the bat, once it was in his hands and its row had moved to Worn and held). What QA saw in the game: on the press the window goes to item mode (_drawerMode "item", _drawerOpen true, the drawer 385 wide), so the window widens; the card itself is the separate item drawer overlay (ZeD_CharacterWindow.lua, the overlay added at about line 6378) and it is not drawn while the drag runs. The cause in the code is Build's to trace. The rule QA passes on with the director's yes: a press that turns into a drag never opens the drawer or widens the window; a card already open keeps showing its item through the drag; after the drop the card shows the item where it now is, or shuts, and never leaves a blank drawer. Both windows. Check: QA's look at 4K and 1280x800, mouse drags from each window (to the other window, the belt's hands and slots, the doll, the floor), a click still opening the card, and the pad's moves unchanged.

290. **The right press that cancels a drag also right-clicks.** **Fixed again (Build, Dec 5 2026), QA's second look.** QA's look (ZeDUI/qa/regression/2026-12-05_290_cancel_check.md): the rows passed at both sizes, the grass failed: the game's world-menu caller (ISMenuContextWorld.createMenu) shows the menu again right after ZeD hid it. Now the eaten menu is held shut till the next tick, and the mark goes once the right button has been up three ticks (QA's note: a release on a title band left it, so a real right click inside 1.5 s was eaten). drag_card_289_sim 50/50. Was: built on punch-nov30, merged after 1.0.20. The director (Dec 5 2026), asked whether the cancel press should only cancel: "Number 1" (only cancel). The press leaves a mark and the first right release within 1.5 s is eaten by both lists, the item menu and the world menu. Was: open, the director's call. From QA's 289 check (Dec 5 2026, ZeDUI/qa/regression/2026-12-05_289_drag_check.md, note 1): the drag cancels correctly, but the same press then does its own right click where the pointer is. At 4K over the Belt row it opened the Belt's menu and card; at 1280x800 over grass, the world menu. Two things from one press.

291. **The belt hint's key label is too small at 1280x800.** **DONE: fixed Dec 8 2026 (Build), passed in game Dec 9 at 4K and 1280x800 (QA, d07cd5fee, 24 of 24 each).** The hint strip's key words ("Right Click", "E") are drawn in the chrome face (Fira Mono Bold, 11 px at Small) instead of the 9 px micro face, and the key's box grows to fit them (ZeD_PadGlyphs.lua G.keyFont, stripW, drawStrip). For QA: at 1280x800 and 4K, the strip above the belt with "Right Click | More" and an E prompt: the key words read, the strip still fits. Was: **open: after the 1.0.20 upload.** From QA's 289 check (note 2): the hint above the belt, "Right Click | More", draws its key label "Right Click" too small to read at 1280x800, the same thin key words QA noted on the DJ deck strip on Dec 4.

292. **A performance mode.** **Cheaper to draw: QA PASS Dec 6 (ZeDUI/qa/regression/2026-12-06_p292_cheaper_check.md): draw calls down 8-20% at 4K and 10-39% at 1280x800 in every scene but the HUD (its belt edges count as more rects, fewer Java calls); ZeD's UI ms at 1280x800 card 5.6 to 4.2, Equip 10.2 to 7.8; at 4K suite_perf lower on 11 of 13 tabs by 0.2-1.5 ms; On no worse. Title bars and corners match the old pictures pixel for pixel. Still open: the mirrored corner grip seen in game (the sim covers its pixels), Lite, Strong and a slow machine.** **Measured Dec 6 (QA, ZeDUI/qa/regression/2026-12-06_p292_check.md): On and Strong cut ZeD's UI ms 45-83% at 4K; p95 up 2 to 5 ms (the interface drawn 30 or 20 times a second, so a few frames carry all of it). Smoothing those frames is not possible (the game's offscreen UI redraws the whole interface at once and Lua draws only on those frames). The director (Dec 6 2026): "Cheaper to draw." Built Dec 6 (Build): every window's grow box ridges, the corner grip's mirrored ones, the close box's X and the title bar stripes (the windows' and the pop-ups') are one textured draw a line (new line textures stair.png and seg_v.png, make_line_tex.py) where they were a rect a dot or a row: a window's grip 36 draws to 6 at 1080p, 28 to 5 at 4K, its close box 17 to 7, its title bar's stripes about 15 to 3; the belt's white blocks' two-pixel edges at 4K are four rects, not eight Java calls; the belt's condition bars read ItemMeter's kept answer (a quarter second, as the lists' bars), about seven game calls a box a frame fewer. Same pixels, painted both ways at 63 scales: draw_cheaper_292_sim (3030 checks). For QA: pfn and the CEN draw counts again, Off and On, 4K and 1280x800, against the Dec 6 numbers; the grow boxes, close boxes and title bars look as before in all three themes.** Was: **built (Dec 5 2026, Build): QA measures next.** Step 1, for everyone: the reads that ran every frame went on the clock (the Equip tab's belt rows and bars, the card's zones, soil, fixer and bag check, the Survey's marks and the flyer pins, the dash radio, the watch's reading; ZeD_Refresh.lua holds the one clock the tabs share). Step 2: ZeD setup > Look, Performance mode: Off / On / Strong. On: ZeD reads the game half as often, draws a few things plainer (the Equip figure holds still, the belt strap is flat leather, the clouds have no shadow), and the game's interface rate goes to 30 with the offscreen UI on; Strong: a quarter as often and 20. Off puts the player's own two game settings back (kept in Lua/ZeD_perfmode_was.txt while the mode is on, so a crash never strands them). A tap between two drawn frames still clicks the card (ZeD.Input.Detector.leftDown). Sims: perf_mode_292_sim (98 checks), every sim clean but the four that already failed or skip. For QA: the measuring list in ZeDUI/PERF_MODE_292_GROUNDWORK.md section 8 (perf_full, perf_lite, b9_perf, pfn, perf_micro, before and after, On and Strong, 4K and 1280x800), and punch 290's check again with the mode On. Was: **open: measure first, then build.** The director (Dec 5 2026): "I want to add an option for a performance mode. It pulls at a lower rate, so it might introduce some lag, but it should improve frame rate." Build's read of how ZeD spends a frame (the Nov 20-21 measurements, project notes): with ZeD's windows shut it costs almost nothing; open, it costs 4-12 ms of a 4K frame (UI ms in perf_now: Loot pair 4.6, card 7.7, Maps 7.3, Equip 11.7). Most of that is drawing (the two item lists were half the frame; ZeD's text path ~7 us a line), and the game redraws every frame, so what is on screen must be drawn every frame either way. Reading the game less often (the lists' rows, the card's numbers, the meters, the dashboard's car read) is the part a lower rate saves; some of it already runs at 250 ms. So the mode is worth having, as two parts: (a) slower reads, ZeD setup choice, e.g. "Refresh: every frame / 4 a second / 2 a second", numbers and lists then trail the game by up to that long; (b) plainer drawing in that mode (no title stripes, washes or textures the eye doesn't need; fewer text draws a row), which is where most of the frame goes. Before building: QA's perf_now and suite_perf on the Nov 21 save, quiet PC, to see how much of each tab's UI ms is reading against drawing; build what the numbers show is worth it, and measure again after. Not the same as Lite (fewer, plainer buttons): this one is about frame rate, and works with Full or Lite.

293. **Lark's hosted-server report (Dec 5 2026).** **Fixed (Build), QA's look.** QA's check: ZeDUI/qa/regression/2026-12-05_lark_admin_check.md. (a) The right-click menu heading threw on a corpse check (414cdad05). (b) The game's admin map tools on ZeD's map, the director's go (de0f89730). (c) Safe mode turned off from the game's own Options mid-game left Escape with an empty pause screen for the rest of the session: the game's Options, when it is the screen that is up, now closes itself, which shows the pause menu again. (d) ZeD's right-click menus never drew a check mark: an option the game or a mod marks now shows the row's checkbox. Open: the admin's tile grid draws nothing on Survey (it does on Paper); QA to compare the game's own map in safe mode and Survey in the Light theme before any change. Loot Tracker (3823828778) hooks only the game's map, mini-map and loot window: support is the director's call.

294. **Loot Tracker support.** **DONE: QA's second look passed (a206edcd3, e08107ce8): a container the World window picks on its own no longer counts; the player's picks (the strip, a world click, the pad) count after the misclick time; single player at 4K and 1280x800 and a server at 4K, no errors.** QA's first look passed all five parts (2026-12-05_p294_check.md) but one: a container the World window showed on its own (on opening, on a turn, walking up to the fridge) counted. Fixed (Build): only the player's picks count (the strip, a click in the world, the pad, the columns); ZeD_WorldWindow.chosenByWindow; loottracker_sim 31/31. QA's second look.** Was: built (Build, Dec 5 2026, 69a8cf787). The director: "Sure. Add support." (after the 1.0.21 hotfix). ModSupport/LootTrackerB42.lua: a container shown in the World window's lists for the mod's misclick time counts through LootTracker.markOpened (updateSeen when it leaves); ZeD's map runs the mod's own drawing and its right-click menu through a stand-in under its ISWorldMap wrappers; the band's Loot: On/Off button; a Loot Tracker section in the side list with its Tags and Towns windows (Items left out: it shuts unless the game's own map is open). No mini-map in ZeD, so none of its mini-map drawing. loottracker_sim 25/25.

295. **QA's small notes from the 1.0.21 checks (Dec 5 2026).** **(a) and (c) fixed Dec 8 2026 (Build), (b) by design, (d) for QA to look again. (a) passed in game Dec 9 at 4K and 1280x800 (QA, d07cd5fee: kept through closes and a rebuilt map, off stays off); (c) and (d) wait for QA's real mouse and key run.** (a) The switches are kept per player for the game's session and a new map takes them (MapsTab.lua ZeD.MapsTab._adminKeep, adminKept, applyAdminView); map_admin_menu_sim 29 checks. (b) The lines at the left and near the top are Survey's own printed grid (its letters along the top, numbers down the side, every 1200 squares: MapsSurvey.lua drawGrid), not the admin's cell grid. (c) The menu shut as Escape went down and the game's pause menu opened as it came up (ToggleEscapeMenu runs on OnKeyPressed, the release); an Escape taker now swallows the one release after a menu's own Escape (ZeD_ContextList.lua ZeD.ContextList.escNow / takeEscape; the action strip too). (d) Seen once; nothing found in the code: QA to try the bar's inventory button several times from a fresh load. For QA: (a) admin, cell grid and the whole map on, close the map, open it: both still on; (c) a right-click menu open, Escape: the menu shuts, no pause menu; Escape again: the pause menu. Was: **open.** (a) The admin map switches turn off when ZeD's map is closed and opened again (2026-12-05_p293_check.md). (b) Survey shows thin cell-like lines with Show cell grid off (p293_1280_11). (c) Escape with a right-click menu open shuts the menu and also opens the pause window; not compared with the game yet (2026-12-05_1021_release_pass.md). (d) The first click on the bar's inventory button did not open the window; a second did. (e) On a server at 4K a world click on a drawer did not switch the World window to it (2026-12-05_p294_check.md); it did not repeat on the second look (twice it worked): likely a click beside the drawer. Closed.

296. **A click in the game world rolls up the windows (Ache's request, Dec 6 2026).** **built (Dec 6 2026, Build): QA checks next.** Ache on the Workshop: the inventory and loot windows don't close on a click outside them, as the game's own do. The game's inventory rolls up at once on a left or right click outside it unless pinned; ZeD rolled only on the 2 s timer and on aim. Now a left or right press on the game world (the game's OnMouseDown and OnRightMouseDown, which fire only for a press no window took) rolls the halves of the Character and World windows that are not pinned, at once, as the timer would; the pointer resting on the bar brings them back as before. A press on another window, the HUD, a menu or a card rolls nothing; nor does an item held, the right press that only cancels a drag (290), a controller, a window being moved or a tab opened by its key. Hermit's call (Dec 6): add the click, no setting. Ache's other two points stay as they are: the right-click menu closing 2 squares from where it opened (220) and the 0.3 s rest before a rolled half comes back (Hermit, Nov 8). WindowHalves.lua H.worldPress; dual_pin_sim WORLDCLICK (11 checks, 255 in all). For QA: unpinned inventory side, click the ground: it rolls under its rod at once; click a belt slot, the other window or a menu: nothing rolls; both pinned: nothing rolls.

297. **A watch's card shows its face (the director, Dec 6 2026).** **DONE (Dec 6 2026): passed QA at 4K and 1080p (ZeDUI/qa/regression/2026-12-06_p297_298_quickloot_check.md); pad keys simulated, Simple watch gap still open.** "If you click on it, the item card should show the watch face, so you can check the time, the large watch face, just like a radio card." And "Yes, you can use the watch. That way you can turn off alarms on found watches." Any watch's card, worn or in a bag, shows its own face (the worn watch's plate art) at the top of the body, centred, as large as the card takes in whole art pixels, at most twice the worn watch's; the clothing facts follow under it. Every key works THAT watch: Alarm on or off (off stops a ringing one: the game's setAlarmSet stops the ring), Set or the crown opens the card's own setting with its hour keys, the light, the speed keys as on the wrist. Each card keeps its own setting and light, so the worn watch's never changes with it; an alarm change is sent to the server (syncAlarmClock), as the game's alarm box does. The pointer presses on release; the controller walks the keys as card stops (watch_<key>) and A presses. ZeD_Watch.lua W.drawCard / W.cardPress, ItemCardOrganism.lua renderBody, ItemCard.lua _pointer and getZoneDockElements. Sim: watch_card_sim (35 checks, pass Dec 6). Not yet: with ZeD setup's Simple watch on, the card still draws the art face (the plain face is drawn by the worn watch's panel only). For QA: a found watch ringing on the floor or in a bag, open its card, press Alarm: the ring stops; Set, the hour keys, Set again; the light; a worn watch's card the same, and the belt watch unchanged; 220 and 480 cards; 1080p and 4K; the controller's A on each key.
298. **List columns: the player picks them (the director, Dec 6 2026).** **DONE (Dec 6 2026): passed QA (same report), after the listSort fix 729017b18. L3 keeps an unticked Category on purpose: its sort still shows as headings.** "Can we add a setting in the Z drop-down menu, and for the controller, the Z wheel, to pick the column choices ... just check boxes in that menu. The three options are category, condition, and weight. and the collapse in that order if it doesn't fit. the same way it does now." Three settings, all ticked by default (listColCat, listColCond, listColWt; Settings.lua ZeD.Settings.listCol / setListCol, saved at once). Where: the window menu of the Character and World windows gets a List columns submenu of three check items (Category, Status, Weight: the list's own heading words, so condition reads Status); the Z wheel gets a List columns slice after UI scale with three slices that flip, In use on the shown ones; ZeD setup > Windows has one row of three check boxes (Defaults ticks them all). An unticked column takes no room and never shows, and its room goes to the others (Category off: Status shows where Category stood in the usual 372 list); a ticked one still folds when narrow exactly as before (Status first, then Category; Weight never folds for width). A Weight sort with Weight unticked sorts as Name (the grid keeps it); L3 steps past unticked Status and Weight; an open stack's rows keep their condition in the Category spot only while Status is ticked. InventoryRenderer.lua renderItemList's column block, listSort, padSort; ZeD_WindowMenu.lua; ZeD_DpadWheels.lua Z.listColsWheel; ZeD_MainMenuOptionGroups.lua G.MERGED.listCols; the name and help in all 28 languages. Sim: list_cols_298_sim (47 checks, pass Dec 6). For QA: in each window untick each column in turn from the window menu and from the Z wheel and check the list, the heading and the sort; Category off at 372 shows Status; all off shows the name alone; a narrow list still folds Status, then Category; ZeD setup's row matches the menu after each change and Defaults ticks all three; 1080p and 4K; the Loot list too.

299. **The occupation and traits screen, option B (Ache's request; Ache picked B Dec 5 2026, the director: "build it, and this is a freeze", Dec 6).** **built (Dec 6 2026, Build); passed in the game (QA, cbbaf1a4f); QA's three fixed (Dec 6, Build, 87f1a687b, b42bf8a63) and passed (QA, 4d6a38520).** QA's three: the card keeps the last occupation or trait while the pointer or the pad is in the card's frame (the card, the skills, a gap in the chosen traits), so a long card is read to its end, and goes back to the chosen occupation off the panes; Random and a build scroll the chosen occupation into sight (the pad comes back to it too); "from <occupation>" goes under the trait's name, the row taller, when the two don't fit on one line ("from Fitness In..." at 1280x800). QA's recheck (b6af2446e): 2 and 3 pass; 1 only partly, so the card now keeps its trait anywhere in the window with the mouse (the gap between the lists and the card had dropped it), and on the pad LB / RB scroll the card from wherever the controller is (RB Scroll in the footer only when the card runs over). traits_b_sim 84 checks. Not done: a respawn run. The last feature before the next Unstable (1.0.23); only QA fixes after it. Top: three equal lists, the occupations (buckle, name, cost), Positive (n) and Negative (n), each heading staying put over its list. Bottom: one framed card in three panes. The card shows what the occupation or trait under the pointer (or the controller) does, else the chosen occupation: its picture, name and Cost, the description laid out (the lines the game adds for the skill boosts and the free traits come out of the text; a line ending in a colon is a heading; a line starting with a number puts it in a column, as the mockup's Foraging Bonuses), and the boosts under the game's Major Skills; an occupation looked at but not chosen also lists the traits it gives. It replaces the help band; a new subject starts at its top. Starting skills: level, skill, XP boost, the ten-cell bar at the right. The chosen traits: Free (the occupation's marked "from Lumberjack", new word in all 28 languages), Positive, Negative; a click gives one back, a free one gives nothing. Overspent, the footer line says why Next waits. Controller: the six panes are a grid, down past a list to the pane under it, up back to where it was, left and right along a row, down past a bottom pane to the band; the card is one stop the pad scroll reads; skills and free traits are stops with no A. ZeD_MainMenuTraits.lua; traits_b_sim (64 checks); every sim clean but the usual four. For QA: new game, 4K and 1280x800, mouse and pad: pick occupations and take and give back traits; the card follows the pointer and the pad; a long occupation scrolls in the card; Random, Reset traits, Builds; overspent; Next and Back; a mod occupation with no buckle; the three themes.
300. **Support for bek's Atmospheric Looting (Workshop 3849562887, mod id Atmospheric_Looting_by_bek; the director, Dec 6 2026: "add support for this mod"). For 1.0.24, after the 1.0.23 upload (the freeze).** The mod hides a container's things until the character searches it (its own timed action and sounds; per-item reveal as a sandbox choice), in the game's pages only (it wraps ISInventoryPane refreshContainer / rendericons / renderdetails, ISInventoryPage, the loot window handlers), so in ZeD's windows everything shows. It has a public AL_bek_2026.SearchAPI (isEnabled, canShowItem, canTakeAll, isSearching, canStart, start, remainingStackCount, revision), so the support follows ModSupport/ImmersiveSearching.lua through ZeD's general hooks: the strip's "?" chip, ContainerGates for the lists, ContainerControls for Search and the moves. Sizing (Dec 6): build half a day to a day, test half a day in the game with the mod (both reveal modes, mouse and pad, its Y key); speed: one check per thing per list refresh, kept until revision() changes. Posted Dec 2, updated Dec 4, so it may move under us: check its version before building. Built Dec 7 against 1.0.152 (updated that day; its per-item reveal is now always off, so a gated list shows nothing): ModSupport/AtmosphericLooting.lua. The strip's "?" chip (now shared in StripDecorators.questionChip, Immersive Searching uses it too), the gate (nothing listed, Not searched, the moves left out while canTakeAll says no, things may still go in), Search in the band (SearchAPI.start, no page, so the mod's page lock doesn't hold back the next), waiting and the bar from its action, and its key: as it goes down ZeD puts the game's hidden loot page on the World window's container, so the key searches what you see. The mod's answer is kept: searched until revision() changes, not searched for 300 ms. Sim atmospheric_looting_sim (29 checks). Left for the game: both windows, mouse and pad, its key, its world prompt, a bag picked up unsearched, the game's loot window not popping up when a search starts. QA in game Dec 7 (atmospheric_looting_4k): all passed but one, two Search buttons in the band (ZeD's and the mod's own handler copied in as any mod's page button). Fixed: ContainerControls.leaveOut(handler Type), new, and the support leaves out AL_bek_2026_Search and AL_bek_2026_SearchFloor (sim 31 checks).
301. **Support for You Are Here: The 1993 Atlas (Workshop 3833987918, mod id YouAreHere1993, by JGUAR, 0.3.5, work in progress, single player; the director, Dec 6 2026). For 1.0.24, after the 1.0.23 upload (the freeze).** The mod draws the map in pencil as you walk with paper and a pen (an image pyramid layer, pencil lettering, its own visited shader), printed maps read join it in the game's look, and with the world map off a Hand-Drawn Map item is the map. It hooks the game's map only: MapUtils.overlayPaper (the pencil layer, for mapUI.Type ISWorldMap or its own map item), ISWorldMap prerender / restoreSettings / setIsometric / onConfirmForget, ISMap prerender / update, ISWorldMapSymbols.prerenderMap (an ink layer), MapUtils.revealKnownArea, LootMaps.Init for its item, the map key. ZeD's Maps tab builds its own UIWorldMap and restyles it (MapsSurvey), so in ZeD the pencil map doesn't show. No public API, but its pieces are reachable: YouAreHere.isRunning, YouAreHere.Printed, YouAreHere.DrawnMap, the ledger in global mod data. Sizing (Dec 6): build 1 to 2 days (the pencil layer and lettering on ZeD's map with ZeD's restyle off while it runs, the printed overlay, no tilt, Forget, its map item in ZeD's paper map, the map key with the world map off), test about a day in the game (walk with and without a pen, read a map, world map off, Forget, mouse and pad); speed: the game draws the pencil layer, as without ZeD. It is a work in progress (updated Nov 18): check its version before building; a small hook from its author would make it sturdier. Built Dec 7 against 0.3.5 (still the Workshop's): ModSupport/YouAreHere.lua plus a small pencil hook in MapsTab.lua. While the mod runs, ZeD's map is its pencil sketch: the game's map setup runs on ZeD's map with ZeD's map standing in for the game's (its Type is ISWorldMap for that setup only), so the mod draws the sketch itself; Survey's colours and printed marks, Color and Paper, the style choice and its band stay off (they would show ground not explored); street names from zoom 15; the key says what the map is. The hand-drawn map opens in ZeD's paper map window (the mod's own setup draws it), on the character at zoom 18, and the mod's map key puts it away (a .wrap with close()); when ZeD puts it away the mod lets go of it (MapsTabExt mapGone, new). ZeD's map is top-down already and has no Forget. Left out: the printed areas over the sketch (each is a whole extra map panel on top, and the engine would draw ZeD's own marks under them): read maps' areas show in pencil. Sim youarehere_sim (46 checks). Left for the game: walk with and without paper and a pen, the sketch in the drawer and unfolded, read a map, the world map off (the M key draws, opens and puts away the hand-drawn map), mouse and pad, the map's speed.
302. **Support for The Coroner: Autopsy (Workshop 3838129476, mod id thecoroner, by Amenophis, 1.0.11; the director, Dec 6 2026). For 1.0.25.** Autopsies on a table (an examination window on a 3D body, a surgery minigame, a field guide: its own ISPanels, mouse only), thermometers, morgue drawers, organs as food. With ZeD: its item details and 3D body picture go on the game's tooltips (ISToolTipInv.render, TCA_ItemTooltip / TCA_CorpsePreview), which ZeD doesn't have, so they show nowhere; its windows open in the game's look. Two levels sized Dec 6: the basics (its details and picture on ZeD's item cards, its menus and windows checked alongside ZeD; build about a day, test half a day to a day) or the full job (also its three windows as ZeD windows with the pad; about a week to build, two days to test, a mockup first). **The director picked the full job (Dec 8 2026: “The full job”).** Mockup first, shown to him before any code. Mockup v1 (`ZeDUI/mockups/zed_coroner_v1.html`, Dec 8) passed: "Build it as shown".
    - Plan (Build, Dec 8, from the mod's code): one file, `ModSupport/TheCoroner.lua`, the DJ booth's way. The mod's two panels (TCA_ExamUI, TCA_AutopsyUI) stay the ones doing the work: its timed actions open them, read `finished` and `collectResult`, and close them, untouched. ZeD wraps the class methods: after `initialise` it lays the window out in ZeD units (title bar, body view, tabs and list, timeline, help band, foot) and sets the fields the mod's hit tests read (viewX/Y/W/H, notes, barX1/X2/Y), so the mod's mouse rules, its 3D body and its markers keep working on the new layout; the mod's buttons and combo stay as hidden children whose handlers ZeD's keycaps call. ZeD draws the frame and words with its own parts. The pad: a stand-in pointer (the panels' getMouseX/Y read it while the pad drives), so every rule (hold, pull, cut speed, tremor) is the mod's own. Decided at open: safe mode (windows) gives the mod's own window back on the next open. Item lines (TCA.ItemTooltip.getItemLines) and the corpse picture (TCA.CorpsePreview) go on ZeD's item card. Sim: `tools/qa/coroner_sim.lua`.
    - **Built Dec 8 (Build), against 1.0.11.** `ModSupport/TheCoroner.lua`. Examination: title bar with close box, the body view (the mod's 3D body, livor and markers in the accent, grey once done, danger with no thermometer, no pulse), tabs Findings / Wounds / Cheat sheet with counts over a framed list (the mod's scroll), the cause of death as a pop-up and Conclude on Wounds, the timeline (ZeD's track and handles, the mod's ticks and words), a help band (the test's name and its result or hint; no hover tooltip), Close and Conclude (dim while the range is too wide) with "n of m tests done". Autopsy: title bar and close box, a strip of the five steps, the view (all the mod's drawing), the facts two to a row (the tool's line in the warning color when it is a poor one), mistakes as a danger note in the view with no flash, the report as a ZeD card, the organ card with status squares, Stop / Finish with "Progress is kept". Both sized to the screen (1024x576 up to 4K), centered, Escape closes. Pad: the window takes it as it opens; examination: the D-pad walks the markers, the timeline, the cause and the keycaps; A held is the mod's press on the marker (a pull follows the stick), on the timeline left / right or the stick move a handle and A swaps handles, B closes, X concludes, Y walks the tabs; autopsy: the stick moves the tool (a full push past the clean-cut speed, a light one steady), A is the mouse button, X takes the tool to where the step starts, the D-pad nudges, B stops. Item cards: a "The Coroner" section with the mod's lines (a facts row for "Label: value", else words with a status square; infection a hollow one) and a carried corpse turning in a well in the card (the mod's option still decides; hidden while scrolled part way out). Safe mode (windows) gives the mod's own windows back. 32 new words (EN; the other languages show English). Sim coroner_sim (168 checks, mutation-tested); guards pass; every sim clean but the usual four. For QA, with the mod: an examination (every test by mouse and pad, the thermometer missing, a pull, the timeline, the cause on Wounds, Conclude, the cheat sheet), an autopsy through every step by mouse and pad (tremor, a poor tool, a missing tool, the report), stop and come back, organs and a beta blocker and a carried corpse on the item card, 4K and 1280x800, the three themes.
    - QA in game Dec 8 (cr2, ad7e5f63d, `qa/regression/2026-12-08_coroner_302.md`): 56 of 56 checks passed at 4K and 1280x800; five fixed (Build, Dec 8): 1 the mod's labels asked with stand-ins for their values (asked with none, the game logged "Missing arguments" nine times); 2 the pad's prompts in both help bands drawn in the help line's face (drawGlyphPrompts takes a font now; the footers' micro face was about 5 px at 1280x800); 3 the corpse picture sits on the card's holder after the card (the card draws its body after its own children, so it covered the picture, nearly black), its well solid and no taller than the card's view (at 1280x800 a full one never fitted); 4 the organ card kept inside the autopsy window, the window's edge drawn under it; 5 each facts column measures its own labels ("Skin pulled back" was cut). coroner_sim 184 checks. For QA's rerun: also a corpse's card from the Equipment tab.
    - QA round 2 (923435861): all five hold at 4K and 1280x800 (65 of 65, no warnings), the corpse picture bright from the inventory and the Equipment tab. New from fix 2: the larger prompt words left the autopsy's step words cut with "...". Fixed (Build, Dec 8): the autopsy's help band is two lines tall and its words wrap (the help band wraps whenever it is tall enough; the examination's stays one line). coroner_sim 192 checks.
    - QA round 3 (9541dc4b3): the words hold, but the pad's glyphs grew with the two-line band (about 64 px at 4K, blocky). And once, at 1280x800, the cut's second leg never started (200 tries of X then A). Fixed (Build, Dec 8): the prompts are drawn one line tall, centred, in every band (C.promptH, the exam's height). X lets go of a held cut first, then jumps to the start without the jump reading as hand speed (the mod's tremor grows with speed). A within twice the start ring takes the blade to the start, the cut's start only. coroner_sim 202 checks.
    - QA round 4 (14b7ef4e0): 65 of 65 at 4K and 1280x800. QA found that on an organ's attachment cut the mod stops cutting, with no word, once the blade runs more than its step (ATTACH_MAX_STEP x g) ahead of the cut; the mouse feels it, the stick did not. Fixed Dec 8 (Build): during an attachment cut the stick holds the tool to three quarters of that step ahead of the cut, along the line only (Y.holdAtCut). Sim coroner_sim section 13 (207 checks, mutation-tested).
303. **The game's mod options, organized (the director, Dec 6 2026). For 1.0.24.** **Built Dec 7 (Build): layout 2 with fitting on, as the director picked ("Layout 2 is awesome. Fitting switch on."). In the Options window Mods is a heading in the page list (its mods counted, no page of its own) with each mod that has settings under it as a page of its own: its name, how many settings, the accent dot when one changed since the window opened. ZeD's own section is left out (ZeD setup has it) and so is a mod with nothing to set; with no mod matched, Mods stays one page as before. On a mod's page the band has Defaults (that mod only; dim when it is at its defaults): the game keeps no default for a mod's setting, so each option's value is noted the first time ZeD sees it before the game reads ModOptions.ini; keys and options the mod turned off are left alone, and the put-back waits for Apply like any change. LB and RB walk the mods (the heading passed over). Fitting: a drop-down of 2 to 4 choices is drawn as radio buttons (still a drop-down when they do not fit the row). Find still searches every mod. Left out for now: two-column tick runs, shared button rows, slider end labels (more drawing code for less gain; the radio buttons cover 143 of the 190 drop-downs in the survey). Better Mod Experience's folds are not needed on a mod's own page. Code: G.splitMods (ZeD_MainMenuOptionGroups.lua), ZeD_MMOptions:pages / modPages / drawPages / joyBumper / modDefaults (ZeD_MainMenuOptions.lua). Sim: mod_pages_sim (48 checks, mutation-tested). For QA: Options > Mods with several mods that have settings (Auto All's 91 too), the radio buttons, a mod's Defaults then Apply then reopen, LB/RB, Find, Better Mod Experience on.** Was: **explore first.** (Version numbers corrected Dec 6: 1.0.22 went to Unstable Dec 5, so the frozen build is 1.0.23; the director's "0.22 / 0.23 / 0.24" meant 1.0.23 / 1.0.24 / 1.0.25.) The director: "Not the GUI setup and options. I'm talking about the options that appear in the game's own mod options. The big, long list of drop-downs. There's got to be a better way to organize it and use other parts and pieces of UI." ZeD's Options window reads vanilla's Mods page (PZAPI.ModOptions) and draws its rows; this is about how that page is organized and which controls each option gets.
    - Survey (Dec 6, static read of the director's 763 subscriptions): 137 mods put options on the page; median 3 each, Auto All has 91. Kinds: tick boxes 458, sliders 204, drop-downs 190 (92 with 2 choices, 51 with 3 or 4), keys 79, buttons 35, colors 33, titles 124, descriptions 128. So most drop-downs hide only 2 to 4 choices.
    - Mockup v1 (Dec 6): `ZeDUI/mockups/zed_mod_options_v1.html` (built from `zed_mod_options_v1.src.html` with the survey data inlined; 16 real mods, 291 settings), published privately at https://claude.ai/artifact/2Sc5FcUMXtnBMnZUyXBUh6. Three layouts: 1 today's one long page, 2 each mod in the page list (default), 3 each mod folded. A switch for fitting controls: 2 to 4 short choices become radio buttons, runs of 4+ tick boxes go in two columns, sliders get end labels, button runs share a row, descriptions become dim lines. Per-mod Defaults, Find across mods, LB/RB walk the mods on a pad. Waiting on the director's pick.
304. **ZeD's Workshop window lists nothing on 42.23 (found Dec 7 2026 by Quick Loot's upload). For 1.0.25.** **Fixed Dec 8 (Build):** 42.23 refuses SteamWorkshopItem's constructor to mods, and getSteamWorkshopStagedItems builds one per Workshop folder, so the call from ZeD threw a SecurityException (the error count went to 1) and nobody could upload from ZeD's window. The list now comes from the game's own uploader, which the main menu builds hidden in Steam mode: its first page's aboutToShow lists the folders and keeps each item on its listbox row (the way ZeD reads saves through the game's Load screen). 42.22 still asks directly; the call is in ZeD.Compat.REFUSED_4223 so 42.23 never tries it. Everything ZeD does with an item after that (fields, preview, validate, create, submit) is not refused (jar scan: only <init> calls disallowModCallers). Code: stagedItems (ZeD_MainMenuWorkshop.lua). Sim: workshop_staged_sim (17 checks, mutation-tested). For QA: main menu > Workshop on 42.23 in Steam mode with folders in Zomboid/Workshop: the folders listed, one picked and its fields filled, the error count stays 0 (no upload). **QA PASS Dec 8 (8/8, 42.23 RC2 in Steam mode, ZeDUI/qa/regression/2026-12-08_ws304.md):** all 9 Workshop folders listed through the game's page; Dishes picked filled title, description, tags and preview; error count 0.
305. **DONE: QA passed it in game Dec 9 at 4K and 1280x800 (89a2f1418: the hellscape worst frames within Columns', the Nearby check 84 of 84 with the regroup step).** **Nearby loot as one list, a setting (the director, Dec 8 2026: "let's come up with a way to do our own proximity inventory, but do it as a setting built into our mod, and you can choose between columned containers or proximity inventory, area inventory"; asked for as Proximity Inventory support). For 1.0.25.** Mockup v1 (`ZeDUI/mockups/nearby_loot_v1.html`) approved Dec 8: "Yes, as shown." **Built Dec 8 (Build):** ZeD setup, Windows: Nearby loot, Columns (the default, as before) or One list (off in Lite, the row hidden there). With One list a round box (two rings round a dot, drawn in pixel dots) tops the World window's strip in row 1 and the Floor moves down into the list; the window opens on it and comes back to it when the picked container goes out of reach; a turn never leaves it. Its list is everything in every unlocked container in reach, grouped as any list, with a From column where Category stands (a place's name, "2 places" for a stack from two); the heading reads "Nearby: N places"; it is always a list, never a grid. Taking (a drag out, double-click, pad X on a row, the card's Grab, the band's Take all and marked Take, X on the round box) goes place by place nearest first: the game's walk and transfers for the first place now, each next place when the queue reaches it (ZeD_NearbyNext). A drop onto the list or the round box goes into the container the player faces, else the first unlocked one, else the floor. No columns while it is on: Ctrl-click and hold A show a container alone. Code: NearbyLoot.lua (new: the stand-in container at win._containers[0], which ipairs and # never see), ZeD_WorldWindow.lua, InventoryRenderer.lua, ContainerControls.lua, Settings.lua, ZeD_MainMenuOptionGroups.lua. Sim: nearby_loot_sim (50 checks). For QA: 4K and 1280x800, a kitchen with counters, a crate and a floor pile: switch to One list, the round box, From, a stack from two places, Take all walking place to place, a drag out and a drop in, the pad (row 1, X, rows' X), switching back to Columns; a hellscape run for the worst frames with the one list open.
    - QA in game Dec 8 (b3fca9ff7, `qa/regression/2026-12-08_nearby_305.md`): 78 of 79 at 4K, 75 of 79 at 1280x800, no Lua errors; the setting, the round box, From, Take all place by place, every way to take, Stop, drops and the pad all work. Three fixed (Build, Dec 8): 1 From folded away by width at 1280x800: it never folds now, it narrows (at least 48 units, its words cut) and Status gives way (InventoryRenderer.lua); 2 once A on the round box landed on row 2, the stops still the last container's rows: the landing waits until the list is drawn as the one list (ZeD_WorldWindow.lua); 3 in the worst hellscape (about 200 places, 3,100 things) the worst frames doubled (162 ms against 87 standing at 4K) from the once-a-second refill: the things are refilled only when a place gains or loses one or a place comes into reach or leaves it; the beat only puts the places in nearest-first order again (NearbyLoot.lua; also a place come into reach no longer refills a second time on the next frame). nearby_loot_sim 54 checks. QA's note 4 (One list turned on mid-game keeps the window on the container it showed) stays as it is. For QA's rerun: From at 1280x800, A on the round box from another container several times, the hellscape worst frames standing and walking against Columns.
    - QA Dec 8, one more (`hell_deck_nb_onelist.png`): at 1280x800 with 192 places the heading read "Nearby: 192 pl...". Fixed (Build, Dec 9): where the heading's name would be cut short, a place with a shorter name shows that one, the one list's "192 places" (its round box and the window's title say Nearby); a name with none is cut short as before (InventoryRenderer.lua headName, ZeD_WorldWindow.lua, NearbyLoot.lua). For QA's rerun: the heading at 1280x800 in the hellscape.
    - QA round 2 Dec 9 (`qa/regression/2026-12-09_nearby_305_round2.md`, 49ea55f25): From at 1280x800, A on the round box (five more rounds, both sizes) and every other check pass. One left: standing in the hellscape the one list had a 150 to 177 ms frame every 3 s (Columns 51 to 74), the list's timed rebuild over 3,624 things in 95 places. Fixed (Build, Dec 9): the one list has no timed rebuild; it rebuilds when Nearby loot refills its things (a place gains or loses one, or comes into reach or leaves it) and on what the player chooses; its rows' words still refresh every quarter second (InventoryRenderer.lua itemModel). For QA: the hellscape standing worst frames again, one list against Columns, both sizes.
    - QA round 3 Dec 9 at 4K (`qa/regression/2026-12-09_hell_nearby_r3_4k.md`): worse, a 153 to 207 ms frame every half second standing. QA's read was right: each read of the containers (about twice a second) called NearbyLoot.entry, which refilled the things every time, and with the model now keyed on the things' table each read was a full rebuild (the 3 s beat had hidden it). Fixed (Build, Dec 9): a read refills only when tick sees a change (a place gains or loses a thing, or comes into reach or leaves it) (NearbyLoot.lua entry). nearby_loot_sim 58 checks (the new ones fail on the old entry). For QA: the hellscape standing and walking worst frames, one list against Columns, both sizes.
306. **DONE: QA passed all four in game Dec 9 at 4K and 1280x800 (89a2f1418, 1e39c220a; the mod key and a mouse bind acting in play not checked).** **Ache's four bugs from the Unstable testing thread (Dec 9 2026). For 1.0.25 (the director: "Yes, for 1.0.25").** **Built Dec 9 (Build): QA checks next.** (a) A mouse button (middle, side) would not bind in Options, Controls or a mod's key: the key catcher took only the game's extra mouse events, which did not reach it; it now also reads buttons 2 to 7 itself each frame while it waits, as they go down (a button already held when the wait began counts only once pressed again) (ZeD_MainMenuOptions.lua ZeD_MMKeyCatcher). (b) The wheel over the container strip only slid the list: as in the game's own loot and inventory windows it now shows the next (down) or the last (up) container, past locked ones, the list slid to keep it in sight, round from the last to the first only after a 750 ms pause; on the Loot tab with one container on show; with columns open or on another tab it slides the list as before (ZeD_WorldWindow.wheelContainer, ZeD_CharacterWindow.wheelContainer for the bag column). (c) The right-click menu closed as soon as the player moved, so it could not be used while walking: punch list 220's walk-off rule (2 tiles) now closes only a menu the pad is working; a mouse menu stays up while walking, as the game's own, and a click elsewhere or Escape shuts it (ZeD_ContextMenu.lua, ZeD_ContextList.lua). (d) Ache's picture (Steam screenshot 3853439415): the World window's loot side rolled up and the Maps side open, with an empty dark band right of the tabs. Not reproduced here (the game was busy); guarded: while a side is rolled the window is never wider than its drawer and tabs (ZeD_WorldWindow.lua layout at rest). Ache's other two posts get answers, no code: Proximity Inventory is Nearby loot (305); ZeD has no mini-map by design. Ache's request to keep the window's buttons in fixed places waits for after the week off (a mockup first). Guards pass; every sim clean but the usual four. For QA, 4K and 1280x800: bind the middle and a side button in Controls and in a mod's key (and check the bound action works in game); the wheel over the World strip and the Character bag column (forward, back, the end stop, the wrap after a pause, a locked container skipped, columns open: it slides); right-click a crate and walk away with the mouse (stays; a click elsewhere shuts it) and with the pad (walking 2 tiles shuts it); try to reproduce (d): roll the loot side with Maps open, close the loot, open Maps again, switch tabs, no empty band.
    - QA Dec 9 (d721c534b): (a) and (b) pass at both sizes (the mod key not checked: no mod key on the save); (c) the strip menu passes; the list menu failed one: a click elsewhere did not shut a mouse list, so with walk-off now for the pad only it stayed up (220's stuck menu again). The list covers the screen, so the game never tells it of a press outside, and a press on a window over it never reaches it. Fixed (Build, Dec 9): ZeD's own press listener (ZeD_MouseTick) shuts an open list on any press off its boxes, the first 150 ms after it opens let be (ZeD_ContextList.onAnyPress). (d) no band in the two rolled states measured; QA reruns it switching tabs while rolled.
    - QA round 2 Dec 9 (7e6584450, p306c2_check.lua): the crate's list menu passes at both sizes (a press on the world, on a window, a right press elsewhere shut it; the opening press and a row press leave it). (d) passes: 11 rolled states with tab switches, normal and widened, both sizes, no band; Ache's band not reproduced, the guard holds. One gap: the window box's menu (ZeD_WindowMenu, built on the list) has its own :open and never joined the listener. Fixed (Build, Dec 9): both opens go through ZeD_ContextList:_noteShown; a press on the window's own box is left to the menu (ZeD_WindowMenu:keepsPress), or the box would pull it down again.
307. **DONE: QA passed it on 42.23 RC3 at 4K and 1280x800 Dec 9 (the mod on 30/30, off 19/19; report ZeDUI/qa/regression/2026-12-09_308_rc3.md).** **B42 Comfortable Drying Rack Handling gets its racks (Dec 9 2026, a Workshop player, REDDLINE; Hermit: "Build the rack fix for 1.0.25").** The mod (Workshop 3800366689, mod id B42CDRH, read from its 1.6 code) brings its own window for the game's seven plant and leather drying racks by wrapping ISEntityUI.OpenWindow. ZeD wraps the same open and draws racks in its Craft tab, so with both on ZeD's view won either way and the mod did nothing. **Built (Build, Dec 9):** with the mod on, ZeD leaves the racks it names (B42CDRH.capacity) to it: Stations.classify calls them nothing, so the Craft tab's station list skips them and ZeD's open hook hands the open on to the mod. Benches, ovens and other machines stay ZeD's (ModSupport/ComfortableDryingRack.lua; drying_rack_mod_sim 12 checks, two fail on the old Stations.lua). For QA, with the mod (steamcmd anonymous) at 4K and 1280x800: right-click a herb rack and a leather rack, the mod's window opens (not ZeD's Craft tab); hang, take and Take all work; the Craft tab's station list no longer shows the racks; a bench and an oven still open in ZeD; the pad's A on a rack opens the mod's window; no Lua errors. Without the mod: racks open in ZeD as before.
308. **DONE: QA passed all of it on RC3 at 4K and 1280x800 Dec 9 (9af691fcc; report ZeDUI/qa/regression/2026-12-09_308_rc3.md). Fixes after the first build, each from QA in game: the button switched off before it is taken away (e93f2d706); the save list flag and the pictures table apart, and the call stops quietly after a reload (51a3a6e26, ddb580095); a save's Choose mods by the game's own panel (f7101c89d); SandboxOptions made by ZeD again, RC3 allows its constructor (9af691fcc).** **42.23 RC3: no save loads with ZeD on (Dec 9 2026, QA).** Steam put the Pre-Release on 42.23.0-RC3 at 18:24. RC3 refuses 22 save calls (getSaveDirectory, getSaveInfo, createWorld, checkSaveFolderExists, manipulateSavefile, deleteSave and more) when ANY function from a mod file is on the Lua stack (LuaManager.disallowedModFrame walks the whole stack; RC2 looked only at the nearest). ZeD stood in for MainScreen:instantiate, so the game's own instantiate failed under it, the menu broke and no save loaded; and every way ZeD starts the game's own menu functions (Continue, Load's Play, New game, Next on the setup screens, a question's answer, the Load screen's list and changes) would fail the same way. The only way past the check is a Java call marked to allow mods (getMyDocumentFolder, quit, SandboxOptions, a key file save): none for saves. **Built (Build, Dec 9):** the game runs its own functions. ZeD_GameCall.lua puts a game button in the interface list with its update set to the game's own ISButton.forceClick and its onclick to the game's function: the engine calls update straight from Java, so only the game's code is on the stack; a child of the button, updated right after it, takes it away and calls back (one run each, sound off). ZeD no longer replaces instantiate (it attaches on the game's OnMainMenuEnter / OnGameStart, after the game's own handler). Routed: the menu items (Continue and the rest, safe mode too), a save's Play (LoadGameScreen.clickPlay on a stand-in list), New game, Next on world, sandbox, spawn, traits and looks, a question's Yes (question and rich kinds), a save's mod list accept, and the Load screen's list read, delete, rename, player pick and folder (now a moment later, with a call back; the Load list and Continue card draw again when the read is in). Before 42.23 everything runs at once as before. gamecall_sim 39 checks; respawn_sim and ljh_menu_fixes_sim fitted. Not routed: Mod reset's listing of Zomboid/Lua (listFilesInZomboidLuaDirectory, now refused: Reset finds only the files a mod names). For QA on RC3 at 4K and 1280x800: the menu comes up; Continue loads; Load lists the saves with pictures, plays one, renames, picks a player, deletes a throwaway; New game through world, sandbox, spawn, traits and looks starts a world; a save's Choose mods accept; an old save's question (Continue's check); safe mode's own menu Continue; no "is not available to mods" in console.txt. Then on 42.22 if the game can be put back: the same, all at once as before.
309. **QA passed it on RC4, Steam on, Dec 10 (report ZeDUI/qa/regression/2026-12-10_host_steam_on.md; not RC3, the pad, 1280x800, a second player or the Workshop copy on a server). The error it found on the server's mods page fixed, not run in game.** **Ache's hosting report (Workshop, Dec 10 2026): "Can't host a game with this mod enabled".** The Host screen and the server settings called the game's own functions with ZeD on the stack. 42.23 up to RC3 refuses the saved world and the settings files to mods there (checkSaveFolderExists, getServerSavedWorldVersion, ServerSettings.saveFiles / loadFiles), so Host a game did nothing. RC4 took that refusal out of the jar, so on RC4 the cause would be something else. Now all of it goes through ZeD.GameCall (ZeD_MainMenu `A.host`, ZeD_MainMenuHost, ZeD_MainMenuServer; gamecall_sim HOST). QA: host a game start to finish on the current build, Steam on, a new server name and an old one; edit settings, save, Back.
310. **DONE: QA passed it on RC4 at 4K and 1280x800 Dec 10, on main (report there: ZeDUI/qa/regression/2026-12-10_punches_310_312.md).** **The Host screen says when the picked server does not have ZeD-GUI on (Hermit, Dec 10 2026: "Yes" to QA, then "it looks good ... Fix it." to mockup ZeDUI/mockups/zed_host_warning_v1.png).** One line with a warning square under the server settings choice, 28 languages; also for a server with no files yet. Read from the server's .ini as the screen opens and as the choice changes, never written. Nothing shows where the game refuses the file (42.23 before RC4). ZeD_MainMenuHost `zedOffNote`; gamecall_sim NOTE.
311. **DONE: QA passed it on RC4 at 4K Dec 10, on main, with 13 recipe mods and with none (same report; its Crafting answers stuck, fixed under 312). One slow frame a second with 3,576 recipes was left; 9f90a5b83 is the fix, in 1.2 (Dec 17), not measured in the game yet.** **Crafting drops to 1 fps (a Workshop report by REDDLINE, Dec 10 2026; Hermit: "Yes, fix it."; not confirmed as that player's cause).** The Crafting and Building tabs had the game check every recipe in one frame, every 1.2 s at a bench or while the items around change; a check slower than that (many mods, a full floor) started again on the next frame, for good. And one recipe the game fails on lost every recipe its answer. Now at most about 4 ms a frame is spent asking, the next check counted from the end of the last, and a failing recipe is left out after two tries. The list can take a moment to fill in with a very large mod list. CraftingCore `CC.logicScan`; craft_rows_perf_sim SLOW and BAD.
312. **DONE: QA passed what it could reach on RC4 at 4K Dec 10, on main (same report, which lists what was not checked).** **QA's notes from the moving picture shoot (Dec 10 2026).** Each with a sim that fails on the code before it.
    - Crafting and Building: with Show: Ready, a press on Craft or Build emptied the list of every other recipe (the rows were dropped with the game's answers on them). And 311's own fault: in Crafting an answer never changed until the bench did, as the game's HandcraftLogic never forgets one; a new logic is made for each asking (read from the jar, not seen in game). `CraftingCore.lua`; ready_after_start_sim, craft_rows_perf_sim. The use count (x1) goes up as each is finished, not at the press.
    - Cooking: an ingredient leaves the list once it is in the dish; after Make it read "Not in reach" and "4 / 2". ck_fixes_sim IN. A dish is saved before Make now, its list being empty after.
    - Maps: a note under the pointer is drawn the size it will be written; the note box keeps its words over Unfold and Fold. All five inks are drawn light on the dark Survey map, and on the toolbar's swatches there (Hermit, Dec 10: "Yes, all 5"); the marks keep the game's colors in the save, on the other maps and for other players. `MapNotes.lua` lighten; map_dark_inks_sim.
    - Foraging: a find is listed once, and leaves the list once taken. Tabs: a tab's name goes when it is clicked. Furniture: the facing chosen on the tab lasts until the piece is placed.
    - Television: the game's static (<bzzt> and its kin) shows as it does over the set. Lines come scrambled on 200, 201, 204 and radio 93.2, 98.0, 101.2 once the character has been north of y 3550, for good: the game's own rule.
    - Inventory: a picked thing that is gone drops out of the count. Animals: zones that touch each list their animals, two zones of one name no longer share a count, each breed has its picture's color. License photo: follows hair and beard changed with no event from the game.
    - Fires: an ID card, or anything else in a name (a passport, a press pass), goes last in Light with and is never taken by Light or All fuel, as a map or a skill book already was; its own button still burns it. `ObjectCardFire.lua` keptTinder; oc_fire_sim.
    - World window: a container the player locks leaves the list at once, as in the game (the one faced, the first in reach or the ground shows); its column shuts too. `ZeD_WorldWindow.lua`; world_refresh_sim LOCK.
    - Half cards: the line of game world under "Ready to try 000" (and under any card's wrapped foot line) is gone. `ObjectCards.lua` footStripH; oc_track_half_sim.
    - Animal tracks: a print on the ground shows large in its box and in the header, on gray, as the game's window has it; it was the whole tile, black on black. `ObjectCardTrack.lua`, `ObjectCards.lua` drawHeader; oc_track_half_sim.
    - Crafting and Building: a slot that takes rag, twine or rope is named for what is in reach (Rope, not Rag) and, with whole things like rope, asks for the whole amount (12/4, not 12/1), as the game does. `CraftingCore.lua` slotNeed; cb_craft_fixes_sim.
    - Washer: on house water the tub is dry but while a wash runs; the water meter still reads. `ObjectCardLaundry.lua`; oc_laundry_sim.
    - Left as they are: the furniture label (ZeD's, put beside the tile on purpose) and the doll at the default height (it scrolls by design since Oct 30). Both are Hermit's to call.
    - Medical check: pointing at a hurt part of another player's figure listed its wounds twice; the summary stays there now, as the list below names the part. `ObjectCardMedic.lua`.
313. **Reopened Dec 11 2026 for the icon Hermit meant, and fixed the same day. In 1.1.2 (Dec 11) and 1.2 (Dec 17).** Hermit: "That was the context menu icon I was flagging from before when I asked for an audit." A white icon like a male sign on the game's DBG rows ("DBG : is vehicle"; QA Run B: "DBG: ISVehicleMechanics.cheat=true" on the Vehicle tab's part menu). The audit took the admin Tools row's beetle for it. Those rows are added with no icon and ZeD's name map gives them none in a test with the full English text, QA found the source in game (Dec 11): with no icon of its own the row falls to objectIconOf, its target is the player, and the player's sprite is named "Male" ("Female" for a woman). Fixed: a person or an animal never lends its sprite to a row (ctx_icons_313_sim PERSON). Built, not run in game yet: **Right-click icons that are not ZeD's, or none (Hermit, Dec 11 2026: "I feel like I saw some multiplayer icons that are not ours that looked odd. And we may be missing some context menu icons outside of the multiplayer context menu as well.").** Audit of every row the game can show, multiplayer first: `ZeDUI/qa/audits/2026-12-11_context_icons.md`; sheet `ZeDUI/mockups/v12_context_icons.png`.
    - The odd one, most likely: on a server an admin's every right-click has the game's Tools row, which the game marks as a debug row with its colored Plumpabug beetle picture. It draws ZeD's bug now (any row with the game's beetle or bug icon); its submenu rows get pin, trash, car, group, lightning, bullhorn, skull, paint, key, door.
    - Another player: Trade with (swap) and Check Stats (skills) had two letters. A bed's row drew a cut piece of the bed's sprite: ZeD's bed now, when its submenu acts on something with a bed type (a chair's row keeps its picture).
    - Outside multiplayer (75 more rows with a ZeD icon in all): Door, Window, Curtain, Force (the game's crowbar picture; a new crowbar drawing), ladders, Plumb, traps, notes, radios, Unjam, compost, farming cures, animals, hair and beard, tires, headlights, and ZeD's own map and espresso rows. `ContextIcons.lua` PUNCH 313 block, `ContextMenuRegistry.lua` isGameBug and opensBed; ctx_icons_313_sim.
314. **Built Dec 12 on bridges-12, sims pass; in 1.1.5 and 1.2 (Dec 17). Seen in the game on 42.23 (QA, Dec 22: what is set is there after a new start, and the only "use getModStorage" notices are the test bridge's); not tried on 42.22. Not done: ZeD_ModReset still uses the old calls (it reaches other mods' files, which the storage cannot), and MGRS's grid switch writes MGRS.ini in ZeD's folder, which that mod may not read on 42.23 (as before; to check).** Built: ZeD.Compat.fileReader(name) and fileWriter(name, append) in GameCompat.lua use getModStorage():reader / writer / appender, kept once found, and the old calls on 42.22 or when the storage refuses a name; 70 calls in 28 files go through them (QABridge, dev only and never staged, keeps the old calls). Lua Console 93 carries Atoms, SafeMode and ZeD_Messages without GameCompat, so those three fall back to the old calls when ZeD.Compat is not there; ZeD_ConsoleLog keeps its own storage helper. Sims that stub the old calls get the helpers over their stubs. **Meant for 1.2 alone (not a player-facing bug); it came to the stable line in 1.1.5, with 323.** **ZeD's file calls move to the game's mod storage (Docs, Dec 11 2026: TIS asks mod makers to check RC4 before 42.23 goes Stable "likely early next week").** On RC4 the console logs one notice per old call, "mod ZeD_UI calls getFileWriter at ZeD/Settings.lua:1126; use getModStorage():writer(name) or appender(name) instead" and the same for getFileReader (Atoms.lua). Nothing is refused: on 42.23 the old calls already go to Zomboid/mod_storage/zed_ui with reads falling back to Zomboid/Lua, so settings carry over (project memory, Nov 30 javap). The move: one pair of helpers in GameCompat.lua (fileReader(name), fileWriter(name, append)) that use getModStorage() when it is there and the old calls on 42.22 or on any error; the 73 calls in 32 files (Settings, Atoms, the main menu, the mod screens, chat, server helper and the rest) go through them; the sims that stub getFileReader / getFileWriter stub the helpers too. Check: every saved setting and list survives a quit and reload on 42.22 and 42.23, a dedicated server's helper files too; the console shows no such notice.
315. **DONE: QA passed it by hand Dec 11 (-nosteam, 1920x1080): a new servertest with Seasonal Cicadas lands in the editor drawn by ZeD and saves both mods; Edit on saved settings unchanged. The knock-on can no longer be reached from the menus (Save reloads to ZeD alone), so the sim covers it; pad focus after the reload not checked (no controller). In 1.1.3 (Dec 11).** **New server settings lost when Choose Mods adds a mod (QA, on the Workshop 1.1.2 check, Dec 11 2026).** New, then Choose Mods with any mod besides ZeD: NEXT reloads the game's Lua to load those mods, and the game's own reload handler looks the settings up by name among the saved ones. New settings are not saved yet, so the screen came back to "No server settings yet" and nothing was written. After a lost try the game kept the other mod loaded, so a ZeD-only New reloaded and was lost once more. The game's own bug; ZeD stands in for that screen, so it is fixed here. Saving before the reload is out (42.23 refuses saveFiles to anything a mod started), so after the reload ZeD makes the new settings again under the same name the way New does (the game's Page2 NEXT, run by the game), with the mods picked, and goes on to the editor; Choose Mods comes before the editor, so nothing else was set. Saved settings are left to the game. ZeD_MainMenuServer `newAfterReload`; server_new_reload_sim.
316. **DONE: QA passed it by hand Dec 14 (main 711610d24, 4K): all through Add bait the tab keeps its rod (305 frames, the rod out of the hand for 59 of them, the tab without it for none); "Success 65%" and "Chance of damage: 35%" on lines of their own at Mechanics 0. In 1.1.4 (Dec 14).** **Two small things QA saw during Jan's gallery shoot (Dec 11 2026).** (a) Fishing tab: Add bait flipped the drawer to "No rod in hand" with Equip rod for the length of the baiting, then back to Ready to cast with the worm on. The game's own Add bait puts the worm in the other hand first, which takes the two-handed rod out of both hands, and hands the rod back only when the bait is on (AIAttachLureAction:perform). While one of the game's bait actions (add or remove) is queued or running, the tab now counts its rod as in hand. FishingLog `rodInHand`; fishing_tab_sim. (b) Vehicle tab, tire card: "Success 65%" ran into "Chance of damage" on one line. When the two don't both fit with a gap, the damage odds take the next line, still at the right. MechanicsTab card body; mt_look_sim M16c. QA also noted a click sent a moment after a scripted change to the player (cut, sit, teleport) is sometimes dropped by the character window's tabs; a second click works. Likely engine timing; noted, not changed.
317. **DONE: QA passed it by hand Dec 14 (main 711610d24, 4K): Next waits and says why; each eye by mouse and by the controller's A; the patch on the picked side and moved when the pick changed; Back keeps the eye, no inner trait; Play, the patch on in the world. With the mod off, Next and Play as before. In 1.1.4 (Dec 14).** **One Eyed Trait (Mattnetic, OneEyedTrait, Workshop 3803330427): taking One-Eyed and pressing Next left no menu on the screen.** The mod asks which eye on the game's own occupation screen, behind ZeD's, and refuses Next until it is answered; ZeD's desk had already stepped aside. Now (Hermit, "Build both", from v12_one_eyed.png): "Missing eye:" with Left eye and Right eye under the chosen trait; Next waits and the window's foot says why; the points are the sandbox's. `ModSupport/OneEyedTrait.lua` through new hooks, `MM.addTraitHook` (`ZeD_MainMenuTraits.lua`). Two more found by reading: the starting eyepatch went missing (the mod puts it on from the game screen's drawing, which does not run under ZeD), and after Back the mod's inner marker showed as a trait. For any mod that refuses Next or Play, `MM.handOver` (`ZeD_MainMenu.lua`) brings the desk back. one_eyed_sim. QA: take One-Eyed, Next waits; pick an eye by mouse and by pad; the figure wears the patch; Back keeps the eye and shows no inner trait; Play, the patch is on in the world. Also the same with the mod off: Next and Play as before.

318. **DONE: built Dec 13, QA passed it by hand Dec 14 (main 711610d24, 4K). In 1.1.4 (Dec 14).** **Character info stays ZeD's with Wounds Overhaul and NeatUI Framework both on** (a3af95e81). QA: both loaded after ZeD; nothing given back to the game, every tab ZeD's, Health open, no errors.

319. **DONE: built Dec 13, QA passed it by hand Dec 14 (main 711610d24, 4K). In 1.1.4 (Dec 14).** **Interface mods on with ZeD** (711610d24). QA: safe mode on and off with Clean HotBar, then with Comfy Grid: the hotbar back on screen and parked again; Neat Building loaded first: the world menu is ZeD's, opened by a real right click; with Mod Manager on, NeatUI Framework turned off from its row: no window of Mod Manager's, the note says Neat Building went too (asked the old way, its window does come up). Not tried by hand: turning mods off by folder or by heading.

320. **DONE: in 1.1.4 (Dec 14). Seen in the game at 4K with Companion Dogs on: its card shows the mod's paw, a cow's picture is as before.** **A mod's animal (a dog, a cat) showed a sheep on the Animals tab** (eaaa147c9, 4fe7cf873). Seen in a whole collection's run with a companion dog near. ZeD has pictures for the game's own animals and gave any other the plain one; it now shows the picture the mod's breed has in the inventory, and the plain one only when there is none. AnimalsData `resolvePortrait`; animals_zone_count_sim PORTRAIT.

321. **BUILT Dec 14, seen in the game at 4K on the 1.2 line. In 1.1.5 and 1.2 (Dec 17).** **A long line of a mod's ran past the edge of the injury list on the Health tab** (2e7f8ea72). Seen at 4K with a lung irritation line and its time left. A line wider than the list now wraps under the part's name. HealthTab `condTags`; chip_dot_sim.

322. **BUILT Dec 14, seen in the game at 4K with 308 mods on, on the 1.2 line: the Maps tab draws, no faults. In 1.1.5 and 1.2 (Dec 17).** **With another mod's broken map check on, opening the Maps tab made ZeD step aside for the rest of the session** (404fa6f0e). Seen in a whole collection's run with Somewhat Traits Core on and Somewhat Traits, which it needs, not on: its version of the game's "is there a world map" fails every time it is asked. The game's own rule now stands in when a mod's version fails, so the map shows; the failing one is asked again every half minute, not on every frame. A trait that takes the map away still does. MapsTab `isAllowed`; map_rules_sim.

323. **BUILT Dec 17, sims pass; seen in the game on the 1.2 line (look_reports: the folders file written and read back through the storage). In 1.1.5 and 1.2 (Dec 17).** **On 42.23 the Mods screen's folders would not open, close or take a mod (ConsoleCommand_, Bug reports thread, Dec 16 2026, 1.1.4 on 42.23.0).** Each change to a folder writes the folders file, and the game refused the write: "getFileWriter is only for mods, which get their own storage" (two in his Error Magnifier). On the Mods screen the game read the Lua stack as its own MainScreen's, not ZeD's. Punch 314 (ZeD's files through the game's mod storage) comes to the stable line with it, and the storage is now taken once while GameCompat loads, when ZeD's own frame is surely the one on the stack; its writer and reader never look at the stack again. ZeD_ConsoleLog's own helper the same. GameCompat `modStorage`; mod_storage_sim.

324. **BUILT Dec 22, sims pass; seen in the game (Dec 22). In 1.1.8 and 1.2.4 (Dec 22).** **The gray strip between the Character and World windows is gone (Hermit, Dec 22 2026: "Remove the grey shade between the two windows. The one that connects them. Or compel me to keep it. Not sure why it's there.").** It came in on Nov 12 2026 from QA's list (Q12): the game's own prompt at the middle of the screen ("Close Trunk | Right Click More") showed through the gap between the two windows, so the gap was painted in the frame's color. It only covered the part of the prompt in the gap, and in Light it reads as a bar holding the windows together. The game shows in the gap now, and a prompt behind it can show there again. Organisms.lua `drawPairGap` taken out; fix_windows_inventory_sim (GAP).

325. **BUILT Dec 22, sims pass; seen in the game in all three themes (Dec 22; Hermit: "Those opacities look great."). In 1.1.8 and 1.2.4 (Dec 22).** **See-through in Light and High Contrast (Hermit, Dec 22 2026: "Add the ability to change the opacity on light and high contrast.").** This lifts his Nov 12 2026 ruling that both are always solid (175f(5)). Each theme keeps its own pick; Dark keeps the one the player has, Light and High Contrast start solid, so nobody's windows change until they pick. One row, as now: it sets the theme in use. Measured with the teal accent over a black and a white world, the faintest words read at 5.0 : 1 at 80 in Light and 5.0 : 1 at 70 in High Contrast; at 60 they fall to 3.1 and 3.9 : 1. No extra drawing per frame. Built: `ZeD.surfacePicks` holds a pick per theme; the options `seeThroughLight` and `seeThroughHicon` are new, one row in ZeD setup; the game's own Mods page lists all three. Found on the way and fixed: with another mod's settings listed, a change on ZeD setup counted as none, and Back dropped it without asking (ZeD_MainMenuOptions `changedCount`). see_through_themes_sim; pictures: collections/look_see.lua.

326. **BUILT Dec 22 (Hermit, from the pictures: "Those opacities look great."), sims pass. In 1.1.8 and 1.2.4 (Dec 22).** **See-through for the HUD (Hermit, Dec 22 2026: "Another punch list item is adding opacity to the HUD elements, toolbar, Moodles, all of that stuff.").** One setting in ZeD setup's HUD group, beside "Fade when left alone": how strongly the HUD shows, 100 (as now, everyone's default) and down in steps. It covers what the fade covers: the belt and hands, the watch, the moodles, the action bar, the car dashboard, the hints and the notices. Built on the fade's own path (ZeD_HudFade.lua `HF.alpha`): the pick is the most the HUD shows, the fade goes down from there and comes back up to it. Clicks and hover stay live at every step (HF.live must go by the fade alone, not by the pick). Moodles below 100 are ZeD's copy of the game's column, as while fading. Built: a slider, See-through, in ZeD setup's HUD group, 100 to 40 in steps of 10 (the pictures showed 100, 80, 60 and 40), one pick for every theme; `ZeD.Settings.hudSee`, read once a frame by ZeD_HudFade.lua and multiplied into `HF.alpha`, so the fade still ends at nothing in its second. `HF.live` goes by the fade alone. At 100 nothing is stood in and nothing costs more; below it the stand-in costs about a quarter of a millisecond a drawn frame. The game's own Mods page lists it as See-through (HUD). hud_fade_sim (SEE-THROUGH), see_through_themes_sim. Pictures and times: collections/look_hud.lua.

327. **BUILT Dec 22, sims pass; each done again in the game on the fixed code (Dec 22, look_fixes: all 16 checks). In 1.1.8 and 1.2.4 (Dec 22).** **Seven faults QA's hunt made happen in the game on 1.2.3 (Hermit, Dec 22 2026: "Start now").** Each with a sim that fails on the code before it, and a second look that tried to break it. (1) A trailer's animal card no longer trips safe mode; it scrolls, and its Open lid band draws (MechTrailer `renderAnimal`; mech_trailer_card_sim; the Towing key answers after a part's card, c13-B3). (2) Create in the animal zone question makes one zone and closes on 42.23, and the world's right-click menu comes back (AnimalsTab `confirmZoneCreate`; animals_zone_create_sim). (3) and (4) A notebook keeps what was typed: Lock then Done or Back saves the page; a paper opened while writing opens in a window of its own over the notebook; writing cut short by a step, a hit or the dark is kept (ZeD_Reader `savePages`; notebook_keeps_writing_sim). (5) A card's question is tied to the thing it names: another container picked, or the thing gone, and the question goes away (ObjectCards `askStands`; every card that asks; oc_question_sim). (6) and (7) The mouse works in the Messages window and the Survival Guide's window: a press and its release are matched by what the button is, not by the table the last frame made (click_across_frames_sim).

328. **BUILT Dec 22, sims pass; found by the sweep for more of 327's kinds, read from the code; the main menu's part and the Edit item card's mouse seen in the game by QA. In 1.1.8 and 1.2.4 (Dec 22).** (But for a mod's key changed in Options, lost without a question in both builds: 340.) (1) The mouse does nothing on the map's Sharing card and the admin's Edit item card (ZeD_FormCard, the same cause as 327's 6 and 7). (2) Typed words lost with no question: a ticket or a letter when its card is left or another takes its place; an admin's edits; the server settings, the options and the mail window left by the main menu's bar; This Is Your Life's diary page on Close; the Journal's quick note typed while the last line is written; the Join form. Built: (1) press and release are matched by id; Escape cancels both cards and the color picker goes with its card; a trailer animal's card scrolls by controller when only its header has stops (form_card_click_sim, mech_trailer_card_sim). (2) Words not sent stay with their card, per card and target, until sent; Rules and news and roles ask before leaving with changes (ZeD_TicketCards `card.words`; server_words_sim); Options and Server settings ask Back's question however they are left, a letter half written is kept with its mailbox, the Join form keeps what was typed but no password (menu_leave_sim); the quick note, the log box and the diary keep what was typed meanwhile (note_diary_words_sim). Also: with streamer mode on, Save on the Join form is no longer always gray. Open, small: a controller cannot work the game's color picker from the Edit item card.

329. **BUILT Dec 22, sims pass; the first map and the car's pictures seen in the game on the 1.2 line. In 1.1.8 and 1.2.4 (Dec 22).** **Things opened for the first time no longer stop the game (the drop hunt; Hermit, Dec 22 2026: "I don't want to see drops like I see now - 120 -> 27-56 -> 120. Catch drops over 30 frames. Smooth them out").** The first map of a game took a frame of 261 ms (the game's own map key: 216), the first look at a car 165. The map is made, and drawn once, as the game starts, while the screen still loads, and the Maps tab or the unfolded map takes it up (MapsTab `makeReady`; speed_maps_sim). A car's sixty pictures load one a tick from when it comes in reach of the World window, and what a first draw still misses joins it over the next redraws (MechanicsTab `warm`, `texStop`; mech_warm_sim).

330. **BUILT Dec 22 on the 1.2 line, sims pass; proven call for call in the game. In 1.2.4 (Dec 22). Not for the stable line: it stands on 1.2's kept drawings (DrawTape.lua), which the stable line does not have.** **The windows cost a third of what they did while nothing on them changes (the drop hunt).** What was found, with a catcher that adds up a whole scene (`whole_run.py --watch`, frame_watch.lua, look_drops.lua):
    - The biggest drops on test runs (120 to 28 or 50) are the tests' own 4K pictures: each stops the game about 1.4 seconds, with ZeD or without. Players never get them. Test runs take their pictures from outside the game now (outcam.py).
    - ZeD's own: the game redraws its interface on every second frame at 120. When a redraw and the frame after it take longer than a sixtieth of a second together, every frame becomes a redraw frame and the game stays at about 57 until it gets lighter. Moving forty things at once, the pointer drawn along a long list and thirty bodies in reach went over that edge.
    - Nearly all of ZeD's redraw was Lua working out again what had not changed. A panel, a list, a row and a side of a window that show nothing new play their last drawing back; a row is worked out again only when it changed, a few rows a redraw (DrawTape `still`, `list`, `play`; InventoryRenderer `U`, `rested`; still_sim, list_rows_sim, drawtape_sim). look_tape.lua holds what is played beside what is drawn for real, call for call.
    - A click on the world and a walking key let go threw every kept drawing away; they do not now.
    - Not ZeD's: driving fast through a town (the game loads hundreds of squares in one frame) and the start of a game.

331. **BUILT Dec 22, sims pass; each fix checked by a second reader; not all seen in the game yet. In 1.1.8 and 1.2.4 (Dec 22).** **The faults and the slow spots of QA's hunt, by area** (44 helpers; the list with every id: `ZeDUI/qa/CHECK_bughunt_20261222.md`; what each did: the commits named "QA's hunt"). Menus, Mods screen and server settings; the lists and moving things; the HUD; the maps; the cards; Craft and Build; animals; the guide; the support for other mods. To know: Start on a controller now shuts the open guide book and the life journal in single player.

332. **BUILT Dec 22, sims pass. In 1.1.8 and 1.2.4 (Dec 22).** **Small ones of the same day.** Load a setup, in ZeD setup, brings the Nearby loot key back too (c19-B4); 32 font files that nothing loads are gone, 2 MB (c53-O2); the stable item's Homepage link opened Unstable's page; the two windows no longer creep a pixel each time they open; with -debug the settings file did not load (over the game's limit of 200 names in one function; found before it reached players, now watched by debug_locals_sim); the updated mods of December: You Are Here (its colored buildings), Lifestyle (its windows' size) and, on the 1.2 line, which alone supports them, Last Ones Standing (its new start screen), The Shortcut (its slots) and A-Life (its right-click); every new line is in all 27 languages.

333. **BUILT Dec 22, sims pass; each seen in the game by QA. In 1.1.8 and 1.2.4 (Dec 22).** **Five faults QA found and tried a fix for, two of them serious and in 1.1.7 (QA's N18, N17, N15, N16, N14).** (1) **Every time ZeD saved one of its own settings, the settings of every mod that was off were lost**: the game puts their lines back with no line break, and the next time such a mod is on it starts from its defaults. ZeD now gives each line its break as the game saves, and takes a file apart where they already ran together, so settings lost this way come back (new ZeD_OptionLines.lua; option_lines_sim). (2) **New game could start a world without the player's mods**, after a look at a server's settings (new_game_mods_sim). (3) A tab scrolled out of the strip's sight could not be opened by its key, the wheel or a button. (4) New server settings were lost when ZeD is not among the mods picked for the server (server_new_reload_sim). (5) After Apply answers a held move in Options, the next Back made the move again (menu_leave_sim).

334. **BUILT Dec 22, sims pass; not all seen in the game yet. In 1.1.8 and 1.2.4 (Dec 22).** **What QA's read of the fixes turned up** (`ZeDUI/qa/bughunt_20261222/read_of_fixes.md` has each case and how to see it).
    - Came with the day's fixes, never sent: log stairs and other heavy pieces could not be built from the Build tab, and a wall from planks in the worn bag took 20 seconds (craft2-1, 2-2, 2-3: what he carries is used from where it is, and more than he can hold is used where it lies, as the game does); the Forage tab showed the search radius of the last search (maps2-1); the controller's weapon chord passed over a fresh one of the kind in hand (menus-1); the Info tab went over everything carried once a hair style (guide-1); an empty butcher hook's neighbor lost its picture (animals1-1); Used to make could say Unknown after learning a recipe (cards-1); server rows lost Modded and their description as the controller passed them (menu1-1); the first click after a kick with a menu open (menu2-7); the description's count now says bytes, which is what it counts, in every language (menu2-5); clicks on a hidden window (click-1); after the last person made by hand in Last Ones Standing the player's own clothes stay on (glue-1), and The Shortcut's right-click finds the row in Neat Crafting's window (glue-3); the words at a window's foot no longer blink under an open menu, and the Cooking tab goes when the last thing to cook does (still-1, still-2).
    - There before: in the first tour a thing dragged a few pixels fell to the ground (click-2); the scroll bars of Craft, Build and the Journal's recipes did nothing when pressed (craft1-2); Take, Move and Drop marked, the arrow between two columns and the menus over picked rows moved one thing of each closed stack (lists-4, lists-5); after Reset this window with bags side by side the list's headings were dead (lists-3); an open card's buttons worked under the pause's glass (animals2-4, cards-5); a second copy of a book read said 0 pages (cards-3); an alarm on a watch never set could not ring (hud1-1); a co-op host's invite turned to Deny at the next letter in Find (menu1-2); a script pasted over a saved one took its place (menu2-9); turning ZeD picks off left Picked and files off on the screens (mods-1, mods-2).
    - With a controller: B and Back on the Craft tab and the Journal's recipes go back to the row or the ingredient they came from, and a card's stops are its own (craft1-1, 1-3 to 1-6); in columns side by side the list follows the mark, and the mark stays on its row when a thing leaves (lists-7, lists-8).
    - Slow spots: the World window made every row's controller stops again on every frame of a scroll for mouse players too (lists-2); This Is Your Life's pages measured every word again on every frame (compat-1).
    - Left: the 19 small ones of the read's section 3 (18 of them done since: 335), and the words on a conflict card for a copy ZeD picks still holds from before 42.23 (mods-1's last part).

335. **BUILT Dec 22, sims pass; most of it seen in the game by QA. In 1.2.4 (Dec 22) and 1.1.9 (Dec 23).** **The small ones of QA's read (18 of 19) and its words list (12).** With a controller: closing a washer's, dryer's or dishwasher's card goes back to its button after the arrows too; Up from a recipe's amount goes to the card over it; the help line under a list says how many are marked now; the wheel's Alarm shows the minutes; the footer under Delete this save says Select, which is what A does. With the mouse: a list wheeled down no longer springs to its top as its first thing leaves it; picks in one column stay after a click in another for a player whose controller lies unused. Grab Eggs goes on after a look at the next hutch; dragging a pop-out, the popped watch or an item off the belt no longer starts an animal zone; Put things back leaves a bag on the ground alone once it is out of reach; a recipe's preview and the card say Uses and the fabric in the player's language; one space in Find is an empty Find in the server settings and Sandbox too; in the Lua console a second snippet no longer takes a long name's place, a typed script outlives a snippet and a kept run, and one failed run is one error; the Desktop window's swatches are as dark as the desktop. Words: the petted tag in five languages, two rows of one name on a mod's About page in 16, polite forms in Turkish and Indonesian, the safehouse row's help says its buttons' own words in all 28, and six single words.
    - Left: hud1-3 (the speed strip in split view) goes with the split view add-on: no player can meet it.
    - Pressed or read by QA after the send (Dec 23): one failed run in the Lua console is one error (menu2-3; `fm_left.lua` on main, at the main menu); the words list read in the language files, 59 lines of it on 1.1.9 and 119 on 1.2.5, all as asked. Not pressed, on purpose: hud1-3, and menu2-8, which the send tool writes: in each of the two downloads of Dec 23 the Homepage link of Picks opens the page of the item it came with.

336. **BUILT Dec 22, sims pass; most of it pressed in the game by QA since (Dec 23, at its end). In 1.2.4 (Dec 22).** **1.2 alone, the lists at rest: 15 findings of QA's third read, its tried patch as it came (lists_at_rest_sim).** Immersive Searching and Loot Tracker hear of a looked into container again. The wheel one crate too far and back leaves none of the other crate's click places under the list, so a quick press takes the row that is seen. Also: a repaired thing between two bags side by side shows it within about half a second; two or more containers side by side come to rest; a moved thing is never in both lists; Same type lights at once; other mods' marks fill in at rest; the open Filter narrows as it is typed; Multi-Slot's refusal stands its two and a half seconds.
    - **With a controller, Up in the Skills and Equipment tabs reads the list to its top (pad-1).** A group's name stands over the top row in view, so the heading pinned over the list was nearer than the row before it, and the hand jumped there every few rows. The rows are in a scrolled view now, as Furniture's and the Server tab's: the list scrolls a step first, and the heading is reached at its top. Also: a click on the map's key or on an add-on's list over the map no longer goes to the map under it (maps3-1); on a slow PC no picture of a car's figure stays away (car-1). These three are on stable too, in 1.1.9 (Dec 23).
    - Pressed by QA on 1.2.5 after the send (Dec 23, `fx_rest.lua` on main, with Immersive Searching, Loot Tracker, Has Been Read and Multi-Slot on): thirteen of the lists' sixteen ids (press-1 and shows-1 are one of the 15 findings), 14 checks right. With those mends taken out again twelve of the thirteen fail, as they should; rows-1 (a quick press after the wheel) passes there too, so its proof is still the sim's. shows-2 came to about half a second, which is what the check asks: 518 and 455 ms on average in its two runs, 957 and 738 at most. Not pressed: press-2 (the right button held to aim: the game asks for the real button), rows-2 (rows lit a moment too long by Same type: a wash of color no script reads back), rows-3 (a row that breaks: the sim has it) and of press-7 the count in the headings (their words are not the list's own to read).
    - car-1 pressed by QA after the send, on both builds (Dec 23, `fx_car.lua` on main): with each redraw of the figure made 7 ms slower, all 28 pictures of its worn parts were on it after 30 redraws.

337. **BUILT Dec 22; seen right in the game by QA (its part 11). In 1.1.9 and 1.2.5 (Dec 23).** **The new cover, Double Window, on the game's Mods screen (Hermit, Dec 22 2026, asked by Docs: yes, in the builds after 1.1.8 and 1.2.4).** 42/poster.png and the poster of ZeD-GUI: Picks are the light cover drawn at 256 px, the same picture for both mods. No code.
    - Seen by QA on both builds after the send (Dec 23, `fm_cover.lua` on main): the cover of ZeD-GUI and of ZeD-GUI: Picks, on the game's own Mods screen and on ZeD's, at 4K and at 1280 x 800: loaded, 256 by 256, drawn square and inside its panel, 18 checks right on each; and in the eight pictures of each it is whole, square and sharp. The four posters in the two downloads are one and the same file.

338. **BUILT Dec 22, sims pass; each seen in the game by QA before and after its mend, at 4K. In 1.1.9 and 1.2.5 (Dec 23).** **Six small faults QA found by pressing (its part 10, `ZeDUI/qa/bughunt_20261222/pressed_in_the_game.md`); all there before the hunt.** With a controller: A on the Station box opens the list with the mark in it, not out on the tabs (st-1); Up through a craft card taller than its view goes row by row (card-1); X on a recipe deep in the list pins it and the mark stays where it is (pin-1); a full oven's list scrolls with the D-pad to its end, in the Craft tab (st-2) and in its own window without power (pop-1). And a Character or World window made narrower than 360 units keeps its width (win-1).

339. **BUILT Dec 22, sims pass; seen right in the game by QA (its part 11). In 1.1.9 and 1.2.5 (Dec 23).** **Escape in a running game with changes in Options lost them without a word (Docs, Dec 22 2026, reading the change note against the code; the game's own Options does the same).** Escape asks Back's question first (Start on a controller only since 344); Discard changes or Apply then goes back to the game, Escape once more keeps editing. With nothing changed it goes straight back, as before.
    - Pressed by QA on both builds since (Dec 23, `fx_next.lua` and `fx_start.lua` on main): Escape and Start in Options with a change not applied, and the answers. Pressed after the send and right on both (Dec 23, `fx_left.lua` on main): a switch and a slider of ZeD setup changed and not applied, with Escape (the game's own call) and with Start (the stand-in controller); and with real keys, Escape while a key is being set in Key bindings, which is taken for that key while the pause screen stays.

340. **BUILT Dec 22, sims pass; seen right in the game by QA (its part 11). In 1.1.9 and 1.2.5 (Dec 23).** **A change to a mod's key in Options was lost without a question (QA, Dec 22 2026; new in 1.1.8 and 1.2.4, from c34-B5).** A mod's key, Nearby loot among them, changed and not applied: Back, the menu bar or an icon put it back with no "Discard changes?", and its row had no changed mark. The game's tostring writes a table's contents out, so the row's name changed with the key. The row goes by its entry itself now.
    - tab-1: a mod or a script that asks for a tab out of the strip's sight gets it at once (the strip played its last draw back and the ask gave up). A key, a click and a controller's button were right already.

341. **BUILT Dec 23, sims pass; the first four seen in the game by QA before and after its mend, rate-1 pressed after the send. In 1.1.9 and 1.2.5 (Dec 23).** **What QA's last runs found (its part 11, `ZeDUI/qa/bughunt_20261222/after_both_went_out.md`); all there before the hunt.** After a controller was used the unfolded map and a paper map no longer go on showing its cross while the mouse is in use (not "with the mouse alone", as first written here: QA's prelude keeps the stops fresh, `ZEDQA_FRESH_STOPS`): a mark in hand is at the pointer and Draw On The Map's eraser rubs where he points (map-1). A role's name reads on a light window, staff on a server (role-1). The last line of a server card's typing box is whole on a small screen (box-1). With the moodles at the bottom The Shortcut's bar goes above them (short-1, 1.2 alone).
    - QA saw box-1 in its last form right in the game too (Dec 23). Built after QA's patch, simmed and read by QA: "1 player" and "1 ticket shown" in every language, a weight's range said once (words-1; all three right in the pictures of QA's server runs); the server takes 20 commands in five seconds from one player in place of ten, so what he presses right after he agrees to the rules gets its answer (rate-1).
    - rate-1 pressed by QA after the send, on both builds (Dec 23, `mp_left.txt` on main, two players, 48 checks right on each): a new player with four letters waiting in his Outbox agrees to the rules and sends a ticket at once: his game sends 14 commands in those five seconds, so the old limit of ten dropped some; 20 are taken, the rest are dropped and he is answered again after five quiet seconds. Found there, small and older than this punch: the staff's Log card says "1 commands dropped so far" (the third fault in `ZeDUI/qa/CHECK_release_1_1_9_20261223.md` on main, "What the pressing after the send turned up"; Build built the mend that evening as punch 350, for the next pair).

342. **BUILT Dec 23, seen right in the game on 1.2 (`look_leave.lua`, nine checks; the build before it failed them). In 1.1.9 and 1.2.5 (Dec 23).** **Escape in a running game with changes in Sandbox options lost them without a word (Build, Dec 23 2026; the same as punch 339, in the other window of the pause screen).** Escape asks Close's question first (Start on a controller only since 344); Discard changes goes back to the game, Escape once more keeps editing. With nothing changed it goes straight back.
    - Apply at that question asks its own question first, as it does from Close, and stays in the window.
    - Pressed by QA on both builds since (Dec 23, `fx_start.lua` and `mp_sbxpad.lua` on main): Start on a controller, and the same window from the Admin tab on a server.
    - Apply at the question, pressed after the send (Dec 23, `fx_left.lua` on main): right without a controller on both builds (the script runs the Apply button's own function, as a click does). With a controller the question "Apply 1 change to this save?" comes with no mark on it, and the next A changes the setting back; Down to Apply works. That is older than this punch, as old as the window (the first fault in `ZeDUI/qa/CHECK_release_1_1_9_20261223.md` on main, "What the pressing after the send turned up"; Build built the mend that evening as punch 348, for the next pair).
343. **BUILT Dec 23, sims pass (`hermit_calls_sim.lua`); each of the five seen right in the game by QA (`fx_five.lua` on main). In 1.1.9 and 1.2.5 (Dec 23).** **Hermit's "Yes, all six" to QA's six small calls (asked in QA's session, Dec 23 2026; `ZeDUI/qa/CHECK_bughunt_20261222.md` on main).** Five changes, the sixth stands as it was.
    - c08-B3: a filter stays only on the crates the player filtered. One shown beside a filtered crate is narrowed while it is there and keeps nothing, so Clear holds along a row of crates.
    - c13-B4: Open window and Close window are gone from a car part's card. The game has them for someone seated only and refuses anyone seated, so they were always gray.
    - c29-B3: First Aid 10 opens the infection odds page (Find first): by then every volume is outgrown and can't be read.
    - c43-B4: the World window opens on Loot, as it did; the save keeps no tab for it any more. Save position keeps one, for the window that is open.
    - c04-B4: an English group word counts at the start of a word only, so Treat Problem, the Create rows on food and the padlock rows no longer stand with Eat, Drink and Read. (Turn Headlights and Turn AC/Heater move too, but the game has them on the car's wheel, not in this menu.) Reread and Unmark are words of their own in the list, so they stay beside Read and Mark. Enable Autodrink goes to the plain actions. Other languages' own words are matched as before, also where the word is the English one (Norwegian's Delinfo).
    - c48-B7: no change. This Is Your Life's journal sets normal speed when it closes.

344. **BUILT Dec 23, sims pass (`menu_leave_sim.lua`, `small_faults_sim.lua`), pressed right in the game by QA (on main: `fx_start.lua` and `fx_five.lua`; after the send `fx_left.lua` and `fx_eraser.lua`). In 1.1.9 and 1.2.5 (Dec 23).** **What a read of everything going into 1.1.9 and 1.2.5 found (Build, Dec 23 2026: three readers, each answered by one who tried to prove them wrong).**
    - **Start on a controller still shut the pause screen with changes not applied in Options or Sandbox options.** 339 and 342 said it asks; the game's own pause button never comes through the key's handler. It asks now, and at a question, or with a key being set, it cancels that alone.
    - Apply at that question stayed on the pause screen when the font, language or a highlight color was changed, or the display. It goes back to the game, for the display once "Keep these display settings?" is answered. Nobody there to answer it: the old settings come back and the pause screen stays.
    - A way back held under a question is dropped when the window opens fresh.
    - Map: a trigger's zoom, or A held with the Draw On The Map eraser, shows the controller's cross again after the mouse was moved (from 341's mend).
    - Craft tab: with an oven in its own window, Up from Bring it back goes to the Station box (from 338's mend).
    - Pressed by QA after the send, and right on both builds (Dec 23): Start with a key being set, which takes that alone away; A held with the eraser after the mouse was moved, on the world map and on a paper one, with Draw On The Map on; a way back still held when the window opens fresh. Apply at the question was pressed with another setting that asks for the same reload as the font and the language.

345. **BUILT Dec 23, sims pass (`menu_leave_sim.lua`, `pad_scroll_sim.lua`, `v12_whole_sim.lua`), seen right in the game on both (`look_left.lua`; on main QA's `fx_leave.lua`, `fx_leave2.lua`, `fx_shortcut.lua`, after the send `fx_corner.lua` and `fx_again.lua` and, on the evening of Dec 23, `fx_left.lua` and `fm_left.lua`). In 1.1.9 and 1.2.5 (Dec 23).** **What QA's read of 1.1.9 and 1.2.5 found, beside its release test (leave-1 to leave-7, ctl-1, rest-1), and what a second read of the mends found (Build, Dec 23 2026).**
    - **After Options was left with Escape or Start, a quick action set from the controller's wheel was gone at the next pause.** Options went on holding them for its Apply in play. The hold ends with the pause screen, and so does the button map's live test, which kept the controller to itself.
    - "Restart the game to apply": Escape, B, the close box, Start and a move at the main menu are its OK. A move at the main menu, or Options picked again, dropped the reload that a new font or language waits for.
    - A controller in one of ZeD's windows while Escape opened the pause screen: its Start brought the question, and it could not answer it. It comes to the question and stands on an answer.
    - Options: Discard after an Apply puts the volumes, rain speed and view cone back to what was applied. They went back to what they were when Options opened.
    - Escape's way back to the game uses the Main menu key as it is after Apply; with no key set it is Escape. An Apply that fails leaves no way back waiting.
    - Controller: a list too short to scroll that fills up while it is open is read by Down.
    - The Shortcut (1.2 only): its bar follows the moodles when they are put at the bottom in play, and goes above a second row of them. The mod does not keep the place ZeD gives it; a place it kept from 1.2.4 is taken up. A dragged bar stays the player's.
    - Pressed by QA after the send, on the same code, and right on both builds: Start at "Restart the game to apply"; Start in Sandbox options when Escape had opened the pause screen; at the main menu, Options picked again under that note and under "Keep these display settings?"; Escape with no Main menu key set; and here the rare cases of The Shortcut's bar: a place kept from 1.2.4 with a bigger bar, two of its settings changed while paused, a bar taller than the screen.
    - Pressed by QA on the evening of Dec 23 as well and right on both builds (`fx_left.lua` at the pause screen and `fm_left.lua` at the main menu on main; leave-5 with real keys, the rest through the game's own calls, a stand-in controller and a stand-in mouse): Back after an Apply that failed (leave-4); Escape and Apply with a new Main menu key (leave-5); B and the close box at "Restart the game to apply", and at the main menu Escape and the menu bar as well; Discard after an Apply for two of the volumes and the rain speed.

346. **BUILT Dec 23, sims pass (`window_width_keep_sim.lua`, `column_picks_sim.lua`), seen right in the game on both (`look_width.lua` on bridges-12), but for what stands at its end. For the version after 1.1.9 and 1.2.5.** **Two faults Docs' read of the change notes found (Dec 23 2026), and what stood beside them; all there before.**
    - **A Character or World window made narrow in Grid view, or with a tab open beside the list, comes back as narrow.** It came back at 366 and 372 however far the edge was pulled in. One width is kept for the list and the grid: a drag in either sets it.
    - The same width holds when a narrow window rolls up to its title bar and comes down (by the pointer, or by a controller's aiming), when a hidden list is shown again as its tab closes, when columns close, with an item's card open beside columns, and for one column dragged alone. Reset this window and Go to saved position no longer let the World window creep right in Grid view. Two bags side by side in Grid view get whole cells in both windows.
    - **Item lists side by side: each list keeps its own picks, by the mouse or the controller.** A press on the controller took the right list's picks. The controller's first touch also leaves the card the mouse opened, closing one list leaves the picks of the other, and a quick click keeps its row as the one a Shift-click runs from.
    - A closed stack picked whole and then Ctrl-clicked is let go whole. Only its first thing was, and Take marked still moved the rest.
    - World window: the container on show, Ctrl-clicked as well, counts as one column. The window grew by a column too many.
    - With an item's card open, a Ctrl-click on a bag or a crate opens the column beside the list, in both windows (it opened and shut at once), and more bags no longer move the Character window left.
    - A window's left edge dragged out past the widest it goes leaves the right edge where it is. A narrow or low window kept at the screen's right edge or foot opens there again.
    - Here alone (1.2), older than 346: columns at rest went on showing a pick that was let go, or a crate that had left reach, for up to a third of a second (`columns_at_rest_sim.lua`).
    - Left: the World window still opens at the width that fits a full card when it was moved or the screen is small (the director's word of Nov 11); on a small screen three columns push the Character window right, and it stays there; a narrow World window hard against the screen's right edge has no room for a second list, and a Ctrl-click there does nothing; at 1280x800 an object's card closes the one crate beside the list, and it does not come back. The last three are old and small.
    - Still to press: Ctrl-click on a closed stack that was picked whole; in the World window, Ctrl-click on the container on show, and on a second crate with an object's card open; the Character window's left edge dragged out past its widest; a low window at the screen's foot closed and opened; Go to saved position in Grid view.
    - To press, QA's: `vk7_listgrid.lua`'s BACK 1 and `bxr_craft.lua`'s `_anchorRightEdge` line read the older widths and want a change (what was tried: e7dedfecd and 3a5f22939 on the stable line).

347. **BUILT Dec 23, sims pass; in the game only the radio's and the CD player's line has been seen, right on both (`look_width.lua` on bridges-12). For the version after 1.1.9 and 1.2.5.** **What was left of QA's hunt, gone through id by id, and what a second read of the mends found (Build, Dec 23 2026).** Most of it was done already or owed nothing; these were mended, all there before unless it says so.
    - Mods screen on 42.23: an old copy that ZeD picks still holds is named on the Conflicts card and in the Files tab, with what ends it: Undo picks, or ZeD picks turned off (mods-1's last part, c36-B4). A file the winning mod has switched off is no longer said to run. New words in all 28 languages.
    - Options opens in about half the time with many mods' settings in it.
    - The last English words on cards are in the player's language: a tool's tree damage, what a bag holds, a book's highest level and its skill, Bad cold (c10-B5).
    - Host with Better Mod Experience on 42.23: when that mod holds Start back, the reason shows and Start is off; Start did nothing and did not say why. A mod installed since is no longer said to be missing, in Host and in Load (c34-S2).
    - A radio's or CD player's name that fits its glass stands still, and a longer one uses the whole glass (c17-B1).
    - Smash Watermelon and its like are remembered as the last pick on that kind of item (c35-B5). A control's name stays where it is when the pointer goes onto it.
    - Other mods: Draw On The Map's eraser asks the server for a shared mark once a second at most (c45-S5); a mod that puts the world map away with no map up no longer meets an error (c51-S3).
    - The Reach row of a generator's card begins with a capital in Russian and Ukrainian (1.2 only).
    - Left, with the reason: the server is not told more about make-up than the game tells it (c35-B4: ZeD makes the game's own calls, and the game sends them); the shared Find in split screen waits for the split view add-on (c07-B3, c49-B3, hud1-3); c32-S5, c33-S3 and c35-S5 cost nothing a player feels; Options' Advanced sounds page stays, for True Music and True Moozic turn it on.
    - For the director: a question before a saved outfit or sandbox preset of the same name is written over (N11, N13); the traits the game does nothing with (c01-B3); the chat's Name color on 42.23 (c34-S2). All three answered the same evening and built: item 352.

348. **BUILT Dec 23, sims pass (`small_faults_sim.lua`, `pad_type_sim.lua`), seen right in the game on both (`look_edges.lua` on bridges-12). For the version after 1.1.9 and 1.2.5.** **Sandbox options in the game, on a controller: the question "Apply 1 change to this save?" came with no mark (QA's `fx_left.lua`, Dec 23 2026).** The next A worked on the changed setting in the list under the question and put it back. There since the window was made.
    - The window turned to the page of changes after it asked, and a page opens with no mark. It turns first now, and the mark is on Apply.
    - Cancel gives the mark back to where the question was asked from; for Apply's own question that is the Apply button. After Apply or Undo changes it waits on Close. It was nowhere before, and A took the first setting of the page.
    - Apply with a number still being typed counts that number.
    - Found by the second read, all older than this: a change put back from History turned the page and left no mark (it waits on Apply now); under a question the D-pad, A and the mouse still reached the settings behind it (only its answers now, as in Options since November); and a number or a word typed on ZeD's own keyboard took the mark off its row, in every window of the main menu and the pause screen (it stays now). And a third read: on the Changed page a setting put back to the save's own value left the list at once, so the next press changed the setting below it; its row stays until the page is turned.
    - To press: QA's `fx_left.lua`, whose 32nd check failed on this. With a controller plugged in: a number in Sandbox options, typed and RT; the same with Find; History, A on a change.

349. **BUILT Dec 23, sims pass (`surface_dots_sim.lua`, new: 400 windows painted dot by dot), seen right in the game on both, solid and at 60% (`look_edges.lua`: Journal, Animals, two radios, Furniture). For the version after 1.1.9 and 1.2.5.** **A dark line one dot wide at the right side of some tabs (QA, Dec 23 2026, on the Mods screen; 1.1.8 had it too).**
    - The game cuts a band's or a tab's size to whole dots. The window's own surface left out the size rounded, often one dot more, and nothing painted that dot. ZeD counts the dots as the game does now, so the mend is for every band, heading, card and tab in every window, and for the cut edge of a scrolled list, not for tabs alone.
    - A tab is a whole number of dots wide, so its lines and the next tab start on a dot.
    - The place is cut where it lies on the screen, as the game does it: at 1440p a box under wrapped words could have the same line along its top (the second read).
    - Two radios: the line under their tabs stopped short of a tab whose name is cut. The Coroner's and Lifestyle: Hobbies' tabs: the pointer lit two at once on the dot between them.
    - The places that draw these tabs: the Mods screen's filters and a mod's own tabs (Options, Sandbox, Conflicts, Files), Join's Saved and Public, Mail's folders, the Workshop description's Steam and codes; in play the Animals tab's Ranch and Butcher, the Furniture tab's modes, the Radio tab with two sets, the Vehicle tab with two cars, the Journal's pages and the Chat window; with other mods, Lifestyle: Hobbies' playlist and workbench and The Coroner's notes.
    - To look at, QA's: the Mods screen's pictures again; one picture each of the Chat window, Join and Mail.

350. **BUILT Dec 23, sims pass (`log_sim.lua`, `claims_sim.lua`); not seen in the game yet. For the version after 1.1.9 and 1.2.5.** **The staff's Log card said "went over the rate limit, 1 commands dropped so far" (QA, Dec 23 2026).** One command has its own words in all 28 languages, and so has one vehicle line ("had 1 more vehicle line not kept").
    - The same for "Wait 1 second, then try again", which most of the staff's own limits come to; the PvP card's "1 line"; one rule changed, in the languages that bend the words; and the server's "1 change not logged".
    - To press, on a server: 21 commands in five seconds, then the Log card; two unbans or two claims one right after the other.

351. **BUILT Dec 24 the other way round, sims pass (`line_on_button_sim.lua`, new); all 14 places seen in the game at 4K and 1280x800 on the 1.2 line, whose code for them is the stable line's. For the version after 1.1.9 and 1.2.5.** **The director, Dec 23 2026: "Look for divider lines that are drawn too close to buttons—vice versa. Item cards do this with the assignment buttons (⭐️ for example)".** The first build gave every button 6 clear units and made bands and rows taller. The director, Dec 24: lines out, no added space, nothing spaced anew. All of that build's spacing is out again: every band and row has the size it has in 1.1.9 and 1.2.5.
    - The item card: the line over its four marks is out.
    - The director took 14 places from pictures (`ZeDUI/qa/next_pair_20261223`, the list in to_press.md): 1 Journal, the line over the pages' tabs; 2 a month's line while the month is open; 3 Ranch and Butcher stand 2 units lower; 4 Foraging, one of two lines lying together over the finds; 5 Fishing, the line under the head with the Trophy wall key; 6 the lines between rows that hold a button (campfire, farm plot, trough, butcher hook, trade, "Use ... instead" in Cooking, a machine of another mod); 7 Maps, the line over the note's box, the box 1 unit higher; 8 the main menu's tabs in Mods, Join, Mail and the description's editor share the line under them; 9 the scroll bar in Options and the settings pages ends on the help band's line, one line and not two; 10 the drying rack's Add rows; 11 an animal zone's ? key is as tall as Sort beside it; 12 a player's skills on the staff's card; 13 a role's card, the line while that part is open; 14 the staff's cards, 4 units between an open box and the button under it, the same for the first power, the Server message box, the XP multipliers and an invitation.
    - With other mods on: Skill Recovery Journal's Transcribe, The Coroner's tabs, Lifestyle's playlist and workbench tabs.
    - Left alone by his word: the back key over Craft's list of choices, the Notepad's double frame, the sticky note's X, the last row of a scrolled column, the item card's frame over an open tab, Loot all over the rack's slots.
    - Kept from the first build: a tab's Find box shows one clear x and not two.
    - For the pair after: in the Light theme the Maps note box is dark gray with dark letters; the tabs of a picked mod's pane squeezed together show two lines side by side; a heading's line in Options stops 1 unit short of the scroll bar.

352. **BUILT Dec 23, sims pass (`punch_352_sim.lua`, new), seen right in the game on both but for a server (`look_answers.lua` and `look_answersmenu.lua`). For the version after 1.1.9 and 1.2.5.** **The director's answers of Dec 23 2026 to the three calls 347 left for him, given as choices in the Overseer's session.**
    - **Saving under a name already used: "Ask first".** An outfit on the Looks page and a preset in Sandbox options now ask before they write over the old one, with Cancel and a red Replace, as the Traits page has since N12. Cancel, Escape and a controller's B go back to the name as it was typed, so it can be changed; once more closes it (the Traits page's question does the same now). A controller lands on Cancel, and it reaches the name itself: on Looks, on Traits and on This Is Your Life's record page it could only press Save or Cancel, so a second outfit got no name of its own without a keyboard (older than this item). No new setting. A preset's name counts as used whatever its capitals are, since a preset is a file and Windows does not tell them apart; an outfit's name has to be the same to the letter, as the game keeps them. The game's own presets cannot be written over, so their names ask nothing.
    - **An animal's inherited traits: "Only what works".** Strong is off the card. The card lists the 18 traits that the game's code acts on (each found again in the game's classes: `IsoAnimal`, `AnimalData`, `BaseAnimalBehavior`), and Strong's words are gone in all 28 languages.
    - **The chat's Name color: "Bring it back".** The small palette is in the chat's menu again, on 42.23 too. It went on Nov 30 because the test version of 42.23 let only the game's own code save the options; the released 42.23 has no such check.
    - His condition was that a picked color is still his after he leaves and comes back. The game alone does not keep that promise, whoever picks it: it writes the color to its options file, never reads it back and rolls a new one at random at every start, for a color picked in its own Options too (`Core.getMpTextColor`, in 42.22 and 42.23). So ZeD keeps the pick in a file of its own (`ZeD_chatcolor.txt`) and gives it to the game at every start, from the chat's menu and from Options alike. Without a pick the color is the game's random one, as before. QA's press on a server is the last word.
    - On a server a kept color was not enough (QA's read, A1): the server gives each character that joins a random color of its own and sends that one to everybody, the player included. ZeD now sends the kept color again as soon as the character has another one, after a death too, three times a character at most, so a server that hands out name colors itself has the last word. Checked by the sim only.
    - If a game does refuse to save the options, ZeD learns it on the first try and Name color opens Options until the game is closed.
    - Only that one call came back. The other thirteen that the test version refused (c34-S2) stay as they are; a server's spawn points and a server's settings came back on Dec 22 and 23.

353. **BUILT Dec 24, sims pass (`columns_pad_sim.lua`, `menu_pad_fields_sim.lua` and `count_of_one_sim.lua` are new). Seen right in the game on both (`look_mended.lua` and `look_optionpages.lua`): the lists beside a generator's card at 4K and at 1280x800, a cow's page, the Lite look's Off and On on a radio and an oven, Options' two pages, and the pictures of a bed's, an armchair's and a dryer's row. The rest by its sims and two reads; nothing on a server. For the version after 1.1.9 and 1.2.5.** **QA's read of the pair in the making (`ZeDUI/qa/next_pair_20261223/qa_read.md`): 16 faults in the code of 346 to 352 and 12 that the live pair has too.** Each is mended or answered here; each mend was read again by somebody who had not made it. On both lines but where it says so.
    - A1, the name color on a server: in item 352.
    - Lists side by side. The one crate on show, picked too, keeps its name, weight, view button and Filter (A2). On a controller the stops go with the lists when they close (A3); the one list left of two is walked cell by cell, its rows in sight (A4); and Left and Right go to the list on that side, where the last list's stops lay over the first (found beside A4).
    - An object's card that pushes lists out gives the same ones back when it closes, whatever order the crates came to stand in (A6), and all of them when there was room for one only. One out of reach or locked is left out; crates he picks himself meanwhile are his own.
    - On a controller: Down and Up walk the whole of the Equip tab's card (A5). A pause from the watch, the belt or a pop-out can be ended with the controller again (B5). Install furniture from an item's menu gives the controller to the piece at once (B6). A long letter no longer jumps back to its first line (B8). In the main menu A opens the keyboard on every field: a Workshop item's title and change note, a page's text and Find on Mods, Load order and Load after (B7). A question there keeps the hand on its answers, so Left in Load game no longer goes to a save behind Delete.
    - Sandbox presets: Save is gray while a name has a letter Windows allows in no file (A7). A preset whose file cannot be written says so, and the settings stay as they were set (A8).
    - The Files tab and a conflict's card say so when ZeD picks still holds an old copy of a file (A9).
    - Animals: a page lists only the traits its kind can have (A10), Small eggs and Restless say what the game does (A11), and the page names the breed in the player's language, "Angus Cow" and not "angus Cow" (A17, Build's own find). Milk is in liters, and "Last milked" counts in hours: the card said "0/7 ml" for seven liters and "-719520h ago" on a cow nobody had milked (A18, seen on the look at A17). Anxious and Low fertility stay as they are until the director says (they work the other way round in 42.23).
    - A belt box under the pointer says its name at once (A13). "Max weight" never showed and is gone, and so is "Key ID", which only another mod's recipe could show (A14). A refusal says "Your text is kept" only where something was typed (A15).
    - The Livestock Trailer: where an animal stands has a line of its own (B1). The Survival Guide's tables end above the foot of their page (B3) and its TV page lists only stations that are on the air (B4). The console's scratchpad: Shift with Enter makes a new line (B2).
    - A count of one reads as one in 30 more lines, "1 error", "1 page", "1 egg" (B9 and its like).
    - The right-click menu: a row named after a thing draws the thing. "Single Bed with Black Frame" had the gun of "Single", "Blue Armchair" the paint (B10).
    - Options, Button map and test and Game sounds: the first page's Find field is off them (B11, S82 of the status check).
    - The Lite look: a device's Off and On stand clear of each other (B12).
    - The second read (QA, Dec 24, table C of the same paper) found what those mends had left or made, and it is mended too. Paused with both windows shut, A on the belt's bag button no longer leaves a controller with dead buttons (C1). In Rename (Load game, Documents, Notepad) Left keeps to the question and its field (C2). A seat one can sleep in, "Blue Comfy Chair" or a couch, draws itself and not a bed (C3), and a clothing dryer's row the dryer (C4). "Your text is kept" is said only where he changed the words ZeD had filled in (C5). Lists a card pushed out come back after a turn to another crate, and after an item's card looked at in between (C7). On a controller, Put in brings its whole row into sight (C8). The controller's keyboard works in a paused game (C10).
    - Not here: A12 is in the Loadouts add-on's own file (`ZeD_JournalLists.lua`), which is its own Workshop item. A16 waits in 354.

354. **OPEN, small, for the pair after.** **What the read of 353 found and left (Dec 24 2026).** All older than this pair, none loses anything.
    - A low window scrolls its strip of tabs and the controller's stops on it do not (A16): every move into the strip goes to the tab on show, but Right out of a scrolled strip can land lower than the tab.
    - Controller, lists side by side: Left or Right from a row further down than the end of a shorter list goes past that list (C6).
    - Paused, controller on the belt: A on a light in "In your bags" switches it at once (C9), where everything else on the belt waits for the game to run.
    - The mouse on an open right-click menu: the row of the list behind it lights up and the foot line names it (B13, seen by QA on 1.1.9).
    - On a controller, a clothing part's key on an item's card stays a stop after it has scrolled out of sight (`ItemCard.lua`, getZoneDockElements); a bag's list alone in Grid view, entered by the bumpers: A held with Left or Right can mark the first cell only (`InventoryRenderer.lua`, padPaint); after a Ctrl-click with the mouse the mark on the row shows only once the D-pad moves; a row the wheel scrolled out of sight is not scrolled back to.
    - The main menu: a question opened with the mouse and then answered with a controller starts on the window's first button, not on the question; Delete on a sandbox preset whose file is read only does nothing and says nothing; two mods that give a setting the same name make the page count one change that is none.
    - The Workshop description's editor: a block of text taller than the editor's middle column cannot be edited.
    - A World window whose pushed-out list is out of reach when the card closes keeps its wider width.
    - Found by the mends of 358, by reading: a list put away beside a tab keeps its rows and its view button as controller stops though nobody sees them, so X on one could move a thing unseen (`ZeD_WorldWindow.lua`, _listStopsRefresh; the Character window's `_mainInvMake`). The first to take in the pair after.
    - The word "Empty" on a trailer's box, a vehicle's part and two more places is the verb in Spanish, Italian, French, Portuguese and Russian (`Fluid_Empty`), as Open was. A baby's row in Korean can end in a comma.
    - F22 (QA, found after the one test, live in 1.1.9 and 1.2.5): on Load order with a controller, Down never reaches the last button of a long separator's pane, Replace separators with folders; the mark falls out of the pane into the mod list. A folder's page on Mods has the same squares. Mended and its sim passes on a private copy (hold-after-v12, hold-after-st, Dec 24); it goes in with the pair after. Press then: `ow_menu_many.lua`, and a folder of some 50 mods on Mods.
    - F23 (QA's two-player runs, live in 1.1.9 and 1.2.5): with Ping Items! Friends! on, every ping wrote errors in the log and on the Error note, because ZeD asked that mod's own chat message for functions it does not have. The line itself was right. Mended and its sim passes on the same private copies; it goes in with the pair after. Press then: a ping from a friend, no new line in the log.
    - F24 (QA, live in 1.2.5, the same line in 1.1.9): a bench's row in the right-click menu showed the picture of what the click landed on, the ground or the crate in front. The row's own thing is asked first now, and a floor gives no picture. Mended and its sim passes on the same private copies; it goes in with the pair after. Press then: a right-click on a spinning wheel's square, once on the ground and once with a crate in front.
    - The admin's Tools row right after joining (QA, seen on 1.1.9): the Overseer said yes, small, in the pair after; punch 360.
    - Load game: after a save far down the list is deleted with the controller, the hand is on the newest save, out of sight, and the next A would play it. Documents picks its first note the same way. In Memoriam and Join are mended (358).
    - A player's role changed twice within two minutes by two staff members: the row can show the first change until the two minutes are over.
    - The trade card has no lines between your own rows now and keeps them between the other player's, so the two sides look a little uneven. For the director's eye.
    - The Livestock Trailer's card at half width: a few names (Ukrainian, Polish, Romanian) are cut to nothing but dots beside a long state. Leaving the state's word out there and keeping its dot is a look for the director.
    - The main menu with a controller: after Apply in Options the hand can stand on the gray button; the quit question starts on the menu's first row when the controller is taken up under it; the desktop's picker starts on the first color, not on the one in use. The hand covers the end of "Preset name:" at 1280x800.

356. **ITS CRAFT MEND ONLY (K3): BUILT Dec 24, sims pass (`craft_walk_sim.lua`, new) and seen in the game on both lines (`look_across.lua`: 1.1.9, 1.2.5 and the pair before the mend make nothing in every case of the wheel and the block, both lines with it make all of it). In this pair, with 346 to 353, by the director's word of Dec 24 2026: "Put the craft mend in this pair". The rest of 356 waits for the pair after.** **A craft at a bench across the room ran its whole time and made nothing. Both lines, no other mod needed; live in 1.1.9 and 1.2.5.**
    - With a crate beside him and a bench more than 3 tiles away, picked by its right-click, Craft walked him there, ran its whole time and made nothing (seen in the game Dec 24 with the real buttons, 0 of 2 at a spinning wheel; a recipe that needs that very bench, such as the wheel's, the loom's or the quern's, has Craft live from there). The game refuses a craft when any container it was given is more than 2.5 tiles off at its end, and its walk to a bench throws away the moves queued before it.
    - Now he takes what the craft needs first, walks, makes it and the tool goes back. No way to the bench, too dark or too heavy: he says so and nothing runs. One new text, "There is no way to get there.", in 28 languages.
    - At a chopping block that far off, its any-surface recipes had Craft gray over ingredients all green, and a press on the gray button started them all the same. Craft is live there now, he walks and makes it.
    - The espresso machine works from beside it too, so with a controller as well.
    - A third read, before it joined this pair, mended six small things in it. Refused at the bench (too dark, a thing gone), what he fetched goes back to its crate. A batch that wants all of one metal brings whole crafts of one. The rest of a tube or a bottle goes back too. A mod's own batch stops at what he can carry, and says so once. The way round a wall no longer loses the bench he picked. A tool from the floor stays on him, and is not laid down at the bench.
    - A last read ran it on the game's own files and found eleven more, all mended. Shutting the World window to watch him go, or speeding the game up, no longer ends the craft: the bench is kept until it is made, and the game slows to speed 2 for the walk. Cancel on the way stops him, and what he fetched goes back. A batch of small pieces, of things used up whole (hemp bundles) or of iron beside iron tongs brings enough for all of it, and scraps of a metal too few for one bar stay in the crate. A thing off a car's seat stays on him and no longer holds up the rest.
    - And the card's band looked through the whole queue once for each craft of a batch, every frame, in 1.1.9 and 1.2.5 as well for chosen ingredients beside the bench: once a frame now.
    - The game shows it: `look_across.lua` on bridges-12 (`whole_run.py 0 --look look_across --nodebug --wait 15 --gamecam`), with the real buttons.

358. **BUILT Dec 24, sims pass; each mend was read by a second reader who tried to break it. For the version after 1.1.9 and 1.2.5.** **What QA's one test of the pair found (`ZeDUI/qa/next_pair_20261223/one_test.md`, on main): 21 findings, 18 of them live in 1.1.9 and 1.2.5 too.** F1, F15 and F16 (Maps) went with 351's first build. On both lines:
    - F20, the one that mattered most: a server that asks everyone to agree on joining showed its rules under their own dark cover, and a click on I agree did nothing. The rules lie on top now.
    - F5: with a controller and two lists side by side, Down past the last row landed on buttons nobody sees and A moved everything. They are gone while the lists are side by side, rolled up or put away.
    - F8: B on a machine's popped-out face gives the controller back to the window it came from; so does the oven's own window.
    - F7: every window of the main menu opens with a control marked, also when the controller is taken up later, and in a question the hand starts on the answer that loses nothing. A server just saved comes into sight with the hand on it. Found while checking it, and live: with two saved servers on one address, Remove on the second took the first and its accounts. It takes the one it names now, also when the other tab is clicked while it asks (that click does nothing), and the hand goes on to the row in its place, in Join and in In Memoriam. Occupation and traits: Up from Next goes back to the lists when no chosen trait is left.
    - F10: a click on another note, report or list row under Rename or Delete no longer changes which one it is. The same for the account name on Host while Delete player asks, by a real click and by the controller's keyboard too.
    - F2: Down reads a long list on an object's card to its end and then the foot; Up from the foot goes to the last row on show. Stations the same.
    - F19: he turns on the spot, and the World window shows the crate he faces once the turn is over. A crate he picks himself in between stays, and a move never changes the list, not even a nail's, a door's or a stove's switch, which are over within a moment. One small limit: when any work ends while he is still in the middle of a turn of his own, the list stays where it was until he turns again.
    - F18: a role changed from a player's card shows there at once.
    - F13: Join, Saved, with nothing saved shows no public server. F14: a skill book's name stays readable in a narrow list, its marks give way. F9: crafted beds, prison beds and makeshift mattresses draw the bed in their right-click menu. F11: long names on the Livestock Trailer's card no longer run through the words beside them. F17: Warning Points stands clear of Add XP. F12: the controller's keyboard shows when the name it offers is selected. F3 and F4: Back on an animal in no pen says where it goes; a lamb says Baby once.
    - F6 and F21, words in every language: the line under a recipe not yet learned is a sentence again; Open on a button is a press and not a state.
    - QA's small looks: Conflicts no longer says "keeps the other 0 shared files"; the Profiles line fits in Large text at 1280; the guide's TV page has no head over a single sentence; the Messages icon dims with the rest of the HUD behind Options on a server; B at a question goes back to the button that asked; on a watch's card Up from the hour keys goes back to SET.
    - Not mended: the hand over the end of "Preset name:" (it needs more room on that line). What else was seen on the way is in 354.

359. **BUILT Dec 24, sims pass (`plain_time_sim.lua`, new). For the version after 1.1.9 and 1.2.5.** **The director, Dec 24 2026: "the fuel timer showing how much generator power how much fuel a fire has left in it, those things, instead of being the format that it is in, can it just be a simple time format?", then "Change all of them to the plain time" and "Put it in this pair".** About 30 places: the fire's card, the generator, the propane grill, oven and microwave, food that cooks, a recipe's time, a machine's time for one item, chat's slow mode, the staff's cards, Join, the uptime and more. No unit after the time. What is told in words has whole words ("3 hours ago"). A generator says days from 100 hours on. **His answer on the three choices, Dec 24: "Go with Build's picks on all three":** a craft's time and a fuel's time both stand plain, with no mark of a clock; "3 hours ago" and "every 15 minutes" and "20 minutes each" are whole words.
    - The forms: hours and minutes 1:20, less than an hour 0:45, no 0 before the hours (7:30, not 07:30), no "hrs". A recipe, chat's slow mode and leaving a server count minutes and seconds the same way (3:20, 0:47). The marks under a fire's bar read +2:00, +4:00, +6:00. A fire past a day stays in hours (30:05), a generator says "5 days" from 100 hours on. A generator that is off with fuel in it, or that uses none, reads --:--. The choices for a repeated server message are 0:15, 0:30, 1:00 and 2:00: as words they need a second row on the narrow card.
    - One rule for time that is left (`ZeD.hmLeft`): a part of a minute counts as a whole one, on a fire, a generator, a grill, an oven and food alike. 0:00 says that nothing is left; a fire that still burned could read 0:00 before.
    - **The plain zero, the director's pick, Dec 24 2026, about 6 PM: "Plain zero now (Recommended)"** (picture d1 in `qa_whole/pictures_359`). The two number fonts had a dot in the zero, and at 1280x800, less so at 1080p, the dot filled it and it read as an 8: +0:08 read +8:08, 100% read 188%. Both fonts have a plain zero now, on both lines (`sec1.png` and `stat1.png`, baked by `ZeDUI/tools/fonts/bake_sdf.py`); no other letter and no width changes.
    - **Three places the readers found, Dec 24 2026, about 6:30 PM:** one span stood two ways, or read as a time of day. The staff's repeat choices are the bare numbers with the word once after them ("Repeat every [15] [30] [60] [120] minutes"), like "every 15 minutes" under them. An account's time played in Join is in words ("12 hours played"), beside the date and time it was last on. The microwave's line is in words ("55 seconds left"), for the food under it counts hours and minutes; its own glass and the large Timer of the simple look keep 0:55. Where the line has no room on one row, the time goes under it. New texts in 28 languages, read once by native-level readers.
    - Left as they are: Romanian after 20, Russian and Ukrainian at 21, 31 and 41 want another form of the word that the game's text table cannot give.
360. **MENDED on private copies Dec 24, for the pair after (hold-after-v12, hold-after-st). QA's note, the Overseer's yes the same evening.** On a server, an admin's right-click menu had no Tools row until the Admin tab had been opened once.
    - Why: the game's own `isAdmin()` holds the player's role against the list of roles, and a client has that list only after asking for it. The Admin tab asked; joining did not.
    - Mended in `ZeD_Admin.lua` (`rolesOnce`): whoever may read the list asks for it once after joining, or once such a role is given while playing. No answer: one more try a minute. Players without that right, and single player, never ask. `admin_sim.lua` has a part for it.
    - Press then, on a server: join as admin, right-click the ground without opening the Admin tab, the Tools row is there; a player made admin while on gets it within a few seconds; a plain player never does.
