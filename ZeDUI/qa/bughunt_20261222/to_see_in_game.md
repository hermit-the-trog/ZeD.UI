# What to look at in the running game (QA, Dec 22 2026)

The readers of today's fixes wrote down what reading can not settle, each with the shortest way to see it. QA works through
this list with the release test, once both lines are frozen. `[ ]` not seen yet.

## Main menu: Join, saves, servers, traits, keyboard map

1. [ ] How many public servers lose the word Modded at an ordinary D-pad pace; it depends on how fast the servers answer (menu1-1).
   How: Steam on, a controller: Join, RB to Public, press D-pad down ten times at a normal pace over rows that say Modded, wait two seconds, look back at the ten rows.
2. [ ] A key set on the keyboard map is still set after a restart on 42.23 (c29-B1 and p5-B1; right by reading, not run).
   How: Open the keyboard map, give Shout the H key, quit to the desktop, start again and look at Shout in the game's own Options. Put it back after.
3. [ ] Back on the occupation screen leaves a server that has one spawn region (c35-B1; right by reading, not run).
   How: Join or host a server with one spawn region, press Back on the occupation screen: the menu must load afresh with the player no longer connected, not show New game.
4. [ ] A region that has spawn points opens with its points listed on 42.23 (c35-B2; right by reading, not run).
   How: Host, a server's settings, the spawn regions page, pick a region with points, Edit spawn points: its occupations and points must be listed.

## Main menu: desk, Options, Workshop, consoles

5. [ ] How many error rows, and what count, one failed scratchpad run makes with -debug (menu2-3)
   How: Lua console, scratchpad, run `local t = nil; t.x = 1`, wait a second, count the error rows and read the error count.
6. [ ] Nothing under the window box's menu is pressed on the pause page, and the first click after it works (N2)
   How: Pause, pull down the window box's menu, click the rows that lie over Options, Mods and Save and quit, once slowly and once quickly; then click Options once.
7. [ ] Every swatch of the Desktop window has its frame at Large text, and the painting's swatch is dimmed like the desktop (c31-B4, menu2-6)
   How: Options, font size Large, then Settings, Desktop...; compare the painting's swatch with the same window at Small text.
8. [ ] The number and the words of the description count with letters outside plain English (c42-B4, menu2-5)
   How: Main menu, Workshop, a folder with a Cyrillic description of 5,000 letters; read the form, the editor's band and why Upload is off.
9. [ ] The kept labels of the Button map follow at once (c34-S5)
   How: Options, Controls, Button map with a controller: rebind a button, change the text size, hold a D-pad arm; the labels change each time.

## Mods screen

10. [ ] Discard changes on a save's list keeps the save's own load order (c32-B1).
   How: Menu list with A before B; a save whose mods.txt has B before A. Load, More, Mods, turn one off, Back, Discard changes, then read the save's mods.txt: B is still before A.
11. [ ] A controller can pick a color in the Mods window's palette (c33-B2).
   How: A mod with a color option, its Options tab, A on the swatch: the frame starts on the color in use, the D-pad moves it, A takes the color under it, B shuts the palette.
12. [ ] The Sandbox tab reads options with several fields on one line (c37-B2).
   How: More Traits (1299328280) and Skill Recovery Journal, Sandbox tab: check boxes, defaults, ranges and page names are right, and no value holds another field's text.
13. [ ] A Workshop download landing while a change waits (c32-B4).
   How: In the own list turn one mod off and star another, run triggerEvent("OnModsModified"), then Back: the question still comes and the star stays.
14. [ ] Auto order matches the game's own Auto sort (c36-B3).
   How: Vehicle Repair Overhaul (2757712197) and Project Summer Car on, Load order, Auto: compare with the game's own Auto sort; the first stands above the second.
15. [ ] Undo picks on 42.23 (mods-1 and mods-2).
   How: The prepared helper from the two findings; one run at the menu shows both.

## Inventory lists and window frames

16. [ ] Columns by mouse after the c09 and c24 fixes
   How: Bag beside main: click the right column's heading (its sort holds); hide main so one column is left and try its heading, a category, a stack's arrow, the wheel and the bar; drag the left column's thumb; let a bar go over the bag column (it is let go).
17. [ ] Take all under a column takes from that column
   How: Two crates stacked on one square, both open as columns: Take all under the right one empties the right one.
18. [ ] A bag dragged to another place on a strip sorted by weight
   How: Sort the bag column by weight, drag a bag to another place: it stays there.
