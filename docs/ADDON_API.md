# ZeD-GUI add-on API

*The plug-in points ZeD keeps stable for add-ons, with the add-on ZeD-GUI: Loadouts as the worked
example (Loadouts, outfits and Restock left ZeD for it in 1.0; it talks to ZeD only through these, and its files are
listed at the end). The code of each point is in the file named, with the same fields in a comment block.*

An add-on is a separate mod that requires ZeD-GUI (`require=\ZeD_UI` in its `mod.info`). It never reaches into
ZeD's private code: its `local` functions, its windows' `_fields`. It uses the calls below and the game's own hooks.
When a point you need is missing, ask for one rather than patching ZeD (ZeD Multi-Slot's `ADDON_GUIDE.md` shows how
an add-on is put together).

## The version and the rules

```lua
if ZeD and ZeD.API and (ZeD.API.VERSION or 0) >= 1 then ... end   -- ZeD_AddonAPI.lua
```

The number goes up only when a call changes. A point added later (the guide says in which version) is tested by its own
name: `if ZeD.ItemFactsPanel and ZeD.ItemFactsPanel.addSource then ... end`.

The points below, up to Older points, keep these rules (an older point may differ: the comment in its file says):

- **Idle when nothing registers.** No empty section, page, slice, chip, menu row or controller stop.
- **Your errors stay yours.** Each callback runs in `pcall`; an error is logged once (it also counts toward Safe
  mode) and only your part is left out for that frame. ZeD's own drawing goes on.
- **Same id again replaces.** A reloaded file does not show twice. Lower `order` comes first (default 100).
- **When to register.** Any time; `Events.OnGameBoot` (every file loaded) is the usual place:

```lua
function EL.register()
    if not (ZeD.API and (ZeD.API.VERSION or 0) >= 1) then return end
    ZeD.EquipmentTab.addSection("loadouts", { ... })
end
Events.OnGameBoot.Add(EL.register)
```

## Helpers

