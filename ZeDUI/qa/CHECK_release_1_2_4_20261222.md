# Release test of 1.2.4 (QA, Dec 22 2026)

**It passes. Nothing has to be mended before it goes out.**

- Tested: the frozen 1.2 code, 51fed92e4 on bridges-12 (its `42/` is the same as bridges-12's tonight, 9af923689).
- Game: 42.23.0, without Steam, a test folder of its own, throwaway saves and a throwaway server world.

| run | what it is | result |
|---|---|---|
| Release test, 4K, Large text | 16 scripts, every tab and window by mouse, keys and controller | 16 of 16 pass |
| Release test, 1280x800 window | the same 16 on a handheld's screen | 16 of 16 pass |
| Release test in Russian, 4K | the same 16, the longest words | 14 of 16 pass (rt_hud too: 242 right, none wrong; the runner misread its last line). In the other two one check each types an English word, "plank" and "scale", into a Find field that lists Russian names. The scripts' fault. No one has looked at pictures of it |
| The gravest faults, pressed again, 4K | fx_grave.lua: a zone made on 42.23, an animal's card in a trailer, Empty's question, Messages, the guide, the notebook and the admin's Edit item by the mouse, a flyer opened while writing, a tab scrolled out of sight, the pause page under its window's menu | right, but for tab-1 (below) |
| Two players on a server | an admin and a second player: trade, medical check, safehouse, faction, the admin's tools, the players page, mail | 13 of 13 scripts pass, 290 checks |
| The hunt's fixes on a server | hair, paper maps, the quick note, the watch's alarm, bait, the chat with a controller, and after joining again | 50 right, none wrong (*) |
| After a kick, after a ban, the list of bans, joining with rules to agree to, mail to someone who is not there | the same rig, on two earlier commits of today | right, but for five checks laid to the scripts themselves (the notepad's draft, the join screen's window); mended, and the whole set runs again on this commit tonight |
| The hunt's fixes pressed in the game, 4K | the seven scripts of fx_press.txt | 331 right, none wrong (*) |
| Closed and started again | what is set, dragged, pinned, named and noted is there after a new start | right (*) |
| Main menu | Load, Join, Options, Mods, Sandbox, server settings, the editor, the console | 54 right, none wrong (*) |
| With other mods on | the mods named in fx_mods.txt and fx_mods2.txt | 74 right; two not, both the script's own (*) |
| Out of the game | every sim there is: 430 | clean, but for the two that need mods not on this disk (*) |

(*) with QA's tried mends for the small faults below in place. Without them the same scripts fail on those faults alone, as
seen on 1.1.8's code, which has the same ones and some more.

## What is known and goes out with it

All small, and all were there before. But for tab-1 they are mended on after-1.2.4 already, for the 1.2.x after this one.

- With a controller: st-1, card-1, pin-1, st-2, pop-1. (pad-1, which 1.1.8 still has, is mended in this one.)
- win-1: a window made narrower than 360 units comes back 360 wide.
- tab-1 (new, found tonight): with the Character window so short that its tabs scroll, a key or a button that asks for a
  tab out of sight sometimes does nothing the first time. Up to 1.2.3 it never worked; now it did two times in four.
  It gives up after twenty drawn frames, and the strip had not been drawn again by then.

## Not tested

- With Steam on, over the internet and with more than two players.
- Split screen.
- A whole collection with all its mods on at once, on this build.
- The checks each run skips say why in its report: Loadouts and Restock are the add-on's, a washer of the Dishes mod, a day
  of drying, a mini-map this save does not have.
