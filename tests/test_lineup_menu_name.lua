-- The right-click menu of the lineup planner (UI/Pages/Lineup.lua) acts on the player it was opened
-- for: the entry is looked up again by name on the click, so a list that changed meanwhile does not
-- hit another player, and a player who left the list is left alone.
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end

STUB.officer = true
STUB.guild = {
    { name = "Vuloo", rank = 2, class = "PRIEST" },
    { name = "Vulo Hunt", rank = 3, class = "HUNTER" },
    { name = "Anna Bergmann", rank = 3, class = "PRIEST" },
    { name = "Bob Eisherz", rank = 3, class = "WARRIOR" },
    { name = "Kleinfrak", rank = 4, class = "MAGE" },
}
STUB.fire("PLAYER_ENTERING_WORLD"); STUB.tick(2)
NS.Set("ui.view", "officer")
NS.Dispatch("aufstellung")
local f = NS.PageFrame("lineup")
f.pasteBtn:Click()
f.paste.box:SetText("Tanks\nVulo Hunt\nBob Eisherz\nHeiler\nAnna Bergmann\nFernkampf\nKleinfrak")
f.take:Click()
f.auto:Click()
assert(f.plan:IsShown(), "the planner")

local function index(name)
    for i, e in ipairs(NS.LineupNight().list) do if e.n == name then return i end end
end
local function slotOf(name)
    for _, box in ipairs(f.plan.groups) do
        for _, b in ipairs(box.slots) do
            local e = b.entry and NS.LineupNight().list[b.entry]
            if e and e.n == name then return b end
        end
    end
end
local function menuClick(label)
    for _, btn in ipairs(AmisiaMenu.buttons) do
        if btn:IsShown() and btn.label:GetText() == label then btn:Click() return true end
    end
    return false
end

-- the menu of the last player, then a player before him leaves the list: his index moves down
local bob = slotOf("Bob Eisherz")
assert(bob and index("Bob Eisherz") > 1, "Bob is in the list after someone")
local before = index("Bob Eisherz")
local other = before == 1 and 2 or 1
local otherName = NS.LineupNight().list[other].n
bob.scripts.OnClick(bob, "RightButton")
assert(AmisiaMenu and AmisiaMenu:IsShown(), "the menu")
NS.LineupRemove(NS.LineupTonight(), other)
assert(index("Bob Eisherz") == before - 1, "Bob moved up one place")
local victim = NS.LineupNight().list[before] and NS.LineupNight().list[before].n
assert(menuClick("Festhalten"), "the entry Festhalten")
assert(NS.LineupNight().list[index("Bob Eisherz")].k, "Bob is held")
if victim then
    assert(not NS.LineupNight().list[index(victim)].k, "the player now at Bob's old place is not held: " .. victim)
end
assert(not index(otherName), "the removed player stays out")

-- the menu of a player who leaves the list before the click: the click does nothing
NS.Refresh()
bob = slotOf("Bob Eisherz")
bob.scripts.OnClick(bob, "RightButton")
assert(AmisiaMenu:IsShown(), "the menu again")
local count = #NS.LineupNight().list
NS.LineupRemove(NS.LineupTonight(), index("Bob Eisherz"))
assert(#NS.LineupNight().list == count - 1)
local kept = {}
for _, e in ipairs(NS.LineupNight().list) do kept[#kept + 1] = e.n end
assert(menuClick("Entfernen"), "the entry Entfernen")
assert(#NS.LineupNight().list == count - 1, "nobody else is removed")
local names = {}
for _, e in ipairs(NS.LineupNight().list) do names[#names + 1] = e.n end
assert(table.concat(names, ",") == table.concat(kept, ","), "the list is as it was: " .. table.concat(names, ","))
