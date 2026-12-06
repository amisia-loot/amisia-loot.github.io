--[[clients Vulo_Sturmwind Kim_Eisherz Anna Pug]]
-- F-277: a guild member's gear (Gear/MemberGear.lua). Vulo asks Kim (AR by whisper), Kim answers with the blob AG:
-- the worn slots without the shirt, level, class, the time of that state; Vulo keeps it (AmisiaDB.memberGear) and
-- fires MEMBER_GEAR. Asked again with the same state: AT N. Sharing off: AT X. A stranger outside the guild gets
-- nothing; a blob nobody asked for is dropped; the fields are checked; the saved states survive a /reload, bad ones
-- go; a member without Amisia in the own group is read through the inspect.
local VULO, KIM, ANNA, PUG = "Vulo Sturmwind", "Kim Eisherz", "Anna", "Pug"

local function count(kind, sender, target)
    return BUS.count({ kind = kind, sender = sender, target = target })
end
local function events(name) return C(name, "return MG_EVENTS") or {} end
local function lastEvent(name)
    local e = events(name)
    return e[#e]
end

BUS.setRaid({})
BUS.setGuild({ { name = VULO, rank = 1 }, { name = KIM, rank = 4 }, { name = ANNA, rank = 4 } })
for _, name in ipairs(CLIENTS) do
    C(name, [[STUB.item(16921, "Halo of Transcendence", 4)
        STUB.item(16922, "Leggings of Transcendence", 4)
        STUB.item(19019, "Thunderfury", 5)
        STUB.item(45, "Shirt", 1)
        STUB.rankFlags = { [1] = { [22] = true } }
        STUB.level = 60
        STUB.officer = STUB.player == "Vulo Sturmwind"
        if STUB.player == "Pug" then STUB.inGuild = false end
        MG_EVENTS = {}
        NS.Listen("MEMBER_GEAR", function(name, status) MG_EVENTS[#MG_EVENTS + 1] = name .. ":" .. status end)
        STUB.fire("GUILD_ROSTER_UPDATE")
        STUB.fire("PLAYER_LOGIN")
        STUB.fire("PLAYER_ENTERING_WORLD")]])
end
C(KIM, [[STUB.worn[1] = "|cffa335ee|Hitem:16921:2588::::::::60:::::|h[Halo of Transcendence]|h|r"
    STUB.worn[4] = "|cffffffff|Hitem:45::::::::60:::::|h[Shirt]|h|r"
    STUB.worn[7] = "|cffa335ee|Hitem:16922::::::1201:777:60:::::|h[Leggings of Transcendence]|h|r"
    STUB.worn[16] = "|cffff8000|Hitem:19019:1900::::::::60:::::|h[Thunderfury]|h|r"]])
BUS.tick(90)
local MG = "NS.MemberGear"

-- the compact strings
assert(C(VULO, MG .. ".Compact('|cffa335ee|Hitem:16922::::::1201:777:60:::::|h[x]|h|r')") == "16922:0:1201:777")
assert(C(VULO, MG .. ".Compact('item:16921:2588')") == "16921:2588")
assert(C(VULO, MG .. ".Compact('item:16921')") == "16921")
assert(C(VULO, MG .. ".ItemString('16922:0:1201:777')") == "item:16922:0:::::1201:777")
assert(C(VULO, MG .. ".OkCompact('16922:0:-1201:777')") == true)
assert(C(VULO, MG .. ".OkCompact('16922:x')") == false and C(VULO, MG .. ".OkCompact('1:2:3:4:5')") == false)

---------------------------------------------------------------------------
-- Vulo asks Kim: the blob comes, the state is kept
---------------------------------------------------------------------------
assert(C(VULO, MG .. ".CanView('Kim Eisherz')") == true, "Kim has Amisia")
assert(C(VULO, MG .. ".CanView('Pug')") == false, "a stranger without anything")
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "asked")
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "wait", "while the AR awaits its answer")
BUS.tick(3)
assert(count("AR", VULO, KIM) == 1)
assert(lastEvent(VULO) == "Kim Eisherz:ok", tostring(lastEvent(VULO)))
local s = C(VULO, "return " .. MG .. ".Get('Kim Eisherz')")
assert(s and s.lvl > 0 and s.class and s.items[1] == "16921:2588" and s.items[7] == "16922:0:1201:777" and s.items[16] == "19019:1900", "the worn slots")
assert(s.items[4] == nil, "no shirt")
assert(C(VULO, "return AmisiaDB.memberGear.chars['Kim Eisherz'].at") == s.at)

-- within 30 s nothing goes again (the answer came: the saved state); afterwards the same state answers N
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "saved")
assert(count("AR", VULO, KIM) == 1, "no second AR")
BUS.tick(31)
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "asked")
BUS.tick(3)
assert(lastEvent(VULO) == "Kim Eisherz:same", tostring(lastEvent(VULO)))
assert(count("AT", KIM, VULO) == 1)

