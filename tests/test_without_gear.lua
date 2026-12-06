--[[without gear]]
-- F-202 (D-130; F-228, D-158): Amisia without the module "Ausrüstung" (Amisia_Gear switched off or not
-- installed): every page, page state and side window of the core and the other modules opens without a Lua
-- error, and nothing of the gear module is registered (tests/module_scene.lua).
-- the dungeon facts, encounters and the drop stock (ns.BIS) are the core's (F-228): Dungeons & Raids keeps its
-- bosses without the module; upgrades and the need answer are the module's
assert(type(NS.BIS) == "table" and type(NS.BIS.DG) == "table", "ns.BIS without the gear module")
assert(NS.ItemOpts().class and NS.ItemOpts().sources.D, "the options without the gear module")
assert(NS.BisGain == nil and NS.Dungeons.Gain(1) == nil, "no gains")
dofile(ADDON_DIR .. "/../tests/module_scene.lua")("gear")
-- F-277: a member's gear needs the planner: no "Ausrüstung ansehen" in the members page's menu, even with a saved state
AmisiaDB.memberGear = { v = 1, chars = { ["Kim Eisherz"] = { at = time(), seen = time(), lvl = 60, class = "PRIEST",
    items = { [1] = "16921" } } } }
assert(NS.ShowMemberGear == nil and NS.MemberGear.CanView("Kim Eisherz"), "the state is there, the view is not")
local menu = NS.MembersMenuEntries({ name = "Kim Eisherz", online = true })
assert(#menu == 2 and menu[1][1] == "Flüstern", tostring(menu[1][1]))
assert(NS.MembersBoxClickLines({ skill = 164, rank = 1 }, { name = "Kim Eisherz", online = true })[1] == "Klick: Flüstern oder Einladen")
