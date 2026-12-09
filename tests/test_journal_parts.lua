-- The journal's detail parts (F-146 steps 4 and 5, D-72): the tabs under the image (Übersicht,
-- Karte, Quests, Wunschliste, Zugang only with a key; the last one kept), the run in the bosses'
-- header line ("1/4", the bar, "Lauf zurücksetzen"), a killed boss's tick and its menu, the
-- Wunschliste (wished and recommended items by boss), the instance map (the client's art of each
-- floor, the floors' arrows, zoom, "no map") and the keys (F-266: the key's head, have or not, the steps with
-- their marks, places and buttons; a later step done ticks the earlier, one of several quests, per faction).
local R = NS.Runs
local fact
for _, e in ipairs(NS.DUNGEON_FACTS.list) do if e.key == "thanes" then fact = e end end
local keep = { enc = fact.enc, maps = fact.maps, keys = fact.keys }
fact.enc = { 3001, 3002, 3003, 3004 }
fact.maps = nil
fact.keys = nil
STUB.instance = { name = "", type = "none", id = 0 }
STUB.fire("PLAYER_ENTERING_WORLD")
AmisiaDB.settings.bis = AmisiaDB.settings.bis or {}
AmisiaDB.settings.bis.dview = "table"   -- the table (F-265: the cards are the start)
NS.ShowDungeon("thanes")
local B = NS.PageFrame("dungeons")
assert(B and B.chosen == "thanes" and B.art:IsShown(), "the thanes' detail")

-- the tabs: Übersicht first and chosen, Zugang hidden without a key
local tabs = {}
for _, k in ipairs(B.partKeys) do tabs[#tabs + 1] = k .. (B.parts[k]:IsShown() and "" or "-") end
assert(table.concat(tabs, " ") == "bosses map quests wish access- times note", table.concat(tabs, " "))
assert(B.parts.bosses.on and B.parts.bosses:GetText() == "Übersicht" and B.header.ButtonText:GetText() == "Bosse")
assert(B.bossView:IsShown() and not B.detail:IsShown() and not B.mapView:IsShown() and not B.accessView:IsShown())
-- no run here: no "1/4", no reset
assert(not B.runBar:IsShown() and not B.resetRun:IsShown(), "no run outside")

-- in the thanes, a kill: "1/4" with the bar, the boss ticked and grey
STUB.instance = { name = "Hall of Thanes", type = "party", id = 3065 }
STUB.fire("PLAYER_ENTERING_WORLD")
STUB.fire("ENCOUNTER_END", 3001, "Faldrim Anvilmar", 1, 5, 1)
NS.Refresh()
assert(B.runBar:IsShown() and B.runBar.text:GetText() == "1/4" and B.resetRun:IsShown(), "the run")
assert(B.runBar.fill._w == math.floor(NS.Theme.DPART.RUN.BAR_W / 4 + 0.5), "a quarter of the bar: " .. tostring(B.runBar.fill._w))
local function bossRow(name)
    for _, r in ipairs(B.bossView.list.rows) do
        if r.item and r.item.kind == "boss" and r.item.text == name then return r end
    end
end
local faldrim = bossRow("Faldrim Anvilmar")
assert(faldrim and faldrim.item.killed and faldrim.name:GetText():find("ReadyCheck-Ready", 1, true), "ticked")
-- the right-click menu marks another boss by hand, and back
local plunder = bossRow("Plunder")
assert(plunder and not plunder.item.killed)
local menu
local keepMenu = NS.W.Menu
NS.W.Menu = function(_, entries) menu = entries end
plunder.scripts.OnClick(plunder, "RightButton")
NS.W.Menu = keepMenu
assert(menu and menu[1][1] == "Als getötet markieren", "the menu")
menu[1][2]()
assert(R.Killed("thanes", 3) and B.runBar.text:GetText() == "2/4", "marked by hand")
-- "Lauf zurücksetzen" forgets the kills: inside, a fresh run "0/4"
B.resetRun:Click()
assert(select(2, R.Of("thanes")) == 0 and B.runBar:IsShown() and B.runBar.text:GetText() == "0/4", "the run reset")

-- Wunschliste: only bosses with a wished or recommended item, those items only
B.parts.wish:Click()
assert(AmisiaDB.settings.bis.dpart == "wish" and B.parts.wish.on and B.header.ButtonText:GetText() == "Wunschliste")
assert(not B.runBar:IsShown() and not B.bossView:IsShown() and B.detail:IsShown(), "no run and no boss view in the wish list")
local heads, items = 0, 0
for _, it in ipairs(B.detail.items) do
    if it.kind == "boss" then
        heads = heads + 1
        assert(#it.items > 0, "a boss with wishes")
    else
        items = items + 1
        assert(it.wished or it.rec, "only wished or recommended items")
    end
end
assert(heads == 0 or items >= heads)

-- Karte: without floors (and without a tile map, F-270: tests/test_dungeon_tile_map.lua) "no map"
local keepTiles = NS.Data("DUNGEON_MAPS")
NS.DUNGEON_MAPS = {}
B.parts.map:Click()
assert(B.mapView:IsShown() and not B.detail:IsShown() and B.mapView.none:IsShown(), "no map without floors")
-- with two floors whose art the client has: the tiles, the floor row, the arrows
fact.maps = { 9001, 9002 }
local M = C_Map
local keepM = { M.GetMapArtLayers, M.GetMapArtLayerTextures, M.GetMapInfo, M.GetPlayerMapPosition }
M.GetMapArtLayers = function(id)
    if id == 9001 or id == 9002 then return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } } end
