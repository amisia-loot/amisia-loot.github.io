-- D-197 (F-232): an own character's cooldown entry knows its GUID and its last reading (seen). Another GUID
-- under the same name (a new character) starts the entry afresh and drops its switched-off alerts; the load check
-- drops an entry not read for 30 days whose lines are all ready (an entry of an older version without seen ages
-- from now on), never the played character, and keeps the 50 newest by seen, not the first by name.
local PC = NS.ProfCooldowns
dofile(ADDON_DIR .. "/../tests/prof_fixture.lua")
STUB.player = "Vulo Sturmwind"
_G.GetRealmName = function() return "Kargath" end
STUB.instance = { name = "Durotar", type = "none", id = 0 }
NS.PROF_COOLDOWNS = { [3321] = "310:47", [2330] = "0:95" }
local CD = {}
local playerSpells = { [2330] = true }
_G.C_Spell.GetSpellCooldown = function(id)
    local c = CD[id]
    if not c then return { startTime = 0, duration = 0, isEnabled = true, modRate = 1 } end
    return { startTime = c[1], duration = c[2], isEnabled = true, modRate = 1 }
end
_G.IsPlayerSpell = function(id) return playerSpells[id] == true end
STUB.unitGUIDs.player = "Player-1-0000AAAA"

---------------------------------------------------------------------------
-- reading: guid and seen stored
---------------------------------------------------------------------------
AmisiaDB.prof = { chars = {} }
CD[2330] = { STUB.clock - 3600, 95 * 3600 }
PC.ReadOwn()
local e = AmisiaDB.prof.cd["Vulo Sturmwind"]
assert(e and e.guid == "Player-1-0000AAAA" and e.seen == time() and e[2330], "guid and seen kept")

---------------------------------------------------------------------------
-- another GUID under the same name: the old lines and switched-off alerts go
---------------------------------------------------------------------------
AmisiaDB.prof.cd["Vulo Sturmwind"] = { realm = "Kargath", faction = "A", guid = "Player-1-0000AAAA", seen = time() - 86400,
    [3321] = time() - 10 }
AmisiaDB.prof.cdMute = { ["Vulo Sturmwind|c310"] = true, ["Kim Zweit|s2330"] = true }
STUB.unitGUIDs.player = "Player-1-0000BBBB"
assert(PC.ReadOwn() == true, "a change")
e = AmisiaDB.prof.cd["Vulo Sturmwind"]
assert(e.guid == "Player-1-0000BBBB" and e[3321] == nil and e[2330] and e.realm == "Kargath", "a fresh entry")
assert(AmisiaDB.prof.cdMute["Vulo Sturmwind|c310"] == nil and AmisiaDB.prof.cdMute["Kim Zweit|s2330"], "its alerts back on")
-- no GUID from the client: the stored one stays, nothing starts afresh
STUB.unitGUIDs.player = false
PC.ReadOwn()
assert(AmisiaDB.prof.cd["Vulo Sturmwind"].guid == "Player-1-0000BBBB" and AmisiaDB.prof.cd["Vulo Sturmwind"][2330])

---------------------------------------------------------------------------
-- the load check: 30 days and all ready, older entries without seen, the played character, the cap by seen
---------------------------------------------------------------------------
local now = time()
local day = 86400
local db = { prof = { cd = {
    ["Vulo Sturmwind"] = { realm = "Kargath", seen = now - 90 * day, [2330] = now - 80 * day },  -- played: stays
    ["Alt Geloescht"] = { realm = "Kargath", seen = now - 31 * day, guid = "Player-1-0000CCCC", [2330] = now - 20 * day },
    ["Alt Wartend"] = { realm = "Kargath", seen = now - 31 * day, [3321] = now + 3600 },     -- a line not ready: stays
    ["Jung Bereit"] = { realm = "Kargath", seen = now - 29 * day, [2330] = now - 20 * day },
    ["Ohne Seen"] = { realm = "Kargath", [2330] = now - 200 * day },
    ["Zukunft Seen"] = { realm = "Kargath", seen = now + 5 * day, guid = "bad guid", [2330] = now },
}, cdMute = { ["Alt Geloescht|s2330"] = true } } }
NS.ProfCooldownsLoaded(db)
local cd = db.prof.cd
assert(cd["Vulo Sturmwind"], "the played character is never aged out")
assert(cd["Alt Geloescht"] == nil and db.prof.cdMute["Alt Geloescht|s2330"] == nil, "30 days, all ready: gone")
assert(cd["Alt Wartend"] and cd["Jung Bereit"], "a line not ready, or read within 30 days: kept")
assert(cd["Ohne Seen"] and cd["Ohne Seen"].seen == now, "an older entry ages from now on")
assert(cd["Zukunft Seen"].seen == now and cd["Zukunft Seen"].guid == nil, "no seen from the future, a bad guid dropped")
-- 30 days later the older entry goes too
STUB.now = STUB.now + 31 * day
NS.ProfCooldownsLoaded(db)
assert(db.prof.cd["Ohne Seen"] == nil, "aged out after 30 days")
STUB.now = STUB.now - 31 * day

-- the cap: the 50 newest by seen, not the first by name
now = time()
local many = { prof = { cd = {} } }
for i = 1, 55 do
    -- "A..." names sort first but are the oldest
    local name = (i <= 5 and "Aaa Alt" or "Zzz Neu") .. string.char(97 + i % 26) .. string.char(97 + math.floor(i / 26))
    many.prof.cd[name] = { realm = "Kargath", seen = now - (i <= 5 and 10 * day or i), [3321] = now + 3600 }
end
NS.ProfCooldownsLoaded(many)
local n, oldLeft = 0, 0
for name in pairs(many.prof.cd) do
    n = n + 1
    if name:sub(1, 7) == "Aaa Alt" then oldLeft = oldLeft + 1 end
end
assert(n == 50 and oldLeft == 0, "50 newest kept: " .. n .. ", old " .. oldLeft)
