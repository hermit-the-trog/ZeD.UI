# Building and testing ZeD-GUI

One page for whoever maintains this next. It says what the project needs, where the
parts are, how to check a change in the game and how a build goes to the Workshop.
It was written on October 28, 2026 against Build 42.22 and brought up to date on
November 30, 2026, before version 1.0; the game moves, so check dates on anything
that looks stale.

## What the project is

A Project Zomboid Build 42 mod, Lua only. The game loads it from
`Zomboid/mods/ZeD-UI/42/` (mod id `ZeD_UI`, never change it: saves and server
configs name it). Everything else in the repository is the workshop around the mod:
documents, tools, tests and the Workshop texts. The Workshop upload ships only
`42/` (and `common/` if there ever is one), plus the small helper mod
`ZeDUI/picks_mod/ZeD_Picks`.

Layout, from the root:

- `42/media/lua/client/ZeD/` is the mod: about 260 files, one per window, tab, HUD
  part or screen, with `Overrides/` holding the hooks into the game's own screens,
  `ModSupport/` one file per supported mod and `ZeD_*` the ZeD surfaces.
  `shared/ZeD/` holds the tokens and icon tables. `QABridge.lua` is the test
  bridge (below) and is left out of uploads.
- `42/media/textures/ZeD/` is the pixel art, `42/media/fonts/` the baked fonts.
- `ZeDUI/tools/` are the kits that make the art and fonts, run the tests and stage
  a build. `ZeDUI/qa/` holds test reports and captures. `ZeDUI/workshop/` holds
  every Workshop description, change note and gallery card.
  `ZeDUI/PUNCH_LIST.md` is the work queue between the build and QA sessions.
- `docs/` holds everything written about the mod: `docs/specs/` (one
  specification per system), `docs/reference/` (`HOOK_MAP.md`, every place the
  mod hooks the game and how; `GLOSSARY.md`, the project's words;
  `PZAPI-KNOWLEDGE-BANK.md`, the engine quirks met so far), `docs/ADDON_API.md`
  (the plug-in points for add-ons), and dated plans, handoffs and an archive.
  `docs/README.md` is its index.
- The documents at the root: `STATE.md` (what is true now, rewritten at every
  close-out), `NEXT_SESSION_HANDOFF.md` (what to do next), `TRANSLATING.md` (how
  text and translations work), `WATCH_ADDON_GUIDE.md`, `LICENSE` and `SUCCESSORS`.

Start with `STATE.md`, then `docs/reference/HOOK_MAP.md`. The specs explain the
why of a system before you change its how.

## What you need on the machine

Nothing is installed by a package manager; these are the things the tools call.

