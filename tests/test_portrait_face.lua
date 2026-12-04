--[[preload
-- a client that paints a creature's round picture from its display id (D-193)
STUB.painted = {}
function SetPortraitTextureFromCreatureDisplayID(tex, id)
    if id == 666 then error("no such display") end
    tex.display = id
    STUB.painted[#STUB.painted + 1] = id
end
]]
-- The round creature portrait with the client's pictures (W.Portrait / W.SetPortrait, D-193): no model frame
-- in the circle; the display id is read off a model frame of our own (SetCreature, GetDisplayInfo), at once,
-- after OnModelLoaded or asked again, once per NPC and session; the skull while it is asked for or without one.
local W, T = NS.W, NS.Theme
local BV = T.DBOSS

-- the display ids the probes' client knows: by NPC; "late" ones only once loaded
local KNOWN, LATE = { [10184] = 8570, [4711] = 1111, [5000] = 5555, [7000] = 666 }, {}
local probes, setCalls, models = 0, {}, {}
local create = CreateFrame
_G.CreateFrame = function(kind, ...)
    local f = create(kind, ...)
    if kind == "PlayerModel" then
        probes = probes + 1
        models[#models + 1] = f
        f.SetCreature = function(self, id)
            setCalls[#setCalls + 1] = id
            self.creature = id
            if not LATE[id] then self.last = KNOWN[id] end
        end
        -- STALE: a client that keeps the last creature's display id after ClearModel
        f.ClearModel = function(self) self.creature = nil; if not STALE then self.last = nil end end
        f.GetDisplayInfo = function(self)
            local id = self.creature
            if id and not LATE[id] then return KNOWN[id] or 0 end
            return STALE and self.last or 0
        end
    end
    return f
end

local parent = create("Frame", nil, UIParent)
local p = W.Portrait(parent, 36)
assert(p.face and not p.model, "a picture, no model frame in the circle")
assert(p.skull:IsShown() and not p.face:IsShown(), "the skull at first")

-- a known creature: its picture at once, the skull hidden
W.SetPortrait(p, 10184)
assert(p.face.display == 8570 and p.face:IsShown() and not p.skull:IsShown(), "Onyxia's picture")
assert(#setCalls == 1 and setCalls[1] == 10184, "asked once")
-- the same NPC in a second portrait and again in the first: not asked again, not painted again
local p2 = W.Portrait(parent, 54)
local painted = #STUB.painted
W.SetPortrait(p2, 10184)
W.SetPortrait(p, 10184)
assert(#setCalls == 1 and p2.face.display == 8570 and #STUB.painted == painted + 1, "learned once per session")
-- the probe went back to the pool: the next NPC reuses it
W.SetPortrait(p, 4711)
assert(probes == 1 and p.face.display == 1111, "one probe for both")

-- a creature whose data arrives late: the skull, then its picture once the model has loaded
LATE[5000] = true
W.SetPortrait(p, 5000)
assert(p.skull:IsShown() and not p.face:IsShown(), "the skull while it is asked for")
local q = W.Portrait(parent, 36)
W.SetPortrait(q, 5000)
assert(#setCalls == 3, "two portraits waiting for one NPC ask once")
LATE[5000] = nil
STUB.tick(BV.PROBE_STEP)
assert(p.face.display == 5555 and p.face:IsShown() and q.face.display == 5555 and q.face:IsShown(), "both painted")

-- OnModelLoaded tells it before the next ask
KNOWN[5100], LATE[5100] = 5151, true
W.SetPortrait(q, 5100)
local probe
for _, f in ipairs(models) do if f.npc == 5100 then probe = f end end
assert(probe and q.skull:IsShown(), "a probe asks for 5100")
LATE[5100] = nil
probe:GetScript("OnModelLoaded")(probe)
assert(q.face.display == 5151 and probe.npc == nil, "painted on OnModelLoaded, the probe back in the pool")
STUB.tick(BV.PROBE_STEP)
assert(q.face.display == 5151, "the pending ask changes nothing")

-- a portrait that moved on to another NPC keeps it when the first one's id arrives
KNOWN[5200], LATE[5200] = 5252, true
W.SetPortrait(q, 5200)
W.SetPortrait(q, 10184)
LATE[5200] = nil
STUB.tick(BV.PROBE_STEP)
assert(q.face.display == 8570, "the later choice stays")

-- a creature the client names no display id for: asked PROBE_TRIES times, then the skull; never asked again
W.SetPortrait(p, 9999)
STUB.tick(BV.PROBE_STEP * (BV.PROBE_TRIES + 2))
assert(p.skull:IsShown() and not p.face:IsShown(), "no id: the skull")
local n = #setCalls
W.SetPortrait(q, 9999)
assert(#setCalls == n and q.skull:IsShown(), "not asked again this session")

-- a display id the client cannot paint: the skull
W.SetPortrait(p, 7000)
assert(p.skull:IsShown() and not p.face:IsShown() and p.faceId == nil, "refused: the skull")

-- no NPC: the skull
W.SetPortrait(p2, nil)
assert(p2.skull:IsShown() and not p2.face:IsShown() and p2.npc == nil)

-- stepped back: picture and skull grey and faint, the ring grey; and back
W.SetPortrait(p2, 10184)
W.DimPortrait(p2, true)
assert(p2.face.desaturated and p2.face:GetAlpha() == BV.DIM_ALPHA and p2.skull.desaturated, "dimmed")
assert(p2.ring.vertexColor[1] == BV.RING_DIM[1], "a grey ring")
W.DimPortrait(p2, false)
assert(not p2.face.desaturated and p2.face:GetAlpha() == 1 and p2.ring.vertexColor[1] == W.GOLD[1], "and back")

-- a client that keeps the last creature's id after ClearModel (2.125.2: Onyxia showed the orc of a dungeon
-- opened before): such a probe is not used again, the next creature not loaded yet waits on a fresh one
STALE = true
KNOWN[6001], KNOWN[6002] = 6100, 6200
W.SetPortrait(p, 6001)
assert(p.face.display == 6100, "the orc")
local before = probes
LATE[6002] = true
W.SetPortrait(q, 6002)
assert(probes == before + 1, "a fresh probe, not the one that still names the orc")
assert(q.skull:IsShown() and not q.face:IsShown(), "the skull while Onyxia loads, never the orc")
LATE[6002] = nil
STUB.tick(BV.PROBE_STEP)
assert(q.face.display == 6200, "Onyxia's picture")
local log = W.PortraitLog()
local last = log[#log]
assert(last.npc == 6002 and last.id == 6200 and last.tries >= 1 and not last.again, "the self-test's log: " .. tostring(last.npc) .. " " .. tostring(last.id) .. " " .. tostring(last.tries) .. " " .. tostring(last.again))
STALE = nil

-- the self-test names what the portraits learned: NPC=id/asks, "-" none, "*" a probe used before
local text = NS.SelfTest.Run().text
assert(type(text) == "string" and text:find("Bossbilder", 1, true), "the line Bossbilder: " .. tostring(text):sub(1, 300))
assert(text:find("10184=8570/0", 1, true) and text:find("6002=6200/1", 1, true) and text:find("9999=-/", 1, true), text:match("Bossbilder[^\n]*"))

_G.CreateFrame = create
print("portrait face: picture from the display id, asked once, late, on load, moved on, none, refused, dimmed")
