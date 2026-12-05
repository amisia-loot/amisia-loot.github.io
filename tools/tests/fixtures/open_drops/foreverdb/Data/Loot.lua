-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.70001. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- A test copy in the form of the loot browser's data. Loot "item:pct:src[:h[:kills[:seen]]]": src f seen
-- in Forever, c Classic data (CMaNGOS classic-db, GPL-3.0: may differ in Forever); pct 0 unknown, measured over `kills`
-- looted kills (else Classic's); seen: drops players saw; h 1 hidden by Blizzard, 2 revealed by players.
local _, ns = ...
ns.lootDB = {
  v = 1, built = "2026-12-05",
  inst = {
    { id = 1, name = "Test Dungeon", kind = "dungeon",
      bosses = {
        { npc = 100, name = "Many Kills", loot = "501:25:f:2:40;502:10:f::20;503:0:f:::3;504:50:f:1:40;505:12.5:c" },
        { npc = 200, name = "Few Kills", loot = "601:50:f::4" },
        { npc = 300, name = "Classic Only", loot = "701:20:c;702:0:c" },
        { name = "No NPC", loot = "801:50:f::10" },
      } },
  },
}
