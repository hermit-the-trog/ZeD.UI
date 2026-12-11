# ZeD-GUI watch add-on guide

*Written Oct 16 2026, when the watches moved onto plates and the steel Timez became the mod's own item.*

## What the add-on is

A separate mod that requires ZeD-GUI and adds more watches. The scope is more watches on the same controls. There are no new features and no new buttons. ZeD-GUI keeps covering vanilla's eight watches and its own steel Timez. The add-on only adds watches on top of those.

Every watch, ZeD-GUI's own included, goes through the same registration. The steel Timez was built the way an add-on watch will be, so the route has already been proven in game.

## What one add-on watch needs

| Piece | Where it lives in the add-on | Made from |
|---|---|---|
| The item, left and right wrist | `42/media/scripts/<Addon>_Watches.txt` | Copy the Timez block in ZeD-GUI's `42/media/scripts/ZeD_Watches.txt`. `ItemType = base:alarmclockclothing`; `ClothingItemExtra` points at the other wrist. |
| The wrist look | `42/media/clothing/clothingItems/WristWatch_<Side>_<Name>.xml` and a texture in `42/media/textures/` | Vanilla's square or round wrist model with your own texture. Each XML needs its own GUID, which must never change. |
| The GUID list | `42/media/fileGuidTable.xml` | One `<files>` entry per clothing XML. |
| The ground model | A `model` block in the script and a texture in `42/media/textures/WorldItems/` | Vanilla's `WorldItems/DigitalWatch` mesh, or the classic one, recolored. |
| The inventory icon | `42/media/textures/Item_<Icon>.png`, 32 × 32 | Vanilla's icons are pixel art. Recolor the nearest vanilla icon. |
| The name | `42/media/lua/shared/Translate/EN/ItemName.json` | `"Base.WristWatch_Left_<Name>": "..."` (it merges with vanilla's file, it doesn't replace it). |
| Where it turns up | `42/media/lua/server/Items/<Addon>_WatchLoot.lua` | Copy ZeD-GUI's `ZeD_WatchLoot.lua` and change its `PAIRS`, e.g. join wherever the Expensive watch appears. |
| The face on screen (the plate) | The picture and its state pictures in `42/media/textures/<Addon>/watch/`, plus a data table | Draw it with ZeDUI/tools/physpx (`d_watches.py` / `d_timez.py` are the patterns), register it in `plates.py`, export. |
| The small watch on the belt (optional) | `42/media/textures/ZeD/physpx/mini/<plate>.png`, 44 × 46, with `_night` and `_lit` pictures, plus an entry in `ZeD.WatchMini.SPEC` | `ZeDUI/tools/physpx/d_miniwatch.py`. Without one the watch shows its full face in the corner. |
| The registration | One call in a client Lua file | Shown below. |

## The registration call

```lua
require "ZeD/ZeD_Watch"
ZeD.Watch.register {
    plate  = "addon_diver",                                   -- the plate's id (its picture's file name)
    items  = { "Base.WristWatch_Left_Diver", "Base.WristWatch_Right_Diver" },
    design = AddonWatchPlates.addon_diver,                    -- the plate's data table, from the export
    texdir = "media/textures/Addon/watch/",                   -- where its pictures are
}
```

Leaving out `design` and `texdir` means "the plate is in ZeD-GUI's own PhysPx". Only ZeD-GUI's built-in watches do that.

A small watch on the belt needs an entry of its own:

```lua
local function ink(r, g, b) return { r = r, g = g, b = b } end   -- 0 to 1
ZeD.WatchMini.SPEC.addon_diver = { kind = "digital", fg = ink(0.12, 0.14, 0.09), off = ink(0.66, 0.67, 0.64),
    nightFg = ink(0.10, 0.12, 0.08), light = true }        -- an analog one: kind = "analog", ink, nightInk
```

## What the face can do

A watch's features come from its plate, not from code. There is no feature list to declare.

