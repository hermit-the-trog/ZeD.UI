# ZeD-GUI: STATE

One page. What is true right now. Rewritten at every closeout, never appended to. Last rewritten Nov 30 2026 and brought
up to date Dec 23 2026 by the docs session, which Hermit made the Overseer that day (`NEXT_SESSION_HANDOFF.md`, "How to
work"), from the repo (git log, tags, `42/mod.info`, the Workshop texts, the QA reports) and the project memory. Lines
marked [check] could not be confirmed from those sources.

History lives in the change notes (`ZeDUI/workshop/tester_changenote_<version>.txt`), `ZeDUI/PUNCH_LIST.md`,
`ZeDUI/tools/qa/FEATURE_MAP.md`, the audits in `ZeDUI/qa/audits/`, `docs/handoffs/` and `docs/archive/PROJECT_STATE.md`
(through S122).

**Version:** stable 1.1.9 (tag `v1.1.9` on 9c7757471) and Unstable 1.2.5 (tag `v1.2.5-unstable` on c99174cd5, on
`bridges-12`), both sent Dec 23 2026 at 15:29. Since Dec 17 the two lines go up in pairs: stable carries the bug fixes
as 1.1.x, Unstable carries 1.2. Both items are public. 1.0.0 was released Nov 30 2026 (tag `v1.0.0`, 860aabec1).
`42/mod.info` reads `modversion=1.2` and `name=ZeD-GUI` on main, even at the 1.1.x tags; the send tools stamp the
version into the copy that goes to Steam, and the corkboard's heading reads it from there. From Dec 8 the corkboard note
is updated before every upload (Hermit; step 1 of "How a build goes to the Workshop" in DEVELOPING.md). Stable's note
has BUG FIXES on top; 1.2's reads BUILT FOR THE BIGGEST MOD LISTS.
**Hermit said on Dec 9 that he was stepping away; on Dec 10 he was back directing 1.1 and set 1.2's plan.**
**Live on the Workshop** (Steam's public record of every item read Dec 23 2026 at 15:35, after 1.1.9 and 1.2.5 went up:
all public, each page the saved one but for Dishes', whose saved page is ahead for its next version):
- ZeD-GUI - UI Overhaul (Hermit's title; set Dec 17 by Build on his word, a9a0c00f2): the stable item, 3848838351,
  public, 1.1.9 (sent Dec 23 15:29; checked on Steam after: public, the page reads Version 1.1.9), 219 subscribers on
  Dec 23. https://steamcommunity.com/sharedfiles/filedetails/?id=3848838351. README links here. Hermit retitled it on
  Steam on Dec 4 (it was ZeD-GUI [STABLE] [v1.0.17]); `send_stable.py` doesn't send a title, so his stays. Its page is
  `ZeDUI/workshop/description_1.0_v4.bbcode`, with Hermit's support block at the top (Build 42.23: Yes since Dec 14,
  8839b77ef), an Add-ons row and links to the three collections. The Add-ons row has five linked covers on one line
  since Dec 10, Loadouts, Multi-Slot, Quick Loot, Casualties Undead and Dishes, each made at 118 px from its original
  (`img/README.md`). The page's text went up last on Dec 22 at 19:36, on Hermit's word that both versions are public:
  the License paragraph now names ZeD-GUI [UNSTABLE] beside it as the only places the mod is published (3a4a70f4f).
  Steam holds 7,921 bytes since; the tools allow 7,940.
- ZeD-GUI [UNSTABLE] [v1.2.5]: item 3824968485, public since 1.2 went up on Dec 17 (Hermit: "Keep it public"), 1.2.5
  since Dec 23 15:29 (checked on Steam after: public, the page reads Version 1.2.5), 469 subscribers on Dec 23. It was
  Unlisted from Dec 4 to Dec 17. Its cover is the new one with UNSTABLE on a red strip (under Next); up to 1.2.3 it had
  the 1993 one with the UNSTABLE tape (`ZeDUI/workshop/thumbnail/unstable_cover.py`, bcee2bbc5). Its page is short
  (`ZeDUI/workshop/unstable_1.0.bbcode`). Players can subscribe to both but turn on only one in a playthrough. From Dec
  5 to Dec 9 every stable build also went to Unstable under the same number, so that Unstable was never behind stable
  (Hermit: "I want to keep unstable either the same or ahead"). From 1.0.25 to Dec 17 only stable went up; since 1.2,
  Unstable is the 1.2 line and goes up with each 1.1.x. The page still called itself unlisted; since Dec 22 at 19:41 it
  says that both versions are public (3a4a70f4f on main, 7afa9dba1 on `bridges-12`; seen on Steam).
- ZeD-GUI: Loadouts 1.0.1: item 3848812318, public, sent by Build Dec 11 at 19:54 on Hermit's own go (tag v1.0.1 on
  f2b2f1e): the red ZeD disk with a list mark as its icon (was the gray clipboard), the page with Hermit's Dec 8 reviewed
  text, Build 42.23 at Yes (Dec 14, 27f0071) and the More add-ons row with Casualties. Its own folder, `Zomboid/mods/ZeD-Loadouts`;
  public repository https://github.com/hermit-the-trog/ZeD-Loadouts, branch master.
- ZeD-GUI: Multi-Slot 1.0.0: item 3841153250, [BETA] dropped; Build 42.23 at Yes since Dec 14 (b37ef7c). Public repository
  https://github.com/hermit-the-trog/ZeD-MultiSlot, branch master, tag v1.0.0. New gallery Dec 8 about 12:10 on
  Hermit's "Yep, put them up.": seven pictures lead (01_drag.gif to 05_bag.gif, 06_full_screen.jpg, 07_setup.jpg,
  in file-name order). The old five were deleted the same day on Hermit's "Remove the old file"; 7 on the public
  page, checked Dec 8.
- ZeD-GUI: Quick Loot 0.2.2: item 3852772195, public since Dec 7 2026 (night), mod id ZeDQuickLoot, tags Build 42,
  Interface and QoL. Its own folder, `Zomboid/mods/ZeD-QuickLoot` (branch `quick-loot`, no remote yet). Its page's Version
  line reads 0.2 on purpose: the add-on pages give the first two numbers only.
  Its linked cover is in the stable page's Add-ons row since Dec 7 at 22:37. Its page has the rating GIF since Dec 8
  (`ZeDUI/workshop/description_img/addons/quickloot_subscribe.gif`, after the first paragraph like the other add-ons;
  page source `workshop/description.bbcode` in its folder, commit d6ae228; 2,591 bytes, checked on Steam).
- ZeD-GUI: Casualties Undead 0.4.0: item 3853741437, public since Dec 9 2026, mod id ZeDCasualtiesUndead. Needs
  ZeD-GUI (3848838351) and Casualties Undead (3805748433). Its own folder, `Zomboid/mods/ZeD-Casualties` (branch
  `casualties-addon`, 9afdb0b; https://github.com/hermit-the-trog/ZeD-Casualties; no tag yet). 0.3.0 went up
  Dec 10: every one of their medical games in pixel art, and their own windows in ZeD's look. 0.4.0
  went up Dec 11 at 09:33: lost limbs on the body figure, their moodles in ZeD's column and a bandage's remaining
  time on its card. ZeD-GUI 1.2 needs it (without it, players see their Health page twice). Its cover is in the stable page's Add-ons row
  and the add-on pages' More add-ons rows since Dec 10 (`img/casualties.png`).
**Game: 42.23 is Stable since Dec 14 2026, 06:41 PST** (TIS, "Build 42.23 Released"). Players on the default branch now
get it, and there is no 42.22 branch to go back to (TIS took the older ones down for security). The released build is
Steam build 27379912 (game build bda9fe80f6), on this PC since Dec 14. 1.1.4's release test ran on it at 4K that morning: 16 of 17
(below). On Hermit's go the stable, Loadouts and Multi-Slot pages now read "Build 42.23: Yes", with the 42.22 and RC
entries gone (Dec 14, checked on Steam). By Dec 17 the stable title had no build in it, and Unstable
(1.2, Dec 17) reads "Build 42.22: Yes | Build 42.23: Yes"; the Dec 14 drafts for both (shared notes,
`pages_4223_wording_20261214.md`) were not sent. Unstable's "Build 42.22: Yes" came off on Hermit's
"Take it off" (Dec 17, page text only, bridges-12 73d25a70f; checked on Steam). The Unstable item is public since 1.2 (seen
Dec 17: Steam lists it and it shows in Workshop searches); Hermit: "Keep it public", so its page went with visibility
Public. Since Dec 22 every send tool sends it as Public, and main and bridges-12 hold the same saved copy of both pages,
taken from Steam's live text, with "Build 42.23: Yes" (5b52ccc68 on main,
d3d2db0bc on bridges-12; both pages changed and went up again that evening, 3a4a70f4f and 7afa9dba1).
The history before the release:
Build 42.22.2 (3d39148846) and the 42.23 Pre-Release. Steam moved the Pre-Release to 42.23 RC3 on Dec 9
at 18:24; RC3 broke the main menu and every save load with ZeD on until punch 308, and 1.0.25 was tested on RC3 (QA
tested on RC2 from Dec 4, 5cc3304f4, and checked 42.22.2 on Dec 3). RC4 (07fd1381b1) reached this PC on Dec 10 at
09:45; TIS's notes (Dec 10): a sound cut-out fix and "More updates to mod_storage". TIS's "Prepping for 42.23 Stable" (Steam news, Dec 11 12:18 PST;
Hermit pasted it): Stable "likely early next week", before their Christmas break; mod makers should check on RC4
this weekend; legacy41 leaves the public betas the same day. Sent to Build the same evening.
QA's 310 to 312 checks for 1.1.1 ran on RC4, and so did the Dec 11 picture shoots, with no call refused. RC4 does log a
notice for each old file call ZeD makes ("use getModStorage() instead"): only a notice, the calls still work; ZeD had 73
in 32 files by Build's count. Build's call (Dec 11): nothing needed for Stable's first day, since on 42.23 these calls
already use mod_storage and nothing is refused. They were moved with punch 314, in 1.1.5 and 1.2 (Dec 17).
`versionMin=42.17.0`. What 42.23 changes for mods is below.
- The three collections, all public since Dec 4 2026 on Hermit's go: ZeD-GUI Supported Mods (3850910391, 52 items since
  Dec 10: every mod with a ZeD ModSupport file plus the libraries they need; PZ Optimization 3805285544 is left out, as
  Steam hides it), ZeD-GUI and add-ons (3850913080, 7 items since Dec 10: ZeD-GUI, Loadouts, Multi-Slot, Quick Loot,
  Casualties Undead's add-on, Casualties Undead and Dishes) and Tested with ZeD-GUI (3850914061, 820 mods that load with no errors in the Nov 28
  top-1,000 sweep). Their lists are in `ZeDUI/workshop/collection/` (untracked) and their covers in
  `ZeDUI/workshop/thumbnail/collections/`.
**Last code change on main:** Dec 23 2026 at 19:54, punch 348 (6e2c044d4), for the next pair; the last change that is
live is punch 345 (0480681b4), in 1.1.9. 1.2's code is on the branch `bridges-12` (worktree `Zomboid/wt/v12`), not on
main yet; its last change is of the same minute (b940d03b9), and the last that is live there is punch 345 too
(9ca53c2e4), in 1.2.5. Code for the next pair waits on both lines: punches 346 to 350 (next section). The branch and its
tags are on GitHub since Dec 22, 19:30 (Hermit: "Yes, you can put both on GitHub.").

## Stable 1.1.9 and Unstable 1.2.5, Dec 23

Hermit gave his go for both on Dec 23 at 14:09, to Build: "Send both to Steam once QA has repeated those parts." (At
09:10 he had said "Yes, get them ready".) QA gave its word on each at 15:28, and Build sent both right after. Checked on
Steam: both public, with the right title, version and change note. What players download is the code QA tested: every
file the same but for the version and page link in `mod.info` (fetched from Steam at 15:33; staging leaves out tools and
old art, and adds the license).

Stable 1.1.9 went up at 15:29. Tag `v1.1.9` on 9c7757471, its code d62df1b52's; change note
`ZeDUI/workshop/changenote_1.1.9.txt`. QA's release test (`ZeDUI/qa/CHECK_release_1_1_9_20261223.md`): 16 of 16 at 4K
and at 1280x800. Unstable 1.2.5 went up right after it. Tag `v1.2.5-unstable` on c99174cd5; change note
`changenote_unstable_1.2.5.txt` on `bridges-12`. QA's release test (`ZeDUI/qa/CHECK_release_1_2_5_20261223.md`, on
main): 16 of 16 at 4K, at 1280x800 and in Russian.

