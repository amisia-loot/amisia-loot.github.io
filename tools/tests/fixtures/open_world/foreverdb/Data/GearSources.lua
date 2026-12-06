-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71309. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
local _, ns = ...
-- Where each item in the gear finder comes from (tools/build_addon_gearfinder.py): a line per item,
-- "id (base 36)|name|groups|flags|side|twin|limit|sources", indexed on first use (GearFinder.lua).
-- Labels: s Seen in Forever, c Clue (unconfirmed), f Forever client, k Classic data.
ns.gfItemText = [==[
y|Shoe|v|s|a|||V^900^1400^a^s~V^903^20^^k
z|Ring|e|n||||r^2819^4^The Watchers^f
10|Old Ring|e|n||||r^59^5^Thorium Brotherhood^k
11|Seen Ring|v|s||||V^904^2500^h^s~r^576^6^Timbermaw Hold^s
1y|Knight Gloves|p|U|a|||p^7^a^f
1z|Premier Cowl|p||h|||p^13^h^c
20|Pick|w|s||||m^476^Kobold Geomancer^5.98^s~m^97^Riverpaw Runt^7.8^k
21|Hatchet|dw|sn||||d^209^Nekrum Gutchewer^33.33^0^s~d^229^Spire Spider^0.48^0^k
22|Club|q|sn||||q^86777^Quest 86777^48^^s^1447^63^21.5^k~q^183^The Boar Hunter^1^a^k^1426^22.6^71.4^k
23|Belt|Rd|sn||||R^10080^Sandarr Dunereaver^0^s
24|Boots|w|sn||||m^260202^NPC 260202^0^s
25|Axe|w|||||o^Gordok Tribute^1^k~o^Arena Chest^100^s~d^230^Somebody^1^0^c]==]
