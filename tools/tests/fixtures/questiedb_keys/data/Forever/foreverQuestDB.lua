-- AUTO GENERATED FILE! DO NOT EDIT!
-- A small cut of QuestieDB's data/Forever/foreverQuestDB.lua (its format of 2026-11-20, the first 17 keys): the
-- quests of the keys' steps (tools/tests/test_build_dungeons.py, F-266).

---@type QuestieDB
local QuestieDB = QuestieLoader:ImportModule("QuestieDB");

QuestieDB.questKeys = {
    ['name'] = 1, -- string
    ['startedBy'] = 2, -- table
    ['finishedBy'] = 3, -- table
    ['requiredLevel'] = 4, -- int
    ['questLevel'] = 5, -- int
    ['requiredRaces'] = 6, -- bitmask
    ['requiredClasses'] = 7, -- bitmask
    ['objectivesText'] = 8, -- table: {string,...}
    ['triggerEnd'] = 9, -- table
    ['objectives'] = 10, -- table
    ['sourceItemId'] = 11, -- int
    ['preQuestGroup'] = 12, -- table
    ['preQuestSingle'] = 13, -- table
    ['childQuests'] = 14, -- table
    ['inGroupWith'] = 15, -- table
    ['exclusiveTo'] = 16, -- table
    ['zoneOrSort'] = 17, -- int, >0: AreaTable.dbc ID; <0: QuestSort.dbc ID
}

QuestieDB.questData = [[return {
[5066] = {"A Call to Arms: The Plaguelands!",{{2198}},{{10838}},50,50,77,nil,{"Report."},nil,nil,nil,nil,nil,nil,nil,{5090},1519},
[5090] = {"A Call to Arms: The Plaguelands!",{{10877}},{{10838}},50,50,77,nil,{"Report."},nil,nil,nil,nil,nil,nil,nil,{5066},1537},
[5092] = {"Clear the Way",{{10838}},{{10838}},50,52,77,nil,{"Kill."},nil,nil,nil,nil,{5066,5090},nil,nil,nil,28},
[5801] = {"Fire Plume Forged",{{5411}},{{11056}},55,57,0,nil,{"Forge."},nil,nil,14644,nil,{5092},nil,nil,nil,440},
[5505] = {"The Key to Scholomance",{{11056}},{{11056}},55,60,77,nil,{"Done."},nil,nil,nil,nil,{5801},nil,nil,nil,28},
[5096] = {"Scarlet Diversions",{{10837}},{{10837}},50,53,178,nil,{"Burn."},nil,nil,nil,nil,nil,nil,nil,nil,28},
}]]
