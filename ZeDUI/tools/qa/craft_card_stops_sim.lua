-- ZeDUI/tools/qa/craft_card_stops_sim.lua  (Dec 17 2026, Build): the recipe card's controller stops scrolled out of
-- its view stand at the view's edge in the card's order (CC.cardStopsInView, CraftingCore.lua). QA, Dec 14: Down from
-- Outputs went to Craft, never the Output list under it.
--   lua ZeDUI/tools/qa/craft_card_stops_sim.lua   (from the repo root)
local pass, fail = 0, 0
local function ok(c, what) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. what) end end

local src = assert(io.open("42/media/lua/client/ZeD/CraftingCore.lua", "rb")):read("*a"):gsub("\r\n", "\n")
local a = src:find("local CARD_STOPS = ", 1, true)
local b = src:find("\nend\n", a, true)
assert(a and b, "CC.cardStopsInView not found")
local CC = {}
assert(loadstring("local CC = ...\n" .. src:sub(a, b + 4)))(CC)

-- the card's view: y 100 to 300; Craft in the foot at 310
local followed
local function stop(id, kind, y) return { id = id, craftKind = kind, x = 10, y = y, w = 200, h = 20, onFocus = function(_, el) followed = el end } end
local els = {
    stop("req", "cardSection", 120), stop("out", "cardSection", 280),
    stop("opt:output", "modOpt", 330), stop("opt:head", "modOptHead", 360), stop("opt:enable", "modOpt", 390),
    stop("icon", "icon", 60),
    { id = "actBuild", craftKind = "actBuild", x = 10, y = 310, w = 200, h = 24 },
}
CC.cardStopsInView({ selected = "r", _cardGeo = { y = 100, h = 200, x = 10, w = 200 } }, els)
ok(els[1].y == 120 and els[2].y == 280, "stops in view keep their place")
ok(els[3].y == 300 and els[3].h == 1 and els[4].y > els[3].y and els[5].y > els[4].y and els[5].y < 301, "stops below the view stand just under it, in order")
ok(els[6].y == 98 and els[6].h == 1, "a stop above the view stands just over it")
ok(els[7].y == 310 and els[7].h == 24, "Craft in the foot is left where it is")
ok(els[3].y < els[7].y, "the Output list is above Craft for a Down from Outputs")
els[3].onFocus(nil, els[3])
ok(followed and followed.y == 330 and followed.h == 20, "landing scrolls the card to the stop's real place")

-- no card open, or no view yet: nothing moves
local e2 = { stop("x", "modOpt", 900) }
CC.cardStopsInView({ selected = nil, _cardGeo = { y = 100, h = 200 } }, e2)
ok(e2[1].y == 900, "no card open: nothing moves")
CC.cardStopsInView({ selected = "r" }, e2)
ok(e2[1].y == 900, "no view yet: nothing moves")

print(("craft_card_stops_sim: %d checks, %d failed"):format(pass + fail, fail))
if fail > 0 then os.exit(1) end
