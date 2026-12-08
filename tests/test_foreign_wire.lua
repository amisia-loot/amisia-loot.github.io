-- The formats of the other loot addons (Raid/ForeignWire.lua): message parts, the channel escape,
-- raw DEFLATE (hand vectors and zlib-made dynamic blocks), the binary and the text serializer with
-- hand-built bytes, the two pack chains, and that bad input of any kind answers nil.
dofile(ADDON_DIR .. "/../tests/fixtures/foreign_wire_deflate.lua")
local Wire = NS.Wire
assert(type(Wire) == "table", "ns.Wire")

local function same(a, b, path)
    path = path or "value"
    if type(a) ~= type(b) then error(path .. ": " .. type(a) .. " vs " .. type(b), 2) end
    if type(a) ~= "table" then
        if a ~= b then error(path .. ": " .. tostring(a) .. " vs " .. tostring(b), 2) end
        return
    end
    for k, v in pairs(a) do same(v, b[k], path .. "." .. tostring(k)) end
    for k in pairs(b) do
        if a[k] == nil then error(path .. "." .. tostring(k) .. " missing", 2) end
    end
end
local function hex(s)
    return (s:gsub(".", function(c) return ("%02x "):format(c:byte()) end))
end

-- ------------------------------------------------------------------ binary serializer, by hand
local LS = {
    { "\001\011", 5 },                       -- 7-bit int: 2n+1
    { "\001\001", 0 },
    { "\001\255", 127 },
    { "\001\196\018", 300 },                 -- 12-bit: n*16+4, low byte first
    { "\001\092\000", -5 },                  -- 12-bit negative: n*16+8+4
    { "\001\008\019\136", 5000 },            -- type 1 (16 bit)
    { "\001\032\001\017\112", -70000 },      -- type 4 (24 bit, negative)
    { "\001\040\001\000\000\000", 16777216 }, -- type 5 (32 bit)
    { "\001\056\000\002\000\000\000\000\000", 2 ^ 41 }, -- type 7 (7 bytes)
    { "\001\080\0031.5", 1.5 },             -- float as short text
    { "\001\088\0030.1", -0.1 },           -- negative float as short text
    { "\001\072\064\009\033\251\084\068\045\024", math.pi }, -- 8-byte float
    { "\001\050abc", "abc" },                -- short string: len*16+2
    { "\001\002", "" },
    { "\001\096", true },
    { "\001\104", false },
    { "\001\000", nil },
    { "\001\112\020" .. ("x"):rep(20), ("x"):rep(20) }, -- type 14 (string, 8-bit length)
    { "\001\010", {} },                      -- empty array
    { "\001\022\018a\003", { a = 1 } },      -- map: count*16+6
    { "\001\042\050abc\208\001", { "abc", "abc" } }, -- array: count*16+10, then a string reference
    { "\001\014\021\018x\096", { 10, x = true } }, -- mixed: ((m-1)*4+a-1)*16+14
}
for i, case in ipairs(LS) do
    local got = Wire.LibSerializeRead(case[1])
    same(got, case[2], "LS read " .. i)
end
-- the writer gives the same bytes for these
for _, i in ipairs({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 19, 20, 21, 22 }) do
    local case = LS[i]
    local got = Wire.LibSerializeWrite(case[2])
    assert(got == case[1], "LS write " .. i .. ": " .. hex(got or "nil") .. " vs " .. hex(case[1]))
end
assert(Wire.LibSerializeWrite(nil) == "\001\000")
-- version 2 is read as well, 3 not
assert(Wire.LibSerializeRead("\002\011") == 5 and Wire.LibSerializeRead("\003\011") == nil)
-- a shared table comes back shared; a reference to a table still being read (a cycle) is refused
local shared = Wire.LibSerializeRead("\001\042\010\232\002")
assert(type(shared) == "table" and shared[1] == shared[2] and type(shared[1]) == "table")
assert(Wire.LibSerializeRead("\001\026\232\001") == nil, "cycle")
-- mixed and map with longer counts (types 23 and 17)
local mixed = Wire.LibSerializeRead("\001\184\001\001\003\018k\018v")
assert(mixed[1] == 1 and mixed.k == "v")
local map = Wire.LibSerializeRead("\001\136\001\018k\005")
assert(map.k == 2)
-- several values
local a, b = Wire.LibSerializeRead("\001\011\050abc")
assert(a == 5 and b == "abc")

