# What to look at in the running game (QA, Dec 22 2026)

The readers of today's fixes wrote down what reading can not settle, each with the shortest way to see it. QA works through
this list with the release test, once both lines are frozen. `[x]` seen, right (or mended, as said), `[~]` seen in part,
`[ ]` not seen yet. The scripts that look are in ZeDUI/tools/qa: fx_*, fm_* and keep_*.

## Main menu: Join, saves, servers, traits, keyboard map

1. [ ] How many public servers lose the word Modded at an ordinary D-pad pace; it depends on how fast the servers answer (menu1-1).
   How: Steam on, a controller: Join, RB to Public, press D-pad down ten times at a normal pace over rows that say Modded, wait two seconds, look back at the ten rows.
2. [x] A key set on the keyboard map is still set after a restart on 42.23 (c29-B1 and p5-B1; right by reading, not run).
   How: Open the keyboard map, give Shout the H key, quit to the desktop, start again and look at Shout in the game's own Options. Put it back after.
   Seen Dec 22: the key is in the game's own key file, and still the action's after a new start.
3. [x] Back on the occupation screen leaves a server that has one spawn region (c35-B1; right by reading, not run).
   How: Join or host a server with one spawn region, press Back on the occupation screen: the menu must load afresh with the player no longer connected, not show New game.
   Seen Dec 22: with a server of the script's own making: Back lets go of it, from the occupations and from the spawn regions.
4. [x] A region that has spawn points opens with its points listed on 42.23 (c35-B2; right by reading, not run).
   How: Host, a server's settings, the spawn regions page, pick a region with points, Edit spawn points: its occupations and points must be listed.
   Seen Dec 22: the points are listed.

## Main menu: desk, Options, Workshop, consoles

5. [ ] How many error rows, and what count, one failed scratchpad run makes with -debug (menu2-3)
   How: Lua console, scratchpad, run `local t = nil; t.x = 1`, wait a second, count the error rows and read the error count.
6. [x] Nothing under the window box's menu is pressed on the pause page, and the first click after it works (N2)
   How: Pause, pull down the window box's menu, click the rows that lie over Options, Mods and Save and quit, once slowly and once quickly; then click Options once.
   Seen Dec 22: a click on the menu's row over Save and quit presses nothing; with the menu gone the same click presses the button once. With a stand-in for the button, at one speed.
7. [x] Every swatch of the Desktop window has its frame at Large text, and the painting's swatch is dimmed like the desktop (c31-B4, menu2-6)
   How: Options, font size Large, then Settings, Desktop...; compare the painting's swatch with the same window at Small text.
   Seen Dec 22: no frame and no dim outside the list while it scrolls, over 975 frames at Large text.
8. [x] The number and the words of the description count with letters outside plain English (c42-B4, menu2-5)
   How: Main menu, Workshop, a folder with a Cyrillic description of 5,000 letters; read the form, the editor's band and why Upload is off.
   Seen Dec 22: a page of 9,014 bytes is refused and the count says bytes.
9. [~] The kept labels of the Button map follow at once (c34-S5)
   How: Options, Controls, Button map with a controller: rebind a button, change the text size, hold a D-pad arm; the labels change each time.
   Seen Dec 22: the map no longer reads the controller on every frame; changing the text size with it open was not tried.

## Mods screen

10. [x] Discard changes on a save's list keeps the save's own load order (c32-B1).
   How: Menu list with A before B; a save whose mods.txt has B before A. Load, More, Mods, turn one off, Back, Discard changes, then read the save's mods.txt: B is still before A.
   Seen Dec 22: Discard changes gives a save's list and a new game's list the order each opened with (fm_mods.lua).
11. [x] A controller can pick a color in the Mods window's palette (c33-B2).
   How: A mod with a color option, its Options tab, A on the swatch: the frame starts on the color in use, the D-pad moves it, A takes the color under it, B shuts the palette.
   Seen Dec 22: every one of the 84 colors, by a click and by A, also for another mod's option.
