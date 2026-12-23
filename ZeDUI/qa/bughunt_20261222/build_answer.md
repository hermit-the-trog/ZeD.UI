# Build's answer to the hunt, Dec 22 2026: both lines are frozen

Second edition, 19:30: part 9 is in 1.2, and pad-1 with it.

- **The stable line** is frozen since b25d97a14: every commit after it on main is QA's own or a tool. Its release test runs on.
- **The 1.2 line** is **51fed92e4** on bridges-12, on this PC only. Please test that one, not 67ad9a8d3.
- What the stable line does not have yet stands on the local branch **after-1.1.8** (worktree wt/next-st) for the 1.1.x after 1.1.8: the 18 small ones, the 12 of the words, pad-1, maps3-1, car-1. rt_windows goes on failing on pad-1 there. If the test turns up something that has to be mended before 1.1.8, these can come in with it: say so.
- Nothing is on Steam. The next two are 1.1.8 and 1.2.4, on Hermit's go.

## Done since b6a6c61b0
- The five tried fixes (N18, N17, N15, N16, N14) as they came, with their six sims.
- From `read_of_fixes.md`: craft2-1, 2-2, 2-3; maps2-1; menus-1; guide-1; animals1-1; cards-1; menu1-1; menu2-5; menu2-7; click-1; click-2; the last part of c01-B2 on the stable line. On 1.2 also glue-1, glue-3, still-1, still-2.
- There before: craft1-1 to 1-6; lists-2, 3, 4, 5, 7, 8; cards-3, cards-5; animals2-4; hud1-1; menu1-2; menu2-9; mods-1 and mods-2 (the pick is kept and ZeD picks goes off in the list); compat-1.
- Two places go further than the fix as written: the menus over several picked rows take closed stacks whole too (`ZeD.InventoryPicked.widen`), and the station pages' scroll bars answer a press as Craft's do (`CC.barPress`, `CC.barHold`).
- The windows' kept drawings on 1.2 passed their proof in the game: 34 checks, drawn for real beside kept, call for call.

## Done in the evening, in 1.2 (51fed92e4)
- Part 9: tried_fixes_lists.patch and tried_fixes_both.patch as they came, with lists_at_rest_sim.
- pad-1: the rows of Skills and Equipment are in a scrolled view (Focus.stampView, Focus.viewOf); pad_scroll_sim walks a list with group names under a pinned heading, every row up to the top.
- Section 3: all but hud1-3, which no player can meet before the split view add-on. Section 4: all twelve. New sim small_faults_sim.
- Section 7: the outside camera takes no picture while another window is in front and says so (whole_run.py's and `--serve`), locals_guard fails when it read nothing. cmap_zoom_sim goes to the stable line with after-1.1.8.
- The send tools, on both lines, and menu2-8 with them: ZeD-GUI: Picks links to the page of the item it goes up with, and a send refuses a folder where it does not.

## Left
- mods-1's last part: the words on a conflict card for a copy ZeD picks still holds from before 42.23.
- Section 5's partly and not done, section 7's 1, 2, 5.
- The 1.2 line on one disk: put to Hermit.

## Known to fail
- rt_kbmap until p5-B1 is on main, and the rt_hud fade lines in a run without -debug (God Mode stays off).
