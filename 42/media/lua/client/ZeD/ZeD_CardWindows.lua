-- ZeD-UI/42/media/lua/client/ZeD/ZeD_CardWindows.lua
-- ============================================================================
-- WHAT MODS ADD TO A GAME WINDOW, ON ZeD'S CARD (1.2, Dec 10 2026). Client.
--
-- ZeD opens a card where the game opened a small window (the generator's, a
-- plant's). A mod that changes that window then does nothing. While the card is
-- open and the window's class holds a mod's function (ZeD.StepAside.ownerOfFn:
-- no list of mods), one such window is made, never put on the screen, and kept
-- running behind the card:
--   generator   the mods' own work runs as in the game (the range shown on the
--               ground); the lines they add to its text, and the buttons they
--               add to it, stand at the card's foot, under the mods' names
--   plant       the label and value pairs a mod's window draws, less the ones
--               the game's own window has
-- With no such mod: one look at the class when the card opens, nothing else.
-- A mod's error is caught; after three the window is left out for the session.
--   CW.frame(card, def, t, player)   each frame, before the card draws
--   CW.draw(card, x, y, w, T, UI)    under the card's body; the height it took
--   CW.close(card)                   the card shows something else, or closes
-- ============================================================================
require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.CardWindows = ZeD.CardWindows or {}
local CW = ZeD.CardWindows

local ROWS_MS = 1000   -- how often the rows are read again
local STRIKES = 3

local function idle() end

-- Nothing the window draws, and none of its clips, reaches the screen.
local function silence(win)
    for k, f in pairs(ISUIElement) do
        if type(f) == "function" and (string.find(k, "^draw") or string.find(k, "tencil")) then win[k] = idle end
    end
end

local function trim(s) return (string.gsub(string.gsub(s, "^%s+", ""), "%s+$", "")) end

