-- Loot rules "Zufall" and "Rezepte" (Raid/LootRules.lua, F-276, D-37): the target rnd gives an item
-- to a random master loot candidate of its slot and the award and the raid chat line name the one
-- picked; no candidate leaves the item; the kind r takes recipes below epic (not an epic recipe, not
-- a non-recipe) to the bank, a random candidate or a player; the safety exclusions hold for both;
-- the dry run picks nobody; the saved rules keep r and rnd and drop garbage.
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function said(part)
    for _, m in ipairs(STUB.messages) do if has(m, part) then return true end end
    return false
end
local function ruleLines()
    local out = {}
    for _, c in ipairs(STUB.chat) do if has(c.text, "Amisia-Regeln") then out[#out + 1] = c end end
    return out
end

STUB.roster = { { name = "Vuloo", class = "PRIEST" }, { name = "Fraktur", class = "SHAMAN" },
                { name = "Banki", class = "MAGE" }, { name = "Zaubi", class = "MAGE" } }
STUB.playerRaidIndex = 1
STUB.guild = { { name = "Vuloo", rank = 1 }, { name = "Fraktur", rank = 3 }, { name = "Banki", rank = 4 }, { name = "Zaubi", rank = 4 } }
STUB.fire("PLAYER_ENTERING_WORLD"); STUB.tick(2)
local s = NS.Active()
assert(s, "recording runs")
STUB.lootMethod, STUB.mlRaidID = 2, 1
NS.Set("awards.bankName", "Banki"); NS.Set("awards.deName", "Zaubi")

local gives = {}
local hooked = GiveMasterLoot
GiveMasterLoot = function(slot, i) gives[#gives + 1] = { slot = slot, i = i }; return hooked(slot, i) end

local function recipe(id, name, q)
    local link = STUB.item(id, name, q)
    STUB.items[id].classID, STUB.items[id].subclassID = 9, 2
    return link
end
local RECIPE_GREEN = recipe(71001, "Muster: Grüne Weste", 2)
local RECIPE_BLUE = recipe(71002, "Pläne: Blauer Hammer", 3)
local RECIPE_EPIC = recipe(71003, "Formel: Episches Enchant", 4)
local RECIPE_SR = recipe(71004, "Rezept: Reservierter Trank", 3)
local GREEN = STUB.item(71010, "Grüner Gürtel", 2)
local BLUE = STUB.item(71011, "Blauer Ring", 3)

local n = 0
local function corpse(links)
    n = n + 1
    STUB.loot = {}
    for i, l in ipairs(links) do STUB.loot[i] = { link = l, name = "x", src = "Creature-0-1-1-1-3291" .. n .. "-1" } end
end
local function open() STUB.fire("LOOT_CLOSED"); STUB.chat, STUB.messages, gives = {}, {}, {}; STUB.fire("LOOT_OPENED", false) end
local function clear(slot) STUB.fire("LOOT_SLOT_CLEARED", slot) end
local function award(item)
    for _, a in ipairs(s.awards) do if a.item == item then return a end end
end

---------------------------------------------------------------------------
-- adding: r to bank, rnd or a name; never to the disenchanter; rnd for q, m, i
---------------------------------------------------------------------------
assert(NS.AddLootRule({ k = "r", to = "de" }) == nil, "recipes are never disenchanted")
assert(NS.AddLootRule({ k = "r", to = "" }) == nil, "a recipe rule needs a target")
assert(NS.AddLootRule({ k = "p", items = BLUE, to = "rnd" }) == nil, "a player rule names a player")
local rRecipe = assert(NS.AddLootRule({ k = "r", to = "rnd" }))
local rQual = assert(NS.AddLootRule({ k = "q", q = 2, to = "rnd" }))
assert(NS.LootRuleLabel(rRecipe) == "Rezepte -> Zufall", NS.LootRuleLabel(rRecipe))
assert(NS.LootRuleLabel(rQual) == "Qualität bis Selten (grün) -> Zufall", NS.LootRuleLabel(rQual))
assert(NS.LootRuleProblem(rRecipe) == nil, "Zufall needs no setting")

---------------------------------------------------------------------------
-- matching: a green and a blue recipe, not the epic recipe, not a non-recipe
---------------------------------------------------------------------------
STUB.lootThreshold = 1
corpse({ RECIPE_GREEN, RECIPE_BLUE, RECIPE_EPIC, BLUE, GREEN })
open()
local by = {}
for _, e in ipairs(NS.LootRulesPlan()) do by[e.id] = e end
assert(by[71001].rule.id == rRecipe.id and by[71001].random, "green recipe -> Zufall")
assert(by[71002].rule.id == rRecipe.id, "blue recipe")
assert(by[71003].rule == nil and by[71003].why == "keine Regel", "an epic recipe stays: " .. tostring(by[71003].why))
assert(by[71011].rule == nil, "a blue non-recipe has no rule")
assert(by[71010].rule.id == rQual.id, "a green non-recipe goes by the quality rule")

---------------------------------------------------------------------------
-- the dry run: "an einen zufälligen Kandidaten", nobody picked, nothing given
---------------------------------------------------------------------------
local seed = STUB.seed
local out = NS.LootRulesProbe("")
assert(#gives == 0, "the dry run gives nothing")
assert(STUB.seed == seed and #STUB.randomQueue == 0, "the dry run draws no lot")
assert(has(out[2], "Regel 1 (Rezepte -> Zufall) gibt es an einen zufälligen Kandidaten."), out[2])
assert(has(out[4], "keine Regel"), out[4])
out = NS.LootRulesProbe(RECIPE_BLUE)
assert(has(out[2], "an einen zufälligen Kandidaten"), out[2])
out = NS.LootRulesProbe(RECIPE_EPIC)
assert(has(out[2], "bleibt liegen, keine Regel"), out[2])

---------------------------------------------------------------------------
-- the hand-out: a random candidate, named by the award and the raid chat line
---------------------------------------------------------------------------
STUB.randomQueue = { 1, 2 }   -- math.random(4) of the stub: 1 + (r % 4) -> candidates 2 and 3
STUB.tick(1.1)
assert(#gives == 3, "three hand-outs: " .. #gives)
assert(gives[1].slot == 1 and gives[1].i == 2, "green recipe to candidate 2: " .. tostring(gives[1].i))
assert(gives[2].slot == 2 and gives[2].i == 3, "blue recipe to candidate 3: " .. tostring(gives[2].i))
assert(gives[3].slot == 5, "the green belt")
local pickedBelt = STUB.roster[gives[3].i].name
clear(1); clear(2); clear(5)
local a1, a2 = award(71001), award(71002)
assert(a1 and a1.name == "Fraktur" and a1.kind == "-" and has(a1.note, "Regel: Rezepte -> Zufall"), tostring(a1 and a1.note))
assert(a2 and a2.name == "Banki", "the award names who got it: " .. tostring(a2 and a2.name))
local lines = ruleLines()
assert(#lines == 1 and lines[1].chan == "RAID", "the raid chat line")
local text = {}
for _, c in ipairs(STUB.chat) do if c.chan == "RAID" then text[#text + 1] = c.text end end
text = table.concat(text, " | ")
assert(has(text, RECIPE_GREEN .. " per Zufall an Fraktur") and has(text, RECIPE_BLUE .. " per Zufall an Banki")
    and has(text, GREEN .. " per Zufall an " .. pickedBelt .. "."), text)
local bar = NS.LootRulesBar()
assert(bar and has(bar.text:GetText(), "Verteilt: 3 per Zufall"), bar and bar.text:GetText())
STUB.fire("LOOT_CLOSED")

-- the master looter may be hit like anyone
STUB.randomQueue = { 0 }
corpse({ RECIPE_BLUE })
open(); STUB.tick(1.1)
assert(#gives == 1 and gives[1].i == 1, "candidate 1, the master looter")
clear(1)
assert(has(ruleLines()[1].text, "per Zufall an Vuloo"), ruleLines()[1].text)
STUB.fire("LOOT_CLOSED")

-- no candidate: the item stays and the chat says so
local GMC = GetMasterLootCandidate
GetMasterLootCandidate = function() return nil end
corpse({ RECIPE_GREEN })
open(); STUB.tick(1.1)
assert(#gives == 0 and said("Kein Kandidat für " .. RECIPE_GREEN .. ". Das Item bleibt liegen."), "no candidate")
assert(#ruleLines() == 0)
GetMasterLootCandidate = GMC
STUB.fire("LOOT_CLOSED")

---------------------------------------------------------------------------
-- safety: a soft-reserved recipe stays; a points raid rests a Zufall rule; one click counts
---------------------------------------------------------------------------
NS.SetSoftRes("Fraktur 71004\n")
corpse({ RECIPE_SR })
open(); STUB.tick(1.5)
assert(#gives == 0 and NS.LootRulesPlan()[1].why == "reserviert", "reserved recipe stays")
STUB.fire("LOOT_CLOSED")
s.points = { sys = "dkp", cfg = {}, charges = {} }
corpse({ RECIPE_GREEN })
open(); STUB.tick(1.5)
assert(#gives == 0 and has(NS.LootRulesPlan()[1].why, "Punkte-Raid"), "points raid: Zufall rests")
s.points = nil
STUB.fire("LOOT_CLOSED")
NS.Set("lootrules.mode", "click")
corpse({ RECIPE_GREEN, RECIPE_BLUE })
open(); STUB.tick(2)
assert(#gives == 0, "one click: nothing by itself")
bar = NS.LootRulesBar()
assert(bar:IsShown() and bar.mode:GetText() == "2 per Zufall", bar.mode:GetText())
STUB.fire("LOOT_CLOSED")
NS.Set("lootrules.mode", "auto")

---------------------------------------------------------------------------
-- a recipe rule to the bank and to a player
---------------------------------------------------------------------------
NS.RemoveLootRule(rRecipe.id); NS.RemoveLootRule(rQual.id)
local rBank = assert(NS.AddLootRule({ k = "r", to = "bank" }))
assert(NS.LootRuleLabel(rBank) == "Rezepte -> Bank", NS.LootRuleLabel(rBank))
corpse({ RECIPE_GREEN })
open(); STUB.tick(1.1)
assert(#gives == 1 and gives[1].i == 3, "to Banki")
clear(1)
assert(has(ruleLines()[1].text, " an die Bank (Banki)"), ruleLines()[1].text)
STUB.fire("LOOT_CLOSED")
NS.RemoveLootRule(rBank.id)
local rName = assert(NS.AddLootRule({ k = "r", to = "Fraktur" }))
assert(NS.LootRuleLabel(rName) == "Rezepte -> Fraktur", NS.LootRuleLabel(rName))
corpse({ RECIPE_BLUE })
open()
out = NS.LootRulesProbe("")
assert(has(out[2], "gibt es an Fraktur."), out[2])
STUB.tick(1.1)
assert(#gives == 1 and gives[1].i == 2, "to Fraktur")
STUB.fire("LOOT_CLOSED")
NS.RemoveLootRule(rName.id)
STUB.lootThreshold = nil

---------------------------------------------------------------------------
-- the editor: Rezepte offers Bank, Zufall and a player (the name box)
---------------------------------------------------------------------------
NS.ShowSettingsSection("lootrules")
local ed = NS.SettingsRows()["lootrules.list"]
assert(ed and ed.kind and ed.target, "the editor is built")
do
    ed.kind.onPick("r")
    local vals = {}
    for _, x in ipairs(ed.target.choices) do vals[#vals + 1] = x[1] end
    assert(table.concat(vals, ",") == "bank,rnd,name", table.concat(vals, ","))
    assert(ed.target.current == "bank" and not ed.name:IsShown(), "bank first, no name box")
    ed.target.onPick("name")
    assert(ed.name:IsShown(), "the player target shows the name box")
    ed.kind.onPick("q")
    assert(ed.target.current == "de", "back to the targets of the quality rule")
end

---------------------------------------------------------------------------
-- the saved rules keep r and rnd and drop garbage
---------------------------------------------------------------------------
local root = { lootRules = { rev = 5, list = {
    { id = "aa01", k = "r", to = "rnd" },
    { id = "aa02", k = "r", to = "bank" },
    { id = "aa03", k = "r", to = "Anna Berg" },
    { id = "aa04", k = "q", q = 3, to = "rnd" },
    { id = "aa05", k = "i", items = { 5 }, to = "rnd" },
    { id = "aa06", k = "m", to = "rnd" },
    { id = "bb01", k = "r", to = "de" },            -- recipes are not disenchanted
    { id = "bb02", k = "r", to = "Anna9" },         -- a digit in the name
    { id = "bb03", k = "p", items = { 5 }, to = "rnd" },
    { id = "bb04", k = "x", to = "rnd" },
    { id = "bb05", k = "q", q = 3, to = "zufall" },
}}}
NS.LootRulesLoaded(root)
local kept = {}
for _, r in ipairs(root.lootRules.list) do kept[#kept + 1] = r.id .. ":" .. r.to end
assert(table.concat(kept, ",") == "aa01:rnd,aa02:bank,aa03:Anna Berg,aa04:rnd,aa05:rnd,aa06:rnd", table.concat(kept, ","))
NS.LootRulesLoaded(AmisiaDB)

print("loot rules random ok")
