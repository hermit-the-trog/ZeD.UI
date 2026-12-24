-- ZeDUI/tools/qa/fm_cover.lua  (Dec 23 2026, QA; tag fm_cover): MAIN MENU ONLY. The new cover on the game's own Mods screen
-- and on ZeD's (punch 337), with ZeD-GUI and "ZeD-GUI: Picks" picked in turn on each. Both builds, at 4K and in a window of
-- 1280 by 800, once and unattended; no character, no kit. ZeD_Picks has to be installed, on or off, so start it so:
--   stage_branch_run.ps1 -Menu -Manifest fm_cover.txt -ModFolders fm_mods_list.txt -ModsOff [-Width 1280 -Height 800]
-- (the list of mods by its full path). ZeD-GUI's cover is then the tested build's. Picks' is the one in the folder that
-- fm_mods_list.txt names, the main checkout, whichever build is tested: the build's own Picks has to be compared as a file.
--
-- PUNCH 337: the cover is one picture of 256 by 256 now, for both mods; it was one of 512 by 512 for each. Each mod is picked in
-- the screen's own list, by the list's own answer to a press, and once its cover has been drawn eight times the script checks that
-- the picture is loaded, 256 by 256 (before: 512 by 512, so this fails without the new cover), drawn as wide as high, and inside
-- its panel and the screen. What the cover shows, and that it is sharp, a person sees in the pictures.
-- The game's screen is opened by the game itself, with its own MODS item (ZeD puts its own screen in its place, so it is told to
-- let this one through, the way a mod's screen is), and put away without its Back or Accept, which write the list of mods.
-- PUTS BACK: ZeD's tab and filter on the Mods screen, the game's note about mods, the debug scenario list, the main window. No mod is
-- turned on or off.
-- FOUR PICTURES, whole screens, with the screen's size in the name: zqa_fm_cover_1_game_zed_gui_<size>, _2_game_picks_<size>,
-- _3_zed_zed_gui_<size>, _4_zed_picks_<size>.
local TAG = "fm_cover"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.act and ZeD.GameCall and MainScreen and MainScreen.instance and ModSelector and ModSelector.instance) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local SIDE = 256                                             -- (the cover's width and height in pixels)
local MODS = { { id = "ZeD_UI", name = "ZeD-GUI", file = "zed_gui" }, { id = "ZeD_Picks", name = "ZeD-GUI: Picks", file = "picks" } }
local SIZE = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
local S = { pass = 0, fail = 0, stages = {}, si = 1, maxMs = 130000, start = getTimestampMs(), pics = 0 }
local X = {}          -- the part that runs: X.over says it is left out from here on; X.rec the cover's last draw
local V, W = {}, {}   -- what the game's screen and ZeD's had before

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
-- a set-up: silent when it is there; when it is not, a failing line, and the rest of the part is left out
local function need(ok, what, detail)
    if ok then return true end
    check(false, what, detail)
    X.over = true
    return false
end
-- after(ms, fn): fn once that time has passed and three frames were drawn; waitFor(cond, most, fn): fn(met) as soon as
-- the condition holds, or when its time is up; C: a stage that is left out when the part's set-up failed
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn } end
local function C(fn) return function(met) if not (S.dead or X.over) then fn(met) end end end
local function over(cond) return function() return S.dead or X.over or cond() end end

local function ms() return MainScreen.instance end
local function sel() return ms().modSelect end
local function modsWin() return MM.root and MM.root.modsWin end

-- ----------------------------------------------------------------------------
-- The cover's draws, and what is checked of them
-- ----------------------------------------------------------------------------
-- the cover of a mod as the game's list has it: its texture and its file's name
local function coverOf(id)
    local d = ModSelector.instance.model.mods[id]
    local info = d and d.modInfo
    if not info or info:getPosterCount() < 1 then return nil, "no picture in its mod.info" end
    local path = info:getPoster(0)
    return getTexture(path), string.match(tostring(path), "([^/\\]+)$") or "?"
