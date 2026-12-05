-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71309. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
local _, ns = ...
-- Where each item in the gear finder comes from (tools/build_addon_gearfinder.py): a line per item,
-- "id (base 36)|name|groups|flags|side|twin|limit|sources", indexed on first use (GearFinder.lua).
-- Labels: s Seen in Forever, c Clue (unconfirmed), f Forever client, k Classic data.
ns.gfItemText = [==[
y|Shoe|v|s|a|||V^900^1400^a^s~V^903^20^^k
z|Ring|e|n||||r^2819^4^The Watchers^f
10|Old Ring|e|n||||r^59^5^Thorium Brotherhood^k
11|Seen Ring|v|s||||V^904^2500^h^s~r^576^6^Timbermaw Hold^s]==]
