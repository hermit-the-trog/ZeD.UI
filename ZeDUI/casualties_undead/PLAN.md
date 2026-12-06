# ZeD-GUI: Casualties Undead, the add-on plan

Dec 6 2026. A separate optional mod that redraws Casualties Undead's medical minigames in ZeD-GUI's pixel-art look and adds controller play. It needs both ZeD-GUI and Casualties Undead (Workshop 3805748433, mod id `CasualtiesUndead`). Nothing of it goes into ZeD-GUI itself; at most a small hook stays there.

Nothing is built in the game yet. Hermit talks to the three developers first, with the showcase below.

## The showcase

`ZeDUI/mockups/zed_cu_stitching_v1.html`, one file that opens in any browser and can be sent as is.

- Their stitching game with their rules: the same steps (push in at the upper mark, draw under the cut to the lower mark, pull snug), the same limits (how far off the line tears, the snug band, the 70 second clock, 4 stitches or 5 on a deep wound, the speed rule without a needle holder) scaled to a 200 by 200 pixel stage.
- Their shared window redrawn as a ZeD window: title bar, the stage, a vitals card (heart rate, trace, pain, blood loss), a patient card with ZeD's own 1.0 body figure showing the wound (bleeding, then stitched), a stitches card (progress, quality, tearing), the help band at the foot and keycaps.
- Pixel art drawn for the page: the arm, the cut closing as stitches go in, thread and knots, the curved needle, drops of blood. A first pass for Hermit to redraw.
- Controller: left stick moves the needle, hold A to stitch, X puts the needle on the mark, and on the last step how far the stick leans is how hard the thread pulls. B stops. The prompts at the foot switch between mouse, keys and controller to whatever was used last, with ZeD's own pixel button pictures.
- Dark and Light themes and the nine accents, as in ZeD setup.
- Built by `build_mockup.py` from `stitching_src.html` (it inlines ZeD's body figure pictures). None of their art or code is in it.

## How the add-on would hook in

Their 25 minigames share one window class, `ISMinigameBaseUI` (2,838 lines), and each game is a small class on top of it. That makes the add-on small:

- Art: every picture loads through one function and one folder setting (`ISMinigameBaseUI.ART` and `ISMinigameBaseUI.art(name)`). The add-on points that folder at its own pixel kit, file for file under the same names, so their games draw ZeD's pictures without a line of their code changed. Pictures keep their shapes where their code depends on them (the list is in the notes' inventory, section 5).
- Window: the frame, header, footer, heart monitor, patient card, result banner and how-to card are each one function on the base (`drawFrame`, `drawHeader`, `drawFooter`, `drawHeartMonitor`, `drawCasePanel`, `drawResultBanner`, `drawHowTo`). The add-on replaces those with ZeD's own window parts, theme and text size included.
- Controller: the base reads the pointer in one place (`self.mx = self:getMouseX()`) and takes the button through `onMouseDown` and `onMouseUp`. The add-on gives the window a stick-driven pointer, A as the left button and B as the right, the same way ZeD already does for its windows. A short table per game adds the extras: where X jumps to, and which steps pull by leaning the stick.
- Safety: if either mod is missing, or their base no longer has the functions above, the add-on does nothing and their own look stays. Nothing is saved, so taking the add-on off mid-game is harmless.

The best version of this is a small hook agreed with the developers, so an update on their side never breaks it. That is a question for Hermit's letter, not something to build around them.

## Folder layout

Its own repo, like `ZeD-Loadouts`:

```
ZeD-CasualtiesUndead/
  42/
    mod.info                id=ZeDCasualtiesUndead, require=\ZeD_UI,\CasualtiesUndead, loadModAfter=CasualtiesUndead
    icon.png  poster.png
    media/
      lua/client/ZeDCU/
        Boot.lua            checks both mods and the base's shape; otherwise does nothing
        Art.lua             points their picture folder at the kit
        Window.lua          the shared window in ZeD's parts
        Pad.lua             the stick pointer, A and B, X to the mark, lean to pull, the prompts
        Games/<Game>.lua    per game, only what differs: marks, words, any extra drawing
        Options.lua         in ZeD setup: the hand on or off; shake and flashes off by default
      lua/shared/Translate/ our own words only, in ZeD's 28 languages
      textures/ZeDCU/Minigame/   the pixel kit, same file names as theirs
  common/
  art/                      Hermit's layered working files (not shipped)
  tests/                    sims like Loadouts': ZeD alone, both mods, every picture name present
  tools/stage_workshop.py
  workshop/                 description.bbcode, preview.png
```

## The shared kit

From the notes' inventory (section 5), one style and one scale for everything, drawn once and used by many games:

- Limbs seen from the side, no scars drawn in: forearm with hand, upper arm, thigh, lower leg with foot; a round end view; a stump. A separate scar layer for the low-mood scene.
- A profile head that works upright and tipped back (airway, pills).
- Wounds at fixed lengths instead of one stretched cut; a healed scar, a puncture, a bullet hole, a burn, a bruise, blood pools at a few sizes, a drip, a drop.
- One meat-and-bone cross-section with vessels, open and sealed (amputation and cautery).
- Tools at one scale: tweezers, scissors, scalpel, knife (and hot), saw, suture needle, syringe, pill bottle, disinfectant bottle, swab and cloth.
- Dressings: gauze strip and roll, folded pad, cloth tails, knot, plaster with tabs, splint board, tourniquet strap and rod, buckle, clip.
- The hand in four poses (open, gripping, fist, pointing), shared by every game.
- Window parts come from ZeD itself: bars, the vertical gauge with its band, the mark ring, the dashed guide, arrows, tag chips. The heart and body figure are ZeD's.

## Order of the games

Each step reuses the kit from the one before.

1. The shared window and the controller. This alone changes all 25 games.
2. Stitching (the showcase) and taking stitches out: forearm, cut, needle, thread, scissors, tweezers.
3. The everyday dressings: bandage roll, taking a dressing off, adhesive bandage, rag on a wound.
4. Cleaning a wound, burn care, poultice: bottle, swab, cloth, the burn.
5. Medicine: injection, pills, airway: syringe, pill bottle, the head.
6. Foreign objects and bones: glass (and debriding), bullet, setting a joint, splint removal, tourniquet.
7. Surgery: fasciotomy, amputation (and skull drilling), cautery, fitting a prosthetic, the crude prosthetic, defibrillation.
8. Dissection and the low-mood episode, last. The low-mood scene shows self-harm; ask the developers how they want it handled before redrawing it.
9. Their panels (vitals, to-do list, bedside panel, mood icons, the amputee figure) after the games, and only where ZeD has no match already.

## Sizing

- Build: the shared window and controller about 2 days; then about half a day of code per game, plus Hermit's art time. All 25 games, roughly 3 weeks of code.
- Test: about an hour in the game per group of games (mouse and controller), plus a run with ZeD alone and one with both mods each time.
- Performance: no cost of its own. The games already draw every frame; the add-on swaps what they draw. The pixel pictures are smaller than theirs, so less memory.
- Keep it simple: one folder setting for the art and a handful of replaced draw functions. No copy of their games and no rules changed: their difficulty stays theirs.

## For Hermit's letter (his words, not mine to send)

Things worth asking the developers:

- Are they happy for the games to be redrawn and given controller play in a separate add-on, with credit to them on its page?
- Would they keep the picture folder setting and the window's draw functions as a stable hook, or add a small one for it?
- Would they rather take the controller support into their own mod, so every player gets it?
- How do they want the low-mood scene handled?
