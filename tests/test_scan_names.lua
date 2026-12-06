-- The scanned names (Data/ScanNames.lua, F-172): tests see none by default (tests/run.py), a table
-- set as STUB.scanNames, or the shipped file with STUB.shippedScanNames.
local loc = NS.ScanById.Locale()
assert(NS.ScannedQuestTitle(2) == nil and NS.ScannedNpcName(11517) == nil, "no shipped names in a test")
STUB.scanNames = { L = { [loc] = { Q = { [501] = "Ein Testtitel" }, N = { [7] = "Ein Testname" } } } }
assert(NS.ScannedQuestTitle(501) == "Ein Testtitel" and NS.ScannedNpcName(7) == "Ein Testname")
assert(NS.ScannedQuestTitle(502) == nil and NS.ScannedNpcName(8) == nil)
-- the name to show (F-269): the client's own by the NPC, "NPC 7" stands for NPC 7, else the data's name
assert(NS.NpcName("Some Name", 7) == "Ein Testname" and NS.NpcName("NPC 7") == "Ein Testname")
assert(NS.NpcName("Some Name", 8) == "Some Name" and NS.NpcName("Some Name") == "Some Name" and NS.NpcName("NPC 8") == "NPC 8")
-- a source's line names the NPC the client's way: a dungeon drop by its 7th field, a rare by its 5th
local G = NS.Gear
assert(G.SourceText({ "D", "The Deadmines", "Some Name", nil, 36, 1581, 7 }):find("Ein Testname", 1, true), "the boss by its NPC")
assert(G.SourceText({ "D", "The Deadmines", "Other", nil, 36, 1581, 8 }):find("Other", 1, true), "unknown NPC: the data's name")
assert(G.SourceText({ "R", "Some Rare", 30, 40, 7 }):find("Ein Testname", 1, true), "a rare by its NPC")
STUB.scanNames = nil
-- the shipped file loads and is well formed: every language part holds titles by quest id
STUB.shippedScanNames = true
local d = NS.Data("SCAN_NAMES")
assert(type(d) == "table" and type(d.L) == "table", "the shipped names")
for lang, part in pairs(d.L) do
    assert(type(lang) == "string" and type(part) == "table")
    for id, title in pairs(part.Q or {}) do
        assert(type(id) == "number" and type(title) == "string" and title ~= "", tostring(id))
    end
end
STUB.shippedScanNames = nil
print("scan names ok")
