-- ZeDUI/tools/qa/ws304_menu.lua  (Dec 8 2026, punch 304)
-- The main menu's Workshop window on 42.23, in Steam mode: 42.23 refuses SteamWorkshopItem's constructor to mods,
-- so the window listed nothing; it now reads the folders through the game's own hidden uploader page. Checks: the
-- folders in Zomboid/Workshop are listed, picking another fills its title, description, tags and preview, and the
-- game's error count does not rise. Upload is never pressed. Run with ws304_steam_run.ps1.
-- Screenshots ws304_1.png (the list), ws304_2.png (another folder picked); grep "ZEDQA ws304".
local MM = ZeD.MainMenu
local R = MM.root
local function say(s) print("ZEDQA ws304 " .. tostring(s)) end
local fails = 0
local function check(ok, what) if ok then say("PASS " .. what) else fails = fails + 1; say("FAIL " .. what) end; return ok end
local function vwin(view) for _, rv in ipairs(MM.views or {}) do if rv.view == view then return R[rv.field] end end end
local function errs() local ok, n = pcall(getLuaDebuggerErrorCount); return ok and n or -1 end
local steps, t = {}, 0
local function at(n, fn) steps[#steps + 1] = { n = n, fn = fn } end
local e0, w, sel0

at(2, function()
    e0 = errs()
    say("game " .. tostring(getCore():getVersion()) .. ", steam " .. tostring(getSteamModeActive and getSteamModeActive()) .. ", errors at start " .. e0)
    local C = ZeD.Compat
    say("the direct call refused here: " .. tostring(C and C.refuses and C.refuses("getSteamWorkshopStagedItems")))
    MM.act.workshop()
end)
at(40, function()
    w = vwin("workshop")
    if not check(w ~= nil and w.items ~= nil, "the Workshop window is up") then return end
    local names = {}
    for _, it in ipairs(w.items) do names[#names + 1] = tostring(it:getFolderName()) end
    say(#w.items .. " folders: " .. table.concat(names, ", "))
    check(#w.items >= 1, "the folders are listed")
    sel0 = w.sel
    getCore():TakeFullScreenshot("ws304_1.png")
end)
at(70, function()
    if not (w and w.items and #w.items >= 2) then check(false, "a second folder to pick"); return end
    -- another folder with a title and tags if there is one (Dishes, ModTemplate...), else the next one
    local pickI
    for i, it in ipairs(w.items) do
        if i ~= w.sel and tostring(it:getTitle() or "") ~= "" and it:getTags():size() > 0 then pickI = i; break end
    end
    pickI = pickI or ((w.sel % #w.items) + 1)
    w:pick(pickI)
    local it = w:item()
    say("picked " .. tostring(it:getFolderName()))
    check(w.sel == pickI, "the pick took")
    local title = tostring(it:getTitle() or "")
    check(title ~= "" and w.titleE:getText() == title, "its title filled: " .. w.titleE:getText())
    local d = tostring(it:getDescription() or "")
    check(d ~= "" and w.desc == d, "its description filled (" .. #w.desc .. " characters)")
    local want, have = {}, 0
    for i = 0, it:getTags():size() - 1 do want[#want + 1] = tostring(it:getTags():get(i)) end
    for _ in pairs(w.tags or {}) do have = have + 1 end
    local all = #want == have
    for _, tg in ipairs(want) do if not w.tags[tg] then all = false end end
    check(#want > 0 and all, "its tags filled: " .. table.concat(want, ", "))
end)
at(100, function()
    if not w then return end
    local it = w:item()
    local pv = tostring(it and it:getPreviewImage() or "")
    say("preview " .. pv:gsub("^.*[/\\]Zomboid[/\\]", "Zomboid\\"))
    check(w._pvTex ~= nil, "its preview picture loaded")
    getCore():TakeFullScreenshot("ws304_2.png")
end)
at(130, function()
    if w and sel0 and w.sel ~= sel0 then w:pick(sel0) end   -- (the folder picked before, as the window remembers it)
    local e = errs()
    check(e == e0 and e == 0, "the error count stays 0 (start " .. tostring(e0) .. ", now " .. tostring(e) .. ")")
    MM.showView("main")
end)
at(145, function() say(fails == 0 and "all checks passed" or (fails .. " failed")); say("DONE") end)

local function tick()
    t = t + 1
    for _, s in ipairs(steps) do if s.n == t then local ok, e = pcall(s.fn); if not ok then fails = fails + 1; say("ERR " .. s.n .. " " .. tostring(e)) end end end
    if t > 150 then Events.OnFETick.Remove(tick) end
end
Events.OnFETick.Add(tick)
say("start")
