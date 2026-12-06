-- ns.BisSetPicks (F-239, Gear/Bis.lua): the shield hand is checked against the weapon hand's final pick. Filling the
-- empty rows (replace false) keeps a stored main hand: beside a stored two-hander a template's shield is refused,
-- beside a stored one-hander a template's shield is taken although the template's own main hand is a two-hander.
local Gear = NS.Gear

STUB.class, STUB.level = "WARRIOR", 58
STUB.fire("PLAYER_ENTERING_WORLD"); STUB.tick(2)
NS.GEAR = { game = "forever", cap = 60, built = "test-set-picks", I = {}, Z = {}, S = {} }
Gear._reset()
local function weapon(id, name, loc, classID, sub)
    STUB.item(id, name, 3)
    local it = STUB.items[id]
    it.equipLoc, it.classID, it.subclassID = "INVTYPE_" .. loc, classID, sub
    it.stats, it.minLevel = { ITEM_MOD_STRENGTH_SHORT = 10 }, 40
end
weapon(504, "Großes Schwert", "2HWEAPON", 2, 8)
weapon(506, "Kurzschwert", "WEAPON", 2, 7)
weapon(505, "Schild der Probe", "SHIELD", 4, 6)
NS.BIS = { SET = {} }
NS.Catalog._reset()
assert(Gear.Available())
NS.BisSetSpec("dps")
NS.BisSetPlan("auto")
assert(NS.BisGroup(504) == "2H" and NS.BisGroup(506) == "1H" and NS.BisGroup(505) == "SHIELD")

local function clear() for _, sl in ipairs(Gear.SLOTS) do NS.BisSetPick(sl.key, nil) end end

-- a stored two-hander, the template one-hander and shield, filling only: the two-hander stays, the shield is refused
clear()
assert(NS.BisSetPick("MAINHAND", 504))
local n, refused = NS.BisSetPicks({ MAINHAND = 506, OFFHAND = 505 }, false)
assert(NS.BisPick("MAINHAND") == 504, "the stored two-hander stays")
assert(NS.BisPick("OFFHAND") == nil, "no shield beside the two-hander")
assert(n == 0 and #refused == 1 and refused[1].slot == "OFFHAND" and refused[1].why == "Passt nicht zum Waffenplan",
    "refused: " .. tostring(refused[1] and refused[1].slot) .. " " .. tostring(refused[1] and refused[1].why))

-- a stored one-hander, the template two-hander and shield, filling only: the one-hander stays, the shield is taken
clear()
assert(NS.BisSetPick("MAINHAND", 506))
n, refused = NS.BisSetPicks({ MAINHAND = 504, OFFHAND = 505 }, false)
assert(NS.BisPick("MAINHAND") == 506, "the stored one-hander stays")
assert(n == 1 and NS.BisPick("OFFHAND") == 505, "the shield beside the one-hander: " .. tostring(NS.BisPick("OFFHAND")))
assert(#refused == 0, "nothing refused")

-- replacing: the template's own pair decides
clear()
n = NS.BisSetPicks({ MAINHAND = 504, OFFHAND = 505 }, true)
assert(n == 1 and NS.BisPick("MAINHAND") == 504 and NS.BisPick("OFFHAND") == nil, "the template's two-hander, no shield")
print("bis set picks ok")
