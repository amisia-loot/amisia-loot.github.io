"""tools/forever_dungeon_keys.json and the fields build_dungeons.py adds from it and the client tables:
keys (the key and attunement items, every item id the client's own; their steps in form, every quest, NPC and
object in QuestieDB with its chain in order, every text key in Amisia_Dungeons/Gear/AccessText.lua; F-266,
D-199), enc (one encounter id per boss of order) and maps (the uiMap ids of the floors)."""
import json
import os
import re
import shutil
import sys

import pytest

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.dirname(HERE)
ROOT = os.path.dirname(TOOLS)
ADDON = os.path.join(ROOT, 'Amisia_Gear')   # the gear module holds the data (F-202)
sys.path.insert(0, TOOLS)
import att_data  # noqa: E402
import build_dungeons  # noqa: E402
import modules  # noqa: E402  (where each Data/* file stands, F-228)

KEYS = os.path.join(TOOLS, 'forever_dungeon_keys.json')
OUT = modules.data_file('DungeonData.lua')
WAGO = os.path.join(HERE, 'fixtures', 'wago')
USER_WAGO = os.path.expanduser('~/addons/_wago')


def doc():
    with open(KEYS, encoding='utf-8') as fh:
        return json.load(fh)


def facts():
    with open(build_dungeons.FACTS, encoding='utf-8') as fh:
        return json.load(fh)


def steps_of(item):
    return [st for f in ('steps', 'stepsA', 'stepsH') for st in item.get(f) or []]


def test_every_key_is_well_formed_and_names_its_source():
    d = doc()
    assert re.match(r'^\d{4}-\d{2}-\d{2}$', d['checked'])
    known = {e['key'] for e in facts()['dungeons']}
    assert d['dungeons'] and set(d['dungeons']) <= known, set(d['dungeons']) - known
    assert build_dungeons.check_keys(d['dungeons'], facts()) == []
    for key, items in d['dungeons'].items():
        assert items, key
        ids = [i['item'] for i in items]
        assert len(ids) == len(set(ids)), key
        for i in items:
            assert isinstance(i['item'], int) and i['item'] > 0 and i['name'], i
            assert i['src'] in d['sources'] and d['sources'][i['src']] and i.get('note'), i
            assert steps_of(i), f'{key} {i["name"]}: no step (F-266)'
            for st in steps_of(i):
                if st.get('src'):
                    assert st['src'] in d['sources'] or re.match(r'^ingame:\d{4}-\d{2}-\d{2}$', st['src']), st
    text = open(KEYS, encoding='utf-8').read()
    assert 'http' not in text and 'www.' not in text
    text.encode('latin-1')


def test_the_decided_keys():
    """The spec's keys (F-266, D-199): Scholomance per faction ten steps, the first one of three; Upper Blackrock
    Spire's seal required; Molten Core, Blackwing Lair, Hyjal and the Barrow Deeps without (no page, no source)."""
    d = doc()['dungeons']
    sk = d['scholo'][0]
    assert sk['item'] == 13704 and len(sk['stepsA']) == len(sk['stepsH']) == 10
    assert sk['stepsA'][0]['quest'] == [5066, 5090, 5091] and sk['stepsH'][0]['quest'] == [5093, 5094, 5095]
    assert sk['stepsA'][7] == {'kind': 'action', 'title': 'scholo.forgeT', 'desc': 'scholo.forge', 'object': 4004, 'item': 14645}
    assert d['ubrs'][0]['item'] == 12344 and d['ubrs'][0]['need'] == 'required'
    assert not {'mc', 'bwl', 'hyjal', 'barrow'} & set(d)
    altar = d['zf'][0]['steps'][1]
    assert not {'npc', 'object', 'map', 'inside'} & set(altar), 'the Altar of Zul: no place until measured in the game'
    for items in d.values():
        for i in items:
            if i['why'] == 'attune':
                assert i.get('one', False) is False