| Need | Used for | Notes |
| --- | --- | --- |
| Project Zomboid, Build 42, Steam | running and testing | the tools look for it at `E:\Project Zomboid\SteamApps\common\ProjectZomboid`; change the path where they say so (search the tools for `E:\Project Zomboid` and `C:\Users\you`, about nine files) |
| PowerShell 7 (`pwsh`) | every runner and the staging script | the `#Requires -Version 7.0` line at the top of each |
| Python 3.12 or newer with numpy, Pillow and scipy | the art and font kits, the gallery cards, the preview picture | `lupa` is optional: the dashboard tests fall back to a Lua executable |
| A Lua 5.1 or LuaJIT executable | syntax-checking a file without starting the game | any `lua.exe` will do: `lua -e "assert(loadfile('path.lua'))"` |
| JDK 19 or newer (`javap`) | reading the game's engine API from `projectzomboid.jar` | optional, for engine questions: `javap -cp projectzomboid.jar zombie.ui.UIManager` |
| A 3840 x 2160 screen | the release test runs fullscreen at 4K, UI scale 1.75x, then in a true 1280 x 800 window (the Steam Deck's size) | other sizes are windowed runs (`-Mode windowed -Width -Height`) |

The game must be launched with `-debug` for any test: the bridge is inert
without it. Put `-debug` in the Steam launch options, or start
`ProjectZomboid64.exe -debug` from the game folder as the runners do.

## How a change is checked

The game is one shared instance. `Zomboid/Lua/zedqa.lock` says `busy` while a
run owns it; never launch the game for a test while it says busy or while the game
is running. Every runner sets it and frees it, also on failure.

**The bridge.** `QABridge.lua` arms itself under `-debug` and polls
`Zomboid/Lua/zedqa.go`. When that file's text changes, it runs
`Zomboid/Lua/zedqa.lua` inside the game and everything the script prints lands
in `Zomboid/console.txt`. So a test is a Lua file that prints lines starting with
`ZEDQA <tag>`, with `PASS` / `FAIL` per check and `DONE` at the end. Read
`ZeDUI/tools/qa/zedqa_mods_nag.lua` as a short example, and the step table
pattern (`at(n, fn)` on `OnTick` or `OnFETick`) in any of them.

**The QA save.** Tests run in `Zomboid/Saves/Sandbox/ZeD-QA` only: zombies off,
a stocked character in god mode on open ground. Never test in a real save. If the
QA save is missing, `zedqa_new_qa_save.lua` builds it (run at the main menu, then
once in game). Its `mods.txt` must list `mod = ZeD_UI,` or the bridge never arms
in the world.

**The runner.** `pwsh -File ZeDUI/tools/qa/zedqa_run.ps1 -Manifest <file>` runs
every script a manifest names through the bridge and writes a Markdown report to
`ZeDUI/qa/regression/`. Without `-Manifest` it runs `ZeDUI/tools/qa/regression.txt`.
For one change, run only the scripts that cover it (see the small `*.txt` files
beside the scripts for the format). Set `$env:ZEDQA_NOSTEAM = "1"` first: the
runner then starts the game with `-nosteam`, so a Workshop copy of ZeD that the
Steam account is subscribed to can't shadow the dev mod, which alone has the
bridge.

**The release test.** `ZeDUI/qa/RELEASE_TEST.md` is the test every build must pass
before it goes up (since Nov 18 2026; it replaced the old main run, now in
`ZeDUI/tools/qa/retired/`). Its manifest is `ZeDUI/tools/qa/release_test.txt`: one
`rt_*.lua` script per area (windows, inventory, cards, menus, HUD, vehicles, media,
the pad, the system, the add-on hooks), built on the kit `rt_kit.lua`, every check
a PASS or FAIL line. It runs twice, and both runs must be all PASS:

    pwsh -File ZeDUI/tools/qa/zedqa_run.ps1 -Manifest ZeDUI/tools/qa/release_test.txt -Mode fullscreen4k -Report release_test_4k
    pwsh -File ZeDUI/tools/qa/zedqa_run.ps1 -Manifest ZeDUI/tools/qa/release_test.txt -Mode windowed -Width 1280 -Height 800 -Report release_test_deck

About ten minutes a size. Run it before every upload, after every game update, and
after a change to shared plumbing such as the window library or the tokens. A new
feature's check goes into the `rt_` script for its area, never into a new
picture-only script. The main menu, multiplayer, animals and other mods have their
own runs (see RELEASE_TEST.md).

**Main-menu tests** (mods screen, prompts, wallpaper, Workshop window) use
`zedqa_menu_mods_run.ps1 -ModList <file> -Script <lua> -Tag <tag>`;
`mods_none.txt` is the empty mod list. **Other mods alongside ZeD** use
`zedqa_mods_run.ps1 -ModList <ids>`; the compatibility notes are in
`ZeDUI/workshop/steam_threads/2_compatibility*.txt`.

**Captures.** `getCore():TakeFullScreenshot("name.png")` from a test writes a
3840 x 2160 picture to `Zomboid/Screenshots/`. Keep full-size captures out of the
repository (the history is already heavy with them); commit a downscaled JPG or a
contact sheet.

**Things that bite.** With `-debug` the game stops on every Lua error, other mods'
included, and the Lua debugger's Break On Error is on again at every launch.
`Zomboid/debug-options.ini` is read under `-debug` (for example
`UI.DisableWelcomeMessage` hides the About Mods warning). `console.txt` is
replaced at every start, so copy it before relaunching. Kahlua, the game's Lua,
counts every local in a function against a limit of 200 under `-debug`, and
closures capture names at creation: forward declarations go above the function
that uses them. The engine quirks the project has met are in
`docs/reference/HOOK_MAP.md`, `docs/reference/PZAPI-KNOWLEDGE-BANK.md` and the
specs in `docs/specs/`; read the matching one before touching a hook.

## How the art and fonts are made

Each kit under `ZeDUI/tools/` has a header or README saying what it builds and
how to run it; none is needed to run the mod, only to change its pictures.

- `wheelpx/`, `tabpx/`, `icons/`: the pixel icons, drawn in Python and baked at
  the sizes the UI draws, one PNG per size under `42/media/textures/ZeD/`.
- `dashpx/`, `plates/`, `physpx/`: the car dashboards, radios and appliance faces,
  painted from data; `dashpx/luatest.py` checks the exported Lua.
- `fonts/bake_sdf.py`: the five text roles, baked from Fira Sans Condensed and
  Fira Mono (SIL Open Font License) into distance-field atlases. You need the TTF
  files; they are not in the repository.
- `fonts/bake_sdf_sc.py`: the simplified Chinese face (Noto Sans SC Regular, SIL
  Open Font License) in the same format, 32 px; pass the OTF's path (from
  github.com/notofonts/noto-cjk, Sans/SubsetOTF/SC; not in the repository).
