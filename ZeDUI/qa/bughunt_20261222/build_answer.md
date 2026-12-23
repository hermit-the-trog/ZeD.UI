# Build's answer to the hunt, Dec 22 2026: both lines are frozen

- **The stable line** is this commit on main. **The 1.2 line** is 67ad9a8d3 on bridges-12, on this PC only.
- Nothing more goes into either before the release test and the presses in the game are done. What those turn up is mended after them.
- Nothing is on Steam. The next two are 1.1.8 and 1.2.4, on Hermit's go.

## Done since b6a6c61b0
- The five tried fixes (N18, N17, N15, N16, N14) as they came, with their six sims.
- From `read_of_fixes.md`: craft2-1, 2-2, 2-3; maps2-1; menus-1; guide-1; animals1-1; cards-1; menu1-1; menu2-5; menu2-7; click-1; click-2; the last part of c01-B2 on the stable line. On 1.2 also glue-1, glue-3, still-1, still-2.
- There before: craft1-1 to 1-6; lists-2, 3, 4, 5, 7, 8; cards-3, cards-5; animals2-4; hud1-1; menu1-2; menu2-9; mods-1 and mods-2 (the pick is kept and ZeD picks goes off in the list); compat-1.
- Two places go further than the fix as written: the menus over several picked rows take closed stacks whole too (`ZeD.InventoryPicked.widen`), and the station pages' scroll bars answer a press as Craft's do (`CC.barPress`, `CC.barHold`).
- The windows' kept drawings on 1.2 passed their proof in the game: 34 checks, drawn for real beside kept, call for call.

## Left
- The 19 small ones of the read's section 3.
- mods-1's last part: the words on a conflict card for a copy ZeD picks still holds from before 42.23.
- The tried send tools (`tried_send_tools.patch`): read and put in before the next send.

## Known to fail
- rt_kbmap until p5-B1 is on main, and the rt_hud fade lines in a run without -debug (God Mode stays off).