| Call | What it gives |
|---|---|
| `ZeD.API.call(where, fn, ...)` | `fn(...)` in pcall; nil and one log line when it throws |
| `ZeD.API.state(win, key, init)` | your own table on a ZeD window, kept as `win[key]` (pick a key of your own: Loadouts uses `_el`, `_jl`) |
| `ZeD.API.player(win)`, `ZeD.API.playerNum(win)` | the window's player and local player number (split-screen safe) |
| `ZeD_CharacterWindow.drawerPanel(win)` | the tab drawer's panel (parent your own boxes, a search field, to it) |
| `ZeD_CharacterWindow.cardOpen(win)`, `.activeTab(win)`, `.getWindow(pn)` | an item card over the tab (not the Equip tab's own card); the tab showing; player pn's window |
| `ZeD_CharacterWindow.openTab(pn, tabId, toggle)` | opens the Character window on a tab; true when it did (false for a split-screen player on the game's own windows). `toggle` true: asked again, it folds or closes |
| `ZeD.EquipmentTab.focus(win)` / `setFocus(win, id)` / `clearSelection(win)` / `followY(win, id, y)` | the Equip tab's pad focus, closing its card, the pad's scroll-follow for your stop |
| `ZeD.EquipDoll.slotForLoc(loc, bands)`, `ZeD.EquipDoll.beltSlotFor(win, slotType)` | a worn place's or a belt slot's doll slot id |

The UI kit you draw with (so an add-on looks like ZeD): `ZeD.Atoms`, `ZeD.Molecules`, `ZeD.Focus.mark`,
`ZeD.Input.Focus`, `ZeD.Help.set`, `ZeD.Popups`, `ZeD_ContextList` (and the right-click rows' fields below),
`ZeD_ScrollbarState`, `ZeD_SearchField`, `ZeD.Stations.drawSelect`, `ZeD.PadGlyphs`, `ZeD.Safe.on`, `ZeD.T` (tokens),
`ZeD.TM` (text measure), `ZeD.tr`, `ZeD.uiSound`.

Around timed actions you queue yourself, set `ZeD.PutBack.queuing = true` and then back to what it was, so Put things
back never takes them for the player's own (Loadouts' `queueActs`).

## The plug-in points

### Equip tab: a section under the doll and the lists, and a takeover (`EquipmentTab.lua`)

`ZeD.EquipmentTab.addSection(id, def)`: `order`, `visible(win)`, `beginFrame(win)` (every frame the tab draws, first),
`h(win, w)`, `draw(panel, win, x, y, w, view)` -> height, `onClick(win, x, y)` -> true when taken,
`focusables(win, elements)` (append your stops), `land(win, elements)` (every build: set `elements._focusIdx`),
`scrollKey(win)` -> a string (the stops are built again when it changes), and `takeover(win)` -> nil or
`{ render(panel, win, x, y, w, h), focusables(win), scroll(win), scrollKey(win) }`. While a takeover holds the drawer
ZeD hides the item card, the slots' zones and the tab's scroll, and the pad's stops are the takeover's alone.

Give `h`: a section with no height is not drawn. A takeover has no `onClick` of its own: every press in the drawer comes
to the section's, even while the section is hidden, so clear your click zones in `beginFrame` and return true for each
press while your takeover is up. ZeD asks `takeover` several times a frame: keep it cheap and return the same table
each time.

Loadouts: the fold is the section, the to-do its takeover (`takeover = function(win) return EL.todoOpen(win) and
TAKEOVER or nil end`).

### Doll: marks in empty slots (`EquipDoll.lua`)

`ZeD.EquipDoll.addOverlay(id, { slots(win, bands) -> { [slotId] = g }, draw(panel, x, y, size, g) })`. A small-slot
row with a mark shows even while it is empty. Loadouts: what the applied loadout is missing, faint in a dashed box.

### Journal: a page (`JournalTab.lua`)

`ZeD.JournalTab.addPage(id, def)`: `key` (the tab's words), `order`, `visible()`, `render(panel, win, x, y, w, h)`,
`onClick`, `onRightClick`, `focusables(win)`, `modal(win)` (its stops alone hold the pad), `scroll(win)`,
`scrollKey(win)`, `syncChildren(win, shown)` (every frame), `searchField(win)` and `placeSearch(win, x, y, w, h)`
(your own search box in the header's place), `listOpen(win)` / `shutList(win)` (your pop-up list). Pages come after
ZeD's four. Pick one by id: `ZeD.JournalTab.openPage(winOrPn, "loadouts")`, after `ZeD_CharacterWindow.openTab(pn,
"journal")` (false while the window is closed); a page that hides while open goes back to the first.

### Controller wheel: a slice (`ZeD_DpadWheels.lua`)

`ZeD.DpadWheels.addSlice("character", id, { order, visible(p, pn), entry(p, pn) -> slice })`: the slice has ZeD's own
shape (`name`, `icon`, `detail`, `off`, `sub(p, pn)` -> the inner ring, at most `ZeD.DpadWheels.MAX_INNER`, or
`run(p, pn)`). It goes after ZeD's slices, before the belt. `ZeD.DpadWheels.openCharTab(p, pn, tabId)` opens a
Character tab with the pad in it (Loadouts' ring opens the Equip tab's to-do).

The wheel `"search"` (1.1) adds to the World wheel's Search ring; its slices take `run`. A slice may also give `tex` (a
texture in place of `icon`), and an inner ring's slices `key` (a name of their own each, for saved quick chords).
`MAX_INNER` is 11.

### Item card: a mark, a body section, a model value (`ItemCard.lua`)

```lua
ZeD.ItemCard.addMark("lists", { order = 10, icon = "loadout", label = "UI_ZeD_Lists_Lists",
    state = function(item, pn) return { on = true, text = "in 1 loadout", hint = "..." } end,   -- nil: no mark
    activate = function(card, rect, pad) ... end })
ZeD.ItemCard.addSection("lists", { order = 10, draw = function(card, item, x, y, w, compact) return h end })
ZeD.ItemCard.addGen("lists", function() return L.gen end)   -- the card's model is built again when it changes
```

ZeD draws the chip after Favorite, No craft and Dispose, gives it the pointer's press and the pad stop
`toggle_<id>`, and leaves it out in Lite. Sections draw after the facts, before "Used to make". A mark's state is
part of the card's model (kept a moment): anything it shows must move a gen when it changes. Pick an id of your own (ZeD
uses `fav`, `nocraft`, `dispose`, `protect` and `unwanted`). In `activate`, `card.item` is the item, `card.playerNum` the
player and `rect` the mark's place on the screen.

Rows in the item's facts panel (1.1, `ItemFactsPanel.lua`), for a mod that adds lines to the game's item tooltip:

```lua
ZeD.ItemFactsPanel.addSource("mymod", function(item, player, key)   -- key: the item's panel ("nutrition"...) or nil
    return { { label = "Burden", value = "2 / 4", valueClass = "warn" } }, "garment"   -- rows (or nil), the group to follow
end)
```

The rows are one group of the panel, drawn as the panel's own (a thin rule above). The group to follow is a panel
group's key ("garment" on clothing, "macros" on food, "amount" on a drink); nil or unknown: at the end. An item with
no panel gets a plain Facts panel. A row takes `label` (needed), `value`, `valueClass` (`"good"`, `"warn"`, `"bad"` or
`"dim"`), `isSub` (set in under the row above) and `short` (a shorter label). Asked each time the card builds its model; a source that throws is left out.

### Options: rows among ZeD's, showIf, the Additions preset (`shared/ZeD/AddonOptions.lua`)

- `ZeD.Options.addGroup { owner, title, after, rows }`: a group of your own on ZeD setup (version 1).
- A row's `showIf = "<option id>"`: the row is not shown while that option of the same owner is off.
- `ZeD.Options.addRows { owner, into = "UI_ZeD_Options_ZedAdditions", afterRow = "hiddenFacts", rows }`: your rows
  inside a ZeD group.
- `ZeD.Options.joinPreset { owner, id, presets = { v1, v2, v3 }, wasOn = item }`: the option becomes an addition:
  the presets (Vanilla, Vanilla Plus, Vanilla Access) set it, a change makes the preset read Custom, Lite and
  Defaults put it to `presets[1]`; `wasOn` is where it starts for a player who had ZeD saved before it existed.
  Join at file load, when the option is made. It takes the option's `onChange`, so set none of your own. The owner and
  the id are letters, digits and underscores only.
- `ZeD.Settings.savedValue(owner, id)`: a value ModOptions.ini had when the game started (to carry a value saved
  under another owner): the item's number, false for a line with no number, nil for no line.

Loadouts (`ZeDLoadouts/Options.lua`): the add-on makes its two options under its own owner, at file load, then

```lua
ZeD.Options.addRows { owner = "ZeDLoadouts", into = "UI_ZeD_Options_ZedAdditions", afterRow = "hiddenFacts",
    rows = { { "loadouts", "onoff", default = 1, nameKey = "UI_ZeD_Settings_Loadouts", tipKey = "UI_ZeD_Settings_LoadoutsTip" },
             { "restock", "radio", default = 2, showIf = "loadouts", nameKey = "UI_ZeD_Settings_Restock",
               tipKey = "UI_ZeD_Settings_RestockTip" } } }
ZeD.Options.joinPreset { owner = "ZeDLoadouts", id = "loadouts", presets = { 1, 2, 2 }, wasOn = 2 }
ZeD.Options.joinPreset { owner = "ZeDLoadouts", id = "restock", presets = { nil, 2, 3 } }
```

Before 1.0 ZeD's own `Settings.lua` made the two under ZeD's owner. The add-on carries a player's values once: while
`ZeD.Settings.savedValue("ZeDLoadouts", id)` is nil and `savedValue("ZeD_UI", id)` holds a number, it sets that.

### Pixel icons (`Atoms.lua`)

`ZeD.PxIcon.addWarm({ ids })`: your icons are asked for with ZeD's own, so they never draw blank the first time.
`ZeD.PxIcon.addMark(id, "blue" | "red" | "gold")`: the color of an icon's plus, minus or arrow (an id ZeD colors keeps
its color). The pictures live in `media/textures/ZeD/wheel/<size>/zw_<id>.png` (and `_mk.png` for the mark).

### Over the head: a job's line in the thought bubble (`ZeD_ActionBar.lua`)

```lua
ZeD.ActionBar.addLine("restock", function(pn)
    return { head = "Restock", line = "Bandage x2 from the Bathroom Cabinet", tone = nil }   -- nil: no job
end)
```

For a job that runs many actions in a row. While an action runs, `line` takes the bubble's second line (where the
item's name goes); while none runs, the bubble shows `head` over `line` and no bar. `tone` colors the head: `"good"` at
the job's end, `"dim"` for a stop; return the end for a moment, then nil. Both are drawn in capitals and cut at
`ZeD.ActionBar.LINE_MAX` (40): the head in the 5 x 7 face, the line in the 3 x 5. The bubble is the Detailed one while a
line is up, whatever the Action bar setting. With two add-ons' lines up, the one registered first shows. Loadouts: the
restock's step ("Screwdriver, Crate, 1 of 3", "Walking to 2 of 3, 0:40 left").

`ZeD.Bubbles.noteIcon(pn, "check")` (`"check"` is the only one): a small bubble over the head holding a green check, in the stack with the speed
and search bubbles, for `ZeD.Bubbles.NOTE_MS` and then faded. The same kind again restarts its time. Loadouts shows it
when a restock is done, and returns no line for the thought bubble from then on.

`ZeD.ActionBar.clearEnd(pn)`: drops the last action's end bubble (its DONE or stopped state, held a moment before it
fades) for player `pn`. For a job that shows its own end: Loadouts calls it with its check, so the bubble does not say
done twice.

### Right-click rows

A row added to the game's context menu shows in ZeD's menu as it is (`ContextMenuRegistry.lua`). Fields ZeD reads on
an option besides vanilla's: `zedPx` (a ZeD pixel icon id for its picture), `zedCategory` (its group: a rule between
groups in the list look), `zedCheck` (true / false: a checkbox in the icon's place, in both looks). A row of your own
`ZeD_ContextList` takes `def.check` (a function or a bool, read live), `def.heading` and `def.keepOpen` (the list
stays after the press, for ticking boxes); Loadouts' item-card pop-up uses all three. Opening one:

```lua
local m = ZeD_ContextList:new(pn, "cursor", x, y, { item }, rows, nil)   -- rows: { { name, onFire, ... }, ... }
m.headText = "In 2 loadouts"
m:initialise()
m:open()
```

### Older points

`ZeD_CharacterWindow.addTab`, `ZeD_WorldWindow.addTab`, `ZeD.Belt.addBox` / `addMeter` / `addHold`,
`ZeD.GridLayout.register` (version 2), `ZeD.ItemRules.register`, `ZeD.ContainerControls.addProvider`,
`ZeD.ContainerGates.add`, `ZeD.ContainerGroups.add`, `ZeD.SkillsTab.addExtras`, `ZeD.HealthTab.addExtras`,
`ZeD.MapsTab.addExtension`, `ZeD.ItemFactsPanel.register`, `ZeD.ObjectCards.register`. Also:
`ZeD.Moodles.addExtra` / `setStandIn`, `ZeD.Dashboard.addExtra`, `ZeD.ForagingTab.addSwitch` (1.1),
`ZeD.MechanicsTab.addExtras`, `ZeD.IdentityTab.addSection`, `ZeD.Belt.addSplit` / `addAlpha`, and on both windows
`addContainerProvider` (more containers) and `addStripDecorator` (a mark on a container's button). The comment above
each one in its file has the fields. `docs/reference/HOOK_MAP.md` says which mods use many of them.

### Not promised, but an add-on of ours leans on it: keep it stable

ZeD-GUI: Quick Loot (Dec 6 2026, its own repo `mods/ZeD-QuickLoot`, mod id `ZeDQuickLoot`) calls these. They are not
part of the promise above, but change one only with a look at Quick Loot first (its sim: `tests/quickloot_sim.lua`).

- `ZeD.ContainerControls.moveItems(p, items, dest)` and `.lootAll(p, src, dest)`: every Take, Take all and Store all.
- `ZeD.ItemRules.filter(items, dest, p, nil)`: Empty to the floor. `ZeD.SmartAttach.after(p, items)`: after a single Take.
- `ZeD.EscapeTakers` (it registers `quickLoot`); `ZeD.Input.Focus.menuClosed(win, pn)` and `.getFocusedWindow(pn)`.
- `ZeD.FacePop._click` (a table: `obj`, `at`), `ZeD.TwoWayFull.showingObj(pn, obj)` and `ZeD.TwoWayFull.views[pn]` with its `close()`:
  an oven or fridge click shows the list and puts away the face pop-out the same click opened (0.1.2, the director).
- `ZeD_Window` derived like `ZeD_SeatChooser`: `update`, `onMouseDown` / `onMouseUp`, `titleBarHeight`, `footerHeight`,
  `getFooterPrompts`, `closeAction`, `setStencilRect` / `clearStencilRect`.
- `ZeD.Molecules.drawBand` (spec.lead, spec.buttons, the rects it returns), `.scrollBar`, `.drawEmptyLine`, `.bandH`.
- `ZeD.Atoms.loadText`, `.truncateText`, `.drawTextRight`, `.drawDividerH`.
- `ZeD.Focus.mark` (opts `{ win, focused = true, zone }`), `ZeD.Help.set`, `ZeD.playerRect`, `ZeD.windowsFor`,
  `ZeD.Safe.on("windows")`, `ZeD.padStart`, `ZeD.tr`, `ZeD.trDefaults`.
- Tokens: `T.px`, `T.rowH`, `T.fontF1` / `F2`, `T.text`, `T.textSec`, `T.textDim`, `T.textOnFocus`, `T.accent`, `T.hover`,
  `T.danger`, `T.selectionA`, `T.scrollbarW`, `T.sp.sm`.
- `ZeD.PopClear.spot`, `ZeD.PxIconStripMark`, `ZeD.PadGlyphs.stripH` / `stripW`, `ZeD.Atoms.drawPxIcon`, `ZeD.TM`,
  `ZeD.logOnce`, `ZeD.uiSound`; `ZeD_Window`'s `_resizeZoneAt`, `_resizeStep`, `_stopResize`, `resizeWidgetHeight`,
  `resetWindow`, `setWindowShaded` and `isKeyConsumed`; tokens `T.marks`, `T.accentText`, `T.disabledAlpha`, `T.surf2`,
  `T.hair` and `T.sp.iconGap`.
- Behavior: the loot page watch acts only while `getPlayerLoot(pn)` is visible (Quick Loot wraps
  `ISObjectClickHandler.doClick` and hides the page after the game's click shows it); ZeD_CharacterWindow's no-op
  `ISButtonPrompt.onYPress` takeover (Quick Loot wraps it, and `Focus.held(pn)` stops ZeD's Y tap while its list holds
  the pad); Open re-shows the loot page with `setNewContainer` and `forceSelectedContainer`, and the watch opens the
  World window there.

ZeD-GUI: Casualties Undead (its own repo `mods/ZeD-Casualties`) leans on these:

- `ZeD.HealthTab.renderFill` (it wraps it), `.menuIsOpen(win)`, `.closeMenu(win)`; `ZeD.TabFill`;
  `ZeD.ObjectCards.kinds.medic` and `.ui`; `ZeD_BodyFigure:new`, `ZeD.partLabel`, `ZeD.Input.Detector`,
  `ZeD.Atoms.drawSmoothBar`, `.drawStatusDot` and `.wrapText`, `ZeD.Molecules.drawSectionHeader`.
- The Character window's `_healthFigureExpanded`, `_healthPress`, `_lastPinnedInjuryKey`, `_healthView`, `_healthBand` and
  `_healthInjuryZones`.

ZeD-GUI: Multi-Slot leans on `ZeD.InventoryRenderer.isGridKey(key, player)`, `ZeD.GridLayout.unregister` / `active` /
`dirty` / `colsAt`, `ZeD.ItemRules.unregister` / `check` and `ZeD_WorldWindow.openTab(playerNum, tabId, toggle)`.

## Supporting another mod

ZeD-GUI leaves support for other mods to the community, through add-ons (Hermit, Dec 8 2026). If a mod you play
doesn't work well with ZeD, an add-on can fix that without waiting for ZeD. ZeD's own support files in
`42/media/lua/client/ZeD/ModSupport/` are worked examples, one file per mod:

| To do this | Look at | The hooks it uses |
|---|---|---|
| Hold a container shut until the mod says so, with a "?" on its strip button | `AtmosphericLooting.lua`, `ImmersiveSearching.lua` | `ZeD.ContainerGates.add(id, fn)` (and `.addChosen`), `ZeD.StripDecorators.questionChip(panel, x, y, w)` |
| Put your own button in the container band in place of the mod's | `AtmosphericLooting.lua` | `ZeD.ContainerControls.leaveOut(handlerType)` (the mod's button handler's Type) |
| Redraw a mod's own windows in ZeD's look while the mod still does the work | `TheCoroner.lua` (the DJ booth's way, `LifestyleHobbies_DJ.lua`) | wraps the mod's window class (`initialise`, `createChildren`, `prerender` / `render`, the mouse) and draws with ZeD's atoms; `ZeD.Safe.on("windows")` gives the mod's window back |
| Let a window of yours catch Escape before the game's pause menu | `LifestyleHobbies_Playlist.lua`, `TIYL_JournalBook.lua` | `ZeD.EscapeTakers.<your id> = function() ... end`: return true when you closed something, else false. It has no pcall around it, so guard your own code: an error there keeps the pause menu from opening |
| Draw on the Maps tab or add to its side list | `YouAreHere.lua` (also `BB_WhereAmI.lua`, `DRAW_ON_MAP.lua`) | `ZeD.MapsTab.addExtension(id, ext)` (`MapsTabExt.lua`) |
| Keep ZeD's screen when the mod you support has taken the game's | `ResponsiveUI.lua`, `ArmorMakesSense_Burden.lua` | `ZeD.StepAside.support("<the mod's id>")`, as your file loads |

`docs/reference/HOOK_MAP.md` lists the mods ZeD supports and the hooks each uses. For the look, take the sizes and colors from
`42/media/lua/shared/ZeD/Tokens.lua` (`ZeD.T`) and draw with ZeD's atoms, as the support files do; the
[ZeD-UI design system](https://claude.ai/artifact/CYvs9hqtbx1153ZooxhHkz) shows the parts and the rules. When the
hook you need isn't there, ask for one: new hooks come as small updates on request.

## The worked example: ZeD-GUI: Loadouts

A separate mod since 1.0 (folder `ZeD-Loadouts`, `id=ZeDLoadouts`, `require=\ZeD_UI`). Its Lua lives in
`42/media/lua/client/ZeDLoadouts/` (not `client/ZeD/`: a file at the same path as one of ZeD's would shadow it or
be shadowed), and every file starts with the version check, so with ZeD missing or older than 1.0 it does nothing and
says so once in the console:

```lua
require "ZeDLoadouts/Options"
if not ZeDLoadouts.ready() then return end   -- ZeD.API.VERSION 1 or later
```

| File | What it is | The points it uses |
|---|---|---|
| `Options.lua` | the check, the two options (`loadouts`, `restock`), the carry from ZeD's owner | `ZeD.Options.addRows`, `joinPreset`, `ZeD.Settings.savedValue` |
| `ZeD_Lists.lua` | the lists' data and rules, kept in the character's mod data (`ZeD_Lists`) | none (data only) |
| `ZeD_ListsMenu.lua` | right-click Save to loadout / outfit, the item card's Lists mark and "In lists" section | the right-click rows' `zedPx` / `zedCategory` / `zedCheck`, `ZeD_ContextList`, `ZeD.ItemCard.addMark` / `addSection` / `addGen`, `ZeD.PxIcon.addWarm` / `addMark` |
| `ZeD_EquipLoadout.lua` | the Equip tab's Loadouts fold, the to-do, the doll's missing pieces, the Loadouts ring | `ZeD.EquipmentTab.addSection` (with a takeover), `ZeD.EquipDoll.addOverlay`, `ZeD.DpadWheels.addSlice` / `openCharTab` |
| `ZeD_JournalLists.lua` | the Journal's Loadouts page | `ZeD.JournalTab.addPage` / `openPage`, `ZeD.Popups` |
| `ZeD_Restock.lua` | Restock and Unpack: the plan and the game's own timed actions | `ZeD.PutBack.queuing` |
| `ZeD_RestockLine.lua` | the restock's step in the thought bubble over the head, and the green check at its end | `ZeD.ActionBar.addLine` / `clearEnd`, `ZeD.Bubbles.noteIcon` |

Its words are in its own `42/media/lua/shared/Translate/<LANG>/UI.json` (the game merges every mod's), its six pixel
icons in its own `42/media/textures/ZeD/wheel/<size>/zw_<id>.png` (ZeD.PxIcon finds them through the game's merged
files), and its tests in `tests/` (run against ZeD with `ZED_ROOT` set).
