-- The phase from a route's path (F-278, Gear/TransportTimes.lua TT.Fit, MapData.lua RT): a rider walking on deck
-- is carried along the path at a ship's speed, so 8 samples agreeing over 30 s give the departure at A; the ride
-- shows in TT.Ride (to B, and back to A); a bystander at the dock, a rider on a mount beside the path, a flight
-- and a path whose stop is not at the dock give nothing; an own phase younger than 10 minutes stays; the path in
-- the other axes is read the other way round; the chat says it once.
local TT = NS.Transport
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end

STUB.faction = "Horde"
STUB.instance = { type = "none", name = "Kalimdor", id = 1 }
STUB.maps[1413] = { name = "Brachland", parent = 1414, mapType = 3, world = { 1, 0, 0, 1000, 1000 } }
STUB.maps[1411] = { name = "Durotar", parent = 1414, mapType = 3, world = { 1, 2000, 0, 1000, 1000 } }
STUB.maps[1414] = { name = "Kalimdor", parent = 947, mapType = 2 }
STUB.areas[35], STUB.areas[392] = "Beutebucht", "Ratschet"
-- A at world (600, 400), B at (2500, 100): 1924 yards, 64.1 s at 30 yards a second; 60 s at each dock
local A, B = { 600, 400 }, { 2500, 100 }
local RT = { 2482, 600, 0, 600, 1, A[1], A[2], 0, 1241, 1841, 1, B[1], B[2], 0 }
local function data(rt)
    NS.MAP = { game = "forever", built = "t-fit-" .. tostring(math.random()), G = {}, P = {}, E = {}, F = {}, T = {
        { 1413, 6000, 4000, "S", "N", { { 35, "Booty Bay", "XY", "A" } } },
        { 1411, 5000, 1000, "S", "N", { { 392, "Ratchet", "XY", "B" } } },
    }, R = { XY = { 2482, 1241, 600, 600, "c" } }, RT = { XY = rt } }
    NS.Map._reset()
    NS.Map._resetPlaces()
    TT._reset()
    AmisiaDB.transports = nil
    NS.TransportsLoaded(AmisiaDB)
end
data(RT)
assert(TT.Track("XY"), "the path of the data is read")
local REALM = GetNormalizedRealmName()
local function entry() return AmisiaDB.transports.realms[REALM] and AmisiaDB.transports.realms[REALM].XY end

-- where the ship is tau tenths after it left A (on the way to B), and on the way back after it left B
local function at(tau, from, to)
    local u = math.max(0, math.min(1, tau / 641))
    return from[1] + (to[1] - from[1]) * u, from[2] + (to[2] - from[2]) * u
end
-- feeds samples every second from tau0 to tau1 after the departure D; walk: yards the player strays on deck
local function ride(D, tau0, tau1, from, to, opts)
    opts = opts or {}
    local got
    for tau = tau0, tau1, 10 do
        local x, y = at(tau, from, to)
        local w = (opts.walk or 0) * math.sin(tau / 37)
        got = TT.Fit({ t = D + tau, cont = 1, wx = x + w, wy = y - w + (opts.dy or 0), taxi = opts.taxi or false }) or got
    end
    return got
end

-- a rider walking on deck, 40 s after the departure from A: the phase, the ride to B, the chat line
local now = TT.Now()
local D = now - 400
local n0 = #STUB.messages
assert(ride(D, 0, 400, A, B, { walk = 8 }) == "XY", "the ride is recognised")
local e = entry()
assert(e and e.how == "r" and not e.sd and math.abs(e.ph - D) <= 20, "the departure at A within 2 s: " .. tostring(e and e.ph - D))
assert(e.t >= D + 300 and e.t <= D + 400, "measured once 30 s of the ride agree: " .. tostring(e.t - D))
local first = e.t
local r = TT.Ride()
assert(r and r.route == "XY" and r.from == "A" and r.to == "B", "on board to B")
assert(#STUB.messages == n0 + 1 and has(STUB.messages[#STUB.messages], "beim Mitfahren gemessen"), STUB.messages[#STUB.messages])
assert(TT.State("XY", "B", now).known, "the times are known")
-- more samples of the same ride: no second chat line, nothing rewritten
ride(D, 410, 600, A, B, { walk = 8 })
assert(#STUB.messages == n0 + 1, "said once")
assert(entry().t == first, "not rewritten within 10 minutes")
-- 25 s after the last sample (fed up to 20 s ahead of the clock) the ride is over
STUB.tick(45)
assert(TT.Ride() == nil, "the ride ends without samples")

-- the way back from B: the ride goes to A
data(RT)
now = TT.Now()
local DB = now - 400                        -- the departure at B, 40 s ago
ride(DB, 0, 400, B, A)
r = TT.Ride()
assert(r and r.to == "A" and r.from == "B", "on board back to A")
assert(math.abs(entry().ph - (DB - 1241)) <= 20 or math.abs(entry().ph - (DB - 1241 + 2482)) <= 20,
    "the phase is still a departure at A: " .. tostring(entry().ph - DB))

-- not a ride: standing at the dock, a mount beside the path (14 yards a second), a flight, 100 yards off the path
data(RT)
now = TT.Now()
for t = 0, 600, 10 do TT.Fit({ t = now - 600 + t, cont = 1, wx = A[1], wy = A[2] }) end
assert(entry() == nil, "standing at the dock: nothing")
for t = 0, 600, 10 do TT.Fit({ t = now - 600 + t, cont = 1, wx = A[1] + 1.4 * t, wy = A[2] }) end
assert(entry() == nil, "on a mount: too slow for a ship")
assert(ride(now - 400, 0, 400, A, B, { taxi = true }) == nil and entry() == nil, "a flight: nothing")
assert(ride(now - 400, 0, 400, A, B, { dy = 100 }) == nil and entry() == nil, "100 yards beside the path: nothing")
-- too short a ride (20 s): nothing yet
assert(ride(now - 200, 0, 200, A, B) == nil and entry() == nil, "20 s are too few")

-- an own phase younger than 10 minutes stays
data(RT)
now = TT.Now()
AmisiaDB.transports.realms[REALM] = { XY = { ph = now - 1000, t = now - 100, how = "h" } }
ride(now - 400, 0, 400, A, B)
assert(entry().how == "h" and entry().ph == now - 1000, "the own measurement by hand stays")
-- a heard one is replaced
AmisiaDB.transports.realms[REALM] = { XY = { ph = now - 1000, t = now - 100, how = "g", from = "Gildi" } }
TT.FitReset(true)
ride(now - 400, 0, 400, A, B)
assert(entry().how == "r" and math.abs(entry().ph - (now - 400)) <= 20, "a member's phase gives way to the ride")

-- the path in the other axes (x and y swapped) is read the other way round
local swapped = { 2482, 600, 0, 600, 1, A[2], A[1], 0, 1241, 1841, 1, B[2], B[1], 0 }
data(swapped)
assert(TT.Track("XY"), "read with the axes swapped")
now = TT.Now()
assert(ride(now - 400, 0, 400, A, B) == "XY", "and recognised")
-- a path whose stop at A is not at the dock: not used
data({ 2482, 600, 0, 600, 1, 5000, 5000, 0, 1241, 1841, 1, B[1], B[2], 0 })
assert(TT.Track("XY") == nil, "a path off the docks is not used")
-- broken data: no path
data({ 2482, 600, 0, "x" })
assert(TT.Track("XY") == nil)
data(nil)
assert(TT.Track("XY") == nil)
print("transport fit: ride while walking, to B and back, chat once, not a ride (dock, mount, flight, off the path, short), own phase stays, axes, bad data")
