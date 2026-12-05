-- The departure times of the zeppelins and ships (F-267, D-200, Gear/TransportTimes.lua): the next departure and
-- arrival over the period's edge, "liegt an", unknown, uncertain after the weekly reset; the measurement from
-- stubbed places (departure, arrival, walking on deck, a loading screen, a teleport off the ship, a tower with two
-- routes); a full round gives the period, the departure at B and both dwell times; by hand; the own phase beats a
-- heard one; ZA's checks, the throttle, nothing passed on, the answer to ZQ dropped after a heard ZA; the saved
-- state checked; the messages through the comm layer from a member of the guild only.
local Map, TT = NS.Map, NS.Transport
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function near(a, b) return math.abs(a - b) < 1e-6 end

---------------------------------------------------------------------------
-- data: Ratchet and Booty Bay (RB), the towers of Orgrimmar, Grom'gol and Undercity (OG, OU, UG), a half route
---------------------------------------------------------------------------
STUB.class, STUB.level, STUB.faction = "WARRIOR", 30, "Horde"
STUB.instance = { type = "none", name = "Kalimdor", id = 1 }
STUB.maps[1413] = { name = "Brachland", parent = 1414, mapType = 3, world = { 1, 0, 0, 1000, 1000 } }
STUB.maps[1411] = { name = "Durotar", parent = 1414, mapType = 3, world = { 1, 2000, 0, 1000, 1000 } }
STUB.maps[1434] = { name = "Schlingendorntal", parent = 1415, mapType = 3, world = { 0, 0, 0, 1000, 1000 } }
STUB.maps[1420] = { name = "Tirisfal", parent = 1415, mapType = 3, world = { 0, 3000, 0, 1000, 1000 } }
STUB.maps[1437] = { name = "Sumpfland", parent = 1415, mapType = 3, world = { 0, 6000, 0, 1000, 1000 } }
STUB.maps[1414] = { name = "Kalimdor", parent = 947, mapType = 2 }
STUB.maps[1415] = { name = "Östliche Königreiche", parent = 947, mapType = 2 }
STUB.areas[35], STUB.areas[392], STUB.areas[1637], STUB.areas[117], STUB.areas[1497] =
    "Beutebucht", "Ratschet", "Orgrimmar", "Grom'gol", "Unterstadt"
NS.MAP = { game = "forever", built = "t-transport", G = {}, P = {}, E = {}, F = {}, T = {
    { 1413, 6000, 4000, "S", "N", { { 35, "Booty Bay", "RB", "A" } } },
    { 1434, 2600, 7300, "S", "N", { { 392, "Ratchet", "RB", "B" } } },
    { 1411, 5000, 1000, "Z", "H", { { 117, "Grom'gol Base Camp", "OG", "A" }, { 1497, "Undercity", "OU", "A" } } },
    { 1434, 3100, 3000, "Z", "H", { { 1637, "Orgrimmar", "OG", "B" }, { 1497, "Undercity", "UG", "B" } } },
    { 1420, 6000, 6000, "Z", "H", { { 117, "Grom'gol Base Camp", "UG", "A" }, { 1637, "Orgrimmar", "OU", "B" } } },
    { 1437, 500, 6300, "S", "A", { { 513, "Theramore Isle", "MT", "A" } } },
}, R = { OG = { 3000, 1500, 300, 200 }, UG = { 2400, false, false, false } } }
Map._reset()
Map._resetPlaces()
TT._reset()
AmisiaDB.transports = nil
NS.TransportsLoaded(AmisiaDB)
local store = AmisiaDB.transports
local REALM = GetNormalizedRealmName()

assert(NS.Get("map.transportTimes") == true and NS.Get("map.transportWindow") == true and NS.Get("map.transportShare") == true,
    "the three switches on by default")
