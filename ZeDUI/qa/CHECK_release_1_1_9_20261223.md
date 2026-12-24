# Release test of 1.1.9 (QA, Dec 23 2026)

**It passes. Nothing has to be mended before it goes out.**

- Tested: d62df1b52 on main, the frozen stable code. If main moves before the send, its `42/` has to be the same as there.
- Game: 42.23.0, without Steam, a test folder of its own, throwaway saves and a throwaway server world.
- The first go was on 8318834a4. It passed too, but reading the changes turned up nine small faults, six of them seen in the
  game. Build mended all nine (punch 345), and everything below ran on the mended commit.

| run | what it is | result |
|---|---|---|
| Release test, 4K, Large text | 16 scripts, every tab and window by mouse, keys and controller | 16 of 16 pass, 1953 checks |
| Release test, 1280x800 window | the same 16 on a handheld's screen | 16 of 16 pass, 1955 checks |
| What reading 1.1.9 turned up | fx_leave.lua and fx_leave2.lua: Escape and Start over Options and Sandbox options, the quick actions, the restart note, Discard after an Apply, a very short list | 15 right. Six of them failed on 8318834a4 |
| Build's six presses | fx_start.lua and fx_five.lua: Start over changes not applied, the display question (Keep, Cancel, left alone 20 seconds), the five small calls, the map's cross after a trigger, Up from Bring it back on a popped-out oven | 36 right. On 1.1.8 eight of the five calls' checks fail, as they should |
| The corners of those presses | fx_corner.lua: Start at the restart note and at the display question, with the pause screen opened by the controller, and by the keyboard while a window holds the controller; Start in Sandbox options the second way; Escape with no Main menu key set. fx_again.lua: Options picked again at the main menu under both notes | 26 right, pressed after the send, on the same code |
| The Sandbox window from the Admin tab, on a server | mp_sbxpad.lua: a change, then Start and Escape | 7 right |
| The hunt's fixes pressed in the game, 4K | the eight scripts of fx_press.txt | 323 right, none wrong. The 15 small ones 1.1.8 went out with are gone |
| The newest ones | fx_next.txt: Escape with a mod's key changed, the map's cross with the mouse, a mod's settings kept while it is off | 15 right |
| Two players on a server | an admin and a second player: trade, medical check, safehouse, faction, the admin's tools, the players page, mail | 13 of 13 scripts pass, 290 checks |
| The server's cards, 1280x800 | mp_one.txt: tickets, admin, claims, rules and news, log, chat | 16 of 16 scripts pass, 228 checks |
| Closed and started again | what is set, dragged, pinned, named and noted is there after a new start | 53 right |
| Main menu | Load, Join, Options, Mods, Sandbox, server settings, the editor, the console | 71 right |
| Out of the game | every sim there is: 355 | clean, but for the two that need mods not on this disk |

By eye, on the pictures of these runs: role names read on a light window (role-1), the server's typing boxes show their last
line whole at 1280x800 (box-1), "1 player" and "Its one player becomes user" (words-1), the new cover on the Mods screen.

The change note says what the build does. Every line of it has a check above that
pressed it, but for two: the car's picture on a slow PC is checked out of the game only, and Draw On The Map's eraser was
pressed on 1.2.5, with that mod on.

## What is known and goes out with it

Both small, both there before (punch 346, for the version after):

- A Character or World window made very narrow in grid view, or with a tab open beside the list, still comes back wider.
- Lists side by side: a pick in the right list, one in the left, a press on the controller, back to the mouse: the right
  list's pick is gone.

## Not tested

- Start on a real controller. No script can press one, so a stand-in answers where the game asks its buttons; from there on
  it is the game's own road.
- With Steam on, over the internet and with more than two players. Split screen.
- After a kick, after a ban, joining with rules to agree to and mail to someone who is not there ran on 1.2.5 only
  (CHECK_release_1_2_5_20261223.md). The server's, the tickets', the mail's and the rules' files are the same in both, byte for byte.
- The checks each run skips say why in its report: most are for what 1.2 alone has, the rest for Loadouts, the Dishes mod, a
  day of drying and a mini-map this save does not have.
