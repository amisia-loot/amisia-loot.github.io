-- The verdict for a bag window (F-378, D-288): VuloGear.Judge says what the tooltip says, works it out after the drawing,
-- keeps the last answer until the new one is there and tells the window when an answer changed.
local J = _G.VuloGear
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
assert(J and J.v == 1 and type(J.Judge) == "function" and type(J.OnChange) == "function")
STUB.class, STUB.level = "WARRIOR", 40
local LINKS = {}
local function gear(id, name, loc, stats, o)
    o = o or {}
    LINKS[id] = STUB.item(id, name, o.q or 3)
    local it = STUB.items[id]
    it.equipLoc, it.classID, it.subclassID = "INVTYPE_" .. loc, o.classID or 4, o.sub or 1
    it.stats, it.minLevel, it.bind = stats, o.minLevel or 25, 1
    return LINKS[id]
end
NS.GEAR = { game = "forever", cap = 60, built = "test-judge", I = {}, Z = {}, S = {} }
NS.Gear._reset()
gear(501, "Alter Helm", "HEAD", { ITEM_MOD_STRENGTH_SHORT = 5 })
gear(502, "Starker Helm", "HEAD", { ITEM_MOD_STRENGTH_SHORT = 20 })
gear(503, "Schwacher Helm", "HEAD", { ITEM_MOD_STRENGTH_SHORT = 2 })
gear(504, "Zauberhelm", "HEAD", { ITEM_MOD_SPELL_POWER_SHORT = 60 })
gear(505, "Helm für später", "HEAD", { ITEM_MOD_STRENGTH_SHORT = 60 }, { minLevel = 50 })
STUB.item(506, "Leinenstoff", 1)
STUB.worn[1] = LINKS[501]
STUB.fire("PLAYER_EQUIPMENT_CHANGED", 1)
STUB.tick(2)

local redraws = 0
local news = 0
J.OnChange(function(new) redraws = redraws + 1; if new then news = news + 1 end end)
J.OnChange("no function")
local real, calls = NS.UpgradeOf, 0
NS.UpgradeOf = function(...) calls = calls + 1; return real(...) end
local all = { 501, 502, 503, 504, 505 }
for _, id in ipairs(all) do assert(J.Judge(LINKS[id]) == false, "not known yet: no arrow") end
assert(calls == 0, "nothing is worked out while the bags are drawn")
STUB.tick(0.1)
assert(calls == 5 and redraws == 1 and news == 1, "one round, one redraw: " .. calls .. " " .. redraws)
for _, id in ipairs(all) do
    local u = real(LINKS[id])
    assert(J.Judge(LINKS[id]) == (u and u.up or false), "the verdict is the tooltip's: " .. id)
end
assert(J.Judge(LINKS[502]) == true and J.Judge(LINKS[503]) == false and J.Judge(LINKS[504]) == false and J.Judge(LINKS[505]) == false)
STUB.tick(3)
assert(calls == 5 and redraws == 1, "nothing changed: nothing worked out again")

-- the strong helm goes on: the window is told, the old arrow stands until the new answer
STUB.worn[1] = LINKS[502]
STUB.fire("PLAYER_EQUIPMENT_CHANGED", 1)
assert(J.Judge(LINKS[501]) == false and J.Judge(LINKS[502]) == true, "the last answer until then")
STUB.tick(0.1)
assert(J.Judge(LINKS[502]) == false and redraws == 2, "worn now: no arrow, one redraw: " .. redraws)
-- talents change the spec: the window draws again within a second or so and asks anew
redraws = 0
NS.BisSetSpec("tank")
STUB.tick(1.2)
assert(redraws >= 1, "told after a change nobody asked about")
NS.BisSetSpec(nil)

-- in a fight the last answers stand; afterwards the window is told
STUB.tick(3)
for _, id in ipairs(all) do J.Judge(LINKS[id]) end
STUB.tick(3)
local fight = InCombatLockdown
_G.InCombatLockdown = function() return true end
calls, redraws = 0, 0
NS.BisSetPlan("DW")
for _, id in ipairs(all) do J.Judge(LINKS[id]) end
STUB.tick(3)
assert(calls == 0 and redraws == 0, "nothing worked out in a fight: " .. calls .. " " .. redraws)
_G.InCombatLockdown = fight
STUB.tick(1.2)
assert(redraws == 1, "told after the fight")
NS.BisSetPlan("auto")

-- more items than are kept, all on screen: it settles
local many = {}
for i = 1, 450 do many[i] = gear(10000 + i, "Helm " .. i, "HEAD", { ITEM_MOD_STRENGTH_SHORT = i % 40 }) end
local function draw() for _, l in ipairs(many) do J.Judge(l) end end
J.OnChange(function() C_Timer.After(0, draw) end)
draw()
STUB.tick(5)
calls, redraws = 0, 0
STUB.tick(10)
assert(calls == 0 and redraws == 0, "no endless redraw: " .. calls .. " " .. redraws)

-- what is no gear or no link: never an arrow, no error
assert(J.Judge(nil) == nil and J.Judge("Text") == nil and J.Judge(STUB.items[506] and select(2, C_Item.GetItemInfo(506)) or LINKS[501]) ~= true)
STUB.tick(1)
NS.UpgradeOf = function() error("boom") end
STUB.worn[1] = LINKS[501]
STUB.fire("PLAYER_EQUIPMENT_CHANGED", 1)
J.Judge(LINKS[502])
STUB.tick(1)
assert(J.Judge(LINKS[502]) == false, "an error is no arrow")
NS.UpgradeOf = real
assert(not has(tostring(J.v), "x"))
