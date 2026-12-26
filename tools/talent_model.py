"""What talents change about the worth of gear (F-378, D-288): read by tools/build_bis.py for the usual talents of a
level, shipped in GearWeights.lua (TAL) for the character's real ones (Amisia_Gear/Gear/OwnTalents.lua).

The trees (node, tree, row, ranks) come from Amisia_Talents/Data/TalentData.lua (the client's Trait* tables). FX says by
hand what a rank does, read off the client's own talent texts; tools/tests/test_talent_model.py checks every node against
its name, so a changed tree fails instead of counting the wrong talent.

Effects (per rank; summed over the ranks):
  hit, shit      percent to hit (weapons, spells)          exp     percent less dodged
  crit, scrit    percent crit (weapons, spells)            critb   more damage of a weapon crit, share of the bonus
  scritb         more of a spell's or heal's crit bonus    ohx     more damage of the off hand
  apint          attack power per intellect                armi    more armour from items (tanks)
  spint, spspi   spell damage per intellect, spirit        healint, healspi   healing per intellect, spirit
  STR AGI STA INT SPI   the attribute, as a share on top
A share stands where a talent reaches only a part of the damage: critb and scritb of talents for abilities are cut to the
part those abilities make up (the number behind the rank value in the comment).
"""
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DATA = os.path.join(ROOT, 'Amisia_Talents', 'Data', 'TalentData.lua')
FIRST_POINT = 9     # a point per level from 10
ROW_POINTS = 5      # points a row asks for in its tree
MAIN_POINTS = 31    # the main tree first, down to its last talent, then the second one

# class -> [(node, the talent's English name, {effect: per rank}, only these specs or None)]
FX = {
    'WARRIOR': [
        (105950, 'Deep Wounds', {'critb': 0.12}, None),                 # 20 % of a weapon hit, about 0.6 of a crit's bonus
        (105947, 'Impale', {'critb': 0.05}, None),                      # 10 %, abilities only: half
        (105939, 'Cruelty', {'crit': 1}, None),
        (105933, 'Dual Wield Specialization', {'ohx': 0.05}, None),
    ],
    'PALADIN': [
        (113630, 'Divine Strength', {'STR': 0.02}, None),
        (105324, 'Divine Precision', {'shit': 4}, None),
        (105321, 'Holy Power', {'scritb': 0.1}, ('holy',)),
        (105332, 'Divine Intellect', {'INT': 0.02}, None),
        (105638, 'Precision', {'hit': 1, 'shit': 1}, None),
        (105630, 'Toughness', {'armi': 0.02}, None),
        (105703, 'Conviction', {'crit': 2, 'scrit': 2}, None),
        (110882, 'Champion of the Light', {'spint': 0.12}, None),
    ],
    'HUNTER': [
        (105011, 'Lethal Attacks', {'crit': 1}, None),
        (105008, 'Careful Aim', {'apint': 0.2}, None),
        (105002, 'Mortal Shots', {'critb': 0.04}, ('dps', 'bm')),       # 6 %, shots without the automatic one: two thirds
        (104993, 'Savage Strikes', {'crit': 1}, ('surv',)),             # 2 %, abilities only: half
        (104987, 'Surefooted', {'hit': 1}, None),
        (110861, "Predator's Edge", {'critb': 0.03, 'ohx': 0.1}, ('surv',)),
        (110859, 'Lightning Reflexes', {'AGI': 0.03}, None),
    ],
    'ROGUE': [
        (105722, 'Malice', {'crit': 1}, None),
        (105716, 'Lethality', {'critb': 0.05}, None),                   # 10 %, abilities only: half
        (105737, 'Precision', {'hit': 1}, None),
        (105726, 'Weapon Expertise', {'exp': 1}, None),
        (113635, 'Dual Wield Specialization', {'ohx': 0.5}, None),
    ],
    'PRIEST': [
        (110852, 'Holy Precision', {'shit': 6}, ('disc',)),
        (105837, 'Mental Strength', {'INT': 0.02}, None),
        (110855, 'Holy Specialization', {'scrit': 1}, ('disc', 'holy', 'discheal')),
        (105853, 'Spiritual Guidance', {'healspi': 0.05, 'spspi': 0.016}, None),
        (110851, 'Shadow Focus', {'shit': 1}, ('shadow',)),
        (105817, 'Shadowform', {'scritb': 1.0}, ('shadow',)),
    ],
    'SHAMAN': [
        (104766, 'Elemental Fury', {'scritb': 0.2}, ('ele',)),
        (104756, 'Ancestral Knowledge', {'INT': 0.02}, None),
        (104753, 'Thundering Strikes', {'crit': 1, 'scrit': 1}, None),
        (104755, 'Mental Dexterity', {'apint': 1 / 3}, None),
        (104746, 'Toughness', {'STA': 0.02}, None),
        (104744, 'Mental Quickness', {'spint': 0.15, 'healint': 0.15}, None),
        (104729, 'Tidal Focus', {'hit': 1, 'shit': 1}, None),
        (104738, 'Tidal Mastery', {'scrit': 1}, ('resto',)),
    ],
    'MAGE': [
        (105807, 'Arcane Impact', {'scrit': 2}, ('arcane',)),
        (105800, 'Arcane Mind', {'INT': 0.02}, None),
        (105800, 'Arcane Mind', {'scritb': 0.2}, ('arcane',)),
        (105799, 'Arcane Instability', {'scrit': 1}, None),
        (105794, 'Ignite', {'scritb': 0.16}, ('fire',)),                # 8 % of the hit on top of a bonus of 50 %
        (105784, 'Critical Mass', {'scrit': 2}, ('fire',)),
        (105778, 'Precision', {'shit': 2}, None),
        (105777, 'Ice Shards', {'scritb': 0.2}, ('frost',)),
    ],
    'WARLOCK': [
        (105925, 'Suppression', {'shit': 1}, None),
        (105917, 'Pandemic', {'scritb': 0.2}, ('affli',)),              # 33 %, the damage over time: two thirds
        (105907, 'Demonic Embrace', {'STA': 0.03}, None),
        (105883, 'Ruin', {'scritb': 0.2}, ('destro', 'demo')),
    ],
    'DRUID': [
        (104927, "Nature's Majesty", {'crit': 2, 'scrit': 2}, None),
        (104929, "Nature's Reach", {'shit': 2}, None),
        (104932, 'Vengeance', {'scritb': 0.2}, ('balance',)),
        (104946, 'Sharpened Claws', {'crit': 3}, ('feral', 'bear')),
        (104950, 'Natural Instinct', {'critb': 0.08}, ('feral', 'bear')),
        (104950, 'Natural Instinct', {'healint': 0.125}, ('resto',)),
        (104958, 'Heart of the Wild', {'INT': 0.02}, None),
        (104958, 'Heart of the Wild', {'STR': 0.02}, ('feral',)),
        (104958, 'Heart of the Wild', {'STA': 0.04}, ('bear',)),
        (104911, 'Living Spirit', {'SPI': 0.05}, None),
    ],
}

