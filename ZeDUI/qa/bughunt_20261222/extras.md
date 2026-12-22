# Extras: lists that belong to more than one finding

Look an id up here from ../CHECK_bughunt_20261222.md. Line numbers are 1.2.3 (1e0345559) unless a line says main (1.1.7, 5bde798e6). "The reader" is the first look; what stands here is the second look.

## c49: Other mods that can trip safe mode

What trips the watchdog, exactly (ZD/SafeMode.lua:339-355, 301-309, 325-335; Tokens.lua:1512-1516):
- Every ZeD.logOnce(key, msg) call counts as one fault at tostring(key), before logOnce's own once-only test, so the print is once and the count is every call. ZeD.Safe.guard (361-380) ends in ZeD.logOnce, so every ZeD_Panel hook (ZD/ZeD_Panel.lua:93, 105) and every ZeD_Window frame (ZD/Organisms.lua:336, 509) counts the same way.
- Only in a game (getSpecificPlayer(0) there), and not once tripped.
- One key: faults at least 10 ms apart count once each; a gap longer than 250 ms starts the count over; it trips when the streak has 15 hits and has run 2000 ms. So anything that fails 4 times a second or more with no pause trips in two seconds: every frame, a 100 ms beat, and update() at 10 a second all qualify. A 500 ms or 1 s beat never does.
- Several keys: the same count over all keys together (once a frame), tripping only when 3 or more different keys took part. A key that changes with the data (an item type, a row id) feeds this one.
- A direct trip with no two seconds: ZD/ZeD_CharacterWindow.lua:7954-7957, when ZeD_CharacterWindow.toggle or ZeD_WorldWindow.open throws.
- The trip lasts until the game is restarted or Safe mode is turned On and Off in the options.

