# Lifestyle: Hobbies after its Dec 21 update

Lifestyle (3403870858) now scales its own windows (ISUI/LSUIScale.lua). QA compared the new version with ZeD's support for it, on 1.2 (3c46d7c45) and 1.1.7; the support files are the same on both. 

LS1, LS2 and LS8 are mended by Build since, in the compat group: 64f3919b0 (its c46-B2), e9387be90 (c46-B3) and 6a996b0ec (c46-B1). QA read all three and they are right. QA's own form of each stays below for the record; it does not have to go in.

Every Lifestyle page was run in the game on Dec 22 (42.23.0, 4K, Large text, Lifestyle 0.4.1.1, bridges-12 from eb3522389 to d9a51de3f, with the LS1 and LS2 fixes laid over it):

- The DJ booth 163 checks, the playlists 94, the workbench 67, the looks 61, the notes in Messages 48, the art pages 47, ambitions 44, the side's moods 32. All pass, and nothing new came up in the game's error list.
- Three scripts of QA's own needed a correction on the way, and none of them was the mod's fault. lifestyle_dj.lua waited two frames of the game where it needed two drawings of the interface. lifestyle_workbench.lua met the moods that lifestyle_side.lua leaves on. lifestyle_popups.lua looked for the mod's file in ZeD's folder on 42.23. The corrected ones are in ZeDUI/tools/qa.
- The main menu's folder: LS8, below.

What still fits: the DJ booth, the playlists, the mirror, the art and workbench pages, ambitions, moodles, skills, the main menu and the notes ZeD catches into Messages.

