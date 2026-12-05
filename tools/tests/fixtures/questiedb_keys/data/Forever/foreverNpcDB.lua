-- AUTO GENERATED FILE! DO NOT EDIT!
-- A small cut of QuestieDB's data/Forever/foreverNpcDB.lua (its format of 2026-11-20): the
-- givers and NPCs of the keys' steps (tools/tests/test_build_dungeons.py, F-266).

---@type QuestieDB
local QuestieDB = QuestieLoader:ImportModule("QuestieDB");

QuestieDB.npcKeys = {
    ['name'] = 1, -- string
    ['minLevelHealth'] = 2, -- int
    ['maxLevelHealth'] = 3, -- int
    ['minLevel'] = 4, -- int
    ['maxLevel'] = 5, -- int
    ['rank'] = 6, -- int
    ['spawns'] = 7, -- table {[zoneID(int)] = {coordPair(floatVector2D),...},...}
    ['waypoints'] = 8, -- table
    ['zoneID'] = 9, -- guess as to where this NPC is most common
    ['questStarts'] = 10, -- table {questID(int),...}
    ['questEnds'] = 11, -- table {questID(int),...}
    ['factionID'] = 12, -- int
    ['friendlyToFaction'] = 13, -- string, "A" and/or "H"
    ['subName'] = 14, -- string
    ['npcFlags'] = 15, -- int
}

QuestieDB.npcData = [[return {
[2198] = {'Crier Goodman',1000,1000,40,40,0,{[1519]={{56.39,74.09}}},nil,1519,{5066},nil,12,"A",nil,2},
[10877] = {'Courier Hammerfall',1000,1000,40,40,0,{[1537]={{55.92,81.39}}},nil,1537,{5090},nil,12,"A",nil,2},
[10838] = {'Commander Ashlam Valorfist',1000,1000,60,60,0,{[28]={{42.7,84.03}}},nil,28,{5092},{5092},12,"A",nil,2},
[5411] = {'Krinkle Goodsteel',1000,1000,45,45,0,{[440]={{51.46,28.81}}},nil,440,{5801},nil,35,"AH",nil,2},
[11056] = {'Alchemist Arbington',1000,1000,60,60,0,{[28]={{42.66,83.77}}},nil,28,{5505},{5505},12,"A",nil,2},
[6235] = {'Electrocutioner 6000',5000,5000,32,32,1,{[721]={{-1,-1}}},nil,721,nil,nil,14,nil,nil,0},
}]]