end
-- panel p's own drawing function k, told to write down each draw of the cover that is looked for (X.tex)
local function watch(p, k)
    local real = p[k]
    p[k] = function(self, tex, x, y, w, h, a, r, g, b)
        if tex ~= nil and tex == X.tex then
            X.n = (X.n or 0) + 1
            X.rec = { x = x, y = y, w = w, h = h, a = a }
        end
        return real(self, tex, x, y, w, h, a, r, g, b)
    end
end
local function ready() return X.tex ~= nil and X.tex:isReady() and (X.n or 0) >= 8 and getTimestampMs() - (X.at or 0) >= 700 end
local function within(x, y, w, h, px, py, pw, ph) return x >= px and y >= py and x + w <= px + pw and y + h <= py + ph end
local function box(x, y, w, h)
    return math.floor(x + 0.5) .. "," .. math.floor(y + 0.5) .. " " .. math.floor(w + 0.5) .. " by " .. math.floor(h + 0.5)
end
-- where: the screen's words; p: the panel that draws it; area: the part of p it has to stay in, { x, y, w, h }; aspect: the
-- drawing keeps the picture's own shape inside the box it is given
local function judge(where, m, p, area, aspect)
    local tex, r = X.tex, X.rec
    local tw, th = tex:getWidth(), tex:getHeight()
    local dw, dh = r.w, r.h
    if aspect then
        local k = math.min(r.w / tw, r.h / th)
        dw, dh = tw * k, th * k
    end
    local ax, ay = p:getAbsoluteX(), p:getAbsoluteY()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local words = X.file .. ", " .. tw .. " by " .. th .. " pixels, drawn at " .. box(ax + r.x, ay + r.y, dw, dh) .. ", its panel at "
        .. box(ax + area.x, ay + area.y, area.w, area.h) .. ", the screen " .. sw .. " by " .. sh
    check(tw == SIDE and th == SIDE, "punch 337 " .. where .. ": the new cover of " .. m.name .. " is loaded, " .. SIDE .. " by " .. SIDE, words)
    check(dw > 0 and math.abs(dw - dh) < 1 and (r.a or 1) > 0.99 and within(r.x, r.y, dw, dh, area.x, area.y, area.w, area.h)
        and within(ax + r.x, ay + r.y, dw, dh, 0, 0, sw, sh),
        "punch 337 " .. where .. ": it is drawn as wide as high, inside its panel and the screen", words)
end
-- the last stages of each look: wait for the draws, the checks, the picture. (At 4K the picture stops the game for a second or so.)
local function look(where, m, short, panel)
    waitFor(over(ready), 12000, C(function(met)
        if not need(met and X.rec ~= nil, "set-up: the cover of " .. m.name .. " is drawn on " .. where,
            tostring(X.file) .. ", loaded " .. tostring(X.tex ~= nil and X.tex:isReady()) .. ", drawn " .. tostring(X.n or 0) .. " times") then return end
        local p, area, aspect = panel()
        judge(where, m, p, area, aspect)
        S.pics = S.pics + 1
        getCore():TakeFullScreenshot("zqa_fm_cover_" .. (short == "game" and 0 or 2) + (m.id == "ZeD_UI" and 1 or 2) .. "_" .. short .. "_" .. m.file .. "_" .. SIZE .. ".png")
    end))
    after(2000, function() end)
end
-- the cover that is looked for from here on, with nothing written down yet
local function lookFor(m)
    X.tex, X.file = coverOf(m.id)
    X.n, X.rec, X.at = 0, nil, getTimestampMs()
    return need(X.tex, "set-up: " .. m.name .. " has a cover", X.file)
end

