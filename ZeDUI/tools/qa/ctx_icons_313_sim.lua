-- ZeDUI/tools/qa/ctx_icons_313_sim.lua  (Dec 11 2026, punch 313; ZeDUI/qa/audits/2026-12-11_context_icons.md)
-- Hermit: "I feel like I saw some multiplayer icons that are not ours that looked odd. And we may be missing some
-- context menu icons outside of the multiplayer context menu as well." With no game running, on the REAL
-- ContextIcons.lua, ContextPxIcons.lua and ContextMenuRegistry.lua:
--   ROWS   each row the audit found bare (two letters), with a borrowed first-word icon or with the game's picture
--          now names its ZeD icon, in the game's English words (a placeholder filled as the game fills it)
--   PICS   the two new drawings (crowbar, lightning) and every icon named have their pictures at 16, 24, 32 and 48
--   BUG    a row with the game's debug picture (the beetle of addDebugOption, the bug icon) draws ZeD's bug, tinted
--   BED    a row with the game's sprite whose submenu acts on something with a bed type draws ZeD's bed; a chair's
--          row (Rest, no bed type) keeps its picture
--          (and ZeD's own bare rows: the map's color, grids and sharing, the espresso machine)
--   KEEP   a row whose own picture is not the game's bug keeps it; a row ZeD's map names keeps ZeD's icon
-- Run from the repo root:  lua51 ZeDUI/tools/qa/ctx_icons_313_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]ctx_icons_313_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CLIENT = ROOT .. "42/media/lua/client/ZeD/"
local SHARED = ROOT .. "42/media/lua/shared/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function exists(p) local f = io.open(p, "rb"); if f then f:close(); return true end; return false end

local stub
stub = setmetatable({}, {
    __index = function(_, k) if type(k) == "number" then return nil end return stub end,
    __call = function() return stub end,
    __concat = function(a, b) return tostring(a == stub and "" or a) .. tostring(b == stub and "" or b) end,
})
function require() end
local function load(path)
    local fn, err = loadfile(path)
    if not fn then return false, err end
    return pcall(fn)
end

-- the game's English for the keys the rows use (EN/ContextMenu.json, IG_UI.json, Farming.json)
local EN = {
    ContextMenu_Trade = "Trade with %1", ContextMenu_Wake_Other = "Wake up %1", ContextMenu_Door_option = "Door",
    ContextMenu_Window = "Window", ContextMenu_Curtain = "Curtain", ContextMenu_Force = "Force",
    ContextMenu_Force_cannotBeForced = "Cannot be Forced", ContextMenu_Force_isBarricaded = "Is Barricaded",
    ContextMenu_Climb_Ladder = "Climb Ladder", ContextMenu_Climb_Down_Ladder = "Climb Down Ladder",
    ContextMenu_PlumbItem = "Plumb %1", ContextMenu_TrapTake = "Disarm and take %1", ContextMenu_TrapPlace = "Arm and set %1",
    ContextMenu_TrapControllerLinkTo = "Link to %1", ContextMenu_Write_Note = "Write Note on %1",
    IGUI_DeviceOptions = "Device Options", ContextMenu_Unjam = "Unjam %1", ContextMenu_Create_From_Ingredient = "Create %1",
    IGUI_media_readLabel = "Check Back Cover", ContextMenu_RefillContainer = "Refill container",
    ContextMenu_GetCompostItem = "%1 (take %2%)", ContextMenu_AddCompostItem = "%1 (add %2%)",
    ContextMenu_Full = "Full (%1)", Farming_Mildew = "Mildew", Farming_Pest_Flies = "Pest Flies",
    Farming_Slugs = "Slugs and Snails", Farming_Aphids = "Aphids", ContextMenu_GetBones = "Get Bones from %1's skeleton",
    ContextMenu_Animal_CheckZone = "Check Zone %1", ContextMenu_Feed = "Feed", IGUI_char_HairStyle = "Hair",
    IGUI_char_BeardStyle = "Beard", ContextMenu_TieHair = "Tie Hair into %1", ContextMenu_TrimBeard_For = "Trim Beard into %1",
    IGUI_InflateTire = "Inflate Tire", IGUI_HeadlightFocusingUp = "Focusing up", IGUI_HeadlightFocusingDown = "Focusing down",
    IGUI_SpawnHorde_RemoveAllZombies = "Remove All Zombies", ContextMenu_Medical_Check = "Medical Check",
    ContextMenu_ViewSafehouse = "View Safehouse", ContextMenu_SafehouseClaim = "Claim Safehouse", ContextMenu_Sleep = "Sleep",
    ContextMenu_Rest = "Rest", UI_ZeD_Map_ChangeColor = "Change color", UI_ZeD_Map_CellGrid = "Show cell grid",
    UI_ZeD_Map_TileGrid = "Show tile grid", UI_ZeD_Map_ShowAll = "Show the whole map", IGUI_Map_Sharing = "Sharing",
    UI_ZeD_Espresso_Make = "Make espresso",
    ContextMenu_Blue = "Blue", ContextMenu_White = "White", ContextMenu_Paint = "Paint",
}

