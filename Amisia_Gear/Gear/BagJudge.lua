-- The verdict for a bag window (F-378, D-288): whether an item in the bags makes the own character better, exactly when the
-- item's tooltip says "Upgrade für dich" (ns.UpgradeOf(...).up). A bag window reads the global table VuloGear:
--   VuloGear.Judge(link)   true or false; nil when Amisia has nothing to say (no gear data for this client). false also while
--                          the answer is still being worked out: it comes in slices, never while the bags are drawn.
--   VuloGear.OnChange(fn)  fn(true) after answers changed: draw anew, also what is sorted or filtered by them; fn(false)
--                          when they may have: draw the items again, which asks anew.
local ADDON, ns = ...
ns.Load(function()

local MAX_KNOWN = 400           -- above it, answers nobody asked for lately go
local known, count = {}, 0      -- [link] = { stamp = ns.BisStamp() of the answer, up, asked = round }
local round = 0
local wanted = {}               -- links to work out
local listeners = {}
local running, told, began
local start

local function fire(new)
    for _, fn in ipairs(listeners) do
        local ok, err = pcall(fn, new)
        if not ok then ns.ReportError(err) end
    end
end

local changed
local function work()
    local link = next(wanted)
    while link do
        wanted[link] = nil
        local stamp = ns.BisStamp()
        ns.Slices.Hold()
        local ok, u, _, code = pcall(ns.UpgradeOf, link)
        ns.Slices.Release()
        local up
        if ok and type(u) == "table" then up = u.up
        elseif ok and (code == "nodata" or code == "noweights") then up = nil
        else up = false end
        local k = known[link]
        if not k then
            k = { asked = round }
            known[link], count = k, count + 1
            if up then changed = true end
        elseif k.up ~= up then
            changed = true
        end
        k.stamp, k.up = stamp, up
        ns.Pause()
        link = next(wanted)
    end
end

local function forget()
    if count <= MAX_KNOWN then return end
    for link, k in pairs(known) do
        if k.asked < round - 1 then known[link], count = nil, count - 1 end
    end
end

local function inFight() return InCombatLockdown and InCombatLockdown() and true or false end

local function finish()
    running = false
    forget()
    round = round + 1
    -- the state the round began with: what changed meanwhile (the character sheet is read a moment after a change) asks again
    told = began
    if changed then
        changed = false
        fire(true)
    end
    if next(wanted) then start() end
end

start = function()
    if running then return end
    running = true
    C_Timer.After(0, function()
        began = ns.BisStamp()
        if ns.Slices.Run("bagJudge", 1, work, finish) then finish() end
    end)
end

local function judge(link)
    if type(link) ~= "string" or not link:find("item:", 1, true) or not AmisiaDB then return nil end
    if not ns.Gear.Available() then return nil end
    local k = known[link]
    if k then k.asked = round end
    -- in a fight the character sheet is not read: the answers from before stand, only new items are worked out
    if not k or (k.stamp ~= ns.BisStamp() and not inFight()) then
        wanted[link] = true
        start()
    end
    -- the last answer stands until the new one is there, so no arrow flickers
    if k then return k.up end
    return false
end

-- What was asked rests on the worn gear, the character sheet, talents and settings: when one of them changed since the last
-- answers the window is asked to draw again, and drawing asks anew.
local ticking
local function onChange(fn)
    if type(fn) ~= "function" then return end
    listeners[#listeners + 1] = fn
    if ticking then return end
    ticking = true
    C_Timer.NewTicker(1, function()
        if running or not told or told == ns.BisStamp() or inFight() then return end
        told = ns.BisStamp()
        fire(false)
    end)
end

_G.VuloGear = { v = 1, Judge = judge, OnChange = onChange }
end)
