# Host a game, Steam on (punch 309) - Dec 10 2026, 1:56 to 2:20 PM

**Pass.** Hosting works from ZeD's Host screen on 42.23.0-RC4 with Steam on, with the dev copy of ZeD (mod.info 1.2, which has 358261d93). Not reproduced: Ache's "Can't host a game with this mod enabled".

4K, UI scale 1.75x, sound off, real mouse clicks and keys (the bridge only read states and took pictures). `getSteamModeActive()` true. Both Workshop copies of ZeD were moved out of the download folder for the run so that the dev copy loaded, then put back.

| | Step | Result |
|---|---|---|
| 1 | Host with nothing set up (the game's own "servertest"), Start | Pass: server up in about 40 s, game connected. The server has no mods (the game's own default), so ZeD is dropped on the way in. Not followed past the connect: with ZeD gone the bridge could not look. |
| 2 | Manage settings, New, name typed, Next, Choose Mods, ZeD-GUI ticked, Accept, Next, Save, Back | Pass: `Mods=ZeD_UI` in the new server's ini, the new name in the Host list |
| 3 | That server, Start, spawn, traits, character, Play | Pass: in the world, `isClient` true, `isCoopHost` true, ZeD loaded (about 24 s of loading) |
| 4 | Save and quit to the menu | Pass: the server process ended, main menu back with ZeD |
| 5 | Host, Back, Host again | Pass: main menu both ways |
| 6 | Manage settings, Edit, PauseEmpty off, Save, Back | Pass: Host screen back with the same server picked; the ini says `PauseEmpty=false` |
| 7 | Start once (now an old world) | Pass: one server process the whole way, same character in the same spot, `PauseEmpty` false in the running server |
| 8 | Quit to desktop from the hosted game | Pass: game and server both closed within 8 s |

No "not available to mods" line anywhere. The mods page error below is the only ZeD error.

## Found

1. **A Lua error on the server's mods page** (small, caught). `ZeD_ModOrder.lua:240`, `attempted index: getName of non-table: null`, three times when Choose Mods opened for a server that had not been edited yet. `pageEdit.settings` is only set after the mods page (vanilla ServerSettingsScreen.lua:3100); while the mods page is up the server is in `pageEdit.chooseModsWindow.settings` (:2057, :2349). So pins and separators go under "@list server settings" for every server instead of under its name, and the Lua console counts errors.
2. **A new server starts with no mods**, and ZeD does not say that it will be off in there. The game's own rule (`setDefaultsFromSingleplayer` returns at once), but someone who presses Host and Start with ZeD on ends up in the game's plain interface. Not a bug; one for Hermit if Ache meant this.

## Not tested

- The Workshop copy of ZeD itself on a server (a Workshop number in the server's list, which the server then asks Steam for). The run used the dev copy, so `WorkshopItems` stayed empty.
- The live 1.1 (without the fix) on RC4, RC3 with the fix, and a second player joining.
- The controller, and 1280x800.

## Put back

Both servers' settings, worlds and databases, the server's backups folder and coop-console.txt removed (all made by this run). Workshop copies, host.ini, options.ini (volumes), autoload and the lock back as they were.
