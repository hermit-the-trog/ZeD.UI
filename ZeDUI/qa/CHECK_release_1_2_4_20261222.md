# Release test of 1.2.4 (QA, Dec 22 2026)

**It passes. Nothing has to be mended before it goes out.** (It is out since 22:19, tag v1.2.4-unstable; its `42/` is the tested one.)

- Tested: the frozen 1.2 code, 51fed92e4 on bridges-12 (its `42/` is the same as bridges-12's tonight, 9af923689).
- Game: 42.23.0, without Steam, a test folder of its own, throwaway saves and a throwaway server world.

| run | what it is | result |
|---|---|---|
| Release test, 4K, Large text | 16 scripts, every tab and window by mouse, keys and controller | 16 of 16 pass |
| Release test, 1280x800 window | the same 16 on a handheld's screen | 16 of 16 pass |
| Release test in Russian, 4K | the same 16, the longest words | 16 of 16 pass (13 at once; the other three were the scripts' and the runner's own: two typed an English word into a Find field that lists Russian names, and the runner misread one last line. Mended, they pass on the same code). Every tab was looked at in Russian too: no word cut short that has room, none over another |
| The gravest faults, pressed again, 4K | fx_grave.lua: a zone made on 42.23, an animal's card in a trailer, Empty's question, Messages, the guide, the notebook and the admin's Edit item by the mouse, a flyer opened while writing, a tab scrolled out of sight, the pause page under its window's menu | right, but for tab-1 (below) |
| Two players on a server | an admin and a second player: trade, medical check, safehouse, faction, the admin's tools, the players page, mail | 13 of 13 scripts pass, 290 checks |
| The hunt's fixes on a server | hair, paper maps, the quick note, the watch's alarm, bait, the chat with a controller, and after joining again | 50 right, none wrong (*) |
| After a kick, after a ban, the list of bans, joining with rules to agree to, mail to someone who is not there | the same rig, on this commit | all right, and no error line on the server's console. Two scripts had a mistake of their own in the first go (an unban typed before the server had looked, an eleventh command in five seconds); mended, they pass on the same code |
| The hunt's fixes pressed in the game, 4K | the seven scripts of fx_press.txt | 331 right, none wrong (*) |
| Closed and started again | what is set, dragged, pinned, named and noted is there after a new start | right (*) |
| Main menu | Load, Join, Options, Mods, Sandbox, server settings, the editor, the console | 53 right; N5 fails (key-1, below: Options left with a mod's key changed asks nothing) (*) |
| With other mods on | the mods named in fx_mods.txt and fx_mods2.txt | 74 right; two not: the eraser on a paper map, laid to the script at first and in truth map-1 (below) (*) |
| Out of the game | every sim there is: 430 | clean, but for the two that need mods not on this disk (*) |

(*) with QA's tried mends for the small faults below in place. Without them the same scripts fail on those faults alone, as
seen on 1.1.8's code, which has the same ones and some more.

## What is known and goes out with it

All small. But for key-1 and tab-1 all were there before. All but map-1, role-1 and box-1 are mended on bridges-12 already, for the 1.2.x after this one.

- With a controller: st-1, card-1, pin-1, st-2, pop-1. (pad-1, which 1.1.8 still has, is mended in this one.)
- key-1, found after it went out, and new in this version (1.2.3 still asked): a mod's key changed in Options, ZeD's own
  Nearby loot among them, and left without Apply goes back with no "Discard changes?" and is not marked as changed. Apply
  works and nothing saved is lost. Mended on bridges-12 (babbf56d3, punch 340). The mend of c34-B5 names the key's row by its tostring, and the game's Lua writes a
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
- tab-1 (new, found tonight): with the Character window so short that its tabs scroll, another mod or a script that asks for
  a tab out of sight can get nothing. Mended on bridges-12 (babbf56d3). The strip's last draw is played again for up to a quarter of a second, and the asking
  gives up after twenty frames. A key, a click or a controller's button always works: any press draws the strip at once.

## Not tested

- With Steam on, over the internet and with more than two players.
- Split screen.
- A whole collection with all its mods on at once, on this build.
- The checks each run skips say why in its report: Loadouts and Restock are the add-on's, a washer of the Dishes mod, a day
  of drying, a mini-map this save does not have.