end
M.GetMapArtLayerTextures = function(id)
    if id == 9001 then local t = {} for i = 1, 12 do t[i] = 100 + i end return t end
    if id == 9002 then return { 201, 202 } end
end
M.GetMapInfo = function(id) return { name = id == 9001 and "Upper Hall" or "Lower Hall" } end
M.GetPlayerMapPosition = function(id)
    if id == 9001 then return { GetXY = function() return 0.5, 0.25 end } end
end
NS.Refresh()
local v = B.mapView
assert(not v.none:IsShown() and v.uiMap == 9001 and v.prev:IsShown() and v.next:IsShown(), "the first floor")
local shownTiles = 0
for _, t in ipairs(v.tiles) do if t:IsShown() then shownTiles = shownTiles + 1 end end
assert(shownTiles == 12 and v.tiles[1].texture == 101, "its twelve tiles")
assert(v.label:GetText():find("Upper Hall", 1, true) and v.label:GetText():find("Ebene 1 von 2", 1, true), v.label:GetText())
assert(v.pin:IsShown(), "the player on this floor")
assert(v.hint:GetText() == "Mausrad: zoomen · Ziehen: verschieben", "the zoom hint with a place")
-- since the game update of 2026-12-05 the client may give no place inside (D-210): standing on this floor, the hint
-- says so; a secret, empty or failing place the same; on another map the zoom hint stays
local keepBest = M.GetBestMapForUnit
M.GetBestMapForUnit = function() return 9001 end
for _, give in ipairs({
    function() return nil end,
    function() return { GetXY = function() return 0, 0 end } end,
    function() return { GetXY = function() error("blocked") end } end,
    function() error("blocked") end,
    function() return { x = 0.5, y = 1.5 } end,
}) do
    M.GetPlayerMapPosition = give
    NS.Refresh()
    assert(not v.pin:IsShown() and v.hint:GetText() == "Das Spiel zeigt deine Position hier nicht.", "no place, the note")
