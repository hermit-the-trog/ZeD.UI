# ZeD-GUI 1.0.0: every change since beta 21c

Version 1.0 follows beta 21c (Nov 22 2026). The beta stays on the Workshop as the Unstable channel.

## Add-ons

- Loadouts, outfits and Restock left ZeD-GUI for their own add-on, ZeD-GUI: Loadouts. ZeD-GUI alone shows none of them. The add-on brings your old Loadouts settings across once.
- ZeD-GUI has plug-in points for add-ons: sections on the Equipment tab and the doll, Journal pages, D-pad wheel slices, item card sections and marks, Options rows and pixel icons. They do nothing when no add-on uses them.
- An add-on can put its job in the thought bubble over the action bar. While no action runs, the bubble shows the job's heading and its line.
- A finished job can show as a small bubble with a green check over the character's head, in place of words. An add-on can also drop the last action's Done bubble, so done is said once.
- Fixed: with ZeD-GUI: Loadouts on, the Equipment tab and the item card threw an error every frame.

## Main menu and the desk

- The mod's name drops [BETA]. The corkboard note reads V1.0 with Please help translate.
- A new poster for ZeD-GUI in the game's mod list.
- Settings' two wallpaper rows are replaced by Desktop..., a window of 25 desktops in four groups (Game art, Patterns, Quiet and Fun). A pick applies at once.
- Pattern desktops take your Color of Highlighted Container, toned to the middle, the same in every theme. New desktops: Camo, Squiggle, USA and Kentucky. Old wallpaper choices still open on the painting or the title video.
- Desktop icons: Mail is a rural mailbox with its flag up and the Mod Uploader a satellite dish sending.
- The desk has the game's own Project Zomboid poster in place of the night-house poster. The soda can's wrap curves round the can. The Hevey Dewis poster is restyled after a 1983 record sleeve, with an in-game headshot for the face.
- Any way off a view with unsaved work (the menu bar, an icon, the power button, File > Continue, picking Mods again) asks that window's own Back question first. This covers the Workshop, the description editor and Mods.
- The Workshop keeps a waiting upload when it is hidden and shown again.
- ZeD-GUI's Open in Options grays while a change waits. A waiting reload survives leaving Mods. Continue saves the notepad's draft.
- Every quit question (the power button, File > Exit, the pause window and the Trash) lands the controller on Cancel. The quit and Trash footers name the focused answer.
- No controller moves while the monitor switches on. The power hint points at the button.
- Menu bar pull-downs fit the screen and scroll. Items left past the desk's columns stay on the desk. The Desktop window scrolls.
- The Uploader's What goes up shows the folder from Zomboid on, not your user folder.
- Mods: pasting over an existing profile's name asks Replace or Cancel first, then says it replaced it. A name no profile may take is refused with the reason.
- Mods: ids that start with a backslash keep their place in a pasted order. The close box on Profiles also closes its question. Discard changes puts the load order back, as Undo changes does.
- Mods: the Profiles band says that No mods turns ZeD-GUI off too. Homepage asks first in the game's words, with the controller on No.
- Leaving the load order or map order page after a move asks Keep the new order?, with Keep, Discard changes and Cancel.
- Mod folders: deleting a folder clears its label and color. Move to folder says how many mods moved. When a folder cannot be made, opened or deleted, the band says why, not that a file could not be written.
- Mod folders: Delete folder's question counts the mods not installed that go with it. Closing a folder by its triangle moves the focus to the folder.
- Done's refusal offers Auto only when Auto would clear the red rows. Start separators from folders says each section keeps its order. A requirement that is not installed reads "not installed", not "(off)".
- Load, Join and Host: the controller reaches Playing as, Rename's field, Join's filters and sort heads, Streamer mode, Remember password, Steam relay and the authenticator code. Load's mode heads fold on A. Rename's and Join's fields take a click.
- Join's Remove and Delete keep the row the question opened on, and the rows wait while a question is up. A double click opens without a pick move in between. New player grays for a save that cannot be played.
- Load shows a dead player 1 as dead. Each saved server keeps its own account, and with two accounts the first is chosen. The port is checked: an empty port or a word is refused and the save falls back to 16261.
- Streamer mode hides the host and port on Connect and on the invite. A folder path keeps its backslashes. The server status shows on the idle form. Leaving Host while a server starts leaves it running.
- A new account may have an empty password, as the game's form allows.
- Open in Mods from the pause window opens the Mods page.

