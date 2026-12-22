-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ThisIsYourLife.lua
-- ============================================================================
-- SUPPORT FOR THIS IS YOUR LIFE (Workshop 3773911887, mod id ThisIsYourLife).
-- Client. The wiring: how the mod's new-character screens, redrawn in ZeD's parts, hang on ZeD's main menu.
--
-- The mod takes over the game's own spawn, sandbox, occupation and looks screens at class level and puts its own
-- full-screen pages on top: a corkboard of postcards (where you are from), a newspaper of jobs, a trait assessment
-- form and a Kentucky ID record for the looks. ZeD's main menu stands in for the game's screens at the instance
-- level (MM.redirect), so under ZeD the mod's pages never come up by themselves. The director's call (Dec 1 2026):
-- the mod's pages come up full screen over ZeD's desk, in the mod's own layout, art and words, with every control,
-- list, button and letter ZeD's and ZeD's controller scheme. Those pages are four views, each its own file:
--
--   tiyl        TIYL_Board.lua   the corkboard: postcards, flyers, the poster carousel   (was the Hometown page)
--   tiylJobs    TIYL_Jobs.lua    the newspaper of jobs, a job's clipping, the modded jobs
--   tiylTraits  TIYL_Traits.lua  the trait assessment form
--   tiylLooks   TIYL_Looks.lua   ZeD's Looks window's parts on the mod's ID record
--   (TIYL_Screen.lua holds the full-screen page they share)
--
-- The order is the mod's: the town list (ZeD's Spawn, with the mod's hidden town) -> the board -> ZeD's Sandbox ->
-- the jobs -> the traits -> the looks -> Play. Every pick goes through the mod's own functions (TIYL.Flow), so the
-- spawn, the origin trait, the map reveal, the partner start and the poster stories stay the mod's. Which page comes
-- up is the mod's rule too: the jobs and the form only with the mod's Custom profession option on, the ID record only
-- with its Custom appearance option on; otherwise ZeD's own Traits and Looks windows (MM.showView is steered here).
--
--   a story     (a flyer on the board, or a poster) fixes the name, the job, the traits and the look, so ZeD lets
--               the mod's own occupation and looks screens run: they fill themselves in and press Play
--               (MM.redirectPass). Quick Start (the mod's option) runs the same way.
--   Back        each page's Back goes one page back in that order; from the looks it is never the mod's own trait
--               form left over the desk (QA's bug, Dec 1 2026: the mod's BACK hook brought up TIYL.TraitSelect).
--               No page of the mod's ever stays up over the desk (closeModScreens, every time a view shows).
--   Restart     back at the desk after a death (Overrides/Respawn.lua) the same pages come up.
--   Safe mode   ZeD's desk is not there (MM.root is nil), every hook here steps aside and the mod's own pages run.
--   No mod      none of this file past the check below runs, and the four pages are never made.
-- ============================================================================
require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSpawn"
require "ZeD/ZeD_MainMenuLooks"

local MOD_ID = "ThisIsYourLife"

-- is the mod in the game's list of active mods? (a mod id may come with a leading backslash)
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end

if not modOn() then
    print("[ZeD] This Is Your Life support: the mod is off, nothing changes")
    return
end

ZeD = ZeD or {}
ZeD.TIYL = ZeD.TIYL or {}
local Z = ZeD.TIYL
local MM = ZeD.MainMenu
Z.modOn = modOn

--- The mod's flow is loaded. (It is on: this file ends above when it is not.)
function Z.ready() return TIYL ~= nil and TIYL.Flow ~= nil and TIYL.Origins ~= nil and TIYL.REGION_NAME ~= nil end
local ready = Z.ready

local function vanilla() return MapSpawnSelect and MapSpawnSelect.instance end
local function prof() local m = MainScreen and MainScreen.instance; return m and m.charCreationProfession end
Z.prof = prof
local function isTiylItem(it) return it and it.region and it.region.name == TIYL.REGION_NAME end

-- ---------------------------------------------------------------------------
-- WHAT THE MOD DECIDES (read the way the mod reads it)
-- ---------------------------------------------------------------------------
-- a sandbox option of the mod's: the Sandbox screen's control while it is built (a box ticked a moment ago counts),
-- else the saved setting (the mod's customProfessionSelected / customAppearanceSelected)
local function sandboxTick(name, fallback)
    local ok, on = pcall(function()
        local s = MainScreen.instance and MainScreen.instance.sandOptions
        local c = s and s.controls and s.controls["ThisIsYourLife." .. name]
        if c and c.selected then return c.selected[1] == true end
        return fallback() == true
    end)
    return ok and on == true
end
function Z.customProfession() return sandboxTick("EnableCustomProfession", function() return TIYL.Settings.customProfessionEnabled() end) end
function Z.customAppearance() return sandboxTick("EnableCustomAppearance", function() return TIYL.Settings.customAppearanceEnabled() end) end
function Z.quickStart()
    local ok, on = pcall(function() return TIYL.Settings.quickStartEnabled() end)
    return ok and on == true
end

--- A hometown (or the Spawn Selector's note) is picked and its character is being made.
function Z.chainPending()
    return TIYL ~= nil and (TIYL.PendingOriginId ~= nil or TIYL.PendingSpawnSelector == true) and TIYL.PendingPosterStoryId == nil
end

-- the mod's own names for two jobs (its PROFESSION_LABELS: translation keys of the mod's)
local JOB_NAMES = { burglar = "UI_TIYL_ProfessionAlias_Burglar", veteran = "UI_TIYL_ProfessionAlias_Veteran" }
--- A job's name as the mod writes it.
function Z.jobName(def)
    if not def then return "" end
    local id = def:getType():getName()
    local key = JOB_NAMES[id]
    if key then return getText(key) end
    return tostring(def:getLabel())
end

--- Every page of the mod's own put away: none of them may stay up (alwaysOnTop) over ZeD's desk.
function Z.closeModScreens()
    if not TIYL then return end
    for _, k in ipairs({ "OriginSelect", "OriginMapBoard", "ProfessionSelect", "TraitSelect" }) do
        local cls = TIYL[k]
        local inst = cls and cls.instance
        if inst then
            pcall(function() inst:setVisible(false); inst:removeFromUIManager() end)
            cls.instance = nil
        end
    end
end

-- ---------------------------------------------------------------------------
-- THE MOD'S TOWN IN THE GAME'S SPAWN LIST
-- ---------------------------------------------------------------------------
local function tiylIndex()
    local v = vanilla()
    if not (v and v.listbox) then return nil end
    for i, e in ipairs(v.listbox.items) do
        if isTiylItem(e.item) then return i, e.item.region end
    end
    return nil
end

-- the region chosen as the mod's own (as the mod's reselectTIYLRegion does)
local function selectTiylRegion()
    local v = vanilla()
    local i, region = tiylIndex()
    if not (v and i and region) then return false end
    v.listbox.selected = i
    v.selectedRegion = region
    pcall(setSpawnRegion, region.name)
    pcall(function() getCore():setSelectedMap(tostring(region.name)) end)
    return true
end

-- on from the board as the town's Next would go (the sandbox options, else character creation); idx is the
-- spawn list's row the game reads (the mod's town, or the Spawn Selector's)
local function goOn(v, idx)
    if idx then v.listbox.selected = idx end
    MM.toVanilla()
    -- (back at the desk after a death: the respawn spawn screen's own Next, on to occupation and traits)
    if MM.respawn then v:clickNext(); return end
    MapSpawnSelect.clickNext(v)
end

--- A pick on the board handed to the mod: kind "origin" (a postcard: id is the hometown's), "story" (a flyer or a
--- poster: the story's id) or "note" (the Spawn Selector's note). True when the mod took it and the game went on.
function Z.pick(kind, id)
    local v = vanilla()
    if not (v and ready()) then return false end
    if not selectTiylRegion() then
        print("[ZeD] This Is Your Life: the mod's town is not in the list; the town list stays")
        MM.showView("spawn")
        return false
    end
    MM.clickSound()
    local ok, err = pcall(function()
        if kind == "story" then TIYL.Flow.completePosterStory(id)
        elseif kind == "note" then TIYL.Flow.completeSpawnSelector()
        else TIYL.Flow.completeOrigin(id) end
    end)
    Z.closeModScreens()
    if not ok then print("[ZeD] This Is Your Life: the mod refused the pick: " .. tostring(err)); return false end
    if kind == "note" then
        -- the Spawn Selector's own town: the game reads the row it is on (the mod chose its region already)
        if not TIYL.PendingSpawnSelector then return false end
        local name = TIYL.SPAWN_SELECTOR_REGION_NAME
        for i, e in ipairs(v.listbox.items) do
            local r = e.item and e.item.region
            if r and r.name == name then
                print("[ZeD] This Is Your Life: the Spawn Selector")
                goOn(v, i)
                return true
            end
        end
        print("[ZeD] This Is Your Life: the Spawn Selector's town is not in the list; the board stays")
        TIYL.PendingSpawnSelector = nil
        return false
    end
    if not (TIYL.PendingOriginId or TIYL.PendingPosterStoryId) then
        print("[ZeD] This Is Your Life: the pick did not take (" .. tostring(id) .. ")")
        return false
    end
    print("[ZeD] This Is Your Life: " .. tostring(kind) .. " " .. tostring(id))
    goOn(v, (tiylIndex()))
    return true
end

--- The board's Back: the town list, the pick dropped.
function Z.leaveBoard()
    MM.clickSound()
    pcall(TIYL.Flow.abandon)
    MM.showView("spawn")
end

-- ---------------------------------------------------------------------------
-- BACK AND NEXT BETWEEN THE PAGES (the mod's Flow, minus its own pages)
-- ---------------------------------------------------------------------------
--- The jobs page's Back (the mod's returnToOriginsFromProfession): to ZeD's Sandbox when the game came from there,
--- else to the board.
function Z.jobsBack()
    MM.clickSound()
    TIYL.ProfessionChosen = nil
    local p = prof()
    if p and p.previousScreen == "SandboxOptionsScreen" then
        MM.toVanilla()
        p:onOptionMouseDown({ internal = "BACK" }, 0, 0)
        return
    end
    TIYL.PendingOriginId = nil
    TIYL.PendingSpawnSelector = nil
    MM.showView("tiyl")
end

--- A job taken (the mod's confirmProfession: the game's list set, the job's free traits and skills given). The mod
--- then shows its own trait form; that one is put straight away and ZeD's comes up.
function Z.confirmJob(def)
    if not def then return end
    MM.clickSound()
    local ok, err = pcall(TIYL.Flow.confirmProfession, def)
    Z.closeModScreens()
    if not ok then print("[ZeD] This Is Your Life: the job did not take: " .. tostring(err)); return end
    MM.showView("tiylTraits")
end

--- The trait form's Back: the jobs page.
function Z.traitsBack()
    MM.clickSound()
    MM.showView("tiylJobs")
end

--- The trait form's Approve and continue (the mod's confirmTraits: the game's own NEXT, on to the looks). Waits
--- while points are overspent.
function Z.traitsContinue()
    local p = prof()
    if not p or p:PointToSpend() < 0 then return end
    MM.clickSound()
    MM.toVanilla()
    local ok, err = pcall(TIYL.Flow.confirmTraits)
    Z.closeModScreens()
    if not ok then print("[ZeD] This Is Your Life: the traits did not go on: " .. tostring(err)) end
end

--- The looks' Back while a hometown's character is made (the mod's returnToTraitsFromAppearance, minus its pages):
--- the trait form with the mod's Custom profession on, else ZeD's Traits window.
function Z.looksBack()
    if Z.customProfession() and MM.hasView("tiylTraits") then
        MM.showView("tiylTraits")
        return
    end
    TIYL.ProfessionChosen = nil
    MM.showView("traits")
end

-- which page a view the game asks for becomes while a hometown's character is made (the mod's own rule for its
-- pages: CharacterCreationProfession:setVisible / TIYL.AppearanceSkin's active)
function Z.remap(view)
    if not Z.chainPending() then return view end
    if view == "traits" and Z.customProfession() and MM.hasView("tiylJobs") then
        if TIYL.ProfessionChosen and MM.hasView("tiylTraits") then return "tiylTraits" end
        return "tiylJobs"
    end
    if view == "looks" then
        -- (the mod notes the job as its looks screen comes up; ZeD's redirect hides that screen first, so here)
        if not TIYL.ProfessionChosen then
            local p = prof()
            if p and p.profession then TIYL.ProfessionChosen = p.profession:getType():getName() end
        end
        if TIYL.ProfessionChosen and Z.customAppearance() and MM.hasView("tiylLooks") then return "tiylLooks" end
    end
    return view
end

local baseShowView = MM.showView
function MM.showView(view, joypadData)
    -- (only with ZeD's desk up: in safe mode MM.root is nil and the mod's pages are the ones that show)
    if MM.root and ready() then
        Z.closeModScreens()
        view = Z.remap(view)
    end
    return baseShowView(view, joypadData)
end

-- ZeD's own Looks window's Back while a hometown's character is made: never the game's BACK, which the mod hooks
-- (it would bring up its own trait form over the desk, or the game's occupation screen past ZeD's redirect)
local baseLooksBack = ZeD_MMLooks.back
function ZeD_MMLooks:back()
    if MM.root and ready() and Z.chainPending() then
        MM.clickSound()
        self:syncNames()
        Z.looksBack()
        return
    end
    return baseLooksBack(self)
end

-- a full-screen page's pop-ups (a list box's choices) may use the whole screen, not only the monitor's
local basePopRoom = MM.popRoom
function MM.popRoom()
    local w = MM.root and MM.activeWindow()
    if w and w.tiylFull then
        local T = ZeD.T
        return T.px(8), getCore():getScreenHeight() - T.px(8), T.px(8), getCore():getScreenWidth() - T.px(8)
    end
    return basePopRoom()
end

-- the wheel over a full-screen page: an open pop-up first, else the page
local baseWheel = MM.wheel
function MM.wheel(del)
    local w = MM.root and MM.activeWindow()
    if w and w.tiylFull and w.wheel then
        if MM.dropWheel and MM.dropWheel(del) then return true end
        return w:wheel(del)
    end
    return baseWheel(del)
end

-- ---------------------------------------------------------------------------
-- THE TOWN LIST: the mod's town opens the board; any other town drops a pick
-- ---------------------------------------------------------------------------
local baseNext = ZeD_MMSpawn.next
function ZeD_MMSpawn:next()
    if getmetatable(self) == ZeD_MMSpawn and ready() then
        local it = self:items()[self.sel]
        if isTiylItem(it) then
            if self:nameProblem() then return end
            MM.clickSound()
            self:syncToVanilla()
            selectTiylRegion()
            MM.showView("tiyl")
            return
        end
        pcall(TIYL.Flow.abandon)
    end
    return baseNext(self)
end

-- Random back at the desk after a death never lands on the mod's town (it needs the board)
local basePickable = ZeD_MMSpawn.randomPickable
function ZeD_MMSpawn:randomPickable(it)
    if TIYL and TIYL.REGION_NAME and isTiylItem(it) then return false end
    return basePickable(self, it)
end

-- the mod's town says what it is in the town list (its own description is empty)
local baseDesc = ZeD_MMSpawn.drawDesc
function ZeD_MMSpawn:drawDesc(x, y, w, h, it)
    if getmetatable(self) == ZeD_MMSpawn and ready() and isTiylItem(it) and not it._zedTiylDesc then
        it._zedTiylDesc = true
        it.desc = ZeD.tr("UI_ZeD_TIYL_TownDesc")
    end
    return baseDesc(self, x, y, w, h, it)
end

-- ---------------------------------------------------------------------------
-- THE MOD'S OWN SCREENS THAT RUN UNSEEN: a story, and Quick Start, fill in the job and the looks and press Play
-- ---------------------------------------------------------------------------
local prevPass = MM.redirectPass
function MM.redirectPass(screen)
    if prevPass and prevPass(screen) then return true end
    if not ready() then return false end
    local m = MainScreen and MainScreen.instance
    if not m then return false end
    if screen ~= m.charCreationProfession and screen ~= m.charCreationMain then return false end
    if TIYL.PendingPosterStoryId then return true end
    if Z.chainPending() and Z.quickStart() then return true end
    -- a hometown: hand it over again as Occupation comes up (the mod reads the partner start from Sandbox then)
    if screen == m.charCreationProfession and TIYL.PendingOriginId then
        pcall(TIYL.Flow.completeOrigin, TIYL.PendingOriginId)
    end
    return false
end

print("[ZeD] This Is Your Life support loaded")
