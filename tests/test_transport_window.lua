-- The window "Abfahrten" at a dock (F-267, Gear/TransportWindow.lua, AmisiaTransportTimer): shows within 60 yards of
-- a dock of the own faction, stays up to 100 yards, goes 10 s after the player is farther; the dock's name, a row
-- per destination with its time, the grey line; on board the arrival; the menu (by hand, hide, settings); the
-- switch; the probe of TransportTimes.lua drives it (GetUnitSpeed, the place on the map).
local Map, TT, TW = NS.Map, NS.Transport, NS.TransportWindow
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end

STUB.faction = "Horde"
STUB.instance = { type = "none", name = "Kalimdor", id = 1 }
STUB.maps[1413] = { name = "Brachland", parent = 1414, mapType = 3, world = { 1, 0, 0, 1000, 1000 } }
STUB.maps[1434] = { name = "Schlingendorntal", parent = 1415, mapType = 3, world = { 0, 0, 0, 1000, 1000 } }
STUB.maps[1437] = { name = "Sumpfland", parent = 1415, mapType = 3, world = { 0, 6000, 0, 1000, 1000 } }
STUB.maps[1414] = { name = "Kalimdor", parent = 947, mapType = 2 }
STUB.maps[1415] = { name = "Östliche Königreiche", parent = 947, mapType = 2 }
STUB.areas[35], STUB.areas[392] = "Beutebucht", "Ratschet"
NS.MAP = { game = "forever", built = "t-window", G = {}, P = {}, E = {}, F = {}, T = {
    { 1413, 6000, 4000, "S", "N", { { 35, "Booty Bay", "RB", "A" } } },
    { 1434, 2600, 7300, "S", "N", { { 392, "Ratchet", "RB", "B" } } },
    { 1437, 500, 6300, "S", "A", { { 513, "Theramore Isle", "MT", "A" } } },
}, R = { RB = { 3000, 1500, 300, 200 } } }
Map._reset()
Map._resetPlaces()
TT._reset()
AmisiaDB.transports = nil
NS.TransportsLoaded(AmisiaDB)

local function at(x, y) return { t = TT.Now(), ok = true, cont = 1, wx = x, wy = y } end
assert(_G.AmisiaTransportTimer == nil, "made the first time it is needed")
TW.Update(at(900, 900))
assert(_G.AmisiaTransportTimer == nil, "far from every dock: nothing")
TW.Update(at(640, 400))                    -- 40 yards from Ratchet's dock
local f = _G.AmisiaTransportTimer
assert(f and f:IsShown(), "within 60 yards")
assert(f.title:GetText() == "Ratschet", f.title:GetText())
assert(f.rows[1].left:GetText() == "Schiff nach Beutebucht" and f.rows[1].right:GetText() == "?", f.rows[1].right:GetText())
assert(has(f.note:GetText(), "Noch nicht gemessen") and has(f.note:GetText(), "Rechtsklick"), f.note:GetText())
assert(f:GetWidth() == NS.Theme.TRANSPORT.W, "short lines: the window keeps its width")
-- a long place name is not cut: the window grows up to MAX_W
STUB.areas[35] = "Das Basislager von Grom'gol und noch viel mehr"
TW.Redraw()
local S = NS.Theme.TRANSPORT
assert(f.rows[1].left:GetText() == "Schiff zum Basislager von Grom'gol und noch viel mehr", f.rows[1].left:GetText())
assert(f:GetWidth() > S.W and f:GetWidth() <= S.MAX_W, tostring(f:GetWidth()))
assert(f.rows[1].left:GetStringWidth() <= f.rows[1].left:GetWidth(), "the line fits")
STUB.areas[35] = "Beutebucht"
TW.Redraw()
assert(f:GetWidth() == S.W, "back to its width")
-- a phase: the time; within the dwell green "legt ab"
local now = TT.Now()
AmisiaDB.transports.realms[GetNormalizedRealmName()] = { RB = { ph = now - 2800, t = now - 2800, how = "r" } }
NS.Fire("TRANSPORT_TIMES")
assert(f.rows[1].right:GetText() == "legt ab 0:20", f.rows[1].right:GetText())
local col = f.rows[1].right.textColor
assert(col[2] > col[1], "green while it lies at the dock")
assert(f.note:GetText() == "Gemessen vor 4 Min.", f.note:GetText())
-- 80 yards: stays; 120 yards: goes after 10 s
TW.Update(at(680, 400))
assert(f:IsShown(), "between 60 and 100 yards it stays")
TW.Update(at(720, 400))
STUB.tick(5)
TW.Update(at(720, 400))
assert(f:IsShown(), "not yet 10 s away")
STUB.tick(5)
TW.Update(at(720, 400))
assert(not f:IsShown(), "10 s farther than 100 yards: gone")
-- the other faction's dock: no window for the Horde
TW.Update({ t = TT.Now(), ok = true, cont = 0, wx = 6005, wy = 630 })
assert(not f:IsShown(), "Theramore's ship is the Alliance's")
-- in flight: none
local s = at(640, 400)
s.taxi = true
TW.Update(s)
assert(not f:IsShown())

