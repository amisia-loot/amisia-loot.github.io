-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71309. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Vendor items "item:standing:copper[:h]" (standingID 4 Neutral .. 8 Exalted, or r<PvP rank>; copper 0
local _, ns = ...
ns.lootDB = { v = 1, vend = {
  { kind = "faction", name = "Booty Bay", npc = 905, faction = 21, fv = true, items = "40:5:11042;41:6:0" },
  { kind = "faction", name = "The Watchers", faction = 2819, items = "42:7:120000" },
  { kind = "pvp", name = "Horde PvP rewards", npc = 902, side = "H", fv = true, items = "43:r5:4029" },
} }
