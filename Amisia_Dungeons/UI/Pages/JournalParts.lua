-- The journal's detail parts (F-146, D-72) for the pages Dungeons and Raids: the tabs under the
-- image (Übersicht, Karte, Quests, Wunschliste, Zugang, Zeiten, Notiz), the run in the bosses' header line (kills
-- "n/m" with a bar, "Lauf zurücksetzen"), a boss's kill mark and menu, the instance map (the client's
-- map art of the instance's floors, zoom and drag, the player's arrow inside; without that art the tile map of
-- Data/DungeonMaps.lua with the bosses' spots and the entrance, F-270) and the keys (each key
-- with its state and the steps that lead to it: quest givers and places, Wegpunkt and Weltkarte; F-266). The
-- run comes from Gear/Runs.lua, the floors and the keys from the facts (DungeonData.lua: maps, keys), the
-- steps' texts from Gear/AccessText.lua.
local ADDON, ns = ...
ns.Load(function()
local L = ns.L
local W, T = ns.W, ns.Theme
local K = ns.ItemKit
local D = T.DPART
local GREY = T.GREY

local P = {}
ns.JournalParts = P

---------------------------------------------------------------------------
-- Tabs
---------------------------------------------------------------------------
local PART_TEXT = { bosses = L["Übersicht"], map = L["Karte"], quests = "Quests", wish = L["Wunschliste"], access = L["Zugang"], times = L["Zeiten"], note = L["Notiz##Dungeon"] }
local PART_TIP = {
    bosses = L["Die Bosse mit ihrer Beute und dein Lauf: welche Bosse du schon getötet hast."],
    map = L["Die Karte der Instanz aus dem Spiel, mit ihren Ebenen. Mausrad: zoomen, Ziehen: verschieben."],
    quests = L["Die Quests des Dungeons mit Stufe, Weg (erledigte Schritte der Vorquests) und Start. Klick auf eine Quest zeigt ihren Questweg: jeden Schritt mit Annehmen, Abgeben, Voraussetzung und Karte."],
    wish = L["Was du dir aus dieser Instanz wünschst und was deine Ausrüstungsplanung empfiehlt, nach Boss."],
    access = L["Die Schlüssel der Instanz: ob du sie hast und die Schritte, die zu ihnen führen, mit Ort, Wegpunkt und Weltkarte."],
    times = L["Deine Lauf-Zeiten in dieser Instanz: der beste Lauf mit seinen Zwischenzeiten, die beste Zeit je Boss und die letzten Läufe."],
    note = L["Deine eigene Notiz zu dieser Instanz und je Boss eine Zeile: Taktik, Weg, was du dort noch brauchst. Nur für dich, wird nie gesendet; beim Betreten steht sie in der Dungeon-Leiste."],
}

-- The tabs of page B in band top (a SetPoint offset), one per key; field: the key in settings.bis
-- that keeps the chosen one. B.parts, B.partKeys.
function P.BuildTabs(B, top, keys, field)
    B.parts, B.partKeys, B.partTop, B.partField = {}, keys, top, field
    for _, k in ipairs(keys) do
        local tab = W.Tab(B, PART_TEXT[k], function()
            K.state()[field] = k
            ns.Refresh()
        end)
        W.Tooltip(tab, PART_TEXT[k], PART_TIP[k])
        B.parts[k] = tab
    end
end

-- The tabs shown, from the left (one gone, the next moves up).
function P.PlaceTabs(B)
    local row = {}
    for _, k in ipairs(B.partKeys) do row[#row + 1] = B.parts[k] end
    W.Row(B, row, T.TAB_GAP, 0, B.partTop - 1, { shown = true })
end

-- The chosen part of page B for entry e: the saved one when it is a tab of the page and possible
-- (Zugang only with a key, Zeiten only with the bosses' encounters), else Übersicht. Marks its tab (the page shows the tabs in its detail).
function P.PartOf(B, e)
    local p = K.state()[B.partField]
    local keys = e and P.Keys(e.key) or nil
    local ok = false
    for _, k in ipairs(B.partKeys) do
        if k == p then ok = true end
    end
    if not ok or (p == "access" and not keys) or (p == "times" and not (e and ns.Runs.Encounters(e.key))) then p = "bosses" end
    for k, tab in pairs(B.parts) do tab:SetOn(k == p) end
    return p
end

---------------------------------------------------------------------------
-- The run
---------------------------------------------------------------------------
local RTEXT = {
    title = L["Dein Lauf"],
    tip = L["Die Bosse, die du seit dem Betreten dieser Instanz getötet hast. Ein neuer Lauf beginnt, wenn die Instanz zurückgesetzt wird oder du nach einer halben Stunde draußen wiederkommst. Rechtsklick auf einen Boss: von Hand markieren."],
    reset = L["Lauf zurücksetzen"],
    resetTip = L["Vergisst die getöteten Bosse dieses Laufs."],
    mark = L["Als getötet markieren"], unmark = L["Nicht getötet"],
    noMark = L["Markieren geht nur in der Instanz oder für ihren laufenden Lauf."],
}

-- "1/4" and the bar (B.runBar), "Lauf zurücksetzen" (B.resetRun).
function P.BuildRun(B)
    local R = D.RUN
    local f = CreateFrame("Frame", nil, B)
    f:SetSize(R.W, R.H)
    f:EnableMouse(true)
    f.text = W.Text(f, T.FONT.text, R.TEXT_W)
    f.text:SetPoint("LEFT", 0, 0)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetColorTexture(0, 0, 0, 0.6)
    f.bg:SetSize(R.BAR_W, R.BAR_H)
    f.bg:SetPoint("RIGHT", 0, 0)
    f.fill = f:CreateTexture(nil, "ARTWORK")
    f.fill:SetColorTexture(W.GOLD[1], W.GOLD[2], W.GOLD[3], 0.9)
    f.fill:SetHeight(R.BAR_H)
    f.fill:SetPoint("LEFT", f.bg, "LEFT", 0, 0)
    W.Tooltip(f, RTEXT.title, RTEXT.tip)
    B.runBar = f
    B.resetRun = W.Link(B, RTEXT.reset, function()
        ns.Runs.Reset()
        ns.Refresh()
    end)
    W.Tooltip(B.resetRun, RTEXT.reset, RTEXT.resetTip)
end

-- The run of e on B: shown (on: the part Übersicht) while the character's run is of e's instance.
function P.FillRun(B, e, on)
    local n, m
    if e and on then n, m = select(2, ns.Runs.Of(e.key)) end
    local show = n ~= nil
    B.runBar:SetShown(show)
    B.resetRun:SetShown(show)
    if not show then return end
    B.runBar.text:SetText(("%d/%d"):format(n, m))
    local w = m > 0 and math.floor(D.RUN.BAR_W * n / m + 0.5) or 0
    B.runBar.fill:SetWidth(math.max(1, w))
    B.runBar.fill:SetShown(w > 0)
end

-- A boss of dungeon dkey by its name: its place in the game's order (the facts' order), or nil.
local function bossKey(s) return type(s) == "string" and (s:lower():gsub("[^%w]", "")) or "" end
function P.BossIndex(dkey, name)
    local order = ns.Dungeons.BossOrder(dkey)
    if not order then return nil end
    local k = bossKey(name)
    for i, n in ipairs(order) do
        if bossKey(n) == k then return i end
    end
    return nil
end

-- Whether boss name of dkey is killed in the run. rank: its place in the game's order where the page
-- knows it (ns.Dungeons.JournalBosses matches by NPC when the loot data spells the name otherwise); npc:
-- a boss without an encounter (Ruuzlu) counts by its NPC once seen dead or looted (D-152).
function P.BossKilled(dkey, name, rank, npc)
    local i = dkey and (rank or P.BossIndex(dkey, name))
    if i then return ns.Runs.Killed(dkey, i) end
    return dkey ~= nil and npc ~= nil and ns.Runs.NpcBoss(dkey, npc) and ns.Runs.NpcKilled(dkey, npc) or false
end

-- The right-click menu of a boss row (e: the row's head) on B: mark it killed or not.
function P.BossMenu(B, owner, e)
    local dkey = B.entry and B.entry.key
    local i = dkey and (e.rank or P.BossIndex(dkey, e.text))
    if not i or not ns.Runs.Encounters(dkey) then
        -- a boss without an encounter: by its NPC (D-152)
        local npc = dkey and e.npc
        if not (npc and ns.Runs.NpcBoss(dkey, npc)) then return end
        local done = ns.Runs.NpcKilled(dkey, npc)
        W.Menu(owner, { { done and RTEXT.unmark or RTEXT.mark, function()
            if not ns.Runs.MarkNpc(dkey, npc, not done) then ns.msg(RTEXT.noMark) end
            ns.Refresh()
        end, tip = RTEXT.tip } })
        return
    end
    local killed = ns.Runs.Killed(dkey, i)
    W.Menu(owner, { { killed and RTEXT.unmark or RTEXT.mark, function()
        if not ns.Runs.Mark(dkey, i, not killed) then ns.msg(RTEXT.noMark) end
        ns.Refresh()
    end, tip = RTEXT.tip } })
end

---------------------------------------------------------------------------
-- The instance map
---------------------------------------------------------------------------
local MTEXT = {
    none = L["Für diese Instanz hat das Spiel keine Karte."],
    unknown = L["Amisia kennt die Karte dieser Instanz noch nicht."],
    floor = L["Ebene %d von %d"],
    hint = L["Mausrad: zoomen · Ziehen: verschieben"],
    hidden = L["Das Spiel zeigt deine Position hier nicht."],
    prev = L["Ebene darüber"], next = L["Ebene darunter"],
    entrance = L["Eingang"],
    spot = L["Ort nach Classic-Daten, in Forever kann er abweichen."],
    killed = L["In diesem Lauf getötet"],
    boss = L["Boss"],
}
local MAP_ARROW = "Interface\\Minimap\\MinimapArrow"
-- the boss spots: the client's skull, as the run planner's boss track; the entrance: the map legend's dungeon mark
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
local ENTRANCE_ATLAS = "Dungeon"
local ENTRANCE_FILE = D.ACCESS.MAP

-- The art of a floor (uiMapID): { w, h, tileW, tileH, files }, or nil when the client has none.
local function floorArt(uiMap)
    local M = C_Map
    if not (M and M.GetMapArtLayers and M.GetMapArtLayerTextures) then return nil end
    local ok, layers = pcall(M.GetMapArtLayers, uiMap)
    local info = ok and type(layers) == "table" and layers[1] or nil
    if type(info) ~= "table" then return nil end
    local ok2, files = pcall(M.GetMapArtLayerTextures, uiMap, 1)
    if not ok2 or type(files) ~= "table" or #files == 0 then return nil end
    local w, h = tonumber(info.layerWidth), tonumber(info.layerHeight)
    local tw, th = tonumber(info.tileWidth), tonumber(info.tileHeight)
    if not (w and h and tw and th) or w <= 0 or h <= 0 or tw <= 0 or th <= 0 then return nil end
    return { w = w, h = h, tileW = tw, tileH = th, files = files }
end

-- The tile map (F-270, D-202). ForeverDB's legend gives each tile q "quarter turns": where the texture's top edge
-- points on the map, 0 right (as stored), 1 down, 2 left, 3 up, that is q quarter turns clockwise. The corners of the
-- tile on screen show the texture's point turned back: one turn takes the screen corner (sx, sy) to the texture's
-- (sy, 1 - sx), so with q = 1 the texture's top-left corner lands top right and its top edge runs down the right side.
-- Always a turn, never a mirror (tests/test_dungeon_tile_map.lua checks it). As SetTexCoord's eight numbers: ULx,
-- ULy, LLx, LLy, URx, URy, LRx, LRy, for the part (u0..u1, v0..v1 of the tile on screen) that is drawn.
local function turnCoords(q, u0, u1, v0, v1)
    local c = {}
    for i, s in ipairs({ { u0, v0 }, { u0, v1 }, { u1, v0 }, { u1, v1 } }) do
        local u, v = s[1], s[2]
        for _ = 1, q % 4 do u, v = v, 1 - u end
        c[2 * i - 1], c[2 * i] = u, v
    end
    return c
end
local TURN = { [0] = turnCoords(0, 0, 1, 0, 1), turnCoords(1, 0, 1, 0, 1), turnCoords(2, 0, 1, 0, 1), turnCoords(3, 0, 1, 0, 1) }
P.TURN = TURN

-- A tile cut to its floor (fw x fh pixels): { fdid, x, y, w, h, coords } of the part inside, nil when none is. Some
-- tiles reach far past the floor (the Deadmines' land above); cut here, they never draw outside the map.
local function cutTile(fd, x, y, w, h, q, fw, fh)
    local x0, y0 = math.max(x, 0), math.max(y, 0)
    local x1, y1 = math.min(x + w, fw), math.min(y + h, fh)
    if x1 <= x0 or y1 <= y0 then return nil end
    return { fd, x0, y0, x1 - x0, y1 - y0, turnCoords(q, (x0 - x) / w, (x1 - x) / w, (y0 - y) / h, (y1 - y) / h) }
end
P.CutTile = cutTile

-- The tile map of a dungeon or raid key from Data/DungeonMaps.lua (lazy, ns.Data): { inst, floors = { { name, w, h,
-- tiles = { { fdid, x, y, w, h, texture coords } } } } (cut to the floor), spots = { { floor, x, y, key, n } }, ent = { floor, x, y } }, or nil.
-- One instance may hold several keys (the wings of the Scarlet Monastery): they share it.
local tileCache = {}
function P.TileMap(dkey)
    local f = dkey and ns.Runs.Fact(dkey)
    local inst = f and tonumber(f.inst)
    if not inst or not ns.HasData("DUNGEON_MAPS") then return nil end
    local all = ns.Data("DUNGEON_MAPS")
    if tileCache.src ~= all then tileCache = { src = all } end
    local m = tileCache[inst]
    if m ~= nil then return m or nil end
    local r = type(all) == "table" and all[inst] or nil
    if type(r) ~= "table" or type(r.f) ~= "table" or #r.f == 0 then
        tileCache[inst] = false
        return nil
    end
    m = { inst = inst, floors = {}, spots = {} }
    for i, fl in ipairs(r.f) do
        local fw, fh = math.max(1, tonumber(fl[2]) or 1), math.max(1, tonumber(fl[3]) or 1)
        local tiles = {}
        for fd, x, y, w, h, q in tostring(fl[4] or ""):gmatch("(%d+):(%-?%d+):(%-?%d+):(%d+):(%d+):(%d)") do
            w, h = tonumber(w), tonumber(h)
            if w > 0 and h > 0 then
                tiles[#tiles + 1] = cutTile(tonumber(fd), tonumber(x), tonumber(y), w, h, tonumber(q), fw, fh)
            end
        end
        m.floors[i] = { name = type(fl[1]) == "string" and fl[1] or "", w = fw, h = fh, tiles = tiles }
    end
    for _, b in ipairs(type(r.b) == "table" and r.b or {}) do
        if m.floors[b[1]] then m.spots[#m.spots + 1] = { floor = b[1], x = b[2], y = b[3], key = b[4], n = b[5] } end
    end
    if type(r.e) == "table" and m.floors[r.e[1]] then m.ent = { floor = r.e[1], x = r.e[2], y = r.e[3] } end
    tileCache[inst] = m
    return m
end

-- The floor a key's map opens on: the one of its first boss (a wing of a shared instance), else the first.
local function startFloor(tm, dkey)
    local best
    for _, s in ipairs(tm.spots) do
        if s.key == dkey and (not best or s.n < best.n) then best = s end
    end
    return best and best.floor or 1
end

-- The room the map has (its clip's size; before the first layout the page's).
local function roomOf(v)
    local w, h = v.clip:GetWidth() or 0, v.clip:GetHeight() or 0
    if w <= 0 then w = T.PAGE_W_NOW or T.PAGE_W end
    if h <= 0 then h = 300 end
    return w, h
end

-- Places the tiles at the zoom and the offset (kept inside the map's edges).
local function layoutMap(v)
    local art = v.art
    if not art then return end
    local rw, rh = roomOf(v)
    local fit = math.min(rw / art.w, rh / art.h)
    local s = fit * v.zoom
    local mw, mh = art.w * s, art.h * s
    -- the offset keeps the map in the room; smaller than the room it is centred
    local function clamp(o, size, room)
        if size <= room then return (room - size) / 2 end
        return math.max(room - size, math.min(0, o))
    end
    v.ox, v.oy = clamp(v.ox, mw, rw), clamp(v.oy, mh, rh)
    v.canvas:ClearAllPoints()
    v.canvas:SetPoint("TOPLEFT", v.clip, "TOPLEFT", v.ox, -v.oy)
    v.canvas:SetSize(mw, mh)
    if art.list then
        -- the tile map: each tile at its place and size in floor pixels (cut to the floor)
        for i, t in ipairs(v.tiles) do
            local d = art.list[i]
            if d then
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", v.canvas, "TOPLEFT", d[2] * s, -d[3] * s)
                t:SetSize(math.max(1, d[4] * s), math.max(1, d[5] * s))
            end
        end
    else
        local cols = math.ceil(art.w / art.tileW)
        for i, t in ipairs(v.tiles) do
            if i <= #art.files then
                local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", v.canvas, "TOPLEFT", c * art.tileW * s, -r * art.tileH * s)
                t:SetSize(art.tileW * s, art.tileH * s)
            end
        end
    end
    v.scale = s
    if v.pin.x then
        v.pin:ClearAllPoints()
        v.pin:SetPoint("CENTER", v.canvas, "TOPLEFT", v.pin.x * mw, -v.pin.y * mh)
    end
    -- the boss spots and the entrance (percent of the floor)
    for _, p in ipairs(v.spots) do
        if p:IsShown() and p.x then
            p:ClearAllPoints()
            p:SetPoint("CENTER", v.canvas, "TOPLEFT", p.x / 100 * mw, -p.y / 100 * mh)
        end
    end
end

-- The spot pin i of the map view (a boss or the entrance), made on first use.
local function spotPin(v, i)
    local p = v.spots[i]
    if p then return p end
    local M = D.MAP
    p = CreateFrame("Frame", nil, v.canvas)
    p:SetSize(M.SPOT, M.SPOT)
    p:SetFrameLevel(v.canvas:GetFrameLevel() + 2)
    p.icon = p:CreateTexture(nil, "OVERLAY")
    p.icon:SetAllPoints()
    p:EnableMouse(true)
    v.spots[i] = p
    return p
end

-- The boss spots of floor fi of the tile map tm and its entrance, for key dkey (the bosses of a sibling wing say
-- whose they are).
local function fillSpots(v, tm, fi, dkey)
    local n = 0
    for _, s in ipairs(tm and tm.spots or {}) do
        if s.floor == fi then
            n = n + 1
            local p = spotPin(v, n)
            local fact = s.key and ns.Runs.Fact(s.key)
            local name = fact and type(fact.order) == "table" and fact.order[s.n] or MTEXT.boss
            local killed = fact and P.BossKilled(s.key, name, s.n) or false
            p.icon:SetTexture(SKULL)
            p.icon:SetDesaturated(killed)
            p.icon:SetAlpha(killed and T.DBOSS.DIM_ALPHA or 1)
            p.x, p.y, p.kind, p.title = s.x, s.y, "boss", name
            local lines = {}
            if fact and s.key ~= dkey and ns.Dungeons and ns.Dungeons.Name then lines[#lines + 1] = ns.Dungeons.Name(fact) end
            if killed then lines[#lines + 1] = MTEXT.killed end
            lines[#lines + 1] = MTEXT.spot
            p.tip = table.concat(lines, "\n")
            W.Tooltip(p, p.title, p.tip)
            p:Show()
        end
    end
    local e = tm and tm.ent
    if e and e.floor == fi then
        n = n + 1
        local p = spotPin(v, n)
        if W.HasAtlas(ENTRANCE_ATLAS) then p.icon:SetAtlas(ENTRANCE_ATLAS) else p.icon:SetTexture(ENTRANCE_FILE) end
        p.icon:SetDesaturated(false)
        p.icon:SetAlpha(1)
        p.x, p.y, p.kind, p.title, p.tip = e.x, e.y, "entrance", MTEXT.entrance, MTEXT.spot
        W.Tooltip(p, p.title, p.tip)
        p:Show()
    end
    for i = n + 1, #v.spots do
        v.spots[i].x = nil
        v.spots[i]:Hide()
    end
end

-- The map view on B from top (a SetPoint offset) to the page's bottom: the floor row (arrows, the
-- floor's name and "Ebene 1 von 2", the hint), the map clipped under it.
function P.BuildMap(B, top)
    local M = D.MAP
    local v = CreateFrame("Frame", nil, B)
    v:SetPoint("TOPLEFT", 0, top)
    v:SetPoint("BOTTOMRIGHT", 0, B:Bottom())
    v.prev = W.ArrowButton(v, "left", M.ARROW, function() v.floor = v.floor - 1 P.FillMap(B, B.entry) end)
    v.prev:SetPoint("TOPLEFT", 0, -(M.BAR_H - M.ARROW) / 2)
    W.Tooltip(v.prev, MTEXT.prev)
    v.label = W.Text(v, T.FONT.title, M.LABEL_W)
    v.label:SetPoint("LEFT", v.prev, "RIGHT", M.GAP, 0)
    v.next = W.ArrowButton(v, "right", M.ARROW, function() v.floor = v.floor + 1 P.FillMap(B, B.entry) end)
    v.next:SetPoint("LEFT", v.label, "RIGHT", M.GAP, 0)
    W.Tooltip(v.next, MTEXT.next)
    v.hint = W.Text(v, T.FONT.hint, M.HINT_W)
    v.hint:SetPoint("TOPRIGHT", -T.LAYOUT.TEXT_X, -(M.BAR_H - 12) / 2)
    v.hint:SetJustifyH("RIGHT")
    v.hint:SetText(MTEXT.hint)
    v.inset = W.Inset(v)
    v.inset:SetPoint("TOPLEFT", 0, -(M.BAR_H + M.GAP))
    v.inset:SetPoint("BOTTOMRIGHT", 0, 0)
    v.clip = CreateFrame("Frame", nil, v.inset)
    v.clip:SetPoint("TOPLEFT", 3, -3)
    v.clip:SetPoint("BOTTOMRIGHT", -3, 3)
    if v.clip.SetClipsChildren then v.clip:SetClipsChildren(true) end
    v.canvas = CreateFrame("Frame", nil, v.clip)
    -- the last column and row of tiles reach past the map's edge
    if v.canvas.SetClipsChildren then v.canvas:SetClipsChildren(true) end
    v.tiles = {}
    v.spots = {}
    v.pin = v.canvas:CreateTexture(nil, "OVERLAY")
    v.pin:SetTexture(MAP_ARROW)
    v.pin:SetSize(M.PIN, M.PIN)
    v.pin:Hide()
    v.none = W.Text(v.clip, T.FONT.dim, 400, true)
    v.none:SetPoint("CENTER")
    v.none:SetJustifyH("CENTER")
    v.none:SetText(MTEXT.none)
    v.floor, v.zoom, v.ox, v.oy = 1, 1, 0, 0
    -- the wheel zooms at the cursor, a drag moves the map
    v.clip:EnableMouse(true)
    v.clip:EnableMouseWheel(true)
    local function cursor()
        local x, y = GetCursorPosition()
        local sc = v.clip:GetEffectiveScale()
        sc = sc > 0 and sc or 1
        local left, top2 = v.clip:GetLeft() or 0, v.clip:GetTop() or 0
        return (x or 0) / sc - left, top2 - (y or 0) / sc
    end
    v.clip:SetScript("OnMouseWheel", function(_, delta)
        if not v.art then return end
        local old = v.zoom
        v.zoom = math.max(1, math.min(M.ZOOM_MAX, v.zoom * (delta > 0 and M.WHEEL or 1 / M.WHEEL)))
        local cx, cy = cursor()
        local k = v.zoom / old
        v.ox, v.oy = cx - (cx - v.ox) * k, cy - (cy - v.oy) * k
        layoutMap(v)
    end)
    v.clip:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" or not v.art then return end
        local sx, sy = cursor()
        local ox, oy = v.ox, v.oy
        self:SetScript("OnUpdate", ns.Perf.Wrap("OnUpdate Journal map drag", function()
            local x, y = cursor()
            v.ox, v.oy = ox + (x - sx), oy + (y - sy)
            layoutMap(v)
        end))
    end)
    local function stop(self) self:SetScript("OnUpdate", nil) end
    v.clip:SetScript("OnMouseUp", stop)
    v.clip:SetScript("OnHide", stop)
    v.clip:SetScript("OnSizeChanged", function() layoutMap(v) end)
    v:Hide()
    B.mapView = v
    return v
end

-- The floors of a dungeon or raid key: the facts' maps, else the ones learned inside (Runs.lua), or
-- an empty list.
function P.Floors(dkey)
    local f = dkey and ns.Runs.Fact(dkey)
    if f and type(f.maps) == "table" and #f.maps > 0 then return f.maps end
    return f and ns.Runs.Floors(f.inst) or {}
end

-- Whether the client keeps the map from addons now (Enum.AddOnRestrictionType.Map, 4; on in instances since
-- the game update of 2026-12-05, self-test 2026-12-09; D-210).
local function mapLocked()
    local E = _G.Enum and Enum.AddOnRestrictionType
    return ns.AddOnRestricted(E and E.Map or 4)
end

-- Whether the character stands in the instance of key (one of the keys of its map, D-106).
local function standsIn(key)
    if not (key and ns.Runs and ns.Runs.Here) then return false end
    local k, _, keys = ns.Runs.Here()
    if k == key then return true end
    for _, x in ipairs(keys or {}) do
        if x == key then return true end
    end
    return false
end

-- Whether the client has the art of any of these floors (uiMap ids).
local function anyArt(floors)
    for _, id in ipairs(floors) do
        if floorArt(id) then return true end
    end
    return false
end

-- Fills the map view with e's floor v.floor (another instance starts on its first floor, zoomed out; a tile map on
-- the floor of the key's first boss). The client's own art of the floors wins; without it the tile map of
-- Data/DungeonMaps.lua (F-270, D-202); without both the texts "no map" or "not known yet".
function P.FillMap(B, e)
    local v = B.mapView
    local key = e and e.key
    local floors = P.Floors(key)
    local tm = not anyArt(floors) and P.TileMap(key) or nil
    if v.key ~= key then v.key, v.floor, v.zoom, v.ox, v.oy = key, tm and startFloor(tm, key) or 1, 1, 0, 0 end
    local count = tm and #tm.floors or #floors
    v.floor = math.max(1, math.min(count, v.floor))
    v.tileMap = tm
    local uiMap = not tm and floors[v.floor] or nil
    local place = tm and ("tiles:" .. tm.inst .. ":" .. v.floor) or uiMap
    if v.place ~= place then v.zoom, v.ox, v.oy = 1, 0, 0 end
    v.place, v.uiMap = place, uiMap
    local art
    local name = ""
    if tm then
        local fl = tm.floors[v.floor]
        art = #fl.tiles > 0 and { w = fl.w, h = fl.h, list = fl.tiles } or nil
        name = fl.name
    else
        art = uiMap and floorArt(uiMap) or nil
        if uiMap and C_Map and C_Map.GetMapInfo then
            local ok, info = pcall(C_Map.GetMapInfo, uiMap)
            name = ok and type(info) == "table" and ns.Plain(info.name) or ""
        end
    end
    v.art = art
    v.label:SetText(count > 1 and ("%s  " .. GREY .. MTEXT.floor .. "|r"):format(name or "", v.floor, count) or (name or ""))
    v.prev:SetShown(count > 1)
    v.next:SetShown(count > 1)
    v.prev:SetEnabled(v.floor > 1)
    v.next:SetEnabled(v.floor < count)
    v.none:SetText(count == 0 and MTEXT.unknown or MTEXT.none)
    v.none:SetShown(art == nil)
    v.hint:SetShown(art ~= nil)
    local files = art and (art.list or art.files) or {}
    for i = #v.tiles + 1, #files do v.tiles[i] = v.canvas:CreateTexture(nil, "ARTWORK") end
    for i, t in ipairs(v.tiles) do
        local f = files[i]
        if f then
            local c = art.list and f[6] or TURN[0]
            t:SetTexture(art.list and f[1] or f)
            t:SetTexCoord(c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8])
            t:Show()
        else
            t:Hide()
        end
    end
    fillSpots(v, art and tm or nil, v.floor, key)
    -- the player on this floor (inside the instance; since the game update of 2026-12-05 the client's map
    -- restriction keeps the place, the map and the facing from addons in instances, D-210). Standing in this
    -- instance without a place while the restriction is on, or on this floor without a place, the hint says so
    -- instead of the zoom hint.
    v.pin.x, v.pin.y = nil, nil
    local onFloor = mapLocked() and standsIn(key)
    if art and uiMap and C_Map then
        if C_Map.GetBestMapForUnit then
            local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
            onFloor = onFloor or (ok and tonumber(ns.Plain(m)) == uiMap)
        end
        if C_Map.GetPlayerMapPosition then
            local ok, pos = pcall(C_Map.GetPlayerMapPosition, uiMap, "player")
            if ok and type(pos) == "table" then
                local x, y
                if type(pos.GetXY) == "function" then
                    local okXY, px, py = pcall(pos.GetXY, pos)
                    if okXY then x, y = px, py end
                else
                    x, y = pos.x, pos.y
                end
                x, y = tonumber(ns.Plain(x)), tonumber(ns.Plain(y))
                if x and y and x > 0 and y > 0 and x < 1 and y < 1 then v.pin.x, v.pin.y = x, y end
            end
        end
    end
    v.pin:SetShown(v.pin.x ~= nil)
    v.hint:SetText(onFloor and v.pin.x == nil and art and MTEXT.hidden or MTEXT.hint)
    layoutMap(v)
end

---------------------------------------------------------------------------
-- The keys (F-266, D-199): each key with its state, then the steps that lead to it
---------------------------------------------------------------------------
local ATEXT = {
    need = { required = L["nötig"], optional = L["optional"] },
    why = { door = L["öffnet die Instanz"], part = L["öffnet einen Teil"], summon = L["ruft einen Boss"],
        attune = L["Einstimmung"], boss = L["für einen Boss"] },
    badge = { required = L["NÖTIG"], optional = L["OPTIONAL"] },
    one = L["Einer der Gruppe reicht."], each = L["Jeder braucht sie selbst."],
    have = L["Schlüssel da"], missing = L["Kein Schlüssel"],
    attuned = L["Eingestimmt"], notAttuned = L["Nicht eingestimmt"],
    how = L["SO BEKOMMST DU IHN"], count = L["%d/%d erledigt"],
    noWay = L["Amisia kennt keinen Weg zu diesem Schlüssel."],
    done = L["Erledigt"], next = L["Nächster Schritt"],
    step = L["%d. %s"], unknown = L["Quest %d"], oneOf = L["Eine von: %s"],
    inside = L["im Dungeon (Eingang: %s %s)"], nowhere = L["Ort unbekannt"], access = L["Zugang: %s"],
    way = L["Wegpunkt"], wayTip = L["Setzt Amisias Ziel und, wo es geht, den Wegpunkt des Spiels auf diesen Schritt."],
    map = L["Weltkarte"], mapTip = L["Setzt das Ziel und öffnet die Weltkarte dort (nicht in Instanzen und im Kampf)."],
    noPlace = L["Für diesen Schritt kennt Amisia keinen Ort."],
    rowTip = L["Klick: Wegpunkt zu diesem Schritt."],
    none = L["Für diese Instanz kennt Amisia keinen Schlüssel."],
}

-- The keys of a dungeon or raid key (the facts' keys), or nil without any.
function P.Keys(dkey)
    local f = dkey and ns.Runs.Fact(dkey)
    return f and type(f.keys) == "table" and #f.keys > 0 and f.keys or nil
end

-- Whether the character has item id (bags, bank, key ring).
local function hasItem(id)
    local f = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
    if type(f) ~= "function" then return false end
    local ok, n = pcall(f, id, true, false, true)
    return ok and (tonumber(ns.Plain(n)) or 0) > 0
end

P.HasItem = hasItem
P.KEY_TEXT = ATEXT

-- Whether key k is an attunement every member needs (one = false; without the field: why "attune").
local function eachNeeds(k)
    if k.one ~= nil then return k.one == false end
    return k.why == "attune"
end
P.EachNeeds = eachNeeds

-- The steps that lead to key k for the character's faction: steps for both, else stepsA or stepsH.
local function keySteps(k)
    if type(k.steps) == "table" then return k.steps end
    local faction = UnitFactionGroup and ns.Plain(UnitFactionGroup("player"))
    local list = (faction == "Alliance" and k.stepsA) or (faction == "Horde" and k.stepsH) or nil
    return type(list) == "table" and list or {}
end
P.KeySteps = keySteps

-- The client's title of a quest (its language), else the dungeon quest data's, else the data's English.
local function questTitle(qid, s)
    local Q = _G.C_QuestLog
    local f = type(Q) == "table" and Q.GetTitleForQuestID
    if type(f) == "function" then
        local ok, t = pcall(f, qid)
        t = ok and ns.Plain(t) or nil
        if type(t) == "string" and t ~= "" then return t end
    end
    local node = ns.Dungeons.QuestNode(qid)
    if node and node.title and node.title ~= "?" then return node.title end
    return s and s.t or ATEXT.unknown:format(qid)
end

-- The state of a quest by the client's flags and the quest data: done, ready, active, locked, gone or open.
local function questState(qid)
    local Dn = ns.Dungeons
    local node = Dn.QuestNode(qid)
    local st = node and Dn.QuestState(node) or (Dn.OwnQuestState and Dn.OwnQuestState(qid)) or "open"
    if st == "na" then st = "open" end
    return st, node
end

-- Where a step leads: point (or nil), the dungeon it lies in (or nil). Its own points, a quest's points of the
-- dungeon quest data, else the entrance of the dungeon it lies in.
local function stepPlace(p, qid, inside)
    local Map = ns.Map
    local pts = Map and Map.ParsePoints and Map.ParsePoints(p) or {}
    if #pts == 0 and qid then
        local node = ns.Dungeons.QuestNode(qid)
        if node and node.points and Map then pts = Map.ParsePoints(node.points) end
    end
    if #pts > 0 then return (ns.MapNearest(pts)), nil end
    if type(inside) == "string" then return ns.DungeonEntrance and (ns.DungeonEntrance(inside)) or nil, inside end
    return nil, nil
end

local PROGRESS = { done = true, ready = true, active = true }

-- The steps of key k (of dungeon dkey) as the character stands: { n, s (the data's step), quest (true for a quest
-- step), qid, title, giver, point, inside, state (done, ready, active, open, locked, gone; an action: done or
-- "action"), done, next (the first not done), key (the map target's key) }, the number done. A later step done or
-- in the log makes every earlier one done, the key there all of them (F-266).
function P.StepStates(k, dkey, have)
    if have == nil then have = hasItem(k.item) end
    local out = {}
    for n, s in ipairs(keySteps(k)) do
        if type(s) == "table" then
            local e = { n = n, s = s, quest = s.k == "q" }
            if e.quest then
                local alts = type(s.alt) == "table" and s.alt or { { q = s.q, t = s.t, g = s.g, p = s.p } }
                local pick, best
                local cands, owner = {}, {}
                for _, a in ipairs(alts) do
                    local qid = tonumber(a.q)
                    if qid then
                        local st = questState(qid)
                        if PROGRESS[st] and (not best or st == "done") then pick, best = a, st end
                        local pt = stepPlace(a.p, qid, nil)
                        if pt then
                            cands[#cands + 1] = pt
                            owner[pt] = a
                        end
                    end
                end
                if not pick then
                    local near = ns.MapNearest(cands)
                    pick = near and owner[near] or alts[1]
                end
                e.qid = tonumber(pick.q)
                e.state = best or (e.qid and questState(e.qid)) or "open"
                local title = e.qid and questTitle(e.qid, pick) or "?"
                e.title = #alts > 1 and ATEXT.oneOf:format(title) or title
                e.giver = (e.qid and ns.Map and ns.Map.OwnName and ns.Map.OwnName("Q:" .. e.qid)) or pick.g
                if not e.giver and e.qid then
                    local node = ns.Dungeons.QuestNode(e.qid)
                    e.giver = node and node.giver or nil
                end
                e.point, e.inside = stepPlace(pick.p, e.qid, s.inside)
                e.key = e.qid and ("Q:" .. e.qid) or nil
            else
                e.title = ns.AccessText(s.t) or "?"
                e.giver = s.g
                e.point, e.inside = stepPlace(s.p, nil, s.inside)
                e.state = (tonumber(s.i) and hasItem(tonumber(s.i))) and "done" or "action"
                e.key = ("Z:%s:%d:%d"):format(tostring(dkey), tonumber(k.item) or 0, n)
            end
            e.desc = ns.AccessText(s.d)
            out[#out + 1] = e
        end
    end
    -- a later step done or under way: the earlier ones are done; the key there: all of them
    local last = 0
    for i, e in ipairs(out) do
        if PROGRESS[e.state] or (not e.quest and e.state == "done") then last = i end
    end
    local done, open = 0, false
    for i, e in ipairs(out) do
        if have or i < last then e.state = "done" end
        e.done = e.state == "done" or e.state == "gone"
        if e.done then
            done = done + 1
        else
            if e.state == "open" and open then e.state = "locked" end
            if not open then e.next = true end
            open = true
        end
    end
    return out, done
end

-- The rows of the keys: each key, then the line "SO BEKOMMST DU IHN" (or that Amisia knows no way) and its steps.
local function accessRows(dkey)
    local out = {}
    for _, k in ipairs(P.Keys(dkey) or {}) do
        if type(k) == "table" and tonumber(k.item) then
            local have = hasItem(k.item)
            out[#out + 1] = { kind = "key", k = k, have = have }
            local steps, done = P.StepStates(k, dkey, have)
            if #steps == 0 then
                out[#out + 1] = { kind = "noway" }
            else
                out[#out + 1] = { kind = "head", done = done, total = #steps }
                for _, e in ipairs(steps) do
                    e.kind, e.k = "step", k
                    out[#out + 1] = e
                end
            end
        end
    end
    return out
end

-- The note of an access target for the map pin's tooltip ("Zugang: <Schlüssel>"): a step's own key (Z:) names
-- its item; a quest step's key the one set from this tab in this session.
local notes = {}
function ns.AccessNote(key)
    if type(key) ~= "string" then return nil end
    local item = key:match("^Z:[^:]+:(%d+):%d+$")
    if item then return ATEXT.access:format(ns.ItemName and ns.ItemName(tonumber(item)) or ("#" .. item)) end
    return notes[key]
end

-- "Alchemist Arbington · Westliche Pestländer 42, 84", "Rattlegore · im Dungeon (Eingang: <Zone> 70, 74)", "Ort unbekannt".
local function placeLine(e)
    local Map = ns.Map
    local where
    if e.point and Map then
        local zone, xy = Map.ZoneName(e.point.map), Map.Coords(e.point)
        where = e.inside and ATEXT.inside:format(zone, xy) or ("%s %s"):format(zone, xy)
    else
        where = ATEXT.nowhere
    end
    return e.giver and (e.giver .. " · " .. where) or where
end
P.PlaceLine = placeLine

-- Wegpunkt (open false) or Weltkarte (open true) for a step row's item: Amisia's target, the client's waypoint and
-- world map only where Map.ClientSafe allows (ns.MapSetPoint and ns.MapShowOnWorldMap keep D-62, D-64).
local function goStep(e, open)
    if type(e) ~= "table" or e.kind ~= "step" then return end
    if not e.point then
        ns.msg(ATEXT.noPlace)
        return
    end
    if e.k and e.key and e.key:sub(1, 2) == "Q:" then notes[e.key] = ATEXT.access:format(ns.ItemName and ns.ItemName(e.k.item) or "?") end
    local ok, why = ns.MapSetPoint(e.point, e.title, e.key)
    if ok and open and ns.MapShowOnWorldMap then ns.MapShowOnWorldMap(e.point) end
    K.say(ok, why)
end
P.GoStep = goStep

-- A plaque: a dark ground, a thin edge, a word.
local function newBadge(parent)
    local A = D.ACCESS
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(A.BADGE_H)
    b.bg = W.Flat(b, 0, 0, 0, 0)
    b.edges = W.Border(b, 0, 0, 0, 0)
    b.text = W.Text(b, T.FONT.text)
    b.text:SetPoint("CENTER", 0, 0)
    b:Hide()
    return b
end
local function fillBadge(b, text, bg, edge, tc)
    b.bg:SetColorTexture(bg[1], bg[2], bg[3], bg[4])
    W.SetBorderColor(b.edges, edge[1], edge[2], edge[3], edge[4])
    b.text:SetText(text)
    b.text:SetTextColor(tc[1], tc[2], tc[3])
    b:SetWidth((b.text:GetStringWidth() or 20) + 2 * D.ACCESS.BADGE_PAD)
    b:Show()
end

local function colored(c, text) return ("|cff%02x%02x%02x%s|r"):format(c[1] * 255, c[2] * 255, c[3] * 255, text) end

-- The mark of a step: the client's quest marks (D.QuestStateArt), the map legend's diamond for an action.
local function setMark(t, e)
    local A = D.ACCESS
    if not e.quest and e.state ~= "done" then
        if W.HasAtlas(A.DIAMOND) then
            t:SetAtlas(A.DIAMOND)
        else
            t:SetTexture(A.MAP)
        end
        t:SetVertexColor(1, 1, 1)
        return
    end
    local art, shade = ns.Dungeons.QuestStateArt(e.state)
    t:SetTexture(art)
    t:SetVertexColor(shade, shade, shade)
end

local function hasFile(path) return not (GetFileIDFromPath and GetFileIDFromPath(path) == nil) end

-- The keys view on B from top: a list of rows ROW_H high: a key (icon, name with NÖTIG/OPTIONAL, what it
-- opens, who needs it, have or not), the line over its steps, each step (mark, title, where, what to do,
-- Wegpunkt and Weltkarte; a click on the row sets the waypoint).
function P.BuildAccess(B, top)
    local A = D.ACCESS
    local list = W.List(B, 5, A.ROW_H, function(r)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(A.ICON, A.ICON)
        r.icon:SetPoint("LEFT", 4, 0)
        r.mark = r:CreateTexture(nil, "ARTWORK")
        r.mark:SetSize(A.STEP_ICON, A.STEP_ICON)
        r.mark:SetPoint("TOPLEFT", A.STEP_X, A.LINE_Y[1])
        r.lines = {}
        for i = 1, 3 do r.lines[i] = W.Text(r, i == 1 and T.FONT.text or T.FONT.dim) end
        for _, fs in ipairs(r.lines) do
            if fs.SetWordWrap then fs:SetWordWrap(false) end
            if fs.SetMaxLines then fs:SetMaxLines(1) end
        end
        r.right = W.Text(r, T.FONT.text)
        r.right:SetPoint("RIGHT", -6, 0)
        r.right:SetJustifyH("RIGHT")
        r.need = newBadge(r)
        r.state = newBadge(r)
        r.state:SetPoint("TOPRIGHT", -6, A.LINE_Y[1])
        r.map = W.IconButton(r, A.BTN, { atlas = A.DIAMOND, file = A.MAP }, function(self)
            goStep(self:GetParent().item, true)
        end, "?")
        r.map:SetPoint("RIGHT", -6, 0)
        r.way = W.IconButton(r, A.BTN, hasFile(A.ARROW) and { file = A.ARROW } or {}, function(self)
            goStep(self:GetParent().item, false)
        end, "»")
        r.way:SetPoint("RIGHT", r.map, "LEFT", -A.BTN_GAP, 0)
        for _, b in ipairs({ r.way, r.map }) do
            b:SetScript("OnEnter", function(self)
                local e = self:GetParent().item
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                local way = self == self:GetParent().way
                GameTooltip:AddLine(way and ATEXT.way or ATEXT.map)
                GameTooltip:AddLine((e and e.point) and (way and ATEXT.wayTip or ATEXT.mapTip) or ATEXT.noPlace, 0.85, 0.85, 0.85, true)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
        r:SetScript("OnClick", function(self) goStep(self.item, false) end)
        r:SetScript("OnEnter", function(self)
            local e = self.item
            if not e or (e.kind ~= "key" and e.kind ~= "step") then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if e.kind == "key" and GameTooltip.SetItemByID then
                GameTooltip:SetItemByID(e.k.item)
            elseif e.kind == "step" then
                GameTooltip:AddLine(e.title or "?", A.NEXT[1], A.NEXT[2], A.NEXT[3])
                GameTooltip:AddLine(placeLine(e), 0.7, 0.7, 0.7, true)
                if e.desc then GameTooltip:AddLine(e.desc, 1, 1, 1, true) end
                GameTooltip:AddLine(e.point and ATEXT.rowTip or ATEXT.noPlace, 0.6, 0.6, 0.6, true)
            end
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end, function(r, e)
        local L1, L2, L3 = r.lines[1], r.lines[2], r.lines[3]
        local step, key = e.kind == "step", e.kind == "key"
        local x = key and A.TEXT_X or step and (A.STEP_X + A.STEP_ICON + 6) or A.TEXT_X
        local room = step and (A.BTN * 2 + A.BTN_GAP + 12) or 110
        for i, fs in ipairs(r.lines) do
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", x, A.LINE_Y[i])
            fs:SetPoint("TOPRIGHT", -room, A.LINE_Y[i])
            fs:SetText("")
        end
        r.icon:SetShown(key)
        r.mark:SetShown(step)
        r.need:Hide()
        r.state:Hide()
        r.right:SetText("")
        r.way:SetShown(step)
        r.map:SetShown(step)
        if key then
            local k, DT = e.k, T.DTABLE
            local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(k.item)
            r.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            L1:SetText(K.itemText(k.item))
            -- the plaque right after the name (a key's name is short; the cap keeps it on the row)
            local w = math.min(L1:GetStringWidth() or 0, 300)
            r.need:ClearAllPoints()
            r.need:SetPoint("LEFT", L1, "LEFT", w + 6, 0)
            if k.need == "required" then
                fillBadge(r.need, ATEXT.badge.required, DT.DAY_BG, DT.DAY_EDGE, DT.DAY_TEXT)
            else
                fillBadge(r.need, ATEXT.badge.optional, A.OPT_BG, A.OPT_EDGE, A.OPT_TEXT)
            end
            L2:SetText(k.opens and ns.AccessText(k.opens) or ATEXT.why[k.why] or "")
            local each = eachNeeds(k)
            L3:SetText(each and ATEXT.each or ATEXT.one)
            if e.have then
                fillBadge(r.state, each and ATEXT.attuned or ATEXT.have, DT.NEW_BG, DT.NEW_EDGE, DT.NEW_TEXT)
            else
                fillBadge(r.state, each and ATEXT.notAttuned or ATEXT.missing, A.MISS_BG, A.MISS_EDGE, A.MISS)
            end
        elseif e.kind == "head" then
            L2:SetText(colored(A.NEXT, ATEXT.how))
            r.right:SetText(GREY .. ATEXT.count:format(e.done, e.total) .. "|r")
        elseif e.kind == "noway" then
            L2:SetText(GREY .. ATEXT.noWay .. "|r")
        else
            setMark(r.mark, e)
            local tag = e.done and ("  " .. colored(A.HAVE, ATEXT.done)) or (e.next and ("  " .. colored(A.NEXT, ATEXT.next))) or ""
            local title = ATEXT.step:format(e.n, e.title or "?")
            L1:SetText((e.done and (GREY .. title .. "|r") or title) .. tag)
            L2:SetText(placeLine(e))
            L3:SetText(e.desc or "")
            r.way:SetEnabled(e.point ~= nil)
            r.map:SetEnabled(e.point ~= nil)
            r.way:SetAlpha(e.point and 1 or 0.4)
            r.map:SetAlpha(e.point and 1 or 0.4)
        end
    end)
    list:SetPoint("TOPLEFT", 0, top)
    list:SetPoint("TOPRIGHT", -T.SCROLL_ROOM, top)
    W.FillTo(list, B, top, 5, A.ROW_H)
    list.empty = W.Text(list, T.FONT.dim, 400, true)
    list.empty:SetPoint("TOP", 0, -T.LAYOUT.EMPTY_Y)
    list.empty:SetText(ATEXT.none)
    list:Hide()
    B.accessView = list
    return list
end

local accessViews = {}
function P.FillAccess(B, e)
    accessViews[B] = true
    local rows = e and accessRows(e.key) or {}
    B.accessView:SetItems(rows)
    B.accessView.empty:SetShown(#rows == 0)
end

-- A quest taken, handed in or dropped, the bags changed: the part Zugang fills again, only while it shows
-- (ns.RefreshSoon draws once per frame); the client's completed flag can lag behind QUEST_TURNED_IN.
local function accessChanged()
    for B in pairs(accessViews) do
        if B.accessView and B.accessView:IsVisible() then
            if ns.RefreshSoon then ns.RefreshSoon() end
            return
        end
    end
end
ns.OnEvent("QUEST_TURNED_IN", function()
    accessChanged()
    if C_Timer and C_Timer.After then C_Timer.After(1, accessChanged) end
end)
ns.OnEvent("QUEST_ACCEPTED", accessChanged)
ns.OnEvent("QUEST_REMOVED", accessChanged)
ns.OnEvent("BAG_UPDATE_DELAYED", accessChanged)

---------------------------------------------------------------------------
-- The times (F-166, Gear/RunTimes.lua)
---------------------------------------------------------------------------
P.TIMES_HINT = L["Die Uhr läuft ab dem ersten Kampf nach dem Betreten und hält beim letzten Boss; draußen und ausgeloggt läuft sie weiter. Zwischenzeit: seit dem Start. Nicht beendete Läufe zählen nie als Bestzeit. /amisia zeiten zeigt das Fenster."]
local TTEXT = {
    best = L["Bester Lauf"], bosses = L["Bestzeit je Boss"], runs = L["Letzte Läufe"],
    boss = L["Boss"], split = L["Im besten Lauf"], seg = L["Schnellste Strecke"],
    when = L["Wann"], total = L["Zeit"], size = L["Gruppe"], who = L["Charakter"],
    players = L["%d Spieler"], open = L["nicht beendet"], kills = L["%d/%d Bosse"],
    none = L["Noch keine Zeiten für diese Instanz. Die Uhr läuft ab dem ersten Kampf nach dem Betreten und hält beim letzten Boss."],
    clear = L["Zeiten löschen"],
    clearTip = L["Löscht nach einer Rückfrage Bestzeit, Zeiten je Boss und Verlauf dieser Instanz."],
    segTip = L["Schnellste Strecke: die kürzeste Zeit vom Boss davor (oder vom Start) bis zu diesem Boss, aus allen beendeten Läufen."],
    gains = L["Mob-XP %s · Gold %s · Gegenstände %s · Ruf %d"],
}

-- What run r brought (F-180, F-235): the tooltip line of its row, or nil for a run older than those values.
local function gainsTip(r)
    if r.x == nil and r.g == nil and r.v == nil and r.f == nil then return nil end
    local money = ns.RunTimer and ns.RunTimer.Money or tostring
    return TTEXT.gains:format(tostring(r.x or 0), money(r.g or 0), money(r.v or 0), r.f or 0)
end
P.GainsTip = gainsTip

-- The rows of the times of dkey: the best run, the bosses with the best run's split and the fastest
-- segment, the last runs (date, time or "nicht beendet", group size, character).
local function timesRows(dkey)
    local RT = ns.RunTimes
    local times = RT.Of(dkey)
    if not times then return {} end
    local out = {}
    local encs = ns.Runs.Encounters(dkey) or {}
    local best = times.best
    if best then
        out[#out + 1] = { kind = "head", cells = { TTEXT.best, TTEXT.total, TTEXT.size, TTEXT.who } }
        out[#out + 1] = { kind = "row", cells = { ns.FmtDayTime(best.at), RT.Fmt(best.t), TTEXT.players:format(best.n), best.c } }
    end
    out[#out + 1] = { kind = "head", cells = { TTEXT.bosses, TTEXT.split, TTEXT.seg, "" }, tip = TTEXT.segTip }
    for i, x in ipairs(RT.Lines(dkey, nil)) do
        out[#out + 1] = { kind = "row", cells = { ("%d. %s"):format(i, x.name), x.best and RT.Fmt(x.best) or (GREY .. "-|r"),
            x.seg and RT.Fmt(x.seg) or (GREY .. "-|r"), "" } }
    end
    if #times.runs > 0 then
        out[#out + 1] = { kind = "head", cells = { TTEXT.runs, TTEXT.total, TTEXT.size, TTEXT.who } }
        for _, r in ipairs(times.runs) do
            local kills = 0
            for _ in pairs(r.s) do kills = kills + 1 end
            local t = r.d and RT.Fmt(r.t) or (GREY .. TTEXT.open .. " · " .. TTEXT.kills:format(kills, #encs) .. "|r")
            out[#out + 1] = { kind = "row", cells = { ns.FmtDayTime(r.at), t, TTEXT.players:format(r.n), r.c }, tip = gainsTip(r) }
        end
    end
    return out
end
P.TimesRows = timesRows

-- The times view on B from top: a list of four cells per row (gold heads), and the link "Zeiten
-- löschen" (B.clearTimes, in the header's line beside the run).
function P.BuildTimes(B, top)
    local X = D.TIMES
    local list = W.List(B, 5, X.ROW_H, function(r)
        r.cells = {}
        for i = 1, 4 do
            local fs = W.Text(r, T.FONT.text, X.W[i])
            fs:SetPoint("LEFT", X.X[i], 0)
            r.cells[i] = fs
        end
        r:SetScript("OnEnter", function(self)
            local e = self.item
            if not (e and e.tip) then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(e.tip, 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end, function(r, e)
        for i = 1, 4 do
            r.cells[i]:SetFontObject(e.kind == "head" and T.FONT.head or T.FONT.text)
            r.cells[i]:SetText(e.cells[i] or "")
        end
    end)
    list:SetPoint("TOPLEFT", 0, top)
    list:SetPoint("TOPRIGHT", -T.SCROLL_ROOM, top)
    W.FillTo(list, B, top, 5, X.ROW_H)
    list.empty = W.Text(list, T.FONT.dim, 400, true)
    list.empty:SetPoint("TOP", 0, -T.LAYOUT.EMPTY_Y)
    list.empty:SetText(TTEXT.none)
    list:Hide()
    B.timesView = list
    B.clearTimes = W.Link(B, TTEXT.clear, function()
        if B.entry then ns.RunTimes.ConfirmClear(B.entry.key) end
    end)
    W.Tooltip(B.clearTimes, TTEXT.clear, TTEXT.clearTip)
    B.clearTimes:Hide()
    return list
end

-- The times of e on B; on: the part Zeiten shows (the link only then, and only with times).
function P.FillTimes(B, e, on)
    local rows = (e and on) and timesRows(e.key) or {}
    if on then
        B.timesView:SetItems(rows)
        B.timesView.empty:SetShown(#rows == 0)
    end
    B.clearTimes:SetShown(on and #rows > 0 or false)
end
---------------------------------------------------------------------------
-- The own note (F-212, Gear/DungeonNotes.lua)
---------------------------------------------------------------------------
local NTEXT = {
    count = L["Länge %d/%d"],
    clear = L["Notiz leeren"],
    clearTip = L["Löscht die Notiz dieser Instanz und alle ihre Boss-Notizen."],
    clearAsk = L["Die Notiz von %s und ihre Boss-Notizen löschen?"],
    bosses = L["Notizen je Boss"],
    bossTip = L["Eine Zeile je Boss; sie steht in der Dungeon-Leiste unter dem Boss. Enter oder ein Klick daneben speichert, Escape nimmt die Änderung zurück."],
    gone = L["(Boss nicht mehr in der Liste)"],
    noBosses = L["Für diese Instanz kennt Amisia keine Bosse."],
}
P.NOTE_HINT = L["Schreib, was du dir merken willst; gespeichert wird beim Tippen. Shift + Klick auf ein Item fügt seinen Link ein. Beim Betreten zeigt die Dungeon-Leiste \"Notiz\", und der Chat nennt die erste Zeile (Einstellungen, Dungeon-Leiste)."]

-- the fields of the note views (both pages): a shift-clicked link lands in the one with the focus
local noteBoxes = {}
local lastInsert = {}   -- link, box, time: both hooks may run for one click
local function onInsertLink(link)
    if type(link) ~= "string" or not ns.ItemID(link) then return end
    local t = GetTime()
    for box in pairs(noteBoxes) do
        local same = lastInsert.link == link and lastInsert.box == box and lastInsert.t == t
        -- a link that would not fit whole is not put in (the cap would cut it)
        if box:HasFocus() and not same and #(box:GetText() or "") + #link <= (box.noteMax or 0) then
            lastInsert.link, lastInsert.box, lastInsert.t = link, box, t
            box:Insert(link)
            -- a link put in by code is no typing: the field keeps it itself
            if box.afterInsert then box.afterInsert(box) end
        end
    end
end
if type(ChatFrameUtil) == "table" and type(ChatFrameUtil.InsertLink) == "function" then
    hooksecurefunc(ChatFrameUtil, "InsertLink", ns.Perf.Wrap("Hook InsertLink Notiz", onInsertLink))
end
if type(ChatEdit_InsertLink) == "function" then
    hooksecurefunc("ChatEdit_InsertLink", ns.Perf.Wrap("Hook ChatEdit_InsertLink Notiz", onInsertLink))
end

local function setBox(box, text)
    if box:GetText() == text then return end
    box.setting = true
    box:SetText(text)
    box.setting = false
end

-- Every field of the note view lets go of the keyboard (each saves what it holds to its own key).
local function dropFocus(v)
    if v.area.box:HasFocus() then v.area.box:ClearFocus() end
    for _, r in ipairs(v.list and v.list.rows or {}) do
        if r.edit and r.edit:HasFocus() then r.edit:ClearFocus() end
    end
end

local function noteCount(v)
    local n = #(v.area.box:GetText() or "")
    v.count:SetText(NTEXT.count:format(n, ns.DungeonNotes.MAX_TEXT))
end

-- The note view on B from top to the page's bottom (B.noteView): the field of the instance's note, its
-- count and "Notiz leeren", then one line per boss (B.noteList).
function P.BuildNote(B, top)
    local X = D.NOTE
    local NT = ns.DungeonNotes
    local v = CreateFrame("Frame", nil, B)
    v:SetPoint("TOPLEFT", 0, top)
    v:SetPoint("BOTTOMRIGHT", 0, B:Bottom())
    v.area = W.EditArea(v)
    v.area:SetPoint("TOPLEFT", 0, 0)
    v.area:SetPoint("TOPRIGHT", -T.SCROLL_ROOM, 0)
    v.area:SetHeight(X.EDIT_H)
    local box = v.area.box
    if box.SetMaxBytes then box:SetMaxBytes(NT.MAX_TEXT + 1) else box:SetMaxLetters(NT.MAX_TEXT) end
    box:HookScript("OnTextChanged", function(self, user)
        if user and not self.setting and B.noteKey then NT.Set(B.noteKey, self:GetText()) end
        noteCount(v)
    end)
    -- the text as kept (cleaned) once the field is left
    box:HookScript("OnEditFocusLost", function(self)
        if B.noteKey then setBox(self, NT.Get(B.noteKey)) end
        noteCount(v)
    end)
    box.afterInsert = function(self) if B.noteKey then NT.Set(B.noteKey, self:GetText()) end end
    box.noteMax = NT.MAX_TEXT
    noteBoxes[box] = true
    local y = -(X.EDIT_H + X.GAP)
    v.count = W.Text(v, T.FONT.hint, 200)
    v.count:SetPoint("TOPLEFT", T.LAYOUT.TEXT_X, y - 3)
    v.clear = W.Link(v, NTEXT.clear, function()
        local k = B.noteKey
        if not k then return end
        local f = ns.Runs.Fact(k)
        W.Confirm(NTEXT.clear, NTEXT.clearAsk:format(f and ns.Dungeons.Name(f) or k), NTEXT.clear, function()
            -- a field with the focus would keep the old text and save it again
            dropFocus(v)
            NT.Clear(k)
            ns.Refresh()
        end)
    end)
    v.clear:SetPoint("TOPRIGHT", -T.SCROLL_ROOM, y)
    W.Tooltip(v.clear, NTEXT.clear, NTEXT.clearTip)
    y = y - X.BAR_H - X.GAP
    v.title = W.Text(v, T.FONT.title, 300)
    v.title:SetPoint("TOPLEFT", T.LAYOUT.TEXT_X, y)
    v.title:SetText(NTEXT.bosses)
    v.titleHot = CreateFrame("Frame", nil, v)
    v.titleHot:SetAllPoints(v.title)
    v.titleHot:EnableMouse(true)
    W.Tooltip(v.titleHot, NTEXT.bosses, NTEXT.bossTip)
    y = y - X.BAR_H
    local list = W.List(v, 3, X.ROW_H, function(r)
        r.port = W.Portrait(r, X.PORT)
        r.port:SetPoint("LEFT", X.PORT_X, 0)
        r.name = W.Text(r, T.FONT.text, X.NAME_W)
        r.name:SetPoint("LEFT", X.NAME_X, 0)
        r.edit = W.LineEdit(r, 200, function(text)
            local k = r.editKey
            if k then NT.SetBoss(k[1], k[2], text) end
        end)
        r.edit:SetPoint("LEFT", r, "LEFT", X.EDIT_X, 0)
        r.edit:SetPoint("RIGHT", r, "RIGHT", -4, 0)
        if r.edit.SetMaxBytes then r.edit:SetMaxBytes(NT.MAX_BOSS + 1) else r.edit:SetMaxLetters(NT.MAX_BOSS) end
        r.edit:HookScript("OnEditFocusLost", function(self)
            local k = r.editKey
            if k then setBox(self, NT.Boss(k[1], k[2])) end
        end)
        r.edit.noteMax = NT.MAX_BOSS
        noteBoxes[r.edit] = true
    end, function(r, e)
        local k = { e.dkey, e.key }
        -- a row given another boss while its line has the focus: the line goes to its old boss first
        if r.edit:HasFocus() and r.editKey and (r.editKey[1] ~= k[1] or r.editKey[2] ~= k[2]) then r.edit:ClearFocus() end
        r.editKey = k
        r.name:SetText(e.name and ("%d. %s"):format(e.i, e.name) or (GREY .. NTEXT.gone .. "|r"))
        W.SetPortrait(r.port, e.name and ns.Dungeons.BossNpc(e.dkey, e.name) or nil)
        if not r.edit:HasFocus() then setBox(r.edit, e.text or "") end
    end)
    list:SetPoint("TOPLEFT", 0, y)
    list:SetPoint("TOPRIGHT", -T.SCROLL_ROOM, y)
    W.FillTo(list, B, top + y, 3, X.ROW_H)
    list.empty = W.Text(list, T.FONT.dim, 400, true)
    list.empty:SetPoint("TOP", 0, -T.LAYOUT.EMPTY_Y)
    list.empty:SetText(NTEXT.noBosses)
    v.list = list
    -- hidden (another tab, the window closed): no field keeps the keyboard. Looked at on the next frame:
    -- the pages hide every part on each refresh and show the chosen one again (a note's own save refreshes)
    v:SetScript("OnHide", function()
        C_Timer.After(0, function() if not v:IsVisible() then dropFocus(v) end end)
    end)
    v:Hide()
    B.noteView = v
    return v
end

-- The note of e on B; on: the part Notiz shows. The tab reads "Notiz" with the note's mark while e has one.
function P.FillNote(B, e, on)
    local NT = ns.DungeonNotes
    if B.parts.note then
        B.parts.note:SetText(e and NT.Has(e.key) and (NT.ICON .. " " .. PART_TEXT.note) or PART_TEXT.note)
    end
    local v = B.noteView
    if not (e and on) then
        if v.area.box:HasFocus() then v.area.box:ClearFocus() end
        B.noteKey = nil
        return
    end
    if B.noteKey ~= e.key then
        -- another instance: the field's text goes to the one it was written for first
        if v.area.box:HasFocus() then v.area.box:ClearFocus() end
        v.area.scroll:SetVerticalScroll(0)
        v.list.offset = 0
    end
    B.noteKey = e.key
    if not v.area.box:HasFocus() then setBox(v.area.box, NT.Get(e.key)) end
    noteCount(v)
    v.clear:SetShown(NT.Has(e.key))
    local rows = {}
    for _, b in ipairs(NT.Bosses(e.key)) do
        rows[#rows + 1] = { dkey = e.key, key = b.key, i = b.i, name = b.name, text = b.text }
    end
    v.list:SetItems(rows)
    v.list.empty:SetShown(#rows == 0)
end
end)
