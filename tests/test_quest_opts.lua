-- The own character as the quest data reads it (ns.QuestOpts, Gear/QuestFacts.lua): made once per state,
-- made again when the level the client tells differs from the kept one (PLAYER_LEVEL_UP may come while
-- UnitLevel still says the old level).
STUB.class, STUB.level, STUB.faction = "WARRIOR", 16, "Alliance"
NS.QuestFacts.Bump()
local o = NS.QuestOpts()
assert(o.level == 16 and o.faction == "A" and o.class == "WARRIOR", "the own character")
assert(NS.QuestOpts() == o, "kept while nothing changed")
STUB.fire("PLAYER_LEVEL_UP", 17)        -- the client still says 16
assert(NS.QuestOpts().level == 16, "the level the client tells")
STUB.level = 17                         -- now it says 17, no further event
assert(NS.QuestOpts().level == 17, "the new level without a further event")
print("quest opts ok")