- `mainmenu/`, `buckles/`, `seats/`, `mechanics/`: the desk, the belt buckles and
  the vehicle drawings.
- `release/make_shots.py` draws the Workshop gallery cards from captures;
  `ZeDUI/workshop/thumbnail/pixel_znix.py` draws the preview picture.

## How a build goes to the Workshop

Builds now go up by "The stable item" and "The Unstable item" below. The numbered
steps here are how the betas from 0.3.0-beta12 to 0.3.0-beta21c went up, as updates of
the beta item; version 1.0 went up a different way (also below).
`ZeDUI/tools/release/RELEASE_CHECKLIST.md` is the older, longer list, kept as the
betas' history; where the two differ, follow this page.

1. Open the cycle. Set `modversion=` in `42/mod.info` to the new version and the
   five corkboard lines in `42/media/lua/client/ZeD/MenuNote.lua` (ten characters
   each, capitals), and show both to the maintainer before committing. The
   corkboard's heading reads the version from `mod.info`.
2. Write the change note (`ZeDUI/workshop/tester_changenote_<version>.txt`, what
   changed since the last upload) and the page
   (`ZeDUI/workshop/tester_description_<version>.bbcode`, started from the last
   one). Steam refuses a page over 8,000 bytes; the release tools stop at 7,940.
3. Run the release test at both sizes (above): all PASS. Commit everything that
   should go up; the stage script copies files as they are on disk.
4. Stage. `pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -DryRun` lists what
   would go up and what is left out; then run it with `-Version <version>`. It
   rebuilds `Zomboid/Workshop/ZeD-UI/Contents`, leaves out tools, notes, test art
   and the bridge, and copies `LICENSE` in as `42/media/LICENSE.txt`.
   `Zomboid/Workshop/ZeD-UI/workshop.txt` holds the item id: never delete it.
5. Test the staged copy from its own cache folder (`-cachedir` pointing at a
   `ZomboidStaged` folder): in the normal cache folder the dev copy in
   `Zomboid/mods` wins over the staged one, since both have the same mod id.
6. Upload with SteamCMD. `py ZeDUI/tools/release/make_vdf.py <version>` writes
   `%TEMP%\zed_upload_3824968485.vdf` with the page, the change note, the staged
   `Contents` and the animated cover
   (`ZeDUI/workshop/thumbnail/year_1993_dark_animated.gif`). The maintainer runs
   `steamcmd +login <account> +workshop_build_item <that file> +quit` on their own
   go. SteamCMD's login signs the Steam app out on that PC; sign it back in before
   using the Workshop page.
7. Afterwards: remove `Contents` (the staged copy shadows the dev mod), tag the
   commit (`git tag -a v<version> -m "<version>, uploaded <date>"`) and push the
   tag.