-- the drawings
ZeD = {}
local okP, errP = load(SHARED .. "ContextPxIcons.lua")
check("load: ContextPxIcons.lua", okP, errP)
local PX, MK = ZeD.ContextPxIcons, ZeD.PxIconMark

ZeD = setmetatable({}, { __index = function() return stub end })
getText = function(k, a, b, c, d)
    local t = EN[k]
    if not t then return k end
    local args = { a, b, c, d }
    return (t:gsub("%%(%d)", function(n) local v = args[tonumber(n)]; return v ~= nil and tostring(v) or "%" .. n end))
end
getTextOrNull = function(k) return EN[k] end
getTexture = function() return nil end
getItemNameFromFullType = function(k) return k end
ISContextMenu = setmetatable({}, { __index = stub })
local okI, errI = load(SHARED .. "ContextIcons.lua")
check("load: ContextIcons.lua", okI, errI)
rawset(ZeD, "ContextPxIcons", PX); rawset(ZeD, "PxIconMark", MK)
local function pxExists(id) return exists(ROOT .. "42/media/textures/ZeD/wheel/16/zw_" .. tostring(id) .. ".png") end
rawset(ZeD, "PxIcon", { has = function(id) return id ~= nil and pxExists(id) end, tex = function(id) return "tex:" .. tostring(id) end })
rawset(ZeD, "tr", function(k) return k end)
setmetatable(_G, { __index = function() return stub end })
local okR, errR = load(CLIENT .. "ContextMenuRegistry.lua")
setmetatable(_G, nil)
check("load: ContextMenuRegistry.lua on the stubs", okR, errR)
local R = okR and rawget(ZeD, "ContextMenu") and ZeD.ContextMenu.Registry
if not (R and R.resolveIconForName and R._makeActionDef) then
    print("ctx_icons_313_sim: " .. checks .. " checks, " .. (failed + 1) .. " failed"); os.exit(1)
end
local function id(label) local _, i = R.resolveIconForName(label); return i end

