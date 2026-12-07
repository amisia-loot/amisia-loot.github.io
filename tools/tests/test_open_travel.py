"""tools/open_travel.py (F-268 part C, D-201): the calculated rounds of Shortest Path Forever for Amisia's routes, read
from a hand-made cache (tools/tests/fixtures/open_travel), never the network; the docks matched by their world place;
a header it does not know or a missing source leaves the source out; ForeverDB's copy only compared."""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import open_sources  # noqa: E402
import open_travel  # noqa: E402
import build_map  # noqa: E402

CACHE = os.path.join(HERE, 'fixtures', 'open_travel')


class Zones:
    """A client stand-in: each world point of PLACES lies on one zone at a fixed point."""
    PLACES = {(1, -1005.6, -3841.6): (1413, 6390, 3840),     # Ratchet, 20 hundredths from the hand list's dock
              (0, -14277.7, 582.9): (1434, 2600, 7300),       # Booty Bay
              (0, -3709.5, -575.1): (1437, 460, 5710)}        # Menethil

    rects = [1]

    def on_zones(self, cont, wx, wy):
        p = self.PLACES.get((cont, wx, wy))
        return [p + (0.3,)] if p else []


DOCKS = [{'map': 1413, 'x': 63.7, 'y': 38.6, 'src': 'ratchet'},
         {'map': 1434, 'x': 25.9, 'y': 73.1, 'src': 'booty'},
         {'map': 1437, 'x': 4.6, 'y': 57.1, 'src': 'menethil'}]


def route(key, a, b, spf):
    return {'key': key, 'a': a, 'b': b, 'spf': spf, 'period': None, 'depB': None, 'dwellA': None, 'dwellB': None}


def test_the_rounds_of_the_routes():
    spf = open_travel.read_spf(CACHE)
    assert spf and spf['revision'].startswith('828e9d6d0e') and len(spf['docks']) == 3
    assert set(spf['routes']) == {241, 303, 11167}
    calc = open_travel.match([route('RB', 'ratchet', 'booty', 241)], DOCKS, spf, Zones())
    # Ratchet (stop 1) departs at 126887 ms, Booty Bay (stop 2) at 293768 ms of a 350818 ms round, each 60 s docked
    assert calc == {'RB': [3508, 1669, 600, 600]}, calc
    # the same route the other way round: the stop nearer to a is side A
    calc = open_travel.match([route('BR', 'booty', 'ratchet', 241)], DOCKS, spf, Zones())
    assert calc == {'BR': [3508, 3508 - 1669, 600, 600]}, calc
    # a stop whose depart lies before its arrive (over the loop's start) still gives its dwell
    assert open_travel.round_of(spf['routes'][303], 0, 1) == [3170, 1201, 600, 600]


def test_what_does_not_match_stays_out(capsys):
    spf = open_travel.read_spf(CACHE)
    routes = [route('XX', 'ratchet', 'menethil', 241),      # Booty Bay is not Menethil
              route('TT', 'ratchet', 'booty', 11167),       # three stops
              route('NN', 'ratchet', 'booty', 9999),        # no such path
              route('NO', 'ratchet', 'booty', None)]        # no mapping in the hand list
    assert open_travel.match(routes, DOCKS, spf, Zones()) == {}
    err = capsys.readouterr().err
    assert 'XX: Shortest Path Forever route 241 does not stop' in err and 'TT:' in err and 'NN:' in err and 'NO' not in err
    # without the client table that places the docks: nothing, said in the log
    class NoTables:
        rects = []
    assert open_travel.match([route('RB', 'ratchet', 'booty', 241)], DOCKS, spf, NoTables()) == {}
    assert 'UiMapAssignment' in capsys.readouterr().err
    # implausible numbers: none
    assert open_travel.round_of({'period': 10000, 'stops': [{'arrive': 0, 'depart': 1}, {'arrive': 2, 'depart': 3}]}, 0, 1) is None
    assert open_travel.round_of({'period': 'x', 'stops': []}, 0, 1) is None


