-- Onyxia's head is two items of one name (F-288): 18422 starts the Horde's quest, 18423 the Alliance's. The
-- whole loot of a boss shows only the own faction's; with the faction unknown both stay.
local D = NS.Dungeons
STUB.class, STUB.level = "WARRIOR", 60

local function has()
    local out = {}
    for _, r in ipairs(D.BossLoot("onyxia", "Onyxia", 10184)) do out[r.id] = (out[r.id] or 0) + 1 end
    return out[18422], out[18423], out[18705]
end

STUB.faction = "Horde"
NS.Gear._reset()
local h, a, sinew = has()
assert(h == 1 and a == nil, "the Horde sees its own head once")
assert(sinew == 1, "the other loot stays")

STUB.faction = "Alliance"
NS.Gear._reset()
h, a, sinew = has()
assert(h == nil and a == 1 and sinew == 1, "the Alliance sees its own")

-- an item that starts a quest of each faction stays, one of both factions too
STUB.faction = "Horde"
local real = NS.DUNGEON_QUESTS
NS.DUNGEON_QUESTS = { built = "t", source = "t", D = {}, Q = {
    [1] = { "A", 60, 60, "A", 0, "X", [15] = { { 18422 }, { 18705 }, { 18423 } } },
    [2] = { "H", 60, 60, "H", 0, "X", [15] = { { 18422 } } },
    [3] = { "Both", 60, 60, "", 0, "X", [15] = { { 18705 } } },
} }
h, a, sinew = has()
assert(h == 1 and a == nil and sinew == 1, "only what nobody of the own side can use goes")
NS.DUNGEON_QUESTS = real

local own = NS.OwnFaction
NS.OwnFaction = function() return nil end
h, a = has()
assert(h == 1 and a == 1, "faction unknown: both stay")
NS.OwnFaction = own