print("-- ROWS")
local ROWS = {
    -- another player, on a server
    { "Trade with bob", "swap" }, { "Wake up bob", "alarm" }, { "Check Stats", "skills" }, { "Medical Check", "stethoscope" },
    -- the admin's Tools rows
    { "Teleport", "pin" }, { "Remove item tool", "trash" }, { "Spawn Vehicle", "car" }, { "Horde Manager", "group" },
    { "Trigger Thunder", "lightning" }, { "Make noise", "bullhorn" }, { "Radius: 10", "bullhorn" }, { "Radius: 500", "bullhorn" },
    { "Remove All Zombies", "skull" }, { "Vehicle:", "car" }, { "HSV & Skin UI", "paint" }, { "Blood UI", "blood" },
    { "Get Door Key", "key" }, { "Door Lock", "padlock" }, { "Door Unlock", "padlock_open" },
    { "Set Door Building Key ID", "key" }, { "Set Door Random Key ID", "key" },
    -- the safehouse keeps its house
    { "View Safehouse", "safehouse" }, { "Claim Safehouse", "safehouse_claim" },
    -- doors, windows, ladders
    { "Door", "door" }, { "Window", "window" }, { "Curtain", "curtains" }, { "Force", "crowbar" },
    { "Cannot be Forced", "crowbar" }, { "Is Barricaded", "crowbar" }, { "Climb Ladder", "ladder" },
    { "Climb Down Ladder", "ladder" }, { "Plumb Sink", "pipe" },
    -- traps, notes, devices, guns, crafting
    { "Disarm and take Bear Trap", "trap" }, { "Arm and set Pipe Bomb", "trap" }, { "Link to Remote Controller", "link" },
    { "Write Note on Notebook", "pencil" }, { "Device Options", "gears" }, { "Unjam Pistol", "unjam" },
    { "Create Omelette", "craft" }, { "Check Back Cover", "magnifier" }, { "Refill container", "fill" },
    -- farming and animals
    { "Compost (take 10%)", "compost" }, { "Compost (add 25%)", "compost" }, { "Full (Watering Can)", "watering_can" },
    { "Mildew", "spray" }, { "Pest Flies", "spray" }, { "Slugs and Snails", "spray" }, { "Aphids", "spray" },
    { "Get Bones from Cow's skeleton", "skull" }, { "Check Zone Daisy", "magnifier" }, { "Feed", "pet_bowl" },
    { "Kill", "knife" },
    -- hair and beard, the car's tires and lights
    { "Hair", "comb" }, { "Beard", "razor" }, { "Tie Hair into Bun", "comb" }, { "Trim Beard into Goatee", "razor" },
    { "Inflate Tire", "tire" }, { "Focusing up", "headlight_on" }, { "Focusing down", "headlight_on" },
    -- ZeD's own rows (Change color borrowed Change's rotate before)
    { "Change color", "paint" }, { "Show cell grid", "view_grid" }, { "Show tile grid", "view_grid" },
    { "Show the whole map", "map" }, { "Sharing", "group" }, { "Make espresso", "coffee_pot" },
}
for _, r in ipairs(ROWS) do check("ROWS: " .. r[1] .. " draws " .. r[2], id(r[1]) == r[2], id(r[1])) end

print("-- PICS")
for _, s in ipairs({ 16, 24, 32, 48 }) do
    for _, n in ipairs({ "crowbar", "lightning", "unjam", "headlight_on", "car", "bullhorn", "key", "bug", "bed" }) do
        check("PICS: " .. n .. " at " .. s, exists(ROOT .. "42/media/textures/ZeD/wheel/" .. s .. "/zw_" .. n .. ".png"))
    end
end
for _, r in ipairs(ROWS) do check("PICS: " .. r[2] .. " (" .. r[1] .. ")", pxExists(r[2])) end

-- the game's options, as ISContextMenu:addOption makes them
local function tex(name) return { getName = function() return name end } end
local function opt(name, extra) local o = { name = name }; for k, v in pairs(extra or {}) do o[k] = v end; return o end
local menu = { getSubMenu = function(self, n) return self.subs[n] end, subs = {} }
local function make(o) return R._makeActionDef(o, 1, menu, nil) end

