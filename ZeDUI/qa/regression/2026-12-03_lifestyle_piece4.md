# Lifestyle: Hobbies, punch 284 piece 4: Looks in the Character window (QA, Dec 3 2026)

## Recheck on 3432f56c2 (_p4b, 4K and 1280x800): PASS

lsl 61/61, lsa 44/44, lsp 48/48, lss 32/32 at both sizes, no new errors. Pictures: Zomboid/Screenshots/p4b_4k and
p4b_deck. New lsl checks:
- a. Fixed. How beauty works, opened by pad, moves its head to the top of the view with the help under it (head at 0
  at both sizes; lslz_03).
- b. Fixed. After Apply by pad the pad is on Beauty's Show scores (lslz_09). A new pass discards by pad: everything
  back, and the pad is on Show scores too (lslz_13).
- c. Left as it is (Build): a question with no place of its own opens at the pointer, so in play it opens where the
  wardrobe was right-clicked; the script asked with the pointer where it happened to be.

The first pass, on 1a858783b:

Code 1a858783b. Throwaway save ZeD-Shots-LsZed (ZeD_UI and LifestyleHobbies), `lifestyle_side_run.ps1 -Popups`:
lifestyle_side.lua (lss), lifestyle_popups.lua (lsp), lifestyle_ambitions.lua (lsa), then the new lifestyle_looks.lua
(lsl). Run _p4 at 4K fullscreen and 1280x800 windowed. Pictures: Zomboid/Screenshots/p4_4k and p4_deck (lslz_*).

## Verdicts: PASS at both sizes

| script | 4K | 1280x800 |
|---|---|---|
| lss, the side by side's steps | 32/32 | 32/32 |
| lsp, the pop-ups | 48/48 | 48/48 |
| lsa, the Ambitions page | 44/44 | 44/44 |
| lsl, Looks | 57/57 | 57/57 |

No new errors in ZeD's error list. lss now expects, with ZeD, the mod's beauty icon hidden and the wardrobe question as
ZeD's question (it failed on both before the test was changed; that is piece 4 working).

## Build's five points

1. Beauty. Pass.
   - The mod's bottom-right icon is hidden while ZeD's Character window is in use. With the Character window given
     back in ZeD setup it is back at the bottom right, and gone again once put back.
   - Identity has Beauty under Hair and beard. No beauty moodle was lit, so it read "Your surroundings are doing
     nothing to you right now."
   - Show scores (A on it) reads Hide scores, and the mod draws its floor numbers. The test moves the character into
     the drag strip's restroom because outdoors the mod has no floors to number. It numbered 31 floors (lslz_02).
   - Going to another tab turns it off and the numbers go. So does closing the window.
   - How beauty works opens on the mod's help in six parts: Beauty and Aesthetics, Beauty Scores, Beauty Need
     Mechanics, Improving Your Environment, Trait Modifiers, Sandbox Options.
   - Show scores and the fold are pad stops.
2. The Beauty moodle's pointer. Pass, with the hover faked (ZeD's moodle column told the Beauty moodle is under the
   pointer): the numbers show, and go when it is not. The real pointer was not moved.
3. The mirror. Pass. The test runs the mod's own action, what Change Appearance queues; there is no mirror at the
   test site, so the right-click menu itself is not covered.
   - The mod's window does not show. Identity opens with Change Appearance scrolled into view.
   - Folds: Hairstyle (24), Hair color (1), Full Face (7), Lips (6). The character is a clean-shaven man, so there
     is no Beard style or Beard color, and no tattoos (no Ellie's Tattoo Parlor).
   - The missing line reads "Not found nearby: Eye Makeup." (the test leaves the eyeshadow out).
   - By pad: the folds, rows and the foot's three are stops. A row tries the look on and the fold says Changed. Undo
     this change puts it back. Hair color tried on uses no dye. Apply keeps the hairstyle (Braids), the color and the
     lipstick. The lipstick is worn and in the inventory, and the action ends.
   - Hair dye: one Use on Apply, none after. That one Use empties the bottle (1.0 to 0.0); it is the mod's own Apply,
     unchanged.
   - By click: Remove takes the lipstick off. Undo all puts everything back. Discard puts everything back and uses no
     dye.
   - Closing the Character window discards, and so does the action stopping (as walking away stops it).
4. Wardrobe. Pass. Set Casual Clothes asks ZeD's question with the mod's three lines and the mod's own panel does not
   show. No leaves the set empty; Yes saves 18 items (19 worn).
5. No new errors. Pass.

## Sightings for Build

- a. How beauty works opens below the view at both sizes: the fold's head is the last thing in view and its six parts
  are under it (lslz_03 at both sizes). Piece 3's rows now come into view when opened; this fold does not.
- b. After Apply by pad the mirror's section goes and the pad lands on the last trait, Smoker, at the page's foot with
  its note open (4K lslz_09). The Beauty section, now at the place the section was, would be the nearer landing.
- c. The wardrobe question at 4K sits in the middle of the screen, over the character (lslz_12). At 1280x800 it steps
  aside to the bottom-right corner, where it covers the right end of the moodle row (deck lslz_12).

## Not covered

The real pointer on the Beauty moodle, the right-click menus (no mirror or wardrobe at the site), beards, tattoos.
