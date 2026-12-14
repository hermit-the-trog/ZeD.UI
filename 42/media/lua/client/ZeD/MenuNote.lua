-- ZeD-UI/42/media/lua/client/ZeD/MenuNote.lua
-- ============================================================================
-- THE CHANGE NOTE ON THE MAIN MENU'S DESK. Client; a word list, nothing else.
-- One long note on yellow paper: what this build changed, in up to five short
-- lines. It reads as the room's own note, so it is English on purpose, like the
-- posters and the can — not in the translation files.
-- Each line shows in capitals, ten characters at most (ZeD_MainMenu.lua cuts
-- longer lines at ten; the 3 x 5 pixel face has no lower case). The lines are
-- rewritten by hand for every release from its change notes. The beta number at
-- the top is not here: ZeD_MainMenu.lua reads it off the mod's version
-- (MM.noteHeading).
-- ============================================================================

ZeD = ZeD or {}
-- (1.0.16, Hermit, Dec 2 2026: "The note on the corkboard ... needs to get updated. Version number and add the mod
-- names that we built support for.") The mods supported since 1.0: This Is Your Life (1.0.14), KillCount and
-- WorldMap Name Symbols (1.0.15), Roadworthy (1.0.16). The heading reads V1.0.16 off the staged mod.info.
-- (1.0 had PLEASE / HELP / TRANSLATE, Hermit, Nov 28 2026.)
-- (Hermit, Dec 2 2026: "Put roadworthy first on the list.")
-- (Hermit, Dec 4 2026: "it doesn't say version 1.0.18": the dev copy's 42/mod.info read 1.0.0 since 1.0, the release
-- tools stamping only the staged copy; it now reads the last version sent, 1.0.18, and moves with each release.)
-- (1.0.25, Hermit, Dec 8 2026, the choice "Mods, then One list": the mods supported since the note last changed,
-- newest first: The Coroner, You Are Here: The 1993 Atlas, Atmospheric Looting, Loot Tracker; then Nearby loot's
-- One list. The Dec 4 lines were LIFESTYLE / ROADWORTHY / THIS IS / YOUR LIFE / KILLCOUNT.)
-- (1.1, Hermit, Dec 10 2026, choice 1: the mods 1.1 supports, newest first, then the Nearby loot key)
-- (1.1.1, Dec 11 2026, a bug fix update: its line on top, the last one off, as the rule above; 1.1.2, Dec 11, more
-- bug fixes: BUG FIXES is on top already, so the note stands)
-- (1.1.4, Dec 14 2026: more bug fixes, and One Eyed Trait, the newest mod supported; HIGHLIGHTS drops off)
ZeD.MenuNote = { "BUG FIXES", "ONE EYED", "ARMOR", "NUTRITION", "LIMBER UP" }

return ZeD.MenuNote
