--[[clients Vulo_Sturmwind Fraktur Kim_Eisherz]]
-- The conflict bar names a field the keeper cleared: the keeper's award has no note any more, so
-- the keeper's sentence says "Notiz gelöscht", not just "geändert" (the keeper's state of a field
-- without a value is false, not nil).
local VULO, FRAK, KIM = "Vulo Sturmwind", "Fraktur", "Kim Eisherz"

local function S(name, code)
    local expr = loadstring("return " .. code) ~= nil
    return C(name, "local s = NS.Active(); " .. (expr and "return " or "") .. code)
end
local function settle() BUS.tick(8) end
local function officer(name, code)
    return C(name, [[NS.ShowPage("awards"); NS.Refresh()
        local f = NS.PageFrame("awards"); local O = f.officer; local s = NS.Active()
        ]] .. code)
end

BUS.setRaid({ VULO, FRAK, KIM })
BUS.setGuild({ { name = VULO, rank = 1 }, { name = FRAK, rank = 2 }, { name = KIM, rank = 4 } })
for i, name in ipairs(CLIENTS) do
    C(name, ([[STUB.rankFlags = { [1] = { [22] = true }, [2] = { [22] = true } }
        STUB.officer = STUB.player ~= "Kim Eisherz"
        STUB.leader = false
        STUB.lootMethod, STUB.mlRaidID, STUB.playerRaidIndex = 2, 1, %d
        STUB.item(32235, "Fluchsicht des Sargeras", 4)
        STUB.fire("GUILD_ROSTER_UPDATE")
        STUB.fire("PLAYER_LOGIN")
        STUB.fire("GROUP_ROSTER_UPDATE")]]):format(i))
end
BUS.tick(30)
assert(C(VULO, "NS.SyncIsKeeper()") == true)

local a1 = S(VULO, "NS.AddAwardTo(s, { name = 'Kim Eisherz', item = 32235, kind = 'MS', src = 'Ragnaros', t = time(), note = 'Tausch' }).id")
settle()
assert(S(FRAK, "NS.FindAward(s, '" .. a1 .. "').note") == "Tausch", "Fraktur has the note")
-- the keeper clears the note, Fraktur writes another one at the same time
S(VULO, "NS.EditAward(s, '" .. a1 .. "', { note = '' })")
assert(S(VULO, "NS.FindAward(s, '" .. a1 .. "').note") == nil, "the keeper's award has no note")
S(FRAK, "NS.EditAward(s, '" .. a1 .. "', { note = 'Für den Tank' })")
settle()
assert(S(FRAK, "#s.sync.conflicts") == 1, "one conflict")
local bar = officer(FRAK, [[local B = O.conflict
    return { shown = B:IsShown(), text = B.text:GetText(), mine = B.mine:GetText(), tip = B.tip }]])
assert(bar.shown, "the bar is there")
assert(bar.text == "Konflikt: Vulo Sturmwind hat diese Vergabe zuerst geändert: Notiz gelöscht.", bar.text)
assert(bar.mine == 'Deine Änderung: Notiz "Für den Tank".', bar.mine)
assert(bar.tip[1] == "Konflikt: Vulo Sturmwind hat diese Vergabe zuerst geändert: Notiz gelöscht.", tostring(bar.tip[1]))
