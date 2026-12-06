--[[clients Vulo_Sturmwind Fraktur]]
-- The hourly request cap of the drop and the source exchange: a pull that reaches it waits until the
-- oldest request of the hour frees a place. (It was queued again at once, so about once a minute
-- the asker sent a new DQ / CQ, the sender answered its whole bucket list, and the cap stopped the
-- pull again, until the announcement aged out; review 2026-12-06.)
local VULO, FRAK = "Vulo Sturmwind", "Fraktur"
local ME = { [VULO] = "a0000001", [FRAK] = "b0000002" }

BUS.setGuild({ { name = VULO, rank = 1 }, { name = FRAK, rank = 2 } })
for _, name in ipairs(CLIENTS) do
    C(name, ([[STUB.instance = { name = "Sturmwind", type = "none", id = 0 }
        STUB.combat = false
        AmisiaDB.drops.me = %q
        NS.CRAFTERS_LIMITS.helloMin = 1e9
        STUB.fire("GUILD_ROSTER_UPDATE")]]):format(ME[name]))
end

---------------------------------------------------------------------------
-- drops: Fraktur holds three buckets Vulo lacks; Vulo may send one DR an hour, one bucket each
---------------------------------------------------------------------------
assert(C(FRAK, [[local today, n = NS.DropsToday(), 0
    for _, x in ipairs({ { "11111111", 2834, 0 }, { "22222222", 409, 0 }, { "33333333", 2834, 1 } }) do
        local r = { h = x[1], npc = 213450, inst = x[2], diff = 1, day = today - x[3], o = AmisiaDB.drops.me, src = "G", it = {} }
        if NS.DropsMerge(r) == "new" then n = n + 1 end
    end
    return n]]) == 3)
C(VULO, "NS.DROPSYNC_LIMITS.drPerHour = 1; NS.DROPSYNC_LIMITS.drBuckets = 1")
for _, name in ipairs(CLIENTS) do C(name, "STUB.fire('PLAYER_LOGIN')") end
local waited = 0
while BUS.count({ kind = "DR", sender = VULO }) == 0 and waited < 600 do
    BUS.tick(1)
    waited = waited + 1
end
assert(BUS.count({ kind = "DR", sender = VULO }) == 1, "Vulo sent its one request of the hour")
BUS.tick(5)
local capped = C(VULO, "STUB.clock")
BUS.tick(900)
assert(BUS.count({ kind = "DR", sender = VULO }) == 1, "no second request within the hour")
local dq = BUS.count({ kind = "DQ", sender = VULO, from = capped })
assert(dq == 0, "no new bucket list asked while the cap holds: " .. dq)
local di = BUS.count({ kind = "DI", sender = FRAK, from = capped })
assert(di == 0, "Fraktur answered no bucket list while Vulo's cap holds: " .. di)

---------------------------------------------------------------------------
-- sources: Fraktur holds quests in many buckets; Vulo may send one CR an hour, one bucket each
---------------------------------------------------------------------------
local D = C(FRAK, "NS.DropsToday()")
assert(C(FRAK, ([[for i = 1, 20 do
        local s = ("%d;0;%%d;1440:%%d:%%d;0;;%%d;;0;20;H;0;Geber;Quest %%d"):format(5000 + i, i, i, 200000 + i, i)
        assert(NS.CollectPut("q", 3000 + i, NS.CollectFromWire("q", s, 2), "own"))
    end
    return NS.CollectCounts().q]]):format(D)) == 20)
C(VULO, "NS.COLLECTSYNC_LIMITS.crPerHour = 1; NS.COLLECTSYNC_LIMITS.crBuckets = 1")
waited = 0
while BUS.count({ kind = "CR", sender = VULO }) == 0 and waited < 2400 do
    BUS.tick(1)
    waited = waited + 1
end
assert(BUS.count({ kind = "CR", sender = VULO }) == 1, "Vulo sent its one source request of the hour")
BUS.tick(5)
capped = C(VULO, "STUB.clock")
BUS.tick(900)
assert(BUS.count({ kind = "CR", sender = VULO }) == 1, "no second source request within the hour")
local cq = BUS.count({ kind = "CQ", sender = VULO, from = capped })
assert(cq == 0, "no new source bucket list asked while the cap holds: " .. cq)
local ci = BUS.count({ kind = "CI", sender = FRAK, from = capped })
assert(ci == 0, "Fraktur answered no source bucket list while Vulo's cap holds: " .. ci)
