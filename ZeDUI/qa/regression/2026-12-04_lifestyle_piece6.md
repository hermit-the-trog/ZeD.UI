# Lifestyle: Hobbies, punch 284 piece 6: the hobby windows (QA, Dec 4 2026)

## Rerun on 4c2567ca6 (_p6b, 4K and 1280x800): PASS

lsw 39/39, lsj 77/77, lsd 38/38 at both sizes, no new errors. Pictures: Zomboid/Screenshots/p6b_4k and p6b_deck
(lswz_*, lsjz_*, lsdz_*). The game alone (new, `lifestyle_hobbies_van.txt`, lsb): 9/9 at both sizes, pictures in
p6before_4k and p6before_deck (lsbv_*). Hermit's report with every picture, before and after, for pieces 1 to 6:
the artifact "Lifestyle in ZeD" (claude.ai, private).

## Hermit's calls (Dec 4, 09:20)

His answers to the report's three questions, "1,2,1", sent to Build at 09:30:
1. Single-player naming (sighting a): ZeD asks anyway, the title then the description, right after the piece is
   made. To check when Build hands it over, at both sizes: a painting and a sculpture finished through the mod's own
   chain ask both; Cancel on the title leaves the piece as made; the new piece's card shows both. In multiplayer the
   mod's own message still comes, so it must ask once, not twice.
2. The Lifestyle folder's music (piece 5): Build looks into it. See the piece 5 notes.
3. The DJ deck over the belt at 1280x800 (sighting e): leave it.

The first run (_p6, 23:53 and 23:56) failed one check in each script, all three the tests', fixed in the tests:
- lsj "the mod's Disco songs are there | 0 songs". The playlist's songs come from the custom lists
  (JukeboxTracksCustom), which only True Music or a track pack fills. The test now fills the empty lists the way an
  add-on does (JukeboxCustomTracksLoader's shape, from the base tracks: Disco 15, Pop 74, Rock 35 and so on) and
  empties them after.
- lsd "K1. every control is on the deck | 2 outside". The two platters' boxes run past the deck's foot (sighting c).
  K1 now checks each control's middle, and lists the ones whose box runs past an edge.
- lsw "N1. finishing a painting (the mod's own chain) asks ZeD's question | no question". In single player the mod's
  chain stops before its name step (sighting a). The test logs how far the chain got, then runs the mod's name step
  itself (AuthorPainting.createPaintingName, what OpenArtworkReview runs).

## Verdicts

| size | lsw art | lsj playlists | lsd DJ deck | lsb the game alone |
|---|---|---|---|---|
| 4K | 39/39 | 77/77 | 38/38 | 9/9 |
| 1280x800 | 39/39 | 77/77 | 38/38 | 9/9 |

## Build's three parts

1. Art review. Pass.
   - Artwork Details opens the piece's card in the World window: the picture beside its facts, then the description
     ("Sunday at the Strip", Excellent, lswz_01). A piece with no name reads its item name ("Glasses", Poor, lswz_02).
     The mod's Artwork Review window does not show.
   - Naming: the title question with the made name filled in ("Glasses (1/1)", lswz_03), then the description
     question, four lines, may be left empty (lswz_04). The new piece's card shows both ("Night Swim at Rosewood",
     lswz_05). Cancel on the title leaves the piece as made.
   - The game alone: the mod's Artwork Review window for both (lsbv_01, lsbv_02), 440x590, whole on the screen at both
     sizes.
2. Playlists. Pass.
   - Manage Playlists opens My Playlists (lsjz_01): the four playlists as tabs, the styles down the left, Find and the
     songs, the playlist on the right, the band with Cancel and Save. Listen plays (disco11 Playing). The second tab
     keeps the mod's 20 letters ("Road Trip Mixtape Fo", lsjz_02).
   - By pad: it lands on the first song (A Add, X Listen, B Cancel, lsjz_03); on a playlist's song A Remove, X Stop
     (lsjz_04); TM/CUSTOM shut without True Music with the mod's reason (A Choose, B Cancel, lsjz_05); the name box
     brings the pad keyboard (lsjz_06).
   - Import over a playlist with songs asks ZeD's question in the mod's lines, No and Yes (lsjz_07).
   - The game alone: the mod's window 645x390 and its import question 320x260 (lsbv_03, lsbv_04).