def test_a_missing_or_changed_source_is_left_out(tmp_path, capsys):
    assert open_travel.read_spf(str(tmp_path)) is None
    assert 'not in the cache' in capsys.readouterr().err
    shutil.copytree(os.path.join(CACHE, 'spf'), tmp_path / 'spf')
    p = tmp_path / 'spf' / 'Data' / 'Routes.lua'
    p.write_text(p.read_text(encoding='utf-8').replace('period (ms)', 'period (s)'), encoding='utf-8')
    assert open_travel.read_spf(str(tmp_path)) is None
    assert 'header this reader does not know' in capsys.readouterr().err
    p.write_text(p.read_text(encoding='utf-8').replace('period (s)', 'period (ms)') + '\nerror("boom")\n', encoding='utf-8')
    assert open_travel.read_spf(str(tmp_path)) is None
    assert 'left out' in capsys.readouterr().err
    assert open_travel.calculated([route('RB', 'ratchet', 'booty', 241)], DOCKS, Zones(), str(tmp_path / 'none')) == {}


def test_foreverdb_is_only_compared(capsys):
    off = open_travel.check_foreverdb({'RB': [3508, 1669, 600, 600], 'MT': [3293, 1637, 600, 600]}, CACHE)
    assert off == ['MT'], 'ForeverDB 320 s against 329.3 s'
    assert 'MT: Shortest Path Forever 329.3 s a round, ForeverDB 320 s' in capsys.readouterr().err


def test_the_credit_names_the_licence():
    c = open_travel.credit()
    assert 'Shortest Path Forever' in c and 'GPL-3.0-or-later' in c and 'LICENSES/THIRD-PARTY.md' in c
    assert open_sources.SOURCES['spf']['credit'] in c


def test_the_hand_list_maps_every_route_to_a_path():
    routes = build_map.load_routes()
    assert {r['key']: r.get('spf') for r in routes} == {'OU': 302, 'OG': 285, 'UG': 301, 'RB': 241, 'MT': 292,
                                                         'MA': 295, 'AR': 293}
    assert set(open_travel.TC_LINKS) == {r['key'] for r in routes}


def test_the_path_of_a_route():
    """F-278: the frames of a route as RT (tenths into its round, whole yards, the jump flag), side A's departure
    second; frames that are not plausible give none."""
    r = {'period': 303463, 'stops': [{'dock': 3, 'arrive': 38573, 'depart': 98603},
                                     {'dock': 4, 'arrive': 203559, 'depart': 263589}],
         'frames': [[0, 0, 0, -12465.8, 931.3], [38573, 98603, 0, -12464.0, 231.6],
                    [147466, 147466, 0, -12612.8, 904.5, 1], [147466, 147466, 1, 1132.9, -5400.9],
                    [203559, 263589, 1, 1360.9, -4631.3]]}
    t = open_travel.track_of(r, 1)
    assert t[:2] == [3035, 2636], t[:2]
    assert t[2:8] == [0, 0, 0, -12466, 931, 0] and t[14:20] == [1475, 1475, 0, -12613, 904, 1], t
    assert len(t) == 2 + 6 * 5
    assert open_travel.track_of(r, 0)[1] == 986
    bad = dict(r, frames=[[0, 0, 0, 1, 1], [5, 3, 0, 2, 2]])          # depart before arrive
    assert open_travel.track_of(bad, 0) is None
    assert open_travel.track_of(dict(r, frames=[[0, 0, 0, 1, 1]]), 0) is None
    assert open_travel.track_of(dict(r, frames=[[0, 0, 0, 'x', 1], [1, 1, 0, 2, 2]]), 0) is None
    assert open_travel.track_of({'period': 1}, 0) is None


def test_match_hands_on_the_paths(capsys):
    spf = open_travel.read_spf(CACHE)
    tracks = {}
    calc = open_travel.match([route('RB', 'ratchet', 'booty', 241)], DOCKS, spf, Zones(), tracks)
    assert calc == {'RB': [3508, 1669, 600, 600]}
    assert tracks == {}, 'the fixture has one frame only: no path'
    assert 'no plausible path' in capsys.readouterr().err
    spf['routes'][241]['frames'] = [[0, 0, 1, -1969.4, -4933.0], [66861, 126887, 1, -1005.6, -3841.6]]
    calc = open_travel.match([route('RB', 'ratchet', 'booty', 241)], DOCKS, spf, Zones(), tracks)
    assert tracks['RB'][:2] == [3508, 1269] and len(tracks['RB']) == 14
