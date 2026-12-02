-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Survey.lua
-- ============================================================================
-- THIS IS YOUR LIFE (Workshop 3773911887, mod id ThisIsYourLife): THE RIVERSIDE SURVEY as a ZeD form card.
-- Client. The mod's survey (TIYLRiversideSurvey.lua) is its own tool for writing down places: stand on a square, pick a
-- category, type a subtype, a stable ID and notes, and Capture point adds a line to Zomboid/Lua/TIYL_RiversideSurvey.tsv.
-- Its window is a game ISCollapsableWindow; under ZeD's look it opens as ZeD's form card (ZeD_FormCard.lua) instead: the
-- striped title bar with its close box, the category as a group of radio buttons, the three fields as ZeD's text
-- fields, where you stand and the mod's last word under them, and the band at the foot with Close, then Capture point
-- at the right as the main answer. Every word is the mod's own (its UI_TIYL_Survey_* keys).
--
-- The hook: the mod opens its survey in one place, TIYL.RiversideSurvey.open() (which shuts it when it is open: a
-- toggle). S.install wraps that function once. While ZeD's look holds (not safe mode, and ZeD setup's Windows screen
-- not given back) the wrapper opens or shuts ZeD's card and the mod's window is never made; otherwise it runs the mod's
-- own open, untouched. Going into safe mode shuts the card; coming out of it shuts any window of the mod's still open
-- (ZeD.Safe.register below).
--
-- Capture point is the mod's own: TIYL.RiversideSurvey.capture runs on a stand-in "self" (S.captureState) whose text
-- boxes and category box read ZeD's card, so the line written, the console line and the status words are the mod's.
-- Nothing of the mod's data is written here. The square shown in the card is read here (the mod's reader is a local of
-- its file), only to show it.
--
-- Controller (GAMEPAD_SPEC: ZeD's form card scheme): Up and Down step through the radios, the fields and the band, Left
-- and Right along the band, A presses (A on a field opens the keyboard), B closes. Escape closes.
-- ============================================================================

local MOD_ID = "ThisIsYourLife"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        -- (a mod id may come with a leading backslash from the game's list)
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
-- (without the mod nothing here loads: the file stops at once)
if not modOn() then return end

ZeD = ZeD or {}
ZeD.TIYLSurvey = ZeD.TIYLSurvey or {}
local S = ZeD.TIYLSurvey
S.modOn = modOn

-- The mod's categories, in its order. They are a local list in its file (CATEGORIES), so they are copied here; the mod
-- shows and writes them as they are (developer ids, not words), and so does the card.
S.CATEGORIES = { "home", "workplace", "road", "parking", "relationship", "hobby", "shop", "medical", "special", "fallback" }

-- a call that may throw (a game getter on a stale object): its answer, or nil
local function try(fn, ...)
    local ok, v = pcall(fn, ...)
    if ok then return v end
    return nil
end

-- a method's answer, or the fallback (the mod's own safeCall, for the same getters)
local function ask(obj, method, fallback)
    if not obj or not obj[method] then return fallback end
    local ok, v = pcall(obj[method], obj)
    if ok and v ~= nil then return v end
    return fallback
end

-- ---------------------------------------------------------------------------
-- THE SQUARE (read to show it; the mod reads its own when it captures)
-- ---------------------------------------------------------------------------
--- Where player one stands: { x, y, z, outside, roomName, zoneName, zoneType }, or nil with no square.
function S.square()
    local player = getSpecificPlayer and getSpecificPlayer(0)
    local sq = player and try(function() return player:getCurrentSquare() end)
    if not sq then return nil end
    local room = try(function() return sq:getRoom() end)
    local roomDef = room and try(function() return room:getRoomDef() end)
    local zone = try(function() return sq:getZone() end)
    return {
        x = ask(sq, "getX", 0), y = ask(sq, "getY", 0), z = ask(sq, "getZ", 0),
        outside = ask(sq, "isOutside", false),
        roomName = tostring(ask(roomDef, "getName", "")),
        zoneName = tostring(ask(zone, "getName", "")),
        zoneType = tostring(ask(zone, "getType", "")),
    }
end

-- "-" for an empty name, as the mod shows it
local function orDash(s) if s == nil or s == "" then return "-" end return s end

--- The two lines the mod draws under its fields: the square (and inside or outside), then the room and the zone.
--- Both "" with no square (the mod draws neither then).
function S.squareLines(p)
    if not p then return "", "" end
    local inOut = getText(p.outside and "UI_TIYL_Survey_Outside" or "UI_TIYL_Survey_Inside")
    local a = getText("UI_TIYL_Survey_Square", tostring(p.x), tostring(p.y), tostring(p.z), inOut)
    local b = getText("UI_TIYL_Survey_RoomZone", orDash(p.roomName), orDash(p.zoneName), orDash(p.zoneType))
    return a, b
end

-- ---------------------------------------------------------------------------
-- CAPTURE POINT, through the mod's own method
-- ---------------------------------------------------------------------------
-- a stand-in for one of the mod's text boxes: it reads what the card's field holds
-- (the mod calls it with a colon, box:getText(), so the function takes that first argument and ignores it)
local function textBox(s)
    return { getText = function() return s end }
end

--- The "self" the mod's capture runs on: its three text boxes and its category box, each read from the card, and the
--- status words the card shows. Its other methods are found on the mod's class (the metatable's __index).
function S.captureState(card)
    local RS = TIYL and TIYL.RiversideSurvey or {}
    local st = {
        idEntry = textBox(card:text("id")),
        subtype = textBox(card:text("subtype")),
        notes = textBox(card:text("notes")),
        -- (the mod reads self.category.options[self.category.selected], as its combo box keeps them)
        category = { options = S.CATEGORIES, selected = card.tiylCat or 1 },
        status = card.tiylStatus,
    }
    return setmetatable(st, { __index = RS })
