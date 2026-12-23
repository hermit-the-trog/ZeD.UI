# The send tools, a tried version (Dec 22 2026)

For Build. A recommendation, not in any line: `tried_send_tools.patch` beside this file is the send tools with every
open fault of processes.md's p1 list mended (B2, B3, B5 to B10, S1 to S7, and p2-B10). They are five of the list's
grade A faults, and the next send runs through them. Nothing was uploaded and no login was used to try it.

## Put it in

On bridges-12 (made on 0ea8d2ec6):

    git apply ZeDUI/qa/bughunt_20261222/tried_send_tools.patch
    git rm ZeDUI/tools/release/retitle.py ZeDUI/tools/release/make_vdf.py ZeDUI/tools/release/set_preview_gif.ps1 ZeDUI/tools/release/send_page_stable.py ZeDUI/tools/release/RELEASE_1_0_MAP.md ZeDUI/tools/release/RELEASE_CHECKLIST.md
    py ZeDUI/tools/release/release_test.py

On punch-nov30 and main the folder should then be the same, so take it whole: the same `git rm`, then
`git checkout bridges-12 -- ZeDUI/tools/release DEVELOPING.md`. (Today the two lines differ only in send_stable.py,
send_unstable.py and the mod.info link of 8e4974b65; DEVELOPING.md is the same file on all three.)

629 lines in, 1,148 out. After it: NEXT_SESSION_HANDOFF.md lines 20 and 69 and STATE.md line 216 name tools that are gone.

## What is different

- **One table** (`ITEM` in release_1_0.py): each item's id, saved page, branch, cover and who sees it. No other tool
  holds an id. When 1.2 becomes the stable line, the two branches change there and nowhere else.
- **The stage script says what it made.** It writes `stage.json` last (branch, commit, version, number of files). The
  send tools read it and stop when the copy is another branch's or version's, not whole, not committed, holds the
  bridge or a tool, or links to the other item. `-ItemFolder` has no default any more, changes that are in no commit
  stop it (`-AllowDirty` for a look of your own), and it works the same from a worktree.
- **The live page is kept.** A build sends the page as it stands on Steam with only the Version row changed, so what
  Hermit writes there himself is never lost. `--send-page` sends the saved page instead, and stops with each line
  that would be lost until `--page-reviewed`. `--keep-page` sends none.
- **Stable goes to stable, 1.2 to Unstable.** Each tool stops on another branch than its item's. DEVELOPING.md no
  longer says that a stable build also goes to Unstable.
- **A send is only "sent" when SteamCMD said so** (a line "Success." and no line that begins with ERROR), it can't
  wait for a password unseen, and it stops when the Steam app or the game runs.
- **After a good send** the staged copy is taken away, Steam's public record is read until it shows the new version,
  and the tag's command is printed with the commit that was staged. `verify` ends with 1 on any problem.
- **The texts**: more than Steam's 8,000 bytes, a double quote or a word left to fill stops any of them, change notes
  and the Unstable page too.
- DEVELOPING.md's send section is written anew from the tools: 58 lines for 176.

## Tried

- `release_test.py`: 11 tests, each stop above at least once, with a made-up Workshop folder and made-up answers. On
  bridges-12's and on main's copy.
- Staged for real into a folder of its own, both items: 7,672 files from bridges-12 as 1.2.3, 7,591 from main as
  1.1.7, then the plan of each send. The Unstable item file is the same as this morning's real one, row for row, but
  for the order.
- `verify stable unstable` on Steam's record: both public and right (Dec 22, 17:00).
- Not tried: a real upload. The first `--go` should be watched to its end.

## Left as it is

- p1-S8, outside the repo: `Zomboid/Workshop/ZeD-GUI/workshop.txt` still holds the Dec 4 page, and the game's own
  Upload button would send it.
- **The Unstable page still says "This page is unlisted, so new players never see it."** It has been public since
  Dec 17. The page is Hermit's; the saved one (unstable_1.0.bbcode) says the same.