The test had passed at 4K that morning on the builds before them too (8318834a4 and f5b409a6b). Reading the changes, QA
then found nine small faults (leave-1 to leave-7, ctl-1 and rest-1). Build mended all nine (punch 345), and the whole
test ran again on the mended builds. QA has pressed seven of the nine in the game, and those are gone. The other two,
leave-4 and leave-5, are rare cases in Options that ended on the wrong screen: after an Apply that another mod's error
had stopped, Back went to the game and not to the pause screen, and with a new key for the Main menu, Escape and Apply
ended on the pause screen and not in the game. Before the send they were tried in sims and read, not pressed. QA pressed
both that evening, and they are right (below).

One thing was not as Hermit had asked: QA's word came before it had repeated every part Build mended. Besides leave-4
and leave-5 there were five more rare cases of 345, which Build's second read had added. Build's list of them, sent that
morning, reached QA only after its word, and QA told Build at 15:29, as the send ran, that it had not pressed them.
Build read that at 15:39, after the send, and told Hermit at 15:40. It had pressed two of the five itself that morning,
on both builds. QA pressed all five after the send, on the same code, and they are right on both (26 checks on each and
13 with The Shortcut on; b70e401d1 has the scripts, `fx_corner.lua`, `fx_again.lua` and `fx_shortcut.lua`). They are:
Start at the note that asks for a restart, and Start in Sandbox options when Escape had opened the pause screen (Build's
two); Options picked again at the main menu while that note or the question about the new display settings is up; Escape
with no key set for the Main menu; and, on 1.2.5, The Shortcut's bar in three rare cases (a place kept from 1.2.4 with a
bigger bar, two settings changed while paused, a bar taller than the screen). Build's lesson from it: wait for QA's own
list of what it pressed, not only for its word.

What else QA pressed on the two, all of it right. On both: Start on a controller with a change not applied, in Options
and in Sandbox options (there from the Admin tab on a server too) and when the display was changed; Escape with a mod's
changed key in Options; the map's cross, gone once the mouse is in use and back when a trigger zooms; Up from the Craft
tab's button "Bring it back"; the five changes of 343; the fixes of the bug hunt once more, 323 checks on 1.1.9 and 352
on 1.2.5 (15 of them found small known faults in 1.1.8); the main menu's windows; the game closed and started again; two
players on a server, 290 checks each; the server's cards at 1280x800, 228 each. In the pictures role names read on a
light window, the typing boxes show their last line, "1 player" and "1 ticket shown" are right and a weight's range
stands once. On 1.2.5 alone: a second player kicked, banned, muted and asked to agree to the server's rules (the server
files behind these are the same in both), nineteen other mods on at once (70 checks) and Neat Crafting, which can't be
on with those, in a run of its own (6 checks).

The simulations pass: 354 of 355 on main and 430 of 431 on `bridges-12`; the one left needs Wounds Overhaul's files. In
QA's own run Summer Car's could not run either, since that mod was not there.

Not tried: Start on a real controller (one is plugged into this PC, but no script can press it; QA's stand-in,
`ZeDUI/tools/qa/fx_pad.lua`, answers the game in its place, so it still has to be tried by hand), Steam on, play over
the internet, more than two players, split screen and, on 1.2.5, a whole collection.

