"""The timetables of the boats and zeppelins from the open sources (F-268 part C, D-201, D-200): reads the cache of
tools/open_sources.py, never the network.

    python3 tools/open_travel.py            # what the cache gives each route of tools/forever_transports.json

Source: Shortest Path Forever (GPL-3.0-or-later) Data/Routes.lua, ns.Routes[taxi path] = { kind, faction, period (ms),
stops = { { dock, arrive, depart } } } and ns.Docks (world coordinates). Its periods and stops are calculated (the
client's TaxiPathNode with the CMaNGOS transport model, stretched onto CMaNGOS classic-db periods), never measured
in Forever: they only fill a route that has no own measurement and no number in the hand list, and the addon shows
them as calculated ("~", "berechnet"). The phase is not in the data: Shortest Path Forever times each route from a
sighting in game too, so only the round ships and one departure seen (or a guild member's) completes it.

ForeverDB's TravelCommunity.lua (tcLinks, seconds one ship takes to come round) is itself made from Shortest Path
Forever (its header says so): no second piece of evidence, only a check that logs a period off by more than 2 s.

The path of each route (its frames: where the ship is when) ships as well (RT of MapData.lua, F-278): with it the
addon tells the phase from a ride, wherever the player walks on deck.

Which taxi path is which route of Amisia stands in the hand list (routes[].spf); the dock at either end is matched by
its world place (the client table UiMapAssignment turns it into a zone point, build_map.Client.on_zones): the stop
nearest to the hand list's dock a is side A.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import open_sources  # noqa: E402  (the cache and its sandboxed Lua reader, D-201)

ROUTES_FILE = 'Data/Routes.lua'
# the lines of its header the reader relies on; another wording: the format changed, the source is left out
ROUTES_FORMAT = ('[taxi path] = { kind, faction (absent when neutral), period (ms), stops = { { dock, arrive, depart } }',
                 '[dock] = { map = continent, x = world x (north), y = world y (west)')
DOCK_TOL = 300          # hundredths of a percent a stop may lie from the hand list's dock (3 % of the zone)
PER_MIN, PER_MAX = 600, 18000   # tenths, as build_map.py and the addon
TC_TOL = 2              # seconds ForeverDB's round may differ from Shortest Path Forever's before the log says so
# ForeverDB's tcLinks keys of Amisia's routes (for the check only)
TC_LINKS = {'OU': 'zeppelin-orgrimmar-undercity', 'OG': 'zeppelin-orgrimmar-gromgol',
            'UG': 'zeppelin-gromgol-undercity', 'RB': 'boat-bootybay-ratchet', 'MT': 'boat-menethil-theramore',
            'MA': 'boat-menethil-auberdine', 'AR': 'boat-auberdine-ruttheran'}


def log(*a):
    print(*a, file=sys.stderr)


def credit():
    """The header line of a generated file with Shortest Path Forever data (the contract test checks it, D-201)."""
    return (f'Timetables of the routes nobody measured yet, calculated, not measured: '
            f'{open_sources.SOURCES["spf"]["credit"]}; see LICENSES/THIRD-PARTY.md.')


def read_spf(cache=open_sources.CACHE):
    """{'docks': [...], 'routes': {path: {...}}, 'revision'} of Shortest Path Forever's Data/Routes.lua, or None
    (not downloaded, a file that does not run, a header the reader does not know: each with a line in the log)."""
    p = open_sources.path_of('spf', ROUTES_FILE, cache)
    if not p:
        log('Shortest Path Forever: not in the cache (python3 tools/build.py sources --only spf); no calculated timetables')
        return None
    with open(p, encoding='utf-8') as fh:
        head = fh.read(4096)
    if not all(line in head for line in ROUTES_FORMAT):
        log(f'Shortest Path Forever: {ROUTES_FILE} has a header this reader does not know; left out')
        return None
    try:
        ns = open_sources.read_lua(p)
    except open_sources.Failed as e:
        log(f'Shortest Path Forever: {e}; left out')
        return None
    docks, routes = ns.get('Docks'), ns.get('Routes')
    if not isinstance(docks, list) or not isinstance(routes, dict):
        log(f'Shortest Path Forever: {ROUTES_FILE} without ns.Docks and ns.Routes; left out')
        return None
    return {'docks': docks, 'routes': routes, 'revision': open_sources.revision('spf', cache)}


def _ms_tenths(v):
    return int(round(v / 100))


def round_of(route, stop_a, stop_b):
    """[period, depB, dwellA, dwellB] in tenths of a second of a Shortest Path Forever route between two of its
    stops (indices), or None when the numbers are not plausible."""
    try:
        per = float(route['period'])
        a, b = route['stops'][stop_a], route['stops'][stop_b]
        da, aa, db, ab = (float(a['depart']), float(a['arrive']), float(b['depart']), float(b['arrive']))
    except (KeyError, IndexError, TypeError, ValueError):
        return None
    if per <= 0:
        return None
    out = [_ms_tenths(per), _ms_tenths((db - da) % per), _ms_tenths((da - aa) % per), _ms_tenths((db - ab) % per)]
    if not PER_MIN <= out[0] <= PER_MAX or not all(0 < v < out[0] for v in out[1:]):
        return None
    if out[2] >= out[0] / 2 or out[3] >= out[0] / 2:
        return None
    return out


FRAMES_MAX = 300        # points of one route's path; more: the format changed


def track_of(route, stop_a):
    """[period, departure at A, then per point of the path: arrive, depart, continent, x, y, jump] of a Shortest Path
    Forever route (tenths of a second into its round, whole world yards: x north, y west; jump 1 where the next point
    is reached through a loading screen), stop_a the index of side A's stop; None when the path is not plausible."""
    try:
        per = float(route['period'])
        a0 = float(route['stops'][stop_a]['depart'])
        frames = list(route['frames'])
    except (KeyError, IndexError, TypeError, ValueError):
        return None
    if per <= 0 or not 2 <= len(frames) <= FRAMES_MAX or not 0 <= a0 <= per:
        return None
    out = [_ms_tenths(per), _ms_tenths(a0)]
    last = 0
    for f in frames:
        try:
            arr, dep, cont, x, y = float(f[0]), float(f[1]), int(f[2]), float(f[3]), float(f[4])
        except (IndexError, TypeError, ValueError):
            return None
        if not last <= arr <= dep <= per or cont < 0:
            return None
        last = dep
        out += [_ms_tenths(arr), _ms_tenths(dep), cont, int(round(x)), int(round(y)), 1 if len(f) > 5 and f[5] else 0]
    return out


