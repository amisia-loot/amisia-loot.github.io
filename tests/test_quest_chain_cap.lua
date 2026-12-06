-- The chain of a quest (ns.QuestChain, Gear/Quests.lua) stays within its cap of 40 quests also when a
-- pre-quest's own pre-quests fill the last places: quest 1 needs 101-140, each of 103-140 one more
-- (203-240); the walk reaches the cap while it is inside a branch.
STUB.class, STUB.level, STUB.faction = "WARRIOR", 60, "Alliance"
local Q = { [1] = "1429;The Last One;1;A;0;0;0;0;;O;" }
local pre = {}
for k = 1, 40 do
    local a = 100 + k
    pre[#pre + 1] = tostring(a)
    Q[a] = "1429;Step " .. a .. ";1;A;0;0;0;0;;O;" .. (k > 2 and tostring(200 + k) or "") .. ";;;"
    if k > 2 then Q[200 + k] = "1429;Before " .. a .. ";1;A;0;0;0;0;;O;;;;" end
end
Q[1] = Q[1] .. table.concat(pre, ",") .. ";;;"
local n = 0
for _ in pairs(Q) do n = n + 1 end
NS.QUEST_DATA = { built = "test", source = "test", count = n, Z = { [1429] = "Elwynn Forest" }, N = {}, Q = Q }
NS.Quests._reset()
local c = assert(NS.QuestChain(1), "a chain")
assert(#c.ids <= 40, "at most 40 quests: " .. #c.ids)
assert(c.ids[#c.ids] == 1 and c.pos == #c.ids, "the quest itself last")
print("quest chain cap ok")