## Options and ZeD setup

- Back in Options asks Keep editing, Discard changes or Apply. Back and Discard count real changes only.
- The first-launch window explains Full and Lite and starts on Controller when a controller is in. Y accepts. Its close box keeps your picks.
- In the first-launch window B steps back from a choice to the cards, and on the cards does what the close box does. Tutorial starts on your stored answer. Load applies what it set, and an empty file says so.
- Questions in Options hold the rows and pages and keep the controller on their answers. The key band lands on Cancel. Find is read-only under a question.
- The palette starts on the nearest swatch. The sound button's row has a name and help. The help band grows to the longest tip.
- Options holds the quick action chords: a new pick counts as a change, Back asks, Discard brings the old chords back and Apply saves them.
- New setting Smart menu: an item's right-click menu opens on its best guess (what you need, your last move, your last pick, its main use), under the pointer. Off in Lite.
- New setting Smart attach, on in the Access preset: looted tools and weapons go on an empty hotbar slot, and a broken weapon in hand is swapped for the most worn spare of its kind.
- The right-click word list is the default. Large text is the default on screens under 1080 tall.
- New setting Error box: gives the game's red error box back.
- Safe mode messages point to Options > ZeD setup > Troubleshooting.
- The tour pauses the game and can be started again. Its Next and Stop tour keys read in every theme.
- The tour and the guide name your real keys and only keys that work.
- Setup tips use plain words.

## Inventory, belt and loot

- The speed keys sit at the belt's right end, always shown (none on a server), in the same spot for the driver, just above the dash. The simple watch and the no-watch tape deck lose their own speed keys.
- The simple watch is a plain face with no body or band, the seconds in the same type as the hours and minutes.
- A bag button at the belt's left end opens both windows. Right-click it (controller X) to pick Inventory or a bag you wear. The button shows that bag's icon and opens on it. The pick is kept per character and falls back to the pocket when the bag comes off.
- The bag button takes a drag: it lights when its bag can take the items and grays when not. A drop moves them there. The speed keys gray during a drag.
- The Messages notice sits on the belt between the speed keys and the chat key. It is a stop in the belt's controller walk. It goes back to the screen's corner when the belt is not drawn.
- One icon's space between each group on the belt.
- Every belt box, the ammo tab and the Messages notice are white blocks with an ink edge and a hard shadow, the same in every theme. The hands stay round. The speed in use is marked like the wheels' pointed cell.
- A side slot (belt, holster, webbing) carries an L or R tag in its top right corner. L is dark, R is light. An empty side slot says just Belt, Web or Holster. A side word too wide is cut to its first letter.
- A lit lamp on the belt glows bright amber on a dark rim in every theme.
- The belt's count is red only for ZeD's own errors.
- The buckle opens the Info tab.
- A left click on a belt hand puts its item away, as the controller's A does.
- A passenger keeps the belt and gets no dash.
- The belt, watch and moodles come back after Escape and Resume.
- Inventory headings: the container's icon and name, then weight and count, with buttons at the right end. Selection buttons sit in the heading and transfers in the footer. Each Loot column has its own Take all. The name keeps its room and the buttons give way first.
- The grid view fits whole cells. The list shows name, weight, Category, then condition when there is room.
- Heading and footer icons have a touch of color. The Filter icon is a funnel, mixed in and blue out.
- Loot all and Transfer all are word buttons.
- New choice for worn and held things: their own group at the end of the list, as the game sorts them, or a line to the Equipment tab.
- The drag chip reads No room over a container that cannot take it. Controller X into a bag that cannot take it says No room over the character's head and moves nothing.
- Hold A quick-uses only in your own bags, and the footer names it.
- Grab one, half or all on a closed stack. A double-click on a closed stack takes the whole stack, in one or several Loot columns. Controller A on a closed World stack opens Grab, and B opens the stack. Grab stays on a narrow card.
- Pick all sits beside Filter. The Filter hides what does not match.
- Transfer all drops on the floor when the World window is shut, as the game's own does.
- Put in Container fills the container on show, and every take lands in the bag on show.
- To floor grays in a shut car with the game's reason and refuses through a shut car window. Lite keeps Same type.
- Move To on a held item: a refused move leaves the item in hand.
- A padlocked crate offers Loot all to whoever carries its key. A combination lock stays shut.
- Put things back: an item picked up in the same moment as eating is no longer sent back to the crate. A map read from a bag or the floor stays out while the paper is up and goes back when it is folded. A notebook goes back to its bag after a Journal write. With Put things back off, both stay on you.
- Shift and double-click on a garment in a container takes it and wears it, as the game does.
- A container renamed the game's way shows its own name in the World window, Loot all, Cooking and Mechanics.
- Container buttons are tinted by their picture's color. The container on show takes the tabs' lit accent panel with its picture on top.
- Menu rows that name a container (a body, a trunk, a crate) show that container's picture.
- Controller: Down into a container's button row lands on Loot all, and Up from the first row lands on it too. Down past the last row wraps to the footer's Take all or Transfer all. Up from the footer lands on the last row on show.
- Controller: X on a crate's rows takes all. RB on the World rows goes to the next container. Y lands on the crate you face.
- Berries and mushrooms are named as the game names them, by the Herbalist trait. The item card shows no poison and shows nutrition only with Nutritionist or a readable package.
- Item card: clothes' main button reads Wear, the game's word. A card with no main verb puts the controller on More, never Drop. Hold A says Use only where the card does. Wipes and thread have no Use.