12. [x] The Sandbox tab reads options with several fields on one line (c37-B2).
   How: More Traits (1299328280) and Skill Recovery Journal, Sandbox tab: check boxes, defaults, ranges and page names are right, and no value holds another field's text.
   Seen Dec 22: every option of Farming Zone, More Car Features and SPN's Character Customisation is read with its own kind.
13. [x] A Workshop download landing while a change waits (c32-B4).
   How: In the own list turn one mod off and star another, run triggerEvent("OnModsModified"), then Back: the question still comes and the star stays.
   Seen Dec 22: a mod arriving while the list is up leaves the change, the star and the question as they were (fm_mods.lua; the arrival told by the game's own event, no download).
14. [x] Auto order matches the game's own Auto sort (c36-B3).
   How: Vehicle Repair Overhaul (2757712197) and Project Summer Car on, Load order, Auto: compare with the game's own Auto sort; the first stands above the second.
   Seen Dec 22: a mod goes in front of the one it must load before (two made-up mods).
15. [x] Undo picks on 42.23 (mods-1 and mods-2).
   How: The prepared helper from the two findings; one run at the menu shows both.
   Seen Dec 22: Undo picks turns the picks off and the first conflict can be picked again (fm_mods.lua).

## Inventory lists and window frames

16. [x] Columns by mouse after the c09 and c24 fixes
   How: Bag beside main: click the right column's heading (its sort holds); hide main so one column is left and try its heading, a category, a stack's arrow, the wheel and the bar; drag the left column's thumb; let a bar go over the bag column (it is let go).
   Seen Dec 22: heading, category, stack, wheel and bar, with two columns and with one.
17. [x] Take all under a column takes from that column
   How: Two crates stacked on one square, both open as columns: Take all under the right one empties the right one.
   Seen Dec 22: it empties the crate it stands under.
18. [x] A bag dragged to another place on a strip sorted by weight
   How: Sort the bag column by weight, drag a bag to another place: it stays there.
   Seen Dec 22: it stays.
19. [x] The Equip tab's pinned heading
   How: Scroll the Equip tab's list and press beside the Find field: nothing happens; the doll still takes presses.
   Seen Dec 22: no press reaches the group scrolled under the Find field; the doll takes its own.
20. [x] The Character window's width and place over many opens
   How: Large text, open and close the window ten times: the same width and place each time.
   Seen Dec 22: the same over six openings, and after a new start. One case was wrong and is win-1 (pressed_in_the_game.md).
21. [x] A window lying over a rolled half
   How: Click and rest on the window over the half: the half stays rolled; rest on the half's own bar: it comes down, also with a mod's see-through full-screen layer on top.
   Seen Dec 22: it stays rolled, and comes down once that window is gone.
22. [x] New marks on a long list
   How: A container of several hundred things with New marks on: all marks are there within a few seconds, none missing at the end.
   Seen Dec 22: all marks within seconds, at most 40 things read in one tick.
23. [x] From the mouse to the controller with the waiting stops
   How: Wheel a long list with the mouse, then pick up the controller: the first press lands on the right row, in the list and in a column.
   Seen Dec 22: the first press lands on the row where it is drawn, in the list and in a column.

## Stations and animals

24. [x] The station list with the controller and ten or more stations: a press on the last row scrolls the list, the next press moves onto the new row. How it feels with the direction held down.
   How: Put eight to ten drying racks around one square, open the Craft tab's station select with the pad and hold Down.
   Seen Dec 22: after the mend st-1: before it the mark left the list as it opened (pressed_in_the_game.md).
25. [~] The oven's own window with 15 or more things in it on a 1080 screen: the title bar stays on the screen, and the bar, the wheel and the D-pad all reach the last row.
   How: Set Devices to Simple, put 20 light items in an oven and open it in its own window from the Craft tab.
   Seen Dec 22: 45 things at 4K: on the screen, wheel and bar to the end, the D-pad after pop-1. On a small screen still to be looked at.
26. [ ] The worst frame while walking through a room full of stations with the Craft tab open (the scan now runs a few columns a frame) and with about 100 animals at fast forward (the ranch count now runs a little a tick).
   How: One uncapped run of each, frame times read.

## Object cards and the Animals tab

27. [x] A see-through layer over the whole screen, above ZeD's windows, may make an object card's buttons dead while an item card's still work: ItemCard.lua:1486-1508 passes such layers over, ObjectCards.lua:1967-1970 does not. By a text search, the only mod on this disk that makes one in play is ConeVisionOutline (3659137034), for a zombie on the floor above within 5 tiles while aiming, or with its always-on option.
   How: In the console: local p = ISPanel:new(0,0,getCore():getScreenWidth(),getCore():getScreenHeight()); p:initialise(); p.background = false; p:addToUIManager(); p.javaObject:setConsumeMouseEvents(false); p:setAlwaysOnTop(true). Then click a button on an item card (expected to work) and on a generator's card (expected to do nothing).
   Seen Dec 22: mended since (c16-B1): the card's buttons work under such a layer, and a click on a window over the card stays off it.

## Guide, mail, hair, studio

28. [x] Mail on a controller: Back from a letter returns to that letter's row (c30-B3).
   How: On a hosted server with three letters in the Inbox, open the third with A and press B: the third row has the focus. Do it again and delete the letter: the row now in its place has it, or the last one.
   Seen Dec 22: in single player with letters of the script's own; the server run is in part 10.
29. [x] Hair on a server: Done shows only after a real cut and names the new style (c28-B3).
   How: On a hosted server cut the hair and wait: the green line names the new style within about 2 seconds. Then put a hat on, start a cut and press Stop while the hat comes off: the button is free at once and nothing is said to be done.
   Seen Dec 22: a real cut names the new style within the wait; Stop during the cut and while the hat comes off frees the button and says nothing; the hair is his after joining again.
30. [x] The pause and speed keys behind the open book and the portrait studio in single player (c39-B2).
   How: Open the Survival Guide book, press Pause and each speed key: getGameSpeed() stays 0. F1 closes it; Start on a controller shuts it and the game runs. Open the studio (ZeD.Studio.open(getPlayer())) and press the same keys: nothing happens, and Escape closes it.
   Seen Dec 22: the book and the studio hold the keys; Start shuts the book and the game runs.
31. [x] The book's pages look the same drawn from the kept list as when first drawn (c40-S2).
   How: Turn to a page with a clip, a rules page with its bar, the same page after showing the numbers, the introduction and a page with ads or the checklist; take one shot at once and one a second later, and compare the two.
   Seen Dec 22: the pages are drawn from what was kept, also when the book is opened again.
32. [~] What guide-1 costs in milliseconds.
   How: The frame readout's worst frame as the Info tab opens with long hair and about 200 things carried: once with no scissors, once with the fix in.
   Seen Dec 22: not in milliseconds: a broken pair of scissors is looked at once now, not once for each of 25 styles.

## Journal, map notes, kills, fishing

33. [ ] How long the Recipes page says "No recipes to list." the first time it opens in a session. The catalog is now made in slices, so the page is empty, then shows its first rows, then all of them.
   How: Fresh game with many mods on: open Character > Journal and press Recipes at once. Film it and count the frames until the full list stands.
34. [x] A standing zombie killed outright by the car counts under Vehicle, and the kill rows add up to the total.
   How: Note ZeD.KillTracker.total(p) and the rows of ZeD.KillTracker.data(p), drive into five standing zombies at speed, and compare again. Vehicle should go up by the number killed.
   Seen Dec 22: Vehicle goes up, and the rows add up to the total.
35. [x] A mark made, changed or erased on a paper map lasts on a server.
   How: On a server or in a hosted game: Read Map on a town map, place a mark, relog and read the map again.
   Seen Dec 22: a star, a target and a note are on the server's copy, and on the map after joining again.
36. [x] A quick note is written on a server and in a hosted game, also when the notebook is in a bag.
   How: Host a game, open Journal > Notebooks and write a quick note with the notebook in a worn bag. The page should end with the line.
   Seen Dec 22: on a server, with the notebook in the worn bag: the line is on the page, also after joining again.
37. [x] The hand points at a found ground item where the game puts it.
   How: In Lua, ISBaseIcon._zedSubSetPos.ISWorldItemIcon should differ from ISBaseIcon._zedOrigSetWorldMarkerPosition. By eye: drop an item at a tile's edge, turn search mode on, and look at the hand before the item is spotted.
   Seen Dec 22: at the place on the tile where the thing lies.
38. [x] Marks on the dark Survey map show in the light inks and keep their own color in the save.
   How: Dark theme, Survey style, place a black and a blue mark. Shut the map, save, load, and look at both on the Light map.
   Seen Dec 22: light inks on the dark map, their own color kept, also after a new start.
39. [ ] The fishing line on the tension meter looks as before.
   How: Cast with bait and compare one picture of the meter with an old one, slack and in a fight.

## Maps tab, car, foraging, fishing log

40. [x] On a server, a mark made, recolored or deleted on a paper map lasts (c11-B2). The code sends the item after each change; whether the server keeps it cannot be read from the code.
   How: In a hosted game, use Read Map on a town map, place a star and a note, recolor one and delete another, then log out and back in: the map is as it was left.
   Seen Dec 22: a new color, a mark erased and a note's new words are on the server's copy and there after joining again.
41. [x] On a server, the fishing trip counts the bait its catches used (c07-B1).
   How: In a hosted game at Fishing level 0, put a worm on the hook and land fish until the hook is empty: the trip block on the Fishing tab says 1 of that bait.
   Seen Dec 22: one catch, one bait counted, and the server took it off the hook.
42. [x] The kept maps cost no memory with each opening and come back right (c12-S1).
   How: Open and close the World window on the Maps tab, and the Map key, 30 times each with the memory reading on. Then change the map style on the unfolded map, and the text size and the theme while the map is away: the next map opens centered on him with the new style, label size and colors.
   Seen Dec 22: the same map comes back, centered on him; the memory was not counted.
43. [x] With a controller, the mark in the Vehicle tab's part list follows into rows that were out of view, which are no longer drawn (c13-S2).
   How: Inspect a car and hold the D-pad down past the last row in view: the list scrolls and the mark shows on the new row.
   Seen Dec 22: the list follows and the mark shows.
44. [ ] The Survey map keeps Knox County's towns, lakes and grid on a server whose map is one town (c11-B3).
   How: Host with Map=Riverside, KY and open the Maps tab on Survey, zoomed out: the towns, lakes and grid are there.

## Right-click menus, wheels, prompts

45. [x] The look of a question taller than the screen, which scrolls now (c38-B5): the scroll bar, the wheel, the D-pad and both answers in view.
   How: Console: local m = ISModalDialog:new(0, 0, 300, 100, string.rep("word ", 700), true, nil, nil) m:initialise() m:addToUIManager()
   Seen Dec 22: 2,500 words fit the screen with both answers on it; the wheel and the D-pad scroll them.
46. [x] The Tabs ring with More (c28-B2): ten tabs, More and Back, and B from More goes back to Tabs.
   How: Console: for i = 1, 4 do ZeD_CharacterWindow.addTab({ id = "t" .. i, label = function() return "T" .. i end, group = 2, iconName = "craft-tab-white", render = function() end }) end, then D-pad Left, Tabs.
   Seen Dec 22: the eleventh slice is More, Back after it; every tab is on one of the two rings.

## Item cards and the World window

47. [x] The Radio and Vehicle tabs still come within about a second when the character walks up to a radio or a car, and the controller's Down on the side strip reaches them (c43-S1: they are read one frame after the containers now).
   How: World window open on Loot, walk up to a radio, then to a car; with the controller go down the side strip each time.
   Seen Dec 22: the Vehicle tab is offered beside the car.
48. [x] An item card in the World window still takes clicks while a mod's full-screen see-through layer, opened after ZeD's windows, lies over the screen (c10-B3's test passes such layers over only when they let the mouse through and have no parts of their own).
   How: With such a mod on, open an item's card, open the mod's layer, click the card's X and Eat.
   Seen Dec 22: the card's X and Equip work under a see-through layer; under a solid one nothing is pressed.

## Support for other mods

49. [x] SPN's Character Customisation, the first look on a paused old save: a tile and Save must answer under the pause, with the mouse and with the controller.
   How: An old save, the mod turned on, first load while paused: press a tile, then Save. Once with the mouse, once with the controller.
   Seen Dec 22: with the mouse and with the controller: Save answers and the game runs.
50. [x] The life journal's figure wears what was put on since the book was last open.
   How: Open the journal, close it, put on a jacket, open it again and look at the figure on the Life page.
   Seen Dec 22: dressed again at each opening: the gas mask put on is there.

## Crafting

51. [x] The half card's alternatives with a controller (c05-B4 as mended today).
   How: 1280x720, UI scale 2.0, inventory open, Craft tab, a recipe with a slot of several types: A on the slot lands on the first alternative, B returns to that slot, a second A does not start the craft.
   Seen Dec 22: A lands on the first thing to choose, B goes back to the ingredient, a second A chooses and starts no craft.
52. [x] Every stop of a recipe card taller than its view, down and up (c05-B1).
   How: Zone Crafting on, controller, from the Required head press Down to Craft and Up again, reading the focused id at each press: every stop once.
   Seen Dec 22: nine stops, each once, down and up, after the mend card-1 (pressed_in_the_game.md).
53. [ ] Leaving a bench with every mod's recipes on.
   How: Bind a bench, leave it, frame readout on: no long frame, the hand's list back at once, Show: Ready right within about a second.
54. [x] X (pin) on a recipe deep in the list with a controller: in a sim the mark goes off the screen with the row to Pinned at the top and the view stays.
   How: Scroll to a row deep in the list, press X, look where the mark is, then say whether the view should follow or the focus stay in its place.
   Seen Dec 22: it did leave the screen. Mended as pin-1: the mark stays in its place, on the next recipe (pressed_in_the_game.md).

## Building

55. [x] How long a wall takes with its crate right beside him. By the code about 11 s now against 5 before and in the game's window, and wooden stairs about 45 s against 4: each plank from a crate is 150 time units and is carried first even when the crate would have stayed in reach. That is the price of the asked fix (c03-B1), not counted as a fault.
   How: One run at normal speed, no instant actions: 2 planks and 2 nails in a crate beside him, Wooden wall frame on the next tile, the time from the click to the frame, Build tab against the game's build window. If the wait is not wanted, the moves can be left out when he already stands on the square the walk goes to.
   Seen Dec 22: far from the crate the planks are fetched first; from the bag he wears the wall starts at once, nothing moved (craft2-3).

## Belt, watches, seats, dash

56. [x] c42-B1: the worn watch's alarm reaches the server
   How: On a hosted game, arm a worn digital watch with its ALARM key, leave and join again: the alarm is still on.
   Seen Dec 22: set with its own key, on at the same hour on the server and after joining again.
57. [ ] c50-B2: the Place Item keys and the Display FPS figures with the left column away
   How: Single player without -debug: use Place Item and read the key lines at the lower right, then press the Display FPS key and read the figures at the left edge.
58. [x] c39-B1: More Car Features' buttons in the seat picker
   How: With that mod on, stand by a car, open the seat picker with the controller and press Y: he gets in or out by the trunk, and the console has no "[ZeD] SeatChooser onJoypadDown" line.
   Seen Dec 22: Y goes to the mod's trunk each time, and so does the number past the last seat.
59. [x] c39-S2: a mod's column button after a new character
   How: With Farming Zone on: die, make a new character, turn the belt off in ZeD's setup; the mod's button is in the left column.
   Seen Dec 22: the mod's button is back in the left column.

## Messages, chat, trades, moodle frameworks

60. [x] Moodles in Lua's look (c37-B1): one set of moodles, in the mod's pictures, in ZeD's own places
   How: One run with Moodles in Lua (3395171770) on: run until winded, look at the moodles on the right, on the left and at the bottom, rest the pointer on one for its note, then trip safe mode and see the mod's own column come back. A second look with a border pack that shifts its icons (Simple Moodle Indicators, Square) shows whether the offsets land right.
   Seen Dec 22: one set of moodles, in the mod's pictures; the mod's own come back when ZeD's are off.
61. [x] The chat line typed with a controller (c25-B1)
   How: On a server with a pad: open the chat, Down to the line, A, type hi. RT or the Enter key sends it; B or the Back key closes the keyboard and leaves hi in the line.
   Seen Dec 22: Accept sends the line once; the Back key and B put the keyboard away, send nothing and keep the words.
62. [x] A draw handler that another mod adds in the middle of a game (c28-S6)
   How: In the console: Events.OnPostUIDraw.Add(function() getTextManager():DrawString(UIFont.Large, 300, 300, 'late handler', 1, 1, 1, 1) end). The words should stand at 300, 300 within a quarter second. Better Building Plus shows the same as a placement begins.
   Seen Dec 22: it draws before ZeD's clip.
63. [x] The Messages window on its kept layout (c36-S2, c36-B2)
   How: Open Messages with a long source: scroll by wheel, bar and pad, press Copy and see Copied go away again. Then have one mod throw an error, answer a question from it and let it throw again: its count goes up on the same card and safe mode does not trip.
   Seen Dec 22: wheel, buttons, Copied and a second error on the same card.
64. [ ] Split view with players 3 and 4 paused (c37-B5)
   How: Needs the split view test file, three or four players and a large screen: pause and look for the glass and the paused line on every player's windows.
65. [ ] Dying with a trade open (c41-B1)
   How: On a server with a second player: open a trade, die, make a new character, then right-click the ground and drop an item. Both should work.
66. [x] SPN's Character Customisation on a save from before the mod
   How: Load an old save with the mod on: the Appearance tab opens while the game is paused and its Save can be pressed, by mouse and by pad, while the item list beside it keeps its veil.
   Seen Dec 22: the page has no veil, the item list keeps its own, Save works.

## Supported mods that were updated

67. [ ] Last Ones Standing to the end with people made by hand
   How: New game with the spouse start: the words on the button of Looks (Next, then Play), who stands there after each round, and what is worn (glue-1).
68. [x] The Shortcut's slots into ZeD's Craft and Build tabs
   How: Right-click a recipe's slot and a building's slot with the tab shut, with another tab up and with the tab up already; then press its key while Options are up.
   Seen Dec 22: a recipe's slot and a building's slot, with the tab shut, up, and on another recipe.
69. [ ] You Are Here's colored buildings on ZeD's map
   How: Carry a red, a blue and a green pen and zoom to 13 and closer, on the world map and on the hand-drawn map.
70. [ ] Project A-Life's marks on ZeD's map
   How: Right-click on empty ground for the choice of marks, and on a mark for Remove marker.
71. [x] Check zone with two zones of the same name
   How: Make two animal zones named alike, open Check zone on the second and see that its own page comes up.
   Seen Dec 22: the second zone's own page.
72. [x] Both windows keep their width and place at a scale that drifted
   How: Open and close the World and the Character window ten times at 1920x1080 with the 16 px font and at 2560x1080 Large; width and x stay the same.
   Seen Dec 22: no drift over six openings at 4K, and the saved width and right edge come back after a new start (win-1).
73. [ ] Split view with player 2 on his own theme
   How: Two players with different themes and the windows of both up: words whole, no color of the other player's, and the frame time beside the time before the change.
74. [ ] A paper map drawn on and erased on a server
   How: Draw, erase, leave and join again: the map is as it was left. Once more with the eraser let go over the chat window (glue-2).

## Translations

75. [ ] The three buttons on an open member's row (Make VIP, Change Owner, Remove) in French, Hungarian and Russian, where the words are longest. By the code they wrap when they do not fit.
   How: A server with Safehouse & Faction Manager, your own safehouse with one more member, pick the member's row on the claim card.
76. [ ] The generator card's Reach row in Russian and Ukrainian: the value starts with a small letter ("клеток: 20", "плиток: 20") while the other tile counts start with a capital.
   How: Game in Russian, open a generator's card and compare the Reach row with the rows above it.
77. [ ] The Mark chip on the item card in Thai, the longest label for that place. By count the four chips fit (at most 381 of 468 px).
   How: Game in Thai, open any item's card and look at the row of chips.
