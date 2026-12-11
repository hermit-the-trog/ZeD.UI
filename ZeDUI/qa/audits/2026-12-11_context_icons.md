# Right-click icons: what each row of the game shows in ZeD (Dec 11 2026, punch 313)

Hermit, Dec 11 2026: "I feel like I saw some multiplayer icons that are not ours that looked odd. And we may be
missing some context menu icons outside of the multiplayer context menu as well." With suggestion #1 of
2026-12-11_extras_suggestions.md (the jobs of Context Menu Icons, Simple Context Menu Icons, Better Context Menu Icons,
Mutie's Context Menu Icons and More Simple Context Menu Icons).

Pictures: ZeDUI/mockups/v12_context_icons.png (today and new, at 1x and 1.75x). Check: ZeDUI/tools/qa/ctx_icons_313_sim.lua.

## How a row gets its picture in ZeD (ContextMenuRegistry.makeActionDef, both looks: the strip and the list)

1. ZeD's map (ContextIcons.lua): the row's words, through the game's translation keys, so every language finds it;
   then a pattern for words with a name in them ("Trade with %1"); then the first word alone ("Read <book>").
2. Else the game's own picture on the option (iconTexture, untinted), else the item's picture (itemForTexture).
3. Else a bag's row gets the backpack; a row named for a container gets that container's picture.
4. Else the picture of the object the row acts on (its tooltip's picture or its sprite, punch 200).
5. Else two letters of its words ("Tr").

So "not ours" is step 2 or 4, a borrowed odd one is step 1's first-word guess, and "none" is step 5.

## How this was read

Every addOption the game makes (its Lua under media/lua, read with comments stripped, and its Java menu builder
zombie.iso.ISWorldObjectContextMenuLogic, read with javap), each row's English words run through ZeD's own matching
rules in Python (the same order as above), and the game's own pictures noted where its code sets them. Combo boxes and
tick boxes that share the name addOption are left out. Debug-mode menus are counted, not listed. Rows named for a thing
(an item, a tile, an animal) can't be read without the game; they show the thing's picture by design.

Totals (row sites with fixed words, player and admin menus): 655. A ZeD icon before: 458 (some only a first-word
guess). After: 533. The 122 left: windows ZeD replaces with its own (chat, the user list, the scoreboard, the
inventory's sort), cheats, the game's debug rows, words with a number in them, and two notes that are not actions.

## Multiplayer first

### Another player (ISWorldObjectContextMenuLogic.doPlayerMenu; your own figure is skipped)

| Row | Shows when | Today | Now |
|---|---|---|---|
| Medical Check | always (greyed when too far, with "needs to be closer") | ZeD's stethoscope | the same |
| Trade with <name> | on a server, no trade open (greyed when too far) | two letters "Tr" (not established: the object fallback may find the other player and draw his sprite) | ZeD's swap, as ZeD's trade card |
| Check Stats | an admin or moderator who can see stats | two letters | ZeD's skills bars |
| Wake up <name> | debug only, the other player asleep | two letters | ZeD's alarm bell |

### Yourself on a server

The game adds nothing for your own figure (doPlayerMenu skips it): the square's rows (Walk to, Sit on ground, and so
on), all with ZeD's icons. For an admin or moderator, every right-click on a server also adds Tools (below).

### An admin's Tools (DebugUIs/AdminContextMenu.lua; admins and moderators on a server, on every right-click)

This is the one that looked odd: the game adds Tools with addDebugOption, which puts its Plumpabug beetle item
picture on the row (ISContextMenu.lua:906), and ZeD drew that colored picture as it came. Its submenu words are
English only in the game.

| Row | Today | Now |
|---|---|---|
| Tools | the game's beetle picture | ZeD's bug (any row with the game's debug beetle or bug icon) |
| Teleport | two letters | pin |
| Remove item tool | minus (first word "Remove") | trash |
| Spawn Vehicle | two letters | car |
| Horde Manager | two letters | group |
| Trigger Thunder | the trap (first word "Trigger") | lightning (new drawing) |
| Make noise, Radius: 10 to 500 | two letters | bullhorn |
| Remove All Zombies | minus | skull |
| Vehicle:, HSV & Skin UI, Blood UI, Remove | two letters, two letters, blood, minus | car, paint, blood, minus |
| Door, Get Door Key, Door Lock / Unlock | two letters, two letters, padlocks | door, key, padlocks |
| Set Door Building Key ID, Set Door Random Key ID | gears (first word "Set") | key |
| Set Door Key ID (n), Set force lock (yes / no) | gears | gears (a number in the words; left) |

### The safehouse (ISWorldObjectContextMenuLogic.createMenuEntries)

View Safehouse, Claim Safehouse, Claim war and the "no permission" note already had ZeD's house, house with a plus,
flag and warning. Unchanged. Respawn in Safehouse and the faction switches are tick boxes in windows, not rows.

### A vehicle (Vehicles/ISUI/ISVehicleMenu.lua FillMenuOutsideVehicle, ISVehiclePartMenu.lua)

Wash, smash a window, take away a burnt car, the trailer's animal rows (check, add, remove) and Refuel from pump had
ZeD's icons. The trailer's animal names show the animal. The vehicle's tow, refuel and siphon choices are slices of
the game's radial (ZeD_Wheel), not rows. Debug only: the Vehicle submenu with the game's bug icon (now ZeD's bug).

### A bed (ISWorldObjectContextMenuLogic.doBedMenu, doSleepOption), on a server or not

| Row | Today | Now |
|---|---|---|
| the bed's own name (Bed, Double Bed ...) | a cut piece of the bed's own sprite (the game's iconTexture) | ZeD's bed, when the submenu acts on something with a bed type; a chair's or a sofa without one keeps its picture |
| Rest | ZeD's chair | the same |
| Sleep (where the server allows it), Sleeping, the "can't sleep" notes | ZeD's bed, warning | the same; "smells too bad" and "can't get back to sleep" stay letters (notes) |

### Windows ZeD replaces on a server

The chat's menu (font size, opacity, fade), the user list's (kick, ban, teleport ...) and the scoreboard's rows are
the game's; ZeD draws its own chat (ZeD_Chat) and users (ZeD_AdminUsers), so these never show. Left as they are.

## Outside multiplayer: what changed

| Row | Today | Now |
|---|---|---|
| Door (B42's door submenu), Window, Curtain | two letters | door, window, curtains |
| Force, Cannot be Forced, Is Barricaded | the game's crowbar picture | crowbar (new drawing) |
| Climb Ladder, Climb Down Ladder | the game's ladder picture | ladder |
| Plumb <thing> | the game's pipe wrench picture | pipe |
| Disarm and take, Arm and set (traps) | two letters | trap |
| Link to <controller> | two letters | link |
| Write Note on <thing> | the item's picture | pencil |
| Device Options (radio, TV) | the item's picture | gears |
| Unjam <gun> | two letters | unjam |
| Create <dish> | two letters | craft |
| Check Back Cover | two letters | magnifier |
| Refill container | two letters | fill |
| <compost> (take n%), (add n%) | two letters | compost |
| Full (<can>) (watering) | two letters | watering can |
| Mildew, Pest Flies, Slugs and Snails, Aphids (Cure) | two letters | spray |
| Get Bones from <animal>'s skeleton | two letters | skull |
| Check Zone <animal> | the game's picture | magnifier |
| Feed, Kill (animals) | two letters | pet bowl, knife |
| Hair, Beard, Tie Hair into, Trim Beard into | two letters | comb, razor |
| Inflate Tire, Focusing up / down | two letters | tire, headlight |
| ZeD's own: Change color (a map mark) | rotate (first word) | paint |
| ZeD's own: Sharing, Show cell grid, Show tile grid, Show the whole map, Make espresso | two letters | group, grid, grid, map, coffee pot |

Side effect worth knowing: the new single words (Force, Window, Door, Feed, Kill, Teleport, Hair, Beard) also answer
for rows that start with them. In the player's menus that only adds the right icon (Kill Animal, Teleport Here); in
debug-only menus a few "Force ..." rows (Force sit, Force animals to rest) now show the crowbar.

## Left as they are

- Rows named for a thing (an item, a tile, an animal, a container, a recipe): the thing's own picture, by design.
  The Grab submenu's Corpse row keeps the game's corpse picture (mapping the word "Corpse" would take it from Move to's
  container rows too).
- Notes that are not actions (Tile Report and Room Report, debug; the trading note "Can't use inventory context menu
  while trading"; "No animal corpse found.").
- Words with a number or a state in them that the game builds in English (Set Door Key ID (n), Set force lock (...)).
- Cheats, debug and the windows ZeD replaces (above).
- Mods' own rows: unchanged; they keep their own picture or ZeD's map when their words match.

## Not established

- Whether "Trade with" drew the other player's sprite (step 4 reads an IsoPlayer as an object) or letters: the menus
  were not opened in the game for this audit. Either way it is ZeD's swap now.
- The game's own pictures (beetle, crowbar, ladder) are drawn here as a hatched cell in the sheet: they sit in the
  game's texture packs.

## Every row, by where the game makes it

"Today" is before this change, "Now" after; "-" is still none. Rows with ZeD's icon are listed in one line.

### Java ISWorldObjectContextMenuLogic.addFluidFromItem
ZeD icon: Add Liquid from Item (plus).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.addGrabCorpseSubmenuOption
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.addTileDebugInfo

| Row | Today | Now |
|---|---|---|
| Tile Report | two letters | - |

### Java ISWorldObjectContextMenuLogic.createMenuEntries
ZeD icon: Durability (pulse), Drop <name> (r_drop), Pick up Broken Glass (box_up), Fuel Pump Amount Remaining (gas_pump), Butcher Hook (knife), Clear Ashes (broom), Remove Mineral Deposit (minus), Climb Sheet Rope (rope_climb), View Safehouse (safehouse), You do not have permission to interact with objects in this safehouse. (warning), Claim Safehouse (safehouse_claim), Claim war (flag), Rake (shovel), Pick Up Dung (box_up), Sit on ground (sit_ground), Walk to (walk).
3 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Room Report | two letters | - |
| Climb Down Ladder | the game's picture | ladder |
| Climb Ladder | the game's picture | ladder |

### Java ISWorldObjectContextMenuLogic.doBarricadeOption
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doBedMenu
ZeD icon: Rest (sit_seat).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doBurnBodyMenu
ZeD icon: Burn Corpse (flame).

### Java ISWorldObjectContextMenuLogic.doBuryCorpseMenu
ZeD icon: Bury Corpse (<name>/5) (shovel).

### Java ISWorldObjectContextMenuLogic.doChumOptions
ZeD icon: Add chum (plus).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doCleaningMenu
ZeD icon: Clean Stains (sparkle), Remove Graffiti (minus).

### Java ISWorldObjectContextMenuLogic.doClickedPlayerMenu
ZeD icon: Medical Check (stethoscope).

| Row | Today | Now |
|---|---|---|
| Wake up <name> | two letters | alarm |
| Check Stats | two letters | skills |
| Trade with <name> | two letters | swap |

### Java ISWorldObjectContextMenuLogic.doContextConfigOptions
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doCreateChumOptions
ZeD icon: Make chum (fish).

### Java ISWorldObjectContextMenuLogic.doDestroyMenu
ZeD icon: Destroy (r_destroy).

### Java ISWorldObjectContextMenuLogic.doDoorMenu
ZeD icon: Open Curtains (curtains), Add Sheet (plus), Close Door (no), Climb over (climb), Lock Door (padlock), Unlock Door (padlock_open), Unbarricade (barricade).

| Row | Today | Now |
|---|---|---|
| Door | two letters | door |
| Force | the game's picture | crowbar |

### Java ISWorldObjectContextMenuLogic.doDrinkWaterMenu
ZeD icon: Drink (glass).

### Java ISWorldObjectContextMenuLogic.doExtinguishFireMenu
ZeD icon: Extinguish Fire (extinguisher).

### Java ISWorldObjectContextMenuLogic.doFillFluidMenu
ZeD icon: Fill (fill), Fill All (fill), Fill One (fill).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doFishNetOptions
ZeD icon: Place Fishing Net (r_place).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doFishingMenu
ZeD icon: Fishing (rod).

### Java ISWorldObjectContextMenuLogic.doFluidContainerMenu
ZeD icon: Add Fluid (plus).
5 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doFuelMenu
ZeD icon: Fuel Pump has No Power (warning), Fuel Pump is Empty (warning), No Container for Fuel (warning).

### Java ISWorldObjectContextMenuLogic.doGardeningSubmenu
ZeD icon: Gardening (plant), Scythe Grass (scythe), Remove Grass (minus), Remove Bush (minus), Remove Wall Vine (minus), Remove Stump (minus).

### Java ISWorldObjectContextMenuLogic.doGeneratorMenu
ZeD icon: Generator (generator), Generator Info (guide), Turn off (bulb_off), Disconnect Generator (unplug), Turn on (bulb_on), Connect Generator (plug), Fix Generator (wrench), Take Generator (tray_in).

### Java ISWorldObjectContextMenuLogic.doHoppableMenu
ZeD icon: Throw Corpse Over Fence (coffin).

### Java ISWorldObjectContextMenuLogic.doPadLockMenu
ZeD icon: Use Padlock (padlock), Use Combination Padlock (padlock), Remove Padlock (minus), Remove Combination Padlock (minus).

### Java ISWorldObjectContextMenuLogic.doPlacedFishNetOptions
ZeD icon: Fishing Net (rod), Check Trap (trap), Remove Trap (minus), Add Bait (plus).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doPlayerMenu
ZeD icon: Medical Check (stethoscope).

| Row | Today | Now |
|---|---|---|
| Wake up <name> | two letters | alarm |
| Check Stats | two letters | skills |
| Trade with <name> | two letters | swap |

### Java ISWorldObjectContextMenuLogic.doPlugOption
ZeD icon: Unplug (unplug).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doShovelAndRackMenu
ZeD icon: Shovel (shovel), Pick Up Dung (box_up), Dig Graves (r_dig), Fill Grave (<name>/5) (fill).

### Java ISWorldObjectContextMenuLogic.doSleepOption
ZeD icon: Sleep on Ground with Pillow (pillow).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doStoveOption
ZeD icon: Turn on (bulb_on), Settings (gears).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.doThumpableMenu
ZeD icon: Unbarricade (barricade).

### Java ISWorldObjectContextMenuLogic.doThumpableWindowFrameMenu
ZeD icon: Add Sheet (plus), Climb through (climb_window), Throw Corpse Through Window (coffin), Unbarricade (barricade).

| Row | Today | Now |
|---|---|---|
| Window | two letters | window |

### Java ISWorldObjectContextMenuLogic.doTrapMenu

| Row | Today | Now |
|---|---|---|
| Disarm and take <name> | two letters | trap |

### Java ISWorldObjectContextMenuLogic.doTreeMenu
ZeD icon: Cut down Tree (knife).

### Java ISWorldObjectContextMenuLogic.doWashClothingMenu
ZeD icon: Wash (tap), Yourself (stand), All Clothing (washer), All Containers (tap), All Weapons (tap), All Bandages (washer).

| Row | Today | Now |
|---|---|---|
| <name> | two letters | - |

### Java ISWorldObjectContextMenuLogic.doWashClothingOrYourselfMenu
ZeD icon: Natural Water Source (rain).

### Java ISWorldObjectContextMenuLogic.doWaterPipeMenu

| Row | Today | Now |
|---|---|---|
| Plumb <name> | the game's picture | pipe |

### Java ISWorldObjectContextMenuLogic.doWindowMenu
ZeD icon: Escape Rope (rope_climb), Remove Broken Glass (minus), Add Sheet (plus), Climb through (climb_window), Throw Corpse Through Window (coffin), Close Window (no), Open Window (box_open), Smash Window (fist), Unbarricade (barricade), Nail Escape Rope (Fabric) (hammer), Add Escape Rope (plus), Remove Escape Rope (minus).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Force | the game's picture | crowbar |

### Java ISWorldObjectContextMenuLogic.handleGrabWorldItem
ZeD icon: Drop Corpse (r_drop), Grab (tray_in), Grab one (tray_in), Grab half (tray_in), Grab all (tray_in), Extended 3D Placement (r_place).
5 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.handleInteraction
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.onWashingDryer
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### Java ISWorldObjectContextMenuLogic.prePickupGroundCoverItem
ZeD icon: Remove <name> (minus).

### Java ISWorldObjectContextMenuLogic.toggleClothingDryer
ZeD icon: Turn off (bulb_off), Turn on (bulb_on).

### Java ISWorldObjectContextMenuLogic.toggleClothingWasher
ZeD icon: Turn off (bulb_off), Turn on (bulb_on).

### Java ISWorldObjectContextMenuLogic.toggleComboWasherDryer
ZeD icon: Turn off (bulb_off), Turn on (bulb_on).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/BuildingObjects/ISUI/ISBuildMenu.lua

| Row | Today | Now |
|---|---|---|
| 20 North | two letters | - |
| 20 South | two letters | - |
| 20 West | two letters | - |
| 20 East | two letters | - |

### client/BuildingObjects/ISUI/ISInventoryBuildMenu.lua
ZeD icon: Take some Sand (tray_in), Take some Gravel (tray_in), Take some Dirt (tray_in), Take some Clay (tray_in), Not enough dirt to take. (warning).

### client/Chat/ISChat.lua (shows only in ZeD_Chat's place: ZeD draws its own)
ZeD icon: Medium (warning).
5 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Font size | two letters | - |
| Small | two letters | - |
| Large | two letters | - |
| Min opaque | two letters | - |
| Max opaque | two letters | - |
| Fade time | two letters | - |
| Disable | two letters | - |
| Opaque on focus | two letters | - |
| Enable | two letters | - |

### client/Context/Inventory/InvContextMedia.lua
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| <NONE> | two letters | - |

### client/Context/World/ISContextEntity.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ContextMenuCode.lua
ZeD icon: Turn off (bulb_off), Turn on (bulb_on), Insert Fuel (push), Remove Battery (minus).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/Entity/ISUI/ISEntityBuildMenu.lua
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/Farming/ISUI/ISFarmingMenu.lua
ZeD icon: Dig Furrow (r_dig), Dig Furrow with Hands (r_dig), Not enough soil to plant here. (warning), Info (info), Add Fertilizer (plus), Add Compost (plus), Harvest (crop), Water (drop), Treat Problem (ointment), Remove (minus), Sow (seed).
8 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Full (<name>) | two letters | watering_can |
| Mildew | two letters | spray |
| Pest Flies | two letters | spray |
| Slugs and Snails | two letters | spray |
| Aphids | two letters | spray |
| Cheat | two letters | - |
| Grow | two letters | - |
| Aphids +5 | the game's picture | spray |
| Aphids -5 | the game's picture | spray |
| Mildew +5 | the game's picture | spray |
| Mildew -5 | the game's picture | spray |
| Pest Flies +5 | the game's picture | - |
| Pest Flies -5 | the game's picture | - |
| Slugs +5 | the game's picture | - |
| Slugs -5 | the game's picture | - |
| Health +10 | two letters | - |
| Health -10 | two letters | - |
| Water +10 | drop (first word) | drop |
| Water -10 | drop (first word) | drop |
| Farming Cheat Enabled | plant (first word) | plant |

### client/FeedingTrough/ISUI/ISFeedingTroughMenu.lua
ZeD icon: Feeding Trough Info (guide), Remove Food (minus), Remove Water (minus).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Add Food | plus (first word) | plus |
| Add Water | plus (first word) | plus |

### client/Fluids/ISFluidContainerPanel.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/Fluids/ISFluidTransferUI.lua
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/Foraging/ISAnimalTracksMenu.lua
ZeD icon: Inspect Track (magnifier), Grab (tray_in).

### client/Foraging/ISBaseIcon.lua
ZeD icon: Grab one (tray_in), Grab half (tray_in), Grab all (tray_in), Put in Container (<name>) (r_put_in).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/Foraging/ISSearchManager.lua
ZeD icon: Add Forage Icon Here (x1) (plus), Add Forage Icon Here (x10) (plus), Add Forage Icon Here (x50) (plus).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Create Bulk Icons On This Square | two letters | craft |
| Every Possible Forage Icon | two letters | - |
| Foraging | two letters | - |
| Clear And Refresh All Icons In This Zone | two letters | - |
| Move All Forage Icons In Zone To This Square | two letters | - |

### client/Hotbar/ISHotbar.lua
ZeD icon: Attach (link), No items available. (warning), Remove <name> from <thing> (minus).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/AdminPanel/ISAddSafeZoneUI.lua

| Row | Today | Now |
|---|---|---|
| Full Highlight | two letters | - |

### client/ISUI/AdminPanel/ISMiniScoreboardUI.lua (shows only in ZeD's Admin tab's place: ZeD draws its own)

| Row | Today | Now |
|---|---|---|
| Teleport | two letters | pin |
| Teleport To You | two letters | pin |
| Invisible | two letters | - |
| God Mode | two letters | - |
| Check Stats | two letters | skills |

### client/ISUI/AdminPanel/ISRolesList.lua (shows only in ZeD's Admin tab's place: ZeD draws its own)
ZeD icon: Edit (dna), Delete (trash).

| Row | Today | Now |
|---|---|---|
| Set default for Banned | gears (first word) | gears |
| Set default for New User | gears (first word) | gears |
| Set default for User | gears (first word) | gears |
| Set default for Priority User | gears (first word) | gears |
| Set default for Priority Observer | gears (first word) | gears |
| Set default for Priority GM | gears (first word) | gears |
| Set default for Overseer | gears (first word) | gears |
| Set default for Moderator | gears (first word) | gears |
| Up | two letters | - |
| Down | two letters | - |

### client/ISUI/AdminPanel/ISServerOptionsChange.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/AdminPanel/ISUsersList.lua (shows only in ZeD_AdminUsers's place: ZeD draws its own)
ZeD icon: Add Warning Points (plus), Delete (trash).

| Row | Today | Now |
|---|---|---|
| Set Role | gears (first word) | gears |
| Set role: <name> | gears (first word) | gears |
| Teleport | two letters | pin |
| Teleport to him | two letters | pin |
| Kick | two letters | - |
| Unban | two letters | - |
| Ban | two letters | - |
| UnBan by Steam ID | two letters | - |
| Ban by Steam ID | two letters | - |
| UnBan by IP | two letters | - |
| Ban by IP | two letters | - |
| See User Log | two letters | - |
| See Suspicion Activity | two letters | - |
| Manage <name>'s Inventory | two letters | - |
| See <name>'s Inventory | two letters | - |
| Reset TOTP Secret | two letters | - |
| Reset Password | two letters | - |
| Set Password | gears (first word) | gears |

### client/ISUI/Animal/ISAnimalContextMenu.lua
ZeD icon: Animal Info (guide), Drop (r_drop), Make Animal Hungry (eat), Kill Animal (knife), Attach Animal to Rope (link), Detach Animal (rope), Milk (milk), All (view_grid), Shear (scissors), Pick up <name> (box_up), Lure (hook), Pet (pet), Debug (bug), Give Water (drop), Butcher (knife).
12 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Feed | two letters | pet_bowl |
| Get Bones from <name>'s skeleton | two letters | skull |
| Butcher Debug UI | knife (first word) | knife |
| Check Zone <name> | the game's picture | magnifier |

### client/ISUI/Animal/ISButcherHookUI.lua
ZeD icon: None (yes).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| No animal corpse found. | two letters | - |

### client/ISUI/Fireplace/ISOvenUI.lua

| Row | Today | Now |
|---|---|---|
| Fahrenheit | two letters | - |
| Celsius | two letters | - |

### client/ISUI/Gamepad/GameOptionControllerTab.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/Hutch/ISHutchMenu.lua
ZeD icon: Hutch (hutch), Hutch Info (guide), Close Door (no), Open Door (box_open), Close Egg hatch Door (no), Open Egg hatch Door (box_open), Put <name> in Hutch (tray_out).

| Row | Today | Now |
|---|---|---|
| Set Hutch Dirt to 100 | gears (first word) | gears |
| Set Hutch Dirt to 0 | gears (first word) | gears |

### client/ISUI/Hutch/ISHutchUI.lua
ZeD icon: Animal Info (guide), Add Animal (plus), Remove Egg (minus), Cancel (no), Grab (tray_in), Remove Animal (minus).

| Row | Today | Now |
|---|---|---|
| Grab Eggs | tray_in (first word) | tray_in |
| Force egg now | two letters | crowbar |
| Kill | two letters | knife |

### client/ISUI/ISAlarmClockDialog.lua

| Row | Today | Now |
|---|---|---|
| Alarm | two letters | - |

### client/ISUI/ISBBQMenu.lua
ZeD icon: Turn off (bulb_off), Turn on (bulb_on), Insert Propane Tank (push), Remove Propane Tank (minus).
3 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISContextMenu.lua
6 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISDebugAvatarUI.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISDisassembleMenu.lua
ZeD icon: Disassemble (r_disassemble).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISFitnessUI.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISFluidContainerMenu.lua
ZeD icon: Fluid (drop), Container Info (info), Transfer Liquid (drop), Empty (empty), Add Fluid (plus), Disable Autodrink (drop), Enable Autodrink (drop).
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISGarmentUI.lua
ZeD icon: Remove Patch (patch), Remove All Patches (minus), Tailoring (needle).
4 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/ISInventoryPage.lua (shows only in ZeD's inventory windows's place: ZeD draws its own)
ZeD icon: Rename (r_rename), Open LootZed (box_open).

| Row | Today | Now |
|---|---|---|
| Refill container | two letters | fill |

### client/ISUI/ISInventoryPane.lua (shows only in ZeD's inventory lists's place: ZeD draws its own)

| Row | Today | Now |
|---|---|---|
| Encumbrance | two letters | - |
| Ascending | two letters | - |
| Descending | two letters | - |

### client/ISUI/ISInventoryPaneContextMenu.lua
ZeD icon: Take Generator (tray_in), Grab Corpse (tray_in), Equip in Both Hands (equip), Pour on ground (drop), All (view_grid), 1/2 (eat), 1/4 (eat), Research Craft (skills), Read <name> (book), Read Map (map), Rename Map (r_rename), Inspect (magnifier), Drop (r_drop), Unequip (unequip), Move to (r_move_to), Inventory (backpack), Floor (floor), Transfer All (tray_out), Unpack (box_open), Inspect Track (magnifier), Upgrade (upgrade), Remove Upgrade (minus), Set Time before Explosion (gears), Set Time before Activation (gears), Reset Remote Frequency (rotate), Trigger (trap), Place Trap (r_place), Wring Out Wet Clothes (towel), Dry Self (towel), Dye Hair (paint), Dye Beard (paint), Repair (wrench), Stop Alarm (alarm_off), Set Alarm (alarm), Settings (gears), Read (book), Look at Pictures (magnifier), Re-look at Pictures (magnifier), Re-look at Picture (magnifier), Look at Picture (magnifier), Reread (book), Apply Bandage (bandage), Remove Bait (minus), Add Bait (plus), Change hook (rotate), Change line (rotate), Tailoring (needle), Patch Hole (patch), Add Padding (plus), Remove Patch (patch), Wear (shirt), Change Fire Mode (rotate), Insert <name> Rounds in Magazine (push), Insert Magazine (push), Insert <name> <item> in Crate (push), Unload <name> (rounds_out), Eject Magazine (mag_out), Chamber <name> (mag_in), No Rounds Found (ammo_off), Unload Magazine (rounds_out), Consolidate all (combine), Drink (glass), One (one), Equip Primary (hand_main), Equip Secondary (hand_off), Grab one (tray_in), Grab half (tray_in), Grab all (tray_in), Grab (tray_in), Make Up (lipstick), Place Item (r_place), Place One (r_place), Place Half (r_place), Place All (r_place), Unfavorite (star_off), Favorite (r_favorite), Unset Unwanted (r_wanted), Set Unwanted (r_unwanted), Set to be Usable in Recipes (r_recipes_ok), Set to be Unusable in Recipes (r_no_recipes), Rename (r_rename), More (more), Debug (bug).
57 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Check Back Cover | two letters | magnifier |
| Write Note on <name> | the item's picture | pencil |
| Take All | r_take (first word) | r_take |
| Arm and set <name> | two letters | trap |
| Link to <name> | two letters | link |
| Device Options | the item's picture | gears |
| Unjam <name> | two letters | unjam |
| All (<name>) | view_grid (first word) | view_grid |
| Create <name> | two letters | craft |

### client/ISUI/ISMPEditAccount.lua

| Row | Today | Now |
|---|---|---|
| Password | two letters | - |

### client/ISUI/ISMoveableContextMenu.lua
ZeD icon: Install furniture (box_down).

### client/ISUI/ISRadioAndTvMenu.lua

| Row | Today | Now |
|---|---|---|
| Device Options | the game's picture | gears |

### client/ISUI/ISTradingUI.lua
ZeD icon: Seal offer (group).

### client/ISUI/ISUIEmoteConfig.lua

| Row | Today | Now |
|---|---|---|
| Instant Access | two letters | - |

### client/ISUI/ISVehicleAnimalUI.lua
ZeD icon: Animal Info (guide), Grab (tray_in), Remove Animal from Trailer (minus).

| Row | Today | Now |
|---|---|---|
| Kill | two letters | knife |

### client/ISUI/ISWorldObjectContextMenu.lua
ZeD icon: Get Compost (compost), Add Compost (plus), Car Battery Charger (car_battery), Turn off (bulb_off), Turn on (bulb_on), Connect Car Battery (plug), Take Car Battery Charger (tray_in), Add Fuel (grill), Add All (plus), Add One (plus), Craft Battery Connector (craft), Remove Battery (minus), Add Battery (plus), Remove Light Bulb (minus), Add Light Bulb (plus), Take Fuel (tray_in), Fill All (fill), Fill One (fill), Remove Curtains (curtains), Tie Escape Rope (Fabric) (rope_climb), Nail Escape Rope (Fabric) (hammer), Tie Escape Rope (rope_climb), Nail Escape Rope (hammer), Remove Escape Rope (minus).
16 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Can't use inventory context menu while trading. | two letters | - |
| Corpse | the game's picture | - |
| <name> (take <n>%) | two letters | compost |
| <name> (add <n>%) | two letters | compost |
| Brush Tool Manager | two letters | - |
| Copy tile | two letters | - |
| Destroy tile | r_destroy (first word) | r_destroy |
| Get On Bed | two letters | - |
| Bed: Awake To Asleep | two letters | - |
| Bed: Asleep To Awake | two letters | - |

### client/ISUI/InventoryWindow/ISInventoryWindowControlHandler.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/LootWindow/ISLootWindowFloorControlHandler.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/LootWindow/ISLootWindowObjectControlHandler.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/ISUI/Maps/ISMiniMap.lua

| Row | Today | Now |
|---|---|---|
| Teleport Here | two letters | pin |

### client/ISUI/Maps/ISWorldMap.lua
ZeD icon: Remove tracks (minus).

| Row | Today | Now |
|---|---|---|
| Show Cell Grid | two letters | - |
| Show Tile Grid | two letters | - |
| Hide Unvisited Areas | two letters | - |
| Isometric | two letters | - |
| Reapply Style | two letters | - |
| Teleport Here | two letters | pin |
| Virtual Animals | two letters | - |
| Force animals to rest | two letters | crowbar |
| Force animals to eat | two letters | crowbar |
| Add Tracks | plus (first word) | plus |
| Footsteps | two letters | - |
| Poop | two letters | - |
| Broken Twigs | two letters | - |
| Fur | two letters | - |
| Grazing Area | two letters | - |
| Force animals to stop eating | two letters | crowbar |
| Force animals to wake up | two letters | crowbar |

### client/ISUI/PlayerStats/ISPlayerStatsAddXPUI.lua

| Row | Today | Now |
|---|---|---|
| Use XP multipliers | two letters | - |

### client/ISUI/PlayerStats/ISPlayerStatsChooseTraitUI.lua

| Row | Today | Now |
|---|---|---|
| Good Trait | two letters | - |

### client/ISUI/UserPanel/ISFactionUI.lua

| Row | Today | Now |
|---|---|---|
| Show Faction Tag (always shown to Faction members) | two letters | - |
| Enable melee PVP in Factions | two letters | - |

### client/ISUI/UserPanel/ISSafehouseUI.lua

| Row | Today | Now |
|---|---|---|
| Respawn in Safehouse | two letters | - |

### client/ISUI/UserPanel/ISUserPanelUI.lua

| Row | Today | Now |
|---|---|---|
| Show connection info | two letters | - |
| Show server info | two letters | - |

### client/RadioCom/RadioWindowModules/RWMMedia.lua
1 row named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/Vehicles/ISUI/ISVehicleMechanics.lua
ZeD icon: Repair (wrench), Uninstall (r_uninstall), Install (r_install), Close Window (no), Open Window (box_open), Smash Window (fist), Deflate Tire (tire), Part Info (guide), Take Engine Parts (engine), Repair Engine (engine).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Inflate Tire | two letters | tire |
| CHEAT: Get Key | two letters | - |
| CHEAT: Remove Hotwire | two letters | - |
| CHEAT: Hotwire | two letters | - |
| CHEAT: Repair Part | two letters | - |
| CHEAT: Repair Vehicle | two letters | - |
| CHEAT: Set Rust | two letters | - |
| CHEAT: Set Part Condition | two letters | - |
| CHEAT: Set Content Amount | two letters | - |
| CHEAT: Remove Vehicle | two letters | - |
| DBG: ISVehicleMechanics.cheat=false | two letters | - |
| DBG: ISVehicleMechanics.cheat=true | two letters | - |

### client/Vehicles/ISUI/ISVehicleMenu.lua
ZeD icon: Dismantle Car Wreck (car_x), Wash Vehicle (tap), Check Animal(s) in Trailer (cow), Remove Animal from Trailer (minus), Put Animal in Trailer (tray_out), Remove vehicle (minus), Refuel from Gas Pump (gas_can).
16 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Vehicle | the game's picture | - |
| Reload Vehicle Textures | mag_in (first word) | mag_in |
| ISVehicleMechanics.cheat=false | two letters | - |
| ISVehicleMechanics.cheat=true | two letters | - |
| Roadtrip UI | two letters | - |
| Vehicle Angles UI | two letters | - |
| Vehicle HSV & Skin UI | two letters | - |
| Vehicle Blood UI | two letters | - |
| Vehicle Editor | two letters | - |
| Disable Alarm | two letters | - |
| Enable Alarm | two letters | - |
| Dead <name> | two letters | - |
| Set Script | gears (first word) | gears |
| Set Script (Burnt) | gears (first word) | gears |
| Set Script (Smashed) | gears (first word) | gears |

### client/Vehicles/ISUI/ISVehiclePartMenu.lua
ZeD icon: Siphon Gasoline (gas_siphon), Fill All (fill), Fill One (fill), Add Gasoline (plus), Add All (plus), Add One (plus).
4 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/XpSystem/ISUI/ISCharacterScreen.lua
ZeD icon: Untie Hair (comb), Cut Hair into <name> (knife), Shave Beard (razor).

| Row | Today | Now |
|---|---|---|
| [DEBUG] Grow Long2 | two letters | - |
| [DEBUG] Grow Fabian | two letters | - |
| Tie Hair into <name> | two letters | comb |
| [DEBUG] Grow Long | two letters | - |
| Trim Beard into <name> | two letters | razor |

### client/XpSystem/ISUI/ISHealthPanel.lua
ZeD icon: Bandage (bandage), Remove Bandage (bandage_off), Disinfect (spray), Stitch (needle), Remove Stitch (minus), Remove Glass (minus), Hand (hand), Splint (splint), Remove Splint (minus), Remove Bullet (minus), Clean Burn (sparkle).
11 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Cheat | two letters | - |

### server/Traps/ISUI/ISTrapMenu.lua
ZeD icon: Add Bait (plus), Discard Bait (hook), Check Trap (trap), Remove Trap (minus), Add Animal (plus).
3 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### shared/BodyDragging/corpseStorageCheck.lua
ZeD icon: Drop Corpse Into  (r_drop), Drop Corpse Into (r_drop).
2 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Grab Corpse From  | tray_in (first word) | tray_in |
| Grab Corpse From | tray_in (first word) | tray_in |

### shared/Camping/ISCampingMenu.lua
ZeD icon: No Lighting Method Available (warning), Place corpse on campfire (r_place).
8 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

### client/DebugUIs/AdminContextMenu.lua
ZeD icon: Remove (minus).
3 rows named for a thing (an item, a tile, an animal, a container): the thing's own picture, by design (punch 200).

| Row | Today | Now |
|---|---|---|
| Tools | two letters | - |
| Teleport | two letters | pin |
| Remove item tool | minus | trash |
| Spawn Vehicle | two letters | car |
| Horde Manager | two letters | group |
| Trigger Thunder | trap (first word) | lightning |
| Make noise | two letters | bullhorn |
| Radius: 10 | two letters | bullhorn |
| Radius: 20 | two letters | bullhorn |
| Radius: 50 | two letters | bullhorn |
| Radius: 100 | two letters | bullhorn |
| Radius: 200 | two letters | bullhorn |
| Radius: 500 | two letters | bullhorn |
| Remove All Zombies | minus | skull |
| Vehicle: | two letters | car |
| HSV & Skin UI | two letters | paint |
| Blood UI | blood (first word) | blood |
| Door | two letters | door |
| Get Door Key | two letters | key |
| Set Door Building Key ID | gears (first word) | key |
| Set Door Random Key ID | gears (first word) | key |

### Debug mode only (DebugUIs, the debug and cheat submenus)
118 rows with a ZeD icon after this change, 213 without (letters; the beetle on addDebugOption rows becomes ZeD's bug). Left as they are: no player sees them.