-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/MuzzleSmoke.lua
-- ============================================================================
-- SUPPORT FOR MUZZLE SMOKE (mod id MuzzleSmoke, Workshop 3787909643). Client.
--
-- The mod puts a little preview of its smoke under its Smoke amount slider on
-- the game's Options page, from the game's MainOptions:prerender, which never
-- runs while ZeD's Options window stands in. ZeD's window shows the slider
-- already (it reads the game's pages); here a row of ZeD's own goes under it
-- (ZeD_MainMenuOptions.lua's "custom" row): a dark box with the mod's play
-- button (its word), and on a click, or A on the row, a burst of the mod's own
-- smoke at the amount the slider says, made and moved by the mod's functions
-- (MuzzleSmoke.spawnBurstInto, updateParticle, particleSize, particleAlpha) and
-- drawn as its preview draws it, clipped to the box.
-- ============================================================================

local MOD_ID = "MuzzleSmoke"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ZeD_MainMenuOptions"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.MuzzleSmoke = S

local BOX_W, BOX_H = 330, 150          -- design units (the mod's box is 180 high at its zoom 2.5)
local TILE, ZOOM = 2, 2.5               -- the mod's preview: tile scale and zoom at 180 high
local DIR_X, DIR_Y = 0.70710678, -0.70710678
local FAILS = 3

local parts, fails, said = {}, 0, false
local function failed(err)
    fails = fails + 1
    if not said then said = true; print("[ZeD] MuzzleSmoke: " .. tostring(err)) end
end

local function slider()
    local o = MuzzleSmokeOptions and MuzzleSmokeOptions.smokeAmount
    return o and o.element
end

-- the amount the slider says, 0..1 (the mod's preview's own reading)
local function amount()
    local el = slider()
    local v = el and el.getCurrentValue and el:getCurrentValue()
    if type(v) ~= "number" then return 1.0 end
    return math.max(0, math.min(100, v)) / 100
end

function S.play()
    local M = MuzzleSmoke
    if type(M) ~= "table" or type(M.spawnBurstInto) ~= "function" or fails >= FAILS then return end
    local ok, err = pcall(function()
        if not M.initialized and type(M.loadTextures) == "function" then M.initialized = M.loadTextures() end
        parts = {}
        M.spawnBurstInto(parts, 0, 0, 0, DIR_X, DIR_Y, 1.0, false, false, amount())
    end)
    if not ok then failed(err) end
    if ZeD.MainMenu and ZeD.MainMenu.clickSound then ZeD.MainMenu.clickSound() end
end

-- the box, its play button and the smoke; returns the box (the click / A target)
function S.draw(win, x, y, w, h, clip)
    local T = ZeD.T
    local MM = ZeD.MainMenu
    local bw, bh = math.min(w, T.px(BOX_W)), T.px(BOX_H)
    local bx, by = x, y + T.px(4)
    local s1, bs = T.surf1, T.borderS
    win:drawRect(bx, by, bw, bh, 1, s1.r * 0.6, s1.g * 0.6, s1.b * 0.6)
    ZeD.Atoms.frame(win, bx, by, bw, bh, bs)
    local ox, oy = bx + math.floor(bw * 0.15), by + math.floor(bh * 0.55)
    local ac = T.accent
    win:drawRect(ox - T.px(2), oy - T.px(2), T.px(4), T.px(4), 1, ac.r, ac.g, ac.b)
    local word = getText("UI_MS_Preview")
    local kw = ZeD.Molecules.buttonW(word)
    MM.drawBtn(win, { x = bx + bw - kw - T.px(7), y = by + T.px(7), w = kw, h = T.buttonH, compact = true, text = word, variant = "default" }, false, false, false)
    local M = MuzzleSmoke
    if #parts > 0 and type(M) == "table" and fails < FAILS then
        local ok, err = pcall(function()
            local dt = UIManager.getMillisSinceLastRender() / 1000
            if dt < 0 then dt = 0 elseif dt > 0.3 then dt = 0.3 end
            for n = #parts, 1, -1 do
                local p = parts[n]
                M.updateParticle(p, dt)
                if p.age >= p.life then table.remove(parts, n) end
            end
            -- clipped to the box (inside the list's own clip)
            local top = math.max(by + 1, clip.y)
            local bot = math.min(by + bh - 1, clip.y + clip.h)
            if bot <= top then return end
            win:setStencilRect(bx + 1, top, bw - 2, bot - top)
            local z = ZOOM * bh / T.px(180) * T.px(1)
            for n = 1, #parts do
                local p = parts[n]
                local tex = M.textures[p.family] and M.textures[p.family][p.frame]
                if tex then
                    local size = M.particleSize(p) * z
                    local a = math.max(0, math.min(1, M.particleAlpha(p) * p.peakAlpha))
                    local sx = ox + (p.x - p.y) * 32 * TILE * z
                    local sy = oy + ((p.x + p.y) * 16 * TILE - p.z * 96 * TILE) * z
                    win:drawTextureScaled(tex, sx - size / 2, sy - size / 2, size, size, a, 1, 1, 1)
                end
            end
        end)
        if not ok then failed(err); parts = {} end
    end
    return bx, by, bw, bh
end

-- the preview row, right after the mod's slider row
local function previewRow()
    return { kind = "custom", label = "", draw = S.draw, activate = S.play,
             h = function() return ZeD.T.px(BOX_H) + ZeD.T.px(12) end }
end

local MM = ZeD.MainMenu
local origRows = MM.optionRows
function MM.optionRows(page)
    local rows = origRows(page)
    local el = slider()
    if not el then return rows end
    for i, r in ipairs(rows) do
        if r.control == el then
            table.insert(rows, i + 1, previewRow())
            break
        end
    end
    return rows
end

print("[ZeD] ModSupport: Muzzle Smoke's preview in ZeD's Options")