end
M.GetPlayerMapPosition = function() return { x = 0.4, y = 0.6 } end
NS.Refresh()
assert(v.pin:IsShown() and v.pin.x == 0.4 and v.hint:GetText() == "Mausrad: zoomen · Ziehen: verschieben", "a place as x, y")
M.GetBestMapForUnit = function() return 1429 end
M.GetPlayerMapPosition = function() return nil end
NS.Refresh()
assert(not v.pin:IsShown() and v.hint:GetText() == "Mausrad: zoomen · Ziehen: verschieben", "elsewhere: the zoom hint")
-- the client's map restriction (Enum.AddOnRestrictionType.Map, self-test 2026-12-09 in Ragefire Chasm: no map,
-- no place, no facing): standing in this instance, the note even without GetBestMapForUnit; elsewhere the zoom hint
M.GetBestMapForUnit = function() return nil end
M.GetPlayerMapPosition = function() return nil end
local keepLock, keepHere = C_RestrictedActions.IsAddOnRestrictionActive, R.Here
C_RestrictedActions.IsAddOnRestrictionActive = function(kind) return kind == 4 end
R.Here = function() return "thanes", true, { "thanes" } end
NS.Refresh()
assert(not v.pin:IsShown() and v.hint:GetText() == "Das Spiel zeigt deine Position hier nicht.", "locked inside: the note")
R.Here = function() return "rfc", true, { "rfc" } end
NS.Refresh()
assert(v.hint:GetText() == "Mausrad: zoomen · Ziehen: verschieben", "locked in another instance: the zoom hint")
R.Here = function() return "thanes", true, { "thanes" } end
C_RestrictedActions.IsAddOnRestrictionActive = function() return false end
NS.Refresh()
assert(v.hint:GetText() == "Mausrad: zoomen · Ziehen: verschieben", "inside, no lock, no floor: the zoom hint")
C_RestrictedActions.IsAddOnRestrictionActive, R.Here = keepLock, keepHere
M.GetBestMapForUnit = keepBest
M.GetPlayerMapPosition = function(id)
    if id == 9001 then return { GetXY = function() return 0.5, 0.25 end } end
end
NS.Refresh()
-- the tiles in four columns, at the scale that fits the room
local s = v.scale
assert(s and s > 0 and v.tiles[5].points.TOPLEFT.y == -256 * s and v.tiles[2].points.TOPLEFT.x == 256 * s, "a grid of tiles")
-- the wheel zooms, never past ZOOM_MAX nor under 1
for _ = 1, 20 do v.clip.scripts.OnMouseWheel(v.clip, 1) end
assert(v.zoom == NS.Theme.DPART.MAP.ZOOM_MAX, "zoomed in to the most: " .. v.zoom)
for _ = 1, 20 do v.clip.scripts.OnMouseWheel(v.clip, -1) end
assert(v.zoom == 1, "zoomed out")
-- the next floor
v.next:Click()
assert(v.uiMap == 9002 and v.label:GetText():find("Ebene 2 von 2", 1, true) and not v.pin:IsShown(), "the second floor")
shownTiles = 0
for _, t in ipairs(v.tiles) do if t:IsShown() then shownTiles = shownTiles + 1 end end
assert(shownTiles == 2, "its tiles only")
M.GetMapArtLayers, M.GetMapArtLayerTextures, M.GetMapInfo, M.GetPlayerMapPosition = keepM[1], keepM[2], keepM[3], keepM[4]
NS.DUNGEON_MAPS = keepTiles

-- Zugang (F-266): a key shows its tab; the key's head (icon, NÖTIG, what it opens, who needs it, have or not),
-- the line over its steps, each step with its mark, title, giver and place, its line and two buttons
STUB.maps[1436] = { name = "Westfall", mapType = 3 }
STUB.maps[1449] = { name = "Un'Goro-Krater", mapType = 3 }
NS.Map._reset()
fact.keys = { { item = 7146, need = "required", why = "door", opens = "scholo.door", steps = {
    { k = "q", q = 1, t = "First Quest", g = "Giver One", p = "1436:5000:4000", d = "scholo.clear" },
    { k = "a", t = "scholo.forgeT", g = "Fire Plume Ridge Lava Lake", p = "1449:4886:4701", i = 14645, d = "scholo.forge" },
    { k = "q", q = 2, t = "Second Quest", g = "Giver Two", d = "scholo.key" } } } }