The S3 robot (LS3, LS5 and LS7's robot action) can not be built in normal play yet: its recipe is commented out in Lifestyle (Inv_Toys.lua:168). Those can wait, but not past the day Lifestyle turns it on. Reading sheet music is switched off there too.

## LS1 (B) Lifestyle's top-right notes come up in giant, cut-off letters at game font size 26 px and up

Mended by Build in 64f3919b0.

- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua:392-414 (L.fitNote and wrapNote) against the mod's new client/ISUI/LSNote.lua (initialise) and LSUIScale.lua (attach, prep, tz)
- Case: A player has Lifestyle and ZeD on, ZeD's Messages option 'Keep other mods' notes in Messages' is off (the default for a new player), and the game's font size is 26 px or larger (26 px is what 'Scale with window height' picks at 1440p, 38 px at 4K). A note comes up: skill level up, first-time tutorial, painting appraised, failed invention.

ZeD's fitNote sets the note's font to its own F5 type (the Cred2 slot, a 64 px face) and sizes the box in ZeD's scale. The updated mod then attaches LSUIScale, which scales the box a second time and draws the words with ISUIElement.drawTextZoomed. ZeD's TextScale.lua shrinks its role fonts in drawText, drawTextRight and drawTextCentre, but not in drawTextZoomed, so the raw face is drawn.

Run outside the game with the mod's real LSNote.lua and LSUIScale.lua, ZeD's real LifestyleHobbies.lua and real font files:
- 1440p, 26 px: letters 99 px tall on lines 18 px apart, a line 1993 px wide in a 375 px box. With the old Lifestyle: 15 px tall, 307 px wide in 308.
- 4K, 38 px: letters 194 px tall on lines 54 px apart, 2377 px wide in a 736 px box.
- 1080p, 19 px: not affected, same result as with the old Lifestyle.
- Messages option on: ZeD catches the note and the mod's box is never made.

The box is also placed higher than fitNote put it (y 233 against 238 at 1440p, 340 against 382 at 4K), so it can touch the corner watch again. From reading only: the note's '?' tutorial window uses the same font, so it should show the same fault. Graded B on my own judgement: unreadable text at default ZeD settings, but no error and nothing lost.
- Fix, tried in the game: leave the note to the mod when it scales itself, and put it under the corner watch again after the mod has placed it.

First line of L.fitNote:

```lua
    if LSUIScale and LSUIScale.active and LSUIScale.active() then return end   -- (0.4.1.1 sizes its own note: both would make giant letters)
```

In wrapNote, just before LSNote._zedFit = true:

```lua
    -- (the mod's own scaling moves the note as it grows it, at the end of initialise: under the corner watch again)
    local init = LSNote.initialise
    LSNote.initialise = function(self, ...)
        init(self, ...)
        local top = watchBottomOver(self:getX(), self:getWidth())
        if top and self:getY() < top then self:setY(top) end
    end
```

- In the game (4K, 38 px): today the note's letters are far too big to read, two or three to the width of the box. With the fix the note is 450x155 in the mod's own font and reads well. With ZeD's watch in the corner it sits just under it (the watch ends at 362, the note begins at 380). With the watch on the belt it stays where the mod puts it.
- Second look: I read both sides and re-ran the simulation; I could not break the claim.

Code path: L.fitNote sets o.font to ZeD.T.fontF5, which is UIFont.Cred2 on a 64 px face (Tokens.lua:400). The new LSNote:initialise gives that font to the Header panel, then calls LSUIScale.prep and attach. scaleRich replaces the Header's drawText with richText, which calls ISUIElement.drawTextZoomed at z = tz(s, font). LSUIScale's BASE table has no Cred2 entry, so baseHgt equals curHgt and z is simply s (1.22 at 26 px, 2.39 at 38 px).

No guard on ZeD's side: TextScale.lua wraps only drawText, drawTextRight and drawTextCentre. The game's own drawTextZoomed (ISUIElement.lua:1260) passes the zoom straight to Java, so the 64 px face is drawn at 1.22x or 2.39x. ZeD's getTextManager stand-in still measures the font shrunk, so wrapping is worked out for small letters.

When it applies: LSUIScale.active() sees ZeD's own Medium face, whose height is 14 at 19 px, 28 at 26 px, 41 at 33 px and 55 at 38 px. Scaling is therefore off at 19 px and on from 26 px. Core.getOptionFontSizeReal with 'Scale with window height' gives 19 px at 1080p, 26 px at 1440p and 38 px at 4K, so 1440p and 4K players on that option are hit.

Reachability: Settings.messagesCatchOn has Off as its default. With it on, the mod's note is never made. Skill-ups, tutorials, painting appraisal and failed inventions all go through LSNoteMng.addToQueue to LSNote:new.

My runs, new Lifestyle with ZeD: at 26 px and 1440p, 99 px letters, a 1993 px line in a 375 px box, note at y 233. At 38 px and 4K, 194 px letters, 2377 px in 736 px, y 340. At 26 px on a 1080p screen, 99 px letters, 2162 px in 326 px. At 19 px it is fine. Old Lifestyle is fine at every size.

The '?' window passes the same font through zoomRich to the same draw, so it should show the same fault (read, not run). Overlap with the corner watch is not proven. Nothing was tested in the game. LifestyleHobbies.lua, TextScale.lua and Scale.lua are identical on origin/main, so it is on both lines.
- On the fix: The early return in L.fitNote when LSUIScale.active() is true works in my run too: 19 px letters, 359 px in a 375 px box at 1440p; 38 px letters, 683 in 736 at 4K; 1080p at 19 px unchanged. It also covers the '?' window, because self.font stays NewSmall.
- Game check: Lifestyle on, ZeD's Messages option off, game font size 26 px or larger (or 1440p/4K on 'Scale with window height'). Raise a Lifestyle skill or start a first easel painting, and look at the note top right. Press its ? if it has one. Repeat at 19 px, where it should look right.

## LS2 (C) Turning on Safe mode, or handing ZeD's windows back, while the DJ booth is up leaves the mod's deck too small for its controls at larger text

Mended by Build in e9387be90.

- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJ.lua lines 733-738 (D:update, not-in-ZeD branch): self:setWidth(860); self:setHeight(DJ.DECK_H)
- Case: New Lifestyle grows the deck and all its controls through LSUIScale.attach (DJSoundboardOverlay.lua line 564) when the game's Medium font is 1.1x or more of 23 px. In the shipped English fonts Medium is 29, 33, 40 or 45 px at every size except the smallest (23), so this is on for most players. ZeD's hand-back still forces the panel to the old fixed 860x320 while the controls keep their larger places. Ran in the sim: at Medium 29 the scale is 1.26, the controls reach 1084x454 and Close sits at y 361-398, below a 320-tall panel. At Medium 45, 41 of 66 controls run past the panel and Close is at y 560-618. The game's hit test only offers a click to a window inside its own width and height (read in UIElement.isOverElement), so Close and the outer controls take no mouse clicks. The frame is also drawn too small behind the art. Needs the switch (the option, the 'windows' screen switch, or a watchdog trip) to happen with the booth already open. Opening the booth in safe mode from the start is fine, as is ZeD's own booth. The next booth opened is right. A controller's B should still close it (read, not run in this state).
- Fix, tried in the game: the mod's own scale (nil on an older Lifestyle, so nothing changes there). In D:update, the branch where ZeD does not draw the deck, in place of the 860 and DECK_H lines:

```lua
            local k = self.lsS or 1
            local w, h = math.floor(860 * k + 0.5), math.floor(DJ.DECK_H * k + 0.5)
            if self._zedInit and (self.width ~= w or self.height ~= h) then
                self:setWidth(w); self:setHeight(h)
            end
```

- In the game (4K, 38 px): booth up, safe mode turned on. Today the deck is 860x320 and Close is outside it. With the fix it is 1047x390 at the mod's own scale of 1.22, and all 29 buttons are inside.
- Second look: Traced and run; no guard found.

The mod's side: initialise ends with LSUIScale.attach(self) (DJSoundboardOverlay.lua line 564). That stores lsS and enlarges the deck and every child once. Its later sync only touches children that have no lsS yet, so nothing re-enlarges the deck.

ZeD's side: the not-in-ZeD branch of D:update sets 860x320 whenever _zedInit is set. DJ.tick sets _zedInit on the first ZeD frame, so any mid-booth switch reaches it. DJ.inZeD reads Safe.on('windows'), which covers the Safe mode option, a watchdog trip and the windows screen switch. SafeMode.lua reads these live, also while paused.

My own run with ZeD's shipped file and the mod's real LSUIScale:
- Medium 29: scale 1.26, deck 860x320, controls reach 1084x454, Close at y 361-398, 7 of 66 past the edge.
- Medium 33: Close at y 410-453, 13 past the edge.
- Medium 40: Close at y 497-550, 31 past the edge.
- Medium 45: Close at y 560-618, 41 past the edge.
- Medium 23 or 25: no problem.
Two of those 66 run past the foot even at the mod's own correct size, so the bug adds 5, 11, 29 and 39.

The shipped English Medium fonts are 29, 33, 40 and 45 high at 1x to 4x, and 23 at the smallest (read from the .fnt files).

The game's bytecode agrees: UIManager offers a click to a top window only through isOverElement, which tests that window's own x, y, width and height. Children are tested after that. Children are anchored top left, so shrinking the panel does not move them.

What softens it: the player is not trapped. W, A, S, D, E, C or sneaking stops the mod's action, and its stop() destroys the deck. Pad B goes to the mod's own onJoypadDown, which clicks Close (read only). Booths opened while already in safe mode are right.

Both lines: the file is identical on origin/main and bridges-12. Not proven in the running game.
- On the fix: The proposed fix is right. On the scratch copy Close is inside the panel at Medium 23, 25, 28, 29, 33, 40, 45 and 92, and only the mod's own 2 overhanging pictures remain past the edge. With an older Lifestyle or small text lsS is nil, so the size stays 860x320. Position is not handled: the enlarged deck keeps the x and y ZeD gave its plate, so at large text it could run off the right or the foot of the screen. Holding x and y to the player's screen in the same block would be tidier; that part is untried, and at 4K it was not needed.
- Game check: Text size 1x or larger, play a DJ booth, open Options > ZeD setup and turn on Safe mode (or the windows switch), go back: the mod's Close button should be inside the frame and take a click.

## LS3 (B) The new S3 robot is listed as livestock in ZeD's Animals tab, with raw text for its species

- Where: ZeD client/ZeD/AnimalsAlertPoller.lua (discoverPlayerAnimals line 77, last fallback lines 132-150, computeTotals); client/ZeD/AnimalsData.lua AD.getDisplayName 166-174, AD.nearby 220 (1.2 only), AD.resolvePortrait. Lifestyle shared/S3RV0tron/LSS3Brain.lua 39-41 (LSS3.isBot), 169 (addAnimal), 909 (LSS3.isolate).
- Case: The robot is a real IsoAnimal (types lss3rv0tron...) and is not wild. Lifestyle takes its livestock zone away so the game's own zone window skips it. ZeD takes every non-wild animal within 75 tiles, and its last fallback puts an animal without a zone into the pen whose bounds hold it. So a robot near the player counts in the Animals totals, and in a pen's row when it stands inside that pen. On 1.2 it is also a Nearby Animals row within 10 tiles, with the breed's raccoon icon. The new Lifestyle has no IGUI_AnimalType_lss3rv0tron text in English, and getText gives back the key, so the species line (and the name line when the robot has no custom name) reads as the raw key. Traced in code, not seen in game. Not proven: which care buttons its page would offer.
- Fix: Skip it where ZeD collects animals: if LSS3 and LSS3.isBot and LSS3.isBot(a). Needed in discoverPlayerAnimals and AD.nearby. Both 1.1.7 and 1.2 need the first; only 1.2 has AD.nearby.
- Second look: Traced on both sides, including the game's Java; not seen in game. The robot comes from addAnimal, and its definition has wild = false. cell:getAnimals() returns every IsoAnimal in the cell. discoverPlayerAnimals drops only wild animals, and no ZeD file mentions LSS3. LSS3.isolate runs each frame and takes the robot off its zone, so the game's zone window skips it. ZeD still counts it in the totals, and the last fallback puts it in the pen whose bounds hold it. No Lifestyle translation folder has IGUI_AnimalType_lss3..., and getText hands back the key. Correction to the claim: Lifestyle never calls setCustomName and keeps the robot's name in its own data. So ZeD's NAME line is always the raw key too, even for a robot the player has named. Also, isButcherEligible excludes only babies and pregnant animals, so the robot gets a row with a meat estimate in the Butcher roster. The raccoon picture comes from the breed's icon, as claimed. AnimalsAlertPoller.lua is identical on 1.1.7 and 1.2; AD.nearby is 1.2 only.
- On the fix: Skipping the robot only in the first loop of discoverPlayerAnimals is not enough. put(zone, obj) also adds animals from getAnimalsConnected, and isolate runs only on the side in charge (isAuthority), so a multiplayer client may still list it there. Test inside put as well. Guard with LSS3 and LSS3.isBot. One helper in AnimalsData.lua used by the poller, AD.nearby and the trailer list would cover everything.
- Game check: With the new Lifestyle, stand a robot inside a livestock zone, open World > Animals, read the totals, the pen's row and (1.2) Nearby Animals. Also compare with the game's zone window.

## LS4 (B) The trailer card offers the S3 robot for loading, and the button does nothing

- Where: ZeD client/ZeD/MechTrailer.lua loadCandidates, lines 357-372; Lifestyle client/S3RV0tron/LSS3Menu.lua 572-583
- Case: Lifestyle removes the robot from the game's own load submenu (doAnimalSubMenu) and makes ISVehicleMenu.onAddAnimalInTrailer return for it. ZeD builds its own list from sq:getAnimals(), so a robot in the 12 x 12 box around a livestock trailer is a row. If it is in reach and the trailer has room, the row can be pressed and nothing happens. Traced, not run. Not proven: whether canAddAnimalInTrailer says yes for the robot (if no, the row is greyed as too big).
- Fix: Skip LSS3.isBot(a) in the live-animal loop.
- Second look: Traced, not run in game. loadCandidates lists every sq:getAnimals() entry in the 12 x 12 box with no robot test. Its button calls the global ISVehicleMenu.onAddAnimalInTrailer at press time, and Lifestyle's wrapper returns at once for a robot. The open point in the claim is settled: canAddAnimalInTrailer tests trailer capacity >= current load + trailerBaseSize x size. The robot's definition sets no trailerBaseSize, and the game's class leaves it at 0. So the robot needs 0 room and is never greyed as too big, even in a full trailer. Within 3 tiles of the trailer's back the row can always be pressed, and nothing happens. Its name on the row is the raw IGUI_AnimalType_ key. The loop is the same on 1.1.7 and 1.2.
- On the fix: Skip LSS3.isBot(a) at the top of the live-animal loop, guarded for the mod being absent.
- Game check: Park a livestock trailer beside a robot, open the trailer's card, look for the robot under the animals to load and press it.

## LS5 (C) The new robot management window fills a 4K screen with ZeD at the default font size

- Where: Lifestyle client/ISUI/LSS3Management.lua calcScale 88-108; ZeD shared/ZeD/Scale.lua (ZeD.TM) and media/fonts/EN/fonts.txt
- Case: The window sizes itself from the height of the Small font over 16, held to the screen. ZeD's Small face is taller at the larger font tiers. Computed: at the 38 px tier (the 4K default) the scale is 3.81, about 3356 x 2136 on 3840 x 2160, against 2.375 and about 2090 x 1330 with the game alone. At 26 px it is 2.06 against 1.625, and at the 1080p default 1.06 against 1.19. The words keep their proportion to the window, so it is readable but covers everything. The window has no controller handling in Lifestyle itself. Computed, not seen in game.
- Fix: Wrap LSS3Management.calcScale so it reads the game's own line height for the tier (26, 33, 38) instead of ZeD's Small, or cap its share of the screen.
- Second look: calcScale read and recomputed from the font files: ZeD's Small face is 17, 33 and 65 px high at the 19, 26 and 38 px tiers, against 19, 26 and 38 in the game alone. At 4K default that gives scale 3.81, 3356 x 2136 on 3840 x 2160, against 2.375 and 2090 x 1330 without ZeD. The cap on screen size (sh - 24) is what stops it. Also at 1440p default (the 26 px tier) it is 2.06, about 1815 x 1155 of 2560 x 1440, against 1430 x 910. At 1080p it is 1.06 against 1.19, slightly smaller. Text is drawn at base / font height, so it keeps its proportion to the window. No controller handling in the file. Not seen in game. The fonts are the same on both lines.
- On the fix: Wrapping calcScale works only if self.s is changed before the sizes are set. self.fz must keep using ZeD's real font heights, or the text would come out the wrong size. Simplest: cap the scale at the game's own height for the tier over 16, then redo the width, height and model box with it.
- Game check: 4K, default font size, right-click a robot, open its management window.

## LS6 (C) Lifestyle's own windows scale differently with ZeD than without it

- Where: Lifestyle client/ISUI/LSUIScale.lua active() 51-53 and factor() 99-103; ZeD's Medium font through fonts.txt
- Case: Everything rests on the Medium height over 23, and must reach 1.1. ZeD's Medium line is 14, 14, 28, 41, 55 at the 16, 19, 26, 33, 38 px tiers; the game alone has 23, 29, 33, 40, 45. So at the 19 px tier (the 1080p default) Lifestyle windows that ZeD does not replace stay at their old design size with ZeD, while the mod alone would draw them 1.26 times larger. At 26 px they are a little smaller (1.22 against 1.43), at 33 px about the same (1.78 against 1.74) and at 4K default larger (2.39 against 1.96). Nothing breaks: text is zoomed to its box, and at 19 px it looks as it did with the old version. The tier for 1440p is not proven, nor whether every line fits given ZeD's different letter widths.
- Fix: Optional: give LSUIScale the game's heights for Small, Medium and Large when it asks. It would make windows larger at 1080p, so it is a look to show before changing. Leaving it is safe.
- Second look: Recomputed from the font files with the tallest-letter rule: ZeD's Medium is 14, 14, 28, 41, 55 and the game's is 23, 29, 33, 40, 45. The factors match the claim: off at 1080p default with ZeD against 1.26 alone; 1.22 against 1.43; 1.78 against 1.74; 2.39 against 1.96. LSUIScale asks getTextManager() at call time and gets ZeD's stand-in, which passes Medium through unchanged, so the numbers hold. The point left open in the claim is settled: the game's automatic font size picks the 26 px tier at 1440p, so windows are about 15% smaller there with ZeD. Nothing breaks from this alone. Whether every line fits its box is still not proven. Same on both lines.
- On the fix: Leaving it is safe. If it is changed, change it for LSUIScale's scale factor only, not for the measuring of text that is really drawn in ZeD's faces. Show the look first.
- Game check: 1080p default: open the mirror window with and without ZeD and compare sizes.

## LS7 (C) Two new robot actions read only WORKING on ZeD's action bar

- Where: ZeD client/ZeD/ZeD_ActionBar.lua AB.label and autoLabel 252; client/ZeD/ModSupport/LifestyleHobbies.lua action words; Lifestyle shared/TimedActions/LSS3Action.lua, LSS3Social.lua
- Case: LSS3Action and LSS3Social are new, are not in ZeD's word list, and their names do not start with a verb ZeD knows, so the bar shows the general WORKING. The other new actions (LSDanceCouple, LSDanceGroup, LSDanceGroupGreet, LSS3Dance) set useProgressBar to false, so ZeD shows no bar for them, which is right.
- Fix: Add words for LSS3Action and LSS3Social to the Lifestyle list.
- Second look: Ran ZeD's own autoLabel code in Lua 5.1: LSS3Action and LSS3Social both give WORKING. Neither is in L.SAME_AS or L.WORDS, both derive straight from ISBaseTimedAction, and neither switches its bar off. LSDanceCouple, LSDanceGroup, LSDanceGroupGreet and LSS3Dance do set useProgressBar to false, so they show no bar. The claim missed one: the new Lifestyle also adds LS_TA.readMusicSheet (LSReadMusicSheet.lua, queued from the sheet music's right-click menu). It is not in the old copy, does not turn its bar off, and also reads WORKING. Same word list on both lines.
- On the fix: Add three entries, not two: LSS3Action, LSS3Social (for example TALKING) and ["LS_TA.readMusicSheet"] = "READING". The last key must be the exact Type string with the dot. LSS3Action carries its order in action.cmd, so a function could name the order.
- Game check: Give a robot an order from its right-click menu and read the bar.