## Object cards and appliances

- Every object card's buttons sit in a band at the card's foot: a danger button leftmost, the main one rightmost, the state line at the band's left. Buttons that do not fit wrap to a second row.
- Object cards fill the drawer they open in. The title keeps its room; the full-view key, the count and the arrows give way first.
- A full card shows as the half card where the window cannot hold it beside the inventory.
- Closing the World window ends the card, and a placement's handles go with it. A card closes past the game's own reach. Only the card's own actions hold it open while you move.
- Loot columns pushed out by a card come back when it closes.
- A card's question belongs to the object it asked about: it closes when the card shows another, and Yes checks the object again.
- Hovering a feeding trough or a planted plot shows the game's facts in ZeD's balloon, placed away from the character. Safe mode brings back the game's box. Other mods' hover boxes are left alone.
- The stove's Turn on, and A at a stove, only turn the stove on.
- Repair names the item it uses up.
- Laundry: the card shows a tile floor or a painted wall behind the machine, kept inside the card. The washer, dryer and washer-dryer faces are redrawn to fit the half card and draw at whole zoom only, at every size.
- Laundry: one press queues one set of actions, and the controls gray with a reason while it runs. The clothes inside read Bloody, Dirty and Wet in the game's words. The dial shows the load's real progress. The Wash, Rinse and Spin lamps step as the cycle runs. The Simple form's word reads Running or Stopped with the phase beside it.
- Laundry: Door walks over first when the machine is out of reach.
- Fire: Light lists petrol, tinder and plain things before books, and never leads with something you keep (skill books, recipe magazines, maps, favorites). With only kept tinder it waits and says so.
- Fire: All fuel takes plain fuel only, never kept things from any crate in reach. Add fuel jumps to a plain row. Light names the lighter when tinder is there but nothing to light it.
- Fire: Take apart names what will drop. The grill swaps an empty tank for a fuller one in one step.
- Fire: a campfire indoors beside a floor that can catch shows a warning while lit or offered, and the character says it when lighting it.
- The Put out icon has a red extinguisher with a white hose.
- Fluid: From and Into sit side by side with ten segments each, the pour hatched. The amount is set with - and + in quarters. The other containers are listed below, and a mix or tainted liquid lists its shares.
- Fluid: Empty names its container. Stop covers the walk and the pour. Two quick presses pour once. Far containers walk first. Seated, the game's window opens.
- Fluid: wells hide their amount, as the game does. A container whose object was replaced is found again on its square.
- Power: starting a generator indoors warns about fumes from the card, the pop-out and the Lights wheel. Turn on grays at condition 0 with the reason. The Lights wheel picks the nearest generator and fire.
- Power: controller A works on a fresh pop-out at once. Disconnect needs no skill. Add All and a can's Add join the fuel chain and the buttons wait for it.
- Info on a far fire or generator walks over first. With no path, the game's own Info runs.
- Animal tracks: a half card, the picture and compass above the facts, values cut to the card. The track tag is plain and follows a track you carry.
- Medical check: on the full card the injury list and its treatments sit beside the figure. A doctor sees what the game's panel shows, with no percent outside cheat mode. B shuts the treatment menu first.
- Farm plot: water uses the game's colors. The controller opens on Water, Sow or back, never Fertilize. Dig up looks for the shovel again and says so when there is none. Garden labels are the shortest unique start of each crop's name. A trampled plant reads Destroyed.
- Farm plot: Treat on aphids sprays what the plant needs in one press and one walk. Water from lists every container with water, the one in hand first, and keeps your pick.
- Trough: the Food tag follows the feed amount. Add and Take move one item, and Add All and Take All sit beside them. The trough card comes back after a pour.
- Hutch: Put in grays with the game's Hutch full or Doors closed. A bird's Info returns to the hutch card on B. The Birds heading and egg count use the game's words. Reach matches the game.
- Butchering hook: Remove corpse asks first. A part the animal does not have reads No. Add corpse grays with the game's reason unless a body passes the game's test.
- Lock: the dial holds still under the Lock question, which names the code. The needs line says main inventory and finds the padlock with its keys. A wrong code is refused at once with no walk.
- The build preview's strength follows a Carpentry level gained while it is open.