NS.Refresh()
assert(B.parts.access:IsShown(), "the tab with a key")
B.parts.access:Click()
local A = B.accessView
assert(A:IsShown() and #A.items == 5 and A.items[1].kind == "key" and A.items[2].kind == "head" and A.items[3].kind == "step",
    "the key, the line over the steps and three steps")
local r1 = A.rows[1]
assert(r1.icon:IsShown() and r1.need:IsShown() and r1.need.text:GetText() == "NÖTIG", "the icon and NÖTIG")
assert(r1.lines[2]:GetText() == "Öffnet das Tor der Scholomance." and r1.lines[3]:GetText() == "Einer der Gruppe reicht.", r1.lines[2]:GetText())
assert(r1.state:IsShown() and r1.state.text:GetText() == "Kein Schlüssel", "no key yet: " .. tostring(r1.state.text:GetText()))
assert(A.rows[2].lines[2]:GetText():find("SO BEKOMMST DU IHN", 1, true) and A.rows[2].right:GetText():find("0/3 erledigt", 1, true), "0/3")
local s1, s2, s3 = A.rows[3], A.rows[4], A.rows[5]
assert(s1.lines[1]:GetText():find("1. First Quest", 1, true) and s1.lines[1]:GetText():find("Nächster Schritt", 1, true), s1.lines[1]:GetText())
assert(s1.lines[2]:GetText() == "Giver One · Westfall 50, 40", s1.lines[2]:GetText())
assert(s1.lines[3]:GetText():find("Skelette und Ghule", 1, true), "the step's line")
assert(s2.lines[1]:GetText():find("2. Unfertigen Skelettschlüssel schmieden", 1, true) and not s2.lines[1]:GetText():find("Nächster", 1, true))
assert(s2.mark.atlas == "QuestNormal" and s2.lines[2]:GetText() == "Fire Plume Ridge Lava Lake · Un'Goro-Krater 49, 47", "the diamond, the lava lake")
assert(s3.item.state == "locked" and s3.lines[2]:GetText() == "Giver Two · Ort unbekannt", "a later quest not yet; no place")
assert(s3.way:IsShown() and not s3.way:IsEnabled() and not s3.map:IsEnabled() and s1.way:IsEnabled(), "without a place both buttons off")
-- the arrow sets the target only, the diamond opens the world map too, the row does what the arrow does
local set, shown = {}, 0
local keepSet, keepShow = NS.MapSetPoint, NS.MapShowOnWorldMap
NS.MapSetPoint = function(point, label, key) set[#set + 1] = { point = point, label = label, key = key } return true end
NS.MapShowOnWorldMap = function() shown = shown + 1 return true end
s1.way:Click()
assert(#set == 1 and set[1].key == "Q:1" and set[1].label == "First Quest" and set[1].point.map == 1436 and shown == 0, "the arrow")
s2.map:Click()
assert(#set == 2 and set[2].key == "Z:thanes:7146:2" and set[2].point.map == 1449 and shown == 1, "the diamond and the world map")
assert(NS.AccessNote("Z:thanes:7146:2"):find("Zugang: ", 1, true) and NS.AccessNote("Q:1"):find("Zugang: ", 1, true), "the pin's note")
s1:Click()
assert(#set == 3 and shown == 1, "the row: the arrow")
s3.way:Click()
assert(#set == 3, "no place: nothing set")
NS.MapSetPoint, NS.MapShowOnWorldMap = keepSet, keepShow
-- the first quest done: its tick and "Erledigt", the action next
STUB.questsDone[1] = true
NS.Refresh()
assert(s1.item.done and s1.lines[1]:GetText():find("Erledigt", 1, true) and s1.mark.texture:find("ReadyCheck-Ready", 1, true), "done")
assert(s2.item.next and s2.lines[1]:GetText():find("Nächster Schritt", 1, true) and A.rows[2].right:GetText():find("1/3", 1, true), "the action next")
-- the action done by its item in the bags
local keepCount = C_Item.GetItemCount
C_Item.GetItemCount = function(id) return id == 14645 and 1 or 0 end
NS.Refresh()
assert(s2.item.done and s3.item.next and s3.item.state == "open", "the action done by its item, the last quest open")
-- a later step in the log: the earlier ones count as done
C_Item.GetItemCount = keepCount
STUB.questsDone[1] = nil
STUB.questsActive[2] = true
NS.Refresh()
assert(s1.item.done and s2.item.done and s3.item.state == "active" and s3.item.next, "a later step under way ticks the earlier")
STUB.questsActive[2] = nil
-- one of several quests: the nearest giver; one per faction (stepsA/stepsH)
local keepNear = NS.MapNearest
NS.MapNearest = function(points) return points[#points] end
fact.keys[1].steps = nil
fact.keys[1].stepsA = { { k = "q", alt = { { q = 11, t = "Call", g = "Crier West", p = "1436:1000:1000" },
    { q = 12, t = "Call", g = "Crier Lake", p = "1449:2000:2000" } }, d = "scholo.callA" } }
fact.keys[1].stepsH = { { k = "q", q = 21, t = "Horde Quest", g = "Horde Giver", d = "scholo.callH" } }
NS.Refresh()
assert(#A.items == 3 and s1.item.qid == 12 and s1.lines[1]:GetText():find("Eine von: Call", 1, true)
    and s1.lines[2]:GetText():find("Crier Lake", 1, true), "one of: the nearest giver")
STUB.questsDone[11] = true
NS.Refresh()
assert(s1.item.done and s1.item.qid == 11, "one of them done: the step done")
STUB.questsDone[11] = nil
NS.MapNearest = keepNear
STUB.faction = "Horde"
NS.Refresh()
assert(s1.item.qid == 21 and s1.lines[1]:GetText():find("Horde Quest", 1, true), "the Horde's chain")
STUB.faction = "Alliance"
fact.keys[1].stepsA, fact.keys[1].stepsH = nil, nil
fact.keys[1].steps = { { k = "q", q = 1, t = "First Quest", g = "Giver One", p = "1436:5000:4000", d = "scholo.clear" } }
NS.Refresh()
-- the row's access column (F-251): the red cross while the needed key is missing
local ACC = NS.Theme.DTABLE.ACCESS_TEX
B.back:Click()
assert(B.table:RowOf("thanes").cells.access.texture == ACC.missing, "the key missing: the cross")
NS.ShowDungeon("thanes")
-- the key in the bags: green, every step done, the tick in the table
C_Item.GetItemCount = function(id) return id == 7146 and 1 or 0 end
NS.Refresh()
assert(A.rows[1].state.text:GetText() == "Schlüssel da" and A.rows[3].item.done, "the key is there, every step done")
B.back:Click()
assert(B.table:RowOf("thanes").cells.access.texture == ACC.ok, "the key there: the tick")
NS.ShowDungeon("thanes")
C_Item.GetItemCount = keepCount
-- a quest event or the bags fill the part again while it shows
local soon = 0
local keepSoon = NS.RefreshSoon
NS.RefreshSoon = function() soon = soon + 1 end
STUB.fire("BAG_UPDATE_DELAYED")
STUB.fire("QUEST_ACCEPTED", 1)
NS.RefreshSoon = keepSoon
assert(soon == 2, "refreshed on the bags and the quest log: " .. soon)
-- the part is kept; a dungeon without keys falls back to Übersicht
assert(AmisiaDB.settings.bis.dpart == "access")
fact.keys = nil
NS.Refresh()
assert(B.parts.bosses.on and not B.parts.access:IsShown() and B.bossView:IsShown(), "back to Übersicht")

-- the raids page has the same tabs, without Quests
NS.ShowRaid("onyxia")
local P = NS.PageFrame("raidjournal")
assert(P.parts.bosses and P.parts.map and P.parts.wish and P.parts.access and P.parts.quests == nil, "the raids' tabs")
P.parts.map:Click()
assert(P.mapView:IsShown() and not P.detail:IsShown() and AmisiaDB.settings.bis.rpart == "map")
P.parts.bosses:Click()

fact.enc, fact.maps, fact.keys = keep.enc, keep.maps, keep.keys
print("journal parts ok")