19. [ ] The Equip tab's pinned heading
   How: Scroll the Equip tab's list and press beside the Find field: nothing happens; the doll still takes presses.
20. [ ] The Character window's width and place over many opens
   How: Large text, open and close the window ten times: the same width and place each time.
21. [ ] A window lying over a rolled half
   How: Click and rest on the window over the half: the half stays rolled; rest on the half's own bar: it comes down, also with a mod's see-through full-screen layer on top.
22. [ ] New marks on a long list
   How: A container of several hundred things with New marks on: all marks are there within a few seconds, none missing at the end.
23. [ ] From the mouse to the controller with the waiting stops
   How: Wheel a long list with the mouse, then pick up the controller: the first press lands on the right row, in the list and in a column.

## Stations and animals

24. [ ] The station list with the controller and ten or more stations: a press on the last row scrolls the list, the next press moves onto the new row. How it feels with the direction held down.
   How: Put eight to ten drying racks around one square, open the Craft tab's station select with the pad and hold Down.
25. [ ] The oven's own window with 15 or more things in it on a 1080 screen: the title bar stays on the screen, and the bar, the wheel and the D-pad all reach the last row.
   How: Set Devices to Simple, put 20 light items in an oven and open it in its own window from the Craft tab.
26. [ ] The worst frame while walking through a room full of stations with the Craft tab open (the scan now runs a few columns a frame) and with about 100 animals at fast forward (the ranch count now runs a little a tick).
   How: One uncapped run of each, frame times read.

## Object cards and the Animals tab

27. [ ] A see-through layer over the whole screen, above ZeD's windows, may make an object card's buttons dead while an item card's still work: ItemCard.lua:1486-1508 passes such layers over, ObjectCards.lua:1967-1970 does not. By a text search, the only mod on this disk that makes one in play is ConeVisionOutline (3659137034), for a zombie on the floor above within 5 tiles while aiming, or with its always-on option.
   How: In the console: local p = ISPanel:new(0,0,getCore():getScreenWidth(),getCore():getScreenHeight()); p:initialise(); p.background = false; p:addToUIManager(); p.javaObject:setConsumeMouseEvents(false); p:setAlwaysOnTop(true). Then click a button on an item card (expected to work) and on a generator's card (expected to do nothing).

## Guide, mail, hair, studio

28. [ ] Mail on a controller: Back from a letter returns to that letter's row (c30-B3).
   How: On a hosted server with three letters in the Inbox, open the third with A and press B: the third row has the focus. Do it again and delete the letter: the row now in its place has it, or the last one.
29. [ ] Hair on a server: Done shows only after a real cut and names the new style (c28-B3).
   How: On a hosted server cut the hair and wait: the green line names the new style within about 2 seconds. Then put a hat on, start a cut and press Stop while the hat comes off: the button is free at once and nothing is said to be done.
30. [ ] The pause and speed keys behind the open book and the portrait studio in single player (c39-B2).
   How: Open the Survival Guide book, press Pause and each speed key: getGameSpeed() stays 0. F1 closes it; Start on a controller shuts it and the game runs. Open the studio (ZeD.Studio.open(getPlayer())) and press the same keys: nothing happens, and Escape closes it.
31. [ ] The book's pages look the same drawn from the kept list as when first drawn (c40-S2).
   How: Turn to a page with a clip, a rules page with its bar, the same page after showing the numbers, the introduction and a page with ads or the checklist; take one shot at once and one a second later, and compare the two.
32. [ ] What guide-1 costs in milliseconds.
   How: The frame readout's worst frame as the Info tab opens with long hair and about 200 things carried: once with no scissors, once with the fix in.

## Journal, map notes, kills, fishing

33. [ ] How long the Recipes page says "No recipes to list." the first time it opens in a session. The catalog is now made in slices, so the page is empty, then shows its first rows, then all of them.
   How: Fresh game with many mods on: open Character > Journal and press Recipes at once. Film it and count the frames until the full list stands.
34. [ ] A standing zombie killed outright by the car counts under Vehicle, and the kill rows add up to the total.
   How: Note ZeD.KillTracker.total(p) and the rows of ZeD.KillTracker.data(p), drive into five standing zombies at speed, and compare again. Vehicle should go up by the number killed.
35. [ ] A mark made, changed or erased on a paper map lasts on a server.
   How: On a server or in a hosted game: Read Map on a town map, place a mark, relog and read the map again.
36. [ ] A quick note is written on a server and in a hosted game, also when the notebook is in a bag.
   How: Host a game, open Journal > Notebooks and write a quick note with the notebook in a worn bag. The page should end with the line.