-- Kim changes a piece: a new state
C(KIM, [[STUB.worn[1] = "|cffa335ee|Hitem:16921::::::::60:::::|h[Halo of Transcendence]|h|r"
    STUB.fire("PLAYER_EQUIPMENT_CHANGED", 1)]])
BUS.tick(31)
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "asked")
BUS.tick(3)
assert(lastEvent(VULO) == "Kim Eisherz:ok")
assert(C(VULO, "return " .. MG .. ".Get('Kim Eisherz').items[1]") == "16921")

-- Kim levels up with the same gear: a new state, not "same"
C(KIM, "STUB.level = 59")
BUS.tick(31)
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "asked")
BUS.tick(3)
assert(lastEvent(VULO) == "Kim Eisherz:ok", "the level is part of the state: " .. tostring(lastEvent(VULO)))
assert(C(VULO, "return " .. MG .. ".Get('Kim Eisherz').lvl") == 59)

-- sharing off: X
C(KIM, "NS.Set('members.shareGear', false)")
BUS.tick(31)
C(VULO, MG .. ".Ask('Kim Eisherz', true)")
BUS.tick(3)
assert(lastEvent(VULO) == "Kim Eisherz:private", tostring(lastEvent(VULO)))
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "private", "asked again within 30 s: the answer that came")
C(KIM, "NS.Set('members.shareGear', true)")

---------------------------------------------------------------------------
-- trust: a stranger's AR gets nothing, an unasked or wrong blob is dropped
---------------------------------------------------------------------------
local before = count("BL", KIM)
C(PUG, "NS.CommSend('AR', { 'abcd', '-' }, 'WHISPER', 'Kim Eisherz', { anyone = true })")
BUS.tick(3)
assert(count("BL", KIM) == before and count("AT", KIM, PUG) == 0, "nothing for a stranger")
-- Anna sends a blob Vulo did not ask for
C(ANNA, [[NS.CommSendBlob("AG", "0000-00-02:1", { v = 1, at = time(), l = 60, c = "MAGE", s = "", i = { [1] = "16921" } }, "WHISPER", "Vulo Sturmwind")]])
BUS.tick(3)
assert(C(VULO, "return " .. MG .. ".Get('Anna')") == nil, "an unasked blob is dropped")
-- the shape: bad fields refuse the whole state
assert(C(VULO, MG .. ".Shape({ at = time(), l = 60, c = 'MAGE', i = { [1] = '16921' } }) ~= nil"))
assert(C(VULO, MG .. ".Shape({ at = time(), l = 61, c = 'MAGE', i = { [1] = '16921' } }) == nil"), "level 61")
assert(C(VULO, MG .. ".Shape({ at = time(), l = 60, c = 'OGRE', i = {} }) == nil"), "unknown class")
assert(C(VULO, MG .. ".Shape({ at = time(), l = 60, c = 'MAGE', i = { [4] = '45' } }) == nil"), "the shirt slot")
assert(C(VULO, MG .. ".Shape({ at = time(), l = 60, c = 'MAGE', i = { [1] = '|cff|Hitem:1|h' } }) == nil"), "a link")
assert(C(VULO, MG .. ".Shape({ at = time(), l = 60, c = 'MAGE', s = 'nonsense', i = {} }).spec == nil"), "an unknown spec is dropped")

---------------------------------------------------------------------------
-- no answer: an older Amisia ("old"); offline: the saved state
---------------------------------------------------------------------------
BUS.drop(function(m) return m.kind == "AR" end)
BUS.tick(31)
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "asked")
BUS.tick(11)
assert(lastEvent(VULO) == "Kim Eisherz:old", tostring(lastEvent(VULO)))
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', true)") == "old", "asked again within 30 s: no answer came")
BUS.drop(nil)
assert(C(VULO, "return " .. MG .. ".Ask('Kim Eisherz', false)") == "saved", "offline: what was seen")
assert(C(VULO, "return " .. MG .. ".Ask('Anna', false)") == "none")

