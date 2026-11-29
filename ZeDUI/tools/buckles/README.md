# Profession buckles

One belt buckle per stable profession, for the belt HUD (`ZeD_Belt.lua`). Approved by the director, Oct 15 2026.
See `previews/buckles_sheet_4x.png` and `previews/buckles_on_belt_2x.png`.

## The art

`42/media/textures/ZeD/buckles/buckle_<id>.png`: 25 files, 58 x 40, transparent background.

- One texel per design unit, the same pixel density as the vanilla item icons in the belt boxes.
- `<id>` is what `getDescriptor():getCharacterProfession():getName()` returns: `farmer`, `policeofficer`, `fireofficer`, and so on.
- The 1 px outline and a 1 px contact shadow (alpha 90, right and bottom edges) sit inside the 58 x 40.

## Wiring it in (next code session)

1. `ZeD_Belt.lua`: set `BUCKLE_W` from 38 to 58. `BUCKLE_H` stays 40. The layout already flows from `px(BUCKLE_W)`.
2. `_drawBuckle`: draw the player's buckle instead of the brass frame.
   - Take the id from `getCharacterProfession():getName()` and strip any `namespace:` prefix. A nil or unknown id (modded professions) uses `unemployed`, the plain KENTUCKY plate.
   - Load with `Texture.getSharedTexture(path, 3)`, nearest filtering, the same as the main menu desk (quirk Q205). Cache by id, including misses.
   - Draw at the largest whole multiple of 58 x 40 that fits, `k = math.max(1, math.floor(ZeD.T.scale))`, centred in `self._buckle`, so pixels stay square. Filling the box exactly is the alternative, but it softens at in-between scales. That's the director's call.
   - Keep the old brass frame as the fallback when a texture fails to load.
3. Check pass: a `QABridge` suite that gives the player each of the 25 professions in turn and captures the belt. Put the contact sheet in `ZeDUI/qa/`.

## Regenerating

Needs Python 3 with numpy, scipy and Pillow.

```
python gen_buckles.py --to ../../../42/media/textures/ZeD/buckles     # all 25, straight into the mod
python gen_buckles.py --to out farmer chef                            # just some
python sheet.py ../../../42/media/textures/ZeD/buckles                # rebuild previews/
```

