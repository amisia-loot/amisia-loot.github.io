-- Amisia calendar: an event of the sign-up bot in Discord, pasted (F-223, D-148, spec
-- docs/specs/2026-11-16-kalender-termin-aus-discord.md). An addon has no network: the player copies the
-- event's JSON (the bot hands every event out under a public address, its dashboard has a button for
-- it) and pastes it. Read from it, and nothing else: title, description, startTime (a Unix time) and
-- the sign-ups (signUps: name, className, specName, roleName, status).
--   CB.Form(text)   the values for the form of "Termin anlegen ..." (Raid/CalendarCreate.lua): day and
--                   time in the game calendar's clock, title (31 characters), description (255), and
--                   the instance of the game's list the title names. Nothing is made by the paste:
--                   the player sees the form and clicks "Anlegen" himself.
--   CB.Read(text)   the JSON as a table for ns.ParseLineup (Raid/Lineup.lua reads the sign-ups); the
--                   copy of a browser's tree view of the JSON is read too (Firefox's default view).
--   CB.ReadPlan(text) the bot's raid plan of an event (its composition, F-282, D-213): slots (name, className,
--                   specName, groupNumber, slotNumber) and groups (name, position), as JSON or tree copy.
-- Pasted text is untrusted (D-12, D-26): the size and the nesting are capped before the client's reader
-- sees it, every field is checked and cut, codes, links, mentions and Discord's decorations go. No
-- connection to the bot, no key, nothing sent back (D-148).
local ADDON, ns = ...
ns.Load(function()
local L, N_ = ns.L, ns.N_

local CB = {}
ns.CalBot = CB

CB.MAX_JSON = 262144    -- characters of a pasted event (the soft-reserve code's bound)
CB.MAX_DEPTH = 20       -- nesting of the JSON; the client's reader is not asked deeper
CB.MIN_START, CB.MAX_START = 1500000000, 4102444800   -- a start between 2017 and 2100
CB.TITLE_READ = 120     -- characters of the bot's title read before it is cut to the game's 31

local CC = function() return ns.CalCreate end

-- Whether the client can read JSON.
function CB.Available()
    local E = _G.C_EncodingUtil
    return type(E) == "table" and type(E.DeserializeJSON) == "function"
end

-- Where the JSON object of the bot's event starts: a "{" near the start (a line a browser copies along
-- may stand before it) and a start named after it; nil when there is none.
local function jsonAt(text)
    local at = text:sub(1, 200):find("{", 1, true)
    if at and text:find('"startTime"', at, true) then return at end
    return nil
end

-- The same event copied from a browser's tree view of the JSON (Firefox shows a JSON address as a tree;
-- select all and copy gives one row per field: the key, a tab, the value, strings in quotes; an object or
-- list is its key alone, the items of a list are 0, 1, 2 ...; seen 2026-11-29). Whether text is that copy:
-- rows for signUps, startTime and className, and no "{" to start a JSON object.
local function row(text, key)
    return ("\n" .. text .. "\n"):find("\n[ \t]*\"?" .. key .. "\"?[ \t:\r\n]") ~= nil
end
local function treeLooks(text)
    return not jsonAt(text) and row(text, "signUps") and row(text, "startTime") and row(text, "className")
end

-- Whether text looks like the bot's event: its JSON object that names a start, or the tree copy of it.
function CB.Looks(text)
    if type(text) ~= "string" then return false end
    return jsonAt(text) ~= nil or treeLooks(text)
end

-- The bot's raid plan (its composition tool, 2026-12-10): a JSON object with "slots" whose items carry a
-- "groupNumber"; no start. Where its "{" stands, or nil.
local function planAt(text)
    local at = text:sub(1, 200):find("{", 1, true)
    if at and text:find('"slots"', at, true) and text:find('"groupNumber"', at, true) then return at end
    return nil
end
local function planTreeLooks(text)
    return not planAt(text) and row(text, "slots") and row(text, "groupNumber") and row(text, "slotNumber")
end

-- Whether text looks like the bot's raid plan (and not like its event: an event names a start).
function CB.LooksPlan(text)
    if type(text) ~= "string" or jsonAt(text) then return false end
    return planAt(text) ~= nil or planTreeLooks(text)
end

