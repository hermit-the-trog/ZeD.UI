# Window timings follow-up (Dec 7, on 296ddc256)

Build's three gaps from `2026-12-07_win_timing_summary.md`, re-timed at 4K in the plain world with the real mouse and
keyboard (`tools/qa/wt_prof.lua`): each sequence 8 times with ZeD (tries 1 to 5 with the Context menu setting on the
icon strip, 6 to 8 on the List) and 8 times on the game's own windows. Raw lines: `2026-12-07_win_timing_followup_4k.txt`.

## 1. The close box (Build's fix 1daf17a9f)

| | After the release |
|---|---|
| ZeD before the fix | 47 to 108 ms |
| ZeD now | 0, 0, 13, 16, 20, 22, 29 ms (one try the game missed the click) |
| The game | same frame, 8 of 8 |

Pin and unpin: same frame, 8 of 8, both.

## 2. The right-click menu

From the press: ZeD 157, 114, 98, 112, 99 ms (icon strip), 100, 102, 105 ms (List); the game 101, 97, 101, 101 ms.
Only the first menu of the session is slower, and only the first one has the long frame (88 ms; after it 33 to 39 ms,
the game 30 to 35 ms). The single menu in each earlier run was always a first one.

Pieces of that first menu, ms: the world menu's createMenu 30 (later 16 to 22; the game's 16 to 20 every time),
inside it the OnFillWorldObjectContextMenu pass 0 to 2 (Appliances 0, FurniturePlace 0), ISContextMenu's first
prerender 35, of which Registry.buildActionsFromVanilla 34 (later 0); applyPins 0, addDefaultOptions 0, the menu's
new, initialise and open 0 to 3, its own first prerender 0 to 2 and render 0, ZeD.Halves.worldPress 0 to 1.
(MenuGuess.pick does not run on a world menu; ZeD_HintStrip's right-press handler is a local, not timed.)
The List and the icon strip cost the same after the first menu.

## 3. The first step of a walk

From the tile click to the first step: ZeD 325, 290, 282 ms; the game 286, 268, 284, 300 ms. About 15 ms apart,
inside the spread: the earlier 0.1 s gap came from one try each, and the game's tries ran short that time.

## Test notes

- With the icon strip the test cannot find Walk to's place on screen (it clicked the game's hidden menu), so the
  ZeD walk tries are the three on the List.
- The game's last four tries opened no menu after its fourth walk (the right press arrived; the game made no menu).
  The four before it are used.
