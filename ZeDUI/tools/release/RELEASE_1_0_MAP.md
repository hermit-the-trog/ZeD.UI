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

## Before the go

| # | Step | Who | Checked by |
|---|---|---|---|
| A | Everything for 1.0 committed and pushed in all three repos | Build | `release_1_0.py check` |
| A2 | The release test on main, after the last merge (both sizes, about 10 minutes each) | QA | its report: PASS |
| B | The dry run: `release_1_0.py check` says READY | Build | its own report |
| C | Stage ZeD-GUI 1.0 and Loadouts, both Hidden: `release_1_0.py stage` | Build | `check` lists both as staged |
| D | Steam's downloaded copy of ZeD (the beta) moved aside, so the game loads 1.0 from the mods folder (QA's `gallery_v4_steam_upload_run.ps1` does the same) | Build or QA | the desk's corkboard reads 1.0 |

## The go (about an hour, the director at the PC)

| # | Step | Who | Checked by |
|---|---|---|---|
| 1 | Start Steam, then the game normally (no -debug) | Director | main menu shows |
| 2 | Workshop window: pick ZeD-GUI. Who can see it: Hidden. Tags: Build 42, Interface, QoL. What goes up: green. Upload, then Upload again to confirm | Director | Steam's answer in the window; the number lands in Workshop/ZeD-GUI/workshop.txt |
| 3 | Same for ZeD-Loadouts | Director | the same |
| 4 | Quit the game. `release_1_0.py ids` fills both new numbers into every page, thread and the Unstable lines, points each staged mod.info's link at its own new item, and stages Multi-Slot with ZeD-GUI's number | Build | each page "complete" |
| 5 | Start the game again and Upload ZeD-GUI and Loadouts once more: this carries the finished pages and the right links. Still Hidden | Director | step 10 |
| 6 | Gallery: Add/edit images. ZeD-GUI: all 70 from gallery/upload_1_0, in file-name order. Loadouts: the Jon Zomboid screens in ZeD-Loadouts/workshop/gallery (its session) | Director, or Build with screen control | step 10 |
| 7 | Required items: Loadouts needs ZeD-GUI 1.0 | Director | step 10 |
| 8 | Discussions: post the threads from release_1_0/thread_*.txt; pin Bug reports on both items | Director, or Build with screen control | step 10 |
| 9 | ZeD-GUI's animated cover: `set_preview_gif.ps1 -ItemId <new number>` (SteamCMD; signs the Steam app out on this PC, so it comes after the game work) | Build | the cover moves in the Workshop list |
| 10 | The check, still Hidden: title, size, tags, cover, page text and pictures, gallery count and order, required item, threads and the pin, on both pages | Build | a written checklist the director signs off |
| 11 | Turn ZeD-GUI 1.0 and Loadouts Public (Visibility on each item page) | Director | step 14 |
| 12 | Multi-Slot: SteamCMD upload to 3841153250, as on Nov 16; then its required item changes from the beta to ZeD-GUI 1.0 | Build (upload), Director (required item) | step 14 |
| 13 | The beta becomes the Unstable channel: title "ZeD-GUI [UNSTABLE]", release_1_0/beta_unstable_top.bbcode added at the top of its page | Director | step 14 |
| 14 | `release_1_0.py verify`: Steam's public record of all four items (public, titles, sizes, tags, page text) | Build | ALL PUBLIC AND RIGHT |
| 15 | Wrap up: tag v1.0.0 in the three repos, remove the staged Contents folders (workshop.txt stays), put Steam's ZeD copy back | Build | git tags pushed |

## A rehearsal, if wanted

Steps 2 to 10 can be rehearsed on a throwaway Hidden item first (the Mod Template folder): upload it Hidden, add a
picture and a thread, check the page, then delete the item. It proves the clicks and the screen control on Steam's
pages without touching the real items. It needs Steam and the director's yes, and it makes and deletes one item on
his account.
