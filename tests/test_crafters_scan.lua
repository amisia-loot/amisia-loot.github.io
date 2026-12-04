--[[clients Vulo_Sturmwind Kim_Eisherz]]
-- F-262 (D-174 Nachtrag): "Gilde abfragen". Both heard a sender today, so neither asks after the login. Kim's button
-- asks the guild at once (PH); Vulo answers by whisper. A second click within 30 minutes is refused and names the
-- minutes; after 30 minutes the button asks again and Vulo answers again (one answer per asker in 30 minutes).
-- Inside an instance the question waits and goes once Kim is out; sharing off refuses; /amisia hersteller fragen
-- does the same as the button.
local VULO, KIM = "Vulo Sturmwind", "Kim Eisherz"
local ME = { [VULO] = "a0010001", [KIM] = "c0030003" }
local function last(name) return C(name, "STUB.messages[#STUB.messages]") end

BUS.setGuild({ { name = VULO, rank = 1 }, { name = KIM, rank = 4 } })
BUS.guild = { VULO, KIM }
for _, name in ipairs(CLIENTS) do
    C(name, ([[dofile(ADDON_DIR .. "/../tests/prof_fixture.lua")
        STUB.instance = { name = "Durotar", type = "none", id = 0 }
        STUB.combat = false
        AmisiaDB.drops.me = %q
        STUB.fire("GUILD_ROSTER_UPDATE")]]):format(ME[name]))
end
local D = C(VULO, "NS.DropsToday()")
C(VULO, ([[AmisiaDB.prof = { chars = { ["Vulo Sturmwind"] = { [164] = { rank = 45, max = 150, day = %d, known = { [2663] = true } } } } }
    AmisiaDB.crafters = { v = 1, src = { ["fraktur"] = { at = %d } }, c = {} }
    NS.Fire("PROF_CHANGED")]]):format(D, D))
C(KIM, ([[AmisiaDB.crafters = { v = 1, src = { ["fraktur"] = { at = %d } }, c = {} }]]):format(D))

-- no question after the login: both heard someone today
for _, name in ipairs(CLIENTS) do C(name, "STUB.fire('PLAYER_LOGIN')") end
BUS.tick(130)
assert(BUS.count({ kind = "PH" }) == 0, "heard today: no login question")
assert(C(KIM, "NS.Crafters.ScanWait()") == 0, "the button is free")

---------------------------------------------------------------------------
-- the button asks at once; Vulo answers by whisper; Kim pulls Vulo's crafters
---------------------------------------------------------------------------
assert(C(KIM, "NS.Crafters.AskGuild()") == true)
assert(BUS.count({ kind = "PH", sender = KIM, chan = "GUILD" }) == 1, "asked at once")
assert(last(KIM):find("Gilde nach Rezepten gefragt", 1, true), last(KIM))
BUS.tick(70)
assert(BUS.count({ kind = "PV", chan = "WHISPER", sender = VULO, target = KIM }) == 1, "Vulo answers")
BUS.tick(200)
local v = C(KIM, "AmisiaDB.crafters.c['Vulo Sturmwind']")
assert(v and v.self == true and v.p[164].r == 45, "Vulo's recipes pulled")

---------------------------------------------------------------------------
-- a second click within 30 minutes is refused with the minutes left
---------------------------------------------------------------------------
local left = C(KIM, "NS.Crafters.ScanWait()")
assert(left > 1200 and left <= 1800, tostring(left))
local ok, why = C(KIM, "NS.Crafters.AskGuild()")
assert(ok == false and why == "wait", tostring(why))
assert(last(KIM):find("Gilde abfragen geht wieder in 26 Min.", 1, true), last(KIM))
assert(BUS.count({ kind = "PH", sender = KIM }) == 1, "nothing sent")

---------------------------------------------------------------------------
-- after 30 minutes: asked again, and Vulo answers again
---------------------------------------------------------------------------
BUS.tick(1620)
assert(C(KIM, "NS.Crafters.ScanWait()") == 0, "free again")
local t1 = C(VULO, "STUB.clock")
C(KIM, "NS.Dispatch('hersteller fragen')")
assert(BUS.count({ kind = "PH", sender = KIM }) == 2, "the command asks too")
BUS.tick(70)
assert(BUS.count({ kind = "PV", chan = "WHISPER", sender = VULO, target = KIM, from = t1 }) == 1, "answered again after 30 minutes")

---------------------------------------------------------------------------
-- inside an instance the question waits and goes once Kim is out
---------------------------------------------------------------------------
BUS.tick(1800)
C(KIM, "STUB.instance = { name = 'Höhlen des Wehklagens', type = 'party', id = 43 }; STUB.fire('PLAYER_ENTERING_WORLD')")
assert(C(KIM, "NS.Crafters.AskGuild()") == true)
assert(BUS.count({ kind = "PH", sender = KIM }) == 2, "nothing from inside")
local w, queued = C(KIM, "NS.Crafters.ScanWait()")
assert(w == 0 and queued == true, "waiting")
assert(last(KIM):find("sobald Amisia wieder senden darf", 1, true), last(KIM))
local ok2, why2 = C(KIM, "NS.Crafters.AskGuild()")
assert(ok2 == false and why2 == "queued")
BUS.tick(60)
assert(BUS.count({ kind = "PH", sender = KIM }) == 2, "still inside")
C(KIM, "STUB.instance = { name = 'Durotar', type = 'none', id = 0 }; STUB.fire('PLAYER_ENTERING_WORLD')")
BUS.tick(30)
assert(BUS.count({ kind = "PH", sender = KIM }) == 3, "out again: the question goes")
assert(select(2, C(KIM, "NS.Crafters.ScanWait()")) == false)

---------------------------------------------------------------------------
-- sharing off: refused
---------------------------------------------------------------------------
BUS.tick(1800)
C(KIM, "NS.Set('crafters.share', false)")
local ok3, why3 = C(KIM, "NS.Crafters.AskGuild()")
assert(ok3 == false and why3 == "off")
assert(BUS.count({ kind = "PH", sender = KIM }) == 3)
print("crafters scan ok")
