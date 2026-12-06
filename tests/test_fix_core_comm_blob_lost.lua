-- A part set dropped for its part count ("Teile") or for the sender's open bounds ("Grenze") is
-- announced as lost, like an evicted or an expired one, so a listener that asks again on a loss
-- (the raid sync) hears of it (review 2026-12-06).
STUB.roster = { { name = "Vuloo", class = "PRIEST" }, { name = "Fraktur", class = "SHAMAN" }, { name = "Kim Eisherz", class = "WARRIOR" } }
STUB.guild = { { name = "Vuloo", rank = 1 }, { name = "Fraktur", rank = 2 }, { name = "Kim Eisherz", rank = 4 } }
local KEY = "2026-10-05:409"
local function recv(text, sender)
    STUB.fire("CHAT_MSG_ADDON", "AmisiaD", text, "RAID", sender, "", 0, 0, "", 0)
end
local function part(key, seq, i, n, data)
    return ("1BL\tSP\t%s\t%d\t%d\t%d\t%s"):format(key, seq, i, n, data)
end
local lost = {}
NS.Listen("COMM_BLOB_LOST", function(sender, art, key) lost[#lost + 1] = sender .. " " .. art .. " " .. key end)

-- the same set with another part count
local bad = NS.CommStats().bad
recv(part(KEY, 10, 1, 2, "AAAA"), "Fraktur")
recv(part(KEY, 10, 2, 3, "AAAA"), "Fraktur")
assert(NS.CommStats().bad == bad + 1, "the set with two part counts is bad")
assert(#lost == 1 and lost[1] == "Fraktur SP " .. KEY, "the dropped set is announced: " .. tostring(lost[1]))

-- the open parts of one sender over their bound: the set that breaks it goes
STUB.tick(60)
lost = {}
bad = NS.CommStats().bad
local chunk = string.rep("A", 180)
local key2 = "2026-10-06:409"
-- 91 parts within Comm's receive limits (40 messages in 10 s, 20 KB a minute)
local list = {}
for i = 1, 59 do list[#list + 1] = part(KEY, 20, i, 60, chunk) end
for i = 1, 32 do list[#list + 1] = part(key2, 21, i, 60, chunk) end
for j, text in ipairs(list) do
    recv(text, "Kim Eisherz")
    if j % 35 == 0 then STUB.tick(10.5) end
end
assert(NS.CommStats().bad > bad, "the bound was reached")
assert(#lost >= 1, "the set dropped at the bound is announced")
local hit = false
for _, l in ipairs(lost) do if l == "Kim Eisherz SP " .. key2 then hit = true end end
assert(hit, "the dropped set is named: " .. table.concat(lost, "; "))