- `PLATES` in `gen_buckles.py` sets each profession's metal and plate shape.
- Each emblem is a function.
- The electrician's spark gap is drawn in `electrician()`; the old fist sprite (`FIST`) is kept but unused.
- `engine.py` holds the metal ramps (sampled from vanilla's medals, coins and badges), the plate shapes, the ribbon and the lighting.
- The belt preview shows vanilla icons in the slots if you first run `pz_unpack.py` on `media/texturepacks/UI2.pack`. Without them the slots render empty.

## Decisions

- **Size:** 58 x 40, the director's pick. The words are part of the design.
- **Burglar:** a stolen wrestling title. Since Nov 28 2026 the centre plate off somebody's championship belt: a wide gold crest pointed at the sides, a blue enamel globe in gold grid lines, six ruby rhinestones set close round it, a polished sunburst fanning out across the gold inside a raised rope border (the director: "more gaudiness"), CHAMP on a red ribbon. The director: rodeo is "too much of a Rockies and West thing"; wrestling was what people watched in 1993. Generic, no real promotion's belt.
- **Unemployed:** the plain KENTUCKY plate. Neither it nor the burglar points to a job, on purpose.
- **Spiffo's:** won, reading BEST FLIPPER and SPIFFOS '91.
- **Metals:**
  - Pewter: farmer, ranger, nurse.
  - Brass: police, unemployed, fire, repairman, veteran.
  - Gold: burglar (blue globe, red stones).
  - Gold plate: doctor, burger flipper.
  - Silver plate: security (oval), chef (a platter with handles, French blue enamel field), tailor, rancher, fitness (a thin frame round a black enamel sign).
  - Steel: construction (round), engineer (bronze equations), metalworker.
  - Bronze: angler (turquoise water).
  - Copper: carpenter, electrician (brass bolt, red ribbon).
  - Black iron with brass ribbons: lumberjack, smither. Garage is a white Kentucky licence plate.
- **Round 2 (Oct 25 2026), five redrawn:**
  - **Veteran:** the heraldic eagle of the game's veteran seal. The wings are raised and built feather by feather, the head is white, and the breast shield has a blue chief and red and white pales. There's an olive branch and arrows.
  - **Fitness:** the Body Chisel Gym & Fitness sign: BODY over CHISEL in heavy cream letters (`BOLD`), a red line through each word, the chisel stroke into the B, GYM&FITNESS under it. The spaces are dropped because the full line is 48 px and the field is 49.
  - **Carpenter:** a bench plane: an iron body, a steel frog, a brass depth wheel, and the knob and tote in the plate's copper.
  - **Tailor:** an old black sewing machine with gold trim, drawn at 105% tall and 8% narrower than that (`tailor(k)`), its bed sitting on the TAILOR ribbon: the ribbon is its base (the director, Nov 28 2026; the wooden base is gone).
  - **Doctor:** a winged caduceus between serif M and D (`SERIF_M`, `SERIF_D`), with no ribbon.
  - **New enamels in `engine.py`:** `blue` and `white`, and an `&` in the 3x5 font.
- **Legibility:** blind-read twice with the words cropped. Everything that failed was redrawn.
- **Final pass (Nov 28 2026):**
  - **Chef:** the knife is a chef's knife, not a hunting knife: a broad blade with a straight spine, a deep heel and the edge curving up to the point, no guard, the handle in line with the spine. The fork and the knife sit 2 px lower, level with the toque, and their handles run 3 px further down. The field is French blue enamel inside the silver rim, CHEF in white on a French blue ribbon (the director: "a French blue, like a Le Cordon Bleu"); `frenchblue` is a new ramp, last in `RAMPS`. The toque band's second pleat from the right is red, the head chef's stripe.
  - **Nurse:** redrawn. Florence Nightingale's lamp in a laurel wreath: a brass oil lamp, an amber stone cut to a flame's shape set in a brass bezel at its spout (the director: a gemstone, not a flame on metal), NURSE in white on a red ribbon. The old cross and RN "shows no respect to nurses at all" (the director); the lamp is nursing's own emblem, the one on the pins nurses are given when they graduate. `amber` is a new ramp in `engine.py`, last in `RAMPS` so every other material keeps its index.
  - **Electrician:** redrawn as a spark gap (the director: the union fist throwing a bolt would not draw at this size). A steel rod comes in from each side through a ribbed porcelain insulator and ends in a point; a white-hot spark jumps the gap in the middle with a tight gold glow and a few sparks. LOCAL 369 on a red ribbon in brass letters. Three slots of falling width (3, 2 and 1 px) are cut through the top edge, a wire gauge, so the union's giveaway is useful too (the director), each with its size stamped under it: 10, 12 and 14, the house wires, widest to narrowest (AWG counts up as the wire gets thinner). They are cut after the rim is raised, with only a thin edge, so the rim does not loop round them. The rods and spark sit low on the plate, under the numbers. The fist sprite (`FIST`, `fist3`) stays in the file, unused.
  - **Garage:** a Kentucky licence plate of 1993 made into a nice buckle (the director: "lean into it"; "a nice belt buckle ... not white"), laid out as the 1988-1998 plate from the director's chart, on a light brushed brass face: KENTUCKY across the top; a thin blue band with a Churchill Downs spire at each end, the county a flicker of white in it; the vanity number WRENCH in blue enamel, 10 px tall, every stroke 2 px (`PLATE_GLYPHS`); Bluegrass State a short stroke of small print low by the foot. A slotted bolt in each corner. No wrenches, no ribbon.
  - **Security:** a wide oval silver plate in place of the round one, so SECURITY sits inside the plate; the star a touch smaller.
  - **Angler:** the field antiqued dark (patina), as a trophy buckle's, so the polished bass stands off it; the bass leaps a little more (20 degrees); a band of turquoise enamel water under the fish, its top rolling in long low waves (the director), in place of the arc under the fish, which read as a stray bar. The jaw opens low on the head, under the eye, as a bass's does.
  - **Forge:** a narrower anvil, its horn shorter, the waist and foot in step (the director: "too wide ... the proportions are off"); the ring at its waist in the ribbon's brass, and the sparks off its face four tiny amber gems; the two bright strokes where the hammer strikes are set with amber too.
  - **Security:** five bronze stars on the silver: the big one in the middle and two smaller ones each side, stepping down and out (the director, after a flashlight and walkie-talkie were tried); SECURITY on a bronze ribbon.
  - **Kentucky:** KENTUCKY on a Kentucky blue ribbon in white letters.
  - **Police:** the POLICE banner in blue enamel, its letters raised in brass (the director); a silver laurel sprig curving up each side of the star, a two-tone badge's wreath: drawn once up the strip of shield beside the star and mirrored, its leaves kept whole (the right one had been a blob, cropped by the narrowing shield).
  - **A little colour** (the director): Ranger's pines in green enamel before a bronze range and RANGER on a yellow ribbon, Farmer's barn in barn red, its doorway open with an amber stone domed like a hay pile in it, a white picket fence by it, and FARMER on a green ribbon in white letters, a larger turquoise stone in Rancher's steer brow (the skull 15 percent larger to hold it, the horns kept), set in a dark shadow ring on a darkened, antiqued field, Welder's hood a classic welding mask from the director's photos (the round helmet looked "too Daft Punk robotic"): a tall rounded oblong, a small lens of dark green glass in a thick raised frame a third of the way down, a black pivot knob at the side, and the arc a light blue four-point star gem, the pair slid 3 px left (`slide_x`), Construction's hard hat in safety yellow. `green` and `yellow` are new ramps, last in `RAMPS`.
  - **Doctor:** the caduceus's snakes in green enamel and a ruby on its finial.
  - **Fire Dept:** the hydrant in safety yellow, Timber's crossed axes behind it in silver (`crossed_axes()`, shared).
  - **Lumber** (the ribbon read TIMBER until Nov 28 2026): a round plate, its edge a circular saw blade in bright steel, 20 teeth all one way (`shape_saw`; the director), the log and both axe heads in bronze on the black iron, the axe handles red; the axes and log drawn smaller to sit on the round plate. The ribbon may hang past the plate's edge: "It is okay for things to go outside of the belt frame" (the director).
  - **Engineer:** a list of common equations in raised bronze letters, like a reference card (the director, after a gear pair and a truss bridge): E=MC2, F=MA, V=IR on the left, W=FD, A=pi R2, P=IV on the right (`EQ_GLYPHS` adds =, pi and a small squared 2 to the stamping font). Its smooth rim carries rulers, a different scale on each edge (inches in sixteenths, centimetres, quarter inches, millimetres), and a driver bit comes out of each cut corner, seen side on so the buckle can be held at its edge for leverage (the director): Phillips, hex, star, flathead, each in a steel collar. The ribbon has no tails here; they would hang into the lower bits.
  - **Tucked behind the ribbon** (the director: the ribbon dominated and the pictures sat high): `LOWER` in `gen_buckles.py` slides a buckle's picture down a few pixels just before its ribbon is drawn (`Buckle.lower(n)`, the bare plate restored behind it), so its foot tucks behind the ribbon. Applied to 15 (Garage became a plate); not Chef, Tailor, Burglar, Electrician, Engineer or the Burger Flipper, which already sit on or behind their ribbon or are laid out round their top.
  - **Construction:** a round plate, its edge a fine-toothed saw blade, 32 shallow teeth (`shape_saw(depth=1.7, teeth=32)`; the director); LOCAL189 (no space, for a narrower ribbon) hangs past it like a banner across a medal.
  - **Chef as a serving platter** (the director): the octagon drawn narrower with a small loop handle out from each side (`shape_platter`); the fork and knife 1 px in.
  - **Softer corners:** Carpenter and Welder, the two square-cornered plates, now round 3 px at the corners (the director: "soften the edges up a little").
  - **Ribbons on top** (the director: shapes bled into them): `ribbon()` clears any pixel colour locked earlier wherever the ribbon covers, and caps the picture's height in the 2 px round the ribbon at the ribbon's own top, so nothing tucked behind it shades it. The ribbon's height is unchanged, so its colour is as before.
