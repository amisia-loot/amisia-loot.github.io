--[[clients Vulo_Sturmwind Kim_Eisherz Fraktur Anna]]
-- F-274: one round for several copies of an item (Rolls.lua, RollWindow.lua). The copies come from the open loot
-- window (2-5); the announcement says "(2x)", the result names every winner, a group of equal standing that does
-- not fit the places left ties for them and its tie-break is for those places; WS carries the copies (field 10),
-- WE the further winners (field 5); the award dialog offers the first winner who has no copy yet.
-- F-273, part C: the lead's roll frame says what still lies in the loot window.
local VULO, KIM, FRAK, ANNA = "Vulo Sturmwind", "Kim Eisherz", "Fraktur", "Anna"
local LINK = "|cffa335ee|Hitem:32235::::::::70:::::|h[Cursed Vision of Sargeras]|h|r"
local OTHER = "|cffa335ee|Hitem:30000::::::::70:::::|h[Brustplatte]|h|r"

local function last(kind, sender)
    local out
    for _, m in ipairs(BUS.sent) do
        if m.kind == kind and (not sender or m.sender == sender) then out = m end
    end
    return out
end
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function status(name) return C(name, "return AmisiaRollWindow and AmisiaRollWindow.rows[1].status:GetText()") or "" end
local function rowName(name) return C(name, "return AmisiaRollWindow and AmisiaRollWindow.rows[1].name:GetText()") or "" end
local function serverRoll(who, v, lo, hi)
    for _, name in ipairs(CLIENTS) do
        C(name, ("STUB.fire('CHAT_MSG_SYSTEM', (RANDOM_ROLL_RESULT):format(%q, %d, %d, %d))"):format(who, v, lo, hi))
    end
end
local function chatHas(part)
    return C(VULO, ("for _, c in ipairs(STUB.chat) do if c.text:find(%q, 1, true) then return c.text end end"):format(part))
end

BUS.setRaid({ VULO, KIM, FRAK, ANNA })
BUS.setGuild({ { name = VULO, rank = 1 }, { name = KIM, rank = 4 }, { name = FRAK, rank = 4 }, { name = ANNA, rank = 4 } })
for i, name in ipairs(CLIENTS) do
    C(name, ([[STUB.item(32235, "Cursed Vision of Sargeras", 4)
        STUB.item(30000, "Brustplatte", 4)
        STUB.rankFlags = { [1] = { [22] = true } }
        STUB.officer = STUB.player == "Vulo Sturmwind"
        STUB.lootMethod, STUB.mlRaidID, STUB.playerRaidIndex = 2, 1, %d
        STUB.instance = { name = "Naxxramas", type = "raid", id = 533 }
        RandomRoll = function() end
        STUB.fire("GUILD_ROSTER_UPDATE")
        STUB.fire("PLAYER_LOGIN")
        STUB.fire("PLAYER_ENTERING_WORLD")
        STUB.fire("GROUP_ROSTER_UPDATE")]]):format(i))
end
BUS.tick(30)
assert(C(VULO, "NS.IsLootLead()") == true)

-- two copies and another item in the loot window, one grey below the threshold
C(VULO, ([[STUB.loot = { { link = %q, quality = 4 }, { link = %q, quality = 4 }, { link = %q, quality = 4 },
    { link = "|cff9d9d9d|Hitem:3300::::::::70:::::|h[Hasenpfote]|h|r", quality = 0 } }
    STUB.fire("LOOT_OPENED")]]):format(LINK, OTHER, LINK))
assert(C(VULO, "return NS.LootWindowCount(32235)") == 2 and C(VULO, "return NS.LootWindowCount(30000)") == 1)
assert(C(VULO, "return NS.LootWindowCount()") == 3, "three items at or above the threshold")

---------------------------------------------------------------------------
-- the round: "(2x)", two winners, WS with the copies, WE with the second winner
---------------------------------------------------------------------------
C(VULO, "STUB.chat = {}")
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
assert(C(VULO, "return NS.CurrentRoll().copies") == 2)
assert(has(chatHas("Roll auf"), "[Cursed Vision of Sargeras]|h|r (2x)"), tostring(chatHas("Roll auf")))
BUS.tick(0.5)
local ws = last("WS", VULO)
assert(ws and ws.text:match("\t2$"), ws and ws.text)
assert(has(rowName(KIM), "(2x)"), rowName(KIM))
C(VULO, "NS.ShowRollFrame()")
assert(C(VULO, "return AmisiaRollFrame.lockHint:GetText():find('Im Lootfenster: noch 3 Items', 1, true) ~= nil"), C(VULO, "return AmisiaRollFrame.lockHint:GetText()"))
serverRoll(KIM, 95, 1, 100); serverRoll(FRAK, 88, 1, 100); serverRoll(ANNA, 99, 1, 99)
C(VULO, "NS.StopRoll()")
BUS.tick(0.5)
assert(C(VULO, "local r = NS.LastRoll(); return #r.winners == 2 and r.winners[1] == 'Kim Eisherz' and r.winners[2] == 'Fraktur' and r.tie == nil"))
assert(has(chatHas("Gewinner:"), "Gewinner: Kim Eisherz (95, MS), Fraktur (88, MS)."), tostring(chatHas("Gewinner:")))
local we = last("WE", VULO)
assert(we and we.text:match("\tFraktur$"), we and we.text)
assert(has(status(FRAK), "Gewinner: Kim Eisherz (95, MS), Fraktur"), status(FRAK))
assert(C(VULO, "return NS.RollIsWinner(NS.LastRoll(), 'Fraktur') and NS.RollIsWinner(NS.LastRoll(), 'Kim Eisherz')"))
-- the roll frame marks both and pins both buttons
local marks = C(VULO, [[NS.ShowRollFrame(); local out = {}
    for _, k in ipairs(NS.RollFrame.rows) do if k.who then out[k.who] = k.why:GetText() end end
    return out]])
