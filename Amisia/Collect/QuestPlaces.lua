-- Amisia quest places (F-246 step 2, D-178): where an objective of a dungeon quest moved on, as this client saw
-- it. The quest data knows the objectives outside the instance only where its open source names them (about
-- half the dungeon quests, Uldaman hardly at all); this fills the rest from play. When the count of an objective of a
-- dungeon quest in the log goes up (a relic picked up, a mob killed, a place reached), the place is kept with
-- the objective's text: "m<uiMapID>" of the zone in the open world, "i<instance map id>" inside an instance.
--
-- AmisiaDB.questPlaces = { [questID] = { d = day (ns.DropsToday), p = { ["m1428"] = "Thaurissan-Relikt", ... } } }:
-- at most LIM.places places per quest (the first seen stay), LIM.quests quests (the oldest day goes first).
-- Own data only, nothing of it is sent; tools/build_dungeonquests.py joins it into tools/quest_obs.json and from
-- there into fields 25 and 26 of Data/DungeonQuestData.lua. Only while the quests are recorded (collect.quests).
local ADDON, ns = ...
ns.Load(function()

local QP = {}
ns.QuestPlaces = QP

local LIM = { quests = 400, places = 4, text = 80, gap = 0.5, objectives = 10 }
QP.LIMITS = LIM
local MAX_ID = 9999999

local int = ns.Int
local report = ns.ReportError

-- A place key: "m" (a zone of the open world) or "i" (an instance map) and its id.
local function keyOk(k) return type(k) == "string" and k:match("^[mi]%d%d?%d?%d?%d?%d?$") ~= nil end

-- The objective's text without its count ("Thaurissan-Relikt: 1/1", "3/10 Gegner getötet"), no "|", no control
-- characters, at most LIM.text bytes cut at a whole character; nil when nothing is left.
function QP.CleanText(t)
    t = ns.Plain(t)
    if type(t) ~= "string" then return nil end
    t = t:gsub("[%c|]", " "):gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", ""):gsub("^%s*%d+%s*/%s*%d+%s*", "")
    t = t:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if #t > LIM.text then
        t = t:sub(1, LIM.text)
        -- never end inside a UTF-8 character
        while #t > 0 and t:byte(#t) >= 0x80 and t:byte(#t) < 0xC0 do t = t:sub(1, -2) end
        if #t > 0 and t:byte(#t) >= 0xC0 then t = t:sub(1, -2) end
    end
    return t ~= "" and t or nil
end

-- Called on ADDON_LOADED: AmisiaDB.questPlaces with valid entries only, within the limits.
function QP.Migrate(root)
    local t = type(root.questPlaces) == "table" and root.questPlaces or {}
    local drop = {}
    for qid, e in pairs(t) do
        local ok = int(qid, 1, MAX_ID) and type(e) == "table" and int(e.d, 0, 99999) and type(e.p) == "table"
        if ok then
            local n, bad = 0, {}
            for k, v in pairs(e.p) do
                if keyOk(k) and type(v) == "string" and QP.CleanText(v) == v then n = n + 1 else bad[#bad + 1] = k end
            end
            for _, k in ipairs(bad) do e.p[k] = nil end
            ok = n > 0 and n <= LIM.places
            for k in pairs(e) do if k ~= "d" and k ~= "p" then ok = false end end
        end
        if not ok then drop[#drop + 1] = qid end
    end
    for _, k in ipairs(drop) do t[k] = nil end
    root.questPlaces = t
    return t
end

local function db()
    if not AmisiaDB then return nil end
    if type(AmisiaDB.questPlaces) ~= "table" then QP.Migrate(AmisiaDB) end
    return AmisiaDB.questPlaces
end

-- Whether a quest is one of the dungeon quests of the quest data (its field 11, the dungeon key).
local function dungeonQuest(qid)
    local dq = ns.DUNGEON_QUESTS
    local r = type(dq) == "table" and type(dq.Q) == "table" and dq.Q[qid] or nil
    return type(r) == "table" and type(r[11]) == "string"
end

-- Where the player is: "i<instance map>" in a dungeon or raid, else "m<zone>" (the map walked up to its zone);
-- nil when the client does not say.
function QP.Here()
    local inside, kind = IsInInstance()
    if ns.Plain(inside) == true and (kind == "party" or kind == "raid") then
        local id = tonumber(ns.Plain((select(8, GetInstanceInfo()))))
        return int(id, 1, 999999) and ("i" .. id) or nil
    end
    local C = _G.C_Map
    if type(C) ~= "table" or type(C.GetBestMapForUnit) ~= "function" then return nil end
    local map = tonumber(ns.Plain(C.GetBestMapForUnit("player")))
    local seen = 0
    while map and map > 0 and seen < 8 do
        local info = type(C.GetMapInfo) == "function" and C.GetMapInfo(map) or nil
        if type(info) ~= "table" then break end
        local mt = tonumber(info.mapType)
        if mt == 3 then break end                         -- a zone
        if mt and mt < 3 then return nil end              -- a continent or the world: no zone
        map = tonumber(info.parentMapID)
        seen = seen + 1
    end
    return int(map, 1, 999999) and ("m" .. map) or nil
end

-- Keeps a place with its objective text for a quest; the first LIM.places places stay. true on a change.
function QP.Record(qid, place, text)
    qid = tonumber(qid)
    text = QP.CleanText(text)
    if not int(qid, 1, MAX_ID) or not keyOk(place) or not text then return false end
    local t = db()
    if not t then return false end
    local e = t[qid]
    if not e then
        -- room for one more: the quest seen longest ago goes
        local n, oldest, oldDay = 0, nil, math.huge
        for k, v in pairs(t) do
            n = n + 1
            if v.d < oldDay or (v.d == oldDay and k < oldest) then oldest, oldDay = k, v.d end
        end
        if n >= LIM.quests and oldest then t[oldest] = nil end
        e = { d = 0, p = {} }
        t[qid] = e
    end
    e.d = ns.DropsToday and ns.DropsToday() or e.d
    if e.p[place] then return false end
    local n = 0
    for _ in pairs(e.p) do n = n + 1 end
    if n >= LIM.places then return false end
    e.p[place] = text
    return true
end

-- What is kept for a quest: { [place] = text } or nil.
function QP.Get(qid)
    local t = db()
    local e = t and t[tonumber(qid)]
    return e and e.p or nil
end

---------------------------------------------------------------------------
-- The observer
---------------------------------------------------------------------------

local function recording() return AmisiaDB ~= nil and ns.Get("collect.quests") end

-- The quest ids in the log (the mainline log first, else the classic one).
local function logQuests()
    local out, Q = {}, _G.C_QuestLog
    if type(Q) == "table" and type(Q.GetNumQuestLogEntries) == "function" and type(Q.GetInfo) == "function" then
        local n = tonumber(ns.Plain(Q.GetNumQuestLogEntries())) or 0
        for i = 1, math.min(n, 60) do
            local info = Q.GetInfo(i)
            local id = type(info) == "table" and not info.isHeader and tonumber(ns.Plain(info.questID)) or nil
            if id and id > 0 then out[#out + 1] = id end
        end
    elseif type(_G.GetNumQuestLogEntries) == "function" and type(_G.GetQuestLogTitle) == "function" then
        local n = tonumber(ns.Plain((_G.GetNumQuestLogEntries()))) or 0
        for i = 1, math.min(n, 60) do
            local _, _, _, header, _, _, _, id = _G.GetQuestLogTitle(i)
            id = tonumber(ns.Plain(id))
            if not ns.Plain(header) and id and id > 0 then out[#out + 1] = id end
        end
    end
    return out
end

-- The objectives of a quest in the log: { { text, count }, ... } (count: done so far; a finished objective of
-- one counts 1).
local function objectives(qid)
    local out, Q = {}, _G.C_QuestLog
    local list = type(Q) == "table" and type(Q.GetQuestObjectives) == "function" and Q.GetQuestObjectives(qid) or nil
    if type(list) == "table" then
        for i = 1, math.min(#list, LIM.objectives) do
            local o = list[i]
            if type(o) == "table" then
                local n = tonumber(ns.Plain(o.numFulfilled)) or (ns.Plain(o.finished) == true and 1 or 0)
                out[i] = { text = ns.Plain(o.text), count = n }
            end
        end
    end
    return out
end

local counts = {}   -- [questID] = { [objective] = count last seen } (this session)

-- Looks at the dungeon quests in the log: an objective whose count went up since the last look gives the place.
function QP.Look()
    if not recording() then return end
    local here
    local now = {}
    for _, qid in ipairs(logQuests()) do
        if dungeonQuest(qid) then
            local last = counts[qid]
            local cur = {}
            for i, o in ipairs(objectives(qid)) do
                cur[i] = o.count
                if last and last[i] and o.count > last[i] and o.text then
                    here = here or QP.Here()
                    if here then QP.Record(qid, here, o.text) end
                end
            end
            now[qid] = cur
        end
    end
    counts = now
end

-- QUEST_LOG_UPDATE comes in bursts: one look LIM.gap seconds after the first of them.
local pending = false
local function soon()
    if pending then return end
    pending = true
    C_Timer.After(LIM.gap, function()
        pending = false
        local ok, err = pcall(QP.Look)
        if not ok then report(err) end
    end)
end

ns.OnEvent("QUEST_LOG_UPDATE", soon)
ns.OnEvent("PLAYER_ENTERING_WORLD", soon)
ns.OnEvent("ADDON_LOADED", function(name)
    if name == ns.ADDON and AmisiaDB then QP.Migrate(AmisiaDB) end
end)
end)