## Crafting and building

- A stuck recipe with every row green asks the game which input is short and marks it. The line under Craft names the real cause, not always a workbench, and says Needs a table or counter nearby.
- Search matches every type an ingredient slot takes. An item's Craft resets the category. The Category menu counts what the list will show. Sort: Recent is gone and the Sort box names the sort in use.
- A pinned recipe stays listed under any Show. The game's favorites join the pins. Pins have no cap in Craft or Build.
- A Max key, and no amount where the most is 1. No amber Surface square. A second click keeps the card open and Escape closes it. No repeated title row. The Station box shows only with a station.
- Craft's empty list points to Build. The Journal opens a recipe in Craft or Build.
- Craft grays and refuses while a craft it queued is still queued. The use count goes up as each craft starts. The card's counts are the game's.
- The alternatives list shows each item under the chosen type. A craft uses the chosen items and no other, and Max counts only what the choice covers. Chosen items that are used up drop out. A chosen item out of reach stays chosen and the craft refuses; items on the ground count only on your square or the one beside it.
- A progress band at the craft card's top while it runs, with an X to stop it.
- Tool and kept rows carry the game's notes.
- A failed walk sends back every input moved for the craft.
- Every category is a controller stop and the list scrolls to it. Controller B with a card open shuts the card, never the running craft. The controller's stops follow a filtered list.
- The Build list opens on Show: All. A row short of skill carries that skill as a red tag, such as Carpentry 3.
- A double-click on a Build row starts placing it. Controller: A on the row, then A on Build.
- Build: controller A places on the game's build cursor. The cursor comes back after a build ends. Build waits while a build is queued or running. Escape drops the cursor, and so does closing the World window.
- Build: the cursor starts on the preview's facing, and the preview's arrows turn it like RB and LB.
- Build: containers are read again as you move. The recipe's inputs move into the inventory before the walk and the kept ones go back after. The alternatives list picks the materials the build uses.
- Build: the card names the missing skill in the game's words, whole, on its own line. Controller B closes the card and returns to its row. A Build card has no item rows.
- On the half card a recipe's card takes the list's place with a Back key. The list never runs wider than the tab.
- The recipe preview opens while seated in a car. Leaving the preview puts the recipe list back.

