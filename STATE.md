# ZeD-GUI: STATE

One page. What is true right now. Rewritten at every closeout, never appended to. Last rewritten Nov 30 2026 by the
docs session, from the repo (git log, tags, `42/mod.info`, the Workshop texts, the QA reports) and the project memory.
Lines marked [check] could not be confirmed from those sources.

History lives in the change notes (`ZeDUI/workshop/tester_changenote_<version>.txt`), `ZeDUI/PUNCH_LIST.md`,
`ZeDUI/tools/qa/FEATURE_MAP.md`, the audits in `ZeDUI/qa/audits/`, `docs/handoffs/` and `docs/archive/PROJECT_STATE.md`
(through S122).

**Version:** `42/mod.info` reads `modversion=1.0.0` and `name=ZeD-GUI` (no [BETA]) since Nov 28 2026 (a4af1f302,
c5ec82012). The corkboard note reads V1.0 / PLEASE / HELP / TRANSLATE (9a55f1622, Hermit, Nov 28).
**Live on the Workshop:** 0.3.0-beta21c on item 3824968485, released Nov 22 2026 (2488ceead, tag `v0.3.0-beta21c`).
Beta 21 was the last beta. Its page still says 1.0 comes out December 4; that date is wrong now.
**Nothing goes public on the Workshop before Dec 1** (Hermit, Nov 24). Loadouts and Multi-Slot wait Hidden; ZeD-GUI
1.0's item is made on release day.
**1.0:** December 1 2026, or earlier once everything is wrapped up, on Hermit's own go, and all together (Hermit, Nov 29):
- ZeD-GUI 1.0.0 on a new Workshop item; its number is given on release day. The beta, 3824968485, stays up as the
  Unstable channel: on release day it gets the same 1.0 build, the title "ZeD-GUI [UNSTABLE]" and its own short page,
  `ZeDUI/workshop/unstable_1.0.bbcode`, in place of the beta page. Players can subscribe to both but turn on only one in
  a playthrough. From the week after 1.0, new betas go to the Unstable item first (Hermit, Nov 30; ca6649539).
- ZeD-GUI: Loadouts 1.0.0 on its new item, 3848812318 (its own folder, `Zomboid/mods/ZeD-Loadouts`; public repository
  https://github.com/hermit-the-trog/ZeD-Loadouts since Nov 30, branch master, no tags yet).
- ZeD-GUI: Multi-Slot 1.0.0 updated in place on 3841153250, [BETA] dropped (its own session does its mod.info and staging;
  public repository https://github.com/hermit-the-trog/ZeD-MultiSlot since Nov 30, branch master).
- Nothing is public yet. Loadouts and Multi-Slot are Hidden until release. The rehearsal's ZeD-GUI item was deleted on Hermit's word on the evening of Nov 30, so ZeD-GUI 1.0 gets a fresh upload on release day:
  `Workshop/ZeD-GUI/workshop.txt` has no id, and the staged page and `mod.info` carry placeholders. Loadouts' and
  Multi-Slot's pages link to the deleted item until `release_1_0.py ids` runs on release day.
- The order is `ZeDUI/tools/release/RELEASE_1_0_MAP.md`; `release_1_0.py` checks, stages, fills in the new numbers and
  verifies.
- Between packaging and release the only work is compatibility testing. A game-breaking bug from the final QA pass gets
  fixed before release; everything else waits for after it (Hermit, Nov 28).
**Game:** Build 42.22.2 (3d39148846), the build every QA report since mid-November names. `versionMin=42.17.0`.
**Last change on main:** Nov 30 2026, the 1.0 page's five pictures rebuilt (b822c3327).

## Where 1.0 stands

Ready:
- Everything for 1.0 committed and pushed in the three repositories; `release_1_0.py check` reads READY on main (Build,
  Nov 30, after d9cfdb8ad).
- The release test after the last merge: 16/16 at 4K and at 1280x800 on Nov 30 (de570a3d8).
- ZeD-GUI's page, Hermit's revision: `ZeDUI/workshop/description_1.0_v3.bbcode` (2f8cabb5c). Compatibility and the
  Conflicts list stay off the page until Hermit has signed off each mod. Its five pictures are new for 1.0,
  `ZeDUI/workshop/description_img/*_1_0.jpg`, built by `ZeDUI/workshop/showcase/make_showcase_1_0.py` (b822c3327).
- The 1.0 change notes: `ZeDUI/workshop/changenote_1.0.0.txt` and `addons/loadouts_changenote_1.0.0.txt` (5f31b9bea).
- ZeD-GUI's discussion threads (`ZeDUI/workshop/steam_threads_1.0/`) and the Unstable item's page
  (`ZeDUI/workshop/unstable_1.0.bbcode`).
- Loadouts' page, gallery and Bug reports thread in the ZeD-Loadouts repository's `workshop/`; Multi-Slot's page in the
  ZeD-MultiSlot repository's `workshop/description.bbcode`.
- The gallery: 70 pictures in `ZeDUI/workshop/gallery/upload_1_0` (ORDER.md), Jon Zomboid in a new world (be804e69a).
- The covers: the animated ZeD-GUI cover and its still, and the add-on covers (651219afd, fc5d45811, 7489bb53c).
- Loadouts 3848812318, Hidden: its page, 4 pictures, pinned Bug reports thread, and final files and cover sent by
  `steam-final`. Multi-Slot 3841153250, Hidden: its 1.0 content, final page and change note (Build, Nov 30).

Release day, on Hermit's go (the map, 14f23f21a):
- Hermit uploads ZeD-GUI from the game's Workshop window, Hidden, then exits the game and Steam (SteamCMD signs Steam
  out on this PC).
- `release_1_0.py ids` puts the new number into every page, thread and mod link.
- `release_1_0.py steam-final` at once, still Hidden, so the animated cover goes on first (Hermit, Nov 30). SteamCMD
  never sends page text.
- Build redoes ZeD-GUI's gallery (70 pictures, about 20 minutes) and its six threads.
- Build pastes ZeD-GUI's page and the changed Loadouts and Multi-Slot pages on Steam, then
  `release_1_0.py steam-golive`: all three Public, and the beta gets the 1.0 build, the title "ZeD-GUI [UNSTABLE]"
  and its Unstable page.
- Hermit sets the required items: Loadouts and Multi-Slot require the new ZeD-GUI item, and Multi-Slot's link to the
  beta is swapped for it.
- Then `release_1_0.py verify`, the full change list on GitHub, the v1.0.0 tags and the README link.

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

- `ZeDUI/PUNCH_LIST.md`: the build and QA queue to Nov 17, with a status table at the top for what QA reports confirm since.
  Work since Nov 18 is tracked in `ZeDUI/tools/qa/FEATURE_MAP.md` (one row per feature with its check) and the audits.
- `ZeDUI/RELEASE_1.0_READINESS.md`: Build's Nov 17 list of release checks, the screens still vanilla, the trims and the
  open calls, with a Nov 30 status note. Most of its checks and calls have no answer in the repo [check].
- After 1.0 (project memory): ZeD's own map drawing; ModSupport for KillCount, Map Legend UI, Authentic Z, Bandits NPC and
  WorldMap Name Symbols; right-click rows from other mods with no icon; worn items in their own section; the game's poster
  on the desk; Pay your respects on the death screen.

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
