# Part 11: after 1.1.8 and 1.2.4 went out (QA, Dec 22 2026)

Both are live, and what Steam hands out is the code that was tested. This part holds what the last runs found, and what
they proved in the released code or on bridges-12 at babbf56d3.

**One new fault that a player can meet, map-1. It is in both live versions and was there before the hunt.** Five small ones
beside it. The tried mends of map-1, short-1, role-1 and box-1 are in `tried_fixes_after_out.patch` (made on babbf56d3, six
files; `git apply --check` says all but TheShortcut.lua, which is 1.2's own, fit main too).

| id | grade | what a player sees | where | the mend in the patch |
|---|---|---|---|---|
| map-1 | B, both lines | **With the mouse alone, the unfolded map and a paper map being read show the controller's small cross in the middle.** With a mark in hand its picture stands in the middle and not at the pointer, though a click still puts it where he clicks. With Draw On The Map its eraser rubs in the middle: the marks under the pointer stay, and marks in the middle can go. On 1.2 the other map mods read the same middle for what lies under the pointer (ZeD_MapLayers.lua, ProjectALifeNPCs.lua) | MapsTab.lua `_focusedEl(win)`: it reads the stored focus and does not ask whether a controller is in use, and the unfolded map sets its focus on its own cursor. So `_gpCursorLive` is true, `renderToolCursor` leaves early and `ZeD.MapsTabExt.pointer(mp)` answers the middle | `_focusedEl` asks `Focus.liveElement(owner)`, which answers nil while no controller is in use; `_liveFocusId` goes through it. One new function, `Focus.padUsed(pn)` in FocusManager.lua, for the stick that moves the cross: the first push has to count as use |
| short-1 | C, 1.2 only | With the moodles at the bottom, The Shortcut's bar lies under the moodles | ModSupport/TheShortcut.lua `place()` puts the bar right above the belt, where the moodles' row stands | the bar goes one row up when `ZeD.Moodles.place()` is "bottom" |
| role-1 | C, both lines, staff on a server only | On a light window the role beside each player's name in the Admin tab, and in the list of roles, can hardly be read: "user" is white on light grey, "moderator" orange | ZeD_AdminCards.lua `F.roleColor` and the roles' list: the game's own role colors as they are | each color is moved to where it reads on this window, `ZeD.legible` at 4.5 to 1, its hue kept; worked out once per role and theme |
| box-1 | C, both lines | On a small screen the words in a server card's typing box are cut: in Rules and news every rule of two lines shows the second one cut through the middle, and the message of the day its third. A long ticket or answer loses its last line the same way | ZeD_TicketCards.lua `D.fieldH`, ZeD_CommunityCards.lua `P.fieldH`: the box is measured by the card's own font, which follows the UI scale, but it types in the nearest of four faces of fixed size (`ZeD.Text.entryFont`), the smallest 13 px. At 1280x800 a line is 17 px high and was counted as 12 | both measure by the face the box types in (`D.fieldFace`) |
| words-1 | D, both lines, staff only | "1 players" beside a role one player has, "Its 1 players become user." in the question before a role is deleted, "1 tickets shown." under the queue, and "A weight from 30 to 130." twice in one box (over the field and in it) in Check stats | UI_ZeD_Adm_NPlayers, UI_ZeD_Adm_DeleteRoleAsk, ZeD_StatsCards.lua:394 and 395 | none tried: a form for one, as other lines have (`...One`), in every language, and the range said once |
| rate-1 | C, both lines | In the seconds after a player agrees to a server's rules their own game asks for most of the ten commands the server takes in five seconds (once all ten, by the server's own log). What they press in that moment can get no answer, and after ten seconds it reads as failed | ZeD_TicketProto.lua GENERAL_N = 10, GENERAL_MS = 5000; ZeD_ServerCore.lua `general()` drops what is over it without an answer | none tried. Either a larger GENERAL_N, or the answer "wait" with the seconds, which the client already has words for |

## map-1 before and after

`fx_mapcursor.lua` (new) unfolds the map with the mouse, takes a skull in hand and puts the pointer at 691,441:

| | cross drawn | the tool stands at |
|---|---|---|
| 1.1.8 as sent | yes | 1382,735, the middle |
| 1.2.4 as sent | yes | 1382,735, the middle |
| with the mend | no | 691,441, the pointer |
| with the mend, the controller in use | yes | the cross |

With the mend Draw On The Map's eraser took 35 and 39 marks where it took none before, each sent to the server once. The
62 sims that load the map or the focus are clean with it. No sim for map-1 is in the patch: that is Build's, if wanted.

QA had called the eraser the script's own fault at first. It was not.

## Proved since both went out

- **1.1.8 as sent:** the gravest faults pressed once more, 21 of 21, and N18, 5 of 5. No Java error.
- **1.2.4 as sent, in Russian:** the release test is 16 of 16. Every tab of both windows was looked at too.
- **1.2.4 as sent, a new world with other mods (N16, N17):** starting one keeps the mods picked for it, Lifestyle's own code
  is there. N18 holds too: a mod's settings are kept while the mod is off.
- **babbf56d3:** key-1 (punch 340), tab-1, Escape asking before unsaved settings are dropped (339) and the new cover in the
  Mods screen (337) all hold in the game.
- **Twenty other mods together, with the mends of this part:** 70 of 70.
- **1.2.4 as sent, on a server:** after a kick, after a ban, the list of bans, joining with rules to agree to and mail to
  someone who is not there: all right, no error line on the server's console. **No fault of the mod's in it.** The
  one-player set (tickets, admin, claims, community, log, extras, the chat window) is all right too. Four of its
  scripts had to be brought up to date first (below), and those four passed on babbf56d3 with the mends of this part.
- **By eye:** about 340 pictures of the server's cards, at 1280x800. role-1, box-1 and words-1 come from them; the rest is
  right.

## For the sims: pz_tostring.lua

In the game, `tostring` of a table answers its whole contents. In the sims it answers a short address, so a table used as
a key by its `tostring` passes there and fails, or crawls, in the game. `pz_tostring.lua` gives a sim the game's kind; load
it first. All 430 sims were run with it on 1.2.4: 427 clean, two need mods not on this disk and admin_cards had a stand-in
to mend.

## QA's own scripts, mended with this part

- mp_srvtab.lua, mp_tickets.lua, mp_admin.lua, mp_claims.lua: written in November, before the Server tab's cards, the note
  for an admin message and the Steam ID's own ban. They failed on what had changed since.
- rt_inventory.lua, rt_system.lua: they typed an English word into a Find field that lists names in the game's language.
- zedqa_run.ps1: a read of the log while the game was writing could cut the next line, so a script that had passed was
  called a failure. It reads by bytes now and waits for what is still to come.
  The runner's own tests: 155 checks, all right.
- zedqa_b8_mp_bans.lua, zedqa_b8_mp_bob_join_gate.lua: one asked before the server had looked, one was the eleventh command
  in five seconds.
- New: fx_mapcursor.lua (map-1), fx_next.lua (punch 339 and 340), fx_offmods.lua (N18), fx_look.lua (a picture of every
  tab, for the eye). Lists: fx_next.txt, fx_look.txt.
