# To press for the pair after 1.1.9 and 1.2.5 (Build, Dec 23 2026)

QA pressed 346 to 353 on both lines on Dec 24 (`one_test.md`, on main). What changed after that and is owed one sitting, at 4K and at 1280x800 on both lines: **351** (built the other way round), **356** (its craft mend), **358** (QA's own findings) and **359** (the plain time), the last four sections here. Of the older sections only what leans on 351's old sizes wants another look: the passes of fx_gaps, 351.3, .4 and .6 of fx_gaps_tabs, 351's point 6 in fm_answers, the map part of rt_media at 1280x800 and the trailer's rows of fx_more. What each item mended is in ZeDUI/PUNCH_LIST.md.

## QA's own scripts that want a change first

- `vk7_listgrid.lua`, BACK 1, and `bxr_craft.lua`'s `_anchorRightEdge` line read the older widths (what was tried: e7dedfecd and 3a5f22939 on the stable line).
- Sizes are those of 1.1.9 and 1.2.5 again (351): the foot band 36 units with its buttons 5 down, a pick row on an object card 26, the strip between two containers 32, or 24 with four or more. A check that asked for 6 clear units beside a line has nothing to measure any more.
- `mu_mods.lua` (about line 1028) and `mu_pics.lua` (about 1150) read the Profiles line from `w._bandAsk`; on a small screen in Large text it is in `w._zedNote` now.
- `mu_desk.lua`, DK33 looks for `UI_ZeD_Open` (changed with the word, not run). `zedqa_cov_farmcards.lua`'s hutch check stays on `IGUI_Open` and is right.
- Scripts that read a time as text (359): `bxr_inv.lua` 1231; `ck_tab.lua` 94, 1991, 2070, 2095 and 2105; `ocp_tab.lua` 121, 3238, 3253 and 3312 (1940 to 1948 still work); `lifestyle_workbench.lua` 459 and 460 look for "min". `physpx/test_cards.py` was changed with the text and not run (it wants lupa).
- A script that expects the list's row after B on Rename or Delete in Documents, Load game, Notepad, Mail or In Memoriam: the mark goes back to the button that asked.

## 346, window widths and picks

1. Ctrl-click a closed stack that was picked whole: it is let go whole, and Take marked moves none of it.
2. World window: Ctrl-click the container on show. It counts as one column and the window does not grow.
3. World window, an object's card open: Ctrl-click a second crate. It opens beside the list and stays.
4. Character window: drag the left edge out past the widest it goes. The right edge stays where it is.
5. A low window at the screen's foot: close it, open it. It is there again.
6. Grid view, Go to saved position: the World window does not creep right.
7. Loot tab, two bags side by side, two rows picked in each list: press the D-pad, move the mouse, drag one of the right rows. Both go. Hold A on a row in each list: the foot reads Move marked and X moves both.

## 347, what was left of the hunt

1. 42.23, ZeD picks on and holding a copy made on an older game version: Mods, the losing mod, Conflicts. The card says the old copy is held and offers Undo picks; the winning mod's Files tab says "never runs". Undo picks, reload: the winner's own copy runs. Large text and a small screen too.
2. A long mod list: Options from the main menu and the pause screen. Each mod's page has its settings in the same order, and Nearby loot key can be set.
3. Two watermelons, Smash Watermelon on one: the other's menu opens on it. Mouse and controller.
4. Game in German: Craft tab, a recipe that makes an axe (tree damage) and one that makes a bag (contents); a skill book's card, the Skill row. Game in Russian: a generator's card, the Reach row (1.2).
5. Better Mod Experience on, Host, a server that names a mod not installed: the reason shows and Start is off. A clean server starts.
6. A belt box near the screen's edge: point at it, then at its name. The name stays put.
7. A red radio with a long station name: it marches over the whole glass.
8. Only on a server with Draw On The Map: several marks close together, shared, Erase held and swept over them. All go.

## 348, Sandbox options in the game (a controller plugged in)

1. `fx_left.lua` again: its 32nd check failed on this.
2. A number, A, typed, RT: the mark is still on that row. The same with Find.
3. Apply a change, then History, A on it: the Changed page opens with the mark on Apply.
4. The Changed page: put a setting back to what the save has. Its row stays under the hand until the page is turned.

## 349, the line beside a tab

1. The Mods screen's pictures again.
2. One picture each of Chat, Join and Mail.

## 350, words for one (on a server)

1. 21 commands in five seconds, then the Log card: "1 command dropped so far".
2. Two unbans, or two vehicle claims, one right after the other: "Wait 1 second, then try again".

## 352, the director's three answers

1. New game, Looks: save an outfit, then save another look under the same name. The question names it. Cancel is back at the typed name, Replace writes over it and the list still holds one. With a controller: the hand lands on Cancel, B goes back to the name, Left from there reaches the name and A opens the keyboard. The Traits page's Save build: the same.
2. Sandbox options, Save preset: the same, and once with other capitals ("My Rules", then "my rules"). One file is in the Sandbox Presets folder after Replace.
3. Animal Care 9 or higher, an animal born with traits: its card lists none that the game does nothing with (no Strong).
4. On a server, the chat window's menu, Name color: the palette opens in the menu. Pick a color, say something: the name has it. **Then close the game all the way, start it and join again: the color is still the picked one, with its check in the menu.** This is Hermit's condition. Going to the main menu alone proves nothing: the game forgets the color at a start, and what holds it is ZeD's `ZeD_chatcolor.txt`.
   Right after joining, before touching the menu: a second player sees the picked color on the first thing said, and the words over the head have it too.
5. The same once with a color picked in Options (Personal text color, Apply).

## 353, QA's read of the pair

QA's own scripts for A1 to A15 and B10 to B12 first. What a script cannot see, and what was found beside them:

1. World window, Loot, One list off: Ctrl-click the one crate on show (controller: hold A on it). Its name, weight, view button and Filter stay. Ctrl-click a second and a third crate, then open a generator's card and take a step. Close the card: the same crates are listed. At 1280x800 the card may push out both; both come back.
2. Controller, the same with lists side by side: Right and Left from a row go to the list on that side, with three lists too. Tap A on a crate's button: Right goes to the tabs, never to nothing. One bag alone in Grid view: Down and Right go cell by cell, and the row stays in sight.
3. Controller, Equip tab, A on a worn jacket: Down through the name row and the marks to the end of the card, then Up to the head.
4. Controller: the full watch, A on Start, then A again. The same with the belt's Pause and with an oven's pop-out open.
5. Controller: Install furniture from an item's menu. The D-pad moves the piece and A places it.
6. Controller, main menu: A on a Workshop item's title and change note, on a block of a page, on Find in Mods and Load order. The keyboard comes and the typed words stay. Load game, X for Delete, then Left: the hand stays on Cancel.
7. A sandbox preset called Hard?: Save is gray. A preset's file set to read only in Windows, then Replace: it says so, and the settings stay.
8. Animals with Husbandry 9 or higher: a hen's page has no milk or wool trait, a cow's no egg one, and the line under the name reads "Angus Cow, Female". A cow: Milk in L with one decimal, "Last milked" in hours after you milk it and no such row before.
9. A Livestock Trailer with its lid open and animals 1 to 3 tiles behind it: Load from here, in both text sizes and in Spanish.
10. The Survival Guide at 1366x768 with Large text: Skill Books, Occupations, to the last page of it. The TV page on a save whose channels are dark: "No show that teaches airs in the next seven days."
11. Right-click a bed called "Single Bed with ..." and a "Blue Armchair": the bed's and the chair's picture.
12. Options, Button map and test, then Game sounds, from the pause screen and the main menu: no empty box on top of them. Find is back on the first page.
13. The Lite look: a stove's and a radio's Off and On, at both text sizes.
14. On a server: lift two bans one right after the other. The second answer says how long to wait and nothing about text.
15. The belt with the mouse: rest on a box until its name shows, then go slowly on to the next. A name is there the whole way.
16. Controller, both windows shut: the Character wheel's Belt slice, Right to the time keys, A on Pause, then Left to the bag button and A. The mark stays on it, and Left, Right and B still work.
17. Controller, Load game, Rename: Left from Cancel goes to the name, Left again stays there, A brings the keyboard. The same in Documents and Notepad.
18. Right-click a Blue Comfy Chair, a couch, a park bench and a clothing dryer: each draws itself. A bed, a tent and a sleeping bag draw the bed.
19. On a server, Rules and news as staff: Pin twice within half a second. The second answer has no word about your text. Change a rule and do it again: it has.
20. 1280x800, three crates side by side, open a generator's card, turn to face another crate, close the card: the three are back. The same with an item's card opened in between for five seconds.
21. Controller, a box that asks for a name open, the game paused with the keyboard's Pause key: A on the box's field, then A, X and the D-pad on the keys, B back to the box.

## 351, lines out (the director's 14 places)

Look at each once, small and Large text; the pictures are in Build's message. Nothing else on these screens has moved against 1.1.9 and 1.2.5.

1. Item card: no line over the four marks; a click on the edge of each works.
2. Journal, Log: no line over the pages' tabs. An open month has no line under its head and the first entry's X is whole; folded, the line is there.
3. Animals: Ranch and Butcher stand just under the title's line. A zone's page: the ? key is as tall as Sort, clicks and the controller find both.
4. Foraging: one line over the finds. Fishing, with something in the log: no line runs into Trophy wall.
5. Campfire, farm plot with a pest, trough, butcher hook, trade: rows with a button and no line between them. Cooking, a dish with something not in reach: "Use ... instead". A drying rack's Add rows. (Loot all over the rack's slots is meant to stay close.)
6. Maps, the note tool in hand: no line over the box, and its words sit in the middle of it. At 1280x800 too.
7. Main menu, Mods, Join and Mail: a closed tab and the line under the row are one line, the open one is open at its foot. Options, a long page, scrolled to its end: the scroll bar's foot and the help band's line are one line, the last row is whole.
8. On a server: a player's skills, a role's card with its first part open and shut, Change under an open box, the Admin tab's first power and Server message box, an invitation under See server options.
9. With them on: Skill Recovery Journal's Transcribe, The Coroner's side tabs, Lifestyle's playlist and workbench tabs.

