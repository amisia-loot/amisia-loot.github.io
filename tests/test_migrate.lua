-- The saved data's version (AmisiaDB.schema, Core/Migrate.lua, D-48): a new file gets the newest,
-- an older one runs the missing steps once and in order before the settings are checked, a failing
-- step stops the chain and is tried again, a file of a newer Amisia stays untouched and is named
-- once in the chat; ns.MigrateMoveSetting moves a stored setting.
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local N = #NS.MIGRATIONS
assert(N >= 1)
assert(AmisiaDB.schema == N, "a new file is at the newest step: " .. tostring(AmisiaDB.schema))

local core
for f in pairs(STUB.frames) do
    if f.events.PLAYER_ENTERING_WORLD and f.events.CHAT_MSG_LOOT then core = f end
end
local function load()
    core:RegisterEvent("ADDON_LOADED")
    STUB.fire("ADDON_LOADED", "Amisia")
end

-- an old file runs the missing steps in order, once
local ran = {}
NS.MIGRATIONS[N + 1] = function(db) ran[#ran + 1] = "a"; db.settings.sync = db.settings.sync or {} end
NS.MIGRATIONS[N + 2] = function(db) ran[#ran + 1] = "b"; NS.MigrateMoveSetting(db, "sync.shareUpgrades", "rolls.altClick") end
AmisiaDB.settings.sync = { shareUpgrades = false }
AmisiaDB.settings.rolls = nil
load()
assert(table.concat(ran) == "ab" and AmisiaDB.schema == N + 2, table.concat(ran))
assert(AmisiaDB.settings.sync.shareUpgrades == nil, "moved away")
assert(AmisiaDB.settings.rolls.altClick == false, "moved before the settings check, and the check keeps it")
load()
assert(table.concat(ran) == "ab", "a second load changes nothing")

-- the new place keeps what it has
AmisiaDB.settings.sync.shareUpgrades = true
AmisiaDB.settings.rolls.altClick = false
NS.MigrateMoveSetting(AmisiaDB, "sync.shareUpgrades", "rolls.altClick")
assert(AmisiaDB.settings.rolls.altClick == false and AmisiaDB.settings.sync.shareUpgrades == nil)
NS.MigrateMoveSetting(AmisiaDB, "nichts.da", "rolls.altClick")

-- a failing step stops the chain at the step before and runs again on the next load
local tries = 0
NS.MIGRATIONS[N + 3] = function() tries = tries + 1; if tries == 1 then error("kaputt") end end
NS.MIGRATIONS[N + 4] = function() ran[#ran + 1] = "d" end
local errors, handler = {}, _G.geterrorhandler
_G.geterrorhandler = function() return function(e) errors[#errors + 1] = e end end
load()
_G.geterrorhandler = handler
assert(AmisiaDB.schema == N + 2 and table.concat(ran) == "ab", "stopped before the failing step")
assert(#errors == 1 and has(tostring(errors[1]), "kaputt"), "reported")
load()
assert(AmisiaDB.schema == N + 4 and table.concat(ran) == "abd", "tried again, then the rest")

-- a newer file: nothing runs, one line in the chat at login
for i = N + 1, N + 4 do NS.MIGRATIONS[i] = nil end
AmisiaDB.schema = N + 7
STUB.messages = {}
load()
assert(AmisiaDB.schema == N + 7, "left as it is")
STUB.fire("PLAYER_LOGIN")
local said
for _, m in ipairs(STUB.messages) do if has(m, "neueren Amisia-Version") then said = m end end
assert(said and has(said, ("Stand %d"):format(N + 7)), tostring(said))

-- step 5 (D-89): the item display's settings move from "Oberfläche" to "Item-Anzeige"
local db = { schema = 4, settings = { ui = { lootToast = false, lootToastMoney = false, lootToastSize = 22,
    lootToastQuality = "2", scale = 110 }, toast = { quality = "4" } } }
NS.MIGRATIONS[5](db)
local u, t = db.settings.ui, db.settings.toast
assert(t.show == false and t.money == false and t.size == 22, "moved")
assert(t.quality == "4", "a value already in the new place stays")
assert(u.lootToast == nil and u.lootToastMoney == nil and u.lootToastSize == nil and u.lootToastQuality == nil, "the old ones go")
assert(u.scale == 110, "the rest of Oberfläche stays")

-- step 9 (F-134): the quest switches a released 2.107.0 moved into the page state go back
local q9 = NS.MIGRATIONS[9]
db = { settings = { quests = { enabled = true, hideDone = true }, questsPage = { itemTooltip = false, itemNoAsk = true,
    startPopup = false, groupShare = false, hideDone = false, search = "dm", zone = 3, collapsed = { a = true } } } }
q9(db)
local qs, qp = db.settings.quests, db.settings.questsPage
assert(qs.itemTooltip == false and qs.itemNoAsk == true and qs.startPopup == false and qs.groupShare == false, "moved back")
assert(qs.hideDone == true and qs.enabled == true, "a value already in quests stays")
for _, k in ipairs({ "itemTooltip", "itemNoAsk", "startPopup", "groupShare", "hideDone" }) do
    assert(qp[k] == nil, "cleared from the page: " .. k)
end
assert(qp.search == "dm" and qp.zone == 3 and qp.collapsed.a == true, "the page keys stay")
-- no quests section yet, no page state, no settings: no error
db = { settings = { questsPage = { startPopup = false } } }
q9(db)
assert(db.settings.quests.startPopup == false and db.settings.questsPage.startPopup == nil)
q9({ settings = { quests = { hideDone = true } } })
q9({})

-- step 10 (F-246 withdrawn, D-178): the observations 2.117.0 kept go, nothing else
db = { questPlaces = { [3701] = { d = 3, p = { m1428 = "Relikt" } } }, questxp = { v = 1 } }
NS.MIGRATIONS[10](db)
assert(db.questPlaces == nil and db.questxp.v == 1, "questPlaces dropped")
-- step 11 (D-195): the layer part went; its lists, settings and window places go, nothing else
db = { layerHosts = { a = 1 }, layerAsked = {}, layerCap = {}, layerHelp = {}, layerOwn = {}, layerSeen = {}, crafters = { v = 1 },
    settings = { layer = { answer = true }, layerWindow = { x = 1 }, layerChip = {}, layerBar = {}, ui = { language = "deDE" } } }
NS.MIGRATIONS[11](db)
assert(db.layerHosts == nil and db.layerAsked == nil and db.layerCap == nil and db.layerHelp == nil and db.layerOwn == nil
    and db.layerSeen == nil and db.crafters.v == 1, "the layer lists dropped")
assert(db.settings.layer == nil and db.settings.layerWindow == nil and db.settings.layerChip == nil and db.settings.layerBar == nil
    and db.settings.ui.language == "deDE", "the layer settings dropped")