## Cooking

- Time left is in game minutes, measured from the food's own cooking rate after a few minutes at that heat. Until then the row shows its percent.
- One ingredient row per type, with its state in the game's words (fresh, stale, rotten, cooked, burnt, frozen). Make takes only that row's items. Rows read each item's own name.
- Make grays past what the dish can hold and while its adds are queued.
- Seasoning is listed once the dish has its first ingredient. Make adds ingredients before seasoning. A started dish counts as a base, so salt and pepper can go in.
- The Hunger line is the made dish's whole total.
- A gray row's reason shows beside the controller prompts.
- Rows whose items are not on you say where they are (Crate, Floor), right after the name.
- Dishes already made are listed with the dish of the same name.
- The tab shows while a base is in reach. Make brings the base to you first and puts the dish back where the base came from.
- The tab opens on the last dish made.
- On the half card the list stacks over the dish.

## Vehicles

- On a controller, the button hints sit above the dash while seated.
- Closing the World window or pressing U ends a hood look and shuts the hood. E at an open hood closes it. Leaving the Vehicle tab no longer ends the look; walking more than six tiles away does.
- The key line reads On you, Key in ignition, Hotwired, Not needed (only with easy use) or No key. The dash's key says No Key, and dash switches name themselves on hover.
- The dash's first controller stop is the ignition. The wheel says Drive lets go. Seated, D-pad Up opens the car's wheel.
- A car's right-click has Enter Vehicle and Vehicle Mechanics.
- Vehicle tab: the engine, battery, gas tank and muffler sit in the side columns with the brakes and springs, six mirrored rows each side. The car draws at whole zoom, 2x at 4K, and the summary takes the freed room.
- Vehicle tab: the parts are drawn pictures, out of their boxes, with no grid. Their condition colors are calmer. Hood and trunk have panel texture.
- Vehicle tab: wear by condition. Green is clean, yellow has a scratch and a speck of rust, red has rust patches grown from where water runs. Damaged glass shows cracks.
- Vehicle tab: the frame, roof and tow hitch take a light wash of the vehicle's overall condition. Trailer hitch arms are square tubes. A trailer's left and right springs and brakes line up.
- Vehicle tab: on the Light theme the car diagram is clear, not muddy.
- Vehicle tab: Take engine parts warns in the game's words that it sets engine condition to 0. The battery's Uninstall says the engine must be off. Install no longer asks for the part off first. The game's "Can be repaired once uninstalled." line shows.
- Vehicle tab: an opened card puts the controller on the main button. X opens the game's part menu at the focused stop, and B shuts it. The real odds of damage show beside the success bar.
- Vehicle tab: on the half card the list stacks over the right pane. A car keeps its number among cars of the same name.
- Vehicle tab: one press queues one chain. The buttons gray while it runs, and the Cancel band covers the whole chain from the walk on. Install uses the spare you picked.
- Vehicle tab: while paused every button, Smash's question, Inspect, Close hood and the right-click refuse and say why. A button on a part that is already gone says so.
- Vehicle tab: Install grays with Too heavy for inventory when the spare will not fit. Repair grays at full condition (now also on the engine and the lightbar). Seated in any car the part buttons gray with Must exit vehicle.
- Vehicle tab: Install on a missing part stays in view, grayed when folded, with the types that fit.

## Character tabs