## 356, its craft mend only: a craft across the room (both lines, no other mod)

1. Wool in a crate beside him, a spinning wheel across the room picked by its right-click, Yarn: Craft. He takes the wool, walks and makes it. A log and an axe in the crate and a chopping block across the room: Craft is live, he makes the firewood and the axe goes back in the crate. Then with everything on him and the crate only standing there; then an amount of 3; then ingredients too heavy for one trip; then an ingredient chosen on the card.
2. A bench behind a locked door: he walks, stops, says there is no way, the things go back. A craft across the room with the light turned off while he walks: he says it is too dark, and what he fetched goes back to its crate. Then two that must still be made: the World window shut as he sets off, and the game at speed 3 while he fetches (it goes down to 2 for the walk). Then Cancel on the card's band while he fetches: he stops, and all of it goes back.
3. Coffee, water and a mug: Make espresso beside the machine by right-click and by controller, and from across the room.
4. Log stairs from a pile too heavy to pick up: placed beside the pile they are built, placed several tiles away he says what is missing.

## 358, QA's own findings (F1, F15 and F16 went with 351)

1. F20, a server with rules to agree to: the rules are bright on top of the cover, and a click on I agree answers.
2. F5, controller, a bag open beside the inventory: Down past the last row, then A. The mark stays on something you see and nothing moves. The second list shut: Down reaches Transfer all again, and it works.
3. F8, a machine's face popped out from the World window, B: the D-pad moves in the World window at once and A no longer works the machine. The oven's own window with Devices on Simple the same.
4. F7, controller, main menu: Options, Sandbox options, Server settings, Join, Mods, Host, Traits, In Memoriam with nobody in it. A control is marked as each opens, and when the controller is first touched with it open. Join with six servers saved, Public, Save this server: the hand is on the saved row, not on Streamer mode.
5. F10, Documents, Rename open, then Delete: click another note. The name and the answer go to the first. Host without Steam, Delete player open: a real mouse click on the account name does nothing, and the controller's keyboard shuts as the question opens. Join with two saved servers on one address, Remove on the second: the first stays.
6. F2, a campfire with many fuels: Up, Up from the foot, then Down through the whole list to the foot.
7. F19, One list off, between two crates, turning on the spot about 20 times: the faced crate shows each time. Then a turn and at once a click on another crate: it stays. A freezer over a fridge, the freezer on show, he faces another way: take one nail from it, then a round, then open a door. The list stays on the freezer each time.
8. F18, staff: a role changed from a player's card is in the badge and the Role box at once.
9. F13, Join, Saved with nothing saved: the right side is empty. F14, read marks on, list view, a skill book for the next level beside an open card, in English and German. F9, right-click on a Crafted Bed. F11, a trailer with a thirsty animal in German and Spanish. F17, Player stats at 1280x800. F12, the controller's keyboard on Save build at 1280x800: the offered name is colored. F3 and F4, an animal in no pen and a lamb's page. F6 and F21, a recipe not learned and the Open button in Spanish.
10. A watch's card, SET, -1H, then Up: SET, on the item card and on the Equip tab.