print("-- BUG")
local d = make(opt("Tools", { iconTexture = tex("media/textures/Item_Plumpabug_Left.png") }))
check("BUG: the admin's Tools row (the beetle) draws ZeD's bug", d.pxIcon == "bug", d.pxIcon)
check("BUG: ... tinted like ZeD's icons", d.iconTintable == true)
d = make(opt("Vehicle", { iconTexture = tex("media/ui/BugIcon.png") }))
check("BUG: the bug icon row draws ZeD's bug", d.pxIcon == "bug", d.pxIcon)
d = make(opt("Teleport", { iconTexture = tex("Item_Plumpabug_Left") }))
check("BUG: a debug row ZeD names keeps ZeD's icon", d.pxIcon == "pin", d.pxIcon)
-- (Dec 17 2026) the rows under the game's Debug row, and their own lists, take its bug when they found no picture
menu.subs[12] = { getSubMenu = menu.getSubMenu, subs = menu.subs, options = { opt("Make Timer") } }
menu.subs[11] = { getSubMenu = menu.getSubMenu, subs = menu.subs, options = {
    opt("Researchable Recipe: Forge Crowbar"), opt("Show Recipes Used In (2)", { subOption = 12 }), opt("Teleport") } }
d = make(opt("Debug", { iconTexture = tex("media/textures/Item_Plumpabug_Left.png"), subOption = 11 }))
check("BUG: a row under Debug with no picture draws the bug", d.children and d.children[1].pxIcon == "bug", d.children and d.children[1].pxIcon)
check("BUG: ... and a row in a list under that", d.children and d.children[2].children and d.children[2].children[1].pxIcon == "bug")
check("BUG: a row under Debug ZeD names keeps ZeD's icon", d.children and d.children[3].pxIcon == "pin")
menu.subs[13] = { getSubMenu = menu.getSubMenu, subs = menu.subs, options = { opt("Some list row") } }
d = make(opt("Some mod menu", { subOption = 13 }))
check("BUG: rows under any other row are left as they were", d.children and d.children[1].pxIcon ~= "bug")

print("-- BED")
instanceof = function(o, cls) return type(o) == "table" and o._iso == true and cls == "IsoObject" end
-- (a tile's properties: get for the named ones, has for a flag; every tile of the game's with a bed type has the bed
-- flag too, ten kinds have the flag alone. newtiledefinitions.tiles, 42.23)
IsoFlagType = { bed = "flag bed" }
local function iso(props)
    return { _iso = true, getProperties = function() return { get = function(_, k) return props[k] end,
        has = function(_, f) return f == IsoFlagType.bed and (props.bed == true or props.BedType ~= nil) end } end }
end
local bed, chair = iso({ BedType = "goodBed", GroupName = "Simple", CustomName = "Bed" }), iso({})
menu.subs[7] = { options = { opt("Rest", { param1 = bed }), opt("Sleep", { param1 = bed }) } }
d = make(opt("Double Bed", { iconTexture = tex("furniture_bedding_01_8"), subOption = 7 }))
check("BED: a bed's row draws ZeD's bed", d.pxIcon == "bed", d.pxIcon)
check("BED: ... tinted, not cropped like a sprite", d.iconTintable == true and not d.iconTrim)
menu.subs[8] = { options = { opt("Rest", { param1 = bed }) } }
d = make(opt("Bed", { iconTexture = tex("furniture_bedding_01_8"), subOption = 8 }))
check("BED: on a server with no sleeping (only Rest), still the bed", d.pxIcon == "bed", d.pxIcon)
menu.subs[9] = { options = { opt("Rest", { param1 = chair }) } }
local seat = tex("furniture_seating_01_4")
d = make(opt("Chair", { iconTexture = seat, subOption = 9 }))
check("BED: a chair's row keeps its own picture", d.pxIcon == nil and d.iconTexture == seat, d.pxIcon)

