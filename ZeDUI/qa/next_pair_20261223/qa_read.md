# QA's read of the pair in the making (Dec 23 2026)

Read on bridges-12 at 65cac93fe by three readers, each fault followed again by a fourth who tried to refute it, then checked against 6c2319a4d: what that commit mended is left out. The first table is new. The second was found while the older items were pressed on the live 1.1.9 and 1.2.5. "Seen" means seen in the running game; all else is read from the code and the game's classes. All are on both lines but where it says so.

## A. The code of 346 to 352

| # | What a player meets | Where | Mend |
|---|---|---|---|
| A1 | 352, Name color: he joins a server and everyone else sees a random color for his name, and so are the words over his own head, until he picks again. The game sends the color only on a pick (sendPersonalColor); at a join the server gives the character a random one and tells all. | `ZeD_Chat.lua` setMyColor, restoreColor | A few ticks after OnCreatePlayer on a server: setSpeakColourInfo with the kept color, then sendPersonalColor. The same after a death. |
| A2 | World window, one crate on show: a Ctrl-click on that crate's own button (or hold A) takes the name, the weight, the view button and Filter off the list. The title says "1 container". | `ZeD_WorldWindow.lua` 5595 (_listNow counts the crate twice) | Side by side only from `_colCount(win) >= 2`; one column goes down the one-list branch with its heading. |
| A3 | Controller, two lists side by side: a tap of A on a container's button closes the columns, but their stops stay. Right from a row goes to a row that is not on screen, and A or X act on it. | `ZeD_CharacterWindow.lua` 1638 and 1717, `ZeD_WorldWindow.lua` 550 and 628 | The ring sync after exitMultiContainer and exitWorldMC, as _showAlone does it. Holding A on the last column (816) lacks it too. |
| A4 | Controller, one column left after a second is closed: in Grid view Down and Right jump cells, since the stops keep the narrow column's places. | `InventoryRenderer.lua` 5452 to 5476 and the one-column branch from 4747 | Save itemRenderYMap, itemRenderXMap, gridCell, rowView and viewToggleRects there too, as the loop at 4901 to 4911 does. |
| A5 | Controller, Equip tab, wide item card: Up and Down do nothing, so the marks and the name row can not be reached from the top bar. | `ZeD_CharacterWindow.lua` 2762 to 2766 (a plain return counts as handled) | Return false when there was nothing to scroll. |
| A6 | Small screen, three columns, an object's card pushes one out. A step while the card is open changes the order of the crates, and another crate comes back in its place. | `ZeD_WorldWindow.lua` 4952 to 4995 (_mcEvicted keeps places) | Keep the containers, look the place up on the way back. |
| A7 | Sandbox options: a preset name with ? * < > or the bar leaves Save lit, and Save does nothing. | `ZeD_MainMenuSandbox.lua` savePreset and buildStrip | Treat those letters as not valid, beside isValidPresetName. |
| A8 | Sandbox options: a preset file that can not be written (read only, or held by another program): Replace closes as if saved, and the settings on screen go back to the old file's. | `ZeD_MainMenuSandbox.lua`, after the save | Compare the picked preset with the values before; if they differ put them back and say so. |
| A9 | A mod's file switched off on 42.22, on 42.23: the Files tab can say the empty copy runs while another mod's old copy does. Rare. | `ZeD_ModPicks.lua` 115 (emptyFor) and 246 (heldOld) | Compare the helper's copy with the empty text before saying so. |
| A10 | An animal's card lists No eggs on a cow or No milk on a hen, where the game acts on neither. Rare. | `AnimalsData.lua` 496, `AnimalsDisorderCatalog.lua` | Leave out the egg, milk and wool traits for animals that have none. |
| A11 | Small eggs says "Negligible hunger value" (the eggs are 5 to 20 percent smaller). Restless says "Wanders farther" (it wanders more often, not farther). | `AnimalsDisorderCatalog.lua` 39 and 46 | "Slightly smaller eggs", "Wanders more often than average", in every language. |
| A12 | The Loadouts add-on's lists page in the Journal keeps its buttons 5 under the band's line, and 7 is the rule now. The add-on is its own Workshop item. | `ZeD_JournalLists.lua` 816 | `y + math.floor((M.bandH() - bh) / 2)`, right on the old and the new version. |
| A13 | A belt box whose name lies over another box: the name is gone after 150 ms (347, the belt). Likely, a run tells. | `Atoms.lua` 1587 | |
| A14 | "Max weight" and "Key ID" on an item's card are not translated. | `ItemCard.lua` 285 and 303 | |
| A15 | An unban that is refused says "Your text is kept", and there is no text. | `ZeD_Tickets.lua` 100 | |

Put right at 11:35 PM, after the scripts for these were written (read again on 6f161b9fe):

