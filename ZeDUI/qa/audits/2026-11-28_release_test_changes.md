# Release test: checks added and removed since beta 21C (v0.3.0-beta21c to main, Nov 28 2026, QA)

Each line is a check's own words, as the script prints them. Checks whose words are built at run time are not listed.

Totals: 53 added, 19 removed or reworded (a reworded check shows once under each).

## rt_cards.lua

- added: a berry is named as the game's list names it
- added: an unpackaged apple shows its nutrition only to a Nutritionist

## rt_hud.lua

- added: guide: it comes out of the Messages notice where it stands (on the belt row while the belt draws, else the screen's corner)
- added: guide: with balloons Off, ZeD setup's default, the bubble still comes out (QA K1-15)
- added: guide: with balloons On it goes by itself too
- added: guide: with balloons On the bubble comes out too
- added: notice: Messages' balloons come out of the notice (ZeD.ErrorBox.anchor is a point on it)
- added: notice: a click on the Messages notice opens the Messages window
- added: notice: the Messages window is on screen
- added: notice: the belt row ends with the Messages notice after the speed keys (single player; on a server the chat key follows it)
- added: notice: while the belt draws, the Messages notice stands on the belt row (ZeD.Belt.noticeScreen(0), ZeD.ErrorBox.rect() on the row)
- added: notice: with the belt away (the interface hidden), the Messages notice falls back to the screen's bottom right corner
- added: paused: a veil lies on the item list (KISS #41)
- added: paused: playing again, the glass is gone (and the list's veil)
- added: paused: the Skills page is open for the glass
- added: paused: the glass covers the tab's page
- added: paused: the glass lies on the Character window's open page
- added: paused: the glass takes a press and a right press (nothing on the page is used)
- added: paused: the veil covers the item list
- added: paused: the veil lets a press through to the list, so a move between bags still goes (KISS #41)
- removed or reworded: belt: a click on the Messages note opens the Messages window
- removed or reworded: belt: the Messages note is on the belt
- removed or reworded: belt: the Messages window is on screen
- removed or reworded: belt: the note's anchor is a point on the belt
- removed or reworded: guide: it comes out of the belt's Messages note
- removed or reworded: guide: the bubble comes out
- removed or reworded: paused: playing again, the glass is gone
- removed or reworded: paused: the glass covers the item list
- removed or reworded: paused: the glass lies on the Character window
- removed or reworded: paused: the glass takes a press and a right press (nothing is used)

## rt_inventory.lua

- added: the crate's Loot all button presses (the band's; a Loot column's foot only in columns)
- removed or reworded: the crate's Loot all button presses

## rt_lite.lua

- added: Lite belt: the five speed keys are drawn at the belt row's end, the one in use lit
- added: Lite watch fold: a click on the face folds it to one line (shorter, the strip is one fold hit, no speed keys)
- added: Lite watch: its hits are exactly the face (fold) and the alarm line, no speed row (the speed keys are the belt's)
- added: Lite windows: Same type and Same type nearby stay, as in the game's windows
- added: Lite windows: a short heading draws Filter as its picture (by design: the name first)
- added: Lite windows: a short heading draws List or Grid as its square picture (by design: the name first)
- added: Lite windows: a short heading drops its Filter key (by design: the name first)
- added: Lite windows: a short heading drops its List or Grid key (by design: the name first)
- added: Lite windows: the container buttons' trim keeps Transfer all, Same type and Same type nearby
- removed or reworded: Lite watch fold: a click on the face folds it to one line (shorter, the strip is one fold hit)
- removed or reworded: Lite watch: its keys are the speed row speed0 to speed3, then the face and the alarm line
- removed or reworded: Lite windows: no Same type or Same type nearby button
- removed or reworded: Lite windows: the container buttons' trim keeps Transfer all only

## rt_pad.lua

- added: chord in a window: the Character window holds the pad for it
- added: chord: in a window the bumper's release after the chord turns no tab (KISS #34)
- added: chord: in a window, RB held with R3 runs the quick action (the character crouches), the window keeps the pad (KISS #34)
- added: chord: with a window holding the pad the world's chord path runs nothing (the window's own path has it, KISS #34)
- added: flip: locking the controller opens nothing, the pair stays shut (KISS #14)
- added: flip: then the pad opens the Character and World windows (ensureBothOpenForGamepad, as Y, LB or RB)
- added: routes: the game's search window restored as open (layout visible=true) stays hidden, at its saved place
- removed or reworded: chord: with a window holding the pad the chord does nothing
- removed or reworded: flip: locking the controller opens the Character and World windows

## rt_strain.lua (new script)

- added: before: the Health tab's read of the body works
- added: every module the fight row reads is loaded (HealthTab, Moodles, DpadWheels, QuickChords, TabFill)
- added: put back: each part's stiffness, endurance and fatigue exactly as found
- added: put back: god mode as found
- added: put back: the Character window's tab
- added: put back: the character is as well as found (no new wound)
- added: put back: the window pair 
- added: the fight row ran with no Lua error
- added: the game's arm strain (addBothArmMuscleStrain) runs
- added: the game's arm strain lands on both hands, forearms and upper arms

## rt_system.lua

- added: Restock needs Loadouts: its row shows only while Loadouts is on, and takes a change then (the add-on's showIf)
- added: ZeD setup has the Loadouts row (the add-on's, owner ZeDLoadouts)

## rt_windows.lua

- added: Window menu: no Controller highlight row without a pad (KISS #40)
- added: Window menu: no Hide interface row (a mouse has no way back from it); the pad's View wheel keeps it (QA K1-6)
- added: pad: a second tap of Y closes both windows (KISS #25)
- added: pad: a third tap of Y opens both windows again, neither rolled
- removed or reworded: pad: a second tap of Y rolls both windows up (hidden)
- removed or reworded: pad: a third tap of Y brings both windows back
