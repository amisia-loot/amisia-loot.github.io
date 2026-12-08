--[[clients Vulo_Sturmwind Kim_Eisherz Pug]]
-- The other roll addon over its addon messages (F-280, D-209, ForeignRoll.lua). Writing: the loot lead's round
-- goes out as start (10, its ranges, the Amisia mark), its end as stop (11), an award of its item as 35 op 1 and
-- the deleted award as op 3. Reading: a start from the master looter opens the roll window with the round's own
-- ranges, its award shows the winner, its stop ends it; a start from someone else, or one an Amisia lead sent, opens nothing.
local VULO, KIM, PUG = "Vulo Sturmwind", "Kim Eisherz", "Pug"
local LINK = "|cffa335ee|Hitem:32235::::::::70:::::|h[Cursed Vision of Sargeras]|h|r"
local PREFIX = "GargulComm2"

BUS.setRaid({ VULO, KIM, PUG })
BUS.setGuild({ { name = VULO, rank = 1 }, { name = KIM, rank = 4 } })
for i, name in ipairs(CLIENTS) do
    C(name, ([[STUB.item(32235, "Cursed Vision of Sargeras", 4)
        STUB.rankFlags = { [1] = { [22] = true } }
        STUB.officer = STUB.player == "Vulo Sturmwind"
        STUB.lootMethod, STUB.mlRaidID, STUB.playerRaidIndex = 2, 1, %d
        STUB.instance = { name = "Naxxramas", type = "raid", id = 533 }
        if STUB.player == "Pug" then STUB.inGuild = false end
        RandomRoll = function(lo, hi) STUB.lastRoll = { lo, hi } end
        STUB.fire("GUILD_ROSTER_UPDATE")
        STUB.fire("PLAYER_LOGIN")
        STUB.fire("PLAYER_ENTERING_WORLD")
        STUB.fire("GROUP_ROSTER_UPDATE")]]):format(i))
end
BUS.tick(30)
assert(C(VULO, "NS.IsLootLead()") == true)