- **A6 is wider.** With room for one list only, the card pushes out every picked column, and then none comes back: the return at 4942 asks for at least one column still picked, and 4949 drops the kept ones. Keeping the containers does not cover this.
- **A9 has a third place.** `ZeD_MainMenuModsFiles.lua` 127, fileState, answers "off" before it asks heldOld or emptyFor, so the switched-off mod's own Files tab says the empty copy runs too.
- **A14: no player can see either row.** getCapacityWeight belongs to containers and no item class has it, and Key ID only comes up in a recipe's preview, whose key has the number -1. Taking both out is as good as translating them.
- **A15 is wider than the unban.** `ZeD_AdminCards.lua` 116, F.errOf, hands "wait" and "fail" to the tickets' words for every staff command, the log cards and a note in the chat. The same sentences without "Your text is kept" exist already: UI_ZeD_Ex_Err_wait, _wait1 and _fail.
- **A16, new, small.** A low window scrolls its strip of tabs, and the controller's stops do not scroll with it (`ZeD_CharacterWindow.lua` near 1187, `ZeD_WorldWindow.lua` near 303): Left from a row can go to a tab further along than the one beside it.

For Hermit, through the Overseer: **Anxious** and **Low fertility** work the other way round in 42.23. An anxious animal takes a tenth of the stress and calms ten times faster (IsoAnimal.changeStress), and one with low fertility breeds better than most (IsoAnimal.fertilize sets 1.0, where 0.75 to 0.95 is usual). The card says "Stresses easily" and "Rarely breeds successfully". They look like slips in the game. Take the two off the card, or say what they do today?

QA's scripts and the taller rows of 351: 298 scripts were searched for places worked out by hand; none breaks, so none was changed.

## B. Found on the live pair, still in the new code

| # | What a player meets | Where | Seen? |
|---|---|---|---|
| B1 | The Livestock Trailer's card, Load from here: "1 tile from the back" runs through the size and under Put in. Cut short it would read "1 tile from t...", so shorter words are better. | `MechTrailer.lua` 935 | Seen on 1.1.9 |
| B2 | The scratchpad of ZeD's console (only with -debug): Shift with Enter runs the text, where it should make a new line. The game says no to isShiftKeyDown while a text box is typed in. | `ZeD_DebugConsole.lua` 677; `Keyboard.isKeyDown` as in `ZeD_MainMenuOptions.lua` | Seen on 1.1.9, with Ctrl standing in |
| B3 | Survival Guide at 1366x768 with Large text: the last lines and the caption of Skill Books' Occupations page stand up to 28 dots below the foot. | the guide's page layout | Measured on 1.1.9, picture to come |
| B4 | The guide's TV page lists shows on a save whose TV channels have nothing on the air. | `ZeD_HiddenFacts.lua` 325 to 337 | Noted in a run |
| B5 | Controller, the full watch: A on Start pauses the game, and then no button works. | `ZeD_Watch.lua` 447 | Seen on 1.2.5 (neither A nor B) |
| B6 | Controller: Install furniture from an item's menu, then A goes to the window's row and not to the place in the world. Likely. | `Input/FocusManager.lua` gameCursor, near 2575 | Read |
| B7 | Controller, main menu: A on a typed field brings no keyboard: a Workshop item's title and change note, a page's text, Find on Mods, Load order and the picker. | `ZeD_MainMenuWorkshop.lua` 643, `ZeD_MainMenuDescEdit.lua` 454, `ZeD_MainMenuModsOrder.lua` 665 | Read |
| B8 | Controller: a long letter read from the Back key jumps to its first line again. | `ZeD_TicketCards.lua` near 2566 to 2582 | Read |
| B9 | 1.2 only: "This server allows 1 VIPs in a safehouse." | UI_ZeD_Sfm_VipFull | Read |
| B10 | A right-click row named after a piece of furniture takes its icon from the first word of the name. "Single Bed with Black Frame" shows the gun (the gun menu's Single), a "Double Bed" or "Simple Table" a bucket, "Blue Armchair" and "Black Lamp" the paint, "Glass Display" a glass. 324 of the game's 1,136 furniture names get an icon this way, a few of them the right one (Curtain). The game names its rows for beds, chairs, stoves, washers, sinks, water containers, light switches and troughs so, and each piece in the Disassemble list. The bed's own icon of punch 313 is never reached, since the row no longer has the game's picture by then. Mend: a first-word answer gives way to the option's own picture on a row with a submenu, and to the piece's sprite where the target has moveProps. | `ContextMenuRegistry.lua` 541 (first word), 796 to 800, 937 | Seen on 1.1.9 (the bed); the names run through the mod's own matcher |
| B11 | Options, Button map and test (from the pause screen and the main menu): the Find field of the first page stays on screen, an empty box over "Test Controller" and half of its pull-down. The Game sounds page has the same cause. Nothing hides the field when such a page opens. Mend: `self.find:setVisible(self.sub == nil)` at the head of the page's prerender, before the first return. | `ZeD_MainMenuOptionsSub.lua` 233 and 185; the field is made in `ZeD_MainMenuOptions.lua` 618 | Seen on 1.1.9 at both text sizes; the same code on 1.2.5 and in the new pair |
| B12 | Lite look, a station's Off and On (oven, washer and the like) and the same switch on a plain card: the word Off touches the circle of On, 2 dots apart at 1280x800 and about none at 4K. The room is the push button's (word and 16u), which the circle and its gap use up. Mend: in Lite, room for circle, gap, word and 8u between the two. | `StationAppliance.lua` 741 and 881, `PlainFace.lua` 536 and 577 | Seen on 1.2.5 at 1280x800; the same code on 1.1.9 |