-- the menu: by hand per destination, hide, settings
TW.Update(at(640, 400))
local entries = TW.MenuEntries()
local labels = {}
for _, e in ipairs(entries) do labels[#labels + 1] = e[1] end
assert(table.concat(labels, "|") == "Legt jetzt ab: Schiff nach Beutebucht|Liegt jetzt an: Schiff nach Beutebucht|Fenster ausblenden|Einstellungen",
    table.concat(labels, "|"))
entries[1][2]()
local o = AmisiaDB.transports.obs[#AmisiaDB.transports.obs]
assert(o.route == "RB" and o.side == "A" and o.ev == "d" and o.how == "h", "a departure by hand")
assert(f.rows[1].right:GetText() == "4:30", "counts from the departure just reported: " .. f.rows[1].right:GetText())
entries[3][2]()
assert(NS.Get("map.transportWindow") == false and not f:IsShown(), "hidden through the setting")
TW.Update(at(640, 400))
assert(not f:IsShown(), "stays hidden while off")
NS.Set("map.transportWindow", true)

-- the probe drives it: the player's place on the map, his own speed
_G.GetUnitSpeed = function() return 0 end
STUB.place.map = 1413
STUB.map.pos = { x = 0.64, y = 0.4 }
TT.Tick()
assert(f:IsShown(), "TT.Tick shows it at the dock")
NS.Set("map.transportTimes", false)
TT.Tick()
assert(not f:IsShown(), "the main switch off")
NS.Set("map.transportTimes", true)

-- on board: the arrival at the other side
TT._reset()
local t0 = TT.Now()
local function feed(t1, t2, x1, x2)
    for t = t1, t2 - 1, 3 do
        local x = x1 + (x2 - x1) * (t - t1) / (t2 - t1)
        TT.Step({ t = t0 + t, ok = true, cont = 1, wx = x, wy = 400 })
    end
end
feed(0, 99, 620, 620)
feed(99, 300, 620, 800)
assert(TT.Ride() and TT.Ride().to == "B")
TW.Update(at(800, 400))
assert(f:IsShown() and f.title:GetText() == "Beutebucht", f.title:GetText())
assert(f.rows[1].left:GetText() == "Ankunft" and f.rows[1].right:GetText():match("^%d+:%d%d$"), f.rows[1].right:GetText())
-- a calculated round (F-268): the arrival with "~", the grey line says "berechnet"
NS.MAP.R.RB = { 3000, 1500, 300, 200, "c" }
TW.Redraw()
assert(f.rows[1].right:GetText():match("^~%d+:%d%d$"), f.rows[1].right:GetText())
assert(has(f.note:GetText(), "~ Runde berechnet"), f.note:GetText())
TT._reset()
TW.Update(at(640, 400))
TW.Redraw()
assert(f.rows[1].right:GetText():sub(1, 1) == "~" and has(f.note:GetText(), "~ Runde berechnet"), f.rows[1].right:GetText())
NS.MAP.R.RB = { 3000, 1500, 300, 200 }
-- a dragged place goes with "Fensterpositionen zurücksetzen"
AmisiaDB.settings.map = AmisiaDB.settings.map or {}
AmisiaDB.settings.map.transportPos = { "LEFT", "LEFT", 40, -30 }
NS.ResetPositions()
assert(AmisiaDB.settings.map.transportPos == nil, "the saved place is forgotten")
local p, _, rp, x, y = f:GetPoint(1)
assert(p == "TOP" and rp == "TOP" and x == 0 and y == -220, tostring(p) .. " " .. tostring(y))
-- German names with an article: "zum"/"zur" instead of "nach"
STUB.areas[117], STUB.areas[118] = "Das Basislager von Grom'gol", "Die Insel"
assert(Map.DockLine({}, { area = 117 }) == "Zeppelin zum Basislager von Grom'gol")
assert(Map.DockLine({ ship = true }, { area = 118 }) == "Schiff zur Insel")
assert(Map.DockLine({ ship = true }, { area = 35 }) == "Schiff nach Beutebucht")
print("transport window: width, grammar, 60/100 yards and 10 s, rows and colours, faction, flight, menu, switches, probe, on board, calculated")