-- the messages a sender put on the prefix since index from, joined and unpacked in Kim's runtime
local function decoded(sender, from)
    local out = {}
    local parts = {}
    for i = from or 1, #BUS.sent do
        local m = BUS.sent[i]
        if m.prefix == PREFIX and m.sender == sender then parts[#parts + 1] = m.text end
    end
    for _, text in ipairs(parts) do
        -- binary text crosses the runtimes as hex
        local hex = text:gsub(".", function(c) return ("%02x"):format(c:byte()) end)
        local msg = C(KIM, ([[STUB.join = STUB.join or {}
            local text = (%q):gsub("%%x%%x", function(x) return string.char(tonumber(x, 16)) end)
            local whole = NS.Wire.Join(STUB.join, text)
            return whole and NS.Wire.UnpackSerial(whole) or nil]]):format(hex))
        if msg then out[#out + 1] = msg end
    end
    return out
end

---------------------------------------------------------------------------
-- writing: the lead's own round
---------------------------------------------------------------------------
local from = #BUS.sent + 1
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
BUS.tick(1)
local msgs = decoded(VULO, from)
assert(#msgs == 1 and msgs[1].a == 10, "one start")
local b = msgs[1].b
assert(b.item == "item:32235::::::::70" and b.time == 20 and b.note == "Amisia" and b.amisia == 1, "item, time, note, mark")
assert(b.SupportedRolls[1][1] == "MS" and b.SupportedRolls[1][2] == 1 and b.SupportedRolls[1][3] == 100, "MS 1-100")
assert(b.SupportedRolls[2][1] == "OS" and b.SupportedRolls[2][3] == 99 and b.SupportedRolls[2][5] == true, "OS 1-99")
assert(msgs[1].v == nil and msgs[1].m == nil and msgs[1].c == nil, "no version, no sender name")
-- Kim has the round once (WS), the start with the Amisia mark opens no second row
assert(C(KIM, "return #NS._rollWindow.rounds()") == 1, "one row at Kim")
assert(C(KIM, "return NS._rollWindow.rounds()[1].foreign") == nil, "the row is Amisia's")
from = #BUS.sent + 1
C(VULO, "NS.StopRoll()")
BUS.tick(1)
msgs = decoded(VULO, from)
assert(#msgs == 1 and msgs[1].a == 11, "the stop")

-- the award of its item goes out, the deleted award is taken back with the same checksum
from = #BUS.sent + 1
C(VULO, [[NS.RollAddonAwarded({ id = "0123456789ab", name = "Kim Eisherz", item = 32235, to = "player", kind = "MS" })]])
BUS.tick(1)
msgs = decoded(VULO, from)
assert(#msgs == 1 and msgs[1].a == 35, "the award")
local aw = msgs[1].b[1]
assert(aw.op == 1 and aw.Award.awardedTo == KIM and aw.Award.itemLink == "item:32235::::::::70" and #aw.Award.checksum == 20, "award fields")
from = #BUS.sent + 1
C(VULO, [[NS.RollAddonAwardGone("0123456789ab")]])
BUS.tick(1)
msgs = decoded(VULO, from)
assert(#msgs == 1 and msgs[1].b[1].op == 3 and msgs[1].b[1].checksum == aw.Award.checksum, "taken back")
-- an award of an item without a sent round goes nowhere
from = #BUS.sent + 1
C(VULO, [[NS.RollAddonAwarded({ id = "0123456789ac", name = "Kim Eisherz", item = 999, to = "player", kind = "MS" })]])
BUS.tick(1)
assert(#decoded(VULO, from) == 0, "no round, no award message")
-- switched off: nothing goes out
C(VULO, "NS.Set('rolls.foreignRoll', false)")
from = #BUS.sent + 1
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
BUS.tick(1)
assert(#decoded(VULO, from) == 0, "off: no start")
C(VULO, "NS.StopRoll(); NS.Set('rolls.foreignRoll', true)")
BUS.tick(25)

---------------------------------------------------------------------------
-- reading: a start of the other addon from the master looter (as that addon sends it)
---------------------------------------------------------------------------
local function foreignSend(sender, tbl)
    C(sender, ([[NS.CommForeign(%q, true)
        NS.CommSendForeign(%q, NS.Wire.PackSerial(%s), "RAID")]]):format(PREFIX, PREFIX, tbl))
    BUS.tick(0.5)
end
foreignSend(VULO, [[{ a = 10, v = "8.1.5", b = { item = "item:32235", time = 30, note = "BiS first",
    SupportedRolls = { { "Need", 1, 100, 2, false, false }, { "Greed", 1, 50, 3, true, false } } } }]])
local row = C(KIM, [[local r = NS._rollWindow.rounds()[1]
    return r and { foreign = r.foreign, ms = r.ranges and r.ranges.MS.label, osMax = r.ranges and r.ranges.OS.max, note = r.fnote, secs = r.secs }]])
assert(row and row.foreign and row.ms == "Need" and row.osMax == 50 and row.note == "BiS first" and row.secs == 30, "Kim's window takes the round")
-- the buttons roll in its ranges
C(KIM, "AmisiaRollWindow.rows[1].os:Click()")
assert(C(KIM, "return STUB.lastRoll[1] == 1 and STUB.lastRoll[2] == 50"), "Greed rolls 1-50")
-- its award shows the winner
foreignSend(VULO, [[{ a = 35, b = { { op = 1, Award = { checksum = "x", itemLink = "item:32235", awardedTo = "Kim Eisherz", timestamp = 1 } } } }]])
assert(C(KIM, "return NS._rollWindow.rounds()[1].result"):find("Kim Eisherz", 1, true), "the winner shows")

-- a start from someone who is not the master looter opens nothing
BUS.tick(10)
local before = C(KIM, "return #NS._rollWindow.rounds()")
foreignSend(PUG, [[{ a = 10, b = { item = "item:32235", time = 20, SupportedRolls = { { "MS", 1, 100, 2, false, false } } } }]])
local after = C(KIM, [[local n = 0
    for _, r in ipairs(NS._rollWindow.rounds()) do if not r.done then n = n + 1 end end
    return n]])
assert(after == 0, "a raider's start opens nothing (" .. tostring(before) .. ")")
-- garbage on the prefix is ignored
C(PUG, ([[NS.CommForeign(%q, true); NS.CommSendForeign(%q, { string.char(1) .. "garbage" }, "RAID"); NS.CommSendForeign(%q, { string.char(3) .. "x" }, "RAID")]]):format(PREFIX, PREFIX, PREFIX))
BUS.tick(1)