-- ----------------------------------------------------------------------------
-- The desk up
-- ----------------------------------------------------------------------------
local function deskUp()
    local m = ms()
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
local function toMain()
    MM.ctx.open = nil
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
waitFor(deskUp, 30000, function() end)
after(1500, function() end)             -- (it may only have begun to wake: asked again after a moment)
waitFor(deskUp, 30000, function(met)
    S.errs = getLuaDebuggerErrorCount()
    if not (met and sel() and modsWin()) then
        S.dead = true
        check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking))
        return
    end
    toMain()
    S.on = getActivatedMods():size()
    -- (the game's note about mods comes up once a computer and would lie over the screen)
    S.nag = not getCore():isModsPopupDone()
    if S.nag then getCore():setModsPopupDone(true) end
end)

-- ----------------------------------------------------------------------------
-- The game's own Mods screen
-- ----------------------------------------------------------------------------
function V.list() local p = sel().modListPanel; return p and p.modList end
function V.row(id)
    for i, it in ipairs((V.list() and V.list().items) or {}) do if it.item and it.item.modId == id then return i end end
    return nil
end
function V.away()
    if not V.up then return end
    V.up = nil
    local s, m = sel(), ms()
    if s.modInfoPanel and s.modInfoPanel.descPanel then s.modInfoPanel.descPanel.drawTextureScaled = nil end
    s:setVisible(false)
    if V.pass ~= nil then MM.redirectPass = V.pass0; V.pass = nil end
    s.returnToUI = V.back
    if V.scenarios then DebugScenarios.instance = V.scenarios; V.scenarios = nil end
    if not m.bottomPanel:isVisible() then m.bottomPanel:setVisible(true) end
    toMain()
