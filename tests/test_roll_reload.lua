--[[clients Vulo_Sturmwind Kim_Eisherz]]
-- F-273, part A: the loot lead's round survives a /reload (Rolls.lua, AmisiaDB.rollSave). PLAYER_LOGOUT
-- saves the running round and the finished ones of the last ten minutes; the first PLAYER_ENTERING_WORLD
-- brings them back (within 5 minutes, in a group) and clears the key. A running round goes on with its
-- time left and ends the raiders' windows through its old round id; one whose time ran out while loading
-- ends at once with its announcement; a reload of more than 5 minutes, or outside a group, starts afresh.
local VULO, KIM = "Vulo Sturmwind", "Kim Eisherz"
local LINK = "|cffa335ee|Hitem:32235::::::::70:::::|h[Cursed Vision of Sargeras]|h|r"

local function last(kind, sender)
    local out
    for _, m in ipairs(BUS.sent) do
        if m.kind == kind and (not sender or m.sender == sender) then out = m end
    end
    return out
end
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function status(name) return C(name, "return AmisiaRollWindow and AmisiaRollWindow.rows[1].status:GetText()") or "" end
local function serverRoll(who, v, lo, hi)
    for _, name in ipairs(CLIENTS) do
        C(name, ("STUB.fire('CHAT_MSG_SYSTEM', (RANDOM_ROLL_RESULT):format(%q, %d, %d, %d))"):format(who, v, lo, hi))
    end
end
local SETUP = [[STUB.item(32235, "Cursed Vision of Sargeras", 4)
    STUB.rankFlags = { [1] = { [22] = true }, [2] = { [22] = true } }
    STUB.officer = STUB.player == "Vulo Sturmwind"
    STUB.leader = false
    STUB.lootMethod, STUB.mlRaidID, STUB.playerRaidIndex = 2, 1, %d
    STUB.instance = { name = "Naxxramas", type = "raid", id = 533 }
    STUB.fire("GUILD_ROSTER_UPDATE")
    STUB.fire("PLAYER_LOGIN")]]
local function chatHas(name, part)
    return C(name, ([[for _, c in ipairs(STUB.chat) do if c.text:find(%q, 1, true) then return true end end
        for _, m in ipairs(STUB.messages or {}) do if tostring(m):find(%q, 1, true) then return true end end
        return false]]):format(part, part)) == true
