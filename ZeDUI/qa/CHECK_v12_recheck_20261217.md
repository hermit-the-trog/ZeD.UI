# 1.2 recheck, Dec 17 2026 (QA)

Game 42.23.0 (bda9fe80f6), 4K, ZeD scale 1.75x, -nosteam, throwaway saves, sound off, FPS readout on.
ZeD from bridges-12 at 723e42f26 (1.2 as sent to Unstable). Follows CHECK_v12_five_20261214.md.

**For Build, from Hermit (Dec 17): please fix the Enable skip** (fix 2 below: Down from Zone Crafting's
Enable goes to Craft and never reaches Output location or the two boxes under it). The two notes after it are
yours to weigh.

## Build's three fixes (fcf3a9cae)

### 1. Zone Crafting from crates: PASS
- Set: home_inventory, home_inventory_zone_crafting, CraftOutputDestination. Bat in one crate, 30 nails in
  another, a Zone 1 round the character, a table beside him, nothing on him.
- Make Nail-Spiked Weapon read Required 3/3 from the crates. Craft by mouse.
- Queue: walk, take the bat, walk, take nails (five trips), ZoneCraftPreparation, ISHandcraftAction.
- After: Baseball Bat with Nails on the character (Output: Character), crates 0 and 25. No errors.
- Dec 14 it fetched the parts and made nothing; now it makes the bat.

### 2. The recipe card's Output list by controller: PASS for the reported case, one case left
- Down from Outputs now lands on the Output list (craft:opt:CraftOutputDestination:output), then
  Zone Crafting's Enable. The Dec 14 fault (Down from Outputs went to Craft) is fixed.
- **Still skipped:** Down from Enable goes to Craft. Output location, "Drop output if inventory is full"
  and "Show status messages" are never reached going down.
  - Walk (focus set on craft:card:out, one Down per call, a frame apart):
    card:out > opt:CraftOutputDestination:output > opt:home_inventory_zone_crafting:enable > actBuild >
    row:FixWithZipties ...
  - Same in three walks at different speeds.
  - Cause (read, not traced): Enable lands on the card's bottom edge, so the rows under it are still out of
    view. cardStopsInView (CraftingCore.lua:5647) puts every out-of-view stop on the same line,
    y = bottom - 1, h = 1. Enable is itself at that edge, so none of them lies below it and the move goes to
    Craft. Only the first stop past the edge is reachable; with two or more out of view the rest are lost.
  - Pictures: fix_pad_steps.jpg (Outputs, Output list, Enable, Craft, then recipe rows).
  - Also seen: Down from Craft goes into the recipe list's rows (Fix With Zipties and on), not a stop
    near Craft. May be by design.

### 3. A menu background mod asks for a restart: PASS, one wording nit
- L4D2 Zombie Siege background [16:9] installed and off; ZeD on. Mods screen, Turn on.
- The foot reads "1 mod turned on. The menu's picture changes after a restart." with Quit to restart.
- Turning it off again put the foot back to Accept (no change pending). Off from on uses the same check
  (isActive differs from the saved list), read in the code, not run.
- **Nit:** at the default Mods window width at 4K the line cuts at "after a r...", so the key word
  "restart" is lost. The button beside it says Quit to restart, so the meaning still comes through.

## Safehouse & Faction Manager (GeneralMod), two players: PASS
- **The Workshop copy does not load on 42.23.** Its mod.info says versionMin=42.16.+ and the game logs
  `ChooseGameInfo.readModInfoAux > invalid versionMin: invalid game version "42.16.+"` and skips it
  (Workshop 3702832442, re-downloaded today, still the same). Tested on a copy with versionMin=42.16.
  Players on 42.23 will not have this mod running until its author changes that line.
- Dedicated server (1.2 export) plus the admin "zedqa" (4K) and a second player "bob" (windowed).
- Admin claimed a safehouse and invited bob; bob accepted.
- Admin, Character window, Server tab, the safehouse card: "VIP 0/3", Add player (1 / 5), Highlight.
- Bob's opened row: Make VIP, Change owner, Remove.
  - Make VIP: row "online VIP", heading "VIP 1/3", button Remove VIP, help "bob is a VIP.".
    Server log: `[Vips] ... Owner: zedqa dio VIP a bob`.
  - Remove VIP: heading "VIP 0/3", button back to Make VIP, help "bob is no longer a VIP.".
    Server log: `quito VIP a bob`.
- Bob's own card: "bob (you) online VIP", "VIP 1/3", no VIP buttons, Highlight, Quit safehouse, help
  "Only the owner can rename it or change who's in it."
- Highlight: on and off by mouse. On, the border band on the ground turns green-tinted (the mod's
  setHighlightColor 0,1,0); help "The safehouse's border shows on the ground. Pick to hide it."
  `GeneralMod.Highlight.isEnabled()` true. The red area under it is the game's own safehouse claim view.
- Not ZeD: the mod puts its own Spanish line over bob's head ("Es VIP del refugio").
- Not checked: the VIP limit when full (3), MaxSafehouseVips set on the server.

## Errors
None from ZeD in any run. Three on the admin client came from my own bridge calls.
