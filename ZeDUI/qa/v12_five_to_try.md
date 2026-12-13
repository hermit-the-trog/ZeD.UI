# Five 1.2 mod supports to try in the game (Dec 13 2026, from Build)

Branch bridges-12, commit 859dbc1e9, worktree `~/Zomboid/wt/v12` (local only). Sims and guards pass; the three
old exceptions are unchanged (step_aside, summercar_contract, woundsov). None of this has been in the game. The rows are in
`ZeDUI/tools/qa/FEATURE_MAP.md`, right under "Loot Is First". The mods are in `C:\steamcmd\steamapps\workshop\content\108600`.

1. **Menu icon packs**: ContextMenuIconsCore (3634921455), then on its own SuperOl3gContextMenuIcons (3830018449).
   Right-click an item, the world and a car: the pack's pictures come first, ZeD's where it has none. Light and Dark: plain
   white ones take the menu's ink.
2. **Crafting**
   - CraftOutputDestination (3776741805): the Output list under Outputs on the recipe. Craft once each to a bag, the ground
     and furniture in reach: the thing lands there. Pick a bag, put it down, walk off, craft: it goes to the character.
   - home_inventory_zone_crafting (3786669030, needs home_inventory 3496924086): its section with four settings. In a home
     zone with ingredients in two separate crates: both are fetched, then the craft runs once. The riskiest of the five.
   - Controller: Down through the recipe card to the new rows, the card scrolling along; open and close the list.
   - Crafting with no mods on too: the start of a craft and the card's scrolling changed.
3. **LocationHeader** (3788782975): the place name at the right of the Maps heading; a press centers the map; across the top
   of the unfolded map.
4. **GeneralMod** (3702832442), a server and two players. The owner opens a member's row: Make VIP, then Remove VIP; the mark
   and the count follow within a second or so. The member sees both, no buttons; a VIP never gets invite or remove buttons.
   Highlight, right of Add player, draws the border and turns off again. The count stops at 3 unless the server sets
   MaxSafehouseVips: the mod's server does that.
5. **L4D2 Zombie Siege background** (3388808256), [16:9] then [21:9], with the Painting desktop: the mod's picture centered,
   not stretched, no seam between its tiles, its own lightning. Settings, Desktop: the swatch reads "Menu mod". Turn the mod
   on and off from ZeD's Mods screen without restarting: does the picture change after the reload? (Not known from the code.)
   The mod turns the game's video effects off and saves that: put the option back afterward.

Screenshots of each for Hermit, with the FPS readout on. Anything that fails: to Build, with the console text.
