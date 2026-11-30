# The 1.0 release map (Nov 30 2026)

Three Workshop items go up together, only on the director's go:

| Item | What happens | Its Workshop number |
|---|---|---|
| ZeD-GUI 1.0 | a new item | given by Steam at the first Upload |
| ZeD-GUI: Loadouts | a new item | given by Steam at the first Upload |
| ZeD-GUI: Multi-Slot | update in place, [BETA] dropped | 3841153250 |
| ZeD-GUI [BETA] | stays up as the Unstable channel; new title and first lines | 3824968485 |

The two new items go up Hidden. Their galleries, threads and links go on while nobody can see them, Build checks
every page, and only then do they turn Public. Multi-Slot's update is live the moment it lands, so it goes last.

`release_1_0.py` (beside this file) does the staging, fills in the new numbers and checks the result. It never
uploads and never signs in.

## Where it stands (Nov 30 2026, evening)

- The rehearsal's ZeD-GUI item (3848812021) was deleted on Hermit's word. ZeD-GUI 1.0 gets a fresh upload on release
  day. Workshop/ZeD-GUI/workshop.txt has no id; `stage` was rerun, so its page and mod.info carry placeholders.
- Kept, Hidden: ZeD-GUI: Loadouts 3848812318 (page, 4 pictures, pinned Bug reports, final files and cover sent by
  `steam-final`) and Multi-Slot 3841153250 (1.0 content, final page pasted, change note). Their pages link to the
  deleted item until release day.
- The release test passed (A2); `check` reads READY.

## Release day, on Hermit's go

| # | Step | Who |
|---|---|---|
| 1 | Upload ZeD-GUI from the game's Workshop window (Hidden), then exit the game and Steam | Hermit |
| 2 | `release_1_0.py ids`: the new id into every page, thread and mod link (then set Multi-Slot's workshop.txt back to private) | Build |
| 3 | `steam-final --go` at once: ZeD-GUI's animated cover (Hermit, Nov 30: "the animated GIF is up there ASAP") and the mod links. Still Hidden | Build |
| 4 | Paste ZeD-GUI's page, and Loadouts' and Multi-Slot's pages (their ZeD-GUI link changes), on Steam | Build, screen control |
| 5 | ZeD-GUI's gallery (70 pictures, one per upload, about 20 minutes) and its six threads, Bug reports pinned; then `steam-golive --go`: all three Public, the beta becomes ZeD-GUI [UNSTABLE] with its own page and the 1.0 build | Build |
| 6 | Required items: Loadouts and Multi-Slot require the new ZeD-GUI; Multi-Slot's beta link swapped for it | Hermit |
| 7 | `verify`, the full change list on GitHub, v1.0.0 tags, a line to Docs for the README link | Build |

## Lessons from the rehearsal

- The game's uploader reads the page text when the game starts: pages with the real ids are pasted on Steam (or sent
  by SteamCMD) after `ids`, not by a second in-game Upload.
- Steam's gallery picker takes one file per upload: 70 pictures took about 20 minutes. They are done.
- Claude's mouse does not reach the game; the in-game Upload presses are Hermit's.
- With Steam on, the game loads the staged copy, which has no QA bridge: no script can press Upload.
