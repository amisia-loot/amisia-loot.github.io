--[[clients Vulo_Sturmwind Fraktur Kim_Eisherz Pug]]
-- Full bags in a roll round (RollWindow.lua, F-247): a raider whose general bags have no free slot whispers WF
-- to the loot lead when the round starts; the lead's tally names him ("Taschen voll: ..."), and when he wins, the
-- lead's chat says to have him make room first. A raider with room, a guest and a WF for another round count
-- nothing; the lead's own full bags show without a message; a profession bag does not count as room.
local VULO, FRAK, KIM, PUG = "Vulo Sturmwind", "Fraktur", "Kim Eisherz", "Pug"
local LINK = "|cffa335ee|Hitem:32235::::::::70:::::|h[Cursed Vision of Sargeras]|h|r"

local function sentBy(kind, sender)
    local out = {}
    for _, m in ipairs(BUS.sent) do
        if m.kind == kind and m.sender == sender then out[#out + 1] = m end
    end
    return out
end
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function tally() return C(VULO, "return NS.RollWindowTally(NS.CurrentRoll())") or "" end
local function warned()
    return C(VULO, [[for _, m in ipairs(STUB.messages) do
        if m:find("volle Taschen", 1, true) then return m end
    end]])
end
local function serverRoll(who, v, lo, hi)
    for _, name in ipairs(CLIENTS) do
        C(name, ("STUB.fire('CHAT_MSG_SYSTEM', (RANDOM_ROLL_RESULT):format(%q, %d, %d, %d))"):format(who, v, lo, hi))
    end
end

BUS.setRaid({ VULO, FRAK, KIM, PUG })
BUS.setGuild({ { name = VULO, rank = 1 }, { name = FRAK, rank = 2 }, { name = KIM, rank = 4 } })
for i, name in ipairs(CLIENTS) do
    C(name, ([[STUB.item(32235, "Cursed Vision of Sargeras", 4)
        STUB.rankFlags = { [1] = { [22] = true }, [2] = { [22] = true } }
        STUB.officer = STUB.player == "Vulo Sturmwind" or STUB.player == "Fraktur"
        STUB.lootMethod, STUB.mlRaidID, STUB.playerRaidIndex = 2, 1, %d
        STUB.instance = { name = "Naxxramas", type = "raid", id = 533 }
        if STUB.player == "Pug" then STUB.inGuild = false end
        STUB.bags[0] = { 6948, 6948 }
        STUB.bags[1] = { 6948 }
        RandomRoll = function() end
        STUB.fire("GUILD_ROSTER_UPDATE")
        STUB.fire("PLAYER_LOGIN")
        STUB.fire("PLAYER_ENTERING_WORLD")
        STUB.fire("GROUP_ROSTER_UPDATE")]]):format(i))
end
BUS.tick(30)
assert(C(VULO, "NS.IsLootLead()") == true)
-- Kim: no free slot in the backpack and bag 1; Fraktur: room in bag 1
C(KIM, "STUB.freeSlots = { [0] = 0, [1] = 0 }")
C(FRAK, "STUB.freeSlots = { [0] = 0, [1] = 2 }")

---------------------------------------------------------------------------
-- the round: Kim tells the lead, Fraktur does not
---------------------------------------------------------------------------
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
local wid = C(VULO, "return NS.CurrentRoll().wid")
BUS.tick(0.5)
local wf = sentBy("WF", KIM)
assert(#wf == 1 and wf[1].chan == "WHISPER" and wf[1].target == VULO and wf[1].text == "1WF\t" .. wid, wf[1] and wf[1].text)
assert(#sentBy("WF", FRAK) == 0, "room in the bags: nothing sent")
assert(has(tally(), "Taschen voll: Kim Eisherz") and not has(tally(), "Fraktur"), tally())
assert(C(VULO, "NS.ShowRollFrame(); return AmisiaRollFrame.lockHint:GetText():find('Taschen voll: Kim Eisherz', 1, true) ~= nil"),
    "the lead's roll window shows it")
-- a guest, and a WF for another round, count nothing
C(PUG, ("NS.CommSend('WF', { %q }, 'WHISPER', 'Vulo Sturmwind')"):format(wid))
C(FRAK, "NS.CommSend('WF', { 'ffff' }, 'WHISPER', 'Vulo Sturmwind')")
BUS.tick(3)
assert(not has(tally(), "Pug") and not has(tally(), "Fraktur"), tally())

-- Kim wins: the lead's chat says to make room first
serverRoll(KIM, 77, 1, 100)
serverRoll(FRAK, 50, 1, 100)
C(VULO, "NS.StopRoll()")
BUS.tick(0.5)
assert(has(warned(), "Kim Eisherz hatte bei Rundenbeginn volle Taschen"), tostring(warned()))
-- F-273: the lead's roll frame marks Kim's row "voll" (red), its tooltip says why, and "Vergeben" warns
C(VULO, "NS.ShowRollFrame()")
local marks = C(VULO, [[local out = {}
    for _, k in ipairs(NS.RollFrame.rows) do
        if k.who and k:IsShown() then out[k.who] = k.hand:GetText() end
    end
    return out]])
assert(has(marks[KIM], "voll") and has(marks[KIM], "|cff"), tostring(marks[KIM]))
assert(marks[FRAK] == "", "room: no mark " .. tostring(marks[FRAK]))
local popups = C(VULO, [[local out = {}
    for _, k in ipairs(NS.RollFrame.rows) do
        if k.who and k:IsShown() then
            STUB.popup = nil
            k.award:Click()
            out[k.who] = STUB.popup and STUB.popup.which
        end
    end
    return out]])
assert(popups[KIM] == "AMISIA_GIVE_FULL" and popups[FRAK] == "AMISIA_GIVE", tostring(popups[KIM]) .. " " .. tostring(popups[FRAK]))
assert(C(VULO, "return StaticPopupDialogs.AMISIA_GIVE_FULL.text:find('Volle Taschen', 1, true) ~= nil"))
BUS.tick(6)

---------------------------------------------------------------------------
-- room again: no WF, no warning; a profession bag is no room; the lead's own bags
---------------------------------------------------------------------------
C(VULO, "STUB.messages = {}")
C(KIM, "STUB.freeSlots = { [0] = 0, [1] = 1 }")
C(FRAK, [[STUB.freeSlots = { [0] = 0, [1] = 0, [2] = 5 }
    STUB.bags[2] = { 6948 }
    local free = C_Container.GetContainerNumFreeSlots
    C_Container.GetContainerNumFreeSlots = function(bag)
        if bag == 2 then return 5, 8 end   -- a herb bag: its own kind only
        return free(bag)
    end]])
C(VULO, "STUB.freeSlots = { [0] = 0, [1] = 0 }")
local before, fbefore = #sentBy("WF", KIM), #sentBy("WF", FRAK)
BUS.tick(2)
assert(C(VULO, ("return NS.StartRoll(%q, 20) == true"):format(LINK)))
BUS.tick(0.5)
assert(#sentBy("WF", KIM) == before, "room: nothing sent")
assert(#sentBy("WF", FRAK) == fbefore + 1, "a herb bag's free slots are no room")
assert(#sentBy("WF", VULO) == 0, "the lead sends nothing to itself")
assert(has(tally(), "Taschen voll: Fraktur, Vulo Sturmwind") and not has(tally(), "Kim"), tally())
serverRoll(KIM, 88, 1, 100)
C(VULO, "NS.StopRoll()")
BUS.tick(0.5)
assert(warned() == nil, "a winner with room: no warning")
print("roll window full bags ok")