## LS8 (B, both, also with the old Lifestyle) The Lifestyle folder at the main menu flickers: four pictures a second, most of them shown before they have loaded

Mended by Build in 6a996b0ec.

- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Menu.lua:73, 122-135 (LM.start) and 159-183 (LM.tick); the mod's MainScreenHook.lua (updateShow).
- Case: At the main menu open the Lifestyle folder and point at one of the four. The mod shows a new picture about every three seconds. ZeD counts drawn frames where the mod counts tenths of a second, so the pace follows the frame rate.
- In the game (4K, 120 frames a second): 45 pictures in 12 seconds, one every 0.27 s. 32 of the 45 were not loaded when they were first shown, and a picture that is not loaded draws as nothing: the box was empty for 491 of 1,412 frames, a third of the time. That is a flashing picture, faster than three times a second, which is the usual limit for people who are sensitive to it.
- Also: with the menu's music off, Home and Art ask for another piece on every drawn frame. The mod asks once a second.
- Fix, tried in the game: count time, and leave the last picture up until the next one has loaded.

```diff
@@ -70,7 +70,8 @@
              "Piano06Waltz", "Piano07PineAppleRag" },
     art = { "World5", "World6", "World11", "World12", "World13", "World15", "World17" },
 }
-LM.DELAY = 30            -- the mod's delayTotal: a new picture after this many frames past it
+LM.DELAY_MS = 3000       -- the mod's delayTotal: 30 counts, and the menu counts ten a second
+LM.SONG_MS = 1000        -- the mod's SONG_TICKS: the shortest time between two tries of a piece (with the music off none plays)
 local function theme(k)
     for _, t in ipairs(LM.THEMES) do if t.k == k then return t end end
     return nil
@@ -100,6 +101,9 @@
 --- The mod's picture number n of a theme.
 function LM.tex(k, n) return getTexture("media/ui/screenshots/" .. k .. tostring(n) .. ".png") end
 
+-- has the picture loaded? (getTexture reads the file in the background, and until then it draws as nothing)
+local function ready(t) return t ~= nil and (type(t.isReady) ~= "function" or t:isReady() == true) end
+
 -- the next picture, none of the last three (the mod's checkForRepeats, getNewDigitPos and getNewDigitTable)
 local function nextDigit(limit, last)
     local digit = rnd0(limit)
@@ -131,7 +135,9 @@
     sm:setMusicVolume(0)
     sm:playMusic(sound)
     LM._lastPiece = (not th.loop) and sound or LM._lastPiece
-    LM.P = { k = k, sound = sound, vol = vol, digits = { 0, 0, n }, pos = 1, delay = 0, n = n, tex = LM.tex(k, n) }
+    local now = getTimestampMs()
+    local tex = LM.tex(k, n)
+    LM.P = { k = k, sound = sound, vol = vol, digits = { 0, 0, n }, pos = 1, at = now, songAt = now, n = n, next = tex, tex = ready(tex) and tex or nil }
 end
 
 --- Stop it and give the menu's music its volume back (the mod's disableImgMenu).
@@ -160,22 +166,26 @@
     local P = LM.P
     if not P then return end
     local th = theme(P.k)
-    if P.delay > LM.DELAY then
-        P.delay = 0
+    -- (Dec 22 2026: this counted drawn frames, so at 120 a second it showed four pictures a second, most of them before
+    -- they had loaded, and it flickered.) A new one every three seconds, as the mod has it, and the last one stays up
+    -- until the next has loaded.
+    local now = getTimestampMs()
+    if ready(P.next) then P.tex, P.next = P.next, nil end
+    if now - P.at >= LM.DELAY_MS then
+        P.at = now
         local d = nextDigit(th.photos, P.digits)
         P.pos = P.pos + 1
         if P.pos > 3 then P.pos = 1 end
         P.digits[P.pos] = d
-        P.n, P.tex = d, LM.tex(P.k, d)
-    else
-        P.delay = P.delay + 1
+        P.n, P.next = d, LM.tex(P.k, d)
     end
-    if not th.loop then
+    if not th.loop and now - P.songAt >= LM.SONG_MS then
         local sm = getSoundManager()
         if not sm:isPlayingMusic() or P.sound ~= sm:getCurrentMusicName() then
             if sm:isPlayingMusic() then sm:stopMusic(sm:getCurrentMusicName()) end
             P.sound = LM.piece(P.sound, P.k)
             LM._lastPiece = P.sound
+            P.songAt = now
             sm:playMusic(P.sound)
         end
     end
```

