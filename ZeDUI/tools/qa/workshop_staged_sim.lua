-- workshop_staged_sim.lua: ZeD's Workshop window lists your Workshop folders on 42.22 and 42.23 (Dec 8 2026).
-- 42.23 refuses SteamWorkshopItem's constructor to mods, so getSteamWorkshopStagedItems called from ZeD threw and
-- the window listed nothing; the list now comes from the game's own uploader page (page1:aboutToShow).
-- Run: lua workshop_staged_sim.lua (from ZeDUI/tools/qa, or through run_sims.py)

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local root = here .. "/../../../42/media/lua/"
local pass, fail = 0, 0
local function check(name, cond)
    if cond then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end
end

-- the function, cut out of the window's file with the jlist it uses
local f = assert(io.open(root .. "client/ZeD/ZeD_MainMenuWorkshop.lua", "rb"))
local src = f:read("*a"); f:close()
local jl = src:match("(local function jlist%(l%).-\nend)")
local st = src:match("(local function stagedItems%(done%).-\nend)")
check("jlist found", jl ~= nil)
check("stagedItems found", st ~= nil)
check("onShow uses it", src:find("local now = stagedItems(function(items)", 1, true) ~= nil)
check("no direct call left in onShow", not src:find("pcall(function() self.items = jlist(getSteamWorkshopStagedItems()) end)", 1, true))
local cf = assert(io.open(root .. "shared/ZeD/GameCompat.lua", "rb"))
local csrc = cf:read("*a"); cf:close()
check("known refused on 42.23", csrc:find("getSteamWorkshopStagedItems = true", 1, true) ~= nil)

local get = assert(loadstring((jl or "") .. "\n" .. (st or "") .. "\nreturn stagedItems"))()

-- a Java list
local function jarr(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
local A, B = { name = "A" }, { name = "B" }
local REFUSAL = "java.lang.SecurityException: SteamWorkshopItem.<init> is not available to mods"

local function setup(opts)
    local refused = {}
    ZeD = { Compat = {
        refuses = function(n) return refused[n] == true or (opts.v4223 and n == "getSteamWorkshopStagedItems") end,
        noteRefused = function(n, err) if tostring(err):find("is not available to mods", 1, true) then refused[n] = true; return true end; return false end,
    } }
    local calls = { direct = 0, page = 0 }
    getSteamWorkshopStagedItems = function()
        calls.direct = calls.direct + 1
        if opts.throw then error(opts.throw) end
        return jarr({ A, B })
    end
    if opts.noMenu then MainScreen = nil
    else
        local page = { listbox = { items = {} } }
        function page:aboutToShow(_)
            calls.page = calls.page + 1
            if opts.pageThrows then error("boom") end
            self.listbox.items = {}
            for _, it in ipairs(opts.rows or { A, B }) do self.listbox.items[#self.listbox.items + 1] = { text = it.name, item = it } end
        end
        MainScreen = { instance = { workshopSubmit = (not opts.noUploader) and { page1 = page } or nil } }
    end
    return calls
end

-- RC3 (Dec 9 2026): the game runs its page's aboutToShow (ZeD_GameCall); the list comes in done, nothing at once
c = setup({ v4223 = true })
local called = 0
ZeD.GameCall = { needed = function() return true end, call = function(t, fn, a, o) called = called + 1; fn(t, {}); if o and o.done then o.done() end; return true end }
local got = nil
r = get(function(items) got = items end)
check("RC3 nothing at once", r == nil)
check("RC3 the game ran its page", called == 1 and c.page == 1 and c.direct == 0)
check("RC3 two items after", got and #got == 2 and got[1] == A and got[2] == B)

-- 42.22: the direct call works; the game's page is not touched
local c = setup({})
local r = get()
check("42.22 two items", #r == 2 and r[1] == A and r[2] == B)
check("42.22 direct only", c.direct == 1 and c.page == 0)

-- 42.23: known refused, so not tried; the list comes from the game's page
c = setup({ v4223 = true })
r = get()
check("42.23 two items", #r == 2 and r[1] == A and r[2] == B)
check("42.23 not tried directly", c.direct == 0 and c.page == 1)

-- another version that refuses it: tried once, then the page, and the refusal remembered
c = setup({ throw = REFUSAL })
r = get()
check("refused once: items from page", #r == 2 and c.direct == 1 and c.page == 1)
r = get()
check("refused remembered", c.direct == 1 and c.page == 2 and #r == 2)

-- some other error: nothing listed, the page not used
c = setup({ throw = "something else" })
r = get()
check("other error: empty", #r == 0 and c.page == 0)

-- no uploader (not in Steam mode) or no main menu: empty, no error
setup({ v4223 = true, noUploader = true }); check("no uploader: empty", #get() == 0)
setup({ v4223 = true, noMenu = true }); check("no menu: empty", #get() == 0)

-- the game's page fails: empty, no error out of the window
c = setup({ v4223 = true, pageThrows = true })
local ok, rr = pcall(get)
check("page error caught", ok and #rr == 0)

-- rows without an item are skipped; no folders gives an empty list
setup({ v4223 = true, rows = {} }); check("no folders", #get() == 0)
c = setup({ v4223 = true })
MainScreen.instance.workshopSubmit.page1.aboutToShow = function(self) self.listbox.items = { { text = "x" }, { text = "A", item = A } } end
r = get()
check("row without item skipped", #r == 1 and r[1] == A)

print(string.format("workshop_staged_sim: %d checks, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