- The body figure sits framed in the card's left half at whole zoom, with the text in the right half, stacked when a half is too narrow. This covers Health, Thermal, Equipment's defense view and the medical card.
- The figure's grid is replaced by a height ruler to the top of the head (5'9" for him, 5'8" for her), with the height chart in the frame's margins, in Lite too.
- The figure has flesh on the skeleton, skin tone and wounds with their care drawn on it.
- Health: a healthy part has no tint; a hurt part takes its worst injury's color. Bones stay light in every theme.
- Health: strained muscles take their own tint by level (violet, pink in the colorblind sets), on the Health tab and the medical card only. The summary counts strain apart, such as "No injuries, Muscle Strain: 6".
- Health: with an injury the tab is a treatment card. The middle column lists each injury worst first, then each strained part. The footer has a list of parts and Treat.
- Health: a click on a wound opens its treatments. An empty menu names what is missing. A bandage's card bandages the worst wound. Pills read Take Pills. The controller starts on the worst wound.
- Health: dropping an item on a body part or wound row treats it, as the game's health panel does.
- Health: the weapon and bags go back on after an exercise started from the tab ends, once the character stands idle.
- Equipment: an empty slot (a list row or doll box, click or controller A) opens a list of what fits, and a pick wears it. A double-click on a worn row, box or belt row takes it off. Empty belt slots always show.
- Equipment: a two-handed weapon shows dimmed in the off hand as (both hands). Off hand and Two hands are buttons on an equipped weapon's card, Two hands only where the game offers it. A weapon dropped on the doll's Main or Off box goes to that hand.
- Equipment: a layered slot's card closes once its item is taken off, not showing the layer under it. A hat dropped on the doll keeps the hoodie on. Drop grays with the game's reason in a shut car. A garment swapped into the same slot opens its own card.
- Equipment: the list's columns shrink to fit after you drag a column's width. The Scratch and Bullet heads fit.
- The Equipment doll and the Identity photo keep their size and scroll away, cut at the view's edge.
- Thermal: the core meter follows the Hypothermia and Hyperthermia moodle levels. Wetness uses the game's green-to-blue colors and the Wet moodle's steps and words. The grid reads %, as the detail box does.
- Thermal: the grid drops to one column where two would hide the names. A folded figure keeps no hovered part.
- Info: weight rounds as the game's page does. The profession name reads as the game writes it. Gray hair reads Gray. Survived for shows only when your watch shows the date. A character with no traits keeps the empty line.
- Info: the mouse wheel over the bust scrolls the tab, and the full body's zoom has limits.
- Skills: pins are kept by skill. Books are known by level and by the game's reading rules. Book titles drop their own numeral and volumes are in order. Right-clicks and clicks inside the scroll view land on the right row.
- The Skills, Health, Info and Protection keys work while paused.
- Tabs use the game's words Inventory, Temperature and Info.
- Journal: Save refuses blank text and waits while a write is queued. The delete question blocks other clicks and goes when you leave the tab. The kills heading folds only on its own press.
- Journal: an old entry's day counts on the real calendar. The quick note locks a notebook the way the game's write window does, and Enter works in it.
- Journal: each entry's stripe runs its whole height. The Notebooks page bar fits narrow cards.
- Journal: the controller walks every row of a long log before Save and moves past entries with no tag. B stops a read in progress.
- Journal: the page you picked is kept for the session.

## Radio, TV and gadgets

- Two-way radios take a battery in and out.
- Headphones only where the game takes them: walkies gain a Headphones row and TVs lose it. A pair already in can still come out.
- A CD player shows no channel or band rows.
- A walkie anywhere in your bags is in reach.
- On a two-way face the controller lands on VOL.
- With no radio, the Character window says No radio on you.
- Lite's radio card has the game's Add, Edit and Delete preset buttons.
- Battery and media buttons act on the set the tab shows.
- Turning a playing set off stops its disc at once.
- A second walkie, or a face drawn late, gets its own controller stops.
- Device Options on a car's radio shows at 4K. A car's built-in ham radio has a card.
- A set next to you works at once and one across the room walks over first. A car's radio works only from a front seat of that car.

## Menus, wheels and controller

