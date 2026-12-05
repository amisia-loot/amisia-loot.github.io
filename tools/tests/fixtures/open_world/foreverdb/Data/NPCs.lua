-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71309. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
local _, ns = ...
-- Vendors and trainers: [npc] = {name, title, map, x, y, side (A/H), seen in Forever}. Classic places unless seen.
ns.npcs = {[900]={"Griselda","Shoe Merchant",1429,41.6,65.8,"A",1},[901]={"Old Vendor","Classic Goods",1429,10,10,"A",0},[902]={"Lady Palanseer","Armor Quartermaster",1454,37.2,64.7,"",1}}
-- [item] = {npc, price (copper), stack, limited supply, npc, price, ...}; names of what they sell, for the finder
ns.sold = {[30]={900,1500,1,0,901,99,1,0},[31]={901,77,1,0},[32]={902,0,1,0}}