def test_every_key_item_is_in_the_client_item_table():
    path = att_data.wago_csv(USER_WAGO, 'ItemSparse')
    if not path:
        pytest.skip('no ItemSparse CSV in ~/addons/_wago')
    want = {i['item']: i['name'] for items in doc()['dungeons'].values() for i in items}
    steps = {st['item'] for items in doc()['dungeons'].values() for i in items for st in steps_of(i) if st.get('item')}
    names = {}
    for row in att_data.wago_rows('ItemSparse', USER_WAGO):
        iid = build_dungeons._int(row.get('ID'))
        if iid in want or iid in steps:
            names[iid] = row.get('Display_lang')
    # the client's ItemSparse lacks a few (the Seal of Ascension, 2026-12): then its Item table has the id
    items = {build_dungeons._int(r.get('ID')) for r in att_data.wago_rows('Item', USER_WAGO)}
    for iid, name in want.items():
        assert names.get(iid) == name or (iid not in names and iid in items), (iid, name, names.get(iid))
    for iid in steps:
        assert iid in names or iid in items, iid


def test_every_text_key_has_its_text():
    with open(os.path.join(ROOT, 'Amisia_Dungeons', 'Gear', 'AccessText.lua'), encoding='utf-8') as fh:
        have = set(re.findall(r'^\s*\["([a-z]+\.[A-Za-z0-9]+)"\] = L\[', fh.read(), re.M))
    want = set()
    for items in doc()['dungeons'].values():
        for i in items:
            want.add(i['opens'])
            for st in steps_of(i):
                want.add(st['desc'])
                if st.get('title'):
                    want.add(st['title'])
    assert want <= have, sorted(want - have)
    assert have <= want, f'texts no key uses: {sorted(have - want)}'


def test_the_steps_against_questiedb():
    pytest.importorskip('lupa.lua51')
    import questie_data
    keys = doc()['dungeons']
    q = questie_data.places(questie_data.QUESTIE_CACHE, *build_dungeons.key_ids(keys))
    if q is None:
        pytest.skip('no QuestieDB cache (python3 tools/build.py questie)')
    with open(build_dungeons.CLIENT, encoding='utf-8') as fh:
        access = json.load(fh).get('access')
    assert access, 'forever_dungeons_client.json has no access block: python3 tools/build.py data'
    # the chain, factions, NPCs and objects as QuestieDB has them; the cache the block came from
    assert build_dungeons.check_access(keys, access) == []
    fresh = build_dungeons.access_block(keys, q, {}, {})
    assert set(fresh['quests']) == set(access['quests']) and set(fresh['npcs']) <= set(access['npcs'])
    for qid, r in fresh['quests'].items():
        assert (r['name'], r['faction'], r['pre'], r['preGroup']) == tuple(
            access['quests'][qid][k] for k in ('name', 'faction', 'pre', 'preGroup')), qid


def test_enc_lines_up_with_order_and_maps_are_numbers():
    with open(build_dungeons.CLIENT, encoding='utf-8') as fh:
        client = json.load(fh)
    with_order = 0
    for k, v in client['dungeons'].items():
        if v.get('order'):
            with_order += 1
            if v.get('order_src') == 'achievement' and 'enc' not in v:
                continue   # a raid's achievement without an encounter id for every boss (F-249): no enc at all
            assert len(v.get('enc') or []) == len(v['order']), k
            assert all(isinstance(x, int) and x > 0 for x in v['enc']), k
            assert len(set(v['enc'])) == len(v['enc']), k
        assert all(isinstance(x, int) and x > 0 for x in v.get('maps', [])), k
    assert with_order >= 20
    assert client['dungeons']['onyxia']['enc'] == [1084]
    bad = dict(client)
    bad['dungeons'] = {'rfc': {'order': ['A', 'B'], 'enc': [1]}}
    with pytest.raises(ValueError):
        build_dungeons.merge({'dungeons': [{'key': 'rfc', 'name': 'Ragefire Chasm', 'kind': 'party'}]}, bad)


