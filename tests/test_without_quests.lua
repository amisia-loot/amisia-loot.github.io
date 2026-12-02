--[[without quests]]
-- F-253 (D-187): Amisia without the module "Quests" (Amisia_Quests switched off, its default, or not installed):
-- every page, page state and side window of the core and the other modules opens without a Lua error, and
-- nothing of the module is registered (tests/module_scene.lua). The dungeon quests stay on the page Dungeons.
dofile(ADDON_DIR .. "/../tests/module_scene.lua")("quests")
assert(NS.QuestFacts and NS.QuestOpts, "the quests' facts are the module Dungeons & Raids'")
assert(NS.Quests == nil, "the quest module's code is not there")
local opts = NS.QuestOpts()
assert(type(opts) == "table", "the dungeon quests' limits without the module")
print("without quests ok")