# (class, spec) -> its tree and the one the points after it usually go to
TREES = {
    ('WARRIOR', 'dps'): (1, 2), ('WARRIOR', 'fury'): (2, 1), ('WARRIOR', 'tank'): (3, 1),
    ('PALADIN', 'ret'): (3, 1), ('PALADIN', 'holy'): (1, 2), ('PALADIN', 'tank'): (2, 1),
    ('HUNTER', 'dps'): (2, 3), ('HUNTER', 'bm'): (1, 2), ('HUNTER', 'surv'): (3, 2),
    ('ROGUE', 'dps'): (2, 1), ('ROGUE', 'assa'): (1, 2), ('ROGUE', 'sub'): (3, 1),
    ('PRIEST', 'shadow'): (3, 1), ('PRIEST', 'disc'): (1, 2), ('PRIEST', 'discheal'): (1, 2), ('PRIEST', 'holy'): (2, 1),
    ('SHAMAN', 'ele'): (1, 3), ('SHAMAN', 'enh'): (2, 1), ('SHAMAN', 'resto'): (3, 2),
    ('MAGE', 'frost'): (3, 1), ('MAGE', 'fire'): (2, 3), ('MAGE', 'arcane'): (1, 3),
    ('WARLOCK', 'affli'): (1, 3), ('WARLOCK', 'demo'): (2, 3), ('WARLOCK', 'destro'): (3, 2),
    ('DRUID', 'balance'): (1, 3), ('DRUID', 'feral'): (2, 3), ('DRUID', 'bear'): (2, 3), ('DRUID', 'resto'): (3, 1),
}

# class -> per tree the specs it may mean, the first when nothing tells them apart
OF_TREE = {
    'WARRIOR': (('dps',), ('fury',), ('tank',)),
    'PALADIN': (('holy',), ('tank',), ('ret',)),
    'HUNTER': (('bm',), ('dps',), ('dps', 'surv')),
    'ROGUE': (('assa',), ('dps',), ('sub',)),
    'PRIEST': (('discheal', 'disc'), ('holy',), ('shadow',)),
    'SHAMAN': (('ele',), ('enh',), ('resto',)),
    'MAGE': (('arcane',), ('fire',), ('frost',)),
    'WARLOCK': (('affli',), ('demo',), ('destro',)),
    'DRUID': (('balance',), ('feral', 'bear'), ('resto',)),
}

