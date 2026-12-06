"""Builds Amisia_Dungeons/Data/DungeonMaps.lua (F-270, D-202): the maps of the dungeons whose floors the Forever client
has no uiMap art for, from the ForeverDB addon data in the cache tools/open_sources.py fills (D-201). Never asks the
network; `python3 tools/build.py data` runs it after the dungeon facts.

    python3 tools/build_dungeonmaps.py [--cache DIR] [--out FILE]

Read (ForeverDB, GPL-3.0 with its 7(b) credit; Data/<name>, else the copy in the addon zip addon/Data/<name>):

  DungeonMaps.lua  [instance map id] = { floors = { { n, w, h, s, x, y, z, t = "fdid:x:y:w:h:q ..." } },
                   boss = "order:floor:x:y ...", ent = "floor:x:y", why }. The tiles are the Forever client's own
                   minimap textures (file data ids) placed in floor pixels, q quarter turns; the boss and entrance spots
                   are Classic data (CMaNGOS classic-db, GPL-3.0), in percent of their floor.
  Dungeons.lua     [instance map id].boss = "order:encounter id:name|...": which boss a spot's order is.

Written per instance a dungeon fact (Amisia/Data/DungeonData.lua, `inst`) points at and that has at least one floor
with tiles: the floors (name, size, tiles; a floor without tiles stays, with "" as its tiles, so the floor count is
right), the boss spots (floor, x, y and, where the encounter id of ForeverDB's order is one of a fact's `enc` of that
instance, the fact's key and the boss's place in its `order`; otherwise unnamed) and the entrance. A ForeverDB file
missing, without its credit line or with another legend leaves the written file as it is (a note in the log).
"""
import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import lua_data  # noqa: E402
import modules  # noqa: E402  (where each Data/* file stands, F-228)
import open_sources  # noqa: E402  (the cache and its sandboxed Lua reader, D-201)

OUT = modules.data_file('DungeonMaps.lua')
FACTS = modules.data_file('DungeonData.lua')
CACHE = open_sources.CACHE
# the legends this builder knows; another one leaves the file out (a changed format never breaks the build)
MAPS_LEGEND = '-- [map] = { floors = { { n, w, h, s, x, y, t = "fdid:x:y:w:h:q ..."'
DUNGEONS_LEGEND = '-- WoW Forever\'s dungeons and raids for the ForeverDB.net Companion\'s dungeon helper'
TILE = re.compile(r'^(\d+):(-?\d+):(-?\d+):(\d+):(\d+):([0-3])$')
SPOT = re.compile(r'^(\d+):(\d+):(-?[\d.]+):(-?[\d.]+)$')
ENTRANCE = re.compile(r'^(\d+):(-?[\d.]+):(-?[\d.]+)$')
PART = re.compile(r'^Part \d+(?::\s*(.*))?$')


def log(*a):
    print(*a, file=sys.stderr)


def _path(name, cache):
    """The cached ForeverDB data file: the current download Data/<name>, else the addon zip's copy."""
    return (open_sources.path_of('foreverdb', 'Data/' + name, cache)
            or open_sources.path_of('foreverdb', 'addon/Data/' + name, cache))


def _read(name, legend, cache):
    """(ForeverDB's <name> as Python, its credit line) when it is there with the known legend and its credit; else
    (None, None) with a note."""
    path = _path(name, cache)
    if not path:
        log(f'build_dungeonmaps: no ForeverDB {name} in the cache (python3 tools/build.py sources)')
        return None, None
    with open(path, encoding='utf-8') as fh:
        head = fh.read(4096)
    if legend not in head:
        log(f'build_dungeonmaps: ForeverDB {name} has another legend than "{legend[:60]}...": left out')
        return None, None
    credit = open_sources.credit_line(path)
    if not credit:
        log(f'build_dungeonmaps: ForeverDB {name} lacks its credit line: left out')
        return None, None
    try:
        return open_sources.read_lua(path), credit
    except Exception as e:   # a file the sandbox refuses is no data, not a broken build
        log(f'build_dungeonmaps: ForeverDB {name}: {e}: left out')
        return None, None


