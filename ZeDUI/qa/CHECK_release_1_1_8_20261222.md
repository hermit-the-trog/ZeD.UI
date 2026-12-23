# Release test of 1.1.8 (QA, Dec 22 2026)

**It passes. Nothing has to be mended before it goes out.** (It is out since 21:27, tag v1.1.8; its `42/` is the tested one.)

- Tested: the frozen stable code, 753c59983 (its `42/` is the same as b25d97a14's and as main's today).
- Game: 42.23.0, without Steam, a test folder of its own, throwaway saves and a throwaway server world.

| run | what it is | result |
|---|---|---|
| Release test, 4K, Large text | 16 scripts, every tab and window by mouse, keys and controller | 15 of 16 pass. rt_windows fails on pad-1 alone (below) |
| Release test, 1280x800 window | the same 16 on a handheld's screen | 15 of 16 pass. rt_windows fails on pad-1 alone, as at 4K |
| Two players on a server | an admin and a second player: trade, medical check, safehouse, faction, the admin's tools, the players page, mail | 13 scripts. 10 pass at once; the trade's and the medical check's had two mistakes of their own (they looked for the goods before the server had sent them, and stepped back to the wrong square), and pass once mended, on the same code |
| After a kick, after a ban, the list of bans, joining with rules to agree to, mail to someone who is not there | the same rig | run on 1.2 only, whose files of these screens are the same, byte for byte: all right once the scripts' own mistakes were mended (CHECK_release_1_2_4_20261222.md) |
| The hunt's fixes pressed in the game, 4K | the seven scripts of fx_press.txt | 282 right, 17 not: 2 were the script's own, 15 are the small known ones below |
| The gravest faults, pressed again, 4K | fx_grave.lua (new), fx_cards.lua, fx_maps.lua | a zone made on 42.23, an animal's card in a trailer, Empty's question, Messages, the guide and the notebook by the mouse, a flyer opened while writing, the pause page under its window's menu: right. Two of the scripts' own mistakes in the row above are mended, and the two checks pass. One check of the new script pressed Back, which leaves a notebook as it was, where it meant Done; put right and run once more on this commit after it went out: 21 of 21, with a mod's settings kept while the mod is off (N18), 5 of 5 |
| Closed and started again | what is set, dragged, pinned, named and noted is there after a new start | right, but for win-1 (below) |
| Main menu | Load, Join, Options, Mods, Sandbox, server settings, the editor, the console | right, but for five small ones (below) |
| Out of the game | every sim there is, with the tried fixes: 429 | clean, but for the two that need mods not on this disk |

## What is known and goes out with it

All small, and but for key-1 all were there before. All but map-1, role-1 and box-1 are mended on main already, for the 1.1.x after this one.

- With a controller: pad-1 (Up in a scrolled Skills or Equipment tab goes to the tab's heading and not to the row above),
  st-1, card-1, pin-1, st-2, pop-1.
- key-1, found after it went out, and new in this version (1.1.7 still asked): a mod's key changed in Options, ZeD's own
  Nearby loot among them, and left without Apply goes back with no "Discard changes?" and is not marked as changed. Apply
  works and nothing saved is lost. Mended on main (91f16dcf2, punch 340). The mend of c34-B5 names the key's row by its tostring, and the game's Lua writes a
  table's contents out there, so the name changes with the key. The sims could not see it:
  plain Lua gives an address there.
- map-1, found after it went out, there before the hunt too: with the mouse alone the unfolded map, and a paper map being
  read, show the controller's small cross in the middle. A mark in hand is shown there and not at the pointer (it still
  goes down where he clicks), and with Draw On The Map its eraser rubs there and not under the pointer. Tried mend:
  bughunt_20261222/after_both_went_out.md.
- role-1, found after it went out, there before the hunt too, staff on a server only: on a light window the role beside a
  player's name in the Admin tab can hardly be read ("user" is white, "moderator" orange). Tried mend: the same file.
- box-1, the same: on a small screen the words in a server card's typing box are cut (Rules and news, a long ticket). Tried
  mend: the same file.
- win-1: a window made narrower than 360 units comes back 360 wide.
- craft1-7, lists-1, lists-6, maps3-1, cards-2, cards-4, hud1-2, menus-2, animals1-2, animals1-3, animals2-2, and at the main menu
  menu1-3, menu1-4, menu2-1, menu2-2, menu2-6.

On the server's own console two errors of the game's: a renamed faction that is disbanded, and a safehouse an admin released
("chat ... tried to delete but it's not exists"). ZeD sends what the game's own window sends there, and nothing shows on
either player's screen.

## Not tested

- With Steam on, over the internet and with more than two players.
- Split screen.
- Another language than English on this line (1.2 has a run in Russian, all of it right; the words are the same files but for 1.2's own).
- The checks each run skips say why in its report: Loadouts and Restock are the add-on's, a washer of the Dishes mod, a day
  of drying, a mini-map this save does not have.
