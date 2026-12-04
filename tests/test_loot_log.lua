-- The loot log (F-261, D-194): what is recorded where (record.lootLog), the boss of a recent kill, the
-- lines that are no loot, the cap, the shaping of a saved list, and the page Beute (search, quality, CSV,
-- Leeren).
local LL = NS.LootLog
local function has(s, part) return type(s) == "string" and s:find(part, 1, true) ~= nil end
local function loot(text) STUB.fire("CHAT_MSG_LOOT", text, "", "", "", "") end
local function list() return LL.List() end

local glaive = STUB.item(32837, "Warglaive of Azzinoth", 5)
local helm = STUB.item(30000, "Blauer Helm", 3)
local cloak = STUB.item(30001, "Episch, mit Komma", 4)
local green = STUB.item(30002, "Grüner Ring", 2)

assert(LL.Mode() == "raid", "default: in raids")
STUB.instance = { name = "Black Temple", type = "raid", id = 564 }

-- a kill, then the boss's loot
STUB.fire("ENCOUNTER_END", 609, "Illidan Stormrage", 4, 25, 1)
loot("Fraktur receives loot: " .. glaive .. ".")
loot("You receive loot: " .. helm .. "x2.")
assert(#list() == 2, "two items: " .. #list())
local e = list()[1]
assert(e.who == "Fraktur" and e.id == 32837 and e.q == 5 and e.boss == "Illidan Stormrage" and e.zone == "Black Temple", "the glaive")
assert(e.nm == "Warglaive of Azzinoth" and e.n == 1 and e.t == STUB.now, "name, count, time")
e = list()[2]
assert(e.who == NS.UnitFullName("player") and e.n == 2 and e.q == 3, "own loot x2")

-- no loot: green, a pushed line (quest reward, purchase), a disenchanting result, a secret line
loot("Fraktur receives loot: " .. green .. ".")
loot("Fraktur receives item: " .. glaive .. ".")
loot("You receive item: " .. helm .. ".")
loot("Fraktur receives loot: " .. STUB.item(20725, "Nexus Crystal", 4) .. ".")
local secretLine = "Chorf receives loot: " .. glaive .. "."
STUB.secret[secretLine] = true
loot(secretLine)
STUB.secret[secretLine] = nil
assert(#list() == 2, "nothing new: " .. #list())

-- a wipe is no kill, and a kill long ago names no boss
STUB.tick(301)
loot("Chorf receives loot: " .. cloak .. ".")
assert(list()[3].boss == nil and list()[3].zone == "Black Temple", "no boss after five minutes")
STUB.fire("ENCOUNTER_END", 610, "Shade of Akama", 4, 25, 0)
loot("Chorf receives loot: " .. cloak .. ".")
assert(list()[4].boss == nil, "a wipe names no boss")
-- a kill in another instance names no boss here
STUB.instance = { name = "Hyjal", type = "raid", id = 534 }
STUB.fire("BOSS_KILL", 618, "Archimonde")
STUB.instance = { name = "Black Temple", type = "raid", id = 564 }
loot("Chorf receives loot: " .. cloak .. ".")
assert(list()[5].boss == nil, "another instance's kill")
assert(#list() == 5)

-- where: a dungeon only from "dungeon" on, the world only "always"
STUB.instance = { name = "Deadmines", type = "party", id = 36 }
loot("Fraktur receives loot: " .. helm .. ".")
assert(#list() == 5, "dungeon not recorded in mode raid")
NS.Set("record.lootLog", "dungeon")
STUB.fire("BOSS_KILL", 1, "Edwin VanCleef")
loot("Fraktur receives loot: " .. helm .. ".")
assert(#list() == 6 and list()[6].boss == "Edwin VanCleef" and list()[6].zone == "Deadmines", "dungeon recorded with its boss")
STUB.instance = { name = "Elwynn", type = "none", id = 0 }
loot("Fraktur receives loot: " .. helm .. ".")
assert(#list() == 6, "world not recorded in mode dungeon")
NS.Set("record.lootLog", "always")
loot("Fraktur receives loot: " .. helm .. ".")
assert(#list() == 7 and list()[7].zone == "Elwynn", "world recorded in mode always")
NS.Set("record.lootLog", "raid")
STUB.instance = { name = "Black Temple", type = "raid", id = 564 }

-- the page
NS.ShowPage("lootlog")
assert(NS.CurrentPage() == "lootlog", "the page opens")
local f = NS.PageFrame("lootlog")
NS.Refresh()
local function rows()
    local out = {}
    for _, r in ipairs(f.list.rows) do if r:IsShown() then out[#out + 1] = r end end
    return out
end
assert(#rows() == 7, "seven rows: " .. #rows())
assert(has(rows()[1].who:GetText(), "Fraktur") and has(rows()[1].boss:GetText(), "Elwynn"), "newest first, the zone grey without a boss")
assert(has(rows()[7].what:GetText(), "Warglaive of Azzinoth") and has(rows()[7].what:GetText(), "|cffff8000"), "legendary colour")
assert(rows()[7].boss:GetText() == "Illidan Stormrage", "the boss")
assert(has(rows()[6].what:GetText(), "x2"), "the count")
assert(has(f.state:GetText(), "7 von 7"), f.state:GetText())
assert(not f.empty:IsShown())

-- search and quality
f.search:SetText("chorf")
f.search:GetScript("OnEnterPressed")(f.search)
assert(#rows() == 3, "Chorf's three: " .. #rows())
assert(has(f.state:GetText(), "3 von 7"), f.state:GetText())
f.search:SetText("chorf black")
f.search:GetScript("OnEnterPressed")(f.search)
assert(#rows() == 3, "both words")
f.search:SetText("niemand")
f.search:GetScript("OnEnterPressed")(f.search)
assert(#rows() == 0 and f.empty:IsShown(), "nothing found")
f.search:SetText("")
f.search:GetScript("OnEnterPressed")(f.search)
f.quality.onPick(5)
assert(#rows() == 1, "legendary only: " .. #rows())
f.quality.onPick(4)
assert(#rows() == 4, "epic and better: " .. #rows())
f.quality.onPick(3)
assert(#rows() == 7)

-- CSV: the shown rows, a field with a comma in quotes
f.csv:Click()
assert(f.csvArea:IsShown() and not f.list:IsShown(), "the CSV view")
local csv = f.csvArea.box:GetText()
local lines = {}
for l in csv:gmatch("[^\n]+") do lines[#lines + 1] = l end
assert(#lines == 8, "head and seven lines: " .. #lines)
assert(lines[1] == "Wann,Spieler,Item,ItemID,Anzahl,Qualität,Boss,Instanz", lines[1])
assert(has(csv, ",Warglaive of Azzinoth,32837,1,") and has(csv, ",Illidan Stormrage,Black Temple"), csv)
assert(has(csv, '"Episch, mit Komma"'), "quoted comma")
assert(has(f.csv:GetText(), "Liste"))
f.csv:Click()
assert(f.list:IsShown() and not f.csvArea:IsShown(), "back to the list")

-- the cap
for i = 1, LL.MAX + 5 do loot("Fraktur receives loot: " .. helm .. ".") end
assert(#list() == LL.MAX, "capped: " .. #list())
assert(list()[1].id == 30000, "the oldest went first")

-- Leeren after asking
f.clear:Click()
local c = _G.AmisiaConfirmFrame
assert(c and c:IsShown(), "asks first")
c.ok:Click()
assert(#list() == 0, "cleared")
NS.Refresh()
assert(f.empty:IsShown() and not f.clear:IsEnabled(), "empty, Leeren off")

-- a saved list is shaped: bad entries drop out, long texts are cut
AmisiaDB.lootLog = { v = 1, list = { "x", { t = 1, id = 5 }, { t = 2, who = "Kim", id = 7, n = -3, boss = ("B"):rep(300), q = 4 } } }
assert(#list() == 1, "one good entry")
assert(list()[1].n == 1 and #list()[1].boss == 64, "count and length")
AmisiaDB.lootLog = "kaputt"
assert(#list() == 0 and AmisiaDB.lootLog.v == 1, "a broken value starts afresh")