assert(has(marks[KIM], "Gewinner") and has(marks[FRAK], "Gewinner") and not has(marks[ANNA], "Gewinner"))
-- the award dialog offers Kim, after Kim got a copy Fraktur
assert(C(VULO, "return NS.RollNextWinner(NS.LastRoll())") == KIM)
C(VULO, [[local s = NS.Active and NS.Active()
    if not s then NS.StartRecording() s = NS.Active() end
    s.awards = s.awards or {}
    s.awards[#s.awards + 1] = { name = "Kim Eisherz", item = 32235, t = time() + 1 }]])
assert(C(VULO, "return NS.RollNextWinner(NS.LastRoll())") == FRAK)
BUS.tick(6)

---------------------------------------------------------------------------
-- a tie for the last place: the sure winner stays, the tie-break is for one place
---------------------------------------------------------------------------
C(VULO, "STUB.chat = {}")
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
serverRoll(KIM, 95, 1, 100); serverRoll(FRAK, 80, 1, 100); serverRoll(ANNA, 80, 1, 100)
C(VULO, "NS.StopRoll()")
BUS.tick(0.5)
assert(C(VULO, "local r = NS.LastRoll(); return r.winner == 'Kim Eisherz' and #r.tie == 2 and r.tiePlaces == 1"))
local line = chatHas("Gewinner:")
assert(has(line, "Gewinner: Kim Eisherz (95, MS). Gleichstand um 1 Platz: Fraktur und Anna (80, MS)."), tostring(line))
we = last("WE", VULO)
assert(we and has(we.text, "Kim Eisherz") and not we.text:match("\tT$"), "the sure winner goes out, not a tie: " .. (we and we.text or ""))
assert(C(VULO, "return NS.RerollTie() == true"))
assert(C(VULO, "local r = NS.CurrentRoll(); return r.copies == nil and r.only ~= nil"), "one place: a plain tie-break")
serverRoll(ANNA, 50, 1, 100); serverRoll(FRAK, 20, 1, 100)
C(VULO, "NS.StopRoll()")
assert(C(VULO, "return NS.LastRoll().winner") == ANNA)
BUS.tick(6)

-- three equal for two places: they tie for both
C(VULO, "STUB.chat = {}")
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
serverRoll(KIM, 70, 1, 100); serverRoll(FRAK, 70, 1, 100); serverRoll(ANNA, 70, 1, 100)
C(VULO, "NS.StopRoll()")
assert(C(VULO, "local r = NS.LastRoll(); return r.winner == nil and #r.tie == 3 and r.tiePlaces == 2"))
assert(has(chatHas("Gleichstand"), "Gleichstand um 2 Plätze"), tostring(chatHas("Gleichstand")))
assert(C(VULO, "return NS.RerollTie() == true"))
assert(C(VULO, "return NS.CurrentRoll().copies") == 2)
assert(chatHas("Stechen um 2 Plätze"), "the tie-break says its places")
serverRoll(KIM, 10, 1, 100); serverRoll(FRAK, 60, 1, 100); serverRoll(ANNA, 30, 1, 100)
C(VULO, "NS.StopRoll()")
assert(C(VULO, "local r = NS.LastRoll(); return r.winners[1] == 'Fraktur' and r.winners[2] == 'Anna'"))
BUS.tick(6)

---------------------------------------------------------------------------
-- one copy, a shut loot window, a forged count: as before
---------------------------------------------------------------------------
C(VULO, "STUB.fire('LOOT_CLOSED'); STUB.loot = {}")
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(OTHER)))
assert(C(VULO, "return NS.CurrentRoll().copies") == nil)
BUS.tick(0.5)
assert(not last("WS", VULO).text:match("\t%d$"), "no copies field")
C(VULO, "NS.StopRoll()")
BUS.tick(6)
assert(C(VULO, "return AmisiaRollFrame.lockHint:GetText():find('Im Lootfenster', 1, true) == nil"), "a shut window says nothing")
-- a WS with 9 copies is refused by every client
C(VULO, "NS.CommSend('WS', { 'abcd', 'item:32235', '20', 'R', '-', '-', '-', '-', '-', '9' }, 'RAID')")
BUS.tick(0.5)
assert(not has(rowName(KIM), "9x"))
