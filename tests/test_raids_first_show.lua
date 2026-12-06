-- The raid archive (UI/Pages/Raids.lua) marks the shown raid on the very first show: the raid of the
-- detail is settled before the list draws its rows.
STUB.roster = { { name = "Vuloo", class = "PRIEST" }, { name = "Fraktur", class = "SHAMAN" } }
STUB.fire("PLAYER_ENTERING_WORLD"); STUB.tick(2)
local old = { id = "20260901200000-564", date = "2026-09-01", zone = "Der Schwarze Tempel", instanceID = 564,
              start = 1700000000, last = 1700003600,
              members = { ["Vulo Sturmwind"] = { class = "WARRIOR", first = 1700000000, last = 1700003600 } },
              loot = {}, items = {}, drops = {}, awards = {}, gone = {} }
table.insert(AmisiaDB.sessions, old)
assert(#NS.Sessions() >= 2, "two raids")

NS.ShowPage("raids")
assert(NS.CurrentPage() == "raids")
local f = NS.PageFrame("raids")
local marked, first = 0, nil
for _, r in ipairs(f.list.rows) do
    if r:IsShown() and r.item then
        first = first or r
        if r.sel:IsShown() then marked = marked + 1 end
    end
end
assert(first and first.sel:IsShown(), "the first raid, shown in the detail, is marked on the first show")
assert(marked == 1, "one marked row: " .. marked)