def _dock_point(client, dock, ui_map):
    """The zone point (x, y in hundredths) of a Shortest Path Forever dock on the zone ui_map, or None."""
    try:
        cont, wx, wy = int(dock['map']), float(dock['x']), float(dock['y'])
    except (KeyError, TypeError, ValueError):
        return None
    for ui, x, y, _ in client.on_zones(cont, wx, wy):
        if ui == ui_map:
            return x, y
    return None


def _hand_dock(docks, src):
    for d in docks:
        if d.get('src') == src:
            return int(d['map']), int(round(float(d['x']) * 100)), int(round(float(d['y']) * 100))
    return None


def match(routes, docks, spf, client, tracks=None):
    """{route key: [period, depB, dwellA, dwellB]} of the hand list's routes with an spf taxi path whose two stops lie
    at the route's docks (the nearer one to dock a is side A); a route that does not match is logged and left out.
    tracks (a dict): gets each matched route's path (track_of)."""
    out = {}
    if not spf:
        return out
    if not getattr(client, 'rects', None):
        log('Shortest Path Forever: no client table UiMapAssignment to place its docks; no calculated timetables')
        return out
    for r in routes or []:
        key, path = r.get('key'), r.get('spf')
        if path is None:
            continue
        route = spf['routes'].get(path)
        if not isinstance(route, dict) or len(route.get('stops') or []) != 2:
            log(f'  {key}: Shortest Path Forever has no route {path} with two stops; left out')
            continue
        ends = [_hand_dock(docks, r.get('a')), _hand_dock(docks, r.get('b'))]
        if None in ends:
            log(f'  {key}: the hand list lacks a dock of the route; left out')
            continue
        dist = []   # dist[stop][end]
        for stop in route['stops']:
            try:
                dock = spf['docks'][int(stop['dock']) - 1]
            except (KeyError, IndexError, TypeError, ValueError):
                dock = None
            row = []
            for m, x, y in ends:
                p = _dock_point(client, dock, m) if dock else None
                row.append(((p[0] - x) ** 2 + (p[1] - y) ** 2) ** 0.5 if p else float('inf'))
            dist.append(row)
        if dist[0][0] + dist[1][1] <= dist[0][1] + dist[1][0]:
            ia, ib = 0, 1
        else:
            ia, ib = 1, 0
        if dist[ia][0] > DOCK_TOL or dist[ib][1] > DOCK_TOL:
            log(f'  {key}: Shortest Path Forever route {path} does not stop at the hand list\'s docks '
                f'({dist[ia][0]:.0f}, {dist[ib][1]:.0f} hundredths off); left out')
            continue
        vals = round_of(route, ia, ib)
        if not vals:
            log(f'  {key}: Shortest Path Forever route {path} has no plausible round; left out')
            continue
        out[key] = vals
        if tracks is not None:
            track = track_of(route, ia)
            if track:
                tracks[key] = track
            else:
                log(f'  {key}: Shortest Path Forever route {path} has no plausible path; the ride alone does not time it')
    return out