| Feature | How the plate gets it |
|---|---|
| The time, seconds, day, date, PM | Display fields `time`, `sec`, `day`, `date`, `dateMD` (month and day), `mon`, `pm` |
| Thermometer (CaZio's perk) | Fields `temp` and `tempUnit` |
| Speed marks and PAUSE | Fields `speed` (bars) and `pause` |
| Alarm shown | Field `alm` / `almTime`, the lamp `alarmOn` |
| Hands | A `clock` part |
| Date window that stays while the alarm is being set | A field reading `dateWin` |
| Night | A `dark` state picture, plus `night` colors on the live parts. Every watch dims after dusk. |
| Light | A click area `light` and a `lit` state picture with `lit` colors. Lit for 3 seconds. A weak bulb (the CaZios') is `light = "bulb"` in the plate's data with `bulbDay` and `bulbNight` pictures: the night stays under it. |
| Glowing hands (the expensive one) | `night` colors that are brighter, not dimmer |

**Controls.** These are the click area ids the watch understands:

- **`speed`**: steps through the game's four speeds (play, fast forward 1 and 2, wait). Nothing while paused, and on a server neither this nor `start` does anything.
- **`start`**: pauses or runs.
- **`alarm`**: turns the alarm on or off, or closes the setting if it's open.
- **`set` or `crown`**: opens or closes the alarm setting.
- **`light`**: lights the face.
- **`setdn` / `setup`**: the hour −1 / +1 while setting, with `needs = "setOpen"`. One step past 23 or before 0 is OFF.

`speed0` (pause) to `speed4` set that speed, and `alarmtoggle` turns the alarm on or off without closing the setting. Any other id does nothing on a plate.

**Alarm setting readout.** Digital faces use `setTitle`, `setVal` and `setHint`. Analog faces use `setText`, plus `setHint` where there's room.

## The rules the built-ins follow

- **Sizes:** digital plates are 124 × 176 and analog ones 150 × 176. The full face is drawn at whole multiples (1×, 2×): in the top right corner, over the belt when the small watch is pressed, and on the item card. With Watch set to Simple, or in Lite, a plain clock stands in for the plate.
- **Brand perks stay distinct:** CaZio has the thermometer, Timez has the glow (a CaZio's light is only a weak bulb). A new brand should have its own reason to exist, not a copy of both.
- **Control positions match across a family:** SET top left, ALARM top right, SPEED bottom left, START bottom right.
- **One screen color:** every watch screen is the same grey. Add-on watches use the `lcdwatch` glass (`d_watches.py`; the day screen `#b3b7ab`, the dark figures `#1a1c16`, the unlit segments `#a6aa9f`, its night ramp `lcdwatch_n`) so they match the built-ins. The only other screen is the Timez glow (`lcdglow`), and only a watch with a light has one. No negative (light on black) displays.
- **Pixel fonts:** they have no lowercase, so brand names print in capitals unless the logo is drawn into the art.

## Checking an add-on watch

- `test_watch.py` covers every registered item: picture equals the preview by day, at night, lit and while setting, plus every control. Copy its `ITEMS` list.
- `platesame.py <plate>` proves the game's Lua draws the plate exactly as the preview does.
- In game: `ZeDUI/tools/qa/zedqa_watches2.lua` wears each watch in turn and screenshots it.

## Where the pieces are in ZeD-GUI

- `42/media/lua/client/ZeD/ZeD_Watch.lua`: the registry, the readout, the controls.
- `42/media/lua/client/ZeD/ZeD_Plate.lua`: the shared plate template, including the night and lit colors.
- `42/media/lua/client/ZeD/PhysPx.lua`: ZeD-GUI's plates (generated).
- `42/media/scripts/ZeD_Watches.txt`, `clothing/`, `fileGuidTable.xml`, `lua/server/Items/ZeD_WatchLoot.lua`: the steel Timez, the working example of an added watch.