What had not been pressed by the time of the send, QA pressed that evening on both builds, on the code that is live (the
scripts are in db29b7c61; the results are the last rows of the table in each of the two release papers, from "What
nobody had pressed, the pause screen" on; the three faults stand under "What the pressing after the send turned up"). At
the pause screen (`fx_left.lua`): Back after an Apply that failed (345's leave-4); Escape and Apply with a new key for
the Main menu, with real keys (leave-5); B and the close box at the note that asks for a restart; Discard after an Apply
for two of the volumes and the rain speed; Escape (with the real key) and Start while a key is being set and a way back
still held when the window opens again (339 and 344); a switch and a slider of ZeD setup, with Escape and with Start
(339); Apply at the question in Sandbox options (342). But for the two parts named, those presses went through the
game's own calls and QA's stand-in controller. At the main menu (`fm_left.lua`): B, the close box, Escape and the menu
bar at the same note. The new cover of ZeD-GUI and of Picks, on the game's own Mods screen and on ZeD's, at 4K and at
1280x800 (337, `fm_cover.lua`; the four posters in the two downloads are one and the same file). A held with Draw On The
Map's eraser after the mouse was moved, on the world map and on a paper one (344), and the car's picture on a slow PC
(336). With two players on a server, the limit of 20 commands in five seconds (341, `mp_left.txt`): a new player with
four letters waiting in his Outbox, who sends a ticket at once, has his game send 14 in the five seconds after he agrees
to the rules, so the old limit of ten dropped some. The twelve wordings of 335, read in the language files. On 1.2.5
alone, thirteen of the faults of the lists at rest (336, `fx_rest.lua`), with Immersive Searching, Loot Tracker, Has
Been Read and Multi-Slot on; with those mends taken out again, twelve of the thirteen fail, as they should.

All of it is right but for three small faults. Each is older than these builds, and none calls for a new send. QA found
the cause of each and tried a mend for the first two in its own copy of 1.1.9. Build mended all three the same evening,
as punches 348 to 350, for the next pair:
- Sandbox options in a running game, with a controller: the question "Apply 1 change to this save?" comes with no mark
  on it, and the next A changes the setting back. Down to Apply works, and so does the mouse. It has been so since the
  window was made.
- A black line one dot wide at the right edge of some tabs, seen on ZeD's Mods screen beside Options, Sandbox, Conflicts
  and Files. 1.1.8 has it too. Other windows draw the same tab and were not looked at for it.
- On a server the staff's Log card says "1 commands dropped so far": the first line for a player always says 1.

Left out on purpose: hud1-3 (the speed strip in split view, which waits for the split view add-on); menu2-8 (the
Homepage link of Picks, which the send tool writes: in each download of Dec 23 it opens the page of the item it came
with); and, of the lists at rest, press-2 (the right button held to aim: the game asks for the real button), rows-2 (a
wash of color that no script can read back), rows-3 (a row that breaks, which the sim has) and of press-7 the count in a
list's heading after a move, whose words the script cannot read. In the game rows-1 passes with its mend taken out too,
so its proof is still the sim's.

Two small faults from before went out with both (punch 346): a window made very narrow comes back wider in grid view or
with a tab open beside the list, and with lists side by side a pick in the right one can be lost after a press on the
controller. Build mended both that day, with what stood beside them (346), and went through what was left of QA's hunt
id by id (347). The three faults of QA's evening run followed as 348 to 350, with the small ones that second reads found
beside them. All five have been on GitHub on both lines since that evening: main and the stable line's branch
`punch-nov30` at d61fb9593, `bridges-12` at cdc89774f. By Build's report of 20:02 the sims pass on both lines, but for
one that needs a mod this PC does not hold, and Build has seen right in the game what two scripts of its own cover of
346, 348 and 349 (`look_width.lua` and `look_edges.lua`, on `bridges-12`); the rest of those three, most of 347 and all
of 350, which needs a server, it has not. QA has not tested any of it.

Docs had both notes and their short versions read line by line against the code on Dec 23, and Build mended what said
more than the builds do (d62df1b52 and c99174cd5). Build told Hermit at 11:05, before his go, what had changed in the
notes he had seen that morning, and that the corkboard's lines stay as they were: stable's have BUG FIXES on top
already, and 1.2's say what 1.2 is. Build posted the short versions (`comment_1.1.9.txt`, `comment_unstable_1.2.5.txt`)
under the pages at 16:07 and 16:08, in the Steam app, once Hermit was at the computer ("Yes, I'm here"), and read both
back on the public pages word for word.

1.1.9 has punches 335 to 345; 1.2.5 has 337 to 345, since 1.2.4 had 335 and 336 already (both are in the next section).
- 337: the new cover on the game's Mods screen (under Next).
- 338: six small faults QA found by pressing, five of them the controller's.
- 339, 342 and 344: in a running game Options and Sandbox options ask before changes are lost, at Escape (339 and 342)
  and at Start on a controller (344). 344 is what Build's review of everything since 1.1.8 and 1.2.4 found.
- 340: Options asks again about a mod's changed key, and on 1.2 a mod or a script that asks for a tab out of sight gets
  it (tab-1). QA ran all 430 sims on 1.2.4 with the game's kind of tostring, and none showed a second place with the
  mistake behind 340 (a table's tostring used as its name).
- 341: QA's part 11 (in the next section), six faults on 1.2 and five on stable.
- 343: the changes from QA's six small calls. Hermit said yes to all six on Dec 23 at 09:09 ("Yes, all six"), and Build
  made the five changes that morning (on main 2284fc29d, with the right-click menu mended twice more in 3f48dcdc8 and
  8318834a4): a filter stays only on the crate it was set on (c08-B3); Open window and Close window, which can never be
  pressed, leave the car part card (c13-B4); First Aid 10 opens the infection odds page (c29-B3); the World window keeps
  opening on Loot, and the saved tab that nothing uses goes (c43-B4); the right-click menu no longer sorts "Treat
  Problem" with Eat (c04-B4). The sixth needs no change: This Is Your Life's journal keeps setting normal speed when it
  closes, as the game's own guide does (c48-B7). His answers are in `ZeDUI/qa/CHECK_bughunt_20261222.md`, "Hermit's
  answers on the six small calls" (590e929ac).
- 345: the nine faults of QA's own reading and what a second read of their mends found. The gravest, leave-1, was in
  1.1.8 and 1.2.4 too: a quick action set on the D-pad wheel after Options was left with Escape or Start was gone at the
  next pause. rest-1, The Shortcut's bar, is of 1.2 alone.

## Stable 1.1.8 and Unstable 1.2.4, Dec 22

Hermit gave his go for both on Dec 22: "Both go up as soon as the tests pass." (Build's 62c1bf7ca on main, 063a8a02c on
`bridges-12`.) Build sent each right after QA's pass. Checked on Steam: both public, the right version, the change note
as written and the new cover (under Next). What players download is the code QA tested: every file the same but for the
version and page link in `mod.info` (staging leaves out tools and old art, and adds the license).

Stable 1.1.8 went up at 21:27. Tag `v1.1.8` on e5f051951, its code b25d97a14's; change note
`ZeDUI/workshop/changenote_1.1.8.txt`. QA's release test (`ZeDUI/qa/CHECK_release_1_1_8_20261222.md`): 15 of 16 at 4K
and at 1280x800, and the one, rt_windows, fails on a single thing that is not new, the controller's Up in Skills and
Equipment (mended in 1.2.4 and 1.1.9); two players on a server, a second start and the main menu are right too, but for
small faults that were there before. After the send QA pressed the gravest faults once more on the code as sent: 21 of
21, and the settings of a mod that is off are kept, 5 of 5.

Unstable 1.2.4 went up at 22:19. Tag `v1.2.4-unstable` on 47ace4afa, its code 51fed92e4's; change note
`changenote_unstable_1.2.4.txt` on `bridges-12`. QA's release test (`ZeDUI/qa/CHECK_release_1_2_4_20261222.md`): 16 of
16 at 4K, at 1280x800 and in Russian (three of the Russian ones only once the scripts and the runner were mended, on the
same code); two players on a server, 13 of 13 scripts. Small faults that were there before went out with it, all mended
in 1.2.5: win-1 and five of the controller's (punch 338) and tab-1, found that night (babbf56d3, under punch 340). tab-1
was this: with the Character window so short that its tabs scroll, a mod or a script that asked for a tab out of sight
sometimes did not get it the first time. Up to 1.2.3 it never worked. A key, a click and a controller's button always
get their tab. QA's last runs ended in the first hours of Dec 23. On 1.2.4 as sent, what follows a kick and a ban, the
list of bans, the rules at joining and mail to someone who is not there are right, with no error line on the server's
console. One player alone on a server (four of the scripts on the code after 1.2.4) and twenty other mods on at once (on
that code too, 70 of 70) are right as well.

One small fault was new in both builds; QA found it after the sends. A mod's key changed in Options and not applied,
ZeD-GUI's own Nearby loot key among them, went back without a question when Options was left. Apply worked, and no saved
setting was lost. It came with the mend of c34-B5 and is mended in 1.1.9 and 1.2.5 (punch 340). The notes of 1.1.8 and
1.2.4 say that leaving the main menu's Options keeps your changes or asks you first, which was not so for these keys in
those two builds.

QA's part 11 (`ZeDUI/qa/bughunt_20261222/after_both_went_out.md`) has six older faults that were live with them too,
none of which needed a hotfix in QA's view; all are mended in 1.1.9 and 1.2.5 (punch 341). The unfolded map and a paper
map kept the controller's small cross when you went back to the mouse: a mark in hand was drawn there, though it went
down where you clicked, and Draw On The Map's eraser rubbed there (map-1). QA's part 11 says this comes with the mouse
alone. It does not: QA's scripts set a switch, `ZEDQA_FRESH_STOPS`, that has the controller's places on the map built in
every frame. In play they are built only once a controller is used, and without them there is no cross (both builds' own
code, run outside the game, Dec 23). On a small screen a server card's typing box cut its last line (box-1). For a
server's staff, role names in the Admin tab could hardly be read on a light window (role-1), and a few words were wrong,
such as "1 players" (words-1). Right after a player agreed to a server's rules, a press could get no answer (rate-1). In
1.2.4 alone, The Shortcut's bar lay under the moodles when they were at the bottom (short-1). Build found one more that
night: Escape in a running game dropped changes in Sandbox options without a question (punch 342). Its review the next
morning found that Start on a controller did the same, there and in Options (punch 344). Both are mended in 1.1.9 and
1.2.5.

Both notes were read line by line that evening, first against the frozen code and then against QA's runs in the game.
Some lines said more than the builds do and were mended before the sends (4ebd70091 and dbcf6f4cd on main; 1f59be953,
d83b8adc6, fa9461062 and 9af923689 on `bridges-12`). Each has a version that fits a Steam comment, 1,000 characters at
most (Hermit, Dec 22): `comment_1.1.8.txt` and `comment_unstable_1.2.4.txt`, beside the notes. Build posts each under
its page once the build is up (Hermit told it so on Dec 22; until then he posted the notes himself). It posted these two
on Dec 23, at 09:07 and 09:08, in the Steam app, word for word as saved, and saw both on the public pages after.

The simulations pass. Seen in the game before the test: 324 to 327 and the main menu's part of 328; on the 1.2 line also
329's map and car pictures, and 330. QA tried the five fixes of 333 in the game before Build put them in. That evening
QA pressed the fixes in the running game on both lines (part 10 of the hunt,
`ZeDUI/qa/bughunt_20261222/pressed_in_the_game.md`, a505aed09), also after a second start, in the main menu and with
twenty other mods on: every one a script can press holds on 1.2; on 1.1.8, 282 checks right and 17 not, two of them the
script's own and 15 smaller faults, some of them among six new to the list; all 15 are mended in 1.1.9. Nothing found
held either back. The six are in both builds and older than the hunt, five of them the controller's; they are mended in
1.1.9 and 1.2.5 (punch 338: c8a194cb7 on main, 6380a0051 on `bridges-12`).

Both builds have 324 to 334, but for 330, which is 1.2's alone. Of the two only 1.2.4 has 335 and 336.
- 324: the gray strip between the Character and World windows is gone (Hermit, Dec 22).
- 325: see-through works in Light and High Contrast too (Hermit, Dec 22). Each theme keeps its own pick, and these two
  start solid. Its first version kept the settings file from loading when the game runs with -debug; fixed the same
  day (164c28c05).
- 326: see-through for the HUD (Hermit, Dec 22: "Those opacities look great."): a slider in ZeD setup's HUD group, 100 to
  40, for everything the fade covers. 100 is as before and the default (abc7b82e0).
- 327: seven faults QA made happen in the game: a trailer animal's card, Create in the animal zone question, a notebook
  losing what was typed (two ways), the mouse in the Messages window and the Survival Guide's window and a card's
  question left behind by its item. QA saw all seven work in the game on the 1.2 line (3c46d7c45).
- 328: typed words are kept, or asked about before they are dropped, on the Server and Admin tabs, the main menu's
  screens, the quick note, the log box and This Is Your Life's diary. The mouse works on the Sharing and Edit item
  cards. In a running game Escape still left Options with no question, and what was not applied was gone, as in the
  game's own Options and in 1.1.7; mended in 1.1.9 and 1.2.5 (punch 339).
- 329: the first map of a game and the first look at a car no longer stop the game for a moment; those frames took 261
  and 165 ms (Hermit, Dec 22: "Catch drops over 30 frames. Smooth them out"). The map is made while the game loads, a
  car's pictures come in one by one.
- 330, 1.2 only: a window on which nothing changes plays back its last drawing. The item lists at rest take about a
  third less time than before it: 0.59 to 0.69 of it over six scenes, 6.1 to 3.9 ms together, in two runs of one sitting
  (quiet_a on 563305a68, whose lists are kept as 1.2.3 keeps them, and quiet_new on 10c67a1eb). 1.2.3 itself has not
  been timed, and 9ba1fa350 changed the lists at rest after those runs, so the change note gives no number. The lists as
  1.2.4 has them take about a quarter less, 0.69 to 0.76 of it over four of the six scenes, by a run of another sitting
  (quiet_rest on babbf56d3, Dec 23 at 01:23).
- 331 and 332: QA's bug hunt of Dec 22 read the whole mod and the release tools, and 555 findings stood after a second
  look. Build's fixes are in, area by area, and so are the December versions of You Are Here and Lifestyle and, on 1.2,
  which alone supports them, of Last Ones Standing, The Shortcut and A-Life. 32 font files that nothing loads are gone,
  2 MB less for each player to download (0f0dcaa64). QA has read the fixes up to 2998b1540 and 67ad9a8d3, and they hold.
  Start at `ZeDUI/qa/CHECK_bughunt_20261222.md`; Build's answer, with what is left, is
  `ZeDUI/qa/bughunt_20261222/build_answer.md`. The hunt ended in the first hours of Dec 23. Not tried on either build:
  Steam on, play over the internet, more than two players and split screen. 1.2.4 has not run with a whole collection
  on. Twelve of the serious fixes were checked only outside the game, and 18 of the 77 things to look at in the running
  game are still open (`to_see_in_game.md` beside the answer).
- 333: the five faults that were open, N14 to N18 (2998b1540 on main, 67ad9a8d3 on `bridges-12`). Two were serious and
  in 1.1.7: when ZeD saved a setting of its own, the settings of every mod that was off were lost (they are kept now;
  lost ones may come back for a mod that has stayed off since), and New game could start a world without the player's
  mods.
- 334: what QA's read of the fixes turned up, on both lines.
- 335 and 336: 18 small faults, 12 in the words, the lists at rest, the controller's Up in Skills and Equipment and two
  small ones, on the map and on the car's pictures. The mends of all but the lists at rest came to stable in 1.1.9.
  1.1.8 had the fault on the car's pictures, new in it: on a slow PC a part of the car could stay missing.
- Stable 1.1.8 also has the 27 languages as they were proofread for 1.2, with the 70 lines they lacked (5b20b0400).
- QA's server runs with two players on 42.23, on the 1.2 line (trades, claims, letters, the staff's cards, kicks, bans,
  the rules at joining, a mute): no fault of the mod that evening. The last ones found rate-1, and a look at some 340
  pictures of the server's cards found box-1, role-1 and words-1 (all above).
- The send tools are new since the evening of Dec 22 (ff63d2709 on main, 96070b4e3 on `bridges-12`): one table of the
  items in `ZeDUI/tools/release/release_1_0.py`, a stamp on every staged copy, the page left as it is on Steam but for
  its version, and `release_test.py`, which tries it all without Steam. The steps are in DEVELOPING.md, "How a build
  goes to the Workshop". Gone: `retitle.py`, `make_vdf.py`, `set_preview_gif.ps1`, `send_page_stable.py`,
  RELEASE_1_0_MAP.md and RELEASE_CHECKLIST.md (all at tag `v1.1.7`). When both pages went up that evening the tool said
  they had not; that is mended (808340830 on main, 5d96f2227 on `bridges-12`), so bring a checkout up to date before it
  sends. 1.1.8 and 1.2.4 are the first builds to go up with them, and every step worked.

## Stable 1.1.5 to 1.1.7 and Unstable 1.2 to 1.2.3, Dec 17 to 22

Each went up on Hermit's own go, given in Build's session. Build's notes for QA and Docs:
`ZeDUI/qa/CHECK_1_1_6_20261221.md` and `ZeDUI/qa/CHECK_1_1_7_20261222.md`. Each release test at 4K on 42.23 gave 15 of 16
on both lines; the one is rt_sys's Nearby loot key row, which Build puts down to the script.
- Stable 1.1.5, Dec 17 (tag `v1.1.5` on e91c705e1; `changenote_1.1.5.txt`): the Mods screen's folders work again on
  42.23, and ZeD-GUI keeps its settings and lists through the game's mod storage (punches 314 and 323); a mod's long
  line on the Health tab wraps (321); the Maps tab shows with a mod whose own map check fails (322).
- Unstable 1.2, Dec 17 at 11:55 (tag `v1.2-unstable` on 723e42f26): "Built for the biggest collections!", the ten
  biggest Build 42 collections run whole in the game. The item has been public since this send (Hermit, Dec 17: "Keep it
  public"); its page reads "Build 42.23: Yes" and has a row of the ten collections' tiles.
- Unstable 1.2.1, Dec 17 (tag `v1.2.1-unstable` on 218346dbd): the Fishing tab's "1 kind", the Set Unwanted hand's
  ink on Light and the Menu mod swatch's help line.
- Stable 1.1.6 and Unstable 1.2.2, Dec 21 at 20:55 (tags `v1.1.6` on 2396d06e1 and `v1.2.2-unstable` on 691802e08):
  right-click menus with a very long list inside open in about a quarter of a second, where they took about two; the
  Maps tab's first open takes about half as long. 1.2.2 also makes the Craft and Build lists ahead of time.
- Stable 1.1.7 and Unstable 1.2.3, Dec 22 at 08:36 (tags `v1.1.7` on 5bde798e6 and `v1.2.3-unstable` on 1e0345559):
  Lifestyle's DJ booth records loops again (50c7753e7). 1.2.3 also has what Build calls the steady frame: lists, tabs
  and the belt play back their last draw while nothing in them changes. The draw tapes 1.2 was meant to have had been
  off by mistake in 1.2.0 to 1.2.2.
- Seen in the game since, on the 1.2 line (Dec 22), and all pass: every Lifestyle page, 163 checks of the DJ booth among
  them (`ZeDUI/qa/bughunt_20261222/lifestyle.md`), and 1.2's kept drawings (34 checks; `build_answer.md` beside it).
- Build, Dec 22: times taken with -debug are not the player's. For what players get, use `whole_run.py --nodebug` on
  bridges-12. Standing still, without debug mode or a frame cap, ZeD-GUI alone ran more frames a second than the game's
  own windows in the night of Dec 21 to 22 (286 with the windows shut and 268 open, against 200 and 205), and so it did
  with collection 6 (129 mods) on (181 and 157 against 140 and 134; `ZeDUI/qa/regression/2026-12-21_hitch_hunt.md` on
  the branch). In play, with the cap at 120, the two are about even on foot, and ZeD-GUI runs about four frames a second
  fewer while driving and at speed 4 with the windows open (under Next). The script takes its pictures from outside the
  game since 4aa6d4f56, because the game's own picture at 4K stops the game for about 1.4 seconds.
- This PC: the 150 to 185 ms stall about every 77 s was the unused built-in network port. Hermit turned the port off on
  Dec 22, and a 621-second watch has shown no stall since. A lone frame of 150 ms or more is now something new.

## Stable 1.1.4, Dec 14

Sent by Build to the stable item only at 11:04, on Hermit's own go. Tag `v1.1.4` on 4fe7cf873 (main d32eef741); change
note `ZeDUI/workshop/changenote_1.1.4.txt`. Checked on Steam: public, updated 11:04, the page reads Version 1.1.4, and
this PC's subscribed copy reads 1.1.4. Unstable unchanged, hidden at 1.0.24. Bug fixes, punches 316 to 320; QA passed
316 to 319 by hand on Dec 14 (4K, RC4; 3a0b7b407):
- 316: Add bait keeps the Fishing tab on Ready; the tire card's damage odds take their own line (392405318).
- 317: One Eyed Trait (Workshop 3803330427): the eye is picked on Occupation and traits, and a refused Next or Play no
  longer leaves the player with no menu, for any mod (65591051b).
- 318: Character info stays ZeD's with Wounds Overhaul and NeatUI Framework both on (a3af95e81).
- 319: interface mods on with ZeD: safe mode gives back a wrapped hotbar, the world menu stays ZeD's with Neat Building
  loaded first, and turning a mod off asks one question (711610d24). Not tried by hand: turning mods off by folder or by heading.
- 320: a mod's animal, such as a dog, shows its own picture on the Animals tab, where it showed a sheep (eaaa147c9,
  4fe7cf873). Seen in the game with Companion Dogs on.

The release test (4K, RC4): 16 of 17 scripts passed (`ZeDUI/qa/regression/2026-12-14_1.1.4_release_test_4k.md`). Build
puts the failed one, rt_system, down to the script: it expects a control on every settings row, and the Nearby loot
key's row has none. The same test on the released 42.23 (bda9fe80f6) gave the same 16 of 17, with the same script
failing (a0e57bf88, `ZeDUI/qa/regression/2026-12-14_1.1.4_release_test_4k_released_4223.md`).

## Stable 1.1.3, Dec 11

Sent by Build to the stable item only at 19:57, on Hermit's own go. Tag `v1.1.3` on b905ac026; change note
`ZeDUI/workshop/changenote_1.1.3.txt`. Punch 315 (a new server's settings are kept when Choose Mods adds a mod; QA
passed it in game) and ZeD-GUI's description in the mod list matching the Workshop page, with no brand disclaimer
(only the look line). Unstable unchanged, hidden at 1.0.24.

## Stable 1.1.2, Dec 11

Sent by Build to the stable item only at 18:21, on Hermit's go ("whenever the computer's available"). Tag `v1.1.2` on
54be21422; change note `ZeDUI/workshop/changenote_1.1.2.txt`. Bug fixes only: hosting (Ache's report: saving a
server's settings now puts its Workshop mods in its Steam Workshop list, and the Host screen says when ZeD-GUI would be
dropped at the spawn screen; f2e5f5c8a, QA reproduced it first), a window on top takes the pointer (f403c6c17),
punch 313's right-click icons (no stray male or female sign; Trade with, Check Stats and many more rows get ZeD's icons),
the Welcome window's Style text, the Radio tab's Headphones line and the Animal Tracks card's prints (1fd6838b5). The
last commit before the send moved Manage settings' fillWorkshop below ZeD_MMServer's derive (54be21422: above it the
file stopped loading, an all-black screen QA found). Unstable not sent; it stays hidden at 1.0.24. Any reply to Ache
is Hermit's.

## Stable 1.1.1, Dec 11

Sent by Build to the stable item only at 09:35, on Hermit's "Send it." Tag `v1.1.1` on 85a9579c3; change note
`ZeDUI/workshop/changenote_1.1.1.txt`. Bug fixes only, punches 309 to 312: hosting a game works again on the early
42.23 Pre-Releases (309), the Host screen says when a server does not have ZeD-GUI on (310), Crafting no longer drops to
1 fps with a big mod list (311) and QA's notes from the picture shoot (312). QA's reports:
`ZeDUI/qa/regression/2026-12-10_host_steam_on.md` and `2026-12-10_punches_310_312.md`. The new translations are not in
it; they came with 1.2, and to stable with 1.1.8.

## Stable 1.1, Dec 10

Sent by Build to the stable item only, on Hermit's "1, and send". Tag `v1.1` on e42faf165; change note
`ZeDUI/workshop/changenote_1.1.txt`. `verify` reads the page right: Version 1.1, public. Hermit called it 1.1 ("finish
up nearby loot, make a toggle switch for it, and a keybind... Call it 1.1"), then said "All" to the mods.
- Nearby loot: Columns or One list from the windows' menu, and a Nearby loot key in ZeD setup (5429d1f12).
- Support for five mods: Limber Up and Nutrition Reborn (58b11161b; moodles in ZeD's row, Limber Up's stretches in
  the Health tab), Nutrition Reborn and Armor Makes Sense rows on item cards through the new
  `ItemFactsPanel.addSource` (8e068b654), Armor Makes Sense's Burden as a fold on the Equip tab (9b240a6ff), and
  Highlight Dead Animals and Highlight Interactibles switches on the Foraging tab and the Search wheel (c90d29b26).
- PZ Optimization: its settings screen from the desk's Settings menu, only with that mod installed (75be55375).
- Any mod's exercises show in the Health tab.
- QA at 4K on 1be9a4189 (c0009e901): clear. Reports `ZeDUI/qa/regression/2026-12-10_11_*_4k.md` (Nearby loot 30/30, ZeD
  alone, the key, the five mods). Not run at 1280x800: the repo holds the five 4K reports only. PZ Optimization was not
  tested in the game: it is Hermit's to install.
## Stable hotfix 1.0.25.1, Dec 9

Sent by Build to the stable item only, on Hermit's "Hotfix", the same night as 1.0.25. Tag `v1.0.25.1` on 27e322517, on
main this time (1.0.23.1 was cut on a side branch); change note `ZeDUI/workshop/changenote_1.0.25.1.txt`. One fix
(546dfe141): on 42.23 RC3, ZeD's Workshop window lists the player's Workshop folders again, so they can upload from it;
the game reads the folders itself through `ZeD_GameCall.lua`, a moment after the window opens. QA checked it with Steam
on at 4K (b84c17150, `ZeDUI/tools/qa/zedqa_ws_hotfix_run.ps1`): 9 of 9, a result that stands in that commit's message
and in no report file. It was not run at 1280x800. `verify` reads the page right: Version 1.0.25.1, public. Unstable was
not touched.
**Versions:** numbers and dots only (Hermit, Dec 1). The Unstable builds sent as "1.0.1 Unstable 1" to "3" are 1.0.11 to
1.0.13; from 1.0.14 each build is sent under its own number; after 1.0.25.1 came 1.1 (Dec 10), 1.1.1, 1.1.2 and 1.1.3
(all Dec 11) and 1.1.4 (Dec 14). Since Dec 17 there are two lines: 1.1.5 to 1.1.9 on stable, 1.2 to 1.2.5 on Unstable.
The older sections below keep the names those builds were sent under.

## Stable 1.0.25, Dec 9

Sent by Build to the stable item only, on Hermit's go ("I want to get stable up and fixed."). Tag `v1.0.25` on
273ebb04c; change note `ZeDUI/workshop/changenote_1.0.25.txt` (Unstable 1.0.24 plus 1.0.25; 8e35b211b, which also
wrote `changenote_unstable_1.0.25.txt`, not sent). `release_1_0.py verify` reads the stable page right: Version
1.0.25, public, 86.5 MB. Unstable was not sent and stays at 1.0.24.
- Punch 308, 42.23 RC3 (9af691fcc and the commits before it): RC3 refuses the save calls whenever a mod's function is
  anywhere on the call stack, so with ZeD on the menu broke and no save loaded. ZeD now has the game run its own menu
  functions (`ZeD_GameCall.lua`): the menu, Continue, Load, New game and its setup screens, a save's Choose mods.
  Passed QA on RC3 at 4K and 1280x800 (`ZeDUI/qa/regression/2026-12-09_308_rc3.md`).
- Punch 305, Nearby loot as one list: ZeD setup, Windows, Columns (as before) or One list. Passed QA at both sizes
  (89a2f1418).
- Punch 306, Ache's four bugs from the Unstable testing thread (a middle or side mouse button can be bound; the
  wheel over the container strip; a right-click menu stays open while walking; the rolled loot side beside Maps).
  Passed QA at both sizes (89a2f1418, 1e39c220a); a mod key and a mouse bind acting in play were not checked.
- Punch 307, B42 Comfortable Drying Rack Handling (Workshop 3800366689): with that mod on, ZeD leaves its racks to it.
  Passed QA on RC3 at both sizes, the mod on and off (same report as 308).
- Punch 302, The Coroner: Autopsy: its windows open as ZeD windows that work on a controller, and its item details show
  on ZeD's item cards. FEATURE_MAP row added with the release test (3b3db5d9c). QA's report:
  `ZeDUI/qa/regression/2026-12-08_coroner_302.md`, five rounds; in the last, 66 passed and none failed at 4K and at
  1280x800.
- Punch 304, the Workshop window lists the player's folders on 42.23 again (fixed Dec 8, on RC2). RC3 stopped it
  again; hotfix 1.0.25.1 (above) fixed that.
- QA's release test on 273ebb04c, at 4K and 1280x800 on RC3 (`ZeDUI/qa/regression/2026-12-09_1025_release_test_4k.md`
  and `_deck.md`, rechecks in `2026-12-09_1025_recheck_*.md`, `_rt_hud_*.md`, `_maps_labels_4k.md`): one blocker, the
  Maps tab refused `reloadLuaFile` on every open, fixed by Build in 273ebb04c and rechecked; the rest passed on the first
  run.
