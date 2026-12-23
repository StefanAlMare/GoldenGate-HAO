"""swiftwalk_remap.py TABLE.inc OLD-CACHE NEW-CACHE OUT.json: the nominal Swift types each SWIFTWALK_TYPES row of
TABLE.inc is built from (the qualified names in its comment, generic arguments included), found by qualified name in
the table's SWIFTWALK_LIBRARIES images of the old and of the new x86_64 cache. Writes remap rows in fields.py's input
format (one per distinct type) and, per table row, the types it depends on and what could not be found.

Imported C types (__C.*) have no Swift field records and are left to the declaration of the type that holds them."""
import json, re, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0]); import swift_types as S

table, old_p, new_p, out_p = sys.argv[1:5]
text = open(table).read()
libs = re.findall(r'\{"(/[^"]+)",\s*"([0-9A-F]{32})"\}', text.split('#if defined(SWIFTWALK_LIBRARIES)', 1)[1].split('#endif', 1)[0])
types_sec = text.split('#if defined(SWIFTWALK_TYPES)', 1)[1].split('#endif', 1)[0]
rows = re.findall(r'^\s*\{"([^"]+)",.*?\},?\s*/\*\s*(.*?)\s*\*/\s*$', types_sec, re.M)
old, new = S.load(old_p), S.load(new_p)


def index(v):
    out = {}
    for path, _ in libs:
        for off, (kind, name) in S.types(v, path)[1].items():
            if kind in ('struct', 'enum', 'class'): out.setdefault(name, []).append((path, off, kind))
    return out


oi, ni = index(old), index(new)
uu = {}
for v, tag in ((old, 'old'), (new, 'new')):
    c = S.CACHE[v.path]
    for path, _ in libs:
        im = c.image(path); uu[(tag, path)] = im.uuid.lower() if im is not None and im.uuid else None
NAME = re.compile(r'(?<![\w.])((?:[A-Za-z_]\w*)(?:\.(?:[A-Za-z_]\w*|\(private\)))+)')
remap, per_row, n = {}, {}, 0
for key, comment in rows:
    head = comment.split(';')[0]
    names = sorted({m for m in NAME.findall(head) if not m.startswith('__C.')})
    deps, missing = [], []
    for nm in names:
        o, w = oi.get(nm, []), ni.get(nm, [])
        if len(o) == 1 and len(w) == 1 and o[0][0] == w[0][0] and o[0][2] == w[0][2]:
            if nm not in remap:
                remap[nm] = str(n); n += 1
            deps.append(nm)
        else:
            missing.append('%s (old %d, new %d)' % (nm, len(o), len(w)))
    per_row[key] = dict(comment=head, deps=deps, missing=missing)
out_rows = {}
for nm, i in remap.items():
    (po, oo, k), = oi[nm]; (pn, on, _), = ni[nm]
    out_rows[i] = dict(old_uuid=uu[('old', po)], old_offset=oo, comment=nm, path=po, kind=k, name=nm,
                       new_uuid=uu[('new', pn)], new_offset=on)
json.dump(dict(stats=dict(rows=len(rows), types=len(remap), rows_with_missing=sum(1 for r in per_row.values() if r['missing'])),
               rows=out_rows, per_row=per_row), open(out_p, 'x'), indent=1)
print('rows', len(rows), 'types', len(remap), 'rows with an unresolved name', sum(1 for r in per_row.values() if r['missing']))