local R = TT.Routes()
assert(R.RB and R.OG and R.OU and R.UG and not R.MT, "routes with both ends only")
assert(TT.PlaceName("RB", "A") == "Ratschet" and TT.PlaceName("RB", "B") == "Beutebucht" and TT.PlaceName("OG", "B") == "Grom'gol")

---------------------------------------------------------------------------
-- the phase math (OG: period 300 s, B leaves 150 s after A, A lies 30 s, B 20 s)
---------------------------------------------------------------------------
local NOW = math.floor(STUB.now * 10)
assert(not TT.State("OG", "A", NOW).known, "no phase: unknown")
store.realms[REALM] = { OG = { ph = NOW - 100, t = NOW - 100, how = "r" } }
local st = TT.State("OG", "A", NOW)
assert(st.known and st.kind == "arrive" and near(st.secs, 260), "A: leaves in 290 s, so arrives in 260 s: " .. tostring(st.secs))
st = TT.State("OG", "B", NOW)
assert(st.kind == "arrive" and near(st.secs, 120), "B: leaves 150 s after A, arrives 20 s before")
st = TT.State("OG", "A", NOW + 2850)
assert(st.kind == "dock" and near(st.secs, 5), "lies at A: 5 s to the departure")
local text, c = TT.TimeText(st)
assert(text == "legt ab 0:05" and c[2] > c[1], "green: " .. text)
st = TT.State("OG", "A", NOW + 2900 + 3000 * 4 + 1)
assert(st.kind == "arrive" and near(st.secs, 269.9), "over the period's edge, rounds later: " .. st.secs)
text, c = TT.TimeText(st)
assert(text == "4:30" and c[1] == 1 and c[2] == 1, "white, to the arrival: " .. text)
-- uncertain: measured before the last weekly reset (3 days to the next: the last one 4 days ago)
STUB.weekReset = 3 * 86400
store.realms[REALM].OG.t = NOW - 5 * 864000
st = TT.State("OG", "A", NOW)
assert(st.known and st.uncertain, "before the reset")
text, c = TT.TimeText(st)
assert(text:sub(1, 1) == "~" and c[1] == c[2] and c[2] == c[3], "grey with ~: " .. text)
store.realms[REALM].OG.t = NOW - 8 * 864000
assert(not TT.State("OG", "A", NOW).known, "older than 7 days: none")
STUB.weekReset = nil
-- a period without the departure at B: B unknown from a phase at A; no dwell: to the departure, white
store.realms[REALM].UG = { ph = NOW - 100, t = NOW - 100, how = "h" }
st = TT.State("UG", "A", NOW)
assert(st.kind == "depart" and near(st.secs, 230), "no dwell: to the departure")
assert(TT.TimeText(st) == "legt ab 3:50")
assert(not TT.State("UG", "B", NOW).known, "no departure at B known")
assert(TT.TimeText(TT.State("UG", "B", NOW)) == "?")
store.realms[REALM] = nil

-- the dock's lines for the tooltip and the window
local docks = Map.Places().docks
local org
for _, d in ipairs(docks) do if d.to[1].route == "OG" and d.to[1].side == "A" then org = d end end
store.realms[REALM] = { OG = { ph = NOW - 100, t = NOW - 1200, how = "g", from = "Kim" } }
local rows, note = Map.DockTimes(org, NOW)
assert(rows[1][1] == "Zeppelin nach Grom'gol" and rows[1][2] == "4:20" and rows[2][1] == "Zeppelin nach Unterstadt" and rows[2][2] == "?",
    rows[1][2] .. " " .. rows[2][2])
assert(note == "Von Kim gemessen, vor 2 Min.", note)
store.realms[REALM] = nil
rows, note = Map.DockTimes(org, NOW)
assert(rows[1][2] == "?" and has(note, "Noch nicht gemessen"), note)
assert(TT.Age(30) == "30 s" and TT.Age(1200) == "20 Min." and TT.Age(7200) == "2 Std." and TT.Age(3 * 86400) == "3 Tg.")

