# The one test of the next pair (Dec 24 2026, QA)

Stable 83b32dc82 and Unstable d1001dd45, game 42.23, with the lists named in `to_press.md`. No code was mended in between.
Each finding was pressed or seen in the game unless it says "read". Second readers then tried to refute F2 to F18 on both
lines, on 1.1.9 (d62df1b52) and on 1.2.5 (c99174cd5); what that changed is worked in below. F19, F20, F21 and F22 came after them
and had none. No mend named here has been tried in the code; F20's order was, in the running game. Line numbers are the frozen
stable's; Unstable's stand in brackets where they differ. Files are under `42/media/lua/client/ZeD`.

## Verdict

**What 346 to 353 mended works on both lines, and nothing outside Maps is worse than in 1.1.9 and 1.2.5.** The release test passes
16 of 16 at 4K on both, 15 of 16 at 1280x800. Unstable showed nothing that stable did not.

- New with the pair: three places in Maps, all from 351's taller bands (F15, F1, F16). They go with 351's redo.
- Older, live in 1.1.9 and 1.2.5 too: F20 first (the rules screen on joining a server lies under its own cover and a click on I
  agree does nothing), then F5 (an unseen Transfer all by controller), F8 and F7. The rest are small.
- The director's condition on 352 holds on both lines: the picked Name color is there after leaving, closing the game, starting it
  and joining, picked from the menu or in Options, and in a new character after a death.
- Known and not from this test: item 356, a craft at a far bench with a crate beside him makes nothing.
- QA's crafting checks (`fx_craft`, `bx_craft`, `bx_cook`) take about 15 minutes a version, half an hour for both lines. None of
  them presses the far bench with a crate beside him, so that press comes from Build's list for 356.

## New with this pair: all three come from punch 351 and lie in Maps

They fall away if the Maps bands go back to 1.1.9's sizes. No mend of their own is needed before 351 is redone.

- **F15** Survey, Key, Symbols at 1280x800: the key is 199 dots tall on a map of 192 (it was 185 on 194), so its foot hides the
  tops of Survey, Color, Paper and the Key button. `MapsTabKey.lua` 118 to 150: at most three columns, the last takes the rest.
- **F1** A note in hand: the note's box stands 4.6 units from the line under it (6 asked), on the full card, at half width and in
  the full view.
- **F16** A note set down with the controller, then the note tool put away: the map grows by the strip and the note stands 12.4
  dots from the cursor, whose reach is 12. A near miss: X found it once and missed it once.

## Older: the same in 1.1.9 and 1.2.5

Most useful first.

