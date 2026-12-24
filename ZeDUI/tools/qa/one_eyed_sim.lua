-- ZeDUI/tools/qa/one_eyed_sim.lua  (Dec 12 2026, Build; punch 317: One Eyed Trait left a player with no menu)
--   HAND     MM.handOver: a step a mod refuses brings the desk back; a step the game takes leaves it aside
--   CHOICE   the eye's row under One-Eyed (ModSupport/OneEyedTrait.lua on the real ZeD_MainMenuTraits.lua): the
--            buttons, the wait, the foot's words, the pick reaching the mod, the pad's A, a narrow pane
--   MARK     the mod's marker trait off the chosen list, its eye kept; the trait given back forgets the eye
--   COST     the sandbox's points, and the side of the list they put the trait on
--   PATCH    the figure's eyepatch: on, the other eye, off; a patch the player picked stays
--   OFF      without the mod, or with its hooks off (This Is Your Life), nothing changes
-- The window's stubs are traits_b_sim.lua's own (its text up to its first checks).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/one_eyed_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]one_eyed_sim%.lua$", "")
local function read(p) local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local base = read("ZeDUI/tools/qa/traits_b_sim.lua")
local stop = base:find("-- ------------------------------------------------------------------ CARD", 1, true)
assert(stop, "traits_b_sim.lua: its CARD heading is gone")
local body = [==[
local function readZ(p) local f = assert(io.open(ROOT .. "42/media/lua/client/ZeD/" .. p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end

-- ------------------------------------------------------------------ HAND
do
    local src = readZ("ZeD_MainMenu.lua")
    local function cut(from) local a = assert(src:find(from, 1, true), from); local b = src:find("\nend\n", a, true); return src:sub(a, b + 4) end
    local shown = { bottom = true }
    local m = { bottomPanel = { isVisible = function() return shown.bottom end, setVisible = function(_, v) shown.bottom = v end } }
    local views = {}
    local env = setmetatable({ MM = { ctx = {}, root = {}, view = "traits", showView = function(v) views[#views + 1] = v; shown.bottom = true end },
        ms = function() return m end,
        ZeD = { GameCall = { call = function(t, fn, args, o) fn(t, o.fields); if o.done then o.done() end end } } }, { __index = _G })
    local f = assert(loadstring(cut("function MM.redirect(") .. cut("function MM.toVanilla(") .. cut("function MM.handOver(")))
    setfenv(f, env); f()
    local up = false
    local scr = { setVisible = function(_, v) up = v end }
    env.MM.redirect(scr, "traits")
    env.MM.handOver(scr, function() end, { internal = "NEXT" })
    check("HAND: refused, the desk is back", shown.bottom == true)
    check("HAND: and the window is as it was (not shown anew)", #views == 0)
    local got
    env.MM.handOver(scr, function(s, b) got = b.internal; s:setVisible(false) end, { internal = "NEXT" })
    check("HAND: taken, the desk stays aside", shown.bottom == false and got == "NEXT", got)
    shown.bottom = true
    env.MM.handOver(scr, function(s) s:setVisible(false); env.MM.view = "looks"; shown.bottom = true end, {})
    check("HAND: on to ZeD's next window", shown.bottom == true and env.MM.view == "looks")
    env.MM.view, env.MM.respawn = "traits", {}
    shown.bottom = false
    env.MM.handOver(scr, function() end, {})
    check("HAND: after a death the pause menu's panel is left alone", shown.bottom == false)
end

-- ------------------------------------------------------------------ the mod, as its public parts stand
ZeD.Molecules.buttonW = function(s) return math.max(60 * SCALE, #s * 8 * SCALE + 20 * SCALE) end
local keys = {}
ZeD.Molecules.drawButton = function(p, x, y, w, h, text, v, pr, look, o) keys[#keys + 1] = { text = text, x = x, y = y, w = w, h = h, on = look and look.fill ~= nil } end
T.buttonH, T.selectionA = 24, 0.3
MM.ctx = {}
MM.handOver = function(p, fn, f) MM.handed = f.internal end
P.onOptionMouseDown = noop
local EN2 = { UI_ROEV_ChooseEyeLabel = "Missing eye:", UI_ROEV_LeftEye = "Left eye", UI_ROEV_RightEye = "Right eye", UI_ROEV_ChooseEyeRequired = "CHOOSE" }
local oldText = getText
getText = function(k, a) return EN2[k] or oldText(k, a) end
local one = trait("one", "One-Eyed", -4, false, "Missing an eye.", nil)
local markL = trait("ml", "Missing Left Eye (Internal)", 0, false, "", nil)
local markR = trait("mr", "Missing Right Eye (Internal)", 0, false, "", nil)
local COST = -4
local function mod()
    ROEV = { SIDE_LEFT = "left", SIDE_RIGHT = "right", Traits = { ONE_EYED = "one", MISSING_LEFT = "ml", MISSING_RIGHT = "mr" },
        Items = { LEFT_EYEPATCH = "Base.L", RIGHT_EYEPATCH = "Base.R" }, ITEMDATA_CREATION_PREVIEW = "PREVIEW", CreationEyepatchHandoffItems = {},
        isValidSide = function(s) return s == "left" or s == "right" end, resourceEquals = function(a, b) return a == b end,
        getSandboxTraitCost = function() return COST end }
    P.roevEyeCombo = { selected = 1, setSelected = function(c, i) c.selected = i end,
        setSelectedData = function(c, d) c.selected = (d == "left") and 2 or 3 end, getOptionData = function(c, i) return ({ nil, "left", "right" })[i] end }
    P.ROEVOnEyeChoice = function(p, c) p.told = c.selected; p.roevEyeSide = ({ false, "left", "right" })[c.selected] or nil end
end
local active = { "\\SomethingElse" }
getActivatedMods = function() return jlist(active) end
local worn, dressed = {}, 0
ItemBodyLocation = { get = function(r) return r end }
ResourceLocation = { of = function(s) return s end }
local function cloth(ty) local md = {}; return { getFullType = function() return ty end, getModData = function() return md end } end
instanceItem = cloth
MainScreen.instance.desc = { getWornItem = function(_, at) return worn[at] end, setWornItem = function(_, at, it) worn[at] = it end }
MainScreen.instance.charCreationMain = { avatarPanel = { setSurvivorDesc = function() dressed = dressed + 1 end } }
local drewLooks = 0
ZeD_MMLooks = { prerender = function() drewLooks = drewLooks + 1 end }
local src = readZ("ModSupport/OneEyedTrait.lua")
assert(loadstring(src, "@OneEyedTrait.lua"))()
check("OFF: without the mod nothing is hooked", MM.traitHooks.OneEyedTrait == nil)
active = { "\\OneEyedTrait" }
assert(loadstring(src, "@OneEyedTrait.lua"))()
check("ON: the trait hook is in", MM.traitHooks.OneEyedTrait ~= nil)
local S = ZeD.ModSupport.OneEyedTrait

local list = P.listboxTraitSelected
list.count = 0
function list:removeItemByIndex(i) self.removed = (self.removed or 0) + 1; return table.remove(self.items, i) end
local function chosen(...) list.items = {}; for _, t in ipairs({ ... }) do list.items[#list.items + 1] = { item = t } end end
local function choiceRow(w) for i, r in ipairs(w._cols[6]) do if r.kind == "choice" then return r, i end end return nil end
local W0 = newWin
newWin = function() local w = W0(); w.field.setVisible = noop; return w end
local strip
UI.stripSpecs = function(self, y, w, row, l, r) strip = r; return 0 end
local function nextDim() return strip[#strip][5] == true end

-- the mod's hooks off (This Is Your Life): no list box, nothing of ZeD's
ROEV = { Traits = { ONE_EYED = "one" } }
chosen(one, weak)
local win = newWin()
frame(win)
check("OFF: no eye list on the game's screen, no row", choiceRow(win) == nil and not nextDim())
check("OFF: the eyepatch is left alone", S.patch() == false)

-- ------------------------------------------------------------------ CHOICE
mod()
chosen(axpert, weak)
win = newWin(); win:onShow(); frame(win)
check("CHOICE: no One-Eyed, no row, Next ready", choiceRow(win) == nil and not nextDim())
chosen(axpert, weak, one)
keys = {}
frame(win)
local r, at = choiceRow(win)
check("CHOICE: the row is under One-Eyed", r ~= nil and win._cols[6][at - 1].trait == one)
check("CHOICE: no line between them", r ~= nil and win._cols[6][at - 1].noRule == true)
check("CHOICE: the mod's words", saw("Missing eye:") ~= nil and #keys == 2 and keys[1].text == "Left eye" and keys[2].text == "Right eye", #keys)
check("CHOICE: none picked at first", not keys[1].on and not keys[2].on)
check("CHOICE: the buttons keep to the pane", keys[2].x + keys[2].w <= win._colBox[6].x + win._colBox[6].w and keys[1].x > win._colBox[6].x)
check("CHOICE: Next waits", nextDim())
check("CHOICE: the foot says why", win:getStatusLine() == "CHOOSE", win:getStatusLine())
MM.handed = nil; win:next()
check("CHOICE: Enter does not slip past it", MM.handed == nil)
local hit; for _, h in ipairs(win._hits) do if h.id == "traits:choice:right" then hit = h end end
check("CHOICE: the button takes a click", hit ~= nil and hit.w == keys[2].w)
hit.fn(); keys = {}; frame(win)
check("CHOICE: the mod knows the eye", P.roevEyeSide == "right" and ROEV.PendingCreationSide == "right" and P.roevEyeCombo.selected == 3 and P.told == 3)
check("CHOICE: the picked one is marked", keys[2].on and not keys[1].on)
check("CHOICE: Next is ready", not nextDim() and win:getStatusLine() ~= "CHOOSE")
win:next()
check("CHOICE: and goes on", MM.handed == "NEXT")
PTS = -2
check("CHOICE: overspent is said first", win:getStatusLine() == "NEEDPOINTS")
PTS = 0
GP = true
win:setJoy(6, 1)
local n
for i, f in ipairs(win:stops(6)) do if f.row.kind == "choice" then n = i end end
win:setJoy(6, n); frame(win)
check("CHOICE: the pad's word is Change", win:getFooterPrompts()[1].label == EN.UI_ZeD_Options_PromptChange, win:getFooterPrompts()[1].label)
check("CHOICE: the card shows the trait it belongs to", win._cols[4][1].name == "One-Eyed", win._cols[4][1].name)
win:joyA()
check("CHOICE: A takes the other eye", P.roevEyeSide == "left")
frame(win); win:joyA()
check("CHOICE: and back", P.roevEyeSide == "right")
GP = false
local keepW = W
W = 560; keys = {}
local nw = newWin(); frame(nw)
r = choiceRow(nw)
check("CHOICE: a narrow pane puts the buttons on a second line", r.twoLine == true and r.h == px(60) + px(3) and keys[1].y > saw("Missing eye:").y + 10, tostring(r.twoLine))
W = keepW
r = nil; frame(win); r = choiceRow(win)
check("CHOICE: a wide one keeps one line", r.twoLine == nil and r.h == px(30) + px(3))   -- (3 more: the buttons 6u clear of the row's line, punch 351)

-- ------------------------------------------------------------------ MARK
P.roevEyeSide, ROEV.PendingCreationSide = nil, nil
chosen(axpert, one, markL)
win:onShow(); frame(win)
check("MARK: the mod's marker is off the list", #list.items == 2 and list.removed == 1, #list.items)
check("MARK: its eye is kept", P.roevEyeSide == "left" and not nextDim())
chosen(axpert)
frame(win)
check("MARK: the trait given back, the eye is forgotten", P.roevEyeSide == nil and ROEV.PendingCreationSide == nil and P.roevEyeCombo.selected == 1)

-- ------------------------------------------------------------------ COST
chosen(one)
frame(win)
check("COST: the usual four", win._cols[6][1].head == "Negative" and saw("+4") ~= nil)
COST = 3
frame(win)
check("COST: the sandbox's own, on the side it belongs", win._cols[6][1].head == "Positive" and saw("-3") ~= nil and saw("+4") == nil, win._cols[6][1].head)
COST = -4

-- ------------------------------------------------------------------ PATCH
local L, R = "base:lefteye", "base:righteye"
P.roevEyeSide, ROEV.PendingCreationSide = "left", "left"
ZeD_MMLooks.prerender({})
check("PATCH: the figure wears it on that eye", worn[L] and worn[L]:getFullType() == "Base.L" and worn[R] == nil and dressed == 1 and drewLooks == 1, dressed)
check("PATCH: with the mod's own mark on it", worn[L]:getModData().PREVIEW == true)
ZeD_MMLooks.prerender({})
check("PATCH: once, not every frame", dressed == 1)
worn[L] = nil
ZeD_MMLooks.prerender({})
check("PATCH: new clothes, back on", worn[L] ~= nil and dressed == 2)
P.roevEyeSide = "right"
ZeD_MMLooks.prerender({})
check("PATCH: the other eye", worn[L] == nil and worn[R]:getFullType() == "Base.R")
chosen(axpert)
local own = cloth("Base.L"); worn[L] = own
ZeD_MMLooks.prerender({})
check("PATCH: the trait gone, the patch goes", worn[R] == nil)
check("PATCH: the player's own stays", worn[L] == own)
local handed = cloth("Base.R"); worn[R] = handed; ROEV.CreationEyepatchHandoffItems.right = handed
ZeD_MMLooks.prerender({})
check("PATCH: one left from the last character goes", worn[R] == nil and ROEV.CreationEyepatchHandoffItems.right == nil)

print("one_eyed_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
]==]
arg[0] = (arg[0]:gsub("one_eyed_sim%.lua$", "traits_b_sim.lua"))
local chunk, err = loadstring(base:sub(1, stop - 1) .. body, "@one_eyed_sim")
if not chunk then print("FAIL " .. tostring(err)); print("one_eyed_sim: 1 checks, 1 failed"); os.exit(1) end
chunk()
