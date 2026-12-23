# Release test of 1.1.8 (QA, Dec 22 2026)

**It passes. Nothing has to be mended before it goes out.**

- Tested: the frozen stable code, 753c59983 (its `42/` is the same as b25d97a14's and as main's today).
- Game: 42.23.0, without Steam, a test folder of its own, throwaway saves and a throwaway server world.

| run | what it is | result |
|---|---|---|
| Release test, 4K, Large text | 16 scripts, every tab and window by mouse, keys and controller | 15 of 16 pass. rt_windows fails on pad-1 alone (below) |
| Release test, 1280x800 window | the same 16 on a handheld's screen | 15 of 16 pass. rt_windows fails on pad-1 alone, as at 4K |
| Two players on a server | an admin and a second player: trade, medical check, safehouse, faction, the admin's tools, the players page, mail | 13 scripts. 10 pass at once; the trade's and the medical check's had two mistakes of their own (they looked for the goods before the server had sent them, and stepped back to the wrong square), and pass once mended, on the same code |
| After a kick, after a ban, the list of bans, joining with rules to agree to, mail to someone who is not there | the same rig | run on 1.2 only, whose files of these screens are the same, byte for byte: right, but for five checks laid to the scripts themselves; mended, and run again tonight (CHECK_release_1_2_4_20261222.md) |
| The hunt's fixes pressed in the game, 4K | the seven scripts of fx_press.txt | 282 right, 17 not: 2 were the script's own, 15 are the small known ones below |
| The gravest faults, pressed again, 4K | fx_grave.lua (new), fx_cards.lua, fx_maps.lua | a zone made on 42.23, an animal's card in a trailer, Empty's question, Messages, the guide and the notebook by the mouse, a flyer opened while writing, the pause page under its window's menu: right. Two of the scripts' own mistakes in the row above are mended, and the two checks pass. One check of the new script pressed Back, which leaves a notebook as it was, where it meant Done; it is pressed again with 1.2's run, on the same file |
| Closed and started again | what is set, dragged, pinned, named and noted is there after a new start | right, but for win-1 (below) |
| Main menu | Load, Join, Options, Mods, Sandbox, server settings, the editor, the console | right, but for five small ones (below) |
| Out of the game | every sim there is, with the tried fixes: 429 | clean, but for the two that need mods not on this disk |

## What is known and goes out with it

All small, and all were there before. They are mended on after-1.1.8 already, for the 1.1.x after this one.

- With a controller: pad-1 (Up in a scrolled Skills or Equipment tab goes to the tab's heading and not to the row above),
  st-1, card-1, pin-1, st-2, pop-1.
- win-1: a window made narrower than 360 units comes back 360 wide.
- craft1-7, lists-1, lists-6, maps3-1, cards-2, cards-4, hud1-2, menus-2, animals1-2, animals1-3, animals2-2, and at the main menu
  menu1-3, menu1-4, menu2-1, menu2-2, menu2-6.

On the server's own console two errors of the game's: a renamed faction that is disbanded, and a safehouse an admin released
("chat ... tried to delete but it's not exists"). ZeD sends what the game's own window sends there, and nothing shows on
either player's screen.

## Not tested

- With Steam on, over the internet and with more than two players.
- Split screen.
- Another language than English on this line (1.2 has a run in Russian; the words are the same files but for 1.2's own).
- The checks each run skips say why in its report: Loadouts and Restock are the add-on's, a washer of the Dishes mod, a day
  of drying, a mini-map this save does not have.
