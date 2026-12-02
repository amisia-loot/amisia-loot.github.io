-- A reset the client did not tell (F-254, D-182): the run learns its copy of the dungeon from the zoneUID of the
-- first creature seen (target, mouseover, name plate, loot source); a creature of the same instance map with
-- another zoneUID ends the run as the reset line does and a fresh one begins; players, pets, objects, secret
-- values, creatures of another map, raids, the open world and maps of several dungeons (D-106) change nothing;
-- a world move (SHARD_TRANSFER) learns the copy again; the saved field is checked; R.CopyInfo for the self-test.
local R = NS.Runs
local THANES = { name = "Halle der Thane", type = "party", id = 3065 }
local SM = { name = "Scharlachrotes Kloster", type = "party", id = 189 }
local OUT = { name = "", type = "none", id = 0 }
local E1, E2 = 3493, 3495
local function enter(i)
    STUB.instance = i
    STUB.fire("PLAYER_LEAVING_WORLD")
    STUB.fire("PLAYER_ENTERING_WORLD")
end
local function kill(enc) STUB.fire("ENCOUNTER_END", enc, "Boss", 1, 5, 1) end
local function target(guid)
    STUB.targetGUID, STUB.targetDead = guid, false
    STUB.fire("PLAYER_TARGET_CHANGED")
end
local function kills() return select(2, R.Of("thanes")) end
local function run() return NS.BisChar().run end

-- the GUID's parts
local map, zuid, server, npc = R._copyOf("Creature-0-5250-3065-41-644-00002E7CF2")
assert(map == 3065 and zuid == 41 and server == 5250 and npc == 644, "map, zoneUID, server, NPC")
assert(R._copyOf("Vehicle-0-5250-3065-41-644-00002E7CF2") == 3065, "a vehicle too")
for _, g in ipairs({ "Player-1-0001", "Pet-0-5250-3065-41-644-0100000001", "GameObject-0-5250-3065-41-180000-0001",
    "Creature-0-5250-3065-0-644-0001", "Creature-0-5250-3065-41-644", 7, ("x"):rep(90) }) do
    assert(R._copyOf(g) == nil, "no copy from " .. tostring(g))
end

---------------------------------------------------------------------------
-- the first creature gives the copy; the same copy keeps the run
---------------------------------------------------------------------------
enter(THANES)
assert(select(4, R.CopyInfo()) == nil, "the check runs in a dungeon")
target("Creature-0-5250-3065-41-644-00000001")
kill(E1)
assert(kills() == 1 and run().zuid == 41, "the run's copy from the first target")
assert(R.CopyInfo() == 41)
STUB.mouseoverGUID = "Creature-0-5250-3065-41-645-00000002"
STUB.fire("UPDATE_MOUSEOVER_UNIT")
STUB.unitGUIDs.nameplate1 = "Creature-0-5250-3065-41-646-00000003"
STUB.fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
assert(kills() == 1, "creatures of the same copy keep the run")
-- players, pets, objects, a creature of another map: nothing
STUB.unitGUIDs.nameplate2 = "Player-1-0002"
STUB.fire("NAME_PLATE_UNIT_ADDED", "nameplate2")
STUB.unitGUIDs.nameplate3 = "Pet-0-5250-3065-77-646-0100000004"
STUB.fire("NAME_PLATE_UNIT_ADDED", "nameplate3")
target("Creature-0-5250-36-77-644-00000005")
STUB.loot = { { link = "item:2589", name = "Leinenstoff", src = "GameObject-0-5250-3065-77-1-0001" } }
STUB.fire("LOOT_OPENED")
assert(kills() == 1 and run().zuid == 41, "no creature of this copy's map: nothing changes")
-- a secret GUID: nothing
local keepPlain = NS.Plain
NS.Plain = function(v) if v == "SECRET" then return nil end return keepPlain(v) end
target("SECRET")
NS.Plain = keepPlain
assert(kills() == 1, "a secret GUID tells nothing")