37. [ ] The hand points at a found ground item where the game puts it.
   How: In Lua, ISBaseIcon._zedSubSetPos.ISWorldItemIcon should differ from ISBaseIcon._zedOrigSetWorldMarkerPosition. By eye: drop an item at a tile's edge, turn search mode on, and look at the hand before the item is spotted.
38. [ ] Marks on the dark Survey map show in the light inks and keep their own color in the save.
   How: Dark theme, Survey style, place a black and a blue mark. Shut the map, save, load, and look at both on the Light map.
39. [ ] The fishing line on the tension meter looks as before.
   How: Cast with bait and compare one picture of the meter with an old one, slack and in a fight.

## Maps tab, car, foraging, fishing log

40. [ ] On a server, a mark made, recolored or deleted on a paper map lasts (c11-B2). The code sends the item after each change; whether the server keeps it cannot be read from the code.
   How: In a hosted game, use Read Map on a town map, place a star and a note, recolor one and delete another, then log out and back in: the map is as it was left.
41. [ ] On a server, the fishing trip counts the bait its catches used (c07-B1).
   How: In a hosted game at Fishing level 0, put a worm on the hook and land fish until the hook is empty: the trip block on the Fishing tab says 1 of that bait.
42. [ ] The kept maps cost no memory with each opening and come back right (c12-S1).
   How: Open and close the World window on the Maps tab, and the Map key, 30 times each with the memory reading on. Then change the map style on the unfolded map, and the text size and the theme while the map is away: the next map opens centered on him with the new style, label size and colors.
43. [ ] With a controller, the mark in the Vehicle tab's part list follows into rows that were out of view, which are no longer drawn (c13-S2).
   How: Inspect a car and hold the D-pad down past the last row in view: the list scrolls and the mark shows on the new row.
44. [ ] The Survey map keeps Knox County's towns, lakes and grid on a server whose map is one town (c11-B3).
   How: Host with Map=Riverside, KY and open the Maps tab on Survey, zoomed out: the towns, lakes and grid are there.

## Right-click menus, wheels, prompts

45. [ ] The look of a question taller than the screen, which scrolls now (c38-B5): the scroll bar, the wheel, the D-pad and both answers in view.
   How: Console: local m = ISModalDialog:new(0, 0, 300, 100, string.rep("word ", 700), true, nil, nil) m:initialise() m:addToUIManager()
46. [ ] The Tabs ring with More (c28-B2): ten tabs, More and Back, and B from More goes back to Tabs.
   How: Console: for i = 1, 4 do ZeD_CharacterWindow.addTab({ id = "t" .. i, label = function() return "T" .. i end, group = 2, iconName = "craft-tab-white", render = function() end }) end, then D-pad Left, Tabs.

## Item cards and the World window

47. [ ] The Radio and Vehicle tabs still come within about a second when the character walks up to a radio or a car, and the controller's Down on the side strip reaches them (c43-S1: they are read one frame after the containers now).
   How: World window open on Loot, walk up to a radio, then to a car; with the controller go down the side strip each time.
