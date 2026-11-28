-- F-246 (D-178): dungeon quests whose objectives lie outside the instance (fields 25 and 26 of
-- DungeonQuestData.lua). The quest node carries them; the row's start column marks "nur draußen" (no
-- objective inside) or "auch draußen" while the quest is still to do; the tooltip names each objective
-- with its zone (the item's name in the client's language, another instance by its name, "anderswo"
-- without either); the header counts the quests still to do that need something outside.
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function plain(t) return (tostring(t or ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local L = NS.L
local Dn = NS.Dungeons
local realQuests = NS.DUNGEON_QUESTS

STUB.class, STUB.level, STUB.faction = "WARRIOR", 55, "Alliance"
STUB.instance = { name = "Burning Steppes", type = "none", id = 0 }
STUB.maps[1428] = { name = "Brennende Steppe", mapType = 3 }
STUB.maps[1427] = { name = "Sengende Schlucht", mapType = 3 }
NS.Map._reset()
NS.DUNGEON_QUESTS = {
    built = "test", source = "test",
    D = { brd = { 3701, 4022, 4081, 6644 } },
    Q = {
        -- only outside: the relic in the Burning Steppes
        [3701] = { "The Smoldering Ruins of Thaurissan", 50, 52, "", 0, "O", "Royal Historian Archesonus", "1428:3800:5400", nil, nil,
                   "brd", nil, nil, nil, nil, nil, 0, 0, nil, nil, nil, nil, nil, nil, { { 1428, "Thaurissan Relic" } }, true },
        -- also outside: an item the client names, and one in another instance
        [4022] = { "A Taste of Flame", 52, 58, "", 0, "O", "Cyrus Therepentous", "1428:9480:3150", nil, nil,
                   "brd", nil, nil, nil, nil, nil, 0, 0, nil, nil, nil, nil, nil, nil,
                   { { 1427, "Black Dragonflight Molt", 10575 }, { 0, "Skin of Shadow", 12753, "deadmines" }, { 0, "Lava Core", 17011 } } },
        -- nothing outside
        [4081] = { "KILL ON SIGHT: Dark Iron Dwarves", 48, 52, "A", 0, "O", "Marshal Maxwell", "1428:8400:6900", nil, nil, "brd" },
        -- done: no mark, not counted
        [6644] = { "Favor Amongst the Brotherhood, Lava Core", 55, 60, "", 0, "O", "Lokhtos", "1428:3800:5400", nil, nil,
                   "brd", nil, nil, nil, nil, nil, 0, 0, nil, nil, nil, nil, nil, nil, { { 1428, "Lava Core", 17011 } }, true },
    },
}
STUB.questsDone = STUB.questsDone or {}
STUB.questsDone[6644] = true
NS.GEAR = { built = "test-outside", Z = {}, I = {}, S = {} }
NS.Gear._reset()
NS.BisBump()
local itemName = C_Item.GetItemNameByID
C_Item.GetItemNameByID = function(id) if id == 10575 then return "Mauser des schwarzen Drachenschwarms" end end

local function questOf(qid)
    for _, q in ipairs((NS.DungeonQuests("brd"))) do if q.qid == qid then return q end end
end

-- the nodes
local relic, flame, kos, done = questOf(3701), questOf(4022), questOf(4081), questOf(6644)
assert(relic and flame and kos and done, "the quests are in the list")
assert(relic.outsideOnly == true and #relic.outside == 1 and relic.outside[1].map == 1428)
assert(flame.outsideOnly == nil and #flame.outside == 3 and flame.outside[2].dungeon == "deadmines" and flame.outside[2].map == nil)
assert(kos.outside == nil and Dn.QuestOutside(kos) == nil and Dn.QuestOutsideMark(kos) == "", "nothing outside: nothing")
assert(Dn.QuestOutsideMark(relic) == L["nur draußen"] and Dn.QuestOutsideMark(flame) == L["auch draußen"])
local lines = Dn.QuestOutside(flame)
assert(lines[1] == "Mauser des schwarzen Drachenschwarms (Sengende Schlucht)", "the client's item name, the zone: " .. lines[1])
assert(has(lines[2], "Skin of Shadow (") and not has(lines[2], L["anderswo"]), "another instance by its name: " .. lines[2])
assert(lines[3] == "Lava Core (" .. L["anderswo"] .. ")", lines[3])
assert(Dn.QuestOutside(relic)[1] == "Thaurissan Relic (Brennende Steppe)", Dn.QuestOutside(relic)[1])

-- the page: the marks, the tooltip, the header
AmisiaDB.settings.bis = AmisiaDB.settings.bis or {}
AmisiaDB.settings.bis.dpart = "quests"
NS.ShowDungeon("brd")
local B = NS.PageFrame("dungeons")
local rows = {}
for _, r in ipairs(B.detail.rows) do if r.item and r.item.qid then rows[r.item.qid] = r end end
assert(rows[3701] and rows[4022] and rows[4081] and rows[6644])
assert(plain(rows[3701].rate:GetText()):find("^" .. L["nur draußen"] .. " · "), plain(rows[3701].rate:GetText()))
assert(plain(rows[4022].rate:GetText()):find("^" .. L["auch draußen"]), plain(rows[4022].rate:GetText()))
assert(not has(plain(rows[4081].rate:GetText()), "draußen") and not has(plain(rows[4081].rate:GetText()), "outside"), "no mark without objectives outside")
assert(not has(plain(rows[6644].rate:GetText()), "draußen") and not has(plain(rows[6644].rate:GetText()), "outside"), "done: no mark")
local head = plain(B.header.ButtonText:GetText())
assert(head == "Quests  " .. L["%d brauchen etwas außerhalb"]:format(2), head)

local tipLines, addLine0, addDouble0 = {}, GameTooltip.AddLine, GameTooltip.AddDoubleLine
GameTooltip.AddLine = function(_, t) tipLines[#tipLines + 1] = t end
GameTooltip.AddDoubleLine = function(_, l, r) tipLines[#tipLines + 1] = tostring(l) .. " | " .. tostring(r) end
rows[3701].scripts.OnEnter(rows[3701])
GameTooltip.AddLine, GameTooltip.AddDoubleLine = addLine0, addDouble0
local tip = table.concat(tipLines, "\n")
assert(has(tip, L["Draußen: %s"]:format("Thaurissan Relic (Brennende Steppe)")), tip)
rows[3701].scripts.OnLeave(rows[3701])

-- the relic done: one fewer in the header
STUB.questsDone[3701] = true
NS.BisBump()
NS.ShowDungeon("brd")
head = plain(B.header.ButtonText:GetText())
assert(head == "Quests  " .. L["%d brauchen etwas außerhalb"]:format(1), head)
STUB.questsDone[3701], STUB.questsDone[6644] = nil, nil

C_Item.GetItemNameByID = itemName
NS.DUNGEON_QUESTS = realQuests
NS.BisBump()
print("test_dungeon_quests_outside ok")