---------------------------------------------------------------------------
-- out and back in within half an hour, someone else reset it: another zoneUID starts a fresh run
---------------------------------------------------------------------------
enter(OUT)
STUB.tick(300)
enter(THANES)
assert(kills() == 1, "back soon: the old run still")
local at = run().at
STUB.tick(5)
STUB.unitGUIDs.nameplate1 = "Creature-0-5250-3065-42-644-00000011"
STUB.fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
assert(kills() == 0 and run().zuid == 42 and run().at > at, "a new copy: a fresh run with its copy")
assert(select(3, R.CopyInfo()) == 1, "one new copy counted")
local _, last = R.CopyInfo()
assert(last.zuid == 42 and last.source == "nameplate" and last.npc == 644 and last.server == 5250, "the last creature read")
kill(E1)
kill(E2)
assert(kills() == 2, "the new run counts")
-- the loot window of the new copy keeps it; one of yet another copy starts again
STUB.loot = { { link = "item:2589", name = "Leinenstoff", src = "Creature-0-5250-3065-42-644-00000012" } }
STUB.fire("LOOT_OPENED")
assert(kills() == 2)
STUB.loot = { { link = "item:2589", name = "Leinenstoff", src = "Creature-0-5250-3065-43-644-00000013" } }
STUB.fire("LOOT_OPENED")
assert(kills() == 0 and run().zuid == 43, "a loot source of another copy")
STUB.loot = {}

---------------------------------------------------------------------------
-- the reset line forgets the copy; a reload keeps it; the saved field is checked
---------------------------------------------------------------------------
_G.INSTANCE_RESET_SUCCESS = "%s has been reset."
STUB.fire("CHAT_MSG_SYSTEM", "Halle der Thane has been reset.")
assert(run().zuid == nil, "the reset line: the copy is learned again")
target("Creature-0-5250-3065-50-644-00000021")
kill(E1)
STUB.fire("PLAYER_ENTERING_WORLD", false, true)
assert(run().zuid == 50 and kills() == 1, "a reload keeps run and copy")
run().zuid = "x"
NS.BisMigrate(AmisiaDB)
assert(run().zuid == nil, "a bad saved copy goes")
run().zuid = 3.5
NS.BisMigrate(AmisiaDB)
assert(run().zuid == nil, "no fraction")
run().zuid = 50
NS.BisMigrate(AmisiaDB)
assert(run().zuid == 50, "a good one stays")

---------------------------------------------------------------------------
-- a world move: the creatures in view tell nothing for ten seconds, the copy is learned again
---------------------------------------------------------------------------
STUB.fire("SHARD_TRANSFER")
assert(select(4, R.CopyInfo()) == "quiet")
target("Creature-0-5250-3065-51-644-00000031")
assert(kills() == 1 and run().zuid == nil, "quiet after the move")
STUB.tick(11)
target("Creature-0-5250-3065-51-644-00000032")
assert(kills() == 1 and run().zuid == 51, "after the move the copy is learned, the run stays")

---------------------------------------------------------------------------
-- a map of several dungeons (D-106), a raid, the open world: no check
---------------------------------------------------------------------------
enter(SM)
assert(select(4, R.CopyInfo()) == "several")
target("Creature-0-5250-189-60-3983-00000041")
STUB.fire("ENCOUNTER_END", 444, "Interrogator Vishas", 1, 5, 1)
target("Creature-0-5250-189-61-4543-00000042")
assert(run().zuid == nil and run().enc[444], "several dungeons on the map: the wings' copies end nothing")
local MC = { name = "Geschmolzener Kern", type = "raid", id = 409 }
enter(MC)
target("Creature-0-5250-409-70-12118-00000051")
target("Creature-0-5250-409-71-12118-00000052")
assert(run().zuid == nil and select(4, R.CopyInfo()) == "outside", "a raid: no check")
enter(OUT)
target("Creature-0-5250-0-80-299-00000061")
assert(run().zuid == nil, "the open world: no check")
