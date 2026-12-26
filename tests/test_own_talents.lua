-- The own talents (F-378, D-288): the spec they name, what they do to the model, the usual ones without an answer of the
-- client, the saved spec "dps" that became several, the verdict for the bags.
local Gear, OT, Model = NS.Gear, NS.OwnTalents, NS.Model
local function near(a, b, e) return math.abs(a - b) <= (e or 1e-6) end
local ranks = {}
local config = 77
_G.C_ClassTalents = { GetActiveConfigID = function() return config end }
_G.C_Traits = { GetNodeInfo = function(c, id) assert(c == 77); return { ID = id, ranksPurchased = ranks[id] or 0 } end }
local function learn(class, t)
    STUB.class, ranks = class, t
    STUB.fire("TRAIT_CONFIG_UPDATED", 77)
    return OT.Guess(class)
end
STUB.level = 40

---------------------------------------------------------------------------
-- the spec: most points, then the deeper tree, then the talents only one way of playing takes
---------------------------------------------------------------------------
assert(learn("WARRIOR", {}) == nil, "no points: no answer")
assert(learn("WARRIOR", { [105939] = 5, [105957] = 3 }) == "fury" and NS.BisSpec() == "fury", "Cruelty: fury")
assert(select(2, NS.BisSpec()) == true, "a guess stays a guess")
assert(learn("WARRIOR", { [105957] = 5, [105947] = 2, [105939] = 5, [105933] = 2 }) == "dps", "7 and 7 points, both as deep: the first tree")
assert(learn("WARRIOR", { [105957] = 5, [105955] = 2, [105939] = 5, [105933] = 2 }) == "fury", "7 and 7 points: the deeper one")
assert(learn("WARRIOR", { [105976] = 5 }) == "tank")
assert(learn("DRUID", { [104939] = 5, [104946] = 2 }) == "feral", "nothing tells: the cat")
assert(learn("DRUID", { [104939] = 5, [104942] = 3, [104946] = 2 }) == "bear", "Thick Hide")
assert(learn("DRUID", { [104939] = 5, [104942] = 1, [104952] = 3, [104951] = 1 }) == "feral", "one rank of it does not make a bear")
assert(learn("HUNTER", { [104995] = 5, [104992] = 5 }) == "dps", "survival without its melee talents still shoots")
assert(learn("HUNTER", { [104995] = 5, [104993] = 2, [104981] = 1 }) == "surv")
assert(learn("PRIEST", { [105849] = 5, [105846] = 3 }) == "discheal" and learn("PRIEST", { [110853] = 5, [110852] = 3 }) == "disc")
assert(learn("WARLOCK", { [105907] = 5 }) == "demo" and learn("ROGUE", { [105722] = 5 }) == "assa")
-- every class: points in a tree name a spec the weights have
for class, t in pairs(NS.GEAR_WEIGHTS.TAL) do
    for i, nodes in ipairs(t.trees) do
        local key = learn(class, { [nodes[1]] = 3 })
        local ok
        for _, sp in ipairs(Gear.Specs(class)) do ok = ok or sp.key == key end
        assert(ok, class .. " " .. i .. " " .. tostring(key))
    end
end