-- The fields CB.Read hands on, out of the tree copy: title, description, startTime (the first row of each)
-- and the sign-ups. A sign-up is a group of rows (from a list's item number, or from the next name) with a
-- name and an entryTime or a userId; the template's classes and specs have neither and are left out.
local TREE_FIELD = { name = true, className = true, specName = true, roleName = true, status = true, entryTime = true, userId = true }
local TREE_TOP = { title = true, description = true, startTime = true }
local function fromTree(text)
    local data, signUps, cur = {}, {}, nil
    local function close()
        if cur and type(cur.name) == "string" and (cur.entryTime or cur.userId) then signUps[#signUps + 1] = cur end
        cur = nil
    end
    for line in text:gmatch("[^\r\n]+") do
        line = line:sub(1, 400)
        if line:find("^%s*%d+%s*:?%s*$") or line:find("^%s*%d+%s*:?%s*[{%[]") then
            close()
            cur = {}
        else
            local key, value = line:match('^%s*"?([%a_][%w_]*)"?%s*:?%s*(.-)%s*,?%s*$')
            if key then
                local v = value:match('^"(.*)"$')
                if v then
                    v = v:gsub("\\(.)", "%1")
                elseif value ~= "" and not value:find("^[{%[]") and value ~= "null" then
                    v = tonumber(value) or value
                end
                if key == "name" and (not cur or cur.name ~= nil) then close(); cur = {} end
                if cur and TREE_FIELD[key] and v ~= nil and cur[key] == nil then cur[key] = v end
                if TREE_TOP[key] and v ~= nil and data[key] == nil then data[key] = v end
            end
        end
    end
    close()
    data.signUps = signUps
    return data
end

-- The raid plan out of the tree copy: a slot is a group of rows with a name, a userId and a groupNumber; a
-- group of the plan one with a name and a position and no userId (the template's classes and specs have
-- neither).
local PLAN_FIELD = { name = true, className = true, specName = true, groupNumber = true, slotNumber = true,
    userId = true, position = true }
local function planFromTree(text)
    local slots, groups, cur = {}, {}, nil
    local function close()
        if cur and type(cur.name) == "string" then
            if cur.userId and cur.groupNumber then slots[#slots + 1] = cur
            elseif cur.position and not cur.userId then groups[#groups + 1] = cur end
        end
        cur = nil
    end
    for line in text:gmatch("[^\r\n]+") do
        line = line:sub(1, 400)
        if line:find("^%s*%d+%s*:?%s*$") or line:find("^%s*%d+%s*:?%s*[{%[]") then
            close()
            cur = {}
        else
            local key, value = line:match('^%s*"?([%a_][%w_]*)"?%s*:?%s*(.-)%s*,?%s*$')
            if key then
                local v = value:match('^"(.*)"$')
                if v then
                    v = v:gsub("\\(.)", "%1")
                elseif value ~= "" and not value:find("^[{%[]") and value ~= "null" then
                    v = tonumber(value) or value
                end
                if key == "name" and (not cur or cur.name ~= nil) then close(); cur = {} end
                if cur and PLAN_FIELD[key] and v ~= nil and cur[key] == nil then cur[key] = v end
            end
        end
    end
    close()
    return { slots = slots, groups = groups }
end

-- The nesting of a JSON text is deeper than max (strings left out), counted before the client reads it.
local function tooDeep(json, max)
    if ns.JsonTooDeep then return ns.JsonTooDeep(json, max) end
    local bare = json:gsub("\\.", ""):gsub('"[^"]*"', "")
    local depth = 0
    for c in bare:gmatch("[%[{%]}]") do
        if c == "[" or c == "{" then
            depth = depth + 1
            if depth > max then return true end
        else
            depth = depth - 1
        end
    end
    return false
end

-- The start of an event as a Unix time in seconds (a time in milliseconds is taken too); nil when it
-- is no sensible moment.
function CB.Start(data)
    local n = type(data) == "table" and tonumber(data.startTime)
    if not n or n ~= n then return nil end
    if n > 100000000000 then n = n / 1000 end
    n = math.floor(n)
    if n < CB.MIN_START or n > CB.MAX_START then return nil end
    return n
end

-- The pasted event as a table, or nil and why: "not" (no event of the bot), "big" (too long or nested
-- too deep), "api" (the client cannot read JSON).
function CB.Read(text)
    if type(text) ~= "string" then return nil, "not" end
    if #text > CB.MAX_JSON then return nil, "big" end
    if not CB.Looks(text) then return nil, "not" end
    local data
    local at = jsonAt(text)
    if at then
        if not CB.Available() then return nil, "api" end
        -- from the "{" to the last "}": what a browser copies around the object stays out
        local last = #text - (text:reverse():find("}", 1, true) or 1) + 1
        text = text:sub(at, last)
        if tooDeep(text, CB.MAX_DEPTH) then return nil, "big" end
        local ok, read = pcall(C_EncodingUtil.DeserializeJSON, text)
        if not ok or type(read) ~= "table" then return nil, "not" end
        data = read
    else
        data = fromTree(text)
    end
    if not CB.Start(data) then return nil, "not" end
    return data
end

-- The pasted raid plan as a table ({ slots, groups }), or nil and why ("not", "big", "api") as CB.Read.
function CB.ReadPlan(text)
    if type(text) ~= "string" then return nil, "not" end
    if #text > CB.MAX_JSON then return nil, "big" end
    if not CB.LooksPlan(text) then return nil, "not" end
    local data
    local at = planAt(text)
    if at then
        if not CB.Available() then return nil, "api" end
        local last = #text - (text:reverse():find("}", 1, true) or 1) + 1
        text = text:sub(at, last)
        if tooDeep(text, CB.MAX_DEPTH) then return nil, "big" end
        local ok, read = pcall(C_EncodingUtil.DeserializeJSON, text)
        if not ok or type(read) ~= "table" then return nil, "not" end
        data = read
    else
        data = planFromTree(text)
    end
    if type(data.slots) ~= "table" or #data.slots == 0 then return nil, "not" end
    if type(data.groups) ~= "table" then data.groups = {} end
    return data
end

-- A text of the bot without Discord's decorations: timestamps, custom emoji, mentions, links, emoji
-- codes, emoji and Markdown marks away, line breaks as spaces; cut to max characters (CC.Clean).
function CB.Plain(text, max)
    if type(text) ~= "string" then return nil end
    local s = text:sub(1, 4000)
    s = s:gsub("<t:%-?%d+:?%a?>", " "):gsub("<a?:[%w_]+:%d+>", " "):gsub("<[@#][!&]?%d+>", " ")
    s = s:gsub("%[([^%]]*)%]%(%s*https?://[^%)]*%)", "%1")
    s = s:gsub("https?://%S+", " ")
    s = s:gsub(":[%a_][%w_]*:", " ")
    s = s:gsub("[\240-\244][\128-\191][\128-\191][\128-\191]", " ")
    -- the bot's 3-byte symbols (U+2600-27BF, U+2B00-2BFF: ⚔ ✅ ❤ ⭐), variation selector and joiner
    s = s:gsub("\226[\152-\158][\128-\191]", " "):gsub("\226[\172-\175][\128-\191]", " ")
    s = s:gsub("\239\184[\128-\143]", ""):gsub("\226\128\141", "")
    s = s:gsub("[%*~`]", ""):gsub("__", "")
    s = s:gsub("[\r\n]+%s*[>#%-]+%s+", " "):gsub("^%s*[>#]+%s+", "")
    return CC().Clean(s, max)
end

local WHY = {
    ["not"] = N_("Das ist kein Termin des Anmelde-Bots (JSON)."),
    big = N_("Zu groß."),
    api = N_("Dieser Client kann das JSON nicht lesen."),
    past = N_("Der Termin liegt in der Vergangenheit."),
}
function CB.Why(why)
    if WHY[why] then return L[WHY[why]] end
    return CC().Why(why)
end

-- The values of the pasted event for the form: { kind = "signup", day (noon of its calendar day), at,
-- time (minutes), title, desc, type, tex, texTitle (the instance the title names, else nil: the player
-- picks), signups (their count) }, or nil and why ("not", "big", "api", "past", "late").
function CB.Form(text)
    local data, why = CB.Read(text)
    if not data then return nil, why end
    local C = CC()
    local start = CB.Start(data)
    -- a fixed moment: in the calendar's clock (the realm's) it reads this much later than on the PC
    local at = start + C.Skew()
    if start <= time() then return nil, "past" end
    local t = date("*t", at)
    local day = time({ year = t.year, month = t.month, day = t.day, hour = 12 })
    local max = C.MaxDay()
    if max and day > max + 3600 then return nil, "late" end
    local full = CB.Plain(data.title, CB.TITLE_READ)
    local title = full and C.Clean(full, C.TITLE_CHARS) or nil
    local desc = CB.Plain(data.description, C.DESC_CHARS)
    -- a title the game cuts: whole at the start of the description, as far as it fits
    if full and title and full ~= title then desc = C.Clean(full .. (desc and (". " .. desc) or ""), C.DESC_CHARS) end
    local form = { kind = "signup", day = day, at = at, time = t.hour * 60 + t.min, title = title or "", desc = desc or "",
                   signups = type(data.signUps) == "table" and #data.signUps or 0 }
    -- the instance: the longest name of the game's lists that stands in the title
    local low = ns.Fold(full or "")
    local best, bestLen
    for _, typ in ipairs({ 0, 1 }) do
        for _, x in ipairs(C.Textures(typ)) do
            local name = ns.Fold(x.title)
            if #name >= 4 and low:find(name, 1, true) and (not bestLen or #name > bestLen) then
                best, bestLen = { type = typ, tex = x.index, texTitle = x.title }, #name
            end
        end
    end
    if best then form.type, form.tex, form.texTitle = best.type, best.tex, best.texTitle end
    return form
end
end)