- In the game with the fix: a picture every 3.01 s, four in 12 seconds, none shown before it had loaded and the box never empty (12 checks, all pass). The falling ball is right too: 18.3 and 16.7 s for one fall, as the mod has it.
- sims/lifestyle_menu_sim.lua beside this file has the clock and pictures that load late: 79 checks, 3 failed on today's code, 0 failed with the fix. Copy it over ZeDUI/tools/qa with the fix. The in-game check is ZeDUI/tools/qa/mu_lsfolder.lua (tag lsg, main menu, no mouse needed).
- The mod's other new limit, at most 24 different pictures a theme, is not needed for this. All 157 come to about 90 MB by calculation, and at three seconds each it takes eight minutes of pointing to see them.

## LS9 (C) The DJ check stops because it never loads LSUIScale, and one of its checks expects the old fixed deck size

- Where: ZeDUI/tools/qa/lifestyle_dj_sim.lua: before dofile(DECK_FILE), and the check 'in safe mode it is not placed, takes no pad and keeps the mod's art'
- Case: As shipped it stops at DJSoundboardOverlay.lua line 436, 'attempt to index global LSUIScale (a nil value)', because the sim's require does nothing. This is the check's fault, not a player bug. With the mod's real LSUIScale.lua loaded over font and class stand-ins: Medium 23 and 25 give 87 checks, 0 failed. Medium 28, 29, 33, 40, 45, 46, 69 and 92 give 87 checks, 1 failed, always the same one. That check wants the mod's own deck at 860x320, but the mod now makes it 1084x403 at Medium 29. Its other parts hold: position kept, no pad taken, the mod's art showing. The next check ('safe mode turned on with the booth up') passes only because it asserts the wrong 860x320 size, so it hides the item above.
- Fix: Load the mod's LSUIScale.lua before the deck when it exists. Give the sim getTextManager, UIFont, getCore, ISUIElement and the ISTextEntryBox, ISLabel, ISRichTextPanel, ISScrollingListBox and ISComboBox stand-ins, getChildren on elements, real ISImage and ISButton metatables, and texture sizes. Run at Medium 23 and at 29 or more. Make both safe-mode checks expect 860 and 320 times (deck.lsS or 1). All of that is done in sims/lifestyle_dj_sim.lua beside this file, with one more check, that every button of the mod's deck is inside its window after the hand-back: copy it over ZeDUI/tools/qa together with the LS2 fix. On today's code it gives 88 checks, 2 failed at Medium 33 and 45 (that is LS2) and 0 failed at 23; with the fix 0 failed at all three.
- Second look: Run as shipped, the sim stops at DJSoundboardOverlay.lua line 436, 'attempt to index global LSUIScale (a nil value)'. In the game the mod's own require on line 12 loads that file, so this is the check's fault and not a player bug.

