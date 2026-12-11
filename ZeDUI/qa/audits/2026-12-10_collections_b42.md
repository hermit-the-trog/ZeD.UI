# The biggest Build 42 collections against ZeD-GUI (2026-12-10)

Which mods the 25 biggest Build 42 Workshop collections carry, and which of them lose part of their interface under ZeD. A static read of each mod's Lua, not a game run: the Nov 28 sweep (2026-11-28_top1000_b42) checked that the game loads with no errors, this one checks what shows.

Files: `2026-12-10_collections_b42.csv` (one row per mod), tools in `ZeDUI/tools/qa/collections/` (collect.py, download.py, scan.py, classify.py).

## The 25 collections

Steam keeps no subscriber count for a collection (its API answers 0 and the browse page's Most Subscribed sort lists none), so they are ranked by favorites, the nearest public measure. Taken from the 160 most popular Build 42 collections of all time (Workshop browse, Dec 10), leaving out lists under 20 items, single-author catalogs (KI5's vehicles, translation packs) and entries that are mods rather than lists. Java lists (with ZombieBuddy) are kept and marked.

| # | Collection | Favorites | Visitors | Mods | Java |
|---|---|---|---|---|---|
| 1 | [[B42.22MP] 无聊的栀子·稳定版高配通用模组合集 V1.1](https://steamcommunity.com/sharedfiles/filedetails/?id=3623026433) | 13,995 | 187,366 | 265 |  |
| 2 | [【猫鲨】僵毁B42.20正式版模组整合打底包](https://steamcommunity.com/sharedfiles/filedetails/?id=3778138619) | 8,212 | 103,161 | 84 |  |
| 3 | [[B42.22] 无聊的栀子·稳定版精简向通用模组合集](https://steamcommunity.com/sharedfiles/filedetails/?id=3489328697) | 8,062 | 118,787 | 180 |  |
| 4 | [[42.21] Vanilla++ 'Sophie' - SP & MP - v2 / 28/09/26](https://steamcommunity.com/sharedfiles/filedetails/?id=3773856464) | 5,292 | 75,471 | 354 |  |
| 5 | [[B42.12] 无聊的栀子 个人自用模组合集](https://steamcommunity.com/sharedfiles/filedetails/?id=3516533503) | 5,165 | 120,840 | 365 |  |
| 6 | [Project Viewpoint Vanilla+ / OwenOasis](https://steamcommunity.com/sharedfiles/filedetails/?id=3812346398) | 4,697 | 105,145 | 131 | yes |
| 7 | [Mods de partida actual (4FUN)](https://steamcommunity.com/sharedfiles/filedetails/?id=2869553644) | 4,107 | 69,049 | 66 |  |
| 8 | [Project Viewpoint - Addons](https://steamcommunity.com/sharedfiles/filedetails/?id=3812839109) | 3,672 | 63,843 | 445 | yes |
| 9 | [Klean's MP Vanilla Plus (B42.20)](https://steamcommunity.com/sharedfiles/filedetails/?id=2432621160) | 3,319 | 114,666 | 103 |  |
| 10 | [IndicaBunny's mega modpack (42.22 STABLE SP/WIP MP)](https://steamcommunity.com/sharedfiles/filedetails/?id=3697443131) | 2,911 | 58,620 | 329 | yes |
| 11 | [[42.22] VIEWPOINT OF THE DEAD 4.0 [NPCs Included]](https://steamcommunity.com/sharedfiles/filedetails/?id=3820817163) | 2,443 | 25,212 | 595 | yes |
| 12 | [僵毁B42萌新合集](https://steamcommunity.com/sharedfiles/filedetails/?id=3399352159) | 2,282 | 54,416 | 137 |  |
| 13 | [[B42 Stable] Essential Mods Collection](https://steamcommunity.com/sharedfiles/filedetails/?id=3417834390) | 2,133 | 48,150 | 303 |  |
| 14 | [(B42) STABLE MP Modlist](https://steamcommunity.com/sharedfiles/filedetails/?id=3636931465) | 2,106 | 49,538 | 192 |  |
| 15 | [Very Far Away [B42.22.2]](https://steamcommunity.com/sharedfiles/filedetails/?id=3387977198) | 1,818 | 35,599 | 925 | yes |
| 16 | [Best Mods for B42 Unstable](https://steamcommunity.com/sharedfiles/filedetails/?id=3525426856) | 1,754 | 61,628 | 106 |  |
| 17 | [Vanilla Perfected Modpack](https://steamcommunity.com/sharedfiles/filedetails/?id=3667153309) | 1,665 | 55,851 | 114 |  |
| 18 | [Single Player (42.13.1)](https://steamcommunity.com/sharedfiles/filedetails/?id=3650660579) | 1,441 | 40,295 | 298 |  |
| 19 | [B42 STABLE - Essential Mods](https://steamcommunity.com/sharedfiles/filedetails/?id=3725160942) | 1,362 | 36,766 | 190 |  |
| 20 | [PZ B42.22 — Viewpoint 0.1.7: 1-е лицо + NPC + машины KI5 (порядок и инструкция)](https://steamcommunity.com/sharedfiles/filedetails/?id=3814637701) | 1,360 | 15,271 | 187 | yes |
| 21 | [Abneypoint - a viewpoint collection](https://steamcommunity.com/sharedfiles/filedetails/?id=3820722411) | 1,351 | 33,164 | 163 | yes |
| 22 | [Gimmi IMMERSION [42.21]](https://steamcommunity.com/sharedfiles/filedetails/?id=3760067816) | 1,337 | 35,904 | 256 |  |
| 23 | [Venntra's Ultra Modded Zomboid Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3823024789) | 1,319 | 15,397 | 269 | yes |
| 24 | [Survive and Poop with Friends [42.20 SP\MP] [OUTDATED]](https://steamcommunity.com/sharedfiles/filedetails/?id=3781579578) | 1,291 | 17,758 | 242 |  |
| 25 | [大大李2026.8 多人联机或个人游玩合集-B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3783108051) | 1,272 | 13,809 | 133 |  |

## Totals per class

2456 unique mods across the 25.

| Class | Mods | Subscribers (sum) |
|---|---|---|
| No UI touched | 850 | 166,115,062 |
| UI that passes through ZeD | 626 | 81,352,789 |
| UI that ZeD hides or loses | 326 | 48,499,713 |
| UI overhaul (pick one) | 15 | 7,366,884 |
| Java or not testable | 639 | 57,298,335 |

Java or not testable splits into: Java (ZombieBuddy or a jar) 342, not downloaded (SteamCMD anonymous refused it) 168, removed from the Workshop or hidden (the API returns no item) 58, needs a Java mod 46, Build 41 only (no 42 or common folder) 25.

## Bridges, by how many mods each would cover

One general piece in ZeD per surface, in place of a support file per mod. Hours are rough build estimates for the bridge itself; the mods it covers then need a check, and some a small file.

| Bridge | Mods | Their subscribers | Build (h) |
|---|---|---|---|
| Inventory list marks and container buttons: mods' row marks (ISInventoryPane renderdetails) and container-button menus carried into ZeD's lists | 63 | 11,887,861 | 10 |
| Item card rows: read the lines mods add to the game's item tooltip (ISToolTipInv render, DoTooltip patches, Starlit's tooltip event) and show them on ZeD's card without Alt | 57 | 6,330,975 | 8 |
| Extra moodles: Moodle Framework and Moodles in Lua moodles placed by ZeD's moodle layout (M.addExtra / setStandIn for the framework itself) | 53 | 6,678,758 | 4 |
| The game's map on request: mods that hook the game's world map get it (as Custom Map Labels does already), or their buttons on ZeD's map | 43 | 4,415,152 | 8 |
| Game page passthrough: the game's own Info, Skills, Protection or Health page, with what mods draw on it, opened from ZeD's tab when such a mod is on | 29 | 2,488,309 | 10 |
| Dashboard extras: what mods draw on the game's dashboard drawn beside ZeD's | 22 | 6,521,161 | 5 |
| Side panel button bridge: a mod's toggle or popup on a game side-panel button (forage, crafting, health, the hand slots) moved to the matching ZeD control | 15 | 5,075,511 | 5 |
| Main menu items: buttons and screens mods add to the game's main menu and Mods screen offered from ZeD's desk | 14 | 3,566,634 | 5 |
| Character window tab bridge: a page a mod adds to the game's Character window (addView) shown as a ZeD tab, the mod's own panel inside | 10 | 1,557,986 | 8 |
| Exercises: ZeD's exercise list read from FitnessExercises.exercisesType instead of a fixed list | 6 | 1,081,308 | 3 |
| No bridge: one-off work (crafting, mechanics, radio, info windows, hotbar, start screens...) | 72 | 7,983,693 | - |

Estimate: bridges 66 h, plus one-off files 827 h (S 1.5 h, M 4 h, L 8 h; a mod a bridge covers fully counts 0) = about 893 h.

## The mods that lose part of their interface (biggest subscribers first)

Size: S under 2 h, M 2 to 6 h, L over 6 h, '-' nothing left once the bridge is in (or nothing to carry over). Hand-checked rows are marked.

| Mod | Subscribers | In lists | Surface | Bridge | Size | Note |
|---|---|---|---|---|---|---|
| [Common Sense](https://steamcommunity.com/sharedfiles/filedetails/?id=2875848298) | 3,388,617 | 2 | Car dashboard (ISVehicleDashboard); Side panel (ISEquippedItem) | dash; side_panel | M | checked: Gun stats (ammo picture) drawn beside the game's hand slots, which ZeD's belt replaces; its dashboard prerender adds car warnings |
| [Has Been Read](https://steamcommunity.com/sharedfiles/filedetails/?id=2544353492) | 2,903,217 | 10 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S | checked: Read check marks drawn on the game's inventory rows (renderdetails); ZeD's own read marks (ReadMarks.lua) already show read books, so only the mod's look is lost |
| [Proximity Inventory B42.20+ / We are so back](https://steamcommunity.com/sharedfiles/filedetails/?id=2847184718) | 2,305,099 | 10 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | M | checked: Its proximity container button (onBackpackMouseDown) on the game's loot page; ZeD's Nearby loot covers the job, the ExtraContainers hook could carry the mod's |
| [Map Legend UI [B42\41]](https://steamcommunity.com/sharedfiles/filedetails/?id=2710167561) | 1,984,112 | 10 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M | checked: Its legend panel is a child of the game's world map, which ZeD's map replaces (post-1.0 list, Nov 28) |
| [More Traits [Legacy, read description]](https://steamcommunity.com/sharedfiles/filedetails/?id=1299328280) | 1,862,066 | 3 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - | checked: Its moodles (alcoholism and others) are Moodle Framework moodles, placed at the game column's old spot |
| [Mod Update and Alert System](https://steamcommunity.com/sharedfiles/filedetails/?id=3077900375) | 1,836,988 | 20 | Main menu and Mods screen | menu_items | S |  |
| [Reorder The Hotbar [DISCONTINUED]](https://steamcommunity.com/sharedfiles/filedetails/?id=2903771337) | 1,369,105 | 4 | Hotbar drawing and clicks (ISHotbar) | - | S |  |
| [Reorder Containers - Backpack Orders [DISCONTINUED]](https://steamcommunity.com/sharedfiles/filedetails/?id=2901962885) | 1,340,683 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Tsar's Common Library B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3402491515) | 1,204,341 | 15 | Car dashboard (ISVehicleDashboard); Mechanics window (ISVehicleMechanics) | dash | S | checked: Library: a dashboard prerender for its vehicles' extra lights and a mechanics list draw (doDrawItem) |
| [Mod Load Order Sorter [b42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3423660713) | 963,165 | 19 | Main menu and Mods screen | menu_items | M | checked: Its sort button and rules panel sit in the game's Mods screen (ModLoadOrderPanel), which ZeD replaces; ZeD's Mods screen has its own load order page |
| [Fitness & Workout Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=2940354599) | 865,355 | 7 | Exercise list (FitnessExercises) | exercises | S | checked: Adds bench press and treadmill to FitnessExercises; ZeD's exercise list is fixed |
| [Starlit Library](https://steamcommunity.com/sharedfiles/filedetails/?id=3378285185) | 791,813 | 12 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | - | checked: Library: its tooltip event (onFillItemTooltip) feeds the game's item tooltip, Alt-only in ZeD; every mod on that event comes with the item-rows bridge |
| [[42.21MP] Gunworks Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3722064198) | 781,748 | 11 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - | checked: Chamber-open line patched into HandWeapon.DoTooltip; Alt-only in ZeD |
| [Project Cook [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3490188370) | 774,342 | 15 | Side panel (ISEquippedItem); Crafting and build windows (Entity UI) | side_panel | M | checked: Its cooking popup opens from the game's Crafting side-panel button (craftingBtn), which ZeD hides; the cooking window itself is its own |
| [Smarter Storage](https://steamcommunity.com/sharedfiles/filedetails/?id=3290232938) | 770,734 | 8 | Right-click menu drawing (ISContextMenu); Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | M | checked: Its storage presets sit on the game's container buttons (right-click) and prerender; ZeD draws its own container strip |
| [Visible Generator Range](https://steamcommunity.com/sharedfiles/filedetails/?id=2972289937) | 682,338 | 2 | Object and info windows | - | M | checked: Shows the generator's reach while the game's generator info window is open; ZeD opens its generator card instead |
| [KATTAJ1 Clothes Core [B41/B42MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3470422050) | 679,853 | 9 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [[42.22.2MP] GoM - Gunz of Marz](https://steamcommunity.com/sharedfiles/filedetails/?id=3722134990) | 579,987 | 10 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Moodle Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3396446795) | 567,755 | 10 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Better Auto Mechanics [B42.22+ MP+SP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3635856965) | 550,085 | 10 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [Condition On Dash](https://steamcommunity.com/sharedfiles/filedetails/?id=3306168142) | 533,609 | 1 | Car dashboard (ISVehicleDashboard) | dash | S | checked: Draws part condition on the game's dashboard (prerender) |
| [[B42.20] Detailed Descriptions for Occupations and Traits](https://steamcommunity.com/sharedfiles/filedetails/?id=3387957272) | 525,298 | 7 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Companion Dogs [ALPHA]](https://steamcommunity.com/sharedfiles/filedetails/?id=3740052292) | 524,218 | 8 | Right-click menu drawing (ISContextMenu); Moodles placed by the game's column (Moodle Framework, MoodlesUI); Side panel (ISEquippedItem); World map and mini-map (ISWorldMap / ISMiniMap) | map; moodles; side_panel | L |  |
| [Horse Mod [B42.20+/MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3661336777) | 500,692 | 7 | Object and info windows | - | M |  |
| [Auto Mechanics](https://steamcommunity.com/sharedfiles/filedetails/?id=3387539308) | 472,003 | 6 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [Realistic Dashboard & Gauges [MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3635591071) | 414,336 | 5 | Car dashboard (ISVehicleDashboard); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | dash; moodles | M |  |
| [The Shortcut [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3470659758) | 410,538 | 9 | Crafting and build windows (Entity UI) | - | M | checked: Shortcut buttons in the crafting window's title header, which ZeD's Craft tab replaces |
| [Dynamic Traits and Expanded Moodles [B41 & B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=2459400130) | 392,123 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [TchernoLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3389605231) | 371,365 | 9 | Character window tab (ISCharacterInfoWindow) | char_tab | - | checked: Library: the Character window AddTab helper its dependents use; the tab bridge carries every tab made with it |
| [Spawn Selector [B42 Stable]](https://steamcommunity.com/sharedfiles/filedetails/?id=3772052709) | 365,490 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Better Generator Info](https://steamcommunity.com/sharedfiles/filedetails/?id=3576056135) | 346,067 | 8 | Object and info windows | - | M |  |
| [Antibodies (v1.98) [B41 + B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=2392676812) | 322,726 | 2 | Character window tab (ISCharacterInfoWindow); Health page (ISHealthPanel); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | char_page; char_tab; moodles | S |  |
| [[B42:SP/MP] Take A Bath And Shower](https://steamcommunity.com/sharedfiles/filedetails/?id=3592172476) | 305,487 | 6 | Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | item_rows; moodles | - |  |
| [Dynamic Backpack Upgrades [ B41-B42.20 ]](https://steamcommunity.com/sharedfiles/filedetails/?id=2996978365) | 299,795 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Item Condition Overlay (BUILD 42 STABLE)](https://steamcommunity.com/sharedfiles/filedetails/?id=3641048285) | 294,653 | 1 | Hotbar drawing and clicks (ISHotbar) | - | S |  |
| [Constown (B42)](https://steamcommunity.com/sharedfiles/filedetails/?id=3480990544) | 291,791 | 5 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [Autotsar Trailers B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3402493701) | 283,101 | 3 | Object and info windows | - | M |  |
| [[B42.21] The Only Cure](https://steamcommunity.com/sharedfiles/filedetails/?id=3580276809) | 281,879 | 1 | Character window tab (ISCharacterInfoWindow); Health page (ISHealthPanel) | char_page; char_tab | S |  |
| [TV & Radio ReInvented](https://steamcommunity.com/sharedfiles/filedetails/?id=3420581050) | 276,284 | 7 | Radio window (ISRadioWindow) | - | M |  |
| [Better Server Settings](https://steamcommunity.com/sharedfiles/filedetails/?id=2756434288) | 267,190 | 5 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [Picking Meister](https://steamcommunity.com/sharedfiles/filedetails/?id=3422220305) | 262,304 | 11 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Moodles in lua [B42.20]](https://steamcommunity.com/sharedfiles/filedetails/?id=3395171770) | 258,328 | 8 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Auto Tailoring](https://steamcommunity.com/sharedfiles/filedetails/?id=3388183573) | 256,027 | 6 | Character window pages (Info, Skills, Protection, Temperature); Character window tab (ISCharacterInfoWindow); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | char_page; char_tab; moodles | S |  |
| [Immersive Snow](https://steamcommunity.com/sharedfiles/filedetails/?id=3810071828) | 235,982 | 3 | Main menu and Mods screen | menu_items | S |  |
| [Plysken Solar Revolution](https://steamcommunity.com/sharedfiles/filedetails/?id=3725311427) | 226,992 | 5 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Military Grid Reference System For Map Callouts Cause You And Your Friends Get Lost Easily](https://steamcommunity.com/sharedfiles/filedetails/?id=2928660831) | 224,801 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [More Car Features + Spawn Zones Expansion](https://steamcommunity.com/sharedfiles/filedetails/?id=3520758551) | 211,496 | 7 | Crafting and build windows (Entity UI); Object and info windows | - | L |  |
| [[B42] Vanilla Firearms Expansion [CLASSIC]](https://steamcommunity.com/sharedfiles/filedetails/?id=3761077099) | 210,373 | 3 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Improvised Silencers - Build 42.20 Compatibility](https://steamcommunity.com/sharedfiles/filedetails/?id=3779164273) | 202,399 | 5 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [[B42] 栀子的模组补充简体中文汉化_CN](https://steamcommunity.com/sharedfiles/filedetails/?id=3488835702) | 202,089 | 4 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [[B42.22] Better Flashlights](https://steamcommunity.com/sharedfiles/filedetails/?id=3420478458) | 201,704 | 8 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [TwisTonFire - Better Character Info](https://steamcommunity.com/sharedfiles/filedetails/?id=3488600400) | 190,795 | 7 | Character window pages (Info, Skills, Protection, Temperature) | char_page | M |  |
| [Nepenthe's High Beams](https://steamcommunity.com/sharedfiles/filedetails/?id=3438126404) | 189,476 | 4 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [Kilometers Per Hour](https://steamcommunity.com/sharedfiles/filedetails/?id=2980583716) | 188,588 | 2 | Car dashboard (ISVehicleDashboard) | dash | - | checked: Km/h on the game's dashboard; ZeD's dash already follows the game's Metric option, so nothing to carry over |
| [Everything Has a Name](https://steamcommunity.com/sharedfiles/filedetails/?id=2867163008) | 186,860 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [True Cargo - Project Full HD](https://steamcommunity.com/sharedfiles/filedetails/?id=3806955469) | 185,715 | 7 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Nick's Inventory Selection Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3782920935) | 184,077 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | - | checked: Fixes selection in the game's inventory list, which ZeD replaces: nothing to carry over |
| [Burd's Survival Journals (B41/42)](https://steamcommunity.com/sharedfiles/filedetails/?id=3639628777) | 183,628 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | item_rows; moodles | - |  |
| [[B42] Item Details](https://steamcommunity.com/sharedfiles/filedetails/?id=3477237184) | 179,118 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [ModTag](https://steamcommunity.com/sharedfiles/filedetails/?id=3391537655) | 164,489 | 4 | Main menu and Mods screen | menu_items | S |  |
| [Reactive Sound Events](https://steamcommunity.com/sharedfiles/filedetails/?id=3656190498) | 164,421 | 9 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [CH Status HUD](https://steamcommunity.com/sharedfiles/filedetails/?id=3776182375) | 163,711 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Seed Season Indicator](https://steamcommunity.com/sharedfiles/filedetails/?id=3734639991) | 161,169 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | S |  |
| [Auto Cook](https://steamcommunity.com/sharedfiles/filedetails/?id=3388721641) | 160,589 | 5 | Character window tab (ISCharacterInfoWindow) | char_tab | S | checked: A Cook tab added to the game's Character window (TchernoLib's AddTab) |
| [Lethal Stealth](https://steamcommunity.com/sharedfiles/filedetails/?id=3531611692) | 153,525 | 4 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [The Mutants](https://steamcommunity.com/sharedfiles/filedetails/?id=3796669056) | 153,383 | 5 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [[B41,B42] Show VHS skills in tooltip](https://steamcommunity.com/sharedfiles/filedetails/?id=3716522633) | 152,469 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Navigator / Navigation Mod for Project Zomboid B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3708816224) | 148,353 | 2 | Car dashboard (ISVehicleDashboard); World map and mini-map (ISWorldMap / ISMiniMap) | dash; map | S |  |
| [ST Additions - Better Hutches](https://steamcommunity.com/sharedfiles/filedetails/?id=3721829036) | 147,974 | 4 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Banger's Retro Car Dashboard [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3739256322) | 147,611 | 3 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [[FIXED] Proximity Inventory B42.20 COMPATIBLE [SP/MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3669550831) | 140,327 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [TwisTonFire - Map Improvements](https://steamcommunity.com/sharedfiles/filedetails/?id=3627539752) | 139,968 | 5 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [LG Extended Electricity](https://steamcommunity.com/sharedfiles/filedetails/?id=3779562002) | 138,799 | 3 | Object and info windows | - | L |  |
| [Vehicle Seat UI (KI5)](https://steamcommunity.com/sharedfiles/filedetails/?id=3501302358) | 138,076 | 9 | Object and info windows | - | L |  |
| [Exercise With Gear Again](https://steamcommunity.com/sharedfiles/filedetails/?id=3390760692) | 134,651 | 6 | Exercise list (FitnessExercises) | exercises | - |  |
| [Video Meister](https://steamcommunity.com/sharedfiles/filedetails/?id=2744797858) | 133,864 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Known And Collected](https://steamcommunity.com/sharedfiles/filedetails/?id=2881764317) | 133,732 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Somewhat Traits](https://steamcommunity.com/sharedfiles/filedetails/?id=3498347699) | 128,839 | 4 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [True Smoking [B42MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3423984426) | 126,672 | 3 | Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | item_rows; moodles | - |  |
| [Simple Moodle Indicators](https://steamcommunity.com/sharedfiles/filedetails/?id=3402171609) | 124,714 | 6 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Reorder The Hotbar (B42+ Fixed)](https://steamcommunity.com/sharedfiles/filedetails/?id=3663625294) | 124,286 | 3 | Hotbar drawing and clicks (ISHotbar) | - | S |  |
| [[B42.22] Plain Moodles Redone](https://steamcommunity.com/sharedfiles/filedetails/?id=3772979228) | 121,718 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Better Containers](https://steamcommunity.com/sharedfiles/filedetails/?id=3586216562) | 119,442 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | M |  |
| [Fancy Handwork B42.20](https://steamcommunity.com/sharedfiles/filedetails/?id=3771638611) | 110,824 | 3 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Smarter Storage - Extra Presets](https://steamcommunity.com/sharedfiles/filedetails/?id=3587884762) | 110,185 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Livestock Panel Plus](https://steamcommunity.com/sharedfiles/filedetails/?id=3783623999) | 108,210 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | inv_window | M |  |
| [Detailed Skill Tooltips](https://steamcommunity.com/sharedfiles/filedetails/?id=3572846242) | 107,102 | 4 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Alarm Syndrome](https://steamcommunity.com/sharedfiles/filedetails/?id=3409527910) | 104,363 | 9 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [SaucedCarts - Pushable Carts](https://steamcommunity.com/sharedfiles/filedetails/?id=3651954650) | 103,926 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Item Rarity UI (Build 41 + 42)](https://steamcommunity.com/sharedfiles/filedetails/?id=3662387304) | 99,240 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | M |  |
| [[B42] Knox Buildworks](https://steamcommunity.com/sharedfiles/filedetails/?id=3772269882) | 99,081 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip); Side panel (ISEquippedItem) | item_rows; side_panel | S |  |
| [More Description For Traits [42.13]](https://steamcommunity.com/sharedfiles/filedetails/?id=3623919908) | 97,727 | 1 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Full Dynamic Scarring System!!(B42/B41)](https://steamcommunity.com/sharedfiles/filedetails/?id=3750907049) | 96,596 | 2 | Character window tab (ISCharacterInfoWindow) | char_tab | S |  |
| [Extended categories - Better Hoarding! (B42 SP/MP)](https://steamcommunity.com/sharedfiles/filedetails/?id=3650035249) | 96,367 | 3 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [[B42]Aviation Core (Beta)](https://steamcommunity.com/sharedfiles/filedetails/?id=3783444342) | 96,002 | 2 | Object and info windows; Inventory and loot windows (ISInventoryPage / ISInventoryPane); Mechanics window (ISVehicleMechanics) | inv_window | L |  |
| [Traits Purchase System](https://steamcommunity.com/sharedfiles/filedetails/?id=3211693903) | 95,624 | 1 | Side panel (ISEquippedItem) | side_panel | S |  |
| [Dynamic Moodles](https://steamcommunity.com/sharedfiles/filedetails/?id=3674800555) | 94,847 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [New Hartburg](https://steamcommunity.com/sharedfiles/filedetails/?id=3741334453) | 91,895 | 2 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [ItemAndWeaponDetailsDisplay](https://steamcommunity.com/sharedfiles/filedetails/?id=3631512406) | 89,567 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Practice Crafting Skills](https://steamcommunity.com/sharedfiles/filedetails/?id=3765795716) | 86,276 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Aegis - Admin Panel](https://steamcommunity.com/sharedfiles/filedetails/?id=3766508989) | 85,097 | 2 | Crafting and build windows (Entity UI); Mechanics window (ISVehicleMechanics); World map and mini-map (ISWorldMap / ISMiniMap) | map | L |  |
| [Unseasonal Weather](https://steamcommunity.com/sharedfiles/filedetails/?id=3582891045) | 84,717 | 4 | Radio window (ISRadioWindow) | - | M |  |
| [[SVRP] ClassicBows](https://steamcommunity.com/sharedfiles/filedetails/?id=3776949545) | 83,214 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [[B42] Bigger Character Avatar](https://steamcommunity.com/sharedfiles/filedetails/?id=3387640099) | 81,370 | 3 | Character window pages (Info, Skills, Protection, Temperature) | char_page | M |  |
| [Beds Have Blankets](https://steamcommunity.com/sharedfiles/filedetails/?id=3028528478) | 81,188 | 3 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [SixthSense](https://steamcommunity.com/sharedfiles/filedetails/?id=2863908612) | 79,750 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Dismantle All at Once](https://steamcommunity.com/sharedfiles/filedetails/?id=3761218629) | 76,733 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Better Clothing Info](https://steamcommunity.com/sharedfiles/filedetails/?id=3604080281) | 76,470 | 3 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Long Term Preservation Extended [42.20+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3597673472) | 76,228 | 4 | Crafting and build windows (Entity UI) | - | L |  |
| [Workshop Update Checker](https://steamcommunity.com/sharedfiles/filedetails/?id=3628835042) | 75,003 | 2 | Main menu and Mods screen | menu_items | S |  |
| [Muzzle Smoke](https://steamcommunity.com/sharedfiles/filedetails/?id=3787909643) | 73,369 | 3 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [Legion Weaponry](https://steamcommunity.com/sharedfiles/filedetails/?id=3665548194) | 73,163 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [This Is Me - More Character Traits](https://steamcommunity.com/sharedfiles/filedetails/?id=3806020504) | 72,614 | 2 | Character window pages (Info, Skills, Protection, Temperature); Item tooltip lines (ISToolTipInv / DoTooltip) | char_page; item_rows | S |  |
| [Immersive Hotwire](https://steamcommunity.com/sharedfiles/filedetails/?id=3653092321) | 72,409 | 5 | Car dashboard (ISVehicleDashboard); Mechanics window (ISVehicleMechanics) | dash | M |  |
| [Neon moodle levels](https://steamcommunity.com/sharedfiles/filedetails/?id=3392116408) | 70,818 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - | checked: A border texture set for Moodles in Lua; follows that mod |
| [Realistic Temperature Mod [B42.18+ MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3600401184) | 70,475 | 4 | Character window pages (Info, Skills, Protection, Temperature); Object and info windows; Main menu and Mods screen | char_page; menu_items | L |  |
| [ImmersiveSolarArrays [42.16+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3647117173) | 70,042 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [[RKC]TRUCKSMITH Vehicle](https://steamcommunity.com/sharedfiles/filedetails/?id=3812497744) | 69,876 | 1 | Car dashboard (ISVehicleDashboard); Object and info windows; Inventory and loot windows (ISInventoryPage / ISInventoryPane); Mechanics window (ISVehicleMechanics) | dash; inv_window | L |  |
| [Plysken Attachments Reborn](https://steamcommunity.com/sharedfiles/filedetails/?id=3749848348) | 68,183 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Farming Expansion B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3444499190) | 67,616 | 3 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [TwisTonFire - minimap](https://steamcommunity.com/sharedfiles/filedetails/?id=3572564421) | 64,972 | 3 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [N.W.M.F. Weaponry](https://steamcommunity.com/sharedfiles/filedetails/?id=3651242585) | 64,570 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [No Welcome Window [B42.21+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3389338537) | 63,429 | 1 | Main menu and Mods screen | menu_items | S |  |
| [[B42/41] Improved Farming Info Window](https://steamcommunity.com/sharedfiles/filedetails/?id=3470852353) | 63,193 | 1 | Object and info windows | - | M |  |
| [[B42] Traduccion Espa�ol](https://steamcommunity.com/sharedfiles/filedetails/?id=3392460250) | 63,150 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Old moodles +new [B42+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3386486141) | 62,133 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Break Big Rocks - Enhanced Mining & Crafting](https://steamcommunity.com/sharedfiles/filedetails/?id=3538602374) | 61,984 | 2 | Crafting and build windows (Entity UI) | - | L |  |
| [Hug The Plushie!](https://steamcommunity.com/sharedfiles/filedetails/?id=3807099610) | 61,563 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Interactive Tailoring](https://steamcommunity.com/sharedfiles/filedetails/?id=3522680786) | 61,281 | 3 | Object and info windows | - | M |  |
| [N&C's Narcotics (42.20 UPDATED)](https://steamcommunity.com/sharedfiles/filedetails/?id=3404956403) | 60,603 | 1 | Character window pages (Info, Skills, Protection, Temperature); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | char_page; moodles | S |  |
| [[B42] Survival HUD](https://steamcommunity.com/sharedfiles/filedetails/?id=3495906499) | 58,800 | 1 | Hotbar drawing and clicks (ISHotbar); Moodles placed by the game's column (Moodle Framework, MoodlesUI); Side panel (ISEquippedItem) | moodles; side_panel | S |  |
| [Horse Utility Add-on](https://steamcommunity.com/sharedfiles/filedetails/?id=3784003967) | 58,683 | 3 | Hotbar drawing and clicks (ISHotbar); Object and info windows; World map and mini-map (ISWorldMap / ISMiniMap) | map | L |  |
| [Useful Pallets](https://steamcommunity.com/sharedfiles/filedetails/?id=3813053718) | 57,802 | 3 | Crafting and build windows (Entity UI); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | L |  |
| [True Music Jukebox 42](https://steamcommunity.com/sharedfiles/filedetails/?id=3398874593) | 57,266 | 2 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [Has Research](https://steamcommunity.com/sharedfiles/filedetails/?id=3567695139) | 57,238 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Railroader [MP / Viewpoint 3D]: Drivable Trains, Rolling Stock & Railway Life](https://steamcommunity.com/sharedfiles/filedetails/?id=3774360904) | 57,152 | 2 | Health page (ISHealthPanel); Object and info windows; Inventory and loot windows (ISInventoryPage / ISInventoryPane) | char_page; inv_window | L |  |
| [Knox Packs: Upgradable Backpacks](https://steamcommunity.com/sharedfiles/filedetails/?id=3822813865) | 56,799 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Better Context Menu Icons](https://steamcommunity.com/sharedfiles/filedetails/?id=3830018449) | 55,038 | 6 | Hotbar drawing and clicks (ISHotbar) | - | S |  |
| [[B42/41] Automatic Stove Shutoff](https://steamcommunity.com/sharedfiles/filedetails/?id=3526968739) | 52,644 | 2 | Object and info windows | - | M |  |
| [Project Writing [42.21]](https://steamcommunity.com/sharedfiles/filedetails/?id=3796402502) | 50,297 | 3 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Tooltiplib - Tooltip Framework for Modders](https://steamcommunity.com/sharedfiles/filedetails/?id=3694097672) | 49,796 | 1 | Character window pages (Info, Skills, Protection, Temperature); Crafting and build windows (Entity UI); Item tooltip lines (ISToolTipInv / DoTooltip); Mechanics window (ISVehicleMechanics) | char_page; item_rows | L |  |
| [Sandbox Control - Cheat & Creative Menu [B42.22] [MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3825312974) | 49,774 | 1 | Side panel (ISEquippedItem); Start screens drawn by ZeD (new game, traits, looks, sandbox, load); World map and mini-map (ISWorldMap / ISMiniMap) | map; side_panel | L |  |
| [The Psychopath Trait [B42.23+ SP/MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3736555309) | 49,169 | 1 | Object and info windows; Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | M |  |
| [Hands: Stow, Equip, Place [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3786918614) | 49,051 | 4 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [TwisTonFire - Tool Priority](https://steamcommunity.com/sharedfiles/filedetails/?id=3715296334) | 48,556 | 2 | Crafting and build windows (Entity UI) | - | L |  |
| [Mod Comparer](https://steamcommunity.com/sharedfiles/filedetails/?id=3019672735) | 47,815 | 1 | Main menu and Mods screen | menu_items | S |  |
| [Show Sowing Season In Seed Tooltip](https://steamcommunity.com/sharedfiles/filedetails/?id=3404461962) | 47,641 | 4 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Context Menu Cleanup](https://steamcommunity.com/sharedfiles/filedetails/?id=3780688809) | 47,303 | 2 | Right-click menu drawing (ISContextMenu) | - | S | checked: Filters right-click options in ISContextMenu:prerender, which ZeD redraws |
| [Darker Map & Satellite View](https://steamcommunity.com/sharedfiles/filedetails/?id=3571222611) | 46,679 | 3 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [[B42] eris food expiry](https://steamcommunity.com/sharedfiles/filedetails/?id=3392259028) | 46,630 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | S |  |
| [Immersive Solar Arrays [BETA]](https://steamcommunity.com/sharedfiles/filedetails/?id=2969478819) | 45,296 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Better World Map](https://steamcommunity.com/sharedfiles/filedetails/?id=3794379457) | 45,049 | 2 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [True Music Radio 42](https://steamcommunity.com/sharedfiles/filedetails/?id=3631572046) | 44,712 | 1 | Radio window (ISRadioWindow) | - | L |  |
| [Aquatsar Yacht Club B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3646414716) | 44,480 | 2 | Object and info windows | - | M |  |
| [[B42] Plain Moodle Resurrection](https://steamcommunity.com/sharedfiles/filedetails/?id=3569718104) | 43,853 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Error Fixifier™](https://steamcommunity.com/sharedfiles/filedetails/?id=3196111875) | 42,964 | 1 | Main menu and Mods screen | menu_items | S |  |
| [LG Tape XP Indicator](https://steamcommunity.com/sharedfiles/filedetails/?id=3777587577) | 40,367 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Guns of Marz Extension: Guns of Tien](https://steamcommunity.com/sharedfiles/filedetails/?id=3820183693) | 40,114 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | S |  |
| [Rolling Refuge (1973 Winnebago Chieftain D-27C)](https://steamcommunity.com/sharedfiles/filedetails/?id=3788543896) | 39,319 | 1 | Object and info windows | - | M |  |
| [Forest Wildlife Density (B42)](https://steamcommunity.com/sharedfiles/filedetails/?id=3799499804) | 38,276 | 2 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [碾压尸体稳定驾驶 / Stable Corpse Driving](https://steamcommunity.com/sharedfiles/filedetails/?id=3778421142) | 38,168 | 1 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [[B42] Briefing](https://steamcommunity.com/sharedfiles/filedetails/?id=3565244378) | 38,024 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | moodles | M |  |
| [Easy Exercise](https://steamcommunity.com/sharedfiles/filedetails/?id=3768745256) | 37,975 | 2 | Exercise list (FitnessExercises) | exercises | - |  |
| [MinimalHotbar](https://steamcommunity.com/sharedfiles/filedetails/?id=3688576740) | 37,943 | 2 | Hotbar drawing and clicks (ISHotbar) | - | S |  |
| [Tire Pressure Monitoring System (TPMS)](https://steamcommunity.com/sharedfiles/filedetails/?id=3381815115) | 37,255 | 2 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [dane's Library](https://steamcommunity.com/sharedfiles/filedetails/?id=3715021740) | 36,780 | 1 | Crafting and build windows (Entity UI); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | L |  |
| [Nested Health Info](https://steamcommunity.com/sharedfiles/filedetails/?id=3779405481) | 36,599 | 1 | Health page (ISHealthPanel) | char_page | S |  |
| [Smart Radial Menu [B42 Stable]](https://steamcommunity.com/sharedfiles/filedetails/?id=3494108029) | 36,455 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | inv_window; item_rows; moodles | M |  |
| [[B42.22] Sunshi's Cooler System](https://steamcommunity.com/sharedfiles/filedetails/?id=3682702613) | 36,439 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [[B42 STABLE/SP/MP] Home Inventory](https://steamcommunity.com/sharedfiles/filedetails/?id=3496924086) | 35,384 | 1 | Character window tab (ISCharacterInfoWindow); Item tooltip lines (ISToolTipInv / DoTooltip); Side panel (ISEquippedItem) | char_tab; item_rows; side_panel | S |  |
| [Dead Man's Dossier [B42][MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3675740871) | 35,009 | 2 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [[B42] Intuitive Crafting](https://steamcommunity.com/sharedfiles/filedetails/?id=3486217110) | 34,670 | 2 | Crafting and build windows (Entity UI) | - | L |  |
| [They Knew Continued](https://steamcommunity.com/sharedfiles/filedetails/?id=3813362974) | 34,050 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [TwisTonFire - Quick'n'Auto Mark](https://steamcommunity.com/sharedfiles/filedetails/?id=3579410548) | 33,920 | 3 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Vac Mod Utils](https://steamcommunity.com/sharedfiles/filedetails/?id=3557515648) | 33,783 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Visible Vehicle Coupling](https://steamcommunity.com/sharedfiles/filedetails/?id=3807182783) | 32,524 | 1 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [Female Idle Stance](https://steamcommunity.com/sharedfiles/filedetails/?id=3685155134) | 31,138 | 1 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Water Trailer B42.20 Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3776875714) | 31,037 | 1 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [[B42] Home Inventory Improved](https://steamcommunity.com/sharedfiles/filedetails/?id=3522009163) | 30,737 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Crafting XP Display](https://steamcommunity.com/sharedfiles/filedetails/?id=3428715523) | 30,476 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Zomboid Storylines](https://steamcommunity.com/sharedfiles/filedetails/?id=3620552991) | 30,068 | 1 | Character window pages (Info, Skills, Protection, Temperature); Main menu and Mods screen; World map and mini-map (ISWorldMap / ISMiniMap) | char_page; map; menu_items | M |  |
| [Compass Direction Indicator (for the in-game map)](https://steamcommunity.com/sharedfiles/filedetails/?id=3787835610) | 29,346 | 3 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Devcatt's Pixel Moodles [Build 42+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3417051694) | 29,261 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [organizedCategories](https://steamcommunity.com/sharedfiles/filedetails/?id=3370707195) | 29,089 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | M |  |
| [Keep That Radio On - Mod Friendly](https://steamcommunity.com/sharedfiles/filedetails/?id=3558422176) | 28,762 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [[B42.20] Auto All Official (Stable Beta)](https://steamcommunity.com/sharedfiles/filedetails/?id=3781941980) | 28,541 | 1 | Character window tab (ISCharacterInfoWindow); Exercise list (FitnessExercises); Object and info windows; Radio window (ISRadioWindow) | char_tab; exercises | L |  |
| [Chainsaw B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3692027888) | 28,400 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Bath Towels Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3416208765) | 28,064 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [[B42.20] Derpy Autodrive](https://steamcommunity.com/sharedfiles/filedetails/?id=3775160975) | 27,937 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Share Map Notes [B42][MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3676995511) | 27,883 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [V1CeNtE's Moodles [B42] + WIP](https://steamcommunity.com/sharedfiles/filedetails/?id=3389609367) | 27,724 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Vehicle Fluid Logistics Library](https://steamcommunity.com/sharedfiles/filedetails/?id=3791686284) | 27,374 | 1 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [Quarter border for moodles [B42+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3391323469) | 27,210 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [[B42] Show Weapon Stats Plus](https://steamcommunity.com/sharedfiles/filedetails/?id=3391710239) | 26,250 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Hide Equipped Items](https://steamcommunity.com/sharedfiles/filedetails/?id=3600186927) | 24,962 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Locksmith - Padlocks, Lockpicking, & Re-pinning [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3797292945) | 24,786 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | S |  |
| [LiveWire - Electrical Skill Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3821807453) | 24,236 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Better Crafting](https://steamcommunity.com/sharedfiles/filedetails/?id=3618123324) | 23,914 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Retro Dashboard Digitals](https://steamcommunity.com/sharedfiles/filedetails/?id=3743082626) | 23,764 | 2 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [Jeeve's Claims](https://steamcommunity.com/sharedfiles/filedetails/?id=3674013419) | 23,241 | 1 | Mechanics window (ISVehicleMechanics) | - | L |  |
| [[B42.20] Liquid's Survival Journals](https://steamcommunity.com/sharedfiles/filedetails/?id=3741565717) | 23,004 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Anthro Traits](https://steamcommunity.com/sharedfiles/filedetails/?id=3025679944) | 22,981 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Nature's Call [B42.16+ MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3709126801) | 22,648 | 2 | Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI); Side panel (ISEquippedItem) | item_rows; moodles; side_panel | S |  |
| [Julles Tanker Trucks - Water, Fuel, Propane & Any Liquid [B42 MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3833260073) | 22,635 | 1 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [Unified Carts](https://steamcommunity.com/sharedfiles/filedetails/?id=3841311674) | 22,624 | 2 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Realistic Recipes](https://steamcommunity.com/sharedfiles/filedetails/?id=3795521454) | 22,550 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [CommonSense FIX (42.19)](https://steamcommunity.com/sharedfiles/filedetails/?id=3714335263) | 21,056 | 1 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [My So-Called Snack](https://steamcommunity.com/sharedfiles/filedetails/?id=2877535263) | 20,604 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Butchering Animals Plus [B42.22]](https://steamcommunity.com/sharedfiles/filedetails/?id=3432399223) | 20,557 | 1 | Object and info windows | - | M |  |
| [Show Food Stats](https://steamcommunity.com/sharedfiles/filedetails/?id=3080644670) | 20,384 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [sch1zk's Walkies Reimagined [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3260240772) | 20,177 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [Drag And Drop (Item Placements)](https://steamcommunity.com/sharedfiles/filedetails/?id=3828392514) | 20,091 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [MoodleFramework Safety Patch](https://steamcommunity.com/sharedfiles/filedetails/?id=3645687954) | 19,107 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [[B42] Medicine Moodles](https://steamcommunity.com/sharedfiles/filedetails/?id=3391739520) | 17,460 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Quick Restart [B42.21+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3699503439) | 17,063 | 1 | Main menu and Mods screen | menu_items | S |  |
| [Grow Stubble](https://steamcommunity.com/sharedfiles/filedetails/?id=3587876626) | 16,961 | 1 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [A-Life Faction Relations](https://steamcommunity.com/sharedfiles/filedetails/?id=3811696048) | 15,605 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Multi-VHS TVs](https://steamcommunity.com/sharedfiles/filedetails/?id=3776747895) | 15,391 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [HydeCo. Bees! 42.21.0](https://steamcommunity.com/sharedfiles/filedetails/?id=3430224478) | 14,927 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | inv_window; item_rows; moodles | S |  |
| [Lemon's Vehicle Claims Mod](https://steamcommunity.com/sharedfiles/filedetails/?id=3775276785) | 14,816 | 1 | Car dashboard (ISVehicleDashboard); World map and mini-map (ISWorldMap / ISMiniMap) | dash; map | M |  |
| [All In One Tool!](https://steamcommunity.com/sharedfiles/filedetails/?id=3589758717) | 14,652 | 2 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [DayZ Health HUD](https://steamcommunity.com/sharedfiles/filedetails/?id=3818297469) | 14,517 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [[B41/B42] Minimal Car Dashboard (Auto-Hide)](https://steamcommunity.com/sharedfiles/filedetails/?id=3820158257) | 14,460 | 2 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [Airdrop Manager [42.20+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3792142238) | 13,945 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [EXACT MINUTE CLOCK [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3778884296) | 13,417 | 1 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Weather Moodles [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3565697910) | 13,383 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [TwisTonFire - Exercises](https://steamcommunity.com/sharedfiles/filedetails/?id=3790614739) | 11,805 | 1 | Exercise list (FitnessExercises); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | exercises; moodles | - |  |
| [Auto Center Map](https://steamcommunity.com/sharedfiles/filedetails/?id=3790912405) | 11,738 | 2 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Manual Save & Slot Manager [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3721602150) | 11,478 | 1 | Main menu and Mods screen | menu_items | S |  |
| [[B42] Medicine Moodles](https://steamcommunity.com/sharedfiles/filedetails/?id=3778856579) | 11,327 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Radio Frequency Manager [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3659543622) | 10,425 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [PZLinux](https://steamcommunity.com/sharedfiles/filedetails/?id=3414468585) | 10,259 | 1 | Object and info windows | - | M |  |
| [Barefoot Moodle](https://steamcommunity.com/sharedfiles/filedetails/?id=3435936144) | 10,180 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Buildable Roofs & Garage Doors](https://steamcommunity.com/sharedfiles/filedetails/?id=3805628478) | 9,906 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Gurney Transport: Wheel Them Out](https://steamcommunity.com/sharedfiles/filedetails/?id=3801382099) | 9,602 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Live to Fight Another Day: CHAPTER 2 "Out There."](https://steamcommunity.com/sharedfiles/filedetails/?id=3813658145) | 9,464 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Legend Craft Evolved](https://steamcommunity.com/sharedfiles/filedetails/?id=3432470769) | 9,430 | 1 | Crafting and build windows (Entity UI); Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | L |  |
| [Wash Or Rot [B42 SP/MP]](https://steamcommunity.com/sharedfiles/filedetails/?id=3674907249) | 9,326 | 2 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Trap Manager](https://steamcommunity.com/sharedfiles/filedetails/?id=3566766862) | 9,113 | 1 | Side panel (ISEquippedItem) | side_panel | S |  |
| [Off-Grid: Solar Power](https://steamcommunity.com/sharedfiles/filedetails/?id=3789425624) | 9,024 | 1 | Side panel (ISEquippedItem) | side_panel | S |  |
| [[B42.21] The Best Lockpicking](https://steamcommunity.com/sharedfiles/filedetails/?id=3745815281) | 8,955 | 1 | Object and info windows | - | M |  |
| [Loot Is First - Sorting [B42 Stable]](https://steamcommunity.com/sharedfiles/filedetails/?id=3032216726) | 8,865 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Offline Survivor [B42.20 Stable]](https://steamcommunity.com/sharedfiles/filedetails/?id=3771083376) | 8,516 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | M |  |
| [[B42] I Regret Nothing Trait](https://steamcommunity.com/sharedfiles/filedetails/?id=3676431328) | 7,845 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Frostbite](https://steamcommunity.com/sharedfiles/filedetails/?id=3656843695) | 7,821 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Real Vending](https://steamcommunity.com/sharedfiles/filedetails/?id=3806072658) | 7,692 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [[B42.13] Immersive Solar Arrays](https://steamcommunity.com/sharedfiles/filedetails/?id=3652024179) | 7,086 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Mattnetic's One Eyed Trait [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3803330427) | 7,059 | 1 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | L |  |
| [Days Gone Counter [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3733659974) | 6,911 | 1 | Main menu and Mods screen | menu_items | S |  |
| [TwisTonFire - Better Pause](https://steamcommunity.com/sharedfiles/filedetails/?id=3696291148) | 6,762 | 2 | Health page (ISHealthPanel); Hotbar drawing and clicks (ISHotbar); Mechanics window (ISVehicleMechanics); Moodles placed by the game's column (Moodle Framework, MoodlesUI) | char_page; moodles | L |  |
| [Fold Those Rear Seats! (Vanilla Vehicles + KI5 + Motorious Zone)](https://steamcommunity.com/sharedfiles/filedetails/?id=3830233194) | 6,660 | 2 | Object and info windows; Mechanics window (ISVehicleMechanics) | - | M |  |
| [Where are the animals?](https://steamcommunity.com/sharedfiles/filedetails/?id=3409035433) | 6,500 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Route Finder '93](https://steamcommunity.com/sharedfiles/filedetails/?id=3794687247) | 6,380 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Better Walkie Talkies](https://steamcommunity.com/sharedfiles/filedetails/?id=3779480293) | 6,330 | 1 | Hotbar drawing and clicks (ISHotbar) | - | S |  |
| [Cummins Onan 12.5JC Generator](https://steamcommunity.com/sharedfiles/filedetails/?id=3812222734) | 6,125 | 1 | Object and info windows | - | M |  |
| [Rhae's Improved Bandaging](https://steamcommunity.com/sharedfiles/filedetails/?id=3705567149) | 6,113 | 1 | Health page (ISHealthPanel) | char_page | S |  |
| [FTZ Flying - Helicopter Flight System [B42] [BETA]](https://steamcommunity.com/sharedfiles/filedetails/?id=3825500587) | 5,600 | 1 | Object and info windows; Inventory and loot windows (ISInventoryPage / ISInventoryPane); Mechanics window (ISVehicleMechanics) | inv_window | L |  |
| [Definitive Descriptions (Occupations, Moodles, Skills & Traits + Mod Support!)](https://steamcommunity.com/sharedfiles/filedetails/?id=3802917504) | 4,923 | 1 | Character window pages (Info, Skills, Protection, Temperature); Moodles placed by the game's column (Moodle Framework, MoodlesUI); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | char_page; moodles | M |  |
| [Navigator - Controller & Modded Cars (Add-on)](https://steamcommunity.com/sharedfiles/filedetails/?id=3821940125) | 4,766 | 1 | Mechanics window (ISVehicleMechanics); World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [[B42] Animal Barns](https://steamcommunity.com/sharedfiles/filedetails/?id=3807514980) | 4,580 | 1 | Object and info windows | - | L |  |
| [GoM PMAG Magazines (for Guns of Marz)](https://steamcommunity.com/sharedfiles/filedetails/?id=3847371025) | 4,536 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Lugli - B42 Modpack Compats & Fixes](https://steamcommunity.com/sharedfiles/filedetails/?id=3839187513) | 4,366 | 1 | Object and info windows; Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | M |  |
| [PzDrones](https://steamcommunity.com/sharedfiles/filedetails/?id=3798530362) | 4,359 | 1 | Car dashboard (ISVehicleDashboard) | dash | M |  |
| [Mechanic Sound - and more action time](https://steamcommunity.com/sharedfiles/filedetails/?id=3782604022) | 4,152 | 1 | Object and info windows | - | M |  |
| [Quest RPG](https://steamcommunity.com/sharedfiles/filedetails/?id=3794041246) | 4,085 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [[B42 STABLE] Container Favorite](https://steamcommunity.com/sharedfiles/filedetails/?id=3728084370) | 4,082 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Square border for moodles [B42+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3387023791) | 3,984 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Recut](https://steamcommunity.com/sharedfiles/filedetails/?id=3416525606) | 3,889 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Auto Forage](https://steamcommunity.com/sharedfiles/filedetails/?id=3478924012) | 3,644 | 1 | Foraging window (ISSearchWindow); World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Remember Map Sharing](https://steamcommunity.com/sharedfiles/filedetails/?id=3788701107) | 3,621 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Random Events Project Viewpoint - Airdrops, Heli Crashes, Zombie Hordes, Radio](https://steamcommunity.com/sharedfiles/filedetails/?id=3820433992) | 3,566 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Advanced Lumberjack / Chainsaws / Cut Down Trees with Handsaws](https://steamcommunity.com/sharedfiles/filedetails/?id=3842576676) | 3,382 | 1 | Character window pages (Info, Skills, Protection, Temperature); Right-click menu drawing (ISContextMenu); Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | char_page; inv_window; item_rows | M |  |
| [WaterWorks: pumps, water tower and sprinklers for LG Extended Plumbing [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3819229276) | 3,329 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | S |  |
| [Show Key Origin [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3501701205) | 3,206 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Dirty Hotbar](https://steamcommunity.com/sharedfiles/filedetails/?id=3787753909) | 3,080 | 1 | Hotbar drawing and clicks (ISHotbar); Moodles placed by the game's column (Moodle Framework, MoodlesUI); Side panel (ISEquippedItem) | moodles; side_panel | S |  |
| [More Simple Context Menu Icons](https://steamcommunity.com/sharedfiles/filedetails/?id=3795593080) | 2,993 | 1 | Right-click menu drawing (ISContextMenu) | - | S |  |
| [Better User Interface](https://steamcommunity.com/sharedfiles/filedetails/?id=3595980185) | 2,981 | 1 | Character window pages (Info, Skills, Protection, Temperature); Character window tab (ISCharacterInfoWindow); Crafting and build windows (Entity UI); Exercise list (FitnessExercises); Object and info windows | char_page; char_tab; exercises | L |  |
| [Better VoIP](https://steamcommunity.com/sharedfiles/filedetails/?id=3777731571) | 2,975 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [TwisTonFire - Backup Notes and Symbols](https://steamcommunity.com/sharedfiles/filedetails/?id=3583419499) | 2,901 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Hardship: Self](https://steamcommunity.com/sharedfiles/filedetails/?id=3819434851) | 2,728 | 1 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Cats Mod [B42 Stable] SP only](https://steamcommunity.com/sharedfiles/filedetails/?id=3779907776) | 2,645 | 1 | Right-click menu drawing (ISContextMenu); Side panel (ISEquippedItem); World map and mini-map (ISWorldMap / ISMiniMap) | map; side_panel | M |  |
| [GSA : M2 Flamethrower](https://steamcommunity.com/sharedfiles/filedetails/?id=3843627113) | 2,566 | 1 | Health page (ISHealthPanel) | char_page | S |  |
| [Options Search](https://steamcommunity.com/sharedfiles/filedetails/?id=3822837481) | 2,519 | 1 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | - | M |  |
| [Nested Containers B42](https://steamcommunity.com/sharedfiles/filedetails/?id=3831336014) | 2,499 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Bag & Bind [Viewpoint]](https://steamcommunity.com/sharedfiles/filedetails/?id=3825634153) | 2,472 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S | checked: Its map gate on ShowWorldMap; the 'ISHotbar = true' line is a list of names, not a takeover |
| [LG Walkie Talkies](https://steamcommunity.com/sharedfiles/filedetails/?id=3789597000) | 2,325 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [Co-op Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3823092551) | 2,283 | 1 | Right-click menu drawing (ISContextMenu); Crafting and build windows (Entity UI); Car dashboard (ISVehicleDashboard); Hotbar drawing and clicks (ISHotbar); Object and info windows; Side panel (ISEquippedItem); Start screens drawn by ZeD (new game, traits, looks, sandbox, load); World map and mini-map (ISWorldMap / ISMiniMap) | dash; map; side_panel | L |  |
| [Mileage Expansion Revival](https://steamcommunity.com/sharedfiles/filedetails/?id=3649918714) | 2,279 | 1 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [Bloodlust Overwhelming](https://steamcommunity.com/sharedfiles/filedetails/?id=3786352314) | 2,248 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Sidebar Controller Support](https://steamcommunity.com/sharedfiles/filedetails/?id=3478036872) | 2,194 | 1 | Right-click menu drawing (ISContextMenu); Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Scrap Copters](https://steamcommunity.com/sharedfiles/filedetails/?id=3824297397) | 2,163 | 1 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [real greenhouse (viewpoint, +mp)](https://steamcommunity.com/sharedfiles/filedetails/?id=3832261165) | 1,951 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Tien's Skill Mastery](https://steamcommunity.com/sharedfiles/filedetails/?id=3836051294) | 1,898 | 1 | Character window pages (Info, Skills, Protection, Temperature); Character window tab (ISCharacterInfoWindow); Item tooltip lines (ISToolTipInv / DoTooltip) | char_page; char_tab; item_rows | S |  |
| [True Consumption](https://steamcommunity.com/sharedfiles/filedetails/?id=3846339600) | 1,857 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Freedom Scooter](https://steamcommunity.com/sharedfiles/filedetails/?id=3800040687) | 1,678 | 1 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [Golf Cart](https://steamcommunity.com/sharedfiles/filedetails/?id=3826328952) | 1,664 | 1 | Car dashboard (ISVehicleDashboard) | dash | S |  |
| [BRDM-2 Standard & Armed [Build 42] [Public Beta]](https://steamcommunity.com/sharedfiles/filedetails/?id=3840098692) | 1,605 | 1 | Object and info windows; Mechanics window (ISVehicleMechanics) | - | M |  |
| [Fluid UI Enhancements (FluidUIStay/Transfer Liquid Fixes)](https://steamcommunity.com/sharedfiles/filedetails/?id=3390291442) | 1,353 | 1 | Object and info windows | - | M |  |
| [Sleepy Moodle [B42 / 42.19 / Legacy 41]](https://steamcommunity.com/sharedfiles/filedetails/?id=3651953915) | 1,347 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Out of Breath Moodle [B42 / 42.19 / Legacy 41]](https://steamcommunity.com/sharedfiles/filedetails/?id=3651944662) | 1,331 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Bigger Icons - TV & Radio ReInvented](https://steamcommunity.com/sharedfiles/filedetails/?id=3798979045) | 1,212 | 1 | Radio window (ISRadioWindow) | - | M |  |
| [Zone Crafting](https://steamcommunity.com/sharedfiles/filedetails/?id=3786669030) | 1,148 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [[B42] Real Knockouts](https://steamcommunity.com/sharedfiles/filedetails/?id=3775876784) | 1,112 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI); World map and mini-map (ISWorldMap / ISMiniMap) | map; moodles | S |  |
| [[42.20 SP/MP] Craft Output Destination](https://steamcommunity.com/sharedfiles/filedetails/?id=3776741805) | 1,034 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Bonneville Bobber](https://steamcommunity.com/sharedfiles/filedetails/?id=3825235994) | 1,025 | 1 | Mechanics window (ISVehicleMechanics) | - | M |  |
| [Mattnetic's Short & Long Arms Traits [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3790709946) | 901 | 1 | Crafting and build windows (Entity UI); Inventory and loot windows (ISInventoryPage / ISInventoryPane); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | inv_window | L |  |
| [Map UI Suite](https://steamcommunity.com/sharedfiles/filedetails/?id=3789973252) | 895 | 1 | Start screens drawn by ZeD (new game, traits, looks, sandbox, load); World map and mini-map (ISWorldMap / ISMiniMap) | map | M |  |
| [Within Arm's Reach](https://steamcommunity.com/sharedfiles/filedetails/?id=3783710943) | 879 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Kaoe's Mod Patches](https://steamcommunity.com/sharedfiles/filedetails/?id=3802542350) | 878 | 1 | Character window pages (Info, Skills, Protection, Temperature); Item tooltip lines (ISToolTipInv / DoTooltip); Moodles placed by the game's column (Moodle Framework, MoodlesUI); Side panel (ISEquippedItem) | char_page; item_rows; moodles; side_panel | S |  |
| [Immersive Weighing [B42+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3791897755) | 806 | 1 | Character window pages (Info, Skills, Protection, Temperature) | char_page | S |  |
| [Menu Cleanup](https://steamcommunity.com/sharedfiles/filedetails/?id=3795580253) | 804 | 1 | Main menu and Mods screen; Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | menu_items | M |  |
| [Jim's Movie Theater - Watch Real Movies](https://steamcommunity.com/sharedfiles/filedetails/?id=3838107692) | 772 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip); Radio window (ISRadioWindow) | item_rows | M |  |
| [Junk Wax: Lore-Friendly Baseball Cards](https://steamcommunity.com/sharedfiles/filedetails/?id=3800202984) | 765 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Location Header](https://steamcommunity.com/sharedfiles/filedetails/?id=3788782975) | 745 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Bigger Icons](https://steamcommunity.com/sharedfiles/filedetails/?id=3785894677) | 726 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Remember Last Recipe](https://steamcommunity.com/sharedfiles/filedetails/?id=3749271269) | 702 | 1 | Crafting and build windows (Entity UI) | - | L |  |
| [Restore Hunger Moodles](https://steamcommunity.com/sharedfiles/filedetails/?id=3808538628) | 660 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI) | moodles | - |  |
| [Realistic Shoes [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3597829439) | 649 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Earplugs: Sleep in Peace](https://steamcommunity.com/sharedfiles/filedetails/?id=3812392920) | 641 | 1 | Moodles placed by the game's column (Moodle Framework, MoodlesUI); Start screens drawn by ZeD (new game, traits, looks, sandbox, load) | moodles | M |  |
| [Davy's Real Crosswords](https://steamcommunity.com/sharedfiles/filedetails/?id=3819509915) | 566 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [Quick Map Mark / Marca Rápida [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3804704268) | 514 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |
| [Ammo Count and Sort](https://steamcommunity.com/sharedfiles/filedetails/?id=3833913275) | 362 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [1993 Colt Python](https://steamcommunity.com/sharedfiles/filedetails/?id=3847068987) | 341 | 1 | Item tooltip lines (ISToolTipInv / DoTooltip) | item_rows | - |  |
| [BBG Rifle Pack and Ammo Pouch [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3850741092) | 339 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane); Item tooltip lines (ISToolTipInv / DoTooltip) | inv_window; item_rows | S |  |
| [MrMikojo's Super Race Car Survival Kit](https://steamcommunity.com/sharedfiles/filedetails/?id=3837671100) | 289 | 1 | Inventory and loot windows (ISInventoryPage / ISInventoryPane) | inv_window | S |  |
| [Immersive Held Map](https://steamcommunity.com/sharedfiles/filedetails/?id=3834832757) | 263 | 1 | World map and mini-map (ISWorldMap / ISMiniMap) | map | S |  |

## UI overhauls (pick one)

- [Equipment UI - Paper Doll Equipment Interface [DISCONTINUED]](https://steamcommunity.com/sharedfiles/filedetails/?id=2950902979), 1,733,550 subscribers, in 6 lists: A paper-doll equipment panel built into the game's inventory window (Inventory Tetris family): the job of ZeD's Equip doll and windows, the player keeps one
- [Clean HotBar [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3461263912), 1,349,540 subscribers, in 14 lists: Clean HotBar: its own hotbar in place of the game's, the job ZeD's belt does
- [CleanUI [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3437629766), 959,088 subscribers, in 15 lists: CleanUI: the game's inventory and loot windows redrawn, the job ZeD's windows do
- [Neat Crafting [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3502080466), 924,890 subscribers, in 17 lists: Crafting and build windows (Entity UI); Side panel (ISEquippedItem)
- [Neat Building [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3536052310), 689,724 subscribers, in 12 lists: Crafting and build windows (Entity UI); Side panel (ISEquippedItem)
- [Modern Status [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3451167732), 601,432 subscribers, in 10 lists: Neat UI family: replaces the moodles with its status indicators and patches the Health side-panel button
- [[B42] Mod Manager](https://steamcommunity.com/sharedfiles/filedetails/?id=3567084868), 388,934 subscribers, in 8 lists: A whole mod manager in place of the game's Mods screen: the same job as ZeD's Mods screen, the player keeps one
- [Equipment UI – STABLE +](https://steamcommunity.com/sharedfiles/filedetails/?id=3682936016), 207,321 subscribers, in 6 lists: Equipment UI's stable fork: as Equipment UI
- [NeatUI Equipment [42.21]](https://steamcommunity.com/sharedfiles/filedetails/?id=3790656296), 168,197 subscribers, in 4 lists: Inventory and loot windows (ISInventoryPage / ISInventoryPane)
- [Neat Rocco's UI [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3723726293), 152,085 subscribers, in 6 lists: Character window tab (ISCharacterInfoWindow); Foraging window (ISSearchWindow); Health page (ISHealthPanel); Object and info windows; Radio window (ISRadioWindow)
- [Inventory Tetris - Grid Based Items and Equipment Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3775513231), 66,508 subscribers, in 1 lists: Inventory Tetris: the game's inventory window redrawn as grids
- [Equipment UI - Paper Doll Equipment Interface SP/MP [B42.20+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3780682550), 65,508 subscribers, in 1 lists: Equipment UI's paper doll: as Equipment UI
- [NeatUI Mechanics](https://steamcommunity.com/sharedfiles/filedetails/?id=3832114824), 28,351 subscribers, in 3 lists: Mechanics window (ISVehicleMechanics); Side panel (ISEquippedItem)
- [[B42] GridInventory - Tarkov-Style Inventory System](https://steamcommunity.com/sharedfiles/filedetails/?id=3782313362), 22,543 subscribers, in 1 lists: A grid inventory in place of the game's inventory window
- [Comfy Grid - Tile Inventory [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3772457854), 9,213 subscribers, in 1 lists: A tile-grid inventory in place of the game's inventory window

## How the scan works and what it misses

scan.py reads every Lua file in each mod's Build 42 folders (42, 42.x, common), comments dropped, and looks
for changes to the game screens ZeD hides or replaces: a function of the screen's class replaced or wrapped
(`Class.fn = ...`, `function Class:fn()`, through a local alias too), the class itself replaced, a page added to
the Character window (addView), item tooltip lines (ISToolTipInv, DoTooltip patched through __classmetatables,
Starlit's onFillItemTooltip), exercises added to FitnessExercises, and moodles drawn by Moodle Framework, Moodles in
Lua or by the mod itself beside the game's column. A hook only counts on a function the game itself has (the class's
own, read from the game's Lua at start, or one every panel has); a new function a mod puts on the class is called
from elsewhere. Per screen, functions ZeD still runs as the game's own pass: the health and mechanics right-click
builders (doBodyPartContextMenu, doPartContextMenu) and their menu callbacks, the garment menu, the hair and beard
menus, the inventory's transfer and sort helpers, the hotbar's slot model, update() on the hidden inventory pages.
For the start screens and Options (ZeD reads the game's hidden screen as its engine) only drawing hooks count. A
side-panel hook passes when the mod adds a button of its own (ZeD keeps the column up for it) and loses when it
touches the game's own buttons or hand slots.

Hand checks: 22 flagged mods and 12 unflagged ones were read against the code (hand_checked in the CSV); the rules
above came out of them (first pass: field writes such as `renderDirty = true`, B41-only classes, the right-click
builders ZeD calls and Moodle Framework presence checks were all counted, wrongly).

Known misses:
- Hooks made through a hook library's table (zdk.hook({ ISHealthPanel = { checkItems = ... } })) or through
  string-built names, loadstring or metatables other than __classmetatables are not seen.
- A mod that draws on a vanilla screen from an event (OnPostUIDraw, OnPreUIDraw) with its own positions, without
  hooking the class, is not seen, unless it is a moodle drawer.
- Methods of classes nested in a vanilla one (ModSelector.ModLoadOrderPanel) count only for the panel functions
  every element has.
- It cannot tell whether a lost hook matters in play: a fix of the game's own list (selection, sorting) is lost
  but has nothing to carry over; those are sized '-' where checked by hand.
- Library mods are counted once: their dependents that use them only through the library's API (Starlit's tooltip
  event, TchernoLib's AddTab, Moodle Framework) are flagged only when the call is in their own files.
- Mods that only load with a Java mod (ZombieBuddy, a jar, or a require= of one) are not read for UI: they cannot
  run beside ZeD without the Java loader's hand install, so they are 'Java or not testable'.
- Mods whose ZeD support file exists count as passing even when the support covers only part of them.
- No game was run: a loss here is "the code attaches to a screen ZeD hides"; the size is a guess from the
  surface and the amount of code.