def _num(v):
    f = float(v)
    return int(f) if f == int(f) else round(f, 2)


def tiles(text):
    """The tiles of a floor's t string: [(fdid, x, y, w, h, q)]; a token in another shape is left out."""
    out = []
    for tok in (text or '').split():
        m = TILE.match(tok)
        if m:
            out.append(tuple(int(g) for g in m.groups()))
        else:
            log(f'build_dungeonmaps: a tile "{tok}" in another shape: left out')
    return out


def floor_name(n):
    """The floor's name without ForeverDB's "Part n:" (the page says "Ebene n von m") and without its "Map" and bare
    "Part n": the bosses it names, or ""."""
    n = (n or '').strip()
    if n == 'Map':
        return ''
    m = PART.match(n)
    return (m.group(1) or '').strip() if m else n


def boss_orders(dungeon):
    """ForeverDB's bosses of one instance: {order: (encounter id, name)}."""
    out = {}
    for part in ((dungeon or {}).get('boss') or '').split('|'):
        bits = part.split(':', 2)
        if len(bits) == 3 and bits[0].isdigit() and bits[1].isdigit():
            out[int(bits[0])] = (int(bits[1]), bits[2])
    return out


def _key(s):
    return re.sub(r'[^a-z0-9]', '', (s or '').lower())


def boss_of(enc, name, facts):
    """(fact key, place in its order) of the boss with encounter id enc among the facts of one instance; None when no
    fact has it. A name that differs from the fact's is logged (the encounter id decides)."""
    for f in facts:
        encs = list(f.get('enc') or [])
        if enc in encs:
            i = encs.index(enc)
            order = list(f.get('order') or [])
            if i < len(order) and _key(order[i]) != _key(name):
                log(f'build_dungeonmaps: encounter {enc} is "{order[i]}" in {f["key"]}, "{name}" in ForeverDB')
            return f['key'], i + 1
    return None


def build(maps, dungeons, facts):
    """{instance: {'floors': [(name, w, h, [tiles])], 'boss': [(floor, x, y, key|None, n|None)], 'ent': (f, x, y)}} for
    the instances of the facts with at least one tiled floor; and the notes (instance -> why it has no map)."""
    by_inst = {}
    for f in facts:
        if f.get('inst'):
            by_inst.setdefault(int(f['inst']), []).append(f)
    out, why = {}, {}
    for inst in sorted(by_inst):
        r = maps.get(inst)
        keys = ', '.join(f['key'] for f in by_inst[inst])
        if not isinstance(r, dict) or not r.get('floors'):
            reason = r.get('why') if isinstance(r, dict) else None
            why[inst] = f'{keys}: ' + (reason or 'not in ForeverDB\'s maps')
            continue
        floors = [(floor_name(fl.get('n')), int(fl.get('w') or 1), int(fl.get('h') or 1), tiles(fl.get('t')))
                  for fl in r['floors']]
        if not any(t for _, _, _, t in floors):
            why[inst] = f'{keys}: no floor with tiles in the ForeverDB maps'
            continue
        orders = boss_orders(dungeons.get(inst))
        spots = []
        for tok in (r.get('boss') or '').split():
            m = SPOT.match(tok)
            if not m:
                continue
            o, fl, x, y = int(m.group(1)), int(m.group(2)), _num(m.group(3)), _num(m.group(4))
            if not 1 <= fl <= len(floors):
                continue
            who = orders.get(o)
            hit = boss_of(who[0], who[1], by_inst[inst]) if who else None
            spots.append((fl, x, y) + (hit if hit else (None, None)))
        ent = None
        m = ENTRANCE.match((r.get('ent') or '').strip())
        if m and 1 <= int(m.group(1)) <= len(floors):
            ent = (int(m.group(1)), _num(m.group(2)), _num(m.group(3)))
        out[inst] = {'floors': floors, 'boss': spots, 'ent': ent}
    return out, why