- The right-click list's heading names its target in the rows' own text color on every theme.
- Pop-up lists shut when not in use: a click outside, the window hidden, the tab changed, an action started, walking or an unrelated key. In split screen one player's actions no longer shut the other's lists.
- The Medicine chord treats the worst wound first in care order and only takes off a dirty bandage.
- Drink only where the game offers it. Eat uses the game's opening and too-full checks, on the card and the controller's hold. Quick Eat and Drink skip burnt, known poison, raw-dangerous and known-tainted food.
- Fixed: the quick lists threw an error for every food, pill or book.
- RB in a chord or the zoom no longer reloads. RB+B draws the best weapon and never holsters the one in hand.
- Controller Up and Down step the right-click strip. Controller A on the open tab folds it.
- Escape closes ZeD's map instead of opening the pause menu, and leaves a map note being typed alone.
- Crafting opens by hand, and the nearest bench gets its own slice.
- Holding D-pad Left opens Weapons. Map opens the map at once.
- A click on Hungry, Thirsty, Bleeding or Injured opens the quick list.
- The hint strip teaches the wheels and quick actions in the first hours. It steps clear of the moodles in every layout, and an empty strip leaves no box.
- Quick chords work inside the windows.
- The same key or Y closes what it opened. Nothing opens when you switch to a controller.
- Hide interface left the mouse's window menu, which had no way back. It stays on the controller's View wheel.
- Jammed names the Rack key, on the card and the belt's gun card.
- The controller's Controller map and Moving page say what A and X do. A mouse tour names the guide key.

## Windows, tabs and HUD

- The tab side starts pinned.
- The window menu leads with the Keyboard map, ZeD setup and Show me around, and has Style.
- While paused, moves between bags still work and only uses wait.
- All 22 window tabs have color icons, with a darker set on Light.
- The World window opens on the container you face. Seated, it opens on the glove box or your seat, with no Floor.
- Controller Y lands on that container's first row, and a later Y returns where it left.
- A plain click on a container's picture shows it alone. Ctrl-click or hold A adds a column. This works for the Character window's bags too.
- The container on show is lit in the world with the game's highlight and outline option. A hidden loot page no longer keeps lighting the crate you face.
- The game's red error box is hidden in game. ZeD's Messages notice takes its corner. It is red only for ZeD's own errors. A click or the controller opens Messages. The Error box setting brings the game's box back.
- On a new error a small Error marker with the count rises under the notice, holds 3 seconds and slides back. Red for ZeD's errors and gray for others'. Repeats stretch the hold.
- Chat window: by default at the screen's bottom beside the chat key, and narrower.
- Chat window: a roll box in the title bar rolls it down to the screen's edge and back. New lines while it is down raise the chat key's count.
- Chat window: a pin keeps it open, and pinned with the pointer off it ghosts out of the way. A ghosted window takes no presses. A pinned window reopens on the next join.
- Chat window: on a narrow screen it stands above the belt.
- Scroll bars share one line with the frame on every edge.
- Strip scroll arrows are two equal halves with a line between, on the container and tab strips of both windows, in every theme.
- A footer with nothing to say keeps its border line.
- Balloons draw over the drawer's divider.
- An item card over a tab card has a 1 px line all round. A card over a tab that hides stays open.
- The game's search window stays hidden when the game restores it from its saved layout.
- Paper is 10% lighter: the guide book, notes, paper maps and every paper surface.

## Maps and the survival guide

- The guide's bubble shows on default settings. F1 with no tab topic opens the book on its contents.
- The guide's ads are printed in the book's one ink, with no reversed type.
- The ZeD setup chapter describes the one Style switch, Full or Lite.
- The eating page shows calories only with Nutritionist or a readable package and uses Herbalist names.
- The Map key folds ZeD's unfolded map while paused. The drawer's wheel zooms nothing while the map is unfolded.
- The note box is a controller stop, and Edit note opens the controller keyboard on the note's words. The side list's delete buttons stay out of the controller's ring.
- Read Map runs the game's own action, and ZeD's paper opens when the read ends.
- The light is checked when a map opens or unfolds, and an open map stays open into the dark.
- A world map that failed to build is tried again a second later.
- The first mark uses a pen before a pencil when no ink is chosen, and the toolbar shows that ink.

## Other mods

