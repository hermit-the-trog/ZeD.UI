-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Milestone.lua
-- ============================================================================
-- THIS IS YOUR LIFE (Workshop 3773911887, mod id ThisIsYourLife): THE MILESTONE NOTICE as ZeD's own notice.
-- Client. When a milestone is reached the mod shows a parchment note at the screen's bottom right for under five
-- seconds ("Milestone reached", the milestone's name, its progress: TIYLMilestones.lua, TIYL.MilestoneNotice). Under
-- ZeD's look it comes out the way every ZeD notice does instead (ZeD.Messages.notice): a light speech balloon out of the
-- Messages note in the screen's corner, for as long as the mod's note stays, and a line kept in the Messages window so a
-- milestone missed can be read later. The balloon never takes the keyboard or the controller and never covers the
-- character or the middle of the screen. A click on it opens the journal on its Milestones page (ZeD's book, while it
-- stands in for the mod's journal), else the Messages window. The words are the mod's own: its "Milestone reached", the
-- milestone's name (TIYL.Milestones.title) and its progress at the target (TIYL.Milestones.formatProgress), as its note
-- writes them.
--
-- The hook: the mod makes its note in one place, a local updateNotice on every tick, which calls
-- TIYL.MilestoneNotice:new(), sets .definition, then initialise, addToUIManager and setAlwaysOnTop, and keeps it as
-- TIYL.Milestones.notice until the note takes itself away (no new note while one is up). N.install wraps :new once:
-- while ZeD's look holds (not safe mode, and ZeD setup's Windows screen not given back, as for the journal) it hands
-- back a stand-in (N.Proxy) whose addToUIManager posts ZeD's notice; the stand-in stays the mod's notice for the mod's
-- time, then N.tick lets it go, so the mod's queue moves on at its own pace. The parchment panel is never made. In safe
-- mode :new is the mod's own and its note runs untouched. The mod's own switch (its sandbox Milestone popups option)
-- still decides: with it off the mod never makes a note, and so no notice comes either.
--
-- The balloon shows whatever ZeD setup's Messages pop-ups option says (force): it stands in for a note the mod shows
-- whenever its own option is on, as the controller's plugged-in notice stands in for the game's window.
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
ZeD.TIYLMilestone = ZeD.TIYLMilestone or {}
local N = ZeD.TIYLMilestone
N.modOn = modOn

-- How long the notice stays, in ms: the mod's note fades in over 250, holds, and is gone at 4750.
N.SHOW_MS = 4750
-- The journal book's Milestones page (Life, Milestones, Health, Diary: TIYL_JournalBook.lua)
N.MILESTONES_PAGE = 2

-- a call that may throw: its answer, or nil
local function try(fn, ...)
    local ok, v = pcall(fn, ...)
    if ok then return v end
    return nil
end

-- ---------------------------------------------------------------------------
-- THE WORDS (the mod's, as its note writes them)
-- ---------------------------------------------------------------------------
--- The notice's head ("Milestone reached") and its line (the name, then the progress at the target in brackets).
function N.words(def)
    local Ms = TIYL and TIYL.Milestones
    local head = getText("UI_TIYL_Milestone_Reached")
    local name = (Ms and Ms.title and try(Ms.title, def)) or tostring(def and def.id or "")
    local progress = (Ms and Ms.formatProgress and def and try(Ms.formatProgress, def, def.target)) or ""
    local text = name
    if progress ~= "" then text = name .. " (" .. progress .. ")" end
    return head, text
end

--- A click on the balloon (or the line's Open in Messages): the journal on its Milestones page while ZeD's book stands
--- in for the mod's journal, else the Messages window on the milestones' line.
function N.openFor(head)
    local J = ZeD.TIYLJournal
    if J and J.active and J.active() and J.openBook then
        local bk = try(J.openBook, 0, nil)
        if bk and bk.setPage then pcall(bk.setPage, bk, N.MILESTONES_PAGE) end
        return
    end
    if ZeD.Messages and ZeD.Messages.open then pcall(ZeD.Messages.open, head) end
end

--- ZeD's notice for a milestone (def: one of TIYL.Milestones.definitions): the balloon and the line in Messages.
--- Returns the Messages line, or nil when there is no Messages.
function N.post(def)
    local Msg = ZeD.Messages
    if not (Msg and Msg.notice and def) then return nil end
    local head, text = N.words(def)
    -- key: the same milestone again is the same line (it toasts again, adds none); run: what a click does (with a
    -- run the balloon shows its line alone under the head, not the source's name before it)
    local ok, it = pcall(Msg.notice, head, text, {
        key = "tiyl milestone " .. tostring(def.id),
        ms = N.SHOW_MS,
        force = true,
        run = function() N.openFor(head) end,
    })
    if not ok then
        if ZeD.logOnce then ZeD.logOnce("tiyl milestone notice", it) end
        return nil
    end
    return it
end

-- ---------------------------------------------------------------------------
-- THE HOOK
-- ---------------------------------------------------------------------------
--- True while ZeD's notice stands in for the mod's note: ZeD's look holds (not safe mode, ZeD setup's Windows screen not
--- given back to the game) and ZeD's Messages is there.
function N.active()
    if not (ZeD.Safe and ZeD.Safe.on) then return false end
    if ZeD.Safe.on("windows") then return false end
    return ZeD.Messages ~= nil and ZeD.Messages.notice ~= nil
end

-- The stand-in the mod keeps as its note while ZeD's notice is used: the calls its updateNotice makes. The mod sets
-- .definition between :new() and addToUIManager, so the notice is posted there.
N.Proxy = {}
N.Proxy.__index = N.Proxy
function N.Proxy:initialise() end
function N.Proxy:instantiate() end
function N.Proxy:setAlwaysOnTop() end
function N.Proxy:bringToTop() end
function N.Proxy:setVisible() end
function N.Proxy:removeFromUIManager() end
function N.Proxy:addToUIManager()
    -- (untilMs: when the stand-in lets the mod's queue go on; N.tick reads it)
    self.untilMs = getTimestampMs() + N.SHOW_MS
    N.post(self.definition)
end

local function isProxy(o) return type(o) == "table" and getmetatable(o) == N.Proxy end
N.isProxy = isProxy

--- Wrap the mod's TIYL.MilestoneNotice:new once: a stand-in while ZeD's notice is used, the mod's own note else.
function N.install()
    local MN = TIYL and TIYL.MilestoneNotice
    if not (MN and type(MN.new) == "function") then return false end
    if MN._zedOrigNew then return true end
    MN._zedOrigNew = MN.new
    MN.new = function(cls, ...)
        if N.active() then return setmetatable({}, N.Proxy) end
        return MN._zedOrigNew(cls, ...)
    end
    return true
end

--- Every tick: a stand-in whose time is up stops being the mod's notice, so the mod's next queued milestone comes.
--- (A stand-in never added has no time: it goes at once.)
function N.tick()
    local Ms = TIYL and TIYL.Milestones
    local cur = Ms and Ms.notice
    if not isProxy(cur) then return end
    if not cur.untilMs or getTimestampMs() >= cur.untilMs then Ms.notice = nil end
end

-- safe mode's way in and out: in, the stand-in dropped (the mod makes its own note next time); out, a note of the mod's
-- still up put away (ZeD's notice comes next time)
function N.handBack()
    local Ms = TIYL and TIYL.Milestones
    if Ms and isProxy(Ms.notice) then Ms.notice = nil end
end
function N.takeOver()
    local Ms = TIYL and TIYL.Milestones
    local w = Ms and Ms.notice
    if w and not isProxy(w) then
        pcall(function() w:removeFromUIManager() end)
        Ms.notice = nil
    end
end

local function setup()
    if not N.install() then return end
    if ZeD.Safe and ZeD.Safe.register and not N._registered then
        N._registered = true
        ZeD.Safe.register("tiyl milestone", { leave = N.handBack, enter = N.takeOver, screen = "windows" })
    end
    if Events and Events.OnTick and not N._ticking then
        N._ticking = true
        Events.OnTick.Add(N.tick)
    end
end
N.setup = setup

-- (the mod's class exists once its files have loaded: try now, and again as the game starts)
setup()
if Events and Events.OnGameStart then Events.OnGameStart.Add(setup) end
print("[ZeD] This Is Your Life milestone support loaded")
