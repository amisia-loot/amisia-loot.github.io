-- What the talents say about gear (F-378, D-288): which spec the character plays, and what its talents change about the
-- worth of stats (hit, stronger crits, the off hand, attributes in percent, intellect or spirit as power). The talents that
-- count stand in GearWeights.lua (TAL, from tools/talent_model.py); the ranks come from the client (C_ClassTalents,
-- C_Traits), read once per change. Without an answer the talents usual at the level count, as in the planner's weights.
local ADDON, ns = ...
ns.Load(function()

local Gear = ns.Gear
local OT = {}
ns.OwnTalents = OT

local FIRST_POINT, ROW_POINTS, MAIN_POINTS = 9, 5, 31   -- as tools/talent_model.py

local function trees(class)
    local w = ns.GEAR_WEIGHTS
    return w and type(w.TAL) == "table" and w.TAL[class] or nil
end

-- The learnt ranks: { ranks = { [node] = n }, points = { a, b, c }, deep = { deepest row with a point per tree }, total },
-- nil when the client gives no answer. Kept until OT.Changed; an answer that cannot be the last word (no configuration yet at
-- login, nodes without an answer, no point from level 10 on) only for RETRY seconds.
local RETRY = 1
local read   -- nil: not asked, false: no answer
local askAgain   -- when an unsure answer is asked for again
local rev = 0
function OT.Changed() read, askAgain = nil, nil; rev = rev + 1 end
-- Whether the last answer may still change by itself: what rests on it is not to be kept.
function OT.Unsure() return askAgain ~= nil end
local function unsure(answer)
    read, askAgain = answer or false, (GetTime and GetTime() or 0) + RETRY
    return answer
end

function OT.Read()
    if askAgain and (GetTime and GetTime() or 0) >= askAgain then
        read, askAgain = nil, nil
        rev = rev + 1
    end
    if read ~= nil then return read or nil end
    local _, class = UnitClass("player")
    local t = trees(class)
    local CT, TR = _G.C_ClassTalents, _G.C_Traits
    if not t then return nil end
    if type(CT) ~= "table" or type(CT.GetActiveConfigID) ~= "function" or type(TR) ~= "table" or type(TR.GetNodeInfo) ~= "function" then
        read = false
        return nil
    end
    local ok, config = pcall(CT.GetActiveConfigID)
    config = ok and ns.Plain(config) or nil
    if not config then return unsure(nil) end
    local out = { ranks = {}, points = { 0, 0, 0 }, deep = { -1, -1, -1 }, total = 0 }
    local known, all = 0, 0
    for i, nodes in ipairs(t.trees) do
        for _, node in ipairs(nodes) do
            all = all + 1
            local got, info = pcall(TR.GetNodeInfo, config, node)
            local r = got and type(info) == "table" and ns.Plain(info.ranksPurchased) or nil
            if type(r) == "number" then
                known = known + 1
                if r > 0 then
                    out.ranks[node] = r
                    out.points[i], out.total = out.points[i] + r, out.total + r
                    out.deep[i] = math.max(out.deep[i], t.rows[node] or 0)
                end
            end
        end
    end
    if known == 0 then return unsure(nil) end
    if known < all or (out.total == 0 and (tonumber(ns.Plain(UnitLevel("player"))) or 1) > FIRST_POINT) then return unsure(out) end
    read = out
    return out
end

-- Whether the own character has a talent: true or false, nil when nobody knows (another class, no answer, no point yet).
function OT.Has(class, node)
    local _, own = UnitClass("player")
    local got = class == own and OT.Read() or nil
    if not got or got.total == 0 then return nil end
    return (got.ranks[node] or 0) > 0
end

-- The spec key the talents name, nil without points or without an answer: the tree with the most points (as many: the one
-- learnt deeper), within it the spec whose own talents have the most ranks, else the tree's first.
function OT.Guess(class, has)
    local t, got = trees(class), OT.Read()
    if not t or not got or got.total == 0 then return nil end
    local best = 1
    for i = 2, 3 do
        local a, b = got.points[i], got.points[best]
        if a > b or (a == b and got.deep[i] > got.deep[best]) then best = i end
    end
    local pick, most
    for _, key in ipairs(t.of[best]) do
        if not has or has(class, key) then
            local n = 0
            for _, node in ipairs(t.signs and t.signs[key] or {}) do n = n + (got.ranks[node] or 0) end
            if not pick or n > most then pick, most = key, n end
        end
    end
    return pick
end

-- Effects: { [effect] = value } of the ranks for a spec, always the same table for the same question.
local function sum(t, spec, ranks)
    local out = {}
    for _, f in ipairs(t.fx) do
        local r = ranks[f[1]]
        if r and r > 0 and (not f[3] or f[3][spec]) then
            for k, v in pairs(f[2]) do out[k] = (out[k] or 0) + v * r end
        end
    end
    return out
end

local usualOf, usualFor = {}, nil
-- The effects of the talents usual for a spec at a level, as the weights count them.
function OT.Usual(class, spec, level)
    local t = trees(class)
    local sp = t and Gear.SpecInfo(class, spec)
    if not sp or type(sp.trees) ~= "table" then return {} end
    if usualFor ~= t then usualOf, usualFor = {}, t end
    local key = spec .. "|" .. level
    if usualOf[key] then return usualOf[key] end
    local points = math.max(0, math.min(level, 60) - FIRST_POINT)
    local ranks = {}
    for n = 1, 2 do
        local have = n == 1 and math.min(points, MAIN_POINTS) or points - MAIN_POINTS
        for _, node in ipairs(t.trees[sp.trees[n]] or {}) do
            local r = math.min(t.max[node] or 1, have - ROW_POINTS * (t.rows[node] or 0))
            if r > 0 then ranks[node] = r end
        end
    end
    usualOf[key] = sum(t, spec, ranks)
    return usualOf[key]
end

local ownOf, ownRev = {}, nil
-- The effects of the character's own talents for a spec: its real ones when they are that spec's, else (another spec of the
-- class looked at, no answer of the client) the usual ones of the level without hit and attributes, which the sheet knows better. The
-- second value says whether they are the real ones.
function OT.Own(class, spec, level)
    local t, got = trees(class), OT.Read()
    if ownRev ~= rev then ownOf, ownRev = {}, rev end
    if not t or not got or got.total == 0 or OT.Guess(class) ~= spec then
        local key = tostring(spec) .. "|" .. tostring(level)
        local out = ownOf[key]
        if not out then
            out = Gear.Copy(OT.Usual(class, spec, level))
            for _, k in ipairs({ "hit", "shit", "exp", "STR", "AGI", "STA", "INT", "SPI" }) do out[k] = nil end
            ownOf[key] = out
        end
        return out, false
    end
    if not ownOf[spec] then ownOf[spec] = sum(t, spec, got.ranks) end
    return ownOf[spec], true
end

-- Saved data: "dps" was the one spec of these classes until 2.172.1 and is the first of them now. Once (bis.specs = 2) the
-- choice "dps" falls away, so the talents say which it is, and picks, enchantments and own weights go to each spec it became.
local SPLIT = { WARRIOR = { "fury" }, HUNTER = { "bm", "surv" }, ROGUE = { "assa", "sub" } }
local function deep(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = deep(v) end
    return out
end
local function spread(t, more)
    if type(t) ~= "table" or type(t.dps) ~= "table" then return end
    for _, key in ipairs(more) do
        if t[key] == nil then t[key] = deep(t.dps) end
    end
end
function OT.SplitSaved(root, b)
    if b.specs == 2 then return end
    for _, c in pairs(b.chars) do
        local more = SPLIT[c.class]
        if more then
            if c.spec == "dps" then c.spec = nil end
            spread(c.pick, more)
            spread(c.ench, more)
        end
    end
    for class, more in pairs(SPLIT) do
        local plan = type(b.plans) == "table" and b.plans[class]
        if plan then spread(plan.pick, more) end
        spread(type(root.weights) == "table" and root.weights[class] or nil, more)
    end
    -- the choice of the level-range table, which a character without an entry starts with
    local gear = type(root.settings) == "table" and root.settings.gear
    local chosen = type(gear) == "table" and gear.specs
    if type(chosen) == "table" then
        for class in pairs(SPLIT) do if chosen[class] == "dps" then chosen[class] = nil end end
    end
    b.specs = 2
end
end)