- **F20, the one to take first.** A server that asks everyone to agree when they join: the rules screen lies under its own dark
  cover. The rules, Leave and I agree can hardly be seen, and a click on I agree does nothing; Enter and Space
  still answer (by the code the controller's A too). Whoever has not agreed after five minutes is owed a kick, which a staff
  member's game or the host's helper then makes. In every version since Nov 6 (617bfb984).
  Pressed on the frozen Unstable with a real mouse (`mp_rules_mouse.txt`): the window was number 41 on the game's list and the
  cover 42, the click did nothing; put on the list after the cover, the same click answered. `ZeD_CommunityCards.lua` 1082 to
  1094: both parts are always on top, and the game puts such parts back every tick in the order they came, so `win:bringToTop()`
  between them does nothing. Mend: build the window first as now (new, initialise, instantiate), then add the cover, then
  `win:addToUIManager()` and `win:setAlwaysOnTop(true)`; the bringToTop can go.
- **F5** Controller, two lists side by side: the single list's foot buttons are not drawn, but their stops
  stay. In the Character window Down past the last row lands on the unseen Transfer all, and A moved 16 loose things into the
  crate. `InventoryRenderer.lua` ccLayout 362 to 375 (367 to 380) skips `CT.layout`, the only place that empties `cc.hits`;
  `ContainerControls.lua` syncFocus 1727 (1763) goes on reading them. Mend: after the one `self:clearHitZones()` before the
  columns, 4400 (4865): `if self._cc then self._cc.hits, self._cc.arrows, self._cc.strips = {}, {}, {} end`. New tables, not
  emptied in place (the 1.2 tapes keep theirs), and leave `cc.bottom` alone: the Worn and held line lives on it.
- **F8** Controller, a machine's face popped out from the World window: B shuts it, but the controller stays with the pop-out that
  is gone. The D-pad is dead and A still presses its last control. `TwoWayFull.lua` close() 116: claimFocus returns at once
  because the window still counts as the focused one. Mend: keep claimFocus and add after it
  `if jd.focus == self and Focus.reclaimEngineFocus then Focus.reclaimEngineFocus(pn) end`, then
  `if jd.focus == self then setJoypadFocus(pn, nil) end`. Reclaim alone is not enough when the face was opened with the mouse.
- **F7** Controller, main menu: many windows open with no control marked, and the first press goes past the first control; A works
  it unseen. Seen on Options, Sandbox options and Server settings; by reading also Looks, Host, Join, Mods (all its pages),
  Workshop and its description editor, the pause menu's Sandbox options and Traits; and every window with a draw of its own when
  the controller is first used with the window already open. Mend in one place: at the top of drawStripAndButtons
  (`ZeD_MainMenuSaves.lua` 76), only while `focusId` is nil and there is no `_colFocus`: the question's first stop if one is open,
  else `win:focusPos()`. Not the bare line in every draw: that would throw the hand to the foot band in Traits on every frame.
  Traits needs `if MM.gamepad() and not self.focusId and not self.confirm then self:setJoy(self.jcol, self.jidx) end` before its
  buildStrip; This Is Your Life's screens the same "only when nil" line in endFrame.
- **F2** Controller, a long list on an object's card (a campfire, 19 fuels): Down from the 4th row goes to the foot's Add Fuel and
  the next Down back into the list. `ObjectCards.lua` buildFocusables 2120 (2132): body stops count from the unscrolled body,
  foot stops from the screen. Mend: foot stops at `z.y + span`, where span is how far the body scrolls (0 when it does not).
- **F10** (read) Main menu, Documents: with Rename open, a click on another note picks it and the new name goes to that one; with
  Delete open the click changes which note goes. `ZeD_MainMenuDocs.lua` 182 to 192. Mend: `if self.confirm then return end` first
  in the row's click and in its controller press, as Load game has it. The In Memoriam list has a click of the same shape (not followed).
- **F13** Join, tab Saved with no server saved: the right side shows a public server's name, address and ping that nobody picked.
  `ZeD_MainMenuJoin.lua` 946. Mend: `local sv = self.tab == "public" and m and m.selectedInternetServer or nil`.
- **F14** List view with a card open, a skill book for the next level: the tags Next level and Unread take the name's room; English
  keeps "...", German nothing, and the last tag runs over the category. Only with the read marks on (Off for a new player; on in
  the Vanilla Plus and Vanilla Access presets and for those who played before the switches). `InventoryRenderer.lua` 3842 (4237):
  only when the name has less than a least width (40 units, or its whole length), drop the read mark's word first, then draw the
  small arrow in place of Next level.
- **F18** Staff, an online player's role changed from their Player card: the badge and the Role box show the old role for about 3
  seconds more, both ways (punch 130 says at once); the Ban button is right at once (measured: 0.05 s). The card asked for right
  after the change answers with the old role. Mend in
  `ZeD_Admin.lua`, on the card itself: in setRole's answer `if M.cards[user] then M.cards[user].role = role end`, and in on.a_card,
  before the card is kept, `local s = M.roleSet[a.user]; if s and now() - s.t < 5000 then a.role = s.role end`.
- **F22** (found after the verdict, on the live pair; the code is the same on the frozen one) Controller, Load order, a separator
  with many mods under it: Down through its pane at the right never reaches the last button, Replace separators with folders. The
  mark falls out of the pane and Down runs along the mod list. `ZeD_MainMenuModsFolders.lua` labelSwatches 251 to 284
  (296 to 329): a color square is a stop only while it is whole in sight, so when the pane scrolls with the mark on one, the
  stop is gone and focusPos puts the mark on the window's first control. A long folder's page on Mods draws the same squares
  (read). Mend: add `sp` to `_specs` in and out of sight, as drawOrderDetail does with its buttons; only the drawing and the
  hit stay inside the test. `ow_menu_many.lua` presses it (259).
- **F19** He turns on the spot from one crate to another (One list off): now and then the World window stays on the crate he faced
  before, 2 times in 12 (`more_12_s`, `more_12_4k`). A read of the containers that falls into his turning animation notes the new
  facing as seen and then does nothing, and no later read asks again. `ZeD_WorldWindow.lua` 3535 to 3543 (3567 to 3574). Mend: keep
  it for the next read while he only turns, `if acting or not turning then win._lookDir = faceDir end` (acting =
  isPlayerDoingAction, turning = shouldBeTurning); a move's own turn stays taken as seen.
- **F6** (words) A recipe not yet learned, its preview: "With to know the recipe you could make it." `UI_ZeD_Preview_NeedLearn` has to
  be a thing: "the recipe learned". IT, DA and NO are broken the same way; ES, PT, CA, CN and CH read stiffly; CS, RU, UA and TR
  are right as they are.
- **F9** (read) Right-click on a Crafted Bed, a Makeshift Mattress or a Prisoners Bed shows a cut piece of its own picture, not the
  bed. `ContextMenuRegistry.lua` opensBed 770 (813): these three have no BedType. Mend: ask `pr:has(IsoFlagType.bed)`, as the
  game does, and add "Mattress" to BED_NAMES.
- **F11** (looks) The Livestock Trailer's card: in German "Kofferraumdeckel" runs through "Offen", in Spanish "Tapa del maletero"
  through "Abierta" and "Comida" under its own bar. `MechTrailer.lua` 765 to 772: draw the state and the button first, then the
  label cut to what is left, as containerRow does; the Food row's label the same.
- **F21** (words) The button Open says "is open" in eight of the languages looked at (ES Abierto, IT Aperto, PTBR Aberto, PL Otwarte,
  RU, TR, JP, KO), because `IGUI_Open` is the game's word for the state of a door. On the trailer it stands on the button of a
  shut lid. The other places: the washer's and dishwasher's door, Documents, In Memoriam, Notepad, the desktop's and the
  containers' A line (`grep IGUI_Open`; the chicken hutch's use is the state and right). Mend: a word of ZeD's own for the press.