-- round trips of the writer
for _, v in ipairs({ 0, 1, -1, 127, 128, 4095, -4095, 4096, -4096, 65535, 65536, 16777215, 16777216, 4294967296,
                     2 ^ 53, -2 ^ 53, 2 ^ 60, 0.5, -0.25, 1 / 3, -1e300, 1e-310, 123.456, "", "ab", ("y"):rep(300) }) do
    local got = Wire.LibSerializeRead(Wire.LibSerializeWrite(v))
    assert(got == v, "round trip " .. tostring(v) .. " -> " .. tostring(got))
end
local big = {}
for i = 1, 40 do big[i] = "s" .. (i % 5) end
for i = 1, 20 do big["k" .. i] = { i, i * 1.5, i % 2 == 0 } end
same(Wire.LibSerializeRead(Wire.LibSerializeWrite(big)), big, "big mixed")

-- bad input
for _, bad in ipairs({ "", "\001\050ab", "\001\008\019", "\001\072\064", "\001\208\009", "\001\248", "\001\022\000\003",
                       "\001\026", "\001\080\005" .. "x1234", 5, nil }) do
    assert(Wire.LibSerializeRead(bad) == nil, "bad LS " .. hex(tostring(bad)))
end
-- depth: 12 nested tables are fine, 13 are not
local function nested(depth)
    return "\001" .. ("\026"):rep(depth - 1) .. "\010"
end
assert(type(Wire.LibSerializeRead(nested(12))) == "table")
assert(Wire.LibSerializeRead(nested(13)) == nil, "too deep")
-- entries: 500 in all, not 501
local function arrayOf(count)
    return "\001\168\001\244" .. ("\003"):rep(count)
