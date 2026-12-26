"""tools/talent_model.py (F-378): the hand-kept talents against the client's trees, the usual talents of a level."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import build_bis as bb  # noqa: E402
import talent_model as tm  # noqa: E402


def test_every_talent_is_the_one_it_is_named():
    """A new client tree with other nodes fails here instead of counting the wrong talent."""
    trees = tm.nodes()
    assert sorted(trees) == sorted(bb.CLASS_ORDER) and all(len(t) >= 45 for t in trees.values())
    for cls, rows in tm.FX.items():
        for node, name, fx, only in rows:
            assert trees[cls][node][3] == name and fx, (cls, node, name)
            assert only is None or all((cls, s) in tm.TREES for s in only), (cls, name, only)
    for cls, by in tm.SIGNS.items():
        for spec, rows in by.items():
            for node, name in rows:
                tree, _row, _ranks, got = trees[cls][node]
                assert got == name, (cls, spec, node, got)
                if name != 'Searing Light':     # the one sign in another tree
                    assert spec in tm.OF_TREE[cls][tree - 1], (cls, spec, name)


def test_every_spec_has_a_tree_and_every_tree_a_spec():
    specs = {(c, k) for c, k, *_ in bb.SPECS}
    assert set(tm.TREES) == specs
    assert {(c, k) for c, trees in tm.OF_TREE.items() for t in trees for k in t} | {('PRIEST', 'disc')} == specs
    for (cls, key), (main, side) in tm.TREES.items():
        assert key in tm.OF_TREE[cls][main - 1] and side != main, (cls, key)


def test_the_usual_talents_of_a_level():
    assert tm.ranks_at('WARRIOR', 'fury', 9) == {} and tm.usual('MAGE', 'frost', 9) == {}
    # one point at 10: only the first row; never more points in a row than the level gives, never past a talent's ranks
    for cls, key in tm.TREES:
        for level in (10, 25, 40, 60):
            for node, r in tm.ranks_at(cls, key, level).items():
                tree, row, most, _ = tm.nodes()[cls][node]
                assert 1 <= r <= most and r <= level - 9 - 5 * row, (cls, key, level, node)
    # talents only add up
    assert tm.usual('WARLOCK', 'destro', 22)['scritb'] < tm.usual('WARLOCK', 'destro', 40)['scritb'] == 1
    assert tm.usual('HUNTER', 'dps', 20)['apint'] == 1 and 'apint' not in tm.usual('HUNTER', 'bm', 40)
    assert tm.usual('ROGUE', 'dps', 40)['ohx'] == 1 and 'ohx' not in tm.usual('ROGUE', 'sub', 60)


def test_talents_move_the_weights():
    """What the user asked for: the same level, another spec, other values."""
    conv = bb.Conv()
    ref = {'level': 40, 'plan': '2H', 'wDPS': 30, 'speed': 3.3, 'ohDPS': 0, 'rDPS': 25, 'rSpeed': 2.8}
    ref.update({k: 80 for k in ('STR', 'AGI', 'STA', 'INT', 'SPI')})
    ref.update({k: 0 for k in ('hit', 'spellhit', 'critRating', 'spellCritRating', 'dodgeRating', 'parryRating', 'block', 'def',
                               'AP', 'RAP', 'FAP', 'SPP', 'SPD', 'HEAL', 'MP5', 'ARMOR', 'BLOCKVAL', *bb.SCHOOLS)})
    by = {(c, k): (m, p) for c, k, _n, _r, m, p in bb.SPECS}

    def w(cls, key):
        m, p = by[cls, key]
        return bb.derive(cls, m, bb.with_talents(cls, key, p, 40), ref, conv)[0]
    assert w('HUNTER', 'dps')['INT'] > w('HUNTER', 'bm')['INT'] + 0.9, 'Careful Aim: a point of attack power per intellect'
    assert w('ROGUE', 'dps')['OHDPS'] == 2 * w('ROGUE', 'sub')['OHDPS'], 'the off hand hits in full'
    assert w('MAGE', 'frost')['SCRIT'] > 1.5 * bb.derive('MAGE', *(by['MAGE', 'frost']), ref, conv)[0]['SCRIT'], 'Ice Shards'
    cat, bear = w('DRUID', 'feral'), w('DRUID', 'bear')
    assert cat['DPS'] > 10 and bear['DPS'] > 0, 'the weapon counts in form'
    assert bb.armor_mult(by['DRUID', 'bear'][1], 39) == 2.8 and bb.armor_mult(by['DRUID', 'bear'][1], 40) == 4.6
