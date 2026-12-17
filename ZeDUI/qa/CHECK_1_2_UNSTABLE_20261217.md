# 1.2 on Unstable (Dec 17 2026, Build)

1.2 went up to the Unstable item (3824968485, unlisted) on Dec 17 from bridges-12 (tag v1.2-unstable, commit 723e42f26).
Change note: wt/v12 ZeDUI/workshop/changenote_unstable_1.2.txt. Release test on 1.2 (4K, -nosteam, 42.23): 15 of 16,
the one fail rt_sys's "wrong: nearbyLootKey", the script's, as on 1.1.4 and 1.1.5.

QA's Dec 14 faults (CHECK_v12_five_20261214.md), fixed on bridges-12:
1. Zone Crafting with the parts in crates: the logic goes to the mod in manual select with its slots filled (ZoneCrafting.lua).
2. Controller on the Craft card: the card's stops out of view stand at the view's edge in card order, so Down from
   Outputs reaches Output before Craft (CraftingCore.lua, CC.cardStopsInView).
3. L4D2 Zombie Siege background: turning a mod that ships media/ui/Title.png on or off says the menu's picture
   changes after a restart, with Quit to restart (ZeD_MainMenuMods.lua).

Found by the 1.2 release test and fixed:
- DrawTape: a list whose own drawText is hooked draws for real (rt_inventory's bracketed stack weight).
- The rows under the game's Debug row take its bug icon (also on stable, 2b01fcfcf; ships with the next 1.1.x).

Worth a look in the game: the three faults above, on the Unstable copy.