def test_the_floors_of_an_instance(tmp_path):
    for name in os.listdir(WAGO):
        shutil.copy(os.path.join(WAGO, name), tmp_path / name)
    (tmp_path / 'UiMapAssignment.1.60.1.10.csv').write_text(
        'ID,UiMapID,OrderIndex,MapID,AreaID\n'
        '5,1411,0,1,14\n'
        '7,302,1,4777,0\n'
        '6,301,0,4777,0\n'
        '8,301,2,4777,0\n'
        '9,303,1,4777,0\n', encoding='utf-8')
    assert build_dungeons.uimap_floors(str(tmp_path)) == {1: [1411], 4777: [301, 302, 303]}, \
        'every uiMap once, by its first OrderIndex, then the row ID'
    c = build_dungeons.client_facts({'dungeons': [{'key': 'halls', 'name': 'Test Halls', 'kind': 'party'},
                                                  {'key': 'wing', 'name': 'Test Wing', 'kind': 'party'}]}, [str(tmp_path)])
    assert c['tables']['UiMapAssignment'] == 'UiMapAssignment.1.60.1.10.csv'
    assert c['dungeons']['halls']['maps'] == [301, 302, 303] and 'maps' not in c['dungeons']['wing'], 'none without floors'
    text = build_dungeons.render({'checked': 'x', 'dungeons': [{'key': 'halls', 'name': 'Test Halls', 'kind': 'party'}]}, c,
                                 {'halls': [{'item': 7, 'name': 'Test Key', 'need': 'required', 'why': 'door', 'opens': 'x.door',
                                             'steps': [{'kind': 'action', 'title': 'x.t', 'desc': 'x.d', 'item': 7}],
                                             'src': 's', 'note': 'n'},
                                            {'item': 8, 'name': 'Test Seal', 'need': 'optional', 'why': 'attune', 'opens': 'x.seal',
                                             'stepsA': [{'kind': 'quest', 'quest': 1, 'desc': 'x.a'}],
                                             'stepsH': [{'kind': 'quest', 'quest': 3, 'desc': 'x.h'}], 'src': 's', 'note': 'n'}]})
    assert ('enc = { 10, 11, 12 }, maps = { 301, 302, 303 }, keys = { { item = 7, need = "required", why = "door", '
            'opens = "x.door", one = true, steps = { { k = "a", t = "x.t", i = 7, d = "x.d" } } }, '
            '{ item = 8, need = "optional", why = "attune", opens = "x.seal", one = false, stepsA = { { k = "q", q = 1, '
            'd = "x.a" } }, stepsH = { { k = "q", q = 3, d = "x.h" } } } } },') in text
    assert 'Test Key' not in text and 'note' not in text and 'src' not in text, 'names and notes stay in the JSON'


def test_the_generated_file_carries_the_keys():
    lupa = pytest.importorskip('lupa.lua51')
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    ns = lua.eval('{}')
    with open(OUT, encoding='utf-8') as fh:
        lua.eval('function(s) return assert(loadstring(s)) end')(fh.read())('Amisia', ns)
    lst = ns.DUNGEON_FACTS.list
    by = {lst[i].key: lst[i] for i in range(1, len(lst) + 1)}
    keys = doc()['dungeons']
    for k, e in by.items():
        if e.order is not None and (e.enc is not None or k != 'hyjal'):   # Hyjal Summit: no enc yet (F-249)
            assert e.enc is not None and len(e.enc) == len(e.order), k
        if e.maps is not None:
            assert all(isinstance(e.maps[i], int) for i in range(1, len(e.maps) + 1)), k
        if k in keys:
            assert len(e['keys']) == len(keys[k]) and e['keys'][1].item == keys[k][0]['item'], k
        else:
            assert e['keys'] is None, k
    ony = by['onyxia']['keys'][1]
    assert ony.item == 16309 and ony.need == 'required' and ony.why == 'attune' and ony.one is False and ony.opens == 'ony.lair'
    assert ony.stepsA[len(ony.stepsA)].q == 6502 and ony.stepsH[len(ony.stepsH)].q == 6602
    sk = by['scholo']['keys'][1]
    assert sk.one is True and sk.stepsA[1].alt[1].q == 5066 and sk.stepsA[8].k == 'a' and sk.stepsA[8].i == 14645