- Dishes: the ValuTech and Premium Technologies dishwashers and the Wash-O-Matic industrial machine have a front panel card with live state, START and the cycle keys. The door opens the contents in the Loot pane and the band says what stops it. Without Dishes there is no card.
- Dishes: oak cabinets fill the card beside the home machines and a white tile wall sits behind the Wash-O-Matic. Its hood rides a track and shows raised while stopped.
- Dishes: the gears replace Dishes' Cycle and Front Panel buttons while the face card shows. Turn on is the power icon, lit while it runs. The World window titles a dishwasher by its make.
- Dishes: a dish's state shows after its name, such as Plate (Dirty), in the list rows, a stack's heading and the grid's hint.
- With Wounds Overhaul, Minimal Sidebar, Custom Map Labels, Responsive UI, Vehicle Swiss Knife, Improved Hair Menu, NeatUI Hairstyler, Spn Hair API or Mod Folders on, ZeD no longer hands its windows back to the game. With Wounds Overhaul the Health key opens ZeD's Health tab and its Wounds Overhaul support.
- A mod's repair recipe with no required item no longer throws an error from the item card and the Vehicle tab.

## New game and the profession buckles

- Each profession row shows its belt buckle. Rows are taller and a buckle fills at most 80% of its row, at every UI scale.
- Chef: a serving platter in French blue enamel with a chef's knife and fork, CHEF on a French blue ribbon and a red stripe on the toque's band.
- Nurse: a brass oil lamp with an amber stone for its flame, laurel up both sides and NURSE in white on a red ribbon.
- Electrician: a spark leaping the gap between two rods through porcelain insulators, LOCAL 369 on red and wire gauge slots marked 10, 12 and 14 cut into the top.
- Garage: a Kentucky license plate in light brushed brass with WRENCH in blue enamel and a bolt in each corner.
- Security: a wide oval plate with five bronze stars.
- Angler: a bass leaping from turquoise water on an antiqued field.
- Burglar: a stolen wrestling title plate reading CHAMP, with a blue globe, ruby stones, a sunburst and a rope border.
- Forge: a narrower anvil with a shorter horn and a brass waist ring, amber gems for sparks and in the strike lines.
- Engineer: a list of common equations, with a driver bit coming out of each cut corner.
- Timber: a round plate with a circular saw blade edge, bronze, red axe handles and LUMBER on the ribbon.
- Construction: a round plate with a fine saw-tooth edge, a safety yellow hard hat and LOCAL189 on the ribbon.
- Fire Dept: a yellow hydrant over silver crossed axes.
- Farmer: a red barn with an amber hay pile in the open doorway, a white picket fence and FARMER on a green ribbon.
- Ranger: green pines on a bronze range and RANGER on a yellow ribbon.
- Rancher: a darker field and a larger steer skull with a turquoise stone in its brow.
- Welder: a classic welding mask with a green lens, a light blue gem for the arc and softened corners.
- Police: silver laurel either side of the star and the POLICE banner in blue enamel with brass letters.
- Doctor: green snakes and a ruby. Kentucky: a Kentucky blue ribbon. Tailor: a larger sewing machine standing on its ribbon. Carpenter: softened corners.
- On 16 buckles the picture tucks behind the ribbon, and every ribbon draws cleanly on top.
- Unticking Zombie Migrate sets Redistribute hours to 0 again.
- The Traits help band grows to the longest description.
- Save build offers a free numbered name and asks before replacing. A preset saved under a built-in's name reloads as saved.
- World's Next help names the spawn location. The debug shutoff rows use the game's label.
- Spawn's map and Looks' figure go back to the game's screens when you leave the view and in Safe mode.
- The New game card scrolls as one when it reaches the screen's height.
- The menu music comes back after a voice preview.

## Translations

- New words in this release are in all 28 languages, including the belt's side tags, the Smart menu and Smart attach settings, the chat window's help and the object cards' new lines.
- The desktops are in Dutch.
- The menus' new words are in Danish and French, and six missing Danish words are filled in.
- Safe mode messages and the translators' guide point to Options > ZeD setup > Troubleshooting in all 28 languages.
- The survival guide's ZeD setup chapter is rewritten for Full and Lite in all 28 languages.

## Speed

- The unfolded world map is made once and kept between unfolds, so about 3 MB no longer builds up each time.
- Options' Find keeps its results instead of searching every frame.
- The Info tab refreshes twice a second on the clock instead of every 30 frames.
