"""remap.py TABLE.inc OLD-CACHE NEW-CACHE OUT.json: each row's type (by its image UUID and descriptor offset) named
in the old cache, checked against the row's comment, and found again by image install name and qualified name in the
new cache. Writes {row index: {old, name, new uuid, new offset | reason}}."""
import json, re, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0]); import swift_types as S

ROW = re.compile(r'^\s*\{"([0-9a-f]{32})",\s*(0x[0-9a-f]+)(.*?)\},?\s*/\*\s*(.*?)\s*\*/\s*$')
FROZEN = re.compile(r'^\s*\{"([0-9a-f]{32})",\s*(0x[0-9a-f]+),\s*"([^"]*)"\}')


def uuids(v):
    c = S.CACHE[v.path]; out = {}
    for p, _ in c.paths:
        im = c.image(p)
        if im is not None and im.uuid: out[im.uuid.lower()] = p
    return out


table, old_p, new_p, out_p = sys.argv[1:5]
old, new = S.load(old_p), S.load(new_p)
ou, nu = uuids(old), uuids(new)
npath = {p: u for u, p in nu.items()}
memo = {}
def typ(v, path):
    k = (v.path, path)
    if k not in memo: memo[k] = S.types(v, path)[1]
    return memo[k]
def parse(l):
    m = ROW.match(l)
    if m: return m.groups()
    m = FROZEN.match(l)
    if m: return m.group(1), m.group(2), '', m.group(3)
rows, res = [l for l in open(table) if parse(l)], {}
stats = dict(rows=0, named_ok=0, name_mismatch=0, image_gone=0, found=0, missing=0, ambiguous=0)
for i, l in enumerate(rows):
    u, off, rest, comment = parse(l); off = int(off, 16); stats['rows'] += 1
    path = ou.get(u); r = dict(old_uuid=u, old_offset=off, comment=comment, path=path)
    name = typ(old, path).get(off, (None, None)) if path else (None, None)
    r['kind'], r['name'] = name
    want = comment.split(';')[0].strip()
    if r['name'] != want:
        stats['name_mismatch'] += 1; r['reason'] = 'old name %r is not the comment %r' % (r['name'], want); res[i] = r; continue
    stats['named_ok'] += 1
    if path not in npath:
        stats['image_gone'] += 1; r['reason'] = 'image not in the new cache'; res[i] = r; continue
    hits = [o for o, (k, n) in typ(new, path).items() if n == r['name'] and k == r['kind']]
    if len(hits) == 1:
        stats['found'] += 1; r['new_uuid'], r['new_offset'] = npath[path], hits[0]
    elif not hits:
        stats['missing'] += 1; r['reason'] = 'no such type in the new image'
    else:
        stats['ambiguous'] += 1; r['reason'] = '%d types of that name' % len(hits)
    res[i] = r
json.dump(dict(stats=stats, rows=res), open(out_p, 'x'), indent=1)
print(table.rsplit('/', 1)[-1], stats)
