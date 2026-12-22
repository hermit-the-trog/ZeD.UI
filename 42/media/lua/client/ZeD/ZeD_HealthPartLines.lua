-- ZeD-UI/42/media/lua/client/ZeD/ZeD_HealthPartLines.lua
-- ============================================================================
-- OTHER MODS' WORDS UNDER A BODY PART, ON ZeD'S HEALTH TAB (client; Dec 14 2026, 1.2)
-- The game's Health page lists the hurt parts, and under each what is wrong with it, one "- Bandaged" a line, drawn by
-- ISHealthBodyPartListBox:doDrawItem. Mods add lines of their own there: a splinted bone that has healed (Viewpoint
-- Clean UI), a cut limb and its healing (The Only Cure). ZeD's Health tab draws no such list, so those lines had no
-- place, and the game's whole page came back as a second Health tab just for them (ZeD_ModPages). Here the mods' own
-- function draws each part on a stand-in list that only writes the words down, and what is not the game's own goes to
-- the tab through its general hook (ZeD.HealthTab.addExtras, partLines): a line in the part's detail, a tag on its row.
--
-- Only with a mod's function in place: told by the function itself, once. A mod with support of its own
-- (StepAside.SUPPORTED) is not asked here; a line another support file gives already is not shown twice (HealthTab).
--
-- Test: ZeDUI/tools/qa/health_part_lines_sim.lua
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/SafeMode"
require "ZeD/HealthTab"
require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.HealthPartLines = ZeD.HealthPartLines or {}
local L = ZeD.HealthPartLines

local MAX_LINES = 8        -- for one part
L.off = nil                -- nil: not looked yet; true: nobody's function but the game's, or it kept failing
local fails = 0

-- the words the game's own function writes (each with a "- " before it, and perhaps a "(Severe)" after)
local OWN = { "ContextMenu_PlantainCataplasm", "ContextMenu_ComfreyCataplasm", "ContextMenu_GarlicCataplasm",
    "IGUI_health_Scratched", "IGUI_health_Cut", "IGUI_health_DeepWound", "IGUI_health_Bitten", "IGUI_health_HeavyPain",
    "IGUI_health_Pain", "IGUI_health_MinorStiffness", "IGUI_health_Stiffness", "IGUI_health_DebugInvisibleStiffness",
    "IGUI_health_Bleeding", "IGUI_health_Fracture", "IGUI_health_Splinted", "IGUI_health_Bandaged",
    "IGUI_health_DirtyBandage", "IGUI_health_Infected", "IGUI_health_LodgedBullet", "IGUI_health_Burned",
    "IGUI_health_Stitched", "IGUI_health_LodgedGlassShards" }
local own = nil
local function gamesOwn(text)
    if not own then
        own = {}
        for _, k in ipairs(OWN) do own[getText(k)] = true end
    end
    if own[text] then return true end
    local a = text:find(" (", 1, true)           -- "Deep Wound  (Severe)"
    if not a then return false end
    local head = text:sub(1, a - 1):gsub(" +$", "")
    return own[head] == true
end

-- the square's severity from a line's color: green is a treatment in place, red is bad, anything else a condition
local function severityOf(r, g)
    if g >= 0.7 and r <= 0.6 then return "positive" end
    if r >= 0.7 and g <= 0.35 then return "danger" end
    return "warning"
end

-- true when a mod's function draws the list
local function modded()
    if L.off == nil then
        local fn = ISHealthBodyPartListBox and ISHealthBodyPartListBox.doDrawItem
        L.owner = fn and ZeD.StepAside.ownerOfFn(fn, ZeD.StepAside.mods()) or nil
        L.off = L.owner == nil or ZeD.StepAside.SUPPORTED[L.owner.id] == true
        if not L.off then print("[ZeD] Health tab: " .. tostring(L.owner.name) .. "'s lines under a body part show there") end
    end
    return not L.off
end

-- the stand-in list: the game's class for what it knows, with a pen that writes the words down and draws nothing
local out, partName = nil, nil
local function write(_, text, _, _, r, g, b)
    -- (the part's own name, with its health after it in debug mode; a line with five spaces: the cheat's numbers)
    if type(text) ~= "string" or (partName and text:sub(1, #partName) == partName) or text:sub(1, 5) == "     " then return end
    local s = text:gsub("^%s*%-%s+", ""):gsub("%s+$", "")
    -- (the game's debug lines carry the stiffness' number, so they match no word above; Dec 22 2026, c29-B6)
    if s:sub(1, 6) == "(Debug" or (s:find("/100", 1, true) and s:find(getText("IGUI_health_DebugInvisibleStiffness"), 1, true)) then return end
    if s == "" or gamesOwn(s) or #out >= MAX_LINES then return end
    r, g, b = tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1
    out[#out + 1] = { text = s, color = { r = r, g = g, b = b, a = 1 }, severity = severityOf(r, g) }
end
local function nothing() end
local list = nil
local function standIn()
    if list then return list end
    local panel = setmetatable({ actions = {}, bodyPartPanel = {} }, { __index = ISHealthPanel })
    function panel:getPatient() return self.character end
    function panel:getDoctor() return self.character end
    list = setmetatable({ parent = panel, x = 0, y = 0, width = 400, height = 400, selected = -1, mouseoverselected = -1, items = {} },
        { __index = ISHealthBodyPartListBox })
    for _, k in ipairs({ "drawRect", "drawRectBorder", "drawProgressBar", "drawTexture", "drawTextureScaled", "drawTextureScaledAspect",
        "drawTextureScaledAspect2", "drawTextureScaledUniform", "drawLine2", "setStencilRect", "clearStencilRect", "repaintStencilRect" }) do
        list[k] = nothing
    end
    list.drawText, list.drawTextRight, list.drawTextCentre = write, write, write
    function list:getWidth() return 400 end
    function list:getHeight() return 400 end
    function list:getYScroll() return 0 end
    return list
end

--- The lines mods write under this body part on the game's Health page, beyond the game's own; nil when there are none.
function L.partLines(char, bodyPart)
    if not (char and bodyPart) or ZeD.Safe.on("charinfo") or not modded() then return nil end
    out = {}
    local ok, err = pcall(function()
        partName = BodyPartType.getDisplayName(bodyPart:getType())
        local l = standIn()
        l.parent.character = char
        l.parent.doctorLevel = char:getPerkLevel(Perks.Doctor)
        l:doDrawItem(0, { item = { bodyPart = bodyPart }, itemindex = 1, height = 20, text = partName }, false)
    end)
    if not ok then
        fails = fails + 1
        -- (its own line, not ZeD.logOnce: that counts towards ZeD's safe mode, and this error is the mod's)
        if fails == 1 then print("[ZeD] Health tab: " .. tostring(L.owner and L.owner.name) .. "'s lines under a body part: " .. tostring(err)) end
        if fails >= 5 then L.off = true end
        return nil
    end
    return #out > 0 and out or nil
end

ZeD.HealthTab.addExtras("HealthPartLines", { partLines = function(char, bp) return L.partLines(char, bp) end })