end
assert(#Wire.LibSerializeRead(arrayOf(500)) == 500)
assert(Wire.LibSerializeRead("\001\168\001\245" .. ("\003"):rep(501)) == nil, "too many entries")
-- the writer refuses what it cannot write
local cyc = {}
cyc.self = cyc
assert(Wire.LibSerializeWrite(cyc) == nil and Wire.LibSerializeWrite(print) == nil and Wire.LibSerializeWrite(0 / 0) == nil)

-- ------------------------------------------------------------------ text serializer
local ok, cmd, data = Wire.AceDeserialize("^1^Sresponse^T^N1^N2^t^^")
assert(ok == true and cmd == "response" and data[1] == 2)
assert(Wire.AceSerialize("response", { 2 }) == "^1^Sresponse^T^N1^N2^t^^")
-- escapes: space, "^", "~", \030, DEL, newline
local nasty = "a b^c~d\030e\127f\ng"
assert(Wire.AceSerialize(nasty) == "^1^Sa~`b~}c~|d~ze~{f~Jg^^", Wire.AceSerialize(nasty))
local ok2, back = Wire.AceDeserialize("^1^Sa~`b~}c~|d~ze~{f~Jg^^")
assert(ok2 and back == nasty)
-- every marker
local ok3, s, n, f, t, fl, z, tb = Wire.AceDeserialize("^1^Sx^N-12.5^F6004799503160661^f-54^B^b^Z^T^Sk^T^N1^B^t^t^^")
assert(ok3 and s == "x" and n == -12.5 and f == 1 / 3 and t == true and fl == false and z == nil and tb.k[1] == true)
assert(Wire.AceSerialize(1 / 3) == "^1^F6004799503160661^f-54^^")
assert(Wire.AceSerialize(true, false, nil, 7) == "^1^B^b^Z^N7^^")
assert(select(2, Wire.AceDeserialize("^1^N1.#INF^N-inf^^")) == math.huge)
-- control characters and spaces between tokens are ignored, as the format says
assert(select(2, Wire.AceDeserialize("^1 ^Sab\n^^")) == "ab")
-- bad input: no start, no end, unknown marker, a nil key, a float without exponent, not a string
for _, bad in ipairs({ "", "^2^Sx^^", "^1^Sx", "^1^Sx^X^^", "^1^T^Z^N1^t^^", "^1^T^N1^t^^", "^1^F12^^", "^1^Nabc^^",
                       "^1^T^N1", 7 }) do
    local okb = Wire.AceDeserialize(bad)
    assert(okb == false, "bad ace " .. tostring(bad))
end
-- caps
local function aceNested(depth)
    return "^1" .. ("^T^N1"):rep(depth - 1) .. "^T^t" .. ("^t"):rep(depth - 1) .. "^^"
end
assert(Wire.AceDeserialize(aceNested(12)) == true)
assert(Wire.AceDeserialize(aceNested(13)) == false, "ace too deep")
local entries = { "^1^T" }
for i = 1, 501 do entries[#entries + 1] = "^N" .. i .. "^B" end
entries[#entries + 1] = "^t^^"
assert(Wire.AceDeserialize(table.concat(entries)) == false, "ace too many entries")
table.remove(entries, 2)
assert(Wire.AceDeserialize(table.concat(entries)) == true)
assert(Wire.AceSerialize(print) == nil)

-- ------------------------------------------------------------------ channel escape
assert(Wire.EncodeChannel("a\000b\001c\002") == "a\001\002b\001\003c\002")
assert(Wire.DecodeChannel("a\001\002b\001\003c\002") == "a\000b\001c\002")
assert(Wire.EncodeChannel("\000\000\001") == "\001\002\001\002\001\003")
assert(Wire.DecodeChannel("x\000y") == nil, "a raw zero byte")
assert(Wire.DecodeChannel("\001\004x") == "\001\004x", "an unknown pair stays")
assert(Wire.EncodeChannel(nil) == nil and Wire.DecodeChannel(5) == nil)
local all = {}
for i = 0, 255 do all[#all + 1] = string.char(i) end
all = table.concat(all)
assert(not Wire.EncodeChannel(all):find("%z") and Wire.DecodeChannel(Wire.EncodeChannel(all)) == all)

-- ------------------------------------------------------------------ DEFLATE
assert(Wire.Inflate("\075\076\074\006\000") == "abc", "fixed Huffman vector")
assert(Wire.Inflate("\001\003\000\252\255abc") == "abc", "stored block by hand")
assert(Wire.Inflate("\003\000") == "", "empty fixed block")
local PLAIN = FW_PLAIN()
assert(#PLAIN > 10000)
assert(Wire.Inflate(FW_DYNAMIC) == PLAIN, "zlib dynamic block")
assert(Wire.Inflate(FW_MULTI) == PLAIN, "zlib blocks with full flushes")
assert(Wire.Inflate(FW_FIXED) == PLAIN:sub(1, 300), "zlib fixed block")
for _, text in ipairs({ "", "a", PLAIN, all:rep(200) }) do
    assert(Wire.Inflate(Wire.Deflate(text)) == text, "deflate round trip " .. #text)
end
assert(#Wire.Deflate(all:rep(300)) == 76800 + 10, "two stored blocks")
-- the cap: 65536 bytes out, not one more
assert(#Wire.Inflate(Wire.Deflate(("z"):rep(65536))) == 65536)
local none, why = Wire.Inflate(Wire.Deflate(("z"):rep(65537)))
assert(none == nil and why:find("too big"), tostring(why))
-- a few hundred bytes that would expand past the cap
local bomb, bombWhy = Wire.Inflate(FW_BOMB)
assert(#FW_BOMB < 300 and bomb == nil and bombWhy:find("too big"), tostring(bombWhy))
assert(Wire.Inflate(FW_DYNAMIC:sub(1, 100)) == nil, "truncated dynamic block")
for _, bad in ipairs({ "", "\007", "\001\003\000\253\255abc", "\001\003\000\252\255ab", "\075\076", "\255\255\255" }) do
    assert(Wire.Inflate(bad) == nil, "bad deflate " .. hex(bad))
end
assert(Wire.Inflate(nil) == nil)

-- ------------------------------------------------------------------ message parts
local function joinAll(parts, st)
    st = st or {}
    local whole
    for i, p in ipairs(parts) do
        assert(#p <= 255, "part over 255")
        local got = Wire.Join(st, p)
        if i < #parts then assert(got == nil) end
        whole = got
    end
    return whole
end
same(Wire.Split("hello"), { "hello" })
same(Wire.Split("\002x"), { "\004\002x" })
same(Wire.Split(("a"):rep(255)), { ("a"):rep(255) })
local p256 = Wire.Split(("a"):rep(256))
assert(#p256 == 2 and p256[1] == "\001" .. ("a"):rep(254) and p256[2] == "\003aa")
-- a control byte with no room for the escape: split
local esc = Wire.Split("\001" .. ("a"):rep(254))
assert(#esc == 2 and esc[1]:sub(1, 2) == "\001\001" and #esc[2] == 2)
-- exactly two parts of 254 and three
assert(#Wire.Split(("b"):rep(508)) == 2 and #Wire.Split(("b"):rep(509)) == 3)
local long = PLAIN:sub(1, 3000)
local parts = Wire.Split(long)
assert(#parts == 12 and parts[1]:byte() == 1 and parts[2]:byte() == 2 and parts[12]:byte() == 3)
assert(joinAll(parts) == long)
assert(Wire.Join({}, "plain") == "plain" and Wire.Join({}, "\004\002x") == "\002x")
assert(Wire.Join({}, "\005x") == nil, "unknown control byte")
-- a middle or last part without a first is dropped; a new first starts over
local st = {}
assert(Wire.Join(st, "\002x") == nil and Wire.Join(st, "\003y") == nil)
Wire.Join(st, "\001old")
Wire.Join(st, "\001new")
assert(Wire.Join(st, "\003!") == "new!")
-- parts expire after 30 s
st = {}
Wire.Join(st, "\001abc")
STUB.clock = STUB.clock + 31
assert(Wire.Join(st, "\003def") == nil, "expired")
Wire.Join(st, "\001abc")
STUB.clock = STUB.clock + 20
Wire.Join(st, "\002def")
STUB.clock = STUB.clock + 20
assert(Wire.Join(st, "\003ghi") == "abcdefghi", "kept alive by its parts")
-- over 16384 bytes: dropped, also the rest of it
st = {}
local huge = Wire.Split(("q"):rep(16385))
assert(joinAll(huge, st) == nil and st.parts == nil)
assert(joinAll(Wire.Split(("q"):rep(16384))) == ("q"):rep(16384))
assert(Wire.Join({}, ("q"):rep(16385)) == nil)
assert(Wire.Join(nil, "x") == nil and Wire.Join({}, nil) == nil and Wire.Split(nil) == nil)

-- ------------------------------------------------------------------ the chains
local start = { a = 10, b = { item = "item:19019", time = 20, note = "x",
    SupportedRolls = { { "MS", 1, 100, 1, false, false }, { "OS", 1, 99, 2, true, false } } } }
local gp = Wire.PackSerial(start)
assert(type(gp) == "table" and #gp >= 1)
same(Wire.UnpackSerial(joinAll(gp)), start, "start")
local award = { a = 35, b = { { op = 1, checksum = "a1b2c3d4", awardedTo = "Kim Eisherz", itemLink = "item:19019::::::::60",
    timestamp = 1765200000, OS = false, SR = true, BRCost = 0, received = true, Rolls = { { "Kim Eisherz", 97, "MS" } } },
    { op = 3, checksum = "e5f6" } } }
local ap = Wire.PackSerial(award)
same(Wire.UnpackSerial(joinAll(ap)), award, "award")
assert(Wire.PackSerial("x") == nil and Wire.UnpackSerial("garbage") == nil and Wire.UnpackSerial(nil) == nil)
-- a string payload (a receipt) is not a table
local receipt = Wire.Split(Wire.EncodeChannel(Wire.Deflate(Wire.LibSerializeWrite("abc123"))))
assert(Wire.UnpackSerial(joinAll(receipt)) == nil)

local lootTable = { { { string = "19019::::::::60:::::", boss = "Ragnaros", owner = "Vulo Sturmwind" },
                      { string = "17076::::::::60:::::", boss = "Ragnaros", typeCode = "WEAPON" } } }
local cmd1, data1 = Wire.UnpackAce(joinAll(Wire.PackAce("lootTable", lootTable)))
assert(cmd1 == "lootTable")
same(data1, lootTable, "lootTable")
local response = { 1, "Kim Eisherz", { gear1 = nil, ilvl = 61.25, diff = 3, note = "bitte ^~", response = 2 } }
local cmd2, data2 = Wire.UnpackAce(joinAll(Wire.PackAce("response", response)))
assert(cmd2 == "response")
same(data2, response, "response")
local mldb = { { selfVote = true, multiVote = false, anonymousVoting = false, timeout = 60, rejectTrade = false,
    buttons = { default = { { text = "Bedarf" }, { text = "Gier" }, { text = "Kleines Upgrade" }, numButtons = 3 } },
    responses = { default = { { color = { 0, 1, 0, 1 }, sort = 1, text = "Bedarf" }, { color = { 1, 0.5, 0, 1 }, sort = 2, text = "Gier" } } },
    numButtons = 3 } }
local cmd3, data3 = Wire.UnpackAce(joinAll(Wire.PackAce("mldb", mldb)))
assert(cmd3 == "mldb")
same(data3, mldb, "mldb")
assert(Wire.UnpackAce("nope") == nil and Wire.PackAce(nil, {}) == nil)
-- not text-serialized data after inflating
assert(Wire.UnpackAce(Wire.EncodeChannel(Wire.Deflate("hello"))) == nil)
-- truncated: one part missing
local mp = Wire.PackAce("mldb", { ("long text "):rep(80) })
assert(#mp >= 3)
local cut = {}
for i = 1, #mp do
    if i ~= 2 then cut[#cut + 1] = mp[i] end
end
assert(Wire.UnpackAce(joinAll(cut) or "") == nil)
-- a payload that would join over 16384 bytes is not packed
local fat = {}
for i = 1, 400 do fat[i] = ("w"):rep(60) .. i end
assert(Wire.PackAce("x", fat) == nil and Wire.PackSerial({ fat }) == nil)