end
after(300, C(function()
    X = {}
    V.up, V.back = true, sel().returnToUI
    -- ZeD lets the game's screen through while this says so (as ModSupport/ThisIsYourLife.lua does)
    V.pass0 = MM.redirectPass
    V.pass = function(screen)
        if screen == sel() then return true end
        return V.pass0 ~= nil and V.pass0(screen) or false
    end
    MM.redirectPass = V.pass
    -- (the game's item drops the debug scenario list for good: kept from it)
    if DebugScenarios and DebugScenarios.instance then V.scenarios = DebugScenarios.instance; DebugScenarios.instance = nil end
    need(ZeD.GameCall.item(ms().modsOption) ~= false, "set-up: the game's MODS item is pressed by the game")
end))
waitFor(over(function()
    return sel():isVisible() and not ms().bottomPanel:isVisible() and not MM.root:isVisible() and V.list() ~= nil and #V.list().items > 0
end), 10000, C(function(met)
    if not need(met, "set-up: the game's own Mods screen is up, with its list, and ZeD's desk is away",
        "the screen " .. tostring(sel():isVisible()) .. ", the desk " .. tostring(MM.root:isVisible()) .. ", " .. #((V.list() and V.list().items) or {}) .. " mods in the list") then return end
    watch(sel().modInfoPanel.descPanel, "drawTextureScaled")
    V.ready = true
end))
for _, m in ipairs(MODS) do
    after(500, function() X.over = not V.ready end)         -- (a mod that failed does not take the other with it)
    after(60, C(function()
        local i, list = V.row(m.id), V.list()
        if not need(i, "set-up: " .. m.name .. " is in the game's list (ZeD_Picks: start it with -ModFolders fm_mods_list.txt -ModsOff)", #list.items .. " mods in it") then return end
        if not lookFor(m) then return end
        list:ensureVisible(i)
        -- the list's own answer to a press on the row's name (a press on its box or its star does something else)
        list.mouseOverTickBox, list.mouseOverFavoriteButton = nil, nil
        list:onMouseDown(math.floor(list.width / 2), list:topOfItem(i) + math.floor(list.items[i].height / 2))
        local info = sel().modInfoPanel.modInfo
        need(list.selected == i and info ~= nil and info:getId() == m.id, "set-up: the press picks " .. m.name, "picked: " .. tostring(info and info:getId()))
    end))
    look("the game's Mods screen", m, "game", function()
        local p = sel().modInfoPanel.descPanel
        return p, { x = 0, y = 0, w = p.width, h = p.height }, false
    end)
end
after(100, function()
    V.away()
    if not S.dead then X = {} end
end)

-- ----------------------------------------------------------------------------
-- ZeD's Mods screen
-- ----------------------------------------------------------------------------
function W.away()
    local w = modsWin()
    if not (W.up and w) then return end
    W.up = nil
    w.drawTextureScaledAspect = nil
    if W.simple then w.simple = nil; W.simple = nil end
    if W.filter ~= nil then w.filter, w.hideInc, w.dtab, w._view = W.filter, W.hide, W.dtab, W.view end
    w._rowsC, w.sel = nil, nil
    toMain()
end
waitFor(over(deskUp), 10000, C(function(met)
    if not need(met, "set-up: the desk is back after the game's Mods screen", "view " .. tostring(MM.view)) then return end
    W.up = true
    MM.act.mods()
end))
waitFor(over(function()
    local w = modsWin()
    if not (MM.view == "mods" and w:isVisible() and w.page == "list" and #(ModSelector.instance.model.sortedMods or {}) > 0) then return false end
    for _, s in ipairs(w._specs or {}) do if s.id == "accept" then return true end end
    return false
end), 15000, C(function(met)
    if not need(met, "set-up: ZeD's Mods screen is up", "view " .. tostring(MM.view)) then return end
    local w = modsWin()
    W.filter, W.hide, W.dtab, W.view = w.filter, w.hideInc, w.dtab, w._view
    w._view = nil                       -- (ZeD writes the tab down when it changes: not this one)
    if w:simple() then w.simple = function() return false end; W.simple = true end
    w.filter, w.hideInc, w.dtab, w._rowsC = "all", false, "about", nil
    watch(w, "drawTextureScaledAspect")
    W.ready = true
end))
for _, m in ipairs(MODS) do
    after(500, function() X.over = not W.ready end)
    after(60, C(function()
        local w = modsWin()
        local d = ModSelector.instance.model.mods[m.id]
        if not need(d, "set-up: " .. m.name .. " is in ZeD's list (ZeD_Picks: start it with -ModFolders fm_mods_list.txt -ModsOff)") then return end
        if not lookFor(m) then return end
        -- its row, as a click presses it (two within half a second would turn the mod on or off)
        w._lastClick, w.fsel, w.msel, w.dscroll = nil, nil, nil, 0
        local hit
        for _, h in ipairs(w._hits or {}) do if h.id == "mods:row:" .. m.id then hit = h end end
        if hit and hit.fn then hit.fn() else note(m.name .. "'s row is out of view: picked without it"); w:clickRow(d) end
        need(w.sel == m.id, "set-up: the press picks " .. m.name, "picked: " .. tostring(w.sel))
    end))
    look("ZeD's Mods screen", m, "zed", function()
        local w = modsWin()
        return w, w._detail, true
    end)
end

-- ----------------------------------------------------------------------------
-- Everything as it was, and the count (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(100, function()
    X = {}
    for _, f in ipairs({ W.away, V.away }) do
        local ok, e = pcall(f)
        if not ok then check(false, "the Mods screens put away without an error", e) end
    end
    if S.nag then getCore():setModsPopupDone(false) end
end)
waitFor(function() return S.dead or deskUp() end, 5000, function() end)
after(500, function()
    if not S.dead then
        check(MM.view == "main" and deskUp() and not sel():isVisible() and getActivatedMods():size() == S.on, "put back: the main window, and the mods that are on",
            "view " .. tostring(MM.view) .. ", the game's Mods screen up: " .. tostring(sel():isVisible()) .. ", mods on " .. getActivatedMods():size() .. " (was " .. tostring(S.on) .. ")")
        note(S.pics .. " pictures of 4, " .. SIZE)
    end
    if S.errs then note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list") end
    note(math.floor((getTimestampMs() - S.start) / 1000) .. " s")
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages
-- ----------------------------------------------------------------------------
local tick
tick = function()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", "view " .. tostring(MM.view))
        S.si, S.t0 = S.tail, nil
        return
    end
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages, " .. SIZE .. ")")
