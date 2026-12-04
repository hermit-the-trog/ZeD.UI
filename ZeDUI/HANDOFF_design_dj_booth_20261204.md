# Handoff: Design to Build, Lifestyle's DJ deck as ZeD's own gear (Dec 4 2026)

Nothing in 42/ was touched, and nothing is committed: Build installs, commits and runs the checks. Everything is staged
in `ZeDUI/art/dj_booth_20261204/`:
- `plate/booth_base.png`: the whole booth at rest, 776 x 358 at 1x (the records still, the arms on their rests);
- `plate/sprites/*.png`: 105 state pictures, each cut to the part that changes, to lay over the base;
- `plate/plate.json`: the size, every sprite's place (x, y, w, h at 1x) and every control's box with its name in
  the mod's words and what it does in the mod;
- `mock/zed_dj_booth_v2.html`: the clickable mockup Hermit passed (open it in a browser; the arrow keys, Enter, X and
  Escape stand in for the pad); `mock/booth_playing.png` and `_2x`: the booth while it plays;
- `source/`: the generator (`make_dj_booth_v2.py`, on `tools/physpx` and `tools/dashpx`) and the page's template.
  To change the art, change the generator in `ZeDUI/mockups/`, run `py make_dj_booth_v2.py`, then pack again.

**Made against main at `8e4b6639b`, Dec 4 13:44** (QA's final test of Unstable 1.0.18). 1.0.18 is frozen for its
upload: build this after the upload, or in a worktree that stays off main until then.

This replaces the Dec 3 call for the deck (punch 284, piece 6: "the DJ soundboard stays the mod's deck, drawn as
gear"). The mod's art goes; ZeD draws the deck. What piece 6 built stays: where the deck sits (under the feet, else
over the head, else the screen's foot, following the zoom), the pad's walk, the strip and its prompts, safe mode.

## The director's calls

The notes, verbatim, in order:

> can we mockup a new DJ booth for Lifestyle support? in our own pixel graphic appliance plate look. should we start
> with some research on real DJ gear from the era?

> No, those headphones do not read well. No, those headphones are way too small. A button is like a fingernail. A
> head is like a lot of fingernails size. Don't show headphones, that is.

> And there was a question about a Denon CD player. Yes.

> Mixers / Fix the tone arm. / Pick a random number, not 93.

> The road cases don't look right. Perspective and where the hardware is, where the corner hardware is. It doesn't
> have to, you don't have to use road cases.

> Can the CD player move somewhere else? I'd like it to be just 2 rows, not 3 rows.

> build everything to fit the space. So the mixer should be as wide as the CD. Just fill the spaces. make sure that
> the axis or the pivot point of the arm is not touching the side of the platter. It shouldn't be that close to the
> platter.

> Can the turntable be a TK120 model number?

> Can the Technique logo be just title case, not all caps?

> platter mats

With the mats he picked a bare mat on one deck (a DJ between records) and the rubber mat with raised rings. Then:

> Add the road case around the whole thing, just like in version 1. Add it to version 2, and then pack it up, and
> I'll send it over to build

His reference photos (Technics and Audio-Technica turntables, the AT-MX33G mixer, Roland SPD-8 and MS-1, Yamaha RY10,
an Audio-Technica tonearm, rubber platter mats) shaped each piece; the brands are our own: Teknique, Audiotronica,
Dennon, Rowland, Yamada.

## What the player sees

Playing a DJ booth puts up one plate: a black tolex coffin road case with an aluminium edge and chrome ball corners.
Two rows inside it, edge to edge:

- **Top row:** two silver Teknique TK120 direct-drive turntables (an aluminium platter with strobe dots, a black
  rubber mat, the Audio-Technica J arm on a round base clear of the platter, the pitch slider, start and stop, 33 and
  45). Deck A has a record (red label); deck B is between records, its bare mat showing its rings, its arm on the
  rest. Between them the Audiotronica DM-27 disco mixer, and under it the Dennon DN-260F dual CD player's controller
  (the drawers are in a rack under the table, not drawn).
- **Front row, on the case's lip:** the Rowland PD-8 drum pads (cream, eight pads), the Rowland MS-5 sampler (the
  loops), the Yamada RY-14 rhythm programmer (tempo and the eight effects pads) and the light controller (six
  rockers).

Every control of the mod's deck has a place. Where each went (`plate.json` has the boxes):

| On the plate | The mod's control |
|---|---|
| the two records | Disc Scratch (the two discs) |
| each CD half's TRACK back and forward | Change the song (the mod's song arrows); the CD's LCD counts the track |
| the rhythm programmer's TEMPO down and up | Slow down, Speed up; its LCD shows the speed, 0 to 4 |
| the rhythm programmer's MISS lamp | a missed beat (the mod's red 0) |
| the sampler's keys 1 to 4 | the four loop switches (Drumbeats, Dreamscape, Electrobeats, Lofi; Requires Music 2, 4, 6, 8); the key's lamp is lit while that mode is on |
| the sampler's BANK A to D | the small loop keys of the mode last switched on (Drumbeats has A to C); its LCD reads the mode and loop, e.g. ELECTRO:B |
| the sampler's STOP, CUSTOM and red REC | Stop Loop, Custom Loop, Record Loop (Requires Music 5); MEMORY lamps 1 to 3 count the recorded loops |
| the drum pads | Kick, Electric Kick, Safari Kick, Snare, Electric Snare, Snap, Clap, Open Hat |
| the effects pads | Rewind, Woosh, Impact, Crowd, War, Synth, Airhorn, Sirens |
| the light rockers | Light Scheme 1 to 6; the FLOOR lamp is green with a Disco Floor in the room, and every lamp red without one |
| the close box | Close (System 7's close box, top left above the case, as on every ZeD pop-out) |

Part of the look only: the whole mixer (talk, mic, PFL, monitor, inputs, direct, the equalizer, master, booth, the
crossfader), the turntables' pitch sliders and buttons, the CD's cue, play, jog wheels and pitch sliders. The mixer's
LED meters dance while the records play.

## What moves (the sprites)

Each sprite is the part of the plate that changes, at its place over the base:

- `arm_0`: deck A's arm down on the record (shown while the records play). Deck B has no arm sprite: no record.
- `label_0_1` to `label_0_7`: deck A's label turned 45 degrees a step (33 rpm is a step every 227 ms; a scratch rocks
  it back and forth).
