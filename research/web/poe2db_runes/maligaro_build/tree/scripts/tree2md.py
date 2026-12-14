import json, re, sys, collections
src, url, out, lang = sys.argv[1:5]
d = json.load(open(src, encoding='utf-8'))
def clean(s):
    s = re.sub(r'\[([^\]|]*)\|([^\]]*)\]', r'\2', s)
    s = re.sub(r'\[([^\]]*)\]', r'\1', s)
    return s.replace('\r', '').replace('\n', ' ')
def typ(v):
    if v.get('isKeystone'): return 'keystone'
    if v.get('isNotable'): return 'notable'
    if v.get('isMastery'): return 'mastery'
    if v.get('isJewelSocket'): return 'jewel'
    if v.get('isAscendancyStart'): return 'ascstart'
    return 'small'
order = ['keystone', 'notable', 'small', 'jewel', 'mastery', 'ascstart']
rows = collections.defaultdict(list)
for k, v in d['nodes'].items():
    if not isinstance(v, dict) or 'name' not in v: continue
    t = typ(v); asc = v.get('ascendancyName') or v.get('ascendancyId') or ''
    area = ('ascendancy:' + asc) if asc else 'main'
    stats = ' / '.join(clean(s) for s in v.get('stats', []))
    extra = ''
    if v.get('recipe'): extra += ' :: anoint: ' + ', '.join(map(str, v['recipe']))
    if v.get('isGenericAttribute'): extra += ' :: generic-attribute'
    if v.get('unlockConstraint'): extra += ' :: unlockConstraint'
    rows[(t, area == 'main')].append('[%s|%s] %s (skill %s) :: %s%s' % (t, area, clean(v['name']), v.get('skill', k), stats, extra))
L = ['# Source: %s (fetched 2026-12-14) - PoE2' % url, '',
     'Extracted from poe2db passive-skill-tree 1.0 data JSON (used by https://poe2db.tw/%s/passive-skill-tree/). One node per line: [type|area] Name (skill id) :: stats joined with " / " :: anoint recipe. Stat text keeps the visible text of [Keyword|Text] markup.' % lang, '']
for t in order:
    for main in (True, False):
        r = rows.get((t, main))
        if not r: continue
        L.append('## %s - %s (%d)' % (t, 'main tree' if main else 'ascendancy', len(r))); L.append('')
        L += sorted(r); L.append('')
# small passive summary
c = collections.Counter()
for k, v in d['nodes'].items():
    if isinstance(v, dict) and 'name' in v and typ(v) == 'small' and not v.get('ascendancyName'):
        c[(clean(v['name']), ' / '.join(clean(s) for s in v.get('stats', [])))] += 1
L.append('## small passives (main tree) - distinct name+stat combinations (%d), with node count' % len(c)); L.append('')
for (n, s), cnt in sorted(c.items()):
    L.append('x%d %s :: %s' % (cnt, n, s))
open(out, 'w', encoding='utf-8').write('\n'.join(L) + '\n')