- **F12** (looks) The controller's keyboard opens on a name question's default with all of it selected, but its own line does not show
  that, and the first key takes the name away. It bites where the keyboard covers the field (1280x800). `ZeD_Keyboard.lua` 455 to
  484: draw the selection's color while a flag stands that show() sets and typeChar() and keyCode() clear.
- **F17** (looks) Staff, Player stats: "Warning Points 0 [Add]" starts 2 dots under Add XP. `ZeD_TicketCards.lua` 2335: the gap after
  "insetEnd" is wanted after "aflow" too.
- **F3** (words) Animals, an animal in no pen: pointing at Back says "Back to" and nothing more. `AnimalsTab.lua` 1221: go by
  `state.submode ~= "butcher" and not state.zoneName` for the overview's words.
- **F4** (words) A lamb's page and its row in the pen's list say Baby twice, at Husbandry 4 and up. `AnimalsTab.lua` 2782 and 1914
  (2882 and 2014): leave the age out when it is the word that already stands for the sex.

Small looks, no faults: Mods, Conflicts with every shared file picked says "keeps the other 0 shared files"
(`ZeD_MainMenuModsPanes.lua` 672); the guide's TV page keeps the head "Channel" over the sentence that no show airs
(`ZeD_HiddenFacts.lua` 391 and 394); Profiles with No mods picked in Large text at 1280 cuts the foot's note; the pointing hand
covers the end of "Preset name:" at 1280x800. For Build to say: after B on Rename or Delete in Documents, Load game, Notepad and Mail
the mark lands on the row, not on the button that asked; on a watch's card the way back from -1H to SET by D-pad is six presses round
over the marks (Left goes to SPEED); behind Options on a server the HUD is dimmed, all but the Messages icon.

## What leans on 351

Findings F1, F15 and F16. Passes that hold for the frozen sizes only: fx_gaps, 351.3, .4 and .6 in fx_gaps_tabs, 351 point 6 in
fm_answers, the map part of rt_media at 1280x800 and the trailer's rows in fx_more (353 C8, on place, not on what they do).
fx_gaps_tabs at 1280x800 was not run on Unstable once 351 was turned around.

## The runs

Pass / fail / skipped. A list is under `ZeDUI/tools/qa`; "4K" is full screen 3840x2160, "small" 1280x800.

