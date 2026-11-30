# The 1.0 caption and text pass (Build, Nov 29 2026)

The book's printed text, captions and notes brought up to the shipping game while QA retakes every picture in the
new world (summer, West Point, a pickup). Sources: `layout_v1/spreads_v1` (now 62 chapters), `layout_v1/fact/fact.json`.
The text before this pass is kept in `layout_v1/spreads_v1_before_1.0` (edited text, old numbering) and in the main
checkout's untracked `layout_v1/spreads_v1` (the original).

## What changed

- Loadouts (old chapter 25) leaves the book. Its spread is kept in `v1_plan/loadouts_page/25_loadouts.json` for the
  Loadouts Workshop page. Chapters 26 to 63 are now 25 to 62; every chapter, figure, table and page number and every
  "Chapter N" reference was renumbered (`order_v3.json`, `reorder.py`; 0 broken references). `layout_v1/BREAKS.py`
  and `REORDER.md` were rewritten to match.
- Chapter 59, Lite or Full (was 60, Immersive or Simple): rewritten for the one *Style* switch. Full is the default;
  Lite gives plain buttons and plain cards with the same controls; Style is also in the window menu; picking Lite sets
  Additions to Vanilla. The six Immersive or Simple rows are gone from the text.
- Action bar (16), Smoke Break (44), Pumping Gas (41), Speech, Thoughts and Hands (21): *Verbose* or *Simple* became
  *Full* or *Lite*, following Style. The ZeD wheel's item is *Style*.
- Survival Guide (60): its two looks follow Style, *Full* and *Lite*.
- Driving In (38): the plain seat window shows in *Lite*.
- Watches (19): one line added: in Lite the watch is a plain clock in the top right corner.
- Options (3): the *Immersive or simple* section is gone from the list of sections; the Look note names Style.
- Every Window (20), Open for Business (56), See-through (57): *Solid while in use* is no longer a setting (it is
  how every window works now). See-through explains it without the setting's name and adds that see-through works
  in the Dark theme only. The window menu's list matches the game: Keyboard map, ZeD setup... and Show me around;
  Theme, Accent, Text size, See-through and Style; the resets and the saved position; Bug report; on a controller,
  Controller highlight and Controller map.
- Renamed tabs: *Identity* is *Info* (29, 30), *Thermal* is *Temperature* (32, chapter title too). Inventory and
  Loot (9) names the Character window's *Inventory* tab and the World window's *Loot* tab.
- Health (18): Figure 18-2 is the treatment card (an injury: the hurt parts worst first, the part pop-up and *Treat*);
  exercise is described as what the foot shows with no injury.
- Context menus (12) and the Equipment tab (13): *Save to loadout* and the *Loadouts* fold are gone (they come with
  the add-on).
- The walkthrough's survivor is Jon Zomboid, not Angel Cross (the director, Nov 29: Angel was the beta player), in every chapter, the fact page and the Loadouts page.
- The story's car is the pickup, not the station wagon (38, 40, 41).
- Foraging (37): the zone tag reads summer, not winter.
- Before You Install (the fact page): "Gadgets can be drawn as the real thing or as plain cards" became the Style line.
- Stickies that named old settings were updated: Action bar (16), Smoke Break (44), Lite or Full (59).

## To match when the new pictures land (the re-render)

These sentences describe what one picture shows. Each needs the new picture's reading, or a new crop:
- 9: "A drink's level, in blue cells" (the drink in the new shot).
- 10: Figure 10-1 names an apple, a machete and a padded jacket. A padded jacket in July may change.
- 18: the marks point at the hurt parts; the new treatment shot sets where.
- 21: Figure 21-2 needs new dark-theme shots: a thought bubble (Full action bar) and a speech balloon. Its old sources
  (lpp_dark_detailed_read, lpp_dark_speech) no longer exist.
- 30: "Six days in", "A mechanic, six days in, 37 zombies killed": the new Angel's days and kills.
- 37: the forage zone's tags (summer, the weather).
- 38: the pickup's switches. The text lists the wagon's (*LIGHTS*, *LOCK*, *TAILGATE*, *WIPER*, *CRUISE*) and the
  key; the needle on *E*.
- 41: the needle near *F* after refueling.
- 44: "SMOKING, CIGARETTE, at 26 percent".
- 59: the old prints are Immersive or Simple pictures. The page is laid out again from QA's lf_* pairs (watch, belt,
  radio, card, dashboard, lf_setup_style); the left page runs long until then.
- Every page: the prints' boxes and the marks' points are set for the old pictures.