end
-- a /reload of the lead: PLAYER_LOGOUT in the old client, a fresh one, and its first PLAYER_ENTERING_WORLD
-- after wait seconds (the director's clock runs for everyone)
local function reload(wait)
    C(VULO, "STUB.fire('PLAYER_LOGOUT')")
    BUS.reload(VULO)
    C(VULO, SETUP:format(1))
    if wait then BUS.tick(wait) end
    C(VULO, "STUB.fire('PLAYER_ENTERING_WORLD', false, true)")
    C(VULO, "STUB.fire('GROUP_ROSTER_UPDATE')")
end

BUS.setRaid({ VULO, KIM })
BUS.setGuild({ { name = VULO, rank = 1 }, { name = KIM, rank = 4 } })
for i, name in ipairs(CLIENTS) do
    C(name, SETUP:format(i) .. [[
    STUB.fire("PLAYER_ENTERING_WORLD", true, false)
    STUB.fire("GROUP_ROSTER_UPDATE")]])
end
BUS.tick(30)
assert(C(VULO, "NS.IsLootLead()") == true, "Vulo leads the loot")

---------------------------------------------------------------------------
-- a running round goes on after the reload, with its rolls and its round id
---------------------------------------------------------------------------
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
local wid = C(VULO, "return NS.CurrentRoll().wid")
BUS.tick(0.5)
serverRoll(KIM, 77, 1, 100)
BUS.tick(4)
reload()
assert(C(VULO, "return AmisiaDB.rollSave == nil"), "the saved round is read once")
assert(C(VULO, "local r = NS.CurrentRoll(); return r and not r.done and r.wid") == wid, "the round is back with its id")
assert(C(VULO, "local e = NS.CurrentRoll().rolls['Kim Eisherz']; return e and e.value == 77 and e.kind == 'MS'"), "the roll from before")
local left = C(VULO, "return NS.CurrentRoll().leftAt")
assert(left >= 14 and left <= 16, "time left: " .. tostring(left))
assert(chatHas(VULO, "nach dem Neuladen wiederhergestellt"), "the lead is told")
serverRoll(KIM, 99, 1, 100)
assert(C(VULO, "return NS.CurrentRoll().rolls['Kim Eisherz'].value") == 77, "a second roll still counts as a repeat")
BUS.tick(17)
assert(C(VULO, "local r = NS.LastRoll(); return r.done and r.winner") == KIM, "the round ends on its own")
local we = last("WE", VULO)
assert(we and has(we.text, wid) and has(we.text, KIM), we and we.text)
assert(has(status(KIM), "Gewinner: Kim Eisherz"), status(KIM))
assert(C(VULO, "return NS.RollKind(32235, 'Kim Eisherz')") == "MS")

---------------------------------------------------------------------------
-- a finished round comes back too: the award still knows MS, the roll frame opens
---------------------------------------------------------------------------
reload()
assert(C(VULO, "return NS.CurrentRoll() == nil or NS.CurrentRoll().done"), "nothing runs")
assert(C(VULO, "return NS.LastRoll() and NS.LastRoll().winner") == KIM, "the finished round is back")
assert(C(VULO, "return NS.RollKind(32235, 'Kim Eisherz')") == "MS")
BUS.tick(1.5)
assert(C(VULO, "return AmisiaRollFrame ~= nil and AmisiaRollFrame:IsShown()") == true, "the roll frame opens for the award")

---------------------------------------------------------------------------
-- the time ran out while loading: the round ends at once with its announcement
---------------------------------------------------------------------------
assert(C(VULO, ("return NS.StartRoll(%q, 10) == true"):format(LINK)))
wid = C(VULO, "return NS.CurrentRoll().wid")
BUS.tick(0.5)
serverRoll(KIM, 42, 1, 99)
C(VULO, "STUB.chat = {}")
reload(15)
assert(C(VULO, "local r = NS.LastRoll(); return r.done and r.wid == " .. ("%q"):format(wid) .. " and r.winner") == KIM)
assert(chatHas(VULO, "Stopp!"), "the end is announced")
BUS.tick(0.5)
we = last("WE", VULO)
assert(we and has(we.text, wid), "the raiders get the end")

---------------------------------------------------------------------------
-- more than 5 minutes, or outside a group: nothing comes back, the key is gone
---------------------------------------------------------------------------
assert(C(VULO, ("return NS.StartRoll(%q, 60) == true"):format(LINK)))
reload(301)
assert(C(VULO, "return NS.CurrentRoll() == nil and NS.LastRoll() == nil and AmisiaDB.rollSave == nil"), "too late")

assert(C(VULO, ("return NS.StartRoll(%q, 60) == true"):format(LINK)))
C(VULO, "STUB.fire('PLAYER_LOGOUT')")
assert(C(VULO, "local s = AmisiaDB.rollSave; return s and s.v == 1 and #s.rounds >= 1 and s.rounds[1].link ~= nil"), "saved on logout")
BUS.setRaid({})
BUS.reload(VULO)
C(VULO, SETUP:format(1))
C(VULO, "STUB.fire('PLAYER_ENTERING_WORLD', false, true)")
assert(C(VULO, "return NS.CurrentRoll() == nil and AmisiaDB.rollSave == nil"), "alone: nothing")

-- a damaged file is dropped without an error
BUS.setRaid({ VULO, KIM })
C(VULO, "AmisiaDB.rollSave = { v = 1, at = time(), rounds = { { item = 'x', link = 5 }, 'junk' } }")
BUS.reload(VULO)
C(VULO, SETUP:format(1))
C(VULO, "STUB.fire('PLAYER_ENTERING_WORLD', false, true)")
assert(C(VULO, "return NS.CurrentRoll() == nil and AmisiaDB.rollSave == nil"))