---------------------------------------------------------------------------
-- what they do: real ranks for the own spec, the usual ones for another one or without an answer
---------------------------------------------------------------------------
learn("HUNTER", { [105011] = 5, [105008] = 2, [105002] = 5 })
local t, real = OT.Own("HUNTER", "dps", 40)
assert(real and near(t.apint, 0.4) and near(t.critb, 0.2) and t.crit == 5 and t.hit == nil, "two of five ranks of Careful Aim")
assert(OT.Own("HUNTER", "dps", 40) == t, "kept while the talents stay")
local usual, isReal = OT.Own("HUNTER", "surv", 40)
assert(not isReal and usual.ohx and usual.hit == nil, "another spec: the usual talents, no hit nobody saw")
assert(near(OT.Usual("HUNTER", "surv", 40).hit, 3) and next(OT.Usual("HUNTER", "surv", 9)) == nil)
-- an attribute goes where the talent sends it
local p = Model.Params("HUNTER", "dps", 40, true)
local st = Model.FromRef("HUNTER", p, Model.Ref("HUNTER", 40, {}, "2H", p.t))
local after = Model.Apply("HUNTER", p, st, { INT = 10 }, nil, 1)
assert(near(after.rap - st.rap, 4), "10 intellect: 4 attack power")
learn("HUNTER", {})
p = Model.Params("HUNTER", "dps", 9, true)
assert(p.t == nil or next(p.t) == nil, "none below 10")
-- no configuration, no answer: nothing breaks, asked again later
config = nil
STUB.fire("TRAIT_CONFIG_UPDATED", 77)
assert(OT.Read() == nil and OT.Guess("HUNTER") == nil and NS.BisSpec() ~= nil)
-- the configuration comes without an event (login): the guess was not the last word
STUB.class, ranks = "WARRIOR", { [105939] = 5 }
STUB.fire("PLAYER_ENTERING_WORLD")
assert(NS.BisSpec() == "dps" and OT.Unsure(), "nothing known yet: the class's first")
config = 77
assert(NS.BisSpec() == "dps", "not asked again at once")
STUB.tick(1.5)
assert(NS.BisSpec() == "fury" and not OT.Unsure(), "asked again a moment later")
-- no point at 40 cannot be the last word, below 10 it is
ranks = {}
STUB.fire("TRAIT_CONFIG_UPDATED", 77)
assert(OT.Read().total == 0 and OT.Unsure())
STUB.level = 9
STUB.fire("TRAIT_CONFIG_UPDATED", 77)
assert(OT.Read().total == 0 and not OT.Unsure())
STUB.level = 40
local info = _G.C_Traits.GetNodeInfo
_G.C_Traits.GetNodeInfo = function() error("boom") end
STUB.fire("TRAIT_CONFIG_UPDATED", 77)
assert(OT.Read() == nil, "an error of the client is no talent")
_G.C_Traits.GetNodeInfo = info

---------------------------------------------------------------------------
-- a spec that needs daggers
---------------------------------------------------------------------------
assert(Gear.WrongWeapon("ROGUE", "assa", 40, "1H", 2, 7) and not Gear.WrongWeapon("ROGUE", "assa", 39, "1H", 2, 7), "swords until 39")
assert(not Gear.WrongWeapon("ROGUE", "assa", 60, "1H", 2, 15) and not Gear.WrongWeapon("ROGUE", "assa", 60, "RANGED", 2, 2))
assert(not Gear.WrongWeapon("ROGUE", "dps", 60, "1H", 2, 7) and not Gear.WrongWeapon("ROGUE", nil, 60, "1H", 2, 7))

-- the own character knows better: without Mutilate a sword is fine, with it not; nobody else is asked
learn("ROGUE", { [105722] = 5, [105716] = 2 })
assert(OT.Has("ROGUE", 105709) == false and OT.Has("MAGE", 1) == nil)
assert(not Gear.WrongWeapon("ROGUE", "assa", 40, "1H", 2, 7), "not learnt yet")
learn("ROGUE", { [105722] = 5, [105709] = 1 })
assert(Gear.WrongWeapon("ROGUE", "assa", 40, "1H", 2, 7))

---------------------------------------------------------------------------
-- saved data: "dps" became several, once
---------------------------------------------------------------------------
local db = { bis = { chars = { A = { class = "WARRIOR", spec = "dps", pick = { dps = { HEAD = 5 } }, ench = { dps = { HEAD = 7 }, tank = { HEAD = 8 } } },
    B = { class = "ROGUE", spec = "dps" }, C = { class = "MAGE", spec = "fire" } }, plans = { HUNTER = { pick = { dps = { NECK = 9 } } } } },
    settings = { gear = { specs = { WARRIOR = "dps", MAGE = "fire", ROGUE = "dps" } } }, weights = { ROGUE = { dps = { pick = "x", sets = { x = { AGI = 2 } } } } } }
NS.BisMigrate(db)
local a = db.bis.chars.A
assert(a.spec == nil and a.pick.fury.HEAD == 5 and a.pick.dps.HEAD == 5 and a.pick.fury ~= a.pick.dps and a.ench.fury.HEAD == 7 and a.ench.tank.HEAD == 8)
assert(db.bis.chars.B.spec == nil and db.bis.chars.C.spec == "fire" and db.bis.specs == 2)
assert(db.bis.plans.HUNTER.pick.surv.NECK == 9 and db.bis.plans.HUNTER.pick.bm.NECK == 9)
assert(db.weights.ROGUE.assa.sets.x.AGI == 2 and db.weights.ROGUE.assa.sets ~= db.weights.ROGUE.dps.sets and db.weights.ROGUE.sub.pick == "x")
assert(db.settings.gear.specs.WARRIOR == nil and db.settings.gear.specs.ROGUE == nil and db.settings.gear.specs.MAGE == "fire", "no new character starts with it")
a.spec = "dps"
NS.BisMigrate(db)
assert(a.spec == "dps", "chosen again: it stays")