-- the generator's text as plain lines: { text, sub (set in), bad (red) }
local function textLines(text)
    local out = {}
    local bad = false
    text = string.gsub(text, "<%s*LINE%s*>", "\n")
    text = string.gsub(text, "<%s*BR%s*>", "\n") .. "\n"
    local from = 1
    while true do
        local at = string.find(text, "\n", from, true)
        if not at then break end
        local raw = string.sub(text, from, at - 1)
        from = at + 1
        local r, g = string.match(raw, "<RGB:%s*([%d%.]+)%s*,%s*([%d%.]+)")
        if r then bad = (tonumber(r) or 0) > 0.8 and (tonumber(g) or 1) < 0.5 end
        if string.find(raw, "<RED>", 1, true) then bad = true
        elseif string.find(raw, "<GREEN>", 1, true) or string.find(raw, "<TEXT>", 1, true) then bad = false end
        local s = trim(string.gsub(raw, "<[^<>]*>", " "))
        if s ~= "" then
            out[#out + 1] = { text = s, bad = bad, sub = string.find(raw, "<SETX", 1, true) ~= nil or nil }
        end
    end
    return out
end
CW._textLines = textLines

-- the lines of the game's own text (ISGeneratorInfoWindow.getRichText): the card says these already
local function gameLines(g)
    local has = {}
    local function add(s) has[trim(s)] = true end
    add(getText("IGUI_Generator_FuelAmount", math.ceil(g:getFuelPercentage())))
    add(getText("IGUI_Generator_Condition", g:getCondition()))
    add(getText("IGUI_PowerConsumption") .. ":")
    local items = g:getItemsPowered()
    for i = 0, (items and items:size() or 0) - 1 do add(tostring(items:get(i))) end
    add(getText("IGUI_Generator_TypeGas") .. " (" .. tostring(g:getBasePowerConsumptionString()) .. ")")
    add(getText("IGUI_Total") .. ": " .. tostring(g:getTotalPowerUsingString()))
    add(getText("IGUI_Generator_IsToxic"))
    return has
end

-- the labels of the game's own plant window
-- (its current phase is a cheat's, and its next phase asks Farming 6: where the game draws neither, a row is a mod's)
local FARM_OWN = { "Farming_Compost", "Farming_Disease",
                   "Farming_Aphid", "Farming_Mildew", "Farming_Pest_Flies", "Farming_Slugs", "Farming_Water_levels" }

local function unColon(s) return (string.gsub(trim(tostring(s)), "%s*:$", "")) end

local KINDS = {}
CW.KINDS = KINDS

KINDS.generator = {
    class = "ISGeneratorInfoWindow",
    open = function(t, player)
        local win = ISGeneratorInfoWindow:new(-4000, 0, player, t.obj)
        silence(win)
        win:initialise()
        win:instantiate()
        win:setVisible(true)
        return win
    end,
    frame = function(st, now)
        local win = st.win
        -- (the game updates a window ten times a second)
        if now >= (st.updateAt or 0) then st.updateAt = now + 100; win:update() end
        win:prerender()
        if now < (st.readAt or 0) then return end
        st.readAt = now + ROWS_MS
        local own, rows = gameLines(st.obj), {}
        for _, l in ipairs(textLines(tostring(win.panel and win.panel.description or ""))) do
            if not own[l.text] then rows[#rows + 1] = l end
        end
        st.rows = rows
        -- (the game's own buttons have a picture and no words)
        local buttons = {}
        for _, c in ipairs(win:getChildrenInOrder() or {}) do
            if c.Type == "ISButton" and type(c.title) == "string" and c.title ~= "" and c:getIsVisible() then
                buttons[#buttons + 1] = c
            end
        end
        st.buttons = buttons
    end,
    close = function(st)
        st.win:setVisible(false)
        st.win:removeFromUIManager()
    end,
}

KINDS.plant = {
    class = "ISFarmingInfo",
    only = "render",
    -- (a plot is the same table once it is sown)
    ready = function(plant) return plant.typeOfSeed ~= nil and plant.typeOfSeed ~= "none" end,
    open = function(t, player)
        local plant = t.obj
        local win = ISFarmingInfo:new(0, 0, ISFarmingInfo.RequiredWidth(), 400, player, plant)
        silence(win)
        win.parent = { setVisible = idle, getIsVisible = function() return true end }
        win.setHeightAndParentHeight = idle
        win.setHeight = idle
        -- a label at the left and its value at the right of the same line; a value alone goes on from the last one
        win.drawText = function(_, s, x, y)
            if not win._rows then return end
            win._lab = { text = unColon(s), y = y }
        end
        win.drawTextRight = function(_, s, x, y)
            local rows, lab = win._rows, win._lab
            if not rows then return end
            win._lab = nil
            if lab and lab.y == y then
                rows[#rows + 1] = { label = lab.text, value = tostring(s) }
            elseif #rows > 0 then
                rows[#rows].value = rows[#rows].value .. ", " .. tostring(s)
            end
        end
        return win
    end,
    -- (drawn every frame, for what a mod marks on the ground; its rows are read once a second)
    frame = function(st, now)
        local win = st.win
        local due = now >= (st.readAt or 0)
        win._rows, win._lab = due and {} or nil, nil
        win:render()
        if not due then return end
        st.readAt = now + ROWS_MS
        local own, rows = {}, {}
        for _, k in ipairs(FARM_OWN) do own[getText(k)] = true end
        local chr = st.player
        if ISFarmingMenu and ISFarmingMenu.cheat then
            own[getText("Farming_Current_growing_phase")] = true
            own[getText("Farming_Next_growing_phase")] = true
            -- (the rest of the game's cheat lines: they were listed under the mod's name. QA's hunt c23-B3, Dec 22 2026)
            own[getText("Farming_Fertilized")] = true
            own[getText("Farming_Health")] = true
            own["hoursElapsed"] = true
            own[getText("Farming_Tooltip_PestInfo")] = true
        elseif chr and chr.getPerkLevel and chr:getPerkLevel(Perks.Farming) >= 6 then
            own[getText("Farming_Next_growing_phase")] = true
        end
        for _, r in ipairs(win._rows) do
            if r.label ~= "" and not own[r.label] then rows[#rows + 1] = r end
        end
        st.rows = rows
    end,
}

-- the names of the mods behind the class's functions, or nil
local function owners(K)
    local c = _G[K.class]
    if type(c) ~= "table" then return nil end
    local SA = ZeD.StepAside
    local mods = CW._mods or SA.mods()
    CW._mods = mods
    local names, seen = {}, {}
    for k, fn in pairs(c) do
        if type(fn) == "function" and (K.only == nil or K.only == k) then
            local m = SA.ownerOfFn(fn, mods)
            if m and not seen[m.id] then seen[m.id] = true; names[#names + 1] = m.name end
        end
    end
    if #names == 0 then return nil end
    table.sort(names)
    return table.concat(names, ", ")
end

local function failed(K, err)
    K.strikes = (K.strikes or 0) + 1
    ZeD.logOnce("CardWindows " .. K.class, err)
end

function CW.close(card)
    local st = card._modWin
    card._modWin, card._modWinOf = nil, nil
    if st and st.K.close then
        local ok, err = pcall(st.K.close, st)
        if not ok then failed(st.K, err) end
    end
end

function CW.frame(card, def, t, player)
    local K = KINDS[def.id]
    if not K and not card._modWinOf then return end
    local obj = K and t and t.obj or nil
    if obj and K.ready and not K.ready(obj) then obj = nil end
    if card._modWinOf ~= obj then
        CW.close(card)
        card._modWinOf = obj
        if obj == nil or (K.strikes or 0) >= STRIKES or ZeD.Safe.on() then return end
        local names = owners(K)
        if not names then return end
        local ok, win = pcall(K.open, t, player)
        if not ok then failed(K, win); return end
        if win then card._modWin = { K = K, win = win, obj = obj, names = names, player = player } end
    end
    local st = card._modWin
    if not st then return end
    local ok, err = pcall(st.K.frame, st, getTimestampMs())
    if not ok then
        failed(st.K, err)
        if st.K.strikes >= STRIKES then
            CW.close(card)
            card._modWinOf = obj
        end
    end
end

local function press(st, b)
    local ok, err = pcall(b.forceClick, b)
    if not ok then failed(st.K, err) end
    st.readAt = nil
end

function CW.draw(card, x, y, w, T, UI)
    local st = card._modWin
    local rows, buttons = st and st.rows, st and st.buttons
    if not (rows and #rows > 0 or buttons and #buttons > 0) then return 0 end
    local A, tm = ZeD.Atoms, ZeD.TM
    local y0, gap = y, T.px(8)
    y = y + gap
    y = y + UI.section(card, x, y, w, A.truncateText(st.names, T.fontF2, w - T.px(32))) + T.px(4)
    for _, r in ipairs(rows) do
        local label, value = r.label, r.value
        if not label and not r.bad then
            label, value = string.match(r.text, "^([^:]+):%s+(.+)$")
        end
        local rx = r.sub and (x + T.px(10)) or x
        local rw = x + w - rx
        if label and tm:MeasureStringX(T.fontF1, A.textCase(label)) + tm:MeasureStringX(T.fontF2, value) + T.px(8) <= rw then
            y = y + UI.pairWide(card, rx, y, rw, label, value)
        elseif r.bad then
            y = y + UI.note(card, rx, y, rw, r.text, T.danger) + T.px(2)
        else
            y = y + UI.para(card, rx, y, rw, r.text or (label .. ": " .. value), r.sub and T.textDim or T.text) + T.px(2)
        end
    end
    if buttons and #buttons > 0 then
        y = y + T.px(4)
        local bx = x
        for i, b in ipairs(buttons) do
            local bw = UI.buttonW(b.title)
            if bx > x and bx + bw > x + w then bx = x; y = y + T.buttonH + T.px(4) end
            local fid = "oc:mod:" .. i
            UI.button(card, bx, y, b.title, { w = bw, fid = fid, body = true, disabled = b.enable == false,
                help = type(b.tooltip) == "string" and b.tooltip or nil, focus = card:focusOf(fid),
                run = function() press(st, b) end })
            bx = bx + bw + T.px(6)
        end
        y = y + T.buttonH
    end
    return y - y0
end