- `speed_1` to `speed_4`, `fail`: the tempo digit and the MISS lamp.
- `track_0_2` to `track_0_9`, `track_1_2` to `track_1_9`: each CD half's track number (TR01 is on the base).
- `meterL_1` to `meterL_12`, `meterR_1` to `meterR_12`: the mixer's meters.
- `lcd_*`: the sampler's LCD texts (LOOP:- is on the base). Build may draw these live in the LCD's ink instead.
- `mode_0` to `mode_3`, `mem_1` to `mem_3`, `rec`: the sampler's lamps.
- `pad_drum_*`, `pad_fx_*`: a pad pressed (sunk and darker for about 160 ms).
- `light_0` to `light_5`: a rocker down and its lamp lit; `nofloor`: every light lamp and the FLOOR lamp red.

## Open for Hermit (Build asks before building)

1. Deck B's record: the mockup keeps its Disc Scratch box (the strip reads "Disc Scratch (between records)") and
   nothing turns. Does scratching deck B do the mod's scratch anyway, or is deck B's box left out while it is bare?
2. Is deck B always between records, or does a record go on it at some point (for instance while a loop plays)?

## For Build and QA

- Size: the mod's deck is 320 px tall; the plate is 776 x 358 at 1x, drawn at a whole multiple with nearest
  filtering (`ZeD.Px`). Piece 6's placement rules stand; QA's look checks it at 4K and 1280x800.
- The mockup was checked in a browser only (no errors; every control answers). Nothing has run in the game.

## Built (Build, Dec 4 2026, punch 287)

- The two questions went to Hermit. He asked how the mod works; the mod has a record on both turntables at all times, and a click on either scratches. His answer: "A record on both decks." The generator now draws deck B with a record (blue label), its arm and its turning label (`bare=()`); the plate's names say Disc Scratch for both.
- `py make_dj_booth_v2.py` then `py make_dj_booth_v2.py pack` writes the game's copy: `42/media/textures/ZeD/physpx/djbooth/` (the base and 113 state pictures) and `ModSupport/LifestyleHobbies_DJBoothPx.lua`. The package in `ZeDUI/art/dj_booth_20261204/` stays as Design handed it (deck B bare).
- `ModSupport/LifestyleHobbies_DJ.lua` draws the plate in place of the mod's art. The mod's children stay, hidden, and each control calls the matching child's own handler. A right click (or X) on a pad runs the mod's recorder on that pad. The MEMORY lamps follow the mod's own three. In safe mode the deck goes back to the mod's size and art. lifestyle_dj_sim: 81 checks.