end

--- Capture point: the mod's TIYL.RiversideSurvey.capture on the card's words; its status words come back to the card.
--- A newer mod without that method: logged once, nothing written. Returns true when the mod's method ran.
function S.capture(card)
    local RS = TIYL and TIYL.RiversideSurvey
    local fn = RS and RS.capture
    if type(fn) ~= "function" then
        if ZeD.logOnce then ZeD.logOnce("tiyl survey capture", "the mod has no TIYL.RiversideSurvey.capture") end
        return false
    end
    local st = S.captureState(card)
    local ok, err = pcall(fn, st)
    if not ok and ZeD.logOnce then ZeD.logOnce("tiyl survey capture", err) end
    card.tiylStatus = st.status
    return ok
end

-- ---------------------------------------------------------------------------
-- THE CARD (ZeD_FormCard: its rows and its band)
-- ---------------------------------------------------------------------------
-- a radio's press picks its category (made once per category here, not every frame)
S._pick = S._pick or {}
for i = 1, #S.CATEGORIES do
    S._pick[i] = function(card) card.tiylCat = i end
end

--- The card's rows: made once per card and kept on it (card.tiylRows), then brought up to date every frame (which
--- radio is on, where you stand, the mod's last word). FormCard keeps its own layout marks on each row.
function S.rows(card)
    local rows = card.tiylRows
    if not rows then
        rows = { { k = "label", text = getText("UI_TIYL_Survey_Category") } }
        for i, c in ipairs(S.CATEGORIES) do
            rows[#rows + 1] = { k = "radio", id = "cat" .. i, text = c, on = false, run = S._pick[i] }
        end
        rows[#rows + 1] = { k = "field", id = "subtype", label = getText("UI_TIYL_Survey_Subtype"), value = "",
            help = getText("UI_TIYL_Survey_SubtypeTooltip") }
        rows[#rows + 1] = { k = "field", id = "id", label = getText("UI_TIYL_Survey_StableId"), value = "",
            help = getText("UI_TIYL_Survey_StableIdTooltip") }
        rows[#rows + 1] = { k = "field", id = "notes", label = getText("UI_TIYL_Survey_Notes"), value = "" }
        -- (the three lines under the fields: the square, the room and the zone, the mod's last word)
        rows[#rows + 1] = { k = "line", text = "" }
        rows[#rows + 1] = { k = "line", text = "" }
        rows[#rows + 1] = { k = "line", text = "" }
        card.tiylRows = rows
    end
    local cat = card.tiylCat or 1
    for i = 1, #S.CATEGORIES do rows[1 + i].on = (i == cat) end
    local n = #rows
    rows[n - 2].text, rows[n - 1].text = S.squareLines(S.square())
    rows[n].text = card.tiylStatus or getText("UI_TIYL_Survey_StandOnSquare")
    return rows
end

--- The band: Close, then Capture point at the right as the main answer (made once per card).
function S.band(card)
    local band = card.tiylBand
    if not band then
        band = { buttons = {
            { id = "close", text = ZeD.btnCase(getText("UI_TIYL_Survey_Close")), run = function(c) c:finish() end },
            { id = "capture", text = ZeD.btnCase(getText("UI_TIYL_Survey_Capture")), variant = "primary",
                run = function(c) S.capture(c) end },
        } }
        card.tiylBand = band
    end
    return band
end

--- True while the card is on the screen.
function S.isOpen()
    return S.card ~= nil and not S.card._done
end

--- Shut the card (the controller goes back where it was: ZeD_FormCard:finish).
function S.close()
    if S.isOpen() then S.card:finish() end
    S.card = nil
end

--- Open the card for player one (the mod's survey is player one's), or shut it when it is open, as the mod's own
--- open() does. Returns the card, or nil when it shut it or could not open.
function S.toggle()
    if S.isOpen() then S.close(); return nil end
    local FC = ZeD.FormCard
    if not (FC and FC.open) then return nil end
    local jd = JoypadState and JoypadState.players and JoypadState.players[1]
    S.card = FC.open({
        title = getText("UI_TIYL_Survey_Title"), width = 420, playerNum = 0,
        help = getText("UI_TIYL_Survey_StandOnSquare"),
        rows = S.rows,
        band = S.band,
        onFinish = function()
            S.card = nil
            -- (opened from the controller: the game gets the pad back, as the map's sharing card does)
            if jd and ZeD.Input and ZeD.Input.Focus and ZeD.Input.Focus.reclaimEngineFocus then
                pcall(ZeD.Input.Focus.reclaimEngineFocus, 0)
            end
        end,
    })
    return S.card
end

-- ---------------------------------------------------------------------------
-- THE HOOK
-- ---------------------------------------------------------------------------
--- True while ZeD's card stands in for the mod's survey: ZeD's look holds (not safe mode, ZeD setup's Windows screen
--- not given back to the game) and ZeD's form card is there.
function S.active()
    if not (ZeD.Safe and ZeD.Safe.on) then return false end
    if ZeD.Safe.on("windows") then return false end
    return ZeD.FormCard ~= nil and ZeD.FormCard.open ~= nil
end

--- Wrap the mod's TIYL.RiversideSurvey.open once: ZeD's card while ZeD's look holds, the mod's own window else.
function S.install()
    local RS = TIYL and TIYL.RiversideSurvey
    if not (RS and type(RS.open) == "function") then return false end
    if RS._zedOrigOpen then return true end
    RS._zedOrigOpen = RS.open
    RS.open = function(...)
        if S.active() then return S.toggle() end
        return RS._zedOrigOpen(...)
    end
    return true
end

-- safe mode's way in and out: in, ZeD's card shut (the mod makes its own window next time); out, any window of the
-- mod's put away with its own close (ZeD's card opens next time)
function S.handBack() S.close() end
function S.takeOver()
    local RS = TIYL and TIYL.RiversideSurvey
    local w = RS and RS.instance
    if w then
        pcall(function() w:close() end)
        RS.instance = nil
    end
end

-- Escape (the prompts' key hook asks first): an open card shuts and the game's pause menu stays shut
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
ZeD.EscapeTakers.tiylSurvey = function()
    if S.isOpen() then S.close(); return true end
    return false
end

local function setup()
    if not S.install() then return end
    if ZeD.Safe and ZeD.Safe.register and not S._registered then
        S._registered = true
        ZeD.Safe.register("tiyl survey", { leave = S.handBack, enter = S.takeOver, screen = "windows" })
    end
end
S.setup = setup

-- (the mod's class exists once its files have loaded: try now, and again as the game starts)
setup()
if Events and Events.OnGameStart then Events.OnGameStart.Add(setup) end
print("[ZeD] This Is Your Life survey support loaded")