def _s(v):
    return '"' + str(v).replace('\\', '\\\\').replace('"', '\\"') + '"'


def render(data, credit):
    L = [
        '-- GENERATED by tools/build_dungeonmaps.py from the ForeverDB addon data Data/DungeonMaps.lua and Data/Dungeons.lua',
        '-- and the dungeon facts (DungeonData.lua). Do not edit; rebuild instead.',
        credit,
        '-- Sources: ForeverDB addon data (GPL-3.0 with the credit above; see LICENSES/THIRD-PARTY.md). The map art is the WoW',
        '-- Forever client\'s own minimap textures (file data ids, no picture is copied); the boss and entrance spots are',
        '-- Classic data ForeverDB derived from CMaNGOS classic-db (GPL-3.0), until spots seen in Forever exist.',
        '-- [instance map id] = { f = floors { { name (the bosses ForeverDB names on it, ""), w, h (floor pixels),',
        '--   "fdid:x:y:w:h:q ..." (the client\'s tiles in floor pixels, q quarter turns clockwise; "" none) } },',
        '--   b = boss spots { { floor, x, y (percent of the floor), dungeon key, place in its order (both nil: unnamed) } },',
        '--   e = the entrance { floor, x, y } }',
        'local _, ns = ...',
        '',
        'ns.DUNGEON_MAPS = {',
    ]
    for inst in sorted(data):
        d = data[inst]
        L.append('    [%d] = {' % inst)
        L.append('        f = {')
        for name, w, h, ts in d['floors']:
            t = ' '.join('%d:%d:%d:%d:%d:%d' % tt for tt in ts)
            L.append('            { %s, %d, %d, %s },' % (_s(name), w, h, _s(t)))
        L.append('        },')
        if d['boss']:
            parts = []
            for fl, x, y, key, n in d['boss']:
                parts.append('{ %d, %s, %s%s }' % (fl, x, y, (', %s, %d' % (_s(key), n)) if key else ''))
            L.append('        b = { %s },' % ', '.join(parts))
        if d['ent']:
            L.append('        e = { %d, %s, %s },' % d['ent'])
        L.append('    },')
    L += ['}', '']
    return lua_data.lazy('\n'.join(L), 'DUNGEON_MAPS', len(data))


def load_facts(path=FACTS):
    with open(path, encoding='utf-8') as fh:
        ns = lua_data.load(fh.read(), 'DungeonData.lua')
    return [open_sources.to_py(e) for e in ns.DUNGEON_FACTS.list.values()]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--cache', default=CACHE, help=f'the cache folder (default {CACHE})')
    ap.add_argument('--out', default=OUT)
    args = ap.parse_args(argv)
    maps, credit = _read('DungeonMaps.lua', MAPS_LEGEND, args.cache)
    dungeons, _ = _read('Dungeons.lua', DUNGEONS_LEGEND, args.cache)
    if maps is None or dungeons is None:
        log('build_dungeonmaps: without the ForeverDB files the written file stays as it is')
        return 0
    data, why = build(maps.get('dungeonMaps') or {}, dungeons.get('dungeons') or {}, load_facts())
    text = render(data, credit)
    old = None
    if os.path.exists(args.out):
        with open(args.out, encoding='utf-8') as fh:
            old = fh.read()
    floors = sum(len(d['floors']) for d in data.values())
    tiled = sum(1 for d in data.values() for f in d['floors'] if f[3])
    named = sum(1 for d in data.values() for b in d['boss'] if b[3])
    spots = sum(len(d['boss']) for d in data.values())
    print(f'build_dungeonmaps: {len(data)} instances, {floors} floors ({tiled} with tiles), {spots} boss spots '
          f'({named} named)')
    for inst in sorted(why):
        print(f'  no map for {inst}: {why[inst]}')
    if old == text:
        print('DungeonMaps.lua is current')
        return 0
    with open(args.out, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(text)
    print('wrote ' + os.path.relpath(args.out, ROOT))
    return 0


if __name__ == '__main__':
    sys.exit(main())