Gallery pictures go up by hand on the item page (Add/edit images). Steam adds new
pictures after the old ones, so to change the order, clear them and add them again
in order. Steam refuses a gallery picture over 2 MB, so a 4K capture goes up as a
1920x1080 256-color PNG (Lua Console 93's six, Dec 2, came to 0.45 to 1.33 MB).

### Version 1.0

1.0 went up on Nov 30 2026 as three Workshop items together: ZeD-GUI 1.0 (3848838351)
and ZeD-GUI: Loadouts (3848812318) as new items, and ZeD-GUI: Multi-Slot as an update
of its item (3841153250). The beta item, 3824968485, stayed up as the Unstable channel,
"ZeD-GUI [UNSTABLE]", with the same build: players can subscribe to both but turn on
only one in a playthrough, and new betas go to it first (The Unstable item, below).
`ZeDUI/tools/release/RELEASE_1_0_MAP.md` is the step order, with who does each step
and how it is checked. `ZeDUI/tools/release/release_1_0.py` does the work that isn't
a click on Steam; only its two SteamCMD commands, given `--go`, upload anything:

- `check`, the dry run: the mods, the three repositories, the pages, the pictures,
  the covers, the galleries and the threads. It must say READY.
- `stage`: ZeD-GUI into `Zomboid/Workshop/ZeD-GUI` (`stage_workshop.ps1 -ItemFolder`)
  and Loadouts into `Zomboid/Workshop/ZeD-Loadouts` (Loadouts' own
  `tools/stage_workshop.py`), both Hidden, with the change notes in
  `Zomboid/Lua/ZeD_workshop.txt`.
- `ids`, after the first Upload of each new item: fills the new numbers into every
  page and thread (`ZEDGUI_ID`, `ZEDGUI_LINK` and the Loadouts ones), points each
  staged `mod.info`'s `url=` at its own item, re-stages Multi-Slot and writes the
  finished pages to `ZeDUI/workshop/release_1_0/`.
- `steam-final`, while the items are still Hidden: sends the final files and covers
  of ZeD-GUI (with the animated cover), Loadouts and Multi-Slot through SteamCMD.
- `steam-golive`, once the gallery, threads and pages are on: turns the three items
  Public and gives the beta item the same 1.0 build, the title "ZeD-GUI [UNSTABLE]"
  and its own short page, `unstable_1.0.bbcode`, in place of the beta page.
- `verify`, after the items go Public: reads Steam's public record of all four items.

`steam-final` and `steam-golive` only print their plan unless given `--go`.

A new item is made through the game's own Upload, Hidden, because SteamCMD can't set a
new item's tags; Loadouts and ZeD-GUI 1.0 were both made that way. The game's uploader
reads the page text when the game starts, so after `ids` the pages with the real
numbers are pasted on Steam. SteamCMD never sends the three items' page text (a double
quote would cut it). On release day `steam-final` ran right after `ids`, so the
animated cover went on first; then ZeD-GUI's gallery and threads went on while it was
Hidden, then the pages were pasted, then `steam-golive`, with the required items set
by hand once the items were Public. SteamCMD signs Steam out on this PC, so the game and
Steam are closed first. `make_vdf.py` is for the beta item only (it writes in the
beta's number and the `tester_*` files).

Every SteamCMD item file must state the item's visibility. On release day, item files
without a visibility row flipped the Hidden items Public and the public beta Hidden;
`release_1_0.py` now always writes the row (860aabec1), and so does `make_vdf.py`,
which the beta steps use: visibility 0, Public, in the full and the note-only file
(53c8f0656).

The 1.0 texts: ZeD-GUI's page `ZeDUI/workshop/description_1.0_v3.bbcode` and change
note `changenote_1.0.0.txt`; Loadouts' change note
`ZeDUI/workshop/addons/loadouts_changenote_1.0.0.txt`, with its page, gallery and
Bug reports thread in the ZeD-Loadouts repository's `workshop/`; Multi-Slot's page in
the ZeD-MultiSlot repository's `workshop/description.bbcode`; ZeD-GUI's discussion
threads in `ZeDUI/workshop/steam_threads_1.0/`; and the Unstable item's page
`ZeDUI/workshop/unstable_1.0.bbcode`.

### The stable item

Updates to the stable item, 3848838351, go up with `ZeDUI/tools/release/send_stable.py`.
The first was 1.0.17 on Dec 3 2026. Since Dec 5 every stable build also goes to the
Unstable item under the same number, so Unstable is never behind stable (Hermit); a
build may go to Unstable alone. Hermit sets the stable item's title on Steam himself
(since Dec 4, "ZeD-GUI - UI Overhaul [42.22 & 42.23]"), and `send_stable.py` doesn't
send one.

1. Update the corkboard note before every upload, stable, Unstable or hotfix (Hermit,
   Dec 8 2026): the five lines in `42/media/lua/client/ZeD/MenuNote.lua`, ten
   characters each in capitals, name the mods supported since 1.0 with the newest
   first. Hermit approves the lines, asked as choices. Write the change note,
   `ZeDUI/workshop/changenote_<version>.txt`, with no double quotes. Hermit approves it.
2. Freeze the code. QA runs one final test on it (the release test at 4K and at
   1280x800, and the checks for what is new): blockers only, no fix-retest loops.
3. Stage from the main checkout: `pwsh -File ZeDUI/tools/release/stage_workshop.ps1
   -ItemFolder ZeD-GUI -Version <version>` (and `-ItemFolder ZeD-GUI-Unstable` when
   Unstable gets the same build).
4. `py ZeDUI/tools/release/send_stable.py <change note file> <version>` prints the plan:
   the staged files and the page `ZeDUI/workshop/description_1.0_v4.bbcode` with the
   Version line set. It stops on a version that isn't numbers and dots, a staged
   `mod.info` with another version, or a page over 7,940 bytes. With `--go`, on Hermit's
   own go and with the game and Steam closed, it sends through SteamCMD. Send Unstable
   the same way (below), with one Steam shutdown for both.
5. Afterwards: `release_1_0.py verify` should say ALL PUBLIC AND RIGHT. It compares each
   item with the page its `ITEMS` entry names (stable: `description_1.0_v4.bbcode`) and
   takes the Unlisted Unstable item's "result 9" as meant (0c7e32113, on main since
   Dec 6). Remove the staged `Contents`; tag the commit
   `v<version>` and push the tag; set `42/mod.info`'s `modversion=` to the next number.

