--[[clients Vulo_Sturmwind Fraktur]]
-- Loot rules "Zufall" and "Rezepte" between officers (MR, F-276): a set with the kind r and the
-- target rnd goes out and comes back whole; Comm.lua takes r with "-" to bank, rnd or a name and rnd
-- for q, m and i, and refuses r to the disenchanter, r with a value and an unknown kind.
local VULO, FRAK = "Vulo Sturmwind", "Fraktur"

BUS.setGuild({ { name = VULO, rank = 1 }, { name = FRAK, rank = 2 } })
for _, name in ipairs(CLIENTS) do
    C(name, [[
        STUB.rankFlags = { [1] = { [22] = true }, [2] = { [22] = true } }
        STUB.item(70001, "Grüner Gürtel", 2)
        return true]])
end
BUS.tick(1)

local function offerList(name)
    return C(name, [[local o = NS.LootRules().offer
        if not o then return false end
        local out = {}
        for i, r in ipairs(o.list) do out[i] = r.k .. ":" .. r.to end
        return out]])
end

---------------------------------------------------------------------------
-- a set with r and rnd: round trip
---------------------------------------------------------------------------
assert(C(VULO, "return NS.AddLootRule({ k = 'r', to = 'rnd' }) ~= nil"))
assert(C(VULO, "return NS.AddLootRule({ k = 'r', to = 'bank' }) ~= nil"))
assert(C(VULO, "return NS.AddLootRule({ k = 'r', to = 'Anna Berg' }) ~= nil"))
assert(C(VULO, "return NS.AddLootRule({ k = 'q', q = 3, to = 'rnd' }) ~= nil"))
assert(C(VULO, "return NS.AddLootRule({ k = 'm', to = 'rnd' }) ~= nil"))
assert(C(VULO, "return NS.AddLootRule({ k = 'i', items = '70001', to = 'rnd' }) ~= nil"))
assert(C(VULO, "return NS.SendLootRules()") == true)
BUS.tick(2)
local l = offerList(FRAK)
assert(l and table.concat(l, ",") == "r:rnd,r:bank,r:Anna Berg,q:rnd,m:rnd,i:rnd", l and table.concat(l, ",") or "no offer")
assert(C(FRAK, "return NS.AcceptLootRules()") == true)
assert(C(FRAK, "NS.LootRuleLabel(NS.LootRules().list[1])") == "Rezepte -> Zufall")
local sent
for _, m in ipairs(BUS.sent) do if m.kind == "MR" then sent = m.text end end
assert(sent and sent:find(":r:-:rnd", 1, true) and sent:find(":r:-:Anna_Berg", 1, true) and sent:find(":q:3:rnd", 1, true), tostring(sent))

---------------------------------------------------------------------------
-- the validator
---------------------------------------------------------------------------
BUS.tick(31)
local function rev() return tostring(math.max(C(FRAK, "NS.LootRules().rev"), C(FRAK, "NS.LootRules().seen or 0")) + 100) end
local function send(entry)
    C(VULO, ("NS.CommSend('MR', { %q, '1', '1', 'Vulo_Sturmwind', %q }, 'GUILD')"):format(rev(), entry))
end
local bad = {
    "abcd:r:-:de",          -- recipes are not disenchanted
    "abcd:r:70001:bank",    -- a value for the recipes
    "abcd:r:-:Anna9",       -- a digit in the name
    "abcd:p:70001:rnd",     -- a player rule to Zufall
    "abcd:x:-:rnd",         -- an unknown kind
    "abcd:q:3:zufall",      -- an unknown target
}
local badBefore = C(FRAK, "NS.CommStats().bad")
for _, e in ipairs(bad) do send(e) end
BUS.tick(3)
assert(offerList(FRAK) == false, "no malformed set becomes an offer")
assert(C(FRAK, "NS.CommStats().bad") - badBefore == #bad, "dropped as bad: " .. tostring(C(FRAK, "NS.CommStats().bad") - badBefore))
-- the new entries pass
send("abcd:r:-:rnd,abce:r:-:bank,abcf:r:-:Anna_Berg,abd0:q:2:rnd,abd1:m:-:rnd,abd2:i:70001+70002:rnd")
BUS.tick(2)
l = offerList(FRAK)
assert(l and table.concat(l, ",") == "r:rnd,r:bank,r:Anna Berg,q:rnd,m:rnd,i:rnd", l and table.concat(l, ",") or "no offer")

print("loot rules random share ok")
