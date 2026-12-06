-- F-277: a guild member's gear in the planner (UI/Pages/Planner.lua, UI/Pages/Members.lua). The members page's row
-- menu has "Ausrüstung ansehen" first where Amisia can show something (Amisia known, a saved state, in the group);
-- ns.ShowMemberGear opens the planner with the member: the head "<Name> Stufe 60 · <Spec>" in the class colour, "Stand:
-- vor 3 Std." (or "jetzt"), the doll's slots with the member's items (the tooltip of the item string with enchant and
-- suffix), the list one row per slot with name, "Kopf · Stufe N", the share of the score, "leer" where nothing is
-- worn; Ziele, Wunschliste and Vorlagen grey; the status texts while nothing has come; MEMBER_GEAR refreshes the
-- page; "Meine (Name)", a class crest and ns.ShowPlanner bring the own character back.
local Gear = NS.Gear
local PL = NS.Theme.PLANNER
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function plain(t) return (tostring(t or ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function tipOf(fn)
    local out, keepAdd, keepSet = {}, GameTooltip.AddLine, GameTooltip.SetText
    GameTooltip.AddLine = function(_, t) out[#out + 1] = tostring(t) end
    GameTooltip.SetText = function(_, t) out[#out + 1] = tostring(t) end
    fn()
    GameTooltip.AddLine, GameTooltip.SetText = keepAdd, keepSet
    return table.concat(out, "\n")
end

_G.LOCALIZED_CLASS_NAMES_MALE = { WARRIOR = "Krieger", PALADIN = "Paladin", MAGE = "Magier", PRIEST = "Priester" }
STUB.class, STUB.level = "WARRIOR", 58
STUB.fire("PLAYER_ENTERING_WORLD"); STUB.tick(2)
NS.GEAR = { game = "forever", cap = 60, built = "test-member-gear-view", I = {}, Z = {}, S = {
    { "D", "Stratholme", "Baron Totenschwur", nil, 329, 2017 },
} }
STUB.areas[2017] = "Stratholme"
Gear._reset()
local LINKS = {}
local function gear(id, name, loc, stats, level, q)
    LINKS[id] = STUB.item(id, name, q or 4)
    local it = STUB.items[id]
    it.equipLoc, it.classID, it.subclassID = "INVTYPE_" .. loc, 4, 1
    it.stats, it.minLevel = stats, level
    NS.GEAR.I[id] = { loc, 4, 1, level, q or 4, 1, 60, 0, 0, 0, 1 }
end
gear(410, "Alter Helm", "HEAD", { ITEM_MOD_STRENGTH_SHORT = 2 }, 1)
gear(501, "Heiligenschein", "HEAD", { ITEM_MOD_INTELLECT_SHORT = 30, ITEM_MOD_SPIRIT_SHORT = 10 }, 60)
gear(502, "Robe der Weihe", "CHEST", { ITEM_MOD_INTELLECT_SHORT = 20 }, 55, 3)
gear(503, "Wappenrock", "TABARD", {}, 1, 1)
NS.BIS = { SET = {} }
NS.Catalog._reset()
STUB.worn[1] = LINKS[410]
STUB.fire("PLAYER_EQUIPMENT_CHANGED")
assert(Gear.Available())

local KIM, OLD, NEW = "Kim Eisherz", "Olaf", "Neu"
local priestSpecs = Gear.Specs("PRIEST")
assert(#priestSpecs >= 2, "the priest's specs")
local spec = priestSpecs[2]
AmisiaDB.memberGear = { v = 1, chars = {
    [KIM] = { at = time() - 5 * 86400, seen = time() - 3 * 3600, lvl = 60, class = "PRIEST", spec = spec.key,
              items = { [1] = "501:2588:0:77", [5] = "502", [19] = "503" } },
} }
local MG = NS.MemberGear
assert(MG.Get(KIM) and MG.CanView(KIM), "Kim's saved state")

---------------------------------------------------------------------------
-- the members page's menu
---------------------------------------------------------------------------
local entries = NS.MembersMenuEntries({ name = KIM, online = false })
assert(#entries == 2 and entries[1][1] == "Ausrüstung ansehen" and entries[2][1] == "Flüstern", entries[1][1])
entries = NS.MembersMenuEntries({ name = NEW, online = true })
assert(#entries == 2 and entries[1][1] == "Flüstern" and entries[2][1] == "Einladen", "nothing to show: no gear entry")
assert(#NS.MembersMenuEntries({ name = "Ich", own = true }) == 0, "the own character: no menu")
local lines = table.concat(NS.MembersBoxClickLines({ skill = 164, rank = 1 }, { name = KIM }), "|")
assert(has(lines, "Ausrüstung"), lines)

-- the entry opens the planner with Kim
local asked
local realAsk = MG.Ask
MG.Ask = function(name, online) asked = { name, online } return realAsk(name, online) end
NS.MembersMenuEntries({ name = KIM, online = false })[1][2]()
MG.Ask = realAsk
assert(asked and asked[1] == KIM and asked[2] == false, "asked for Kim")
assert(NS.CurrentPage() == "planner", tostring(NS.CurrentPage()))
local f = NS.PageFrame("planner")
local d = f.doll

---------------------------------------------------------------------------
-- the member's view
---------------------------------------------------------------------------
local who = plain(f.who:GetText())
assert(has(who, "Kim Eisherz Stufe 60 · " .. NS.L[spec.name]), who)
assert(has(f.who:GetText(), RAID_CLASS_COLORS.PRIEST.colorStr), "in the priest's colour")
assert(plain(f.memberAge:GetText()) == "Stand: vor 3 Std.", plain(f.memberAge:GetText()))
assert(f.memberAge:IsShown() and not f.showGoals:IsShown() and not f.spec:IsShown(), "the age instead of the switch")
-- the doll: Kim's helm with its enchant, the chest, the tabard; nothing of the own helm, no shirt
assert(d.slots.HEAD.item and d.slots.HEAD.item.id == 501, "Kim's helm")
assert(d.slots.CHEST.item.id == 502 and d.slots.TABARD.item.id == 503 and not d.slots.SHIRT.item, "chest, tabard, no shirt")
assert(not d.slots.LEGS.item, "an empty slot")
local q3 = PL.QUALITY[3]
assert(d.slots.CHEST.ringColor[1] == q3[1] and d.slots.CHEST.ringColor[3] == q3[3], "the chest's quality ring")
local shown
local keepLink = GameTooltip.SetHyperlink
GameTooltip.SetHyperlink = function(_, link) shown = link end
d.slots.HEAD.scripts.OnEnter(d.slots.HEAD)
assert(shown == "item:501:2588:::::0:77", tostring(shown))
-- no enchant squares, no menu on a right click
for _, b in pairs(d.slots) do assert(not (b.ench and b.ench:IsShown()), "no enchant square on " .. b.key) end
-- the list: a row per slot
local function rowOfSlot(name)
    for _, r in ipairs(f.list.rows) do
        if r:IsShown() and r.item and r.item.memberRow and r.item.slotName == name then return r end
    end
end
local items = f.list.items
local memberRows = 0
for _, e in ipairs(items) do if e.memberRow then memberRows = memberRows + 1 end end
assert(memberRows == 18, "18 slots: " .. memberRows)
assert(items[1].memberRow and items[1].slotName == "Kopf" and items[1].id == 501, "the head first")
local head = rowOfSlot("Kopf")
assert(head and has(plain(head.name:GetText()), "Heiligenschein"), "the helm's name")
assert(plain(head.sub:GetText()) == "Kopf · Stufe 60", plain(head.sub:GetText()))
assert(has(plain(head.gain:GetText()), "%"), "its share: " .. plain(head.gain:GetText()))
assert(not head.star:IsShown(), "no wish star")
shown = nil
head.scripts.OnEnter(head)
assert(shown == "item:501:2588:::::0:77", "the row's tooltip: " .. tostring(shown))
GameTooltip.SetHyperlink = keepLink
-- the legs further down: scrolled to
for i, e in ipairs(items) do if e.slotName == "Beine" then f.list.offset = i - 1 end end
f.list:Redraw()
local legs = rowOfSlot("Beine")
assert(legs and not legs.item.id and has(plain(legs.sub:GetText()), "leer"), "an empty slot's row")
f.list.offset = 0
f.list:Redraw()
-- a click on a row makes no pick
head:Click()
assert(NS.BisPick("HEAD") == nil, "no own pick from the member's list")
-- the score with Kim's spec and items
assert(f.score:IsShown() and has(plain(f.score.text:GetText()), "Wertung "), plain(f.score.text:GetText()))
local o = { class = "PRIEST", spec = spec.key, kind = NS.Get("bis.kind") or "Speedrun", level = 60 }
local want = (Gear.ScoreLink("item:501:2588:::::0:77", "HEAD", o) or 0) + (Gear.ScoreLink("item:502:0:::::0:0", "CHEST", o) or 0)
assert(want > 0 and plain(f.score.text:GetText()) == "Wertung " .. Gear.Num(want, 0), plain(f.score.text:GetText()) .. " / " .. want)
-- grey: Ziele, Wunschliste, Vorlagen with their tooltip; the crests none framed
assert(not f.tabGoals:IsEnabled() and not f.tabWish:IsEnabled() and not f.tpl:IsEnabled(), "Ziele, Wunschliste, Vorlagen grey")
assert(has(tipOf(function() f.tabGoals.scripts.OnEnter(f.tabGoals) end), "Nur für deinen Charakter"), "Ziele's tooltip")
assert(has(tipOf(function() f.tpl.scripts.OnEnter(f.tpl) end), "Nur für deinen Charakter"), "Vorlagen's tooltip")
for _, b in ipairs(f.classIcons) do assert(not b.on, "no crest framed") end
assert(not f.slotAll:IsShown(), "no Alle Plätze")

---------------------------------------------------------------------------
-- MEMBER_GEAR refreshes the page; the status texts
---------------------------------------------------------------------------
AmisiaDB.memberGear.chars[KIM].items[7] = "502"
AmisiaDB.memberGear.chars[KIM].seen = time()
NS.Fire("MEMBER_GEAR", KIM, "ok")
assert(d.slots.LEGS.item and d.slots.LEGS.item.id == 502, "refreshed by MEMBER_GEAR")
assert(plain(f.memberAge:GetText()) == "Stand: jetzt", plain(f.memberAge:GetText()))
-- a note over the rows while a state is shown
NS.Fire("MEMBER_GEAR", KIM, "old")
assert(items ~= f.list.items and f.list.items[1].note and has(f.list.items[1].note, "Kim Eisherz hat eine ältere Amisia-Version."), "the note")
assert(f.list.items[2].memberRow, "the rows under it")
-- another member's event does not touch the page
local before = f.list.items
NS.Fire("MEMBER_GEAR", OLD, "ok")
assert(f.list.items == before, "another member: no refresh")

-- nothing saved: the texts alone
NS.ShowMemberGear(NEW, false)
assert(has(plain(f.who:GetText()), NEW), plain(f.who:GetText()))
assert(#f.list.items == 1 and f.list.items[1].note == "Noch keine Ausrüstung von Neu. Sie kommt, sobald Neu online ist.", tostring(f.list.items[1].note))
assert(not d.slots.HEAD.item, "an empty doll")
NS.Fire("MEMBER_GEAR", NEW, "private")
assert(f.list.items[1].note == "Neu teilt die Ausrüstung nicht.", tostring(f.list.items[1].note))
NS.Fire("MEMBER_GEAR", NEW, "old")
assert(f.list.items[1].note == "Neu hat eine ältere Amisia-Version.", tostring(f.list.items[1].note))
MG.Ask = function() return "asked" end
NS.ShowMemberGear(NEW, true)
MG.Ask = realAsk
assert(f.list.items[1].note == "Wird geladen ...", tostring(f.list.items[1].note))
-- an inspect: the state comes with the event
local realGet = MG.Get
MG.Get = function(name)
    if name == NEW then return { name = NEW, at = time(), seen = time(), lvl = 42, class = "MAGE", items = { [1] = "410" }, live = true } end
    return nil
end
NS.Fire("MEMBER_GEAR", NEW, "inspect")
assert(d.slots.HEAD.item and d.slots.HEAD.item.id == 410, "the inspected helm")
who = plain(f.who:GetText())
assert(has(who, "Neu Stufe 42") and not has(who, "·"), "no spec: name and level: " .. who)
assert(plain(f.memberAge:GetText()) == "Stand: jetzt")
MG.Get = realGet

---------------------------------------------------------------------------
-- back to the own character
---------------------------------------------------------------------------
f.whoBtn:Click()
local meine
for _, b in ipairs(AmisiaMenu.buttons) do
    if b:IsShown() and has(plain(b.label:GetText()), "Meine (") then meine = b end
end
assert(meine and not has(meine.label:GetText(), "ReadyCheck"), "Meine not checked in the member's view")
meine:Click()
assert(has(plain(f.who:GetText()), "Stufe 58") and not has(plain(f.who:GetText()), "Neu"), plain(f.who:GetText()))
assert(f.tabGoals:IsEnabled() and f.tpl:IsEnabled() and f.showGoals:IsShown() and not f.memberAge:IsShown(), "the own view")
assert(d.slots.HEAD.item and d.slots.HEAD.item.id ~= 501, "the own doll")
for _, e in ipairs(f.list.items) do assert(not e.memberRow, "no member rows") end
-- a class crest leaves the member's view too
NS.ShowMemberGear(KIM, false)
assert(has(plain(f.who:GetText()), KIM))
for _, b in ipairs(f.classIcons) do if b.class == "MAGE" then b:Click() end end
assert(has(plain(f.who:GetText()), "Magier") and has(plain(f.title:GetText()), "Plan für: Magier"), plain(f.title:GetText()))
-- ShowPlanner: the own character
NS.ShowMemberGear(KIM, false)
NS.ShowPlanner("suggest")
assert(has(plain(f.who:GetText()), "Stufe 58"), "ShowPlanner opens the own character")

---------------------------------------------------------------------------
-- the side bar, a top tab or another page leave the member's view; ShowMemberGear still opens on the member
---------------------------------------------------------------------------
local function memberView() return has(plain(f.title:GetText()), "Ausrüstung von") and not f.tabGoals:IsEnabled() end
NS.ShowMemberGear(KIM, false)
assert(memberView(), "Kim's view: " .. plain(f.title:GetText()))
-- the planner picked in the side bar (or a top tab) while it shows Kim: the own character
NS.Fire("PAGE_CHOSEN", "planner")
NS.ShowPage("planner")
assert(not memberView() and has(plain(f.who:GetText()), "Stufe 58"), "the side bar: own view: " .. plain(f.who:GetText()))
-- another page and back: the own character
NS.ShowMemberGear(KIM, false)
assert(memberView(), "Kim again")
NS.ShowPage("gear")
NS.ShowPage("planner")
assert(not memberView() and f.tabGoals:IsEnabled() and has(plain(f.who:GetText()), "Stufe 58"), "back from another page: own view")
-- another page chosen does not matter; ShowMemberGear opens on the member from any page
NS.ShowPage("gear")
NS.Fire("PAGE_CHOSEN", "gear")
NS.ShowMemberGear(KIM, false)
assert(memberView() and has(plain(f.who:GetText()), KIM), "ShowMemberGear still opens on the member")
print("member gear view ok")