48. [ ] An item card in the World window still takes clicks while a mod's full-screen see-through layer, opened after ZeD's windows, lies over the screen (c10-B3's test passes such layers over only when they let the mouse through and have no parts of their own).
   How: With such a mod on, open an item's card, open the mod's layer, click the card's X and Eat.

## Support for other mods

49. [ ] SPN's Character Customisation, the first look on a paused old save: a tile and Save must answer under the pause, with the mouse and with the controller.
   How: An old save, the mod turned on, first load while paused: press a tile, then Save. Once with the mouse, once with the controller.
50. [ ] The life journal's figure wears what was put on since the book was last open.
   How: Open the journal, close it, put on a jacket, open it again and look at the figure on the Life page.

## Crafting

51. [ ] The half card's alternatives with a controller (c05-B4 as mended today).
   How: 1280x720, UI scale 2.0, inventory open, Craft tab, a recipe with a slot of several types: A on the slot lands on the first alternative, B returns to that slot, a second A does not start the craft.
52. [ ] Every stop of a recipe card taller than its view, down and up (c05-B1).
   How: Zone Crafting on, controller, from the Required head press Down to Craft and Up again, reading the focused id at each press: every stop once.
53. [ ] Leaving a bench with every mod's recipes on.
   How: Bind a bench, leave it, frame readout on: no long frame, the hand's list back at once, Show: Ready right within about a second.
54. [ ] X (pin) on a recipe deep in the list with a controller: in a sim the mark goes off the screen with the row to Pinned at the top and the view stays.
   How: Scroll to a row deep in the list, press X, look where the mark is, then say whether the view should follow or the focus stay in its place.

## Building

55. [ ] How long a wall takes with its crate right beside him. By the code about 11 s now against 5 before and in the game's window, and wooden stairs about 45 s against 4: each plank from a crate is 150 time units and is carried first even when the crate would have stayed in reach. That is the price of the asked fix (c03-B1), not counted as a fault.
   How: One run at normal speed, no instant actions: 2 planks and 2 nails in a crate beside him, Wooden wall frame on the next tile, the time from the click to the frame, Build tab against the game's build window. If the wait is not wanted, the moves can be left out when he already stands on the square the walk goes to.

## Belt, watches, seats, dash

56. [ ] c42-B1: the worn watch's alarm reaches the server
   How: On a hosted game, arm a worn digital watch with its ALARM key, leave and join again: the alarm is still on.
57. [ ] c50-B2: the Place Item keys and the Display FPS figures with the left column away
   How: Single player without -debug: use Place Item and read the key lines at the lower right, then press the Display FPS key and read the figures at the left edge.
58. [ ] c39-B1: More Car Features' buttons in the seat picker
   How: With that mod on, stand by a car, open the seat picker with the controller and press Y: he gets in or out by the trunk, and the console has no "[ZeD] SeatChooser onJoypadDown" line.
59. [ ] c39-S2: a mod's column button after a new character
   How: With Farming Zone on: die, make a new character, turn the belt off in ZeD's setup; the mod's button is in the left column.

## Messages, chat, trades, moodle frameworks

60. [ ] Moodles in Lua's look (c37-B1): one set of moodles, in the mod's pictures, in ZeD's own places
   How: One run with Moodles in Lua (3395171770) on: run until winded, look at the moodles on the right, on the left and at the bottom, rest the pointer on one for its note, then trip safe mode and see the mod's own column come back. A second look with a border pack that shifts its icons (Simple Moodle Indicators, Square) shows whether the offsets land right.
61. [ ] The chat line typed with a controller (c25-B1)
   How: On a server with a pad: open the chat, Down to the line, A, type hi. RT or the Enter key sends it; B or the Back key closes the keyboard and leaves hi in the line.
62. [ ] A draw handler that another mod adds in the middle of a game (c28-S6)
   How: In the console: Events.OnPostUIDraw.Add(function() getTextManager():DrawString(UIFont.Large, 300, 300, 'late handler', 1, 1, 1, 1) end). The words should stand at 300, 300 within a quarter second. Better Building Plus shows the same as a placement begins.
63. [ ] The Messages window on its kept layout (c36-S2, c36-B2)
   How: Open Messages with a long source: scroll by wheel, bar and pad, press Copy and see Copied go away again. Then have one mod throw an error, answer a question from it and let it throw again: its count goes up on the same card and safe mode does not trip.
64. [ ] Split view with players 3 and 4 paused (c37-B5)
   How: Needs the split view test file, three or four players and a large screen: pause and look for the glass and the paused line on every player's windows.
65. [ ] Dying with a trade open (c41-B1)
   How: On a server with a second player: open a trade, die, make a new character, then right-click the ground and drop an item. Both should work.
66. [ ] SPN's Character Customisation on a save from before the mod
   How: Load an old save with the mod on: the Appearance tab opens while the game is paused and its Save can be pressed, by mouse and by pad, while the item list beside it keeps its veil.

## Supported mods that were updated

67. [ ] Last Ones Standing to the end with people made by hand
   How: New game with the spouse start: the words on the button of Looks (Next, then Play), who stands there after each round, and what is worn (glue-1).
68. [ ] The Shortcut's slots into ZeD's Craft and Build tabs
   How: Right-click a recipe's slot and a building's slot with the tab shut, with another tab up and with the tab up already; then press its key while Options are up.
69. [ ] You Are Here's colored buildings on ZeD's map
   How: Carry a red, a blue and a green pen and zoom to 13 and closer, on the world map and on the hand-drawn map.
70. [ ] Project A-Life's marks on ZeD's map
   How: Right-click on empty ground for the choice of marks, and on a mark for Remove marker.
71. [ ] Check zone with two zones of the same name
   How: Make two animal zones named alike, open Check zone on the second and see that its own page comes up.
72. [ ] Both windows keep their width and place at a scale that drifted
   How: Open and close the World and the Character window ten times at 1920x1080 with the 16 px font and at 2560x1080 Large; width and x stay the same.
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
