-- F-246 step 2 (D-178): where an objective of a dungeon quest moved on. A dungeon quest in the log whose objective
-- count goes up gives the place with the objective's text (without its count): "m<zone>" in the open world (a
-- sub-zone's map walked up to its zone), "i<instance map>" in a dungeon. The first look only learns the counts;
-- other quests are not kept; four places per quest; nothing while collect.quests is off; the load check.
local QP = NS.QuestPlaces
local realQuests = NS.DUNGEON_QUESTS

NS.DUNGEON_QUESTS = { built = "test", source = "test", D = { brd = { 3701 } }, Q = {
    [3701] = { "The Smoldering Ruins of Thaurissan", 50, 52, "", 0, "O", nil, nil, nil, nil, "brd" },
    [3702] = { "A pre-quest", 50, 52, "", 0, "O" } } }

-- the quest log: entries and objectives the test sets
local log = { 3701, 3702, 999 }
local obj = { [3701] = { { text = "Thaurissan-Relikt: 0/1", numFulfilled = 0, numRequired = 1 },
                         { text = "Gegner getötet: 2/10", numFulfilled = 2, numRequired = 10 } },
              [3702] = { { text = "Etwas: 0/1", numFulfilled = 0 } }, [999] = { { text = "Fremd: 0/1", numFulfilled = 0 } } }
C_QuestLog.GetNumQuestLogEntries = function() return #log end
C_QuestLog.GetInfo = function(i) return { questID = log[i], isHeader = false } end
C_QuestLog.GetQuestObjectives = function(id) return obj[id] end

STUB.instance = { name = "Burning Steppes", type = "none", id = 0 }
STUB.maps[1428] = { name = "Brennende Steppe", mapType = 3, parent = 1415 }
STUB.maps[1415] = { name = "Östliche Königreiche", mapType = 2 }
STUB.maps[9001] = { name = "Ruinen von Thaurissan", mapType = 5, parent = 1428 }
STUB.place.map = 9001

AmisiaDB.questPlaces = nil
QP.Look()
assert(next(QP.Migrate(AmisiaDB)) == nil, "the first look only learns the counts")

-- the relic picked up in the Burning Steppes (the sub-zone's map walked up to its zone)
obj[3701][1].numFulfilled, obj[3701][1].text = 1, "Thaurissan-Relikt: 1/1"
obj[3702][1].numFulfilled, obj[999][1].numFulfilled = 1, 1
QP.Look()
local p = QP.Get(3701)
assert(p and p.m1428 == "Thaurissan-Relikt", "the zone and the text without its count")
assert(QP.Get(3702) == nil and QP.Get(999) == nil, "only dungeon quests")

-- a kill inside the dungeon
STUB.instance = { name = "Blackrock Depths", type = "party", id = 230 }
obj[3701][2].numFulfilled, obj[3701][2].text = 3, "Gegner getötet: 3/10"
QP.Look()
assert(QP.Get(3701).i230 == "Gegner getötet", "inside: the instance map")
assert(AmisiaDB.questPlaces[3701].d == NS.DropsToday())

-- no change: nothing new; the same place again: kept once
QP.Look()
obj[3701][2].numFulfilled = 4
QP.Look()
local n = 0
for _ in pairs(QP.Get(3701)) do n = n + 1 end
assert(n == 2)

-- recording off: nothing
NS.Set("collect.quests", false)
STUB.instance = { name = "Searing Gorge", type = "none", id = 0 }
STUB.maps[1427] = { name = "Sengende Schlucht", mapType = 3 }
STUB.place.map = 1427
obj[3701][2].numFulfilled = 5
QP.Look()
assert(QP.Get(3701).m1427 == nil, "collect.quests off")
NS.Set("collect.quests", true)

-- texts: counts in front, long texts cut at a whole character, "|" gone
assert(QP.CleanText("3/10 Anvilrage-Wache getötet") == "Anvilrage-Wache getötet")
assert(QP.CleanText("a|cffff0000b: 1/2") == "a cffff0000b")
local long = QP.CleanText(string.rep("ä", 60))
assert(#long <= QP.LIMITS.text and long:match("^[\195\164]+$") and #long % 2 == 0, "a whole character")
assert(QP.CleanText("0/1") == nil)

-- four places per quest; the oldest quest goes when the store is full
for i = 1, 4 do QP.Record(4000, "m" .. (1400 + i), "Ziel") end
assert(QP.Record(4000, "m1499", "Ziel") == false)
local lim = QP.LIMITS.quests
QP.LIMITS.quests = 2
AmisiaDB.questPlaces[3701].d = 1
QP.Record(4001, "m1428", "Ziel")
assert(AmisiaDB.questPlaces[3701] == nil and AmisiaDB.questPlaces[4001], "the quest seen longest ago went")
QP.LIMITS.quests = lim

-- the load check
AmisiaDB.questPlaces = { [1] = { d = 3, p = { m1428 = "ok", x5 = "bad key", i230 = "a|b" } }, [2] = { d = 3, p = {} },
    [3] = { d = 3, p = { m1 = "x" }, extra = 1 }, bad = { d = 3, p = { m1 = "x" } } }
QP.Migrate(AmisiaDB)
local t = AmisiaDB.questPlaces
assert(t[1] and t[1].p.m1428 == "ok" and t[1].p.x5 == nil and t[1].p.i230 == nil, "bad places dropped")
assert(t[2] == nil and t[3] == nil and t.bad == nil, "empty, extra fields, bad ids")

NS.DUNGEON_QUESTS = realQuests
C_QuestLog.GetNumQuestLogEntries, C_QuestLog.GetInfo, C_QuestLog.GetQuestObjectives = nil, nil, nil
print("quest places ok")
