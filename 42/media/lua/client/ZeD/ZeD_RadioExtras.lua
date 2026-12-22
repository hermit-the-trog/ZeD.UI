-- ZeD-UI/42/media/lua/client/ZeD/ZeD_RadioExtras.lua
-- ============================================================================
-- WHAT OTHER MODS ADD TO THE GAME'S RADIO AND TV WINDOW (client; Dec 10 2026, 1.2)
-- ZeD draws its own radios and TVs, so what a mod writes in the game's window (ISRadioWindow) never showed. Two of the
-- window's parts carry it, and each is run here on a stand-in, out of sight, while its function is a mod's:
--
--   RWMGeneral.setInfoLines     the lines at the window's top. A channel name that is not the game's is the name on
--                               ZeD's sets; a line of the mod's own (a song's name) is a row in the Radio tab's Heard.
--   RWMChannelTV.readPresets    the TV's channel list: a mod adds its channels to the set as the list is read.
--
-- Told by whose file the function is in (ZeD.StepAside.ownerOfFn), asked once a game: with no such mod that is all it
-- costs. A mod's error is caught and said once; after FAILS of them it is left alone.
--
-- Test: ZeDUI/tools/qa/radio_extras_sim.lua
-- ============================================================================

require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.RadioExtras = ZeD.RadioExtras or {}
local RX = ZeD.RadioExtras

local FAILS = 3
local EVERY_MS = 500    -- a set's lines are read again this often
local MOST = 6          -- the most rows
local WIDTH = 250       -- the game's window, for a mod that wraps its words to it

local fails, said = {}, {}
-- (printed here: another mod's error does not count toward ZeD's safe mode)
local function failed(id, err)
    fails[id] = (fails[id] or 0) + 1
    if not said[id] then said[id] = true; print("[ZeD] RadioExtras: " .. id .. ": " .. tostring(err)) end
end

local modList, on = nil, {}
-- is this function of the game's window a mod's now?
local function modOn(class, name)
    if on[name] == nil then
        local ok, m = pcall(function()
            modList = modList or ZeD.StepAside.mods()
            local fn = class and class[name]
            return type(fn) == "function" and ZeD.StepAside.ownerOfFn(fn, modList) or false
        end)
        on[name] = ok and m and true or false
    end
    return on[name] and (fails[name] or 0) < FAILS
end

local GAMES = { "IGUI_RadioChannel", "IGUI_RadioFrequency", "IGUI_RadioFreqRange", "IGUI_RadioTwoway", "IGUI_RadioStrength" }
local function tidy(s) return (tostring(s or ""):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")) end

-- [device data] = { at, ch, name, lines }. (The game's Lua has no weak tables: one small entry stays for each set looked
-- at in a session, and only with such a mod on.)
local kept = {}

-- the mods' lines for this set, or nil: { name = the channel's, lines = { words, ... } }
local function read(dev, dd, player)
    if not dd or not modOn(RWMGeneral, "setInfoLines") then return nil end
    local ch, t = dd:getChannel(), getTimestampMs()
    local k = kept[dd]
    if k and k.ch == ch and t >= k.at and t - k.at < EVERY_MS then return k end
    k = { at = t, ch = ch, lines = {} }
    kept[dd] = k
    local s = setmetatable({
        player = player or getSpecificPlayer(0), device = dev, deviceData = dd, infoLines = {}, width = WIDTH, height = 100, fontheight = 14,
        deviceType = instanceof(dev, "InventoryItem") and "InventoryItem" or instanceof(dev, "VehiclePart") and "VehiclePart" or "IsoObject",
    }, { __index = RWMGeneral })
    local ok, err = pcall(RWMGeneral.setInfoLines, s)
    if not ok then failed("setInfoLines", err); return k end
    local games = {}
    for _, g in ipairs(GAMES) do games[getText(g) .. ":   "] = g end
    local zr = getZomboidRadio()
    local own = zr and zr:getChannelName(ch) or getText("IGUI_RadioUknownChannel")
    for _, l in ipairs(s.infoLines) do
        local g = games[tostring(l.prefix)]
        if g == "IGUI_RadioChannel" then
            if l.line ~= own and tidy(l.line) ~= "" then k.name = tidy(l.line) end
        elseif not g and #k.lines < MOST then
            local words = tidy(tostring(l.prefix or "") .. tostring(l.line or ""))
            if words ~= "" then k.lines[#k.lines + 1] = words end
        end
    end
    return k
end

--- The channel's name as a mod gives it; nil: the game's.
function RX.name(dev, dd, player)
    local k = read(dev, dd, player)
    return k and k.name
end

--- The mods' own lines for this set (empty when there are none).
function RX.lines(dev, dd, player)
    local k = read(dev, dd, player)
    return k and k.lines or {}
end

--- A TV's channel list, read once as the game's window reads it, so a mod can put its channels on the set.
function RX.presets(dev, dd, player)
    if not dd or not modOn(RWMChannelTV, "readPresets") then return end
    local s = setmetatable({
        player = player, device = dev, deviceData = dd, comboBox = { options = {}, selected = 0 }, addComboOption = function() end,
    }, { __index = RWMChannelTV })
    local ok, err = pcall(RWMChannelTV.readPresets, s)
    if not ok then failed("readPresets", err) end
end

-- A mod's own picture on a TV's screen (Dec 11 2026, 1.2: TV and Radio ReInvented's clips; ModSupport files register):
--   RX.addPicture(id, fn)   fn(dev, dd) -> a texture for the screen now, or nil (ZeD's own screen)
-- RtvFace.lua asks only while the set is on and something is registered.
RX.pics = RX.pics or {}
function RX.addPicture(id, fn)
    for _, p in ipairs(RX.pics) do
        if p.id == id then p.fn = fn; return end
    end
    RX.pics[#RX.pics + 1] = { id = id, fn = fn }
end

--- The first registered picture for this set, or nil.
function RX.picture(dev, dd)
    for _, p in ipairs(RX.pics) do
        local key = "picture " .. p.id
        if (fails[key] or 0) < FAILS then
            local ok, tex = pcall(p.fn, dev, dd)
            if not ok then failed(key, tex) elseif tex then return tex end
        end
    end
    return nil
end

-- A mod's own button from the game's radio window, as a row at the foot of the Radio tab's Channels (Dec 11 2026,
-- 1.2: Radio Frequency Manager's Open RFM; ModSupport files register):
--   RX.addRow(id, fn)   fn(dev, dd, player) -> { label = the mod's words, press = function() } for this set, or nil
-- RadioTab reads them with the set's other rows, twice a second.
RX.rows = RX.rows or {}
function RX.addRow(id, fn)
    for _, r in ipairs(RX.rows) do
        if r.id == id then r.fn = fn; return end
    end
    RX.rows[#RX.rows + 1] = { id = id, fn = fn }
end

--- This set's mod rows: { { id, label, press }, ... }, or nil with none.
function RX.modRows(dev, dd, player)
    local out = nil
    for _, r in ipairs(RX.rows) do
        local key = "row " .. r.id
        if (fails[key] or 0) < FAILS then
            local ok, row = pcall(r.fn, dev, dd, player)
            if not ok then failed(key, row)
            elseif type(row) == "table" and type(row.label) == "string" and type(row.press) == "function" then
                local press = row.press
                out = out or {}
                out[#out + 1] = { id = r.id, label = row.label, press = function()
                    local okP, err = pcall(press)
                    if not okP then failed(key, err) end
                end }
            end
        end
    end
    return out
end

if Events and Events.OnGameStart then
    Events.OnGameStart.Add(function() modList, on, fails = nil, {}, {} end)
end

return RX