I put the original 860x320 expectations back into the working copy and ran it against ZeD's shipped file:
- Medium 23 and 25: 87 checks, 0 failed.
- Medium 28, 29, 33, 40, 45, 46, 69 and 92: 87 checks, 1 failed, always 'in safe mode it is not placed, takes no pad and keeps the mod's art'.

Only the size part of that check fails: the deck is 1084x403 at Medium 29, the position is kept, no pad is taken and the art shows. The next check, 'safe mode turned on with the booth up', passes only because it demands 860x320, so it does hide the first item. With both checks corrected, the shipped file fails that one at Medium 28 and up, and the fixed file passes all 87.

The sim is the same on origin/main and bridges-12.
- On the fix: The copy in sims/ has the repo's own paths. Run it at Medium 23 and at 29 or more.
- Game check: None needed; run the sim.

## LS10 (S2) lifestyle_looks_sim.lua stops before its checks with the new Lifestyle

- Where: ZeDUI/tools/qa/lifestyle_looks_sim.lua:174-186 (dofile of the mod's LSMirrorMenu.lua)
- Case: Test tool only, not a player problem. The new LSMirrorMenu.lua requires ISUI/LSUIScale on line 2, which plain Lua cannot find, so the sim stops with an error and none of the mirror checks run. With a scratch copy that loads the real LSUIScale.lua, all 127 checks pass and 0 fail at Medium heights 12 and 14 (scaling off) and 28 and 55 (scaling on), and also against 1.1.7's files at 28. LSUIScale.attach was never called in the parts the sim runs. lifestyle_dj_sim.lua stops on the same require; that file belongs to another label.
- Fix: In the sim, before the dofile: use font names in UIFont (Small, Medium, Large), preload empty ISUI modules, and preload ISUI/LSUIScale with a function that runs the mod's own file. Run it once with a Medium height under 25 and once over.
- Second look: I ran the check as it stands. It stops at line 186 (the dofile), because LSMirrorMenu.lua line 2 requires ISUI/LSUIScale and plain Lua cannot find it. None of the checks after that point run, including all the mirror checks. The scratch copy that loads the real LSUIScale.lua gives 127 checks and 0 failed at Medium heights 12, 14, 28 and 55, with scaling off, off, on and on. It gives the same against the 1.1.7 files at 28. LSUIScale.attach was never called in those runs, so they do not prove the scaled mirror window itself. This is a test tool fault only; the file is identical on origin/main, so it is on both lines.
- On the fix: Done in sims/lifestyle_looks_sim.lua beside this file (127 checks, 0 failed on both lines, at Medium 33 and 12): copy it over ZeDUI/tools/qa.

## LS11 (S2) lifestyle_sim.lua tests the note against stand-ins, so it passes while the real note is broken

- Where: ZeDUI/tools/qa/lifestyle_sim.lua:65 (stub LSNote) and 341-357 (the action check, which runs only when given the mod's folder)
- Case: Test tool only. Run without arguments, it passes 153 checks of 153 with the note fault above present, because LSNote is a stub. Given the new TimedActions folder, it reports 205 checks and 3 failed: LS_TA, LSS3Action and LSS3Social have no words. It prints LS_TA because its pattern cuts the type at the dot.
- Fix: Add a case that loads the mod's real LSNote.lua and LSUIScale.lua and checks that each drawn line fits its box, with scaling off and on. Pass the mod's folder in the normal run, and let the type pattern accept a dot.
- Second look: I reproduced both runs. With no arguments it gives 153 checks and 0 failed, because LSNote at line 65 is a stub that only records its arguments, so the note fault cannot show. With the new TimedActions folder it gives 205 checks and 3 failed: LS_TA, LSS3Action and LSS3Social. The type pattern [%w_]+ stops at the dot, so 'LS_TA.readMusicSheet' is printed as LS_TA. All three actions belong to features the mod has switched off or not released, so these failures are not player faults today. The file is identical on origin/main, so it is on both lines.
- On the fix: sims/lifestyle_sim.lua beside this file has three more checks for the note with the mod's scaling on (its font and size stay, it goes under the corner watch again, and stays put with no watch there): 156 checks, 2 failed on today's code, 0 failed with the LS1 fix. Copy it over ZeDUI/tools/qa with that fix. It still uses a stand-in note; the real one was checked in the game. Let the pattern accept a dot. Either add words for the three actions or list them as known unreleased, so the run with the folder passes.
