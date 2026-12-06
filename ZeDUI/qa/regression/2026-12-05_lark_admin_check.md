# Lark's hosted-server report, the admin map tools and punch 290 again (QA, Dec 5 2026)

Code: main b5bc61da4 (admin map tools de0f89730, punch 290's hold 2d21ff513). Steam build 42.23.
Setup: QA's local server (mp_server.ps1, now with -Extra for other mods) running ZeD plus Loot Tracker (Workshop
3823828778, id LootTrackerB42); the client joined as the server's admin "zedqa" with zedqa_run -Mp -KeepOpen, first
fullscreen 4K (2026-12-05_lark_mp_keep_4k.md), then windowed 1280x800 (2026-12-05_lark_mp_keep_1280x800.md).
Real mouse and keys through gallery_clicks_lib.ps1 (Clk-Key is new: a key press by its Windows code).
Pictures: Zomboid/Screenshots/qa_lark (not in the repo).

## 1. Turning safe mode on then off mid-game, then Escape (Lark's main report): FAIL, reproduced

| Step | Result |
|---|---|
| Escape before any change | ZeD's pause window, Options in it |
| Options > ZeD setup > Safe mode On > Apply > Back | the game's own pause screen (Resume, Players, Options, Quit, Quit to desktop) |
| In safe mode: Escape > Options | the game's Options; ZeD's setting is under the Mods tab (Safe mode "On: the game's own") |
| Mods tab: Safe mode Off > Apply > Back | the pause backdrop stays (logo, seed, dimmed world) with no menu on it at all |
| Escape, Escape again | the same empty pause screen each time: no Resume, no Options, no Quit |

No error dialog. The log has no error line; it says every screen "is ZeD's again", main menu included.

Cause (read in the running game): the game's Options screen is still open when Apply turns safe mode off, so
takeOver (Overrides/MainMenu.lua:171) puts ZeD's hooks back on it. Back then runs ZeD's close
(ZeD_MainMenuOptions.lua:2408): MM.pauseOpts exists from before, so it calls w:finish() and never the game's
own close, which is what shows MainScreen.bottomPanel again. The panel stays hidden, MM.isUp is false while it is
(ZeD_MainMenu.lua:3050), so afterPrerender keeps ZeD's pause window hidden: every Escape after that shows an
empty pause screen. Showing the panel by hand (MainScreen.instance.bottomPanel:setVisible(true)) brought ZeD's
pause window back at once, with all its buttons (lark_35). The player is left with no way to quit but the
window's close box or Alt+F4. The main menu's own Options likely has the same path (MM.root.optsWin); not tried.

## 2. ZeD's map as admin (also the admin map tools, de0f89730)

| Check | 4K | 1280x800 |
|---|---|---|
| Right-click on empty map: Show cell grid, Show tile grid, Show the whole map, Teleport Here | pass | pass |
| Each switch shows, then hides | pass, but the tile grid draws nothing on Survey even zoomed in (it draws on Paper) | cell grid and whole map pass |
| Switches survive Survey, Color, Paper | pass | not repeated |
| Teleport Here moves the character | pass (10600,9799 to 10882,9654) | not repeated |
| Right-click on a mark: the mark's menu (Delete, Change color, Sharing) | pass | not repeated |
| A paper map read from the inventory: no admin menu | pass | not repeated |
| Not admin (isMapAdmin forced false): no menu | pass | not repeated |
| In safe mode: the game's map with the game's admin menu, plus Loot Tracker's menu and buttons | pass | |

For Build: ZeD's right-click menus never draw a check mark. The switches set option.checkMark, and nothing in
client/ZeD draws it, so a switch that is on looks the same as one that is off (lark_05, lark_1280_04). That holds
for any mod's checked option in a ZeD menu too.

## 3. Loot Tracker with ZeD

| Case | Result |
|---|---|
| Entering a building | a record made for it (12 containers), both ways |
| Safe mode on: click a container in the game's loot window, keep it open 3 s | counted (1 of 12) |
| ZeD on: open a container in ZeD's World window, keep it open 3 s | not counted |
| ZeD on: move the can out of a container (ZeD's move-to-floor button) | counted (2 of 12) |
| ZeD on: the map colors and Loot Tracker's map menu | not there: it only hooks the game's map (ISWorldMap) and mini-map |
| Errors in the log, either way | none (console.txt rolls over with the sound engine's Resampler lines; the full session log was read) |

So with ZeD on, Loot Tracker counts only what is taken out; looking into a container through ZeD's World window,
and its whole map overlay, need ZeD's support (it listens for clicks on the game's loot page buttons,
LT_Clicks.lua). (Take all was refused once because the test character was over its carry weight: the game's
rule, not ZeD's.)

## 4. Punch 290 again (2d21ff513), on the server world, World window on a kitchen counter

| Case | 4K | 1280x800 |
|---|---|---|
| Cancel a list drag over the grass: no menu while held or after, the mark cleared, the item stays | pass | pass |
| Cancel over the World window's title band, then 0.5 s later a right click on the grass: the ground menu opens | pass | pass |

The first look's grass failure is fixed.

## Put back

Game closed, server stopped, the director's ModOptions.ini back (the second launch had copied the first run's test
file over the kept one; its ZeD values matched his Nov 30 copy, and Loot Tracker's lines were taken out),
fontSize=3, window back to 3840x2160, latestSave the director's, lock free, every Loot Tracker copy removed.