3. DJ deck. Pass.
   - Under the character's feet at 4K (lsdz_01), following the zoom (lsdz_02). At 1280x800 at the screen's foot over
     the belt (deck lsdz_01).
   - By pad: the deck takes the pad as it goes up; the strip names the control with its prompts (Kick: A Press,
     X Record Loop, B Close, lsdz_03); the D-pad walks all 51 (Snap, lsdz_04); the left platter is a stop (Disc
     Scratch: A Press, B Close, lsdz_05). B closes the deck (P5).
   - The game alone: the mod's deck at 1490,1340 at 4K and 210,480 at 1280x800, whole on the screen (lsbv_05).

## Sightings for Build

- a. In single player a finished painting or sculpture is never named, with or without ZeD. LSCanvasAction:perform and
  LSSculptingNewAction send CreateArtworkItem; LS_Commands makes the piece and sends OpenArtworkReview back with
  sendServerCommand, which never reaches the client in single player, so AuthorPainting.createPaintingName never runs.
  lsw N0: "the piece made yes, its name step reached no", three pieces of three, at both sizes. The game alone (lsb 2):
  "the piece made yes, its naming window came no (after 3.1 s)". Run directly, ZeD's two questions work (N1 to N6).
  Hermit's call (the report's question 1): ask anyway in single player, or leave it as the mod does.
- b. The pointing hand never shows on the deck. The Controller highlight everyone starts with is the hand
  (Settings.lua focusStyle, item 1; the QA save has 1). In hand mode ZeD_FocusPaint's FP.mark paints only the faint
  hover fill under the element (paintUnder) and the hand comes in the overlay pass, FP.drawOverlay, which a HUD panel
  calls at the end of its render (ZeD.Focus.drawOverlay(self, self)). LifestyleHobbies_DJ.lua 235-237 calls
  ZeD.Focus.mark only, so only the fill shows: on Snap the control's mean color moves from 102,105,101 to 98,106,101
  (lsdz_04; zoomed in the report). The strip's name is the only clear sign of where the pad is.
- c. The platters' boxes run 40 px past the deck's foot: Disc Scratch 5 at 0,70 220x290 and Disc Scratch 6 at
  640,70 220x290 on a deck 320 tall, so the focus mark on a platter reaches into the strip.
- d. The deck's Close (stop 51) has no name for the strip (DJ.nameOf gives nothing; lsd K1).
- e. A note to correct, nothing to change: Build's notes say the mod's own spot runs past the bottom at 1080 and 800
  tall. The mod asks for y 660 at 800 tall (foot 980), but the game's keep-on-screen rule (ISUIElement:setY for a
  top-level element) pulls it to 480, so with the game alone the deck shows whole at the screen's foot, over the
  hotbar (deck lsbv_05). With ZeD it is the same spot, over the belt, which shows faintly through the deck's lower
  edge (deck lsdz_01; the report's question 3).

## Notes

- New: `lifestyle_hobbies_before.lua` (lsb) and `lifestyle_hobbies_van.txt` photograph the mod's own art review,
  naming window, playlists, import question and deck with ZeD off; `lifestyle_side_run.ps1 -ManVan <manifest>` runs a
  manifest on the game-alone save. The game-alone run shows QA's console at the bottom left (it is not ZeD's).
- Not covered: True Music's TM/CUSTOM list itself (no True Music), multiplayer (where the mod's naming window does
  come), a real controller's sticks on the deck (the D-pad and buttons are driven by the test), the deck's sounds.