# class -> spec -> the talents only that way of playing takes (ranks count; for the trees with two specs)
SIGNS = {
    'HUNTER': {'surv': ((104993, 'Savage Strikes'), (110861, "Predator's Edge"), (104981, 'Strider Kick'),
                        (104984, 'Lacerating Strikes'))},
    'PRIEST': {'disc': ((110853, 'Power in Light'), (110852, 'Holy Precision'), (105857, 'Searing Light')),
               'discheal': ((105846, 'Improved Power Word: Shield'), (105839, 'Soul Warding'), (105835, 'Renewed Hope'),
                            (105840, 'Divine Aegis'))},
    'DRUID': {'feral': ((104951, 'Predatory Discipline'), (113563, 'Shifting Power'), (104952, 'Predatory Strikes')),
              'bear': ((104942, 'Thick Hide'), (104944, 'Feral Charge'), (104949, 'Lacerate'), (104954, 'Natural Reaction'),
                       (104956, 'Primal Bite'))},
}

_NODE = re.compile(r'^\{(\d+),\d+,\d+,\d+,(\d),(\d+),(\d+),(\d+),(?:0|\{[^}]*\}),(?:0|\{[^}]*\}),"((?:[^"\\]|\\.)*)"', re.M)
_CLASS = re.compile(r'^([A-Z]+)=\{id=', re.M)
_trees = {}


def nodes(path=DATA):
    """{class: {node: (tree, row, ranks, name)}} from TalentData.lua (rows from 0)."""
    if path not in _trees:
        with open(path, encoding='utf-8') as fh:
            text = fh.read()
        marks = [(m.start(), m.group(1)) for m in _CLASS.finditer(text)] + [(len(text), None)]
        out = {}
        for (a, cls), (b, _) in zip(marks, marks[1:]):
            out[cls] = {int(m.group(1)): (int(m.group(2)), int(m.group(3)), int(m.group(5)), m.group(6))
                        for m in _NODE.finditer(text[a:b])}
        _trees[path] = out
    return _trees[path]


def ranks_at(cls, key, level):
    """{node: ranks} a character of the spec usually has at a level: a talent as soon as its row opens, the main
    tree first, from MAIN_POINTS on the second one."""
    main, side = TREES[(cls, key)]
    points = max(0, min(level, 60) - FIRST_POINT)
    out = {}
    for node, (tree, row, most, _name) in nodes()[cls].items():
        have = min(points, MAIN_POINTS) if tree == main else points - MAIN_POINTS if tree == side else 0
        r = max(0, min(most, have - ROW_POINTS * row))
        if r:
            out[node] = r
    return out


def effects(cls, key, ranks):
    """The effects of {node: ranks} for a spec, summed: {effect: value}; only those above zero."""
    out = {}
    for node, _name, fx, only in FX[cls]:
        r = ranks.get(node, 0)
        if r and (only is None or key in only):
            for k, v in fx.items():
                out[k] = out.get(k, 0) + round(v, 4) * r     # as the four decimals GearWeights.lua carries
    return {k: round(v, 4) for k, v in out.items() if v}


def usual(cls, key, level):
    return effects(cls, key, ranks_at(cls, key, level))


def lua_table():
    """TAL of GearWeights.lua: { [class] = { trees = { { node ids }, x3 }, rows = { [node] = row (0 left out) }, max = { [node of
    fx] = ranks }, fx = {
    { node, { effect = per rank }, { [spec] = true } or nil } }, of = { { specs } x3 }, signs = { [spec] = { nodes } } } }."""
    out = {}
    for cls, by in nodes().items():
        out[cls] = {
            'trees': [sorted(n for n, v in by.items() if v[0] == t) for t in (1, 2, 3)],
            'rows': {n: v[1] for n, v in sorted(by.items()) if v[1]},
            'max': {node: by[node][2] for node, _name, _fx, _only in FX[cls]},
            'fx': [[node, {k: round(v, 4) for k, v in fx.items()}] + ([{s: True for s in only}] if only else [])
                   for node, _name, fx, only in FX[cls]],
            'of': [list(x) for x in OF_TREE[cls]],
        }
        if cls in SIGNS:
            out[cls]['signs'] = {s: [n for n, _name in v] for s, v in SIGNS[cls].items()}
    return out