| What | List | Stable | Unstable | The fails |
| --- | --- | --- | --- | --- |
| Lines, bands and windows (346, 351) 4K | fx_gaps | 72/4/2 | 74/4/0 | F1 (three), F2 |
| Every tab, the strips, marks (351, 353) 4K | fx_gaps_tabs | 110/0/3 | 110/0/3 | |
| the same, small | fx_gaps_tabs | 161/1/1 | not run (351 is redone) | F17 |
| The queue in the game, by mouse and controller (346 to 348) 4K | fx_queue | 56/1 | 56/1 | F7 |
| QA's read of the pair (353) 4K | fx_read | 83/4/1 | 85/5/1 | F5 |
| the same, small | fx_read | 73/8 | 86/5/0 | F5; on stable three set-ups of the script's too |
| the same, German | fx_read | 35/0/15 | 35/0/15 | |
| Leaving Options five ways | fx_left | 32/0 | 32/0 | |
| Item cards and menus 4K | ow_items | 62/0/1 | 63/0/0 | |
| Controller 4K | ow_pad | 69/2 | 69/2 | C9 (in 354); the script's own (297) |
| Keys | ow_keys | 43/0 | 43/0 | |
| World, TV, map 4K | ow_world | 19/0 | 19/0 | |
| Survival Guide, 1366x768 | ow_world | 14/0 | 14/0 | |
| Main menu 4K | ow_menu | 55/1 | 55/1 | F7 |
| Questions that ask for a name, small and 4K | fm_answers2 | 56/1, 57/0 | 57/0, 57/0 | the script's own |
| Large text, small | fm_answers | 125/0 | 125/0 | |
| The queue in the menu, 4K and small | fm_queue | 9/0, 9/0 | 9/0, 9/0 | |
| Pause menu's options, a missing mod | fm_queue_pause, _server | 3/0, 5/0 | 3/0, 5/0 | |
| The cover on both Mods screens, 4K and small | fm_cover | 9/0, 9/0 | 9/0, 9/0 | |
| German words 4K | ow_words | 5/1 | 5/1 | F14 |
| English words 4K | ow_words | 1/1 | not run, the same code | F14 |
| Russian words 4K | ow_words | 1.2 only | 3/0 | |
| **The release test** 4K | release_test | 1,953/0/19 | 1,953/0/19 | |
| **The release test**, small | release_test | 1,951/4/28 | 1,951/4/28 | F15, F16 (three) |
| The bug hunt's presses 4K | fx_press | 320/2/7, then 38/0 | 352/0/0 | on stable two set-ups of the script's, right in the second run |
| Settings, Escape, the map's cross | fx_119, fx_next | 36/0, 15/0 | 36/0, 15/0 | |
| What is kept over a restart 4K | keep_a, keep_b | 53/0/7 | 59/0/1 | |
| Mods screen and Sort | fm, fm_left | 23/0/2, 14/0 | 26/0/0, 14/0 | |
| The last single presses, small and 4K | fx_more | 16/1, 16/1 | 16/1, 16/1 | F19 (on stable the script's own) |
| the same, Spanish 4K | fx_more | 11/0/4 | 11/0/4 | |
| Machines, beds and furniture 4K | ow_more | 25/1 | 25/1 | F8 |
| Main menu, the last presses | ow_menu_more | 34/0 | 34/0 | |
| Key page of the map, small | fx_mapkey | 2/1 | not run (351 is redone) | F15 |
| The lists at rest, with four other mods 4K | fx_rest | 1.2 only | 14/0 | |
| Server: the queue (350) | mp_queue | 50/0 | 50/0 | |
| Server: the shared map (347) | mp_queue_map | 12/0 | 12/0 | |
| Server: Name color in the menu, a restart (352) | mp_answers | right, staff's list 25/1 | 53/0/3 | the script's own |
| Server: Name color in Options, a restart, a death (352) | mp_answers2 | 32/1/3 | 36/0/3 | the script's own |
| Server: letters, tickets, roles, joining | mp_ow1 | 77/4 | 79/2 | F18 (two), on stable two of the script's too |
| Server: the rules screen by mouse | mp_rules_mouse | not run, the same code | 11/2 | F20 |
| Server: the house list with VIPs | mp_ow2_house | 1.2 only | 20/0 | |
