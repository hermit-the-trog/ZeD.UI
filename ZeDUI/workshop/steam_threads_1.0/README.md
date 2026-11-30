# Steam discussion threads for 1.0

Drafts only: nothing here is posted. Each .txt is one thread: the first line is the title, then a blank line, then the
post in Steam BBCode. Post with Start a New Discussion on the item's Discussions tab; pin with Sticky in the thread's
options.

Before posting, replace `ZEDGUI_LINK` (the new ZeD-GUI 1.0 item's URL) and `LOADOUTS_LINK` (the Loadouts item's URL).
The old beta item (3824968485) stays up as the Unstable channel with its own threads.

## Where each thread goes

| File | Item | Pinned |
|---|---|---|
| 1_bug_reports.txt | ZeD-GUI 1.0 | Yes |
| 2_compatibility.txt | ZeD-GUI 1.0 | No (pin it too if you want the mod reports in one place) |
| 3_translations.txt | ZeD-GUI 1.0 | No |
| 4_requests.txt | ZeD-GUI 1.0 | No |
| 5_addon_makers.txt | ZeD-GUI 1.0 | No |
| 6_credits.txt | ZeD-GUI 1.0 | No |
| (Loadouts Bug reports) | ZeD-GUI: Loadouts | Yes: in ZeD-Loadouts/workshop/threads, its session owns it |

## What changed from the beta threads

- Bug reports: the report now starts from Bug report on the ZeD wheel (or the title bar's three-lines menu), which
  copies versions, the mod list and errors with the user name taken out. console.txt is a fallback, with a warning
  to scrub it. Safe mode is under Troubleshooting and can give back one screen at a time. No bold.
- Compatibility: the beta grade lists (0.2.0-t4 on 42.21) are gone. The post opens with the director's own
  Compatibility paragraph from description_1.0_v2.bbcode, word for word except "in the discussion below" became
  "in this thread". It defines compatible / loads with no errors / supported, and points the beta results to the
  Unstable item.
- Translations: 27 machine-drafted languages now ship; three files (Sandbox.json is new); about 7,000 phrases (6,961
  keys in EN/UI.json); the Steam path no longer names an id; the Test language row needs -debug.
- Requests: points mod support and add-on requests to their threads.
- Add-on makers: the 1.0 plug-in points from docs/ADDON_API.md, with Loadouts and Multi-Slot as the add-ons built on
  them; watches kept.
- Credits: the beta list of 13 mods and makers kept as it was, plus a ZeD-GUI section: Hermit the Trog, QA All-Star
  FAIV, the fonts, the translations.

## Claims I could not confirm from the files

1. ZeD-GUI 1.0 still ships 32 support files in `42/media/lua/client/ZeD/ModSupport/` on `release/1.0-sequence`
   (Minimal Sidebar, Custom Map Labels, Responsive UI and others). The Compatibility post follows the director's
   words ("does not ship with compatibility or support") and names no supported mods. If those files ship, the
   wording and the files disagree.
2. The top-1,000 sweep (Nov 28, in `ZeDUI/qa/audits/2026-11-28_top1000_b42.md`) is not mentioned, to keep to the
   director's line. Its results could go in the Compatibility thread as "loads with no errors" if wanted.
3. That the beta item's own Compatibility thread stays up on the Unstable item (2_compatibility.txt says so).
4. Whether Unstable players should report in the 1.0 Bug reports thread or on the Unstable item (1_bug_reports.txt
   only asks them to say they use it).
5. The ZeD wheel is on the controller's Back (Select) button (`ZeD_DpadWheels.lua`, `select = { ... button = "Back" }`);
   the posts only say "the ZeD wheel" and do not name the button.
6. The Multi-Slot link uses 3841153250, the Workshop ID on `addons/multislot_description_1.0.bbcode`. Check that is
   the 1.0 Multi-Slot item.
7. TRANSLATING.md (and two Safe mode notes in EN/UI.json, `UI_ZeD_Safe_LastTime` and `UI_ZeD_Safe_TrippedBody`) still
   say "Options > Mods > ZeD-GUI". The game's option groups put Safe mode in ZeD setup, Troubleshooting, and Test
   language there too, shown only with -debug. The threads use ZeD setup.
8. The mod folder inside the Workshop download is still `mods/ZeD-UI/` for the 1.0 item (taken from the repo layout).
9. FAIV's QA All-Star credit comes from the beta 10 to 16 descriptions; the 1.0 description has no credits line.
   The "built by Claude" wording of beta 12a to 16 was not carried over, since beta 21c and README.md drop it.
10. No player translations or translator names were found in the repo, so the Credits thread names none.
