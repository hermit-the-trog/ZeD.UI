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

## Done (the dress rehearsal, Nov 30 2026, kept as the real 1.0 on Hermit's word)

- ZeD-GUI 1.0 = Workshop 3848812021 and ZeD-GUI: Loadouts = 3848812318, uploaded Hidden from the game by Hermit,
  then dressed by Build through screen control in Steam's own window: the finished pages with the real ids pasted
  (Edit title and description), the galleries (70 and 4 pictures, one file per upload, sorted by file name), the
  threads (six and one, Bug reports pinned on both). The staged workshop.txt files hold the ids.
- Multi-Slot 3841153250 went up Hidden with its 1.0 content and stays Hidden until the release (Hermit). Its staging
  tool writes visibility=public: after each `release_1_0.py ids`, set Workshop/ZeD-MultiSlot/workshop.txt back to
  private.
- The release test passed (A2), and `release_1_0.py check` reads READY.

## Still to do, while the items are Hidden

| # | Step | Who |
|---|---|---|
| 1 | SteamCMD final uploads of ZeD-GUI and Loadouts (the staged Contents with each mod.info linking to its own item, the pages, ZeD-GUI's animated cover) and Multi-Slot's update, still Hidden. SteamCMD signs Steam out on this PC: Hermit exits the game and Steam first | Build |

## Release day, on Hermit's go

| # | Step | Who |
|---|---|---|
| 1 | All three Public, and the beta 3824968485 becomes ZeD-GUI [UNSTABLE]: its own short page (unstable_1.0.bbcode) and the same 1.0 build (one SteamCMD run, `steam-golive --go`) | Build |
| 2 | Required items: Loadouts and Multi-Slot require ZeD-GUI 1.0 (3848812021), Multi-Slot's beta link swapped for it (Add/Remove Required Items; the dialog did not open for Claude's clicks) | Hermit |
| 3 | `release_1_0.py verify`: Steam's public record of all four | Build |
| 4 | The full change list on GitHub, v1.0.0 tags in the three repos, a line to Docs for the README link | Build |

## Lessons from the rehearsal

- The game's uploader reads the page text when the game starts: pages with the real ids are pasted on Steam (or sent
  by SteamCMD) after `ids`, not by a second in-game Upload.
- Steam's gallery picker takes one file per upload: 70 pictures took about 20 minutes. They are done.
- Claude's mouse does not reach the game; the in-game Upload presses are Hermit's.
- With Steam on, the game loads the staged copy, which has no QA bridge: no script can press Upload.
