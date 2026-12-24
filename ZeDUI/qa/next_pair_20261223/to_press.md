# To press for the pair after 1.1.9 and 1.2.5 (Build, Dec 23 2026)

Punch 346 to 352, one run on each line when the queue is called in. What each item mended is in ZeDUI/PUNCH_LIST.md. Build has seen in the running game, on both lines and with no errors, what `look_width.lua` and `look_edges.lua` cover (bridges-12, ZeDUI/tools/qa/collections). Below is what they do not.

## QA's own scripts that want a change first

- `vk7_listgrid.lua`, BACK 1, and `bxr_craft.lua`'s `_anchorRightEdge` line read the older widths (what was tried: e7dedfecd and 3a5f22939 on the stable line).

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

## 351, lines and buttons (rows and bands are taller, so places moved)

QA's own scripts first: any that press at a place worked out from the old numbers miss now. The foot band is 40 units tall (was 36) with its buttons 7 down (was 5); the item card's marks strip is 36 (was 24 or 28); a pick row on an object card is 36 (was 26); the strip between two containers is 34 wide, 28 with four or more (was 32 and 24). Asking the game for the control's own place is safe.

1. Item card, wide and at half width: the four marks, then the top bar's Equip and More. A click on the edge of each works. The same with a controller, down the whole card.
2. An object's card with a list longer than the card (a campfire with twelve kinds of fuel): wheel and D-pad to the last row. It is whole, and its button works.
3. Journal: open a month, Delete on its first line; the page tabs. Animals: Ranch and Butcher, Sort and ? on a zone's page, rename a zone.
4. Three and four containers side by side: the arrows between them, by click and by dragging onto them.
5. Maps: the mark tools open, a note typed, at half width and in full view.
6. At 1280x800 with Large text: a long item card, a prompt with three answers, the Mods, Load and Options windows, the car radio on the plain face. Every button is on the screen.
7. On a server, the staff's cards: Remove on a player's row, Pin on a post, Level Up on a skill.

## 352, the director's three answers

1. New game, Looks: save an outfit, then save another look under the same name. The question names it. Cancel is back at the typed name, Replace writes over it and the list still holds one. With a controller: the hand lands on Cancel, B goes back to the name, Left from there reaches the name and A opens the keyboard. The Traits page's Save build: the same.
2. Sandbox options, Save preset: the same, and once with other capitals ("My Rules", then "my rules"). One file is in the Sandbox Presets folder after Replace.
3. Animal Care 9 or higher, an animal born with traits: its card lists none that the game does nothing with (no Strong).
4. On a server, the chat window's menu, Name color: the palette opens in the menu. Pick a color, say something: the name has it. **Then close the game all the way, start it and join again: the color is still the picked one, with its check in the menu.** This is Hermit's condition. Going to the main menu alone proves nothing: the game forgets the color at a start, and what holds it is ZeD's `ZeD_chatcolor.txt`.
   Right after joining, before touching the menu: a second player sees the picked color on the first thing said, and the words over the head have it too.
5. The same once with a color picked in Options (Personal text color, Apply).
