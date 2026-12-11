-- ZeDUI/tools/qa/start_mods_sim.lua  (Dec 10 2026)
-- Mods on the game's start screens, in ZeD's (1.2, "Built for the biggest collections!"). The real pieces, cut out of
-- their files, with small stand-in mods written here.
--   MAP     a map mod's picture over the start map (a wrap of MapSpawnSelect.render: Constown, New Hartburg, Tikitown)
--           is drawn on ZeD's; the screen's own drawing goes nowhere and the map is not moved; without a mod nothing
--           runs; a mod that throws is said and left alone after three
--   SERVER  a mod's own Choose mods button on a server's Mods page (Better Server Settings) is ZeD's button there;
--           coming back from the mods is the same edit going on; without one, ZeD's note as before
-- Run from the repo root:  lua51 ZeDUI/tools/qa/start_mods_sim.lua

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"):gsub("\r", ""); f:close(); return s end
local Z = "42/media/lua/client/ZeD/"
local function cut(src, from, to)
    local a = src:find(from, 1, true)
    local b = a and select(2, src:find(to, a, true))
    check("found: " .. from, b ~= nil)
    return b and src:sub(a, b) or ""
end

-- MAP
do
    local src = read(Z .. "ZeD_MainMenuSpawn.lua")
    local chunk = cut(src, "local over = { strikes = 0 }", "\nfunction ZeD_MMSpawnMap:onMouseDown")
    chunk = chunk:gsub("\nfunction ZeD_MMSpawnMap:onMouseDown$", "")
    local drawn, gameRuns, errors, mods = {}, 0, {}, {}
    local function noDraw() error("drawn by the screen") end
    local screen = { listbox = { selected = 2, items = { { item = {} }, { item = { desc = "town" } } } }, drawTextCentre = noDraw, drawRectBorder = noDraw, zoomMap = noDraw,
                     title = "kept" }
    ISUIElement = { render = function() end }
    MapSpawnSelect = { instance = screen }
    local moved = 0
    function MapSpawnSelect.render(self)   -- the game's
        gameRuns = gameRuns + 1
        self:drawTextCentre("x")
        self.richText.text = self.listbox.items[self.listbox.selected].item.desc
        self.richText:paginate()
        self:drawRectBorder(self.richText.x, self.richText.y, self.richText:getWidth(), self.richText:getHeight())
        if self.listbox.selected ~= self.selectedMapIndex then moved = moved + 1 end
        self:zoomMap(1, 2, 3)
    end
    ZeD = { StepAside = { ownerOfFn = function(f) return mods[f] and { id = "MapMod" } or nil end }, logOnce = function(k) errors[#errors + 1] = k end }
    ZeD_MMSpawnMap = {}
    assert(loadstring("local function vanilla() return MapSpawnSelect.instance end\n" .. chunk))()
    local map = { drawTextureScaled = function(_, t) drawn[#drawn + 1] = t end, clearStencilRect = function() end, javaObject = { getAPIv1 = function() return "api" end } }
    screen.mapPanel = map
    ZeD_MMSpawnMap.render(map)
    check("MAP no mod: nothing runs", gameRuns == 0 and #drawn == 0)
    local own = MapSpawnSelect.render
    function MapSpawnSelect.render(self)
        own(self)
        assert(self.mapPanel.javaObject:getAPIv1() == "api")
        self.mapPanel:drawTextureScaled("town")
    end
    mods[MapSpawnSelect.render] = true
    ZeD_MMSpawnMap.render(map)
    ZeD_MMSpawnMap.render(map)
    check("MAP the mod's picture is drawn on ZeD's map", #drawn == 2 and drawn[1] == "town", errors[1])
    check("MAP the map is not moved", moved == 0)
    check("MAP the screen is left alone", screen.richText == nil and screen.selectedMapIndex == nil)
    MapSpawnSelect.instance = { mapPanel = {} }
    ZeD_MMSpawnMap.render(map)
    check("MAP not once the screen has another map", #drawn == 2)
    MapSpawnSelect.instance = screen
    local tries = 0
    function MapSpawnSelect.render() tries = tries + 1; error("stand-in broke") end
    mods[MapSpawnSelect.render] = true
    for _ = 1, 5 do ZeD_MMSpawnMap.render(map) end
    check("MAP a mod that throws: three times, then left alone", tries == 3 and #errors == 3, tries)
end

-- SERVER
do
    local src = read(Z .. "ZeD_MainMenuServer.lua")
    ZeD_MMServer = {}
    assert(loadstring(cut(src, "function ZeD_MMServer:onShow()", "\nend\n")))()
    local page = cut(src, "        local b = panel.button\n", "UI_ZeD_Server_ModsNote\"))\n        end\n")
    local buttons, notes, ran = {}, {}, nil
    getText = function(k) return k end
    ZeD = { tr = function(k) return k end }
    local draw = assert(loadstring("return function(self, panel, byGame, note, ix, cy)\n" .. page .. "\nend"))()
    local w = setmetatable({ field = { setVisible = function() end }, button = function(_, id, text, _, _, fn) buttons[#buttons + 1] = { id, text, fn } end }, { __index = ZeD_MMServer })
    local mode = "edit"
    function w:mode() return mode end
    local function byGame(p, fn) ran = { p, fn }; return true end
    draw(w, {}, byGame, function(t) notes[#notes + 1] = t end, 0, 0)
    check("SERVER no mod: the note", #buttons == 0 and notes[1] == "UI_ZeD_Server_ModsNote")
    local fn = function() end
    local panel = { button = { onclick = fn } }
    draw(w, panel, byGame, function(t) notes[#notes + 1] = t end, 0, 0)
    check("SERVER the mod's button is ZeD's, and no note", #buttons == 1 and buttons[1][2] == "UI_NewGame_ChooseMods" and #notes == 1)
    w._mode, w.dirty = "edit", false
    buttons[1][3]()
    check("SERVER it runs the mod's, through the game", ran and ran[1] == panel and ran[2] == fn)
    w:onShow()
    check("SERVER back from the mods: the same edit, changed", w._mode == "edit" and w.dirty == true)
    w.dirty = false
    w:onShow()
    check("SERVER any other way in starts afresh", w._mode == nil and w.dirty == false)
    w._mode, w._choosing, mode = "edit", true, "list"
    w:onShow()
    check("SERVER nor when the edit is gone", w._mode == nil and w.dirty == false)
end

print(string.format("start_mods_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