def check_foreverdb(calc, cache=open_sources.CACHE):
    """Logs where ForeverDB's tcLinks (made from an older Shortest Path Forever) differs by more than TC_TOL s;
    returns the keys that differ. Nothing of it ships."""
    try:
        data = open_sources.foreverdb_data('TravelCommunity.lua', cache)
    except open_sources.Failed as e:
        log(f'ForeverDB TravelCommunity.lua: {e}; not compared')
        return []
    links = (data or {}).get('tcLinks') or {}
    off = []
    for key, vals in sorted(calc.items()):
        sec = links.get(TC_LINKS.get(key))
        if isinstance(sec, (int, float)) and abs(sec - vals[0] / 10) > TC_TOL:
            off.append(key)
            log(f'  {key}: Shortest Path Forever {vals[0] / 10:.1f} s a round, ForeverDB {sec} s')
    return off


def calculated(routes, docks, client, cache=open_sources.CACHE, tracks=None):
    """The calculated rounds of the hand list's routes ({key: [period, depB, dwellA, dwellB]}, tenths), with the log;
    tracks (a dict) gets their paths (F-278)."""
    spf = read_spf(cache)
    calc = match(routes, docks, spf, client, tracks)
    if spf:
        check_foreverdb(calc, cache)
        log(f'Shortest Path Forever {(spf["revision"] or "")[:10]}: calculated rounds for '
            + (', '.join(f'{k} {v[0] / 10:.1f} s' for k, v in sorted(calc.items())) or 'no route'))
    return calc


def main(argv=None):
    import build_map
    import client_tables
    hand = build_map.load_transports()
    calc = calculated(build_map.load_routes(), hand['docks'], build_map.Client(client_tables.default_dir()))
    for key, (per, db, wa, wb) in sorted(calc.items()):
        print(f'{key}: period {per / 10:.1f} s, departure at B {db / 10:.1f} s after A, dwell A {wa / 10:.1f} s, '
              f'dwell B {wb / 10:.1f} s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