Sites where a failure in another mod's function or data is reported through ZeD.logOnce on a path that repeats fast enough to trip (read at the call site; cadence checked):
- ZD/ZeD_CharacterWindow.lua:5839 "tab <id>", every frame the tab shows. Tabs added by support files: MS/traitsAsSkills.lua:1012, MS/EvolvingTraitsWorld.lua:1588, MS/SPNCC.lua:1171. Any throw in their render that their own pcalls miss lands here.
- ZD/ZeD_CharacterWindow.lua:1123 "tab frame <id>", every frame on any tab: each added tab's onWindowFrame (MS/traitsAsSkills.lua:976, MS/EvolvingTraitsWorld.lua:1611).
- An added tab's label, visible, scroll, buildFocusables, scrollKey and onClick have no pcall of their own (ZD/ZeD_CharacterWindow.lua:986, 1092, 1097, 1102, 1107, 1133): a throw goes to the window's guard (ZD/Organisms.lua:336, 509; ZD/ZeD_Panel.lua:93, 105) or, at open, to the direct trip at 7957. Example that reads the mod: MS/EvolvingTraitsWorld.lua:1595 (visible, safe as written).
- MS/TraitsTab.lua:70 "traits tab layout <id>", :79 "traits tab draw <id>", :90 "traits tab detail <id>", every frame: Evolving Traits World's rows on the Traits tab (MS/EvolvingTraitsWorld.lua:1261).
- ZD/IdentityTab.lua:56 "identity section <id> <fn>", height at :1737 and draw at :1860 every frame the Identity tab shows: MS/LifestyleHobbies_Looks.lua:398 and :988.
- ZD/ZeD_AddonAPI.lua:65 "add-on <where>" (ZeD.API.call; the file's header, 45-47, says counting toward safe mode is meant for add-ons). Per frame callers used by support files: ZD/EquipmentTab.lua:56, 62, 71, 83, 94, 140 (MS/ArmorMakesSense_Burden.lua:559); ZD/JournalTab.lua:183, 1788, 2181 (MS/LifestyleHobbies_Ambitions.lua:820); ZD/ItemCard.lua:95 while a card shows (MS/LifestyleHobbies.lua:193, MS/TheCoroner.lua:2025); ZD/ForagingTab.lua:1037, 1043, 1044, 1046 while the Foraging tab shows (MS/AnnLikkiHighlights.lua:295). ZD/ZeD_DpadWheels.lua:72, 74 (MS/AnnLikkiHighlights.lua:305): when a wheel's ring is built; how often was not traced.
- ZD/ObjectCards.lua:1134 "ObjectCards header <id>", :1630 "foot", :1681 "body", every frame a card of that kind is open: MS/LifestyleHobbies_Art.lua:224 (OC.register).
- ZD/ZeD_Moodles.lua:236 "moodle extras <id>", every 100 ms at the default pace (ACTIVE_MS, :413, :426-432): MS/LifestyleHobbies.lua:331, MS/LimberUp.lua:188, MS/NutritionReborn.lua:245.
- MS/TIYL_JournalBook.lua:856 "tiyl journal page <n>", every frame the journal book is open on a page whose draw throws (the book is an ISPanelJoypad, line 123, so this pcall is its only guard).
- MS/AutoHideHotbar.lua:146 and :160, every 15 ticks (see New): trips with the frame cap off.
- ZD/Organisms.lua:336 and 509 (the window guard): the two windows support files make themselves, MS/LifestyleHobbies_Playlist.lua:284 and MS/LifestyleHobbies_Workbench.lua:728, draw the mod's data inside a ZeD_Window, so an unguarded read there counts every frame.

Reported through ZeD.logOnce but paced or capped so they cannot trip alone (they can add a key to the several-keys count):
- MS/EvolvingTraitsWorld.lua:808 "etw row <id>": twice a second (:789).
- ZD/ItemFactsPanel.lua:748 "facts source <id>": with the card's model, every 250 ms or slower (ZD/ItemCardOrganism.lua:721, 811): MS/ArmorMakesSense.lua:75, MS/NutritionReborn_Card.lua:178. On the limit: one late frame breaks the streak.
- MS/ArmorMakesSense_Burden.lua:317: once a second (:70). MS/AnnLikkiHighlights.lua:87 (211, 255): once a second (:240).
- ZD/ItemTipRows.lua:717 (2 per item type, 6 in all), ZD/ListRefresh.lua:91 (6), ZD/RowMarks.lua:427 (6), ZD/ZeD_CardWindows.lua:202 (3 strikes), MS/REORDER_THE_HOTBAR.lua:53 (strikes).
- ZD/ZeD_MenuItems.lua:346 (500 ms, pause menu), ZD/ZeD_SideButtons.lua:247 (5 s), ZD/ObjectCards.lua:380 (the card's refresh beat) and :1559 (the card closes).
- One call per player action or event, never a streak: MS/WoundsOverhaul.lua:145, 167, 229; MS/TIYL_Survey.lua:128, 133; MS/TIYL_Journal.lua:351, 355; MS/TIYL_JournalBook.lua:844; MS/TIYL_Milestone.lua:100; MS/LifestyleHobbies.lua:498, 541; MS/LifestyleHobbies_Art.lua:321, 331, 351; MS/LifestyleHobbies_Menu.lua:216; MS/ArmorMakesSense_Burden.lua:328, 336; MS/BetterItemTransfer.lua:63, 69; MS/PZ_Optimization.lua:62; ZD/Overrides/ContextMenu.lua:413, 504; ZD/ZeD_Belt.lua:1127; ZD/StationAppliance.lua:227; ZD/IdentityTab.lua:420; ZD/AdminTab.lua:146, 462; ZD/ZeD_MessagesWindow.lua:679; ZD/ZeD_SideButtons.lua:233, 317; ZD/ZeD_MenuItems.lua:142, 181, 242, 301, 417; ZD/ZeD_MainMenuSpawn.lua:158 (main menu, not counted).

Hosts that already keep another mod's failure away from the watchdog (their own print or a silent pcall), for contrast: MS/VSKDash.lua:95-100, MS/MaskaradsSummerCar.lua:46, MS/VehicleClaims.lua:72-74, ZD/ZeD_Dashboard.lua:1635, 1647, 1668, 2393, ZD/ContainerGroups.lua:38-43, ZD/ContainerGates.lua:61-66, ZD/GridLayout.lua:99-104, ZD/ZeD_RadioExtras.lua:118-126, ZD/HealthTab.lua:533, 552, 980, ZD/ZeD_Belt.lua:552, 567, 644, 655, 670, 1094, ZD/ContainerControls.lua:683, ZD/ZeD_HudFade.lua:62, ZD/ZeD_Claims.lua:88, ZD/ZeD_RadioOps.lua:256, ZD/ZeD_SkillTipLines.lua:120, ZD/ZeD_HealthPartLines.lua:111, ZD/ZeD_ModPages.lua:242.

Limits of this list: it is every ZeD.logOnce, Safe.fault and Safe.guard site in v12/42 (262 lines) sorted by reading the call site and its pace. It does not prove which unguarded reads inside each support file's draw can throw; that needs each file read against its mod, as c49-B2 was. The smallest general cure is one helper, say ZeD.noteOnce(key, msg) (print once, no fault), used at the sites in the first group in place of ZeD.logOnce.

## c37: rawget uses
All 72 lines with `rawget(` under v12/42 were read (84 calls). 3 are wrong with an effect a player can meet, 12 rely on "own field only" but land on the same result today, 57 are fine.

One helper covers every fix below (shared, so ModOptionsOwners can use it too):
```lua
--- t's own field k; nil when the value is only what its class chain gives (the game's rawget reads on to the metatable)
function ZeD.own(t, k)
    local v = rawget(t, k)
    if v == nil then return nil end
    local mt = getmetatable(t)
    if type(mt) == "table" and rawget(mt, k) == v then return nil end
    return v
end
```

### Wrong, with an effect
- 42/media/lua/client/ZeD/ZeD_MoodleFrameworks.lua:152. c37-B1 above. Grade B, 1.2 only. Fix there.
- 42/media/lua/client/ZeD/Overrides/ForagePins.lua:178 (and :176). Grade C, both lines (main has the same two lines). `rawget(cls, "_zedOrigSetWorldMarkerPosition")` on ISWorldItemIcon, ISStashIcon and ISWorldItemIconTrack reads on to their parent ISBaseIcon, which got that field a few lines up (:150, the base's own placement). So `cls._zedOrigSetWorldMarkerPosition` becomes the base's function, not `own`, and the wrap at :180-183 calls the base's placement for all three. The three subclasses' own placement (game: ISWorldItemIcon.lua:68, ISStashIcon.lua:19, ISWorldItemIconTrack.lua:73) homes the pointer on the find's exact spot in its square (`xCoord % 1, yCoord % 1`); the base's (ISBaseIcon.lua:597) homes on the square's middle raised by half the icon, or on its corner. In search mode the hand for items on the ground, stashes and tracks points up to half a square off. Game check, one run: `print(ISWorldItemIcon._zedOrigSetWorldMarkerPosition == ISBaseIcon._zedOrigSetWorldMarkerPosition)` prints true and should print false. Fix: `local own = cls and ZeD.own(cls, "setWorldMarkerPosition")` at :176 and `cls._zedOrigSetWorldMarkerPosition = ZeD.own(cls, "_zedOrigSetWorldMarkerPosition") or own` at :178. (:176 alone is right today only because all three subclasses have their own function in 42.23.)
- 42/media/lua/client/ZeD/ZeD_ModPages.lua:144 (drawersOf, look). Grade B when a mod triggers it, 1.2 only (no such file in main). `rawget(t, k)` on the game's page classes reads on to the shared classes for every function the page class does not have itself: ISHealthBodyPartListBox has only doDrawItem, so render, prerender and updateTooltip are ISScrollingListBox's; ISSkillProgressBar's prerender is ISPanel's; createChildren of ISCharacterScreen and ISSkillProgressBar is ISUIElement's. A mod that wraps one of those shared functions is then named as drawing on the page, and scan (:216-229) adds a second tab for the game's page. Real case on this PC: Better Safehouse (Workshop 3634569678, BetterSafehouse_B42.lua:2409-2417) sets `ISScrollingListBox.prerender` to its own closure, so ZeD would add "Health (Better Safehouse)". The project's own rule says the shared classes are nobody's page (ZeD_StepAside.lua:466-470). Game check, one run: ZeD 1.2 and Better Safehouse on, open the Character window, look for the extra Health tab, or for "[ZeD] Mod pages: the game's health page is a tab: drawn on by Better Safehouse" in console.txt. Fix: `ZeD.StepAside.ownerOfFn(ZeD.own(t, k), MP.mods)`.

### Relies on "own field only", same result today (take the helper when the file is next open)
Each of these means to keep "the instance's own function or nil" and gets the class's function. Putting it back then leaves a copy of the class's function on the instance, or a later read uses a function caught earlier than meant. It only shows if the class's function is replaced after that moment, or is replaced on the class for one call by another mod.
- Overrides/Tooltip.lua:318 (drawRect, drawRectBorder kept and put back on every item tooltip at :337). The one most worth changing: tooltip mods swap draw calls for one render.
- Overrides/Tooltip.lua:70 (processCommand, put back at :93).
- ZeD_MainMenuOptions.lua:1495 (setStencilRect, clearStencilRect, put back at :1505).
- ZeD_SideButtons.lua:212 (getMouseX, getMouseY, put back at :219).
- ZeD_ModPages.lua:251 (the hosted page's prerender, render, update and pad functions, put back at :322-324).
- ModSupport/RealismV.lua:115 (three CharacterCreationMain functions, put back at :123) and :140 (disableBtn caught at watch time; the `or CharacterCreationMain.disableBtn` never runs).
- ModSupport/YouAreHere.lua:94 (Type, put back at :97: the map keeps its class's Type as a field of its own, the same value).
- PlayerTheme.lua:163 (basePre, baseRen are never nil, so `classFn` at :166 and its twin are never used).
- Overrides/Respawn.lua:85 (the comment expects nil; it is ISPanelJoypad.prerender as it was when the file loaded, and :275 calls that).
- Overrides/ContextMenu.lua:222 (always true; setting nil where there is no field does nothing, so no change needed).
- Overrides/ForagePins.lua:176 (see above).

### Fine (57 lines)
- Flags and fields no class holds (own in effect): ModSupport/AnnLikkiHighlights.lua:101, :157, :165, :178; ModSupport/AutoHideHotbar.lua:166, :170, :171, :173, :174; ModSupport/LootTrackerB42.lua:80, :84; Overrides/Belt.lua:94; Overrides/Respawn.lua:172; ZeD_Belt.lua:619, :2552; ZeD_ModMoodles.lua:112; ZeD_HudFade.lua:320, :321, :376, :445, :446, :620, :626, :634, :641, :651, :666, :678, :679, :694, :695, :698 (the stand-ins' metatable is a separate `{ __index = function }` table, which holds none of these keys).
- Plain tables with no metatable, or a separate `{ __index }` one: NearbyLoot.lua:61; PixelFontsExt.lua:362; ZeD_HudFade.lua:212; ZeD_StepAside.lua:470; shared/ZeD/ModOptionsOwners.lua:94, :138, :150; ItemTipRows.lua:375, :376, :399, :400 (a Java class's index table: its metatable is the parent's metatable table, which holds no methods; the four lines save, compare and put back on the same table).
- Compared with the class's or parent's value, so the read-through does no harm: ItemTipRows.lua:105 (fixed Dec 21); Overrides/TextScale.lua:280 (compares with ISUIElement's; the comment's reason, "the game keeps a copy on the class table", is the rawget rule misread, the code is right); PlayerTheme.lua:162, :172.
- The class's own field in every case: Overrides/TextScale.lua:296 and ZeD_ActionBar.lua:314 (derive sets Type on each class); ZeD_HudFade.lua:728 (all twelve wrapped methods are the classes' own, checked); ZeD_StepAside.lua:412 (all fourteen CORE functions are own in 42.23, checked); ZeD_MainMenuOptionsSub.lua:1025 (ISGameSounds has its own createChildren, ISGameSounds.lua:227); Overrides/MainMenu.lua:166 (all four hooks are set on the instance, ZeD_MainMenuOptions.lua:2624 on).
- Wants "own, else the parent's" and gets just that: ModSupport/LifestyleHobbies_DJ.lua:718; ModSupport/TheCoroner.lua:1025.
- Reads `__index` off a metatable, where the read-through gives the right chain: ZeD_ConsoleComplete.lua:64, :142.

## p6: p6-L2: the eight small 1.2 fixes, what a stable player meets and whether each copies alone
Three of the eight call ZeD.StepAside.ownerOfFn, which main does not have (added on bridges-12 by 941bab2ba; v12 ZeD_StepAside.lua:187-203). It is 15 lines and everything it calls (fileOf, readMods, ownerOf, ZED_ID) is on main, so it can be carried with them, but the three do not work without it. The reader's "each is small, carry its commit" misses this.

1. 9694ada02 Functional Gutters (Overrides/Stations.lua, 2 lines). Grade C. The mod's panel has a Build button (FG_UI_GutterPanel.lua:355-356): it calls ISEntityUI.OpenBuildWindow, then reads `ISEntityUI.players[n].windows["BuildWindow"]`. ZeD opens its Build tab and never fills the game's table, so until the game has filled it another way (a save does, ISEntityUI.OnSave) ISEntityUI.players is nil and the click ends in a Lua error after ZeD's Build tab has opened; the mod's gutter search is not typed in. Copies alone: yes, the two lines fit main's Stations.lua:148-151 as they are. One gap the fix keeps on both lines: EnsurePlayers only reads entityLayout.ini, so a player whose file has no `player:0` line (never opened one of the game's own entity windows) still gets the error. Harder form, in place of the one line: `ISEntityUI.EnsurePlayers(); local n = player:getPlayerNum(); local P = ISEntityUI.players; P[n] = P[n] or {}; P[n].windows = P[n].windows or {}`.
2. d6e10075f Ping Items! Friends (ZeD_Chat.lua, 13 lines). Grade C, multiplayer only. The mod puts its ping line straight into ISChat.addLineInChat (WorldPing_Chat.lua:78), not through OnAddMessage, and ZeD's chat only listens to OnAddMessage (main ZeD_Chat.lua:1570), so on a server the ping's chat line never shows in ZeD's chat; the mod's marker and floating notice still do. Copies alone: yes; main's ZeD_Chat.lua differs from v12's by these 13 lines only, so the file copies over.
3. ddeb54d8e Interactive Tailoring (Overrides/Garment.lua). Grade B. The mod replaces ISInventoryPaneContextMenu.onInspectClothingUI outright (interactiveTailoring_garmentUI.lua:5). When its file loads before ZeD's, ZeD wraps it as if it were the game's (main Garment.lua:90-97) and Inspect opens ZeD's card, so the mod's tailoring window cannot be reached; when ZeD loads first the mod wins and nothing is wrong. Copies alone: no. The check is `SA.ownerOfFn and SA.ownerOfFn(vanilla)`, so on main it copies clean (same blob as the commit's parent) and then silently does nothing. Needs SA.ownerOfFn.
4. 280c7c14d No Welcome Window (Overrides/Prompts.lua, 3 lines). Grade C. ZeD replaces the game's About mods panel with its own note, so the mod (which presses the game's OK as that panel draws) has no effect: the player gets ZeD's note once a game run on the Mods screen. Copies alone: no, and this one is a trap: the call `ZeD.StepAside.ownerOfFn(panel.render)` is not guarded and sits before the pcall, so on main it would throw in ModSelector.showNagPanel on the first open of the Mods screen every run. Carry SA.ownerOfFn first, or not at all.
5. d5c93599f Companion Dogs (MapsTab.lua loadLabels). Grade B, with one fact not traced. The mod wraps ISMiniMapInner.prerender (CompanionDogs_MapMarker.lua:167-171). Main's loadLabels (MapsTab.lua:541-547) hands that wrap, not the game's function, to GameCall on a stand-in with two methods. With a dog marked, the mod's drawMarker calls getWidth, getHeight and drawTextureScaledAspect on the stand-in: a Lua error each time ZeD makes a map. The fix's own note adds that the map's place names do not load, because the mod's file is then on the stack when the game reloads the label files; I confirmed the label load goes through reloadLuaFile (javap of WorldMapSymbolsV2.initDefaultAnnotations) but did not find the refusal itself in the jar, so grade C if only the error holds. Copies alone: yes; main's loadLabels is the commit's starting text and the new code uses only ZeD.GameCall.
6. 6b0f10f35 Working Knowledge (ReadMarks.lua). Grade C. ZeD works out read or unread itself (R.compute) and never asks a mod's wrap of ISInventoryPane.isLiteratureRead, so documents the mod keeps as read show with no read tick in ZeD's lists. Copies alone: yes; it asks getFilenameOfClosure directly and uses `call` and `readOrNot`, both on main (ReadMarks.lua:47, :134). Hand-apply: main's file differs nearby (1.2's R.pagesRead).
7. e416d7d0c Vehicle Repair Overhaul (Atoms.lua, ItemCard.lua, MechanicsTab.lua). Grade B. The mod hides the game's repairs it replaces in its wrap of buildFixingMenu (VRO_HideVanillaFixings.lua:239-247). ZeD's Vehicle tab and item card read the repairs straight from the game's list (ZeD.getFixes; main MechanicsTab.lua:644, :791, :1960; ItemCard.lua:464, :493, :606), so the hidden repairs are still listed there and can be done: the mod's rebalance is bypassed. Copies alone: yes. ZeD.fixListed and anyFixListed use only the game's functions; ItemCard.lua is the commit's starting blob, and the Atoms.lua and MechanicsTab.lua hunks sit on lines main still has (hand-apply, the files differ elsewhere).
8. c7c6fb73c All-In-One Tool (MechanicsTab.lua). Grade B. The mod's wrap of ISVehicleMechanics:getWrench adds a real Base.Wrench and Base.Screwdriver to the inventory when a toolbox is carried (AllInOne_ToolLogic.lua:160-173) and takes them back in its wrap of ISVehicleMechanics:close (:175). ZeD calls getWrench (main MechanicsTab.lua:916) but the game's window is never open, so close never runs: the lent wrench and screwdriver stay in the inventory until the next load or the character's death. Copies alone: no; MT.modClose returns at once without SA.ownerOfFn (guarded, so it is silent, not an error).

## c19: Locals near 200
How the game counts (read from the jar with javap, then measured): a function fails at its 201st local. Without -debug the count is the locals alive at once (a block's locals leave the count at its `end`). With -debug it is every local the function ever declares, parameters and for-loop variables included, each for loop's three hidden ones too; that count never goes down. A function inside another counts on its own.

Measured with hunt\run\k200\K200.java (the game's jar on the game's own Java 25; it calls LuaCompiler.loadis only, so nothing is run), over every .lua under v12\42\media\lua (490 files, 22,900 functions) and main\42\media\lua (409 files, 21,584 functions), once with zombie.core.Core.debug off and once on. "Room" is how many more locals the compiler took at the top of that function before it failed (probed by adding them, in memory only).

No file fails to compile in either mode on either line: 490 of 490 and 409 of 409, both modes.

Functions with 170 or more declared locals:

| Line | File | Function | With -debug: count (declared) | Room with -debug | Without -debug: count (alive at once) | Room without |
|---|---|---|---|---|---|---|
| 1.2 | client/ZeD/Settings.lua | main chunk | 199 | 1 | 111 | 89 |
| 1.2 | client/ZeD/Input/FocusManager.lua | `_handleSpatialNav`, line 1989 (to 2438) | 192 | 8 | 40 | 160 |
| 1.2 | client/ZeD/ZeD_WorldWindow.lua | `drawWorldContainerStrip`, line 3469 (to 3961) | 187 | 13 | 74 | 126 |
| 1.2 | client/ZeD/InventoryRenderer.lua | main chunk | 181 | 19 | 181 | 19 |
| stable | client/ZeD/Settings.lua | main chunk | 198 | 2 | 110 | 90 |
| stable | client/ZeD/Input/FocusManager.lua | `_handleSpatialNav`, line 1989 (to 2438) | 192 | 8 | 40 | 160 |
| stable | client/ZeD/ZeD_WorldWindow.lua | `drawWorldContainerStrip`, line 3437 (to 3927) | 187 | 13 | 74 | 126 |

Notes:
- InventoryRenderer.lua's main chunk on 1.2 is the only one near the limit for players too: 181 file-level locals alive at once, 19 from failing in every game, -debug or not (159 on the stable line, so 22 were added on 1.2).
- Just under the line: AnimalsTab.lua's main chunk, 169 on 1.2 and 165 on the stable line, all alive at once (room 31 and 35 in both modes). Next: CraftingCore.lua's function at line 4012, 163 declared (room 37 with -debug); MechanicsTab.lua's main chunk, 150 declared.
- KCheck.java compiles with the flag off, so of the rows above it can only ever catch InventoryRenderer's. With the one line in S1's fix it catches all of them.
- The full output is hunt\run\k200\result_170.tsv (threshold 170) and result_150.tsv (threshold 150).

## c51: Server commands

One listener takes every ZeD command: Srv.onCommand (ZeD_ServerCore.lua:238-252). Before any handler runs, for every row
below: the module must be one of ZeD's; the player comes from the event (the game binds it to the sender's connection,
GameServer.receiveClientCommand, so no client can name another player); the general limit is 10 commands in 5 s per account,
dropped with no answer; the gates refuse a banned account and one that has not answered the join rules (open through the
gates: hello, a_hi, and for the rules gate m_get and m_agree); then the capability (cap), then the command's own limit; the
handler runs in pcall. "Own" means the handler only ever reads or writes the sender's own record. FLAG marks a command that
acts on something the client says with no way for the server to check it.

Plain players (no capability asked):

| Command | Checks on arguments | Own limit | What a modified client could do |
|---|---|---|---|
| ZeD hello | none read | 5 s | Nothing: gets its own flags, the board, the settings |
| a_hi | sid must equal the server's own number for the player (a double, about 16 IDs wide) | 5 s | Store a neighbor Steam ID string on its own record; bans match on the server's number, so nothing follows |
| a_power | id on the power list and the sender holds that power's capability; on is a boolean | 1 s | FLAG (log only): write "power on/off" lines about itself that are not true; needs the power |
| a_done | id whole; the call must have been sent to this account, which must hold the call's capability | none | Staff only in effect: say a game call was made that was not; the server re-checks bans and kicks after 10 s |
| a_looked | look id must be the one in flight, sent to this account, in 10 s; needs SeeNetworkUsers and BanUnbanUser; 20 rows at most, strings typed and bounded | none | FLAG: staff who can unban anyway can close a ban row by reporting the name as not banned twice |
| c_info | none read | 5 s | Nothing: own safehouse, faction, invitations |
| c_cancel | kind is safe or fac; who a string of 1 to 64; sender must own the safehouse or faction (or hold the staff capability); the invitation must exist | 1 s | Nothing beyond its own invitations |
| m_get | none read | 1 s | Nothing: the public board |
| m_agree | rev whole and not past the server's, else the server's | 2 s | FLAG: agree to the rules without showing them (the file says so; nothing can tell) |
| odo (dash) | veh a whole number in the short range; miles 0 to 10,000,000; trip <= odometer; booleans; sender is the driver, or was within 10 s with nobody at the wheel since; odometer only forward, trip bounded by it | none | FLAG (bounded): set its car's odometer forward to any figure; with save = true make the server send the car's mod data to nearby clients 2 times a second |
| ask (dash) | veh in range; sender sits in that car and is not the driver | 1 s | Nothing: reads its own car's figures |
| ash (dash) | veh in range, open a boolean; sender sits in that car | 0.5 s | Toggle the tray of the car it sits in; each one sends the car's mod data out |
| name (dash, 1.2 only) | veh in range; name a string of at most 28, no control characters; sender in the car or within 8 tiles, and holds its key or the key is in the ignition (or is staff) | 1 s | Name or unname a car it has the key to; any words, logged |
| x_claim | setting on; veh in range; within 6 tiles; not burnt; not driven by another; saved to the database; not claimed; not on another's safehouse lot; under the per-player count and the 5000 total | 1 s | Nothing beyond the rules |
| x_release | key matches "v" and digits, 16 at most; sender owns the claim or holds ManipulateVehicle | 1 s | Nothing: own claims |
| x_veh | veh in range; no reach test | 0.3 s | Learn who holds the claim on any loaded car by walking the ids from anywhere (owner name and key only, no place) |
| x_mine | none read | 1 s | Nothing: own claims |
| x_took | setting on; x, y whole and on the map, z whole; within 150 tiles and 2 floors of the sender; the square inside a safehouse; 12 rows, counts 1 to 9999, names cut to 40; from matches letters, digits, _ | 0.5 s | FLAG: the whole report is the client's word. Report takes that never happened, or report nothing and take freely. Lines name only the sender, say "reported by their game", and stay in its own 100-line share |
| p_dial | mutes, if sent, as p_mute | 5 s | Nothing: own box |
| p_got | ids.n 0 to 10, each id whole; only the sender's box is touched | none | Delete its own waiting letters |
| p_mute | names.n 0 to 200, each a line of 1 to 64 | 2 s | Nothing: own list |
| p_send | cid of letters, digits, - _ up to 32; to a line up to 64 and a name the server has met; subject up to 80; text 1 to 2000; 60 an hour, kept across restarts | 2 s after an accepted letter | B1: push every waiting letter out of an offline player's box (50 letters, about 100 s). Also learn which names have ever joined (refusal "to" against ok) at the general limit, since refusals start no limit |
| t_new | kind on the list; text 1 to 1000, length tested before cleaning; report: who a string, n 0 to 11, each line's strings cut before cleaning; 5 open per player, 300 in all, a cap on all players' characters; place and nearby names stamped by the server | 60 s after an accepted ticket or a forged refusal | FLAG: the chat lines of a report are the reporter's word (the card says so). A report that names a staff member bars that member, unless an admin, from answering, closing, marking spam or deleting it |
| t_filed | id whole; own ticket | none | FLAG (harmless): say its ticket was filed in the game when it was not; staff see it as unlinked |
| t_mine | none read | 5 s | Nothing: own tickets, 50 rows |
| t_one | id whole; own ticket (another's answers as "gone") | none | Nothing |
| t_reply | id whole; own ticket; status allows a reply; text 1 to 1000; 40 lines a thread | 10 s after an accepted reply | Nothing beyond its own tickets |
| t_read | id whole; own ticket | none | Nothing |

Staff (the capability is tested from the player's own role on the server at every command):

| Command | Capability | Checks on arguments | Own limit | What a modified staff client could do |
|---|---|---|---|---|
| a_players | SeePlayersConnected (offline rows: SeeNetworkUsers) | none read | 2 s | Nothing more than the list |
| a_card | CanSeePlayersStats | user a clean name up to 64; offline cards need SeeNetworkUsers; place hidden for a higher role | 0.5 s | Nothing more than the card |
| a_tp, a_bring | TeleportToPlayer, TeleportPlayerToAnotherPlayer | user clean, online, not self, not a higher role | none | These only log and ack; the game's own call is the client's and the game tests it. A modified client can skip the ask and leave no ZeD line |
| a_kick | KickUser | as above, and not a role with CantBeKickedByUser; reason 1 to 200 | none | As a_tp |
| a_warn | AddUserlog | user known, not self, not higher; reason 1 to 200; n 1 to 10 | none | As a_tp |
| a_mute | BanUnbanUser | user clean, known, not self, not higher (any name can come off); 500 mutes at most | none | Mute or unmute within rank; the list goes to every client |
| a_role | ChangeAccessLevel and ModifyNetworkUsers (offline target: SeeNetworkUsers) | user clean, known, not self; role exists; neither the new role nor the target's is above the sender's | none | Writes the saved role and a banned name's restore role before the game's call is made; only to roles it could give anyway |
| a_skill | AddXP | user online; perk a known id; dir 1 or -1; level stays 0 to 10 | none | As a_tp |
| a_bans, a_repeats | BanUnbanUser, DisplayServerMessage | none read | 1 s | Nothing more than the lists |
| a_ban | BanUnbanUser | target a clean name, Steam ID or IP; length on the list; reason 1 to 200; not self, not protected, not higher (a name never met: permanent only, the game tests it); no second row; room in the tables | 1.5 s after an accepted ban | Ban within rank only |
| a_unban | BanUnbanUser | id whole and a row, or a clean name, Steam ID or IP; never its own ban | 1.5 s after an accepted unban | Lift any ban, a higher role's included (the game allows the same) |
| a_gameban | BanUnbanUser | id whole, a timed row without the game's ban | none | Nothing beyond the row |
| a_msg, a_repeat, a_stop | DisplayServerMessage | text 1 to 200; every is 15, 30, 60 or 120; 10 repeats; id whole and a row | none | Nothing beyond the capability |
| a_spawn | AddItem | item matches Module.Type up to 128 and is found by the game; n 1 to 100; to is me, ground or an online name up to 64 | 0.5 s | Up to 200 items a second into any online player's inventory, each logged: what the capability is for |
| a_rolelog | RolesWrite | what on a list of six; role 1 to 64 | none | Log lines only |
| m_save | ChangeAndReloadServerOptions | message up to 600, appeal up to 120, 30 rules of 1 to 200; base must be the current save count | 3 s after an accepted save | Nothing beyond the capability |
| m_post | DisplayServerMessage | text 1 to 500; 50 posts | 5 s after an accepted post | Nothing beyond the capability |
| m_pin, m_del | DisplayServerMessage | id whole and a post; not a post by a higher role | 0.5 s | Nothing beyond the capability |
| x_save | ChangeAndReloadServerOptions | set a table, every field typed and held in range (Ex.clean); was must match the current set | 1 s | Nothing beyond the capability |
| x_tp | TeleportToCoordinates | setting on; x, y whole, 0 to 60000 | 1 s | Log and ack only, as a_tp |
| l_query | AnswerTickets | kind and when on their lists; who up to 64; find up to 64; 16 codes; page, around, qid whole; PvP lines need PVPLogTool, IDs on ban lines BanUnbanUser, a higher role's place hidden | 0.4 s | Nothing more than the view allows |
| l_tonote | AnswerTickets | ticket id and line number whole; the line must be one this reader may see | 1 s | Nothing more |
| l_probe | RolesWrite | none read | none | Counts only |
| t_queue | AnswerTickets | status, kind, mine on their lists; who and find up to 64; page whole | 1 s | Nothing more than the queue |
| t_card, t_cardoff, t_take, t_close, t_reopen, t_spam, t_unspam | AnswerTickets | id whole and a ticket; status must allow the act; a staff member named in a report is refused | none | Nothing beyond the capability |
| t_answer, t_addnote | AnswerTickets | as above; text 1 to 1000; 40 thread lines, 20 notes; room in the table | none | Nothing beyond the capability |
| t_delete | RolesWrite | id whole and a ticket | none | Nothing beyond the capability |
| t_sync | AnswerTickets | 20 rows a call; each row's id whole, author and words strings, cut and cleaned; adoption capped (100 open, 3 an author, the players' character cap) | 1 s | FLAG: the rows are the client's word about the game's ticket list. Forge up to the caps of adopted tickets under any author name (shown as from the game, logged as not proved), and send one row with a huge id: md.gameMax takes it with no upper test, and no later game ticket is adopted until an honest staff client's reset lowers it (:992) |
| t_gamediff | AnswerTickets | 50 rows each; ids whole; an answer must match the linked record's author and words | 1 s | FLAG: unlink any linked ticket by saying its game row is gone; add one "from the game" note to a ticket |

Listeners outside Srv.onCommand, on the game's own commands (no general limit applies to these):

| Command | Where | Checks | What a modified client could do |
|---|---|---|---|
| vehicle attachTrailer (log) | ZeD_ServerLog.lua:395-408 | both ids whole and >= 1 (B4: id 0 refused); both cars within reach of the sender; 4 a minute per player; a line only if the tow really formed 10 s later | Nothing: no line without a real tow |
| vehicle attachTrailer, startEngine (claims) | ZeD_ServerExtras.lua:350-391, only once claims with tow or drive have been on | ids read as the game reads them; acts only against the sender (breaks the tow, shuts its engine off) when a claim blocks them; refusal lines paced 5 s | Nothing against others; the failure line is not paced (S1) |
| ISLogSystem writeLog | ZeD_ServerCore.lua:284-299 | a logger name that reduces to "zed" is dropped; any other passes to the game, which lets any client write any logger | Cannot forge the ZeD log; other mods' logs as in the plain game; the Log view keeps 20 a minute per sender in its own 300-line ring, marked not proved |

## c45: The reader's claim "all 43 files return before any require or hook when their mod is off"
Holds for all 43. The top of each file was printed with comments and blank lines left out and read: before the
guard line there is nothing but local constants (MOD_ID and the like; a local MODS / PACK_MODS / MOD_IDS / NOTLOC
table in AnnLikkiHighlights, ContextMenuIconPacks, CommonSense, EquipmentPanels; FRESH_MS in BetterVoip; TAS_ID in
EvolvingTraitsWorld) and the local mod-on function, whose only call out is getActivatedMods(). No require, no
Events line, no global written, no ZeD table touched. Guard lines: AdvancedLumberjack 25, aLootIsFirst 29,
AnnLikkiHighlights 71, AnthroTraits 38, AP 25, ArmorMakesSense 44, ArmorMakesSense_Burden 53, AtmosphericLooting 62,
AuDmodMechanicSoundB42 33, AutoHideHotbar 69, BagAndBind 23, BB_WhereAmI 29, BetterItemTransfer 43,
BetterModExperience 62, BetterVoip 34, BetterWalkieTalkies 36, BLTAnnotations 38, Buildable_Roofs_Garage_Doors 19,
CleanHotBar 25, Clear_SkillSheet 54, ComfortableDryingRack 28, CommonSense 32, ContainerCapacityIndicator 45,
ContextMenuIconPacks 38, CraftOutputDestination 25, CustomMapLabels 36, DRAW_ON_MAP 46, EquipmentPanels 26,
EURY_CRAFTING 22, EvolvingTraitsWorld 47, ExpRecovery 52, GeneralMod 40, GSA_M2FlamethrowerNew 26, Horse 24,
HorseUtilityAddon 28, IconsInventory 25, ImmersiveMoodles 42, ImmersiveSearching 68, ImmersiveWeighing 29,
ItemCondition_KingEJ 26, ItemConditionRestored 52, ItemInspectionUI 37, KADropnLoot 47.
The one thing done before a guard that is more than a constant: AnnLikkiHighlights.modsOn() (59-70) sets m.active
on its own local MODS rows while it looks; local to the file, gone when it returns. Files that do work before
their guard: none.