## 359, the plain time

No time on ZeD's screens has a letter or "hrs" after it any more. Hours and minutes: 1:20, 0:45. The game's own menus and the watch's -1H and +1H stay.

1. A campfire: the large time, "holds 8:00", the marks +2:00, +4:00 and +6:00, a fuel's +0:08 and +6:00 each. Let one burn down: it reads 0:01 until it is out, then 0:00.
2. A generator, with its drawing and with Devices on Simple: running 33:20 with no hrs, off with fuel --:--, empty 0:00, a full tank with little on it "5 days". A propane grill: 12:30, both looks.
3. An oven with the timer set and running, food in it and on a fire, an item's card while its food cooks. The microwave's own display counts minutes and seconds, as before (0:55); the line under it says it in words, "55 seconds left" and "3 minutes 20 seconds left", since the food under it counts hours and minutes. With Devices on Simple the large Timer stays 0:55 and the Time cook row has the words. On a narrow card in a long language the time is on a row of its own under the rest.
4. Craft: a recipe over a minute (3:20) and under one (0:20). A drying rack: "20 minutes each".
5. A cow after milking: "3 hours ago". Staff: a player who was on, "12 minutes ago"; a message that repeats, "Repeat every [15] [30] [60] [120] minutes" and "every 15 minutes" once it runs. Slow mode in chat (0:47), being kicked (1:19). Join: an account with hours played ("12 hours played", under two hours "40 minutes played"). About: the uptime.
6. The same at 1280x800, and once in German and Russian: no word cut. A zero in the small numbers has no dot in it any more and does not look like an 8 on the small screen (+0:08, 100%).