---------------------------------------------------------------------------
-- the measurement on board: one full round Ratchet -> Booty Bay -> Ratchet (RB has no round in the data)
---------------------------------------------------------------------------
local B0 = NOW
local STEP = 3
local function S(t, cont, x, y, ok) return { t = B0 + t, ok = ok ~= false, cont = cont, wx = x, wy = y } end
-- samples every STEP tenths from t0 up to t1 (without it), moving from (x0, y0) to (x1, y1)
local function feed(cont, t0, t1, x0, y0, x1, y1, ok)
    x1, y1 = x1 or x0, y1 or y0
    for t = t0, t1 - 1, STEP do
        local f = (t - t0) / (t1 - t0)
        TT.Step(S(t, cont, x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, ok))
    end
end
local function obsOf(route)
    local out = {}
    for _, o in ipairs(store.obs) do if o.route == route then out[#out + 1] = o.side .. o.ev .. (o.t - B0) end end
    return table.concat(out, " ")
end
STUB.messages = {}
feed(1, 0, 99, 620, 400)                          -- standing on the ship at Ratchet (20 yd from the dock)
feed(1, 99, 600, 620, 400, 620, 900)              -- it leaves
assert(obsOf("RB") == "Ad102", "the departure at Ratchet: " .. obsOf("RB"))
assert(TT.Ride() and TT.Ride().route == "RB" and TT.Ride().to == "B", "on board to Booty Bay")
assert(store.realms[REALM].RB.ph == B0 + 102 and store.realms[REALM].RB.how == "r", "a departure is a phase")
TT.Step(nil)                                      -- the loading screen to the other continent
assert(TT.Ride(), "a loading screen keeps the ride")
feed(0, 600, 1101, 260, 230, 260, 710)
feed(0, 1101, 1302, 260, 710)                     -- lies at Booty Bay
assert(obsOf("RB") == "Ad102 Ba1104", "the arrival when the rest began: " .. obsOf("RB"))
feed(0, 1302, 1803, 260, 710, 260, 230)
TT.Step(nil)
feed(1, 1803, 2304, 620, 900, 620, 400)
feed(1, 2304, 2604, 620, 400)
feed(1, 2604, 2700, 620, 400, 620, 500)
assert(obsOf("RB") == "Ad102 Ba1104 Bd1305 Aa2307 Ad2607", obsOf("RB"))
local round = store.routes.RB
assert(round and round.per == 2505 and round.dB == 1203 and round.wA == 300 and round.wB == 201 and round.how == "r",
    "a full round: " .. tostring(round and round.per))
local said
for _, m in ipairs(STUB.messages) do if has(m, "Abfahrtszeiten nach Beutebucht eingemessen.") then said = true end end
assert(said, "said once in the chat")
local p = TT.Params("RB")
assert(p.src == "own" and p.per == 2505)
st = TT.State("RB", "A", B0 + 2607 + 100)
assert(st.kind == "arrive" and near(st.secs, 210.5), "counts down to the next arrival: " .. tostring(st.secs))
st = TT.State("RB", "B", B0 + 2607 + 100)
assert(st.known and st.kind == "arrive", "B from the round's departure at B")

-- walking on deck: a sample of his own speed within the last 3 s before it leaves: no departure
TT._reset()
local before = #store.obs
feed(1, 3000, 3099, 620, 400)
TT.Step(S(3090, 1, 620, 400, false))
feed(1, 3093, 3099, 620, 400)
feed(1, 3099, 3300, 620, 400, 620, 600)
assert(#store.obs == before and not TT.Ride(), "no departure counted")

-- a teleport off the moving ship ends the ride
TT._reset()
feed(1, 4000, 4099, 620, 400)
feed(1, 4099, 4300, 620, 400, 620, 600)
assert(TT.Ride())
TT.Step(S(4303, 1, 5000, 5000))
assert(not TT.Ride(), "jumped away: off board")
-- at rest away from every dock: off board after 20 s
TT._reset()
feed(1, 5000, 5099, 620, 400)
feed(1, 5099, 5300, 620, 400, 620, 600)
feed(1, 5300, 5520, 620, 600)
assert(not TT.Ride(), "stood 20 s away from a dock")

-- a tower with two routes: the arrival tells which
TT._reset()
feed(1, 6000, 6099, 2510, 100)                    -- at the Orgrimmar tower
feed(1, 6099, 6600, 2510, 100, 2510, 600)
assert(obsOf("OG") == "" and obsOf("OU") == "", "not yet known which of two")
TT.Step(nil)
feed(0, 6600, 7101, 310, 800, 310, 320)
feed(0, 7101, 7200, 310, 320)                     -- arrives at Grom'gol
assert(obsOf("OG") == "Ad6102 Ba7104", "the route of both docks, the departure afterwards: " .. obsOf("OG"))
-- OG has its round in the data: the arrival at B gives the phase (dwell 20 s), as a departure at A
local e = store.realms[REALM].OG
assert(e.ph == B0 + 7104 + 200 - 1500 and e.sd == nil, "phase at A from an arrival at B: " .. (e.ph - B0))

---------------------------------------------------------------------------
-- by hand: two departures of the same side give the period while none is known
---------------------------------------------------------------------------
STUB.messages = {}
assert(not TT.Params("OU").per)
TT.Manual("OU", "A", "d")
assert(store.realms[REALM].OU.how == "h" and not store.routes.OU)
STUB.tick(300)
TT.Manual("OU", "A", "d")
assert(store.routes.OU and store.routes.OU.per == 3000 and store.routes.OU.how == "h", "the gap is the period")
assert(has(STUB.messages[#STUB.messages], "Abfahrtszeiten nach Unterstadt eingemessen."), STUB.messages[#STUB.messages])
TT.Manual("OU", "B", "a")
assert(store.obs[#store.obs].side == "B" and store.obs[#store.obs].ev == "a" and store.obs[#store.obs].how == "h", "kept for build.py data")

---------------------------------------------------------------------------
-- heard phases: plausible, own beats heard, a newer heard replaces an older
---------------------------------------------------------------------------
NOW = TT.Now()
local function za(route, ph, per, age, how, side) return { route, tostring(ph), per or "-", tostring(age), how or "r", side or "A" } end
store.realms[REALM].UG = nil
assert(not TT.Heard("Kim", za("XX", NOW, nil, 10)), "an unknown route")
assert(not TT.Heard("Kim", za("UG", NOW + 700, nil, 0)), "more than 60 s ahead")
assert(not TT.Heard("Kim", za("UG", NOW - 7 * 864000, nil, 7 * 86400 + 1)), "older than 7 days")
assert(not TT.Heard("Kim", za("UG", NOW, "2600", 10)), "a period more than 3 % off the known one")
assert(TT.Heard("Kim", za("UG", NOW - 100, "2410", 10)), "within 3 %")
e = store.realms[REALM].UG
assert(e.how == "g" and e.from == "Kim" and e.t == NOW - 100 and e.ph == NOW - 100)
assert(not TT.Heard("Lia", za("UG", NOW - 200, nil, 30)), "an older heard one does not replace a newer")
assert(TT.Heard("Lia", za("UG", NOW - 50, nil, 2, "h", "B")) and store.realms[REALM].UG.from == "Lia" and store.realms[REALM].UG.sd == "B")
assert(not TT.Heard("Kim", za("RB", NOW, nil, 0)), "the own phase wins")
assert(store.realms[REALM].RB.how == "r")

---------------------------------------------------------------------------
-- sending: an own measurement goes as ZA (every 10 minutes a route), ZQ is answered with own phases only
---------------------------------------------------------------------------
local function sent(kind)
    local out = {}
    for _, m in ipairs(STUB.addon) do
        if m.prefix == "Amisia" and m.text:sub(2, 3) == kind then out[#out + 1] = m.text end
    end
    return out
end
STUB.tick(1)
local n = #sent("ZA")
assert(n >= 1, "the own measurements went to the guild")
local f = {}
for x in (sent("ZA")[1] .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = x end
assert(f[1] == "1ZA" and f[2] == "RB" and f[3] == tostring(B0 + 102) and f[4] == "-" and f[6] == "r" and f[7] == "A", sent("ZA")[1])
TT.Manual("RB", "A", "d")
STUB.tick(1)
assert(#sent("ZA") == n, "at most every 10 minutes a route")
assert(TT.Asked("RB,UG,XX") == 1, "only the own phase is answered, nothing heard passed on")
STUB.tick(16)
assert(#sent("ZA") == n + 1, "the answer after 3-15 s")
f = {}
for x in (sent("ZA")[n + 1] .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = x end
assert(f[2] == "RB" and f[4] == "2505" and f[6] == "h", "the own period with it: " .. sent("ZA")[n + 1])
assert(TT.Asked("RB") == 0, "one answer a minute per route")
STUB.tick(61)
assert(TT.Asked("RB") == 1)
TT.Heard("Kim", za("RB", TT.Now(), nil, 0))    -- a newer measurement of the route heard meanwhile
STUB.tick(16)
assert(#sent("ZA") == n + 1, "the answer dropped")
-- the question: routes without a phase, every 5 minutes at most
assert(TT.Ask({ "OU", "MT", "UG" }), "asked")
STUB.tick(1)
local zq = sent("ZQ")
assert(zq[1] == "1ZQ\tOU", "the dock's tooltip asked for its route without a phase: " .. tostring(zq[1]))
assert(zq[#zq] == "1ZQ\tOU,UG", zq[#zq])
assert(not TT.Ask({ "OU" }), "not again within 5 minutes")
-- switched off: nothing goes
NS.Set("map.transportShare", false)
STUB.tick(301)
assert(not TT.Ask({ "OU" }) and not TT.Share("OG"))
NS.Set("map.transportShare", true)

---------------------------------------------------------------------------
-- through the comm layer: GUILD only, a member only, the fields checked
---------------------------------------------------------------------------
STUB.guild[#STUB.guild + 1] = { name = "Mira", rank = 4, online = true, class = "MAGE" }
STUB.fire("GUILD_ROSTER_UPDATE")
store.realms[REALM].MT = nil
store.realms[REALM].OU = nil
local now = TT.Now() + 610
STUB.fire("CHAT_MSG_ADDON", "Amisia", ("1ZA\tOU\t%d\t-\t5\tr\tA"):format(now - 50), "WHISPER", "Mira")
STUB.tick(1)
assert(not store.realms[REALM].OU, "a whisper is no guild message")
STUB.tick(61)       -- the keyed gap of ZA per sender and route holds whatever the channel
STUB.fire("CHAT_MSG_ADDON", "Amisia", ("1ZA\tOU\t%d\t-\t5\tr\tA"):format(now - 50), "GUILD", "Fremder")
STUB.tick(1)
assert(not store.realms[REALM].OU, "not a member")
STUB.fire("CHAT_MSG_ADDON", "Amisia", ("1ZA\tOU\t%d.5\t-\t5\tr\tA"):format(now - 50), "GUILD", "Mira")
STUB.fire("CHAT_MSG_ADDON", "Amisia", ("1ZA\tOU\t%d\t-\t5\tx\tA"):format(now - 50), "GUILD", "Mira")
STUB.tick(1)
assert(not store.realms[REALM].OU, "only digits, the route key and the letters")
STUB.fire("CHAT_MSG_ADDON", "Amisia", ("1ZA\tOU\t%d\t-\t5\tr\tA"):format(now - 50), "GUILD", "Mira")
STUB.tick(1)
assert(store.realms[REALM].OU and store.realms[REALM].OU.from == "Mira", "from a member of the guild")
STUB.fire("CHAT_MSG_ADDON", "Amisia", ("1ZA\tOU\t%d\t-\t1\tr\tA"):format(now - 10), "GUILD", "Mira")
STUB.tick(1)
assert(store.realms[REALM].OU.ph == now - 50, "one ZA per sender and route a minute")
-- an old layer message of the same kind (D-195) is dropped as bad
STUB.fire("CHAT_MSG_ADDON", "Amisia", "1ZA\tab12\t1429\t0\t1", "GUILD", "Mira")
STUB.fire("CHAT_MSG_ADDON", "Amisia", "1ZQ\tab12\t1429\t0", "GUILD", "Mira")
local function ogSent()
    local k = 0
    for _, m in ipairs(sent("ZA")) do if has(m, "\tOG\t") then k = k + 1 end end
    return k
end
local og = ogSent()
STUB.fire("CHAT_MSG_ADDON", "Amisia", "1ZQ\tRB,OG", "GUILD", "Mira")
STUB.tick(16)
assert(ogSent() == og + 1, "ZQ answered with the own phase of OG")

---------------------------------------------------------------------------
-- the saved state: checked on load, the obs at most 60
---------------------------------------------------------------------------
local root = { transports = { v = 1, junk = 1,
    realms = { R1 = { OG = { ph = 10, t = 10, how = "g", from = "A|cffB" }, xx = { ph = 1, t = 1, how = "r" }, UG = { ph = 1.5, t = 1, how = "r" } }, [""] = {} },
    routes = { RB = { per = 2505, dB = 1203, wA = 99999, t = 1 }, OU = { per = 10 } },
    obs = {} } }
for i = 1, 70 do root.transports.obs[i] = { realm = "R1", route = "RB", side = "A", ev = "d", t = i, how = "r" } end
root.transports.obs[71] = { realm = "R1", route = "RB", side = "C", ev = "d", t = 1, how = "r" }
NS.TransportsLoaded(root)
local T2 = root.transports
assert(T2.junk == nil and T2.v == 1)
assert(T2.realms.R1.OG and T2.realms.R1.OG.from == "AcffB" and not T2.realms.R1.xx and not T2.realms.R1.UG and T2.realms[""] == nil)
assert(T2.routes.RB.per == 2505 and T2.routes.RB.dB == 1203 and T2.routes.RB.wA == nil and not T2.routes.OU)
assert(#T2.obs == 60 and T2.obs[1].t == 11, "the newest 60")
NS.TransportsLoaded(root)
assert(#T2.obs == 60, "twice changes nothing")
-- migration step 12: another form goes
local old = { transports = "x" }
NS.MIGRATIONS[12](old)
assert(old.transports == nil)
old = { transports = { v = 1, obs = {} } }
NS.MIGRATIONS[12](old)
assert(old.transports and old.transports.v == 1)

---------------------------------------------------------------------------
-- /amisia abfahrten: the routes of the own faction with their next departures and the source
---------------------------------------------------------------------------
STUB.messages = {}
assert(TT.Report() == 4, "RB, OG, OU, UG for the Horde")
local all = table.concat(STUB.messages, "\n")
assert(has(all, "Abfahrten auf " .. REALM) and has(all, "RB: Ratschet") and has(all, "Runde selbst gemessen") and has(all, "Runde aus den Daten"), all)
---------------------------------------------------------------------------
-- a calculated round (R[5] "c", Shortest Path Forever, F-268): "~" and "berechnet" until a measurement replaces it
---------------------------------------------------------------------------
NS.MAP.R.UG = { 2400, 1200, 300, 200, "c" }
store.routes.UG = nil
local N2 = TT.Now()
store.realms[REALM].UG = { ph = N2 - 100, t = N2 - 100, how = "r" }
p = TT.Params("UG")
assert(p.src == "calc" and p.per == 2400 and p.dB == 1200 and p.wA == 300, "the calculated round fills a route without one")
st = TT.State("UG", "A", N2)
assert(st.known and st.calc and st.kind == "arrive" and near(st.secs, 200), "A arrives in 200 s: " .. tostring(st.secs))
text, c = TT.TimeText(st)
assert(text == "~3:20" and c[1] == 1 and c[2] == 1 and c[3] == 1, "~ in the time's colour: " .. text)
st = TT.State("UG", "B", N2)
assert(st.known and st.calc, "B from the calculated departure at B")
local brill
for _, d in ipairs(Map.Places().docks) do if d.to[1].route == "UG" and d.to[1].side == "A" then brill = d end end
rows, note = Map.DockTimes(brill, N2)
assert(rows[1][2] == "~3:20" and has(note, "Gemessen vor") and has(note, "~ Runde berechnet"), rows[1][2] .. " | " .. note)
-- an arrival at B on a calculated round stays a phase at B (no calculated offset baked in)
TT.Observe("UG", "B", "a", N2, "h")
assert(store.realms[REALM].UG.sd == "B" and store.realms[REALM].UG.ph == N2 + 200, "phase at B: " .. (store.realms[REALM].UG.ph - N2))
-- a member's period replaces it at once, even far from the calculated one (the 3 % check is for measured rounds)
store.realms[REALM].UG = nil
assert(TT.Heard("Kim", za("UG", N2 - 50, "2600", 5)), "a heard period 8 % off the calculated one is taken")
assert(store.routes.UG and store.routes.UG.per == 2600 and store.routes.UG.how == "g", "kept as the round")
p = TT.Params("UG")
assert(p.src == "guild" and p.per == 2600 and not p.dB, "the calculated parts stay out when the periods differ")
st = TT.State("UG", "A", N2)
assert(st.known and not st.calc and TT.TimeText(st):sub(1, 1) ~= "~", "measured: no ~")
assert(not TT.State("UG", "B", N2).known, "no departure at B measured")
-- a heard period near the calculated one: the calculated parts fill what it lacks, marked
store.routes.UG = { per = 2410, t = N2 - 60, how = "g" }
p = TT.Params("UG")
assert(p.src == "guild" and p.dB == 1200 and p.filled.dB and p.filled.wA, "filled from the calculated round")
assert(TT.State("UG", "B", N2).calc, "B rests on the calculated departure at B: ~")
-- a member's period is not passed on
store.realms[REALM].UG = { ph = N2 - 100, t = N2 - 100, how = "r" }
STUB.tick(601)
assert(TT.Share("UG"), "the own phase goes")
STUB.tick(1)
local zas = sent("ZA")
f = {}
for x in (zas[#zas] .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = x end
assert(f[2] == "UG" and f[4] == "-", "without the heard period: " .. zas[#zas])
-- two departures by hand replace a heard or calculated round with the own one
store.routes.UG = nil
TT.Manual("UG", "A", "d")
STUB.tick(240)
TT.Manual("UG", "A", "d")
assert(store.routes.UG and store.routes.UG.how == "h" and store.routes.UG.per == 2400, "the own period")
p = TT.Params("UG")
assert(p.src == "own" and p.dB == 1200 and p.filled.dB, "the calculated parts fill the own period's gaps")
-- the saved state keeps a heard period
root = { transports = { v = 1, realms = {}, routes = { UG = { per = 2600, t = 5, how = "g" } }, obs = {} } }
NS.TransportsLoaded(root)
assert(root.transports.routes.UG.how == "g")
-- the report names the calculated round
store.routes.UG = nil
STUB.messages = {}
TT.Report()
assert(has(table.concat(STUB.messages, "\n"), "Runde berechnet (~)"), table.concat(STUB.messages, "\n"))
NS.MAP.R.UG = { 2400, false, false, false }

print("transport times: phase math, measurement, full round, by hand, guild, saved state, report, calculated rounds")