- Split view (107) is out: Hermit, Dec 9, after the first TV run, made it a later add-on (30b385929). The switch stays
  off and its code stays in for the add-on to turn on.

## Stable hotfix 1.0.23.1, Dec 8

Sent by Build at 10:33 on Hermit's "Yes, send it", to the stable item only: stable 1.0.23 plus only the window timings
from 1.0.24, after CoolKidAnton reported that the inventory and loot windows open slower than the game's. Tag
`v1.0.23.1` on 1424ffb4a (`Organisms.lua`, `WindowHalves.lua`, `ZeD_Belt.lua`, `ZeD_MainMenuModsPanes.lua`,
`mod.info`); change note `ZeDUI/workshop/changenote_1.0.23.1.txt`. It says a rolled-up window comes back in about a
tenth of a second when the mouse rests on its bar (was up to half a second) and at once on a click; the close box
closes on the next frame; a mouse button bound to a belt slot or a mod's key no longer stops the belt or the mod's
settings from drawing. Checked on Steam Dec 8: public, updated 10:33, Version line 1.0.23.1, Hermit's title kept.
Unstable stays at 1.0.24.

## Unstable 1.0.24, Dec 7

Sent by Build at 21:32 on Hermit's own "Yes, send both", with stable 1.0.23. Tag `v1.0.24` on 803e58a72; change note
`ZeDUI/workshop/changenote_unstable_1.0.24.txt` (987247ece, 4834666af). Checked on Steam Dec 7: titled ZeD-GUI
[UNSTABLE] [v1.0.24], the change note as written. QA's final check on 803e58a72: the release test 16 of 16 at 4K and
1280x800 (`ZeDUI/qa/regression/2026-12-07_final_1024d.md`, 4586fa291). No local stage is left in `Zomboid/Workshop`.
- Punch 300, support for bek's Atmospheric Looting (f6e33271f, 583b6e9a5): unsearched containers carry a question
  mark on their strip button and list nothing until searched; one Search button runs the mod's own search. Checked in
  the game (`2026-12-07_atmospheric_looting_4k.md`, 40323a7ff, dc2366f8a).
- Punch 301, support for You Are Here: The 1993 Atlas (b075e3abb): its pencil map in the Maps tab, its hand-drawn map
  in the paper window. Checked in the game, with and without the mod (`2026-12-07_you_are_here.md`, 1f1751cf7).
- Punch 303, Options, Mods (9dd208e5e; Hermit picked layout 2 with fitting on): one page per mod with settings, a
  count and a dot when one changed, Defaults for one mod, LB and RB walk the mods, choices of two to four as radio
  buttons. Checked in the game (`2026-12-07_mod_pages_303.md`, 80ff59d51).
- Lag fixes from QA's eight rounds of lag measuring (`2026-12-07_hidden_ui*.md`) and window timings
  (`2026-12-07_win_timing_summary.md`): the lists and the buttons under them no longer stutter about once a second
  beside a full crate (60cb5145e, b21922d68, 3a72285ad, 49ab94a29, bbfaae08b); no hitch at the start of moving items
  (a8e9b0e40); the first right-click menu opens without a pause (583b6e9a5); the thought cloud's shape a row at a time
  (72a1bedfb); the close box closes on the next frame (1daf17a9f); a click on a rolled bar brings it back (ffc357439).
- A Mac laptop performance check (Dec 7, `ZeDUI/qa/regression/2026-12-07_mac_perf.md`; hand-offs
  `ZeDUI/qa/MAC_PERF_HANDOFF.md` and `ZeDUI/qa/MAC_PERF_RESULTS_HANDOFF.md`; the macOS runner in `ZeDUI/tools/qa/mac/`).
  Hermit chose its fixes A1 to A3 and kept the ground-click roll-up (no A4); a rolled half comes back faster
  (0f1e20c36).
- Split view (107) was audited for player-1 assumptions in code added during the hold (d0915d5b9); its switch is
  still off.

## Stable 1.0.23, Dec 7 (Unstable 1.0.23 the same morning)

Stable 1.0.23 went up at 21:31 with Unstable 1.0.24, on Hermit's "Yes, send both": the `v1.0.23` tag, with the note
`ZeDUI/workshop/changenote_1.0.23.txt` covering Unstable 1.0.22 and 1.0.23 (Loot Tracker plus everything below).
Checked on Steam Dec 7: updated 21:31, the change note as written, the page's Version line 1.0.23.