print("-- THING")
-- (punch 353, B10) a row named after a piece of furniture: its first word is no verb
menu.subs[21] = { options = { opt("Rest", { param1 = bed }) } }
d = make(opt("Single Bed with Black Frame", { iconTexture = tex("furniture_bedding_01_8"), subOption = 21 }))
check("THING: a single bed draws the bed, not the gun of Single", d.pxIcon == "bed", d.pxIcon)
menu.subs[22] = { options = { opt("Rest", { param1 = chair }) } }
d = make(opt("Blue Armchair", { iconTexture = seat, subOption = 22 }))
check("THING: a blue armchair draws the chair, not the paint", d.iconTexture == seat and d.pxIcon == nil and not d.iconTintable, d.pxIcon)
-- (C3: the names and bed types of the game's own tiles) seats that can be slept in draw the seat, beds the bed
for _, t in ipairs({ { "averageBed", "Blue Comfy", "Chair" }, { "averageBed", "Brown Lazy", "Couch" }, { "badBed", "Red Theatre", "Chair" }, { "badBed", "Park", "Bench" },
    { "badBed", "Flat", "Coffin" }, { "badBed", nil, "Stump" }, { "averageChair", "Blue", "Armchair" } }) do
    local o = iso({ BedType = t[1], GroupName = t[2], CustomName = t[3] })
    menu.subs[23] = { options = { opt("Rest", { param1 = o }), opt("Sleep", { param1 = o }) } }
    d = make(opt((t[2] and t[2] .. " " or "") .. t[3], { iconTexture = seat, subOption = 23 }))
    check("THING: " .. tostring(d.name) .. ", which can be slept in too: no bed", d.iconTexture == seat and d.pxIcon == nil, d.pxIcon)
end
for _, t in ipairs({ { "goodBed", "Twin", "Beds" }, { "badBed", "Blue", "Cheap Sleeping Bag" }, { "badBed", "Green", "Tent" }, { "badBed", "Tarp", "Shelter" } }) do
    menu.subs[23] = { options = { opt("Rest", { param1 = iso({ BedType = t[1], GroupName = t[2], CustomName = t[3] }) }) } }
    d = make(opt(t[2] .. " " .. t[3], { iconTexture = seat, subOption = 23 }))
    check("THING: " .. d.name .. ": the bed", d.pxIcon == "bed", d.pxIcon)
end
-- (QA's F9, Dec 24 2026) beds with the bed flag and no bed type; the seats, benches, tables and toilets of that kind stay
for _, t in ipairs({ { "Crafted", "Bed", true }, { "Prisoners", "Bed", true }, { "Makeshift", "Mattress", true }, { "Birchwood", "Bench" },
    { "Brick Mall", "Bench" }, { "Blue", "Seat" }, { "Pile o' Crepe", "Chair" }, { "50s Diner", "Table" }, { "Low", "Toilet" }, { "Fancy", "Toilet" } }) do
    local o = iso({ bed = true, GroupName = t[1], CustomName = t[2] })
    menu.subs[23] = { options = { opt("Rest", { param1 = o }), opt("Sleep", { param1 = o }) } }
    d = make(opt(t[1] .. " " .. t[2], { iconTexture = seat, subOption = 23 }))
    if t[3] then check("THING: " .. d.name .. ", a bed with no bed type: the bed", d.pxIcon == "bed" and d.iconTintable == true, d.pxIcon)
    else check("THING: " .. d.name .. ", no bed type: its own picture", d.iconTexture == seat and d.pxIcon == nil, d.pxIcon) end
end
-- (a thing with a bed's name and no bed flag is no bed: a mod's flower bed)
menu.subs[23] = { options = { opt("Rest", { param1 = iso({ GroupName = "Flower", CustomName = "Bed" }) }) } }
d = make(opt("Flower Bed", { iconTexture = seat, subOption = 23 }))
check("THING: a thing named a bed that the game has no bed flag on: its own picture", d.iconTexture == seat and d.pxIcon == nil, d.pxIcon)
do  -- (C4) a dryer's row has a list and no picture
    local keepT, keepG = Translator, getTexture
    Translator = { getMoveableDisplayName = function(n) return n end }
    local cutTex = tex("appliances_laundry_01_12")
    getTexture = function(n) return n == "appliances_laundry_01_12" and { splitIcon = function() return cutTex end } or keepG(n) end
    local dryer = iso({ GroupName = "White", CustomName = "Clothing Dryer" })
    dryer.getSpriteName = function() return "appliances_laundry_01_12" end
    menu.subs[24] = { options = { opt("Turn on", { param1 = dryer }) } }
    d = make(opt("White Clothing Dryer", { subOption = 24 }))
    check("THING: a dryer draws the dryer, not the paint", d.iconTexture == cutTex and d.pxIcon == nil and not d.iconTintable, d.pxIcon)
    dryer.getSpriteName = function() return nil end
    d = make(opt("White Clothing Dryer", { subOption = 24 }))
    check("THING: ... with no picture of its own, none", d.iconTexture == nil and d.pxIcon == nil, d.pxIcon)
    d = make(opt("Paint", { subOption = 24 }))
    check("THING: a verb with a list keeps its icon", d.pxIcon ~= nil and d.pxIcon == id("Paint"), d.pxIcon)
    d = make(opt("White paint", { subOption = 24 }))
    check("THING: a row that is not named as the thing in its list keeps its icon", d.pxIcon ~= nil and d.pxIcon == id("White paint"), d.pxIcon)
    Translator, getTexture = keepT, keepG
end
d = make(opt("Blue Armchair", { iconTexture = seat, subOption = 22 }))
check("THING: ... and again from the kept names", d.iconTexture == seat and d.pxIcon == nil, d.pxIcon)
local cut = tex("furniture_seating_01_9")
getTexture = function() return cut end
d = make(opt("Blue Armchair", { param1 = { moveProps = { spriteName = "furniture_seating_01_9" } } }))
check("THING: in the Disassemble list it is the piece itself", d.iconTexture == cut and d.pxIcon == nil and d.iconTrim == true, d.pxIcon)
d = make(opt("Curtain", { iconTexture = cut, subOption = 22 }))
check("THING: a name that is on the map itself keeps its icon", d.pxIcon == "curtains", d.pxIcon)
d = make(opt("Read Doctor Magazine", { itemForTexture = { getTexture = function() return cut end } }))
check("THING: a verb with a tail keeps the verb's icon", d.pxIcon ~= nil and d.pxIcon == id("Read"), d.pxIcon)
d = make(opt("Eat Apple", { itemForTexture = { getTexture = function() return cut end }, subOption = 22 }))
check("THING: ... with a list too", d.pxIcon ~= nil and d.pxIcon == id("Eat"), d.pxIcon)

print("-- KEEP")
local crate = tex("Item_Crate")
d = make(opt("Something new", { iconTexture = crate }))
check("KEEP: a row's own picture that is not the bug stays", d.iconTexture == crate and d.pxIcon == nil)
d = make(opt("Medical Check", { iconTexture = tex("Item_Plumpabug_Left") }))
check("KEEP: ZeD's map wins over the game's picture", d.pxIcon == "stethoscope", d.pxIcon)

print("-- PERSON")
-- (QA Dec 11 2026: the game's DBG rows carry the player as their target, and the player's sprite is "Male": the sign
-- Hermit saw. A person or an animal never lends its sprite to a row)
getTexture = function(n) return tex(n) end
instanceof = function(o, cls) return type(o) == "table" and ((o._iso == true and cls == "IsoObject") or (o._char == true and cls == "IsoGameCharacter")) end
local function spr(n) return function() return { getName = function() return n end } end end
local me = { _iso = true, _char = true, getSprite = spr("Male") }
d = make(opt("DBG: ISVehicleMechanics.cheat=true", { target = me }))
check("PERSON: a row aimed at the player draws no Male sign", d.iconTexture == nil, d.iconTexture and d.iconTexture.getName and d.iconTexture:getName())
local crate2 = { _iso = true, getSprite = spr("location_shop_generic_01_1") }
d = make(opt("Some mod row", { target = crate2 }))
check("PERSON: a row aimed at a thing still draws the thing", d.iconTexture ~= nil and d.iconTrim == true)

print("ctx_icons_313_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