`py ZeDUI/tools/release/send_page_stable.py` sends only the stable page text (no files,
cover, title or change note), with the same byte and double-quote checks; `--go` on
Hermit's go. Just after a send, Steam's page can read "marked as hidden" for a minute:
check Steam's public record (visibility 0 is public) before worrying.

`py ZeDUI/tools/release/send_page.py unstable <version>` and `py ZeDUI/tools/release/send_page.py lc93`
send only the Unstable item's or Lua Console 93's page text the same way (9bab9f5e2, Dec 8);
`send_page.py quickloot`, `dishes`, `multislot` and `loadouts` do the same for the add-ons, reading each page
from its own repository (ec4343476). The vdf states each item's visibility, Unlisted for Unstable and Public for
the rest, because a vdf without it changes it. Without `--go` it only shows the plan; with `--go` the game and the Steam app must be closed.

### The Unstable item

Builds for ZeD-GUI [UNSTABLE] (3824968485) go up with
`ZeDUI/tools/release/send_unstable.py`. The first was 1.0.11, the build for the game's
42.23 Pre-Release, on Nov 30 2026 (tag `v1.0.1-unstable1`, 6af28e5ea). Hermit made the
item Unlisted on Dec 4 2026: it doesn't show in Workshop searches, and Steam's public
record no longer lists it, so check it in the signed-in Steam app.

A version is numbers and dots only, such as 1.0.14, never words like "1.0.1 Unstable 3"
(Hermit, Dec 1 2026). The same number goes in `-Version`, the change note's name and
first line, the tag (`v1.0.14`) and the item's title, ZeD-GUI [UNSTABLE] [v<version>],
which `send_unstable.py` builds from the version. The first three Unstable builds, sent as
"1.0.1 Unstable 1" to "3", are 1.0.11 to 1.0.13 (Hermit); their tags
`v1.0.1-unstable1` to `v1.0.1-unstable3` stay as they are. `ZeDUI/tools/release/retitle.py`
changes only titles (no files, page or cover); the stable title is Hermit's (above).

1. Update the corkboard note, as for stable (above): before every upload (Hermit, Dec 8
   2026). Write the change note, `ZeDUI/workshop/changenote_unstable_<version>.txt`, with no
   double quotes (SteamCMD cuts the text at one; use single quotes), and
   update the page's "It contains" line in `ZeDUI/workshop/unstable_1.0.bbcode` if
   the build is for something new.
2. QA runs the release test; commit everything that should go up.
3. Stage: `pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -ItemFolder
   ZeD-GUI-Unstable -Version <version>` fills `Zomboid/Workshop/ZeD-GUI-Unstable/Contents`.
   `-Version` stamps `modversion=` in the staged `mod.info`; the repository's
   `42/mod.info` already reads the build being made (the next number is set after each
   send).
4. `py ZeDUI/tools/release/send_unstable.py <change note file> <version>` prints the
   plan; with `--go`, and the game and Steam closed, it sends the staged files, the
   UNSTABLE animated cover, the Unstable page with its link to 1.0 filled in, the title
   with the version, the change note and visibility 3, Unlisted, through SteamCMD. A
   version that isn't numbers and dots stops it.
5. Afterwards: `verify` (above), and look at the item in the signed-in Steam app, since
   Steam's public record doesn't show an Unlisted item; move the stage out
   of `Zomboid/Workshop` (the game lists anything there as a mod, and QA's runner
   won't start while it is there); tag the commit `v<version>` and push the tag.

## Habits that keep the project safe

- Push at the end of every session. Tag every build. Keep a dated copy of the
  things outside the repository (the Workshop item folder, the QA save, the font
  TTFs) somewhere that is not the working drive.
- Change `42/mod.info` before every upload (name, description, author, url,
  versionMin) and keep `modversion` in step with the tag.
- Never upload without the maintainer's sign-off.
- Test at real play scale. A bug that does not show at 4K fullscreen may still show
  in a small window, and the other way round; run both before every upload.