Unstable 1.0.23 was sent by Build on Hermit's own "Yes, upload it" (Dec 7 2026, about 10:00), to the Unstable item
only. Tag `v1.0.23` on 4df2f46b6; change note `ZeDUI/workshop/changenote_unstable_1.0.23.txt` (a7616d291). Checked on
Steam Dec 7: titled ZeD-GUI [UNSTABLE] [v1.0.23], updated Dec 7 10:00, 86.3 MB, the change note as written. No local
stage is left in `Zomboid/Workshop`. Hermit had frozen the code on Dec 6 with 299 as the last feature; QA's release
test found two faults from 298 (6d89a8cf3), both fixed and rechecked at 4K and 1280x800 (818916cc9, 4df2f46b6).
(Hermit's "0.22 / 0.23 / 0.24" meant 1.0.23 / 1.0.24 / 1.0.25, which he caught himself; Build fixed the numbers in
82ed5d07f.)
- Punch 292, a performance mode (c32fcc9f3, 9e97dabee): the reads that ran every frame are on a clock for everyone,
  and ZeD setup, Look, has Performance mode: Off, Lighter or Lightest, with the help line "Less work for ZeD, more room
  for the game." (Hermit, Dec 7: the words were On and Strong, and the line no longer calls anyone's computer slow;
  007608d94, 28 languages). QA measured it Dec 6 (`ZeDUI/qa/regression/2026-12-06_p292_check.md`):
  On and Strong cut ZeD's UI time 45-83% at 4K. Hermit then asked for "Cheaper to draw." (5dd878879): the grow boxes,
  corner grips, close boxes and title bar stripes are one line drawn each where they were many small ones. Passed QA
  Dec 6 (`2026-12-06_p292_cheaper_check.md`, a72b99370): draw calls down 8-20% at 4K and 10-39% at 1280x800, the
  same pixels as before. Not yet tried: the mirrored corner grip in the game, Lite, Strong and a slow machine.
- Punch 296, a click in the game world rolls up the windows (fb505ffa5, a player's request on the Workshop). Passed
  QA at 4K Dec 6 (same report as 292); not yet tried at 1280x800.
- Punch 297, a watch's card shows its face and its keys work that watch (e0ed4aab9), and 298, the player picks the
  list's columns in the window menu and the pad's wheel (77e8a530d, with the fix 729017b18). Both passed QA at 4K and
  1080p Dec 6 (`2026-12-06_p297_298_quickloot_check.md`, 5fc9930b3). The pad keys were simulated, not pressed on a
  real controller.
- Punch 299, the occupation and traits screen, option B (11f19d00c; Ache picked B Dec 5). Passed in the game
  (cbbaf1a4f); QA's three fixes (87f1a687b, b42bf8a63) passed with the mouse and the pad (4d6a38520). Report:
  `2026-12-06_p299_traits_check.md`.
- The list column options share List columns' help line (QA's release test fault, e3fb774cb).
- The `verify` fix (0c7e32113) is on main: it compares the live pages and takes the Unlisted Unstable as meant.

## Next

- The next pair is being built (Hermit, Dec 23 at 16:34: "continue with any punchlist items"). Built, and on GitHub on
  both lines: punches 346 and 347 (above) and 348 to 350, the three small faults of QA's evening run. 347 is what
  Build's answer listed as left (`ZeDUI/qa/bughunt_20261222/build_answer.md`), gone through id by id; the six small
  calls and 1.2's copy on GitHub were settled before. That evening Hermit added a look of his own, punch 351: divider
  lines drawn too close to buttons and buttons too close to lines, as on an item card's strip of marks. He also answered
  the three calls 347 had left for him, in the Overseer's session and as choices. ZeD-GUI will ask before a saved outfit
  or sandbox preset of the same name is replaced, as the Traits page does. An animal's card will list only the 18
  inherited traits the game acts on, so strong comes off. The chat menu gets its small palette for Name color back, once
  QA has seen in the game that a picked color is kept. Build has 351 and those three. QA tests the whole queue once,
  when they are in too, from one list (`ZeDUI/qa/next_pair_20261223/to_press.md`); its two scripts that read the older
  widths are fitted (cb1046476). After that come the older small ones that a read of the whole punch list turned up that
  day (`ZeDUI/PUNCH_LIST.md`, "Status check, Dec 23 2026": every item that is not done, with whose move it is). No send
  is asked for yet, and every send needs Hermit's own go.
- Speed against the game alone (Build, Dec 23, 01:52 to 02:27): three pairs back to back on a quiet PC, at 4K with the
  frame cap at 120, without debug mode or other mods, on e410ce872 (`Zomboid/qa_whole`, ab_g1 to ab_z3). Average frames
  a second, the game alone and then with ZeD-GUI: running through town 115 and 116 with the windows shut, 113 and 112
  with them open; driving 88 and 84 shut, 81 and 77 open; walking through shops 117 and 117 open. With time sped up, at
  speed 3 119 and 118 shut, 114 and 115 open; at speed 4 100 and 99 shut, 91 and 87 open. The big drops while driving
  are the game's, as it loads the map: with the windows open the slowest second had 23 to 25 frames in the game alone;
  with ZeD-GUI it had 26 in two runs and 10 in the third, where one frame of 391 ms is not explained. What ZeD-GUI costs
  is spread over some twenty small pieces, so Build changed nothing. These pairs set ZeD-GUI against the game, not one
  of its versions against another, so no page has a number for how much faster 1.2 is.
- The new Workshop covers, "Double Window": a 1980s gum wrapper opened flat, with the two windows switching tabs
  (Hermit, Dec 22). Each went up with its build on Dec 22, stable's with 1.1.8 and Unstable's with 1.2.4, not by itself
  (Hermit, Dec 22: "it doesn't create another change note on Steam by uploading it with the updates."). Stable has the
  light windows with green accents (Hermit: "I like the light version better."); Unstable has the same cover with
  UNSTABLE where the slogan is, in white on a red strip (Hermit: "Make the background of the unstable strip red. Make
  the unstable text white."). He turned down a draft with caution tape: "I see it everywhere. It's an AI trait."
- Where the covers are: `ZeDUI/workshop/thumbnail/double_window/`, on main and on `bridges-12`:
  `double_window_light_animated.gif` and `double_window_light_unstable_animated.gif`, their stills, the dark first
  version and the script that draws them all. The table in `release_1_0.py` names the two on both lines, so every build
  takes its cover along, and `release_test.py` checks them (7dc1f6b3b, aa2acc06d). Steam plays both at every size it
  shows, and the files it holds are ours (seen Dec 22 after the sends).
- The Dishes page shows a small copy of ZeD-GUI's cover straight from GitHub, `img/zedgui.gif` on main; it is the new
  cover since Dec 22 at 21:30 (7dafaa0d1, seen on the page). The same files are `double_window_light_200.gif` and
  `double_window_light_200.png` beside the covers.
- The game's Mods screen has the new cover too since 1.1.9 and 1.2.5, for ZeD-GUI and for ZeD-GUI: Picks (Hermit's yes,
  Dec 22; punch 337). It is the light cover at 256 px (`double_window_light_256.png`, a71507254 on main, 04e9cbc86 on
  `bridges-12`), one picture for both mods and both versions, in `42/poster.png` and
  `ZeDUI/picks_mod/ZeD_Picks/42/poster.png` on main (fbf860387) and `bridges-12` (90ca5e62b) since Dec 22 at 22:20.
  Before, the screen showed the 1993 eagle and, for Picks, the beta cover with the word BETA on caution tape. QA saw the
  covers of ZeD-GUI and of Picks on the game's own Mods screen and on ZeD's, at 4K and at 1280x800; both are right (Dec
  23, `ZeDUI/tools/qa/fm_cover.lua`).
- The covers of the add-ons and of the three collections are drawn in the 1993 cover's frame (the flag, the menu bar,
  the gray window). They stay as they are.