---------------------------------------------------------------------------
-- the saved states survive a /reload; bad and old ones go
---------------------------------------------------------------------------
C(VULO, [[AmisiaDB.memberGear.chars["Bad One"] = { at = 5, seen = time(), lvl = 99, class = "MAGE", items = {} }
    AmisiaDB.memberGear.chars["Old One"] = { at = 5, seen = time() - 40 * 86400, lvl = 60, class = "MAGE", items = {} }
    AmisiaDB.memberGear.chars[5] = "junk"
    for i = 1, 151 do
        AmisiaDB.memberGear.chars["Fill" .. i] = { at = 5, seen = time() - 86400 + i, lvl = 60, class = "MAGE", items = {} }
    end]])
BUS.reload(VULO)
C(VULO, [[MG_EVENTS = {}
    NS.Listen("MEMBER_GEAR", function(name, status) MG_EVENTS[#MG_EVENTS + 1] = name .. ":" .. status end)]])
assert(C(VULO, "return " .. MG .. ".Get('Kim Eisherz').items[16]") == "19019:1900", "kept over the reload")
assert(C(VULO, "return AmisiaDB.memberGear.chars['Bad One'] == nil and AmisiaDB.memberGear.chars['Old One'] == nil and AmisiaDB.memberGear.chars[5] == nil"))
-- at most 150 at load: the oldest seen go (Kim and Fill3..Fill151 stay)
assert(C(VULO, "local n = 0 for _ in pairs(AmisiaDB.memberGear.chars) do n = n + 1 end return n") == 150, "the cap at load")
assert(C(VULO, "return AmisiaDB.memberGear.chars.Fill1 == nil and AmisiaDB.memberGear.chars.Fill2 == nil and AmisiaDB.memberGear.chars.Fill3 ~= nil"), "the oldest went")

---------------------------------------------------------------------------
-- a member without Amisia in the group: the inspect
---------------------------------------------------------------------------
C(VULO, [[local un = UnitName
    _G.UnitName = function(u) if u == "party1" then return "Fraktur" end return un(u) end
    STUB.unitGUIDs.party1 = "Player-1-77"
    _G.IsInRaid = function() return false end
    _G.CanInspect = function() return true end
    INSPECTED = {}
    _G.NotifyInspect = function(u) INSPECTED[#INSPECTED + 1] = u end
    local inv = GetInventoryItemLink
    _G.GetInventoryItemLink = function(u, slot)
        if u == "party1" then return slot == 1 and "|cffa335ee|Hitem:16921::::::::60:::::|h[Halo]|h|r" or nil end
        return inv(u, slot)
    end
    _G.UnitClass = function(u) if u == "party1" then return "Priester", "PRIEST" end return "Krieger", "WARRIOR" end
    MG_EVENTS = {}]])
assert(C(VULO, "return " .. MG .. ".CanView('Fraktur')") == true, "in the group")
assert(C(VULO, "return " .. MG .. ".Ask('Fraktur', true)") == "inspect")
assert(C(VULO, "return INSPECTED[1]") == "party1")
C(VULO, "STUB.fire('INSPECT_READY', 'Player-1-77')")
assert(lastEvent(VULO) == "Fraktur:inspect", tostring(lastEvent(VULO)))
local f = C(VULO, "return " .. MG .. ".Get('Fraktur')")
assert(f and f.live and f.class == "PRIEST" and f.items[1] == "16921")
assert(C(VULO, "return AmisiaDB.memberGear.chars['Fraktur'] == nil"), "an inspect is never saved")
BUS.tick(10)
assert(lastEvent(VULO) == "Fraktur:inspect", "no timeout after the answer: " .. tostring(lastEvent(VULO)))

-- no INSPECT_READY: after the inspect's wait "none" (nothing saved) ends the loading
C(VULO, [[local un2 = UnitName
    _G.UnitName = function(u) if u == "party2" then return "Stumm" end return un2(u) end
    STUB.unitGUIDs.party2 = "Player-1-78"
    MG_EVENTS = {}]])
assert(C(VULO, "return " .. MG .. ".Ask('Stumm', true)") == "inspect")
BUS.tick(3)
assert(lastEvent(VULO) == nil, "still waiting")
BUS.tick(4)
assert(lastEvent(VULO) == "Stumm:none", "the inspect timed out: " .. tostring(lastEvent(VULO)))
print("member gear ok")