- 1.2, "ZeD-GUI 1.2: Built for the biggest collections!" (Hermit, Dec 10): support every mod in the top Build 42
  collections. `mod.info` reads 1.2. The code is on `bridges-12`: instead of one fix per mod, ZeD now carries over what
  any mod adds to the game's own windows (Character window pages, the Craft and Build tabs, item tooltips, inventory
  rows, container buttons, the side panel, the map, the mini-map, the dash, radios and TVs, moodles, exercises,
  right-click menus, the main menu). Build's list, `ZeDUI/qa/v12_mods.csv` on that branch (Dec 13), has 1,148 mods: 582
  work as they are, 288 need nothing, 134 fixed, 35 still lose something (most are whole interfaces of their own: pick
  that one or ZeD) and 109 it can't tell. These are read from code or run in a sim, so no page calls any of them
  compatible until QA has seen it in the game. The 15 additions Hermit picked and the mod support added 62 lines to
  `UI.json`; all 27 other languages have them since Dec 22 (09ad8aea8). QA's checks are written (26 sets of mods,
  `ZeDUI/tools/qa/v12_run.ps1`; Build's 33 checks, `ZeDUI/qa/V12_CHECKS.md` on the branch). Hermit said yes the morning
  of Dec 11. By QA's reports of that day (`ZeDUI/tools/qa/2026-12-11_v12_runs.md` and `2026-12-11_v12_list.md` on main)
  and its later ones, four of the 33 passed in the game as their own check (2, 18, 21 and 23), parts of four more were
  seen later (5 by `fx_shortcut.lua`, 15 and 25 by `fx_mods.lua`, 32 by `fx_eraser.lua`), 17 were only loaded in a quick
  run and eight have no paper (9, 14, 16, 17, 19, 30, 31 and 33; of those the release test presses what 16, 17, 19 and
  30 are about, with no other mod on). The five newest supports have had their own list for QA since Dec 13
  (`ZeDUI/qa/v12_five_to_try.md` on the branch: menu icon packs, crafting mods, the place name on Maps, safehouse VIPs,
  a menu mod's background). QA tried four of the five by hand on Dec 14 and found three faults
  (`ZeDUI/qa/CHECK_v12_five_20261214.md`, on main). On Dec 17 it tried Build's three fixes and the fifth, the safehouse
  VIPs, with two players (`CHECK_v12_recheck_20261217.md`): the fixes passed, the third with a line that is still cut at
  4K ("after a r..."). The controller's skip past Zone Crafting's rows, which Hermit asked Build to fix on Dec 17, was
  mended (a7008bbd1, then punch 338's card-1) and seen right by QA on Dec 22, every stop once down and up. The safehouse
  mod (Safehouse & Faction Manager, mod id GeneralMod, Workshop 3702832442) was seen on a copy QA had mended by hand,
  since the Workshop's copy did not load on 42.23. Its maker corrected that on Dec 21: the copy in the game's own
  Workshop folder reads `versionMin=42.16.0` now. QA has not run the new copy.
- The goal is the whole collection on at once (Hermit, Dec 13: "when people download a collection, they generally
  activate all of it"). The ten biggest are whole mod lists, with the mods ZeD-GUI replaces turned off in each
  (`ZeDUI/qa/whole/whole.md`, `ZeDUI/tools/qa/collections/whole_run.py`, both on the branch), and all ten have run whole
  in the game (1.2's change note, Dec 17), but for the mods that can't be on: 328 of Project Viewpoint - Addons' (most
  need a Java loader or another game version) and Immersive Solar Arrays in collection 5. 1.2's stable note
  (`changenote_1.2.txt`, on `bridges-12`) still says "every mod on at once": mend that line before 1.2 goes to stable.
  1.2.4's no longer says it.
- After 1.2: an in-game maker for players' own simple mod support, mockup first (Hermit, Dec 12). Nothing is drawn.
- One line per collection, Dec 11 (Hermit: "Count both, say which"): for each of the 25 biggest Build 42 collections, a
  line like "ZeD-GUI does the job of 3 mods in this collection and the main job of 20 more.", with both lists under it.
  `ZeDUI/qa/audits/2026-12-11_collections_lines.md` on `bridges-12` (a77492613); 11 mods fully replaced, 50 main
  job, read from descriptions and code, not run in the game. Nothing posted; where it goes is Hermit's call.
- Translations, Dec 10: all 27 languages proofread against the English (one file each, plus `apply.py` in the shared
  notes, `translations_20261210/`), with 70 new lines each, all in on `bridges-12` and, since Dec 22, on main
  (5b20b0400). They are still machine drafts; `native_checks/` lists what a native speaker should look at.
- QA's reshoots listed Dec 11: the trade and foraging clips were shot again for Jan's set (below). The hunting clip was
  shot again on Dec 12 too and is in the gallery (`00_28_tracks.gif`). The warming-up clip was not shot again, and a
  languages clip was never shot.
- Ache, Dec 11 about 4:20 PM on the stable page, after 1.1.1: hosting works now, but "as soon as I load into the server
  (right at the spawn town selection screen), the UI reverts to vanilla." QA reproduced it (required mod ZeD_UI not
  found: the server's file named ZeD_UI under Mods with no Workshop item); Build's fix went out in 1.1.2. Hermit answered
  Ache himself in the pinned Bug reports discussion (Dec 11, 17:11).
- Punches 309 to 312 went out in 1.1.1 (Dec 11): hosting a game works again (309, Ache's report), the Host screen says when a
  server does not have ZeD-GUI on (310), Crafting no longer drops to a crawl with a big mod list (311) and QA's notes
  from the picture shoot (312). QA passed 310 to 312 with the frame cap off
  (`ZeDUI/qa/regression/2026-12-10_punches_310_312.md`).
- Workshop page fixes, Dec 10 (Hermit: "All of them"; list in the review artifact and the shared notes'
  `workshop_fixes_20261210.md`). Done and checked on Steam: the stable, Loadouts, Multi-Slot and Quick Loot page text
  (Casualties cover, five covers at 118 px, Testers wanted out, "Support comes in regular updates, one mod at a time.");
  ten mods into Supported Mods and three into ZeD-GUI and add-ons; the Bug reports, Compatibility and Add-on makers first
  posts; the reply to Ache in Requests. Loadouts and Multi-Slot passed QA's short run
  on 42.23.0-RC4 (07fd1381b1, where the Pre-Release now stands; one machine, solo, -nosteam), and their page files say
  42.23 RC: Yes, live. Also live and checked: five moving pictures on the stable page (img/*.gif) and the gallery's
  three rebuilt book pages. Since ff63d2709 `verify` checks each
  add-on's page against the one in its own folder.
- Moving gallery pictures (Hermit, Dec 10): the nine are three on Steam, checked live, each with a text box in the bottom
  left (builder in `Screenshots/gallery_clicks/_combined`). Then 32 new ones, one for every tab and pop-up: shot, built
  and approved the same day ("They are good. Please upload them to the gallery. Only replace the non-bitchin' guide.
  Everything else can be replaced."). They are on the stable page since Dec 11, checked on the public page: 99
  pictures, the 32 first, then zomboid-chromatic, then the 66 guide pictures. The files are in `Screenshots/gallery_clicks/_upload_32`, and the
  seven they replaced are in `_live_before_32`. Zomboid-chromatic is `00_33_chromatic.png` (Hermit's
  yes, Dec 11: the gallery only, not the description). On Dec 12 Build swapped 17 of the 32 for Jan Zomboid's takes
  (Light theme, uploaded under the same names so the order held) on Hermit's yes, and checked all 17 on the public page.
  Those files are in `_upload_jan`; Jon's takes are kept in `_upload_32` and `_jon_before_jan`.
- The video (Dec 11): every gallery clip played on a 3D model of the main menu's desk (made with Meshy, finished in
  Blender), with its own music and computer sounds, 3:56, no words. Hermit uploaded it to YouTube himself
  (https://youtu.be/ofxAcyMItTA, "ZeD-GUI - Project Zomboid UI overhaul"); Build added it to the stable page in the
  Steam app on his yes there, the page's only video, pictures untouched; checked on the public page. The builder is in
  `Screenshots/gallery_clicks/_video` (quotes_video.py, music.py, desk/desk_scene.py). Jan's clips went in Dec 12 (3:57,
  `zed_quotes_scored.mp4`; Jon's cut is in `v_jon_dec11`). The page's video on Dec 14 is
  https://youtu.be/xLMxtxthLek, on Hermit's channel under the same title; the two earlier uploads (ofxAcyMItTA, and
  Jvqu9B24X3k, which Hermit put up Dec 12) no longer open.
  Meshy's terms (read Dec 11, dated Dec 4 2026): on a paid plan the customer owns the output, private by default, with
  no credit needed (only the free plan is CC BY 4.0, credit Meshy); don't strip Meshy's AI identifiers from the files.
- Split view (107) waits as a later add-on.
- Stable is 1.1.9 and Unstable 1.2.5, both public (above).

Dec 8 notes, kept for the record:
- New page text went up Dec 8 on Hermit's "Yes" (from the Workshop page review doc; his files, 7ebecbd85): the
  stable page (Compatibility first, Add-ons and Bugs after the features, a Performance mode bullet), the Unstable page
  (what it has over stable, a Bugs section with the testers' thread, a ratings line) and Lua Console 93's page (a
  plain-sentence edit). Page-only sends by Build: `send_page_stable.py` for stable (now `send_page.py stable`), the
  new `send_page.py` for the other two (9bab9f5e2). Checked on Steam's public record: the stable and Lua Console 93
  pages match their files, both public. Unstable is Unlisted, so Build checked it in the Steam app (Version 1.0.24, the
  ratings line). Page-only sends leave Steam's "updated" date alone. The four add-on pages followed the same day on
  Hermit's "Yes, send all 4.": Quick Loot, Multi-Slot and Loadouts gained a More add-ons row (Loadouts also a new first
  paragraph and the four-line support block), and Dishes two wording fixes (Quick Loot 030bb49, Dishes 64e0570,
  Multi-Slot 64dc75d, Loadouts f9470f7, each in its own repository), sent with `send_page.py` (ec4343476). Checked on
  Steam's public record: all four match their files and are public.
- 291 (readable key words in the hint strip), 295a (admin map switches kept) and 295c (Escape shuts a menu only) are
  fixed on `punch-nov30` (1238e0456), on main since 760c5bcb7 (Dec 8). 295b is by design
  (Survey's printed grid). 279, 280, 285, 286 and 287 are relabeled DONE in the punch list (Build, Dec 8).
- Support for other mods is left to the community, through add-ons (Hermit, Dec 8). `docs/ADDON_API.md` has a
  "Supporting another mod" section with ZeD's own support files as examples, and README says so. On the stable
  page file, Hermit picked "Support for other mods comes through add-ons (guide on GitHub)." in place of "Support
  comes in regular updates, one mod at a time." (7,939 bytes, one under the tools' 7,940). Build sent it as page text
  only on Hermit's go (Dec 8, from 3f4595388); checked on Steam's public record: it matches the file and is public.
- Add-ons in their own repos: Quick Loot (`mods/ZeD-QuickLoot`, branch `quick-loot`) passed QA at 0.1.0; 0.2.2, the
  smaller list beside the character, passed its fixes in the game at 4K on Dec 7 (0d72acb) and went up Dec 7 as item
  3852772195 (above); its six moving gallery pictures have been on its page since that night. It calls some ZeD parts
  that `docs/ADDON_API.md` now lists to keep stable (e1e626f56, 467e58a27). Casualties Undead (`mods/ZeD-Casualties`)
  has its stitching showcase and plan (branch `casualties-undead-addon` here, its own repo for the showcase).
- Testers report in the pinned "QA, Tester, and Bug reports" thread on the Unstable item, not as contributors:
  https://steamcommunity.com/workshop/filedetails/discussion/3824968485/574930338697167281/ (Hermit rewrote its first
  post on Dec 6: copy a report from the game through ZeD's Bug report, then Single player or a server, Full or Lite,
  what happened and a screenshot; console.txt only when asked; Safe mode; no -debug). Its title and first post are
  saved in `ZeDUI/workshop/steam_threads/1_bug_reports.txt`.

## Stable and Unstable, 1.0.16 to 1.0.22 (Dec 2 to Dec 5)

Each sent on Hermit's own go; the change notes are in `ZeDUI/workshop/`. Stable goes up with `send_stable.py`,
Unstable with `send_unstable.py` (DEVELOPING.md).
- Unstable 1.0.16, Dec 2 (tag on dd077df56): Roadworthy support (punch 281): its driving tips as ZeD's balloon, its
  parts named in Mechanics, a spot for every part on the car drawing. Hermit then paused Unstable for deeper testing
  until a stable build was ready; Roadworthy's finish (the pumps, the small parts at 1x) went to main in c2acc902c.
- Stable 1.0.17, Dec 3 (code 3917e3fdf, tag on 633f6d500): the first stable update. Everything from Unstable 1.0.11
  to 1.0.16, tested: the 42.23 work, In Memoriam, the worn and held strip, error colors, close boxes and support for
  This Is Your Life, KillCount, WorldMap Name Symbols and Roadworthy. QA's overnight run had no blockers: the release
  test 16 of 16 in each of five setups. The page's 42.23 RC row went to Yes. QA's 42.22.2 run then found no ZeD faults,
  and 1.0.17 was closed (b706bc93e).
- Unstable 1.0.18, Dec 4 (tag on 599f6cfc4): Lifestyle: Hobbies (Workshop 3403870858) in ZeD's own windows (punch
  283, 284): its moodles, notes, Ambitions, Beauty, the desk's Lifestyle folder, playlists, the workbench and the DJ
  deck; and the HUD fades when left alone (punch 285). QA's final test: no blockers
  (`ZeDUI/qa/regression/2026-12-04_1018_final.md`).
- Unstable 1.0.19, Dec 4 (tag on 437019e43): the DJ deck as ZeD's own 1993 DJ booth (punch 287, 288) and no stripes on
  the desk's screens (286). QA's final test passed all 18 runs.
- Stable and Unstable 1.0.20, Dec 5 (tag on c8530899c): Unstable 1.0.18 and 1.0.19 on stable, with the drag and Deck
  wagon fixes (282, 289). QA's stress run: no blockers (`2026-12-05_1020_stress_summary.md`).
- Stable and Unstable 1.0.21, Dec 5 (code 590dd0f83, tag on 7d97135b8): fixes from Lark's hosted-server report (punch
  293: the right-click heading error, Escape after safe mode off, check marks in right-click menus), a right press that
  cancels a drag only cancels it (290) and the game's admin map tools on ZeD's map. QA's release pass: no blockers
  (`2026-12-05_1021_release_pass.md`).
- Unstable 1.0.22, Dec 5 (tag on f4da4bb74): Loot Tracker support (punch 294, QA passed it twice). Stable stays at
  1.0.21.

## 1.0.15, Unstable, Dec 2

Sent Dec 2 2026 to ZeD-GUI [UNSTABLE] (3824968485) on Hermit's go, with `send_unstable.py` and
`ZeDUI/workshop/changenote_unstable_1.0.15.txt`. Steam reads it public as "ZeD-GUI [UNSTABLE] [v1.0.15]", 84.8 MB,
updated Dec 3 00:29 UTC, and `release_1_0.py verify` reads all four items public and right (Build). Tag `v1.0.15` on
92a86d452; the stage was moved out to `Zomboid/zed_backups/staged_unstable_1.0.15_Contents`. It adds to 1.0.14:
- KillCount support (KillCount, Workshop 2553809727; `42/media/lua/client/ZeD/ModSupport/KillCount.lua`, da05a089e):
  the Journal's Zombies Killed fold reads the mod's counts. Each weapon group opens to its weapons, Vehicle to the car
  models, and kills the mod didn't see get their own row. A bomb's kills stay under Explosion only (0613ade37). In
  multiplayer, with the server sharing its counts, a Player pop-up shows other players' kills, dead characters and the
  server's total. QA: the side by side, 29 of 29, and the pipe bomb, 10 of 10
  (`ZeDUI/qa/regression/2026-12-02_killcount_side_*`, a8666eba2).
- WorldMap Name Symbols support (WorldMapNameSymbols, Workshop 3342110208; `ModSupport/WorldMapNameSymbols.lua`,
  26af60c2f): the mod's place names are written onto the map at the start and show on ZeD's map in Survey, Color and
  Paper (Paper keeps that one label layer, Hermit's call, 63dd63b26). Its pen and eraser rows work, and ZeD's map no
  longer opens by itself ten seconds into the game. QA: wmns 21 of 21 (`2026-12-02_wmns_zed.md`, 74de95a6a).
- The Journal's write box hides when it scrolls past the log's top or foot, so it no longer runs under the window's
  foot (9a12e6a5e).

## 1.0.14, Unstable, Dec 2

Sent Dec 2 2026 to ZeD-GUI [UNSTABLE] (3824968485) on Hermit's go, with `send_unstable.py` and
`ZeDUI/workshop/changenote_unstable_1.0.14.txt`. Steam reads it public as "ZeD-GUI [UNSTABLE] [v1.0.14]", 84.8 MB,
updated 15:33 UTC, and `release_1_0.py verify` reads all four items public and right (Build). Built from main
4b9c27c29, tag `v1.0.14`; the stage was moved out to `Zomboid/zed_backups/staged_unstable_1.0.14_Contents`. QA's full
run before it (4b9c27c29) passed every check: the 42.23 run, the release test at 4K and 1280x800, the desk, the This Is
Your Life book, respawn, pages, Looks and survey, the close boxes (46 of 46 at both sizes) and the right-click spots.
Its failures were QA's own checks, fixed and rerun. The script-level FAIL left in `2026-12-02_tiyl_windows_4k.md`
(27 of 27 checks) is one Java line from the game's own font loading. It adds to 1.0.13:
- This Is Your Life support (below).
- Every surface that pops out on its own has a close box: the appliance faces, the car radio, the siren controller,
  the seat pop-out, the Survival Guide and the Survivor Journal (QA: `2026-12-02_zedqa_closebox_*`).
- Right-click menus have no blank rows, and the heading names what you clicked, or the car on that square; right-
  clicking a car offers Enter Vehicle and Vehicle Mechanics (QA: `2026-12-02_zedqa_ctxspots_*`).
- The clothing rows in Looks fit a narrow box.
- On 42.23, ZeD's Lua console names the folder its files are in, `Zomboid/mod_storage/zed_ui`.

### This Is Your Life support

This Is Your Life support (Workshop 3773911887, mod id ThisIsYourLife), Hermit's direction (Dec 1): the mod's
new-character screens keep the mod's layout, art and words, with ZeD's parts, fonts and controller scheme, and no
motion. Everything is in `42/media/lua/client/ZeD/ModSupport/` and does nothing without the mod.
- The new-character pages are full screen over the desk: the corkboard (`TIYL_Board.lua`, view `tiyl`), the jobs
  (`TIYL_Jobs.lua`, `tiylJobs`), the trait form (`TIYL_Traits.lua`, `tiylTraits`) and the ID record with ZeD's Looks
  parts on it (`TIYL_Looks.lua`, `tiylLooks`); `TIYL_Screen.lua` is the page they share. ZeD's Hometown page is gone.
  `ThisIsYourLife.lua` (`ZeD.TIYL`) is rewritten as the wiring; `Overrides/Respawn.lua` builds the same pages after a
  death. Safe mode leaves the mod's own pages.
- The Survivor Journal is a ZeD book (`TIYL_Journal.lua`, `TIYL_JournalBook.lua`): it hooks `TIYL.SurvivorJournal:new`,
  so K, the journal item and the archive all open ZeD's book.
- The mod's voice lines go to ZeD's speech bubble (`TIYL_Voice.lua`), and its actions read their own label in the
  action bar (`AB.modLabelKeys` in `ZeD_ActionBar.lua`).
- QA passed it in game: the new-character pages 80 of 80 at 4K and at 1280x800 (`2026-12-01_tiyl_screens.md`), the
  respawn path and the book at both sizes (`2026-12-01_tiyl_respawn_*`, `_book_*`, `2026-12-02_tiyl_windows_*`).
- Game Paused: Hermit's answer is to keep ZeD's paused notice over both books, the Survival Guide and this journal,
  as it already works.
- Fixed, and QA's tiyl_looks passed 14 of 14 at both sizes (4b9c27c29): on the ID record at 1280x800 ZeD's Looks rows
  were cut (the Shoes "Type" list read "Long S..."). The clothing row now shares its width (`ZeD_MainMenuLooks.lua`), `drawRows` in `ZeD_MainMenuOptions.lua`
  takes a host's `labelShare`, and `TIYL_Looks.lua` gives its clothing box a 30% label column (1598b28b9).

## Lua Console 93 1.0.1, live since Dec 2

Uploaded to Workshop 3839217454 on Dec 2 2026 at 08:25 UTC (tag `lc93-v1.0.1`, 087f98cfe). Steam reads it public at
1,057,313 bytes with the new page; tags Build 42 and Interface kept. QA replaced the six gallery pictures with the new
kitchen shots the same day (Hermit's yes, Dec 1), as 1920x1080 256-color PNGs under Steam's 2 MB limit.

Lua Console 93 (Workshop 3839217454, `products/LuaConsole93`) is 1.0.1 on main (831862f99 the fix, 69228de9d the
version; branch `lc93-storage-wording`, merged). On 42.23 its help and messages name the folder its files are in,
`Zomboid/mod_storage/luaconsole93`; on 42.22 still `Zomboid/Lua`. ZeD-GUI's own console does the same with
`Zomboid/mod_storage/zed_ui`, through `ZeD.ConsoleScratch.folder()` and `.where()` in `ZeD_ConsoleScratch.lua`. The
product's README and Workshop text name both folders. It is the product's first rebuild since Nov 13, so it also carries
ZeD's shared window parts as they are now. Since 4c6456691, on 42.23 its files go through the game's per-mod storage
(`getModStorage()`, `L.fileWriter` / `L.fileReader` in the console log), so the game no longer logs a "calls
getFileWriter" line for it, in the product or in ZeD-GUI's own console. QA passed it on 42.23: alone 8 of 8 (after
4c6456691), with ZeD-GUI in both load orders 9 of 9 (just before it) (`ZeDUI/qa/regression/2026-12-01_lc93_*`). The gallery has six new shots at the game's 26 px font in the West Point kitchen
(`ZeDUI/workshop/luaconsole93/`). Its page (`products/LuaConsole93/workshop_description.bbcode`) now has the rate and
favorite animation and the item facts lines, as on the add-on pages, and links ZeD-GUI 1.0 (3848838351) instead of the
Unstable item (22228eb0e, 087f98cfe, Hermit Dec 1).
Still saying `Zomboid/Lua` on 42.23: ZeD-GUI's own setup and Mods reset strings (`UI_ZeD_Welcome_HelpSave`, `_Saved`,
`_NoFile`, `UI_ZeD_Mods_Files*`, `_AskReset*`, `_SayReset`), left for Build. ZeD-GUI's own file calls go through the
game's storage too since 1.1.5 (punch 314), but for the test bridge, which no player gets, and `ZeD_ModReset.lua`, which
reaches other mods' files.

## 1.0.1 Unstable 3 (1.0.13), Unstable, Dec 1

Sent Dec 1 to ZeD-GUI [UNSTABLE] (3824968485) with `send_unstable.py` and
`ZeDUI/workshop/changenote_unstable_1.0.1-u3.txt`. SteamCMD said Success and `release_1_0.py verify` reads all four
items Public and right (Unstable 84.5 MB). Commit 6faffaee3, tag `v1.0.1-unstable3`; the stage was moved out to
`Zomboid/zed_backups/`. It adds one thing to Unstable 2: 278, Pay your respects (In Memoriam), Hermit's mockup v1 as
approved (3b4c25e40, QA's findings in d7d670cbe).
- At death ZeD reads the character's run once (`42/media/lua/client/ZeD/ZeD_InMemoriam.lua`: the report, the obituary,
  the storage) and keeps it in `ZeD_InMemoriam.txt` outside the save (42.22: `Zomboid/Lua`; 42.23: ZeD's own mod
  storage), newest first, 100 at most, in safe mode too. A game year under 1000 counts from 1993.
- The death screen's alert has "Pay your respects" left of Shut down; it opens the In Memoriam window
  (`ZeD_InMemoriamView.lua`, `ZeD.InMemoriamWin`): the obituary, the Life Facts label, Copy and Close. On the pad Left
  and Right walk the alert's row. Safe mode keeps the game's own death screen.
- The desk has an In Memoriam app, a gravestone after Mail (`ZeD_MainMenuMemoriam.lua`, view `memoriam`, icon
  `42/media/textures/ZeD/mainmenu/icons/memoriam.png`), also in the ZeD menu: everyone remembered, Find, Open, Delete.
- 82 new `UI_ZeD_Mem_*` keys in all 28 languages.
- QA on 42.23: q278 36 of 36 checks at 4K and 33 of 33 at 1280x800 (`ZeDUI/qa/regression/2026-12-01_278_memoriam_4k.md`,
  `_deck.md`), the desk app q278m 14 of 14 (list, Find, opening by keyboard and pad, Delete asking and removing; in
  QA's message to Build, not in a report file [check]), safe mode 5 of 5 (`2026-12-01_278_safe_4k.md`). Both memoriam
  reports mark the script FAIL for one Java exception, which is QA's own: the QA bridge's pcall while the script set up
  its kills, not a ZeD call. Every check passed.

## 1.0.1 Unstable 2 (1.0.12), Unstable, Dec 1

Sent Dec 1 to ZeD-GUI [UNSTABLE] (3824968485) with `send_unstable.py` and
`ZeDUI/workshop/changenote_unstable_1.0.1-u2.txt` (its double quotes made single, since SteamCMD cuts at them). SteamCMD
said Success and `release_1_0.py verify` reads all four items Public and right. Commit 882eccbd0, tag
`v1.0.1-unstable2`; the stage was moved out to `Zomboid/zed_backups/`. QA passed it twice: the full run on 34c3b1ca4
(e026aa1f1, reports `ZeDUI/qa/regression/2026-12-01b_*`) and the check of 269 on f1bef9696 (b9f076531,
`2026-12-01c_*`, release test 14/16). The same two items failed both times: rt_lite's check of the line order in
ModOptions.ini, which is QA's check, not ZeD (the runner puts the file back), and, on 42.23, the HEAVY_LOAD moodle's
hover balloon in rt_pad. That one was QA's check too: on 42.23 thirst moves into the first moodle slot a moment after it
is set, so the check took the wrong slot. QA fixed it, and rt_pad is now 139/139 (70275435f). nov30n's 2/3 on Dec 1 was
QA's own measuring of 277; the fold works in the pictures.
- 273: an opened group in list view shows each item's condition.
- 274: each error source gets its own color (`42/media/lua/client/ZeD/ZeD_ErrorColors.lua`): a cascade of cards on
  the error marker, colored dots and tags in Messages.
- 275: on 42.23 the chat's Name color opens Options at Personal text color, where the game keeps it.
- 276: on 42.23 the save picture is the game's own: ZeD reads the square `thumb.png` the game still writes in each
  save's folder, on the Continue card and in the Load list (4fb906081, Hermit Dec 1). ZeD's own capture at Escape is
  gone.
- 277: worn and held items get a fold-away "Worn and held" strip in flat inventory lists (list view only).
- 279: the Equipment doll's figure frame is wider. 280: the main menu bar shows the Z alone (Hermit, Dec 1; QA
  checked both at 4K and 1280x800, 34c3b1ca4).
- 269 (Dec 1, f1bef9696): code that was never called is removed: `ZeD_ZoneList.lua`; the organisms ZeD_ScrollList,
  ZeD_TabPanel, ZeD_ItemGrid, ZeD_Modal and ZeD_ScrollPanel (only ZeD_Window is left in `Organisms.lua`); the
  molecules M15 drawDock and M16 drawZoneRow; ActionMap's keyboard column with `Action.fromKey` and the inspect action.
- On 42.23 the Files tab is read-only with Copy details; "Fine, hide this" now reads "Hide" in all 28 languages.
- Four sims load GameCompat again; they had failed on main since 200a2ee9e.
- Not in it: 278, Pay your respects (In Memoriam), which went up in Unstable 3 (above).

## The 42.23 Pre-Release

ZeD on main runs on the game's Pre-Release 42.23.0 RC1, and QA passed it there on Nov 30 evening (eee4aec73: mu_ljh
102/102, zedqa_4223 3/3). It went to the Unstable item, 3824968485, as "1.0.1 Unstable 1", sent Nov 30 at 19:15 with
`ZeDUI/tools/release/send_unstable.py` (main at 6af28e5ea, tag `v1.0.1-unstable1`; change note
`ZeDUI/workshop/changenote_unstable_1.0.1-u1.txt`). `release_1_0.py verify` reads it Public, 84.3 MB. The Unstable
page now says it contains 1.0, made to run on the 42.23 Pre-Release too. The staged copy's `mod.info` says
`modversion=1.0.1-unstable1`; the repository keeps 1.0.0. Stable 1.0 stays as released for 42.22 players. Unstable 2
replaced it on Dec 1 (above).
- What 42.23 changes for mods: per-mod file storage (a mod's getFileReader and getFileWriter go to
  `Zomboid/mod_storage/<modid>/`, and reads fall back to `Zomboid/Lua`); getModFileWriter is gone; about 30 functions
  are refused to mods (save info and save management, saving options, sandbox preset and game files and
  SandboxOptions.new, server settings files, Lua reloads, the Video Effects option).
- ZeD's answers: `42/media/lua/shared/ZeD/GameCompat.lua` (ZeD.Compat: version checks and what the game refuses) and
  `42/media/lua/client/ZeD/ZeD_SaveAccess.lua` (saves through the game's own hidden Load screen). On 42.22 everything
  still works the old way. Commits 71cc0d361, be7d50385, 20d778049, 1370358ac, c890a94d1, 037e9183b, 200a2ee9e,
  1287d5ebd, 2d4d0f93d.
- Known limits on 42.23, as Unstable 1 had them: no save pictures (since Unstable 2, ZeD reads the game's own
  `thumb.png`, punch list 276); no file picks or Files-tab switches (since Unstable 2, the Files tab is read-only with
  Copy details); Reset settings resets options only; a chat color picked in ZeD's chat isn't kept (since Unstable 2,
  275: the chat's Name color opens Options, which keeps it).
- Hermit posted the question for The Indie Stone about the save calls (`ZeDUI/workshop/tis_question_42_23_saves.txt`)
  on the Project Zomboid Discord; another mod author raised Mod Storage and getModFileWriter in #mod_development the
  same day. No answer yet; it bears on punch list 275 and on how ZeD's Load screen works on 42.23.
- Copies of each game version's Lua and jar, for comparing, are at `D:/pz_vanilla_42.22` and `D:/pz_vanilla_42.23`,
  outside the repo.

## After the release

- Done Nov 30: the required items. Loadouts 3848812318 and Multi-Slot 3841153250 both require ZeD-GUI 1.0
  (3848838351); Multi-Slot no longer requires the Unstable item 3824968485.
- Done Nov 30: `CHANGELOG_1.0.md` at the repository root lists every change in 1.0 in plain words; the 1.0 change note
  on Steam and `ZeDUI/workshop/changenote_1.0.0.txt` end with a link to it (1988ce46c).
- Compatibility stayed off ZeD-GUI's page at first, until Hermit had signed off each mod. Since Dec 8 the page has a
  Compatibility section, with links to the collections Supported Mods and Tested with ZeD-GUI, and no Conflicts list.
- Done Nov 30: Hermit changed one line of ZeD-GUI 1.0's page on Steam after the release, the compatibility request
  (tell him what's broken in the Compatibility discussion or the comments, with specifics). The page file carries it
  (4dc0c78ca), and `release_1_0.py verify` reads all four items Public with matching pages.
- Done Dec 2: the 1.0 page lists the 28 languages by their own names in place of "English and 27 more languages"
  (Hermit, 107436c35 the file). QA put it on Steam through the Steam app's Edit title and description, so there is no
  change note; the live text matches the file and `release_1_0.py verify` reads all four items public and right. The
  Unstable item's staged `Zomboid/Workshop/ZeD-UI/workshop.txt` still has the old line.
- Done Dec 2, Hermit's go: QA cleared the drag strip in the ZeD-QA save (919356a27; `zq_strip_scan`, `zq_strip_clear`,
  `zq_strip_dug` and their reports): 2 wrecked cars, 31 bodies, 4 animals, the hutch, blood, 291 items on the ground
  and 249 dug squares. The grandstands and the map's plants stay. Hermit looked and the strip is clear, so the save
  backup from before the clearing is deleted.
- Done Dec 1, Hermit's go: a version is numbers and dots only, never "1.0.1 Unstable 3" (DEVELOPING.md, "How a build
  goes to the Workshop"). Both titles now carry it: 3848838351 "ZeD-GUI [STABLE] [v1.0]" and 3824968485 "ZeD-GUI
  [UNSTABLE] [v1.0.13]", a title-only update with `retitle.py` (45ba5f1e4; gone since Dec 22); SteamCMD said Success and
  `release_1_0.py verify` reads all four items Public and right with the new titles. `send_unstable.py` now takes the
  version and builds the title.

## What went up in 1.0

- ZeD-GUI's page, Hermit's revision: `ZeDUI/workshop/description_1.0_v3.bbcode` (2f8cabb5c; his Steam edit,
  4dc0c78ca), with its five pictures `ZeDUI/workshop/description_img/*_1_0.jpg` from `ZeDUI/workshop/showcase/make_showcase_1_0.py` (b822c3327).
- The change notes: `ZeDUI/workshop/changenote_1.0.0.txt` and `addons/loadouts_changenote_1.0.0.txt` (5f31b9bea).
- ZeD-GUI's six discussion threads (`ZeDUI/workshop/steam_threads_1.0/`), Bug reports pinned.
- The gallery: 70 pictures in `ZeDUI/workshop/gallery/upload_1_0` (ORDER.md), Jon Zomboid in a new world (be804e69a).
- The covers: the animated ZeD-GUI cover and its still, the add-on covers and the Unstable cover.
- Loadouts' page, 4 pictures and Bug reports thread from the ZeD-Loadouts repository's `workshop/`; Multi-Slot's page
  from the ZeD-MultiSlot repository's `workshop/description.bbcode`.
- The last release test before it: 16/16 at 4K and at 1280x800 on Nov 30 (de570a3d8).
- How it went up: RELEASE_1_0_MAP.md in `ZeDUI/tools/release/` at tag `v1.1.7` (gone from main since Dec 22) and
  `release_1_0.py`. A rehearsal ZeD-GUI item was made and deleted on Hermit's word; the ZeD-GUI item that shipped was
  uploaded fresh on release day.

Notes:
- Not a release item: branch `feat/heap-probe`, QA's memory probe (two QA-only files in `ZeDUI/tools/qa`, nothing
  that ships); whether and when it merges is QA's call (Build, Nov 30).
- Closed Nov 30: the Safe mode messages and TRANSLATING.md say Options > ZeD setup > Troubleshooting in all 28
  languages (8d1f33aac, e0ef848d9).

## The beta line since Nov 8

From the change notes. Upload dates are in the tag messages where a tag has one.

- **beta 8 to 11** (Nov 8 to 11): see their change notes; beta 11 went up Nov 11.
- **beta 12 / 12a** (Nov 13): the bigger Lua console (debug only), a drawn controller in Options, run and sneak on one
  button, a Filter in both windows, the Fishing tab, animal quick actions. Lua Console 93 became its own mod the same
  day (Workshop 3839217454, tag `lc93-v1.0.0`, `products/LuaConsole93`).
- **beta 13 / 13a** (Nov 13 to 14): four radio and TV faces redrawn, easier dashboards; 13a the new main menu desk.
- **beta 14, 15** (Nov 14 to 15): controller fixes from Hermit's playtests (LB and RB cycle each window's tabs, X moves
  to the other window, hold A to eat or drink).
- **beta 16** (Nov 16): pop-outs for radios, TVs, two-way sets and appliances; the seat picker.
- **beta 17** (Nov 16): add-on hooks for inventory layouts and settings; controller reach (every question opens on Cancel).
- **beta 18** (Nov 16): 26 icons redrawn. **beta 19** (Nov 17): controller fixes, item-colored tiles, shaped cells for add-ons.
- **beta 20** (uploaded Nov 18): light tooltips and bubbles, foraging pins, survey map colors.
- **beta 21** (uploaded Nov 19): Lite mode in place of the Simple switches, a keyboard map, a first-launch setup, a tour.
- **beta 21a** (live Nov 20 via SteamCMD), **21b** (Nov 20), **21c** (Nov 22): speed, less repeated text, mod icons,
  then 107 fixes from the Nov 21 stress tests ("beast day").

## Built since beta 21c (all ships in 1.0)

Hermit, Nov 22: "all of this is 1.0 stuff. We are done with the betas." On main since Nov 22: the KISS audits and Hermit's
picks (K1 to K3, audits in `ZeDUI/qa/audits/2026-11-2*_kiss_*.md`); the main menu desktops; the graphic cleanup; the belt
row; car parts; the guide ads in one ink; the error box (the game's red box hidden in game); Loadouts, outfits and Restock
moved out to the add-on (e0fddf5ba, Nov 23) on the plug-in points in `docs/ADDON_API.md`; color tab icons; the check note
and the job line over the head; profession belt buckles; the Dishes dishwasher support. QA swept the top 1,000 Build 42
Workshop mods with ZeD in game (Nov 28 to 29; `ZeDUI/qa/audits/2026-11-28_top1000_b42.csv` and `.md`).

## The work queue

- `ZeDUI/PUNCH_LIST.md`: the queue between Build and QA, in use again since Nov 30 and at punch 350 on Dec 23, with 351
  being built. The bold words at the head of a punch say which build it went out in or is meant for. Each feature also
  has a row with its check in `ZeDUI/tools/qa/FEATURE_MAP.md`; the work of Nov 18 to 29 is only there and in the audits.
  The list has two status checks at its top: the one of Dec 23 names every item that is not done and whose move it is,
  with what the papers owe beyond the list; the one of Nov 30 is what QA's reports had confirmed of the older punches by
  then.
- `ZeDUI/RELEASE_1.0_READINESS.md`: Build's Nov 17 list of release checks, the screens still vanilla, the trims and the
  open calls, with a Nov 30 status note. Of its seven open calls, 1 to 4 have no answer (the game's version mark,
  growing seasons, the game's frame rate overlay and, as one call, the war icon and the red server alert); 5 is partly
  done (the 32 unused fonts went); 6 moved to the split view add-on (punch 107); and of the eight checks that call 7
  asks about none has a report as written: the overnight run was begun on Nov 29 and not finished, and two players on a
  server and a release test in Russian cover a part of the multiplayer evening and of the language look.
- After 1.0 (project memory): ZeD's own map drawing, which is not built and waits for Hermit's word; right-click rows
  from other mods with no icon. Map Legend UI needs no support of its own: the map's key has been built into ZeD-GUI
  since Oct 26 (62256824a, in 1.0), and 1.2's collection lists turn that mod off as replaced. For Authentic Z and
  Bandits NPC, Build's table for 1.2 says its carry-over covers them (`ZeDUI/qa/v12_mods.csv` on the branch: the bags
  and belt slots, the kill count on an Info tab), read from code; QA has seen neither in the game. The game's poster on
  the desk shipped in 1.0 (ad8fece8e). Worn items (277), Pay your respects (278) and support for KillCount, WorldMap
  Name Symbols, Roadworthy, Lifestyle: Hobbies and Loot Tracker have all shipped (above).

## Gamepad model

The D-pad moves inside a window (left-biased; Up and Down stay in the panel, Left and Right cross). A is the left mouse
button, X the right (hold to drag), B a contextual cancel, Y opens and closes the windows (hold closes both). LB and RB
cycle the Character and World windows' tabs (tap for the next, hold to go back; beta 14). Focus paints like hover. With no
window holding the pad, the D-pad opens the wheels. L3 and R3 only inside a window. Full spec: `docs/specs/GAMEPAD_SPEC.md`,
`RADIAL_WHEELS_SPEC.md`, `DPAD_WHEELS_SPEC.md`.

## Rules that bind every session

No `border-radius`. 1px borders (2px on High Contrast). No soft shadows or blur: System 7's hard 1u shadow, on pop-ups only.
No all caps in the windows; status marks are 6u squares; no web patterns. Fira only (Noto Sans SC for Chinese). No emoji.
American spelling, no Oxford comma, never a middle dot. Atoms, then Molecules, then Organisms; read `ZeD.T` fresh each
frame. Never skin vanilla: every vanilla script that shows UI is hooked at its entry point (`docs/reference/HOOK_MAP.md`).
Every fix gets its check, and nothing is done until QA has seen it in the game. QA only in the zombie-free QA save
(`Saves/Sandbox/ZeD-QA`). No personal information in the repository: write `%USERPROFILE%`. Code comments follow
`docs/reference/COMMENT_VOICE.md`.

## Where things are

`42/media/lua/client/ZeD/` the code (`Overrides/` vanilla hooks, `ModSupport/` one file per supported mod) |
`42/media/lua/shared/ZeD/Tokens.lua` tokens | `docs/reference/` HOOK_MAP, GLOSSARY, PZAPI-KNOWLEDGE-BANK,
KAHLUA-JAVA-BACKEND, COMMENT_VOICE | `docs/specs/` one spec per system | `docs/ADDON_API.md` add-on plug-in points |
`ZeDUI/qa/RELEASE_TEST.md` the release test | `ZeDUI/tools/release/` staging and upload tools | `ZeDUI/workshop/` pages,
change notes, gallery, covers | `ZeDUI/qa/` reports, audits, captures | DEVELOPING.md how to build, test and upload |
NEXT_SESSION_HANDOFF.md what to do next.
