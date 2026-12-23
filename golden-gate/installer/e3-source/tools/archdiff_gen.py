"""archdiff_gen.py FIELDS-X86.json FIELDS-ARM.json MPENUM-X86.json MPENUM-ARM.json [TABLE.inc]: the archdiff rows
(native structs and enums whose value representation differs from the arm64e type of the same image and name):
's' fields or cases added or removed (by name; a field whose type alone differs is not a row: the
runtime walks the guest type's fields and finds a listed type such as Swift.Float16 there), or case indices differ, 't' arm64 only adds trailing cases, 'p' a multi-payload enum with an extra
tag byte on x86_64 (record without spare bits) and spare bits on arm64. With TABLE, compares and prints the rows."""
import json, re, sys
fx, fa, mx, ma = (json.load(open(p))['images'] for p in sys.argv[1:5])
def mrec(d):
    out = {}
    for path, im in d.items():
        for r in im['records']:
            out[(path, r.get('name'))] = r
    return out
MX, MA = mrec(mx), mrec(ma)
rows, unread = [], 0
for path, im in fx.items():
    if path not in fa: continue
    arm = {}
    for off, (k, n, P, E, recs) in fa[path]['types'].items():
        arm.setdefault((k, n), []).append((P, E, recs))
    for off, (k, n, P, E, recs) in im['types'].items():
        same = arm.get((k, n), [])
        if len(same) != 1 or not n: continue
        aP, aE, arecs = same[0]
        if any(r.startswith('unreadable') for r in recs + arecs): unread += 1; continue
        change = None
        names = lambda rs: [r.split('|', 2)[1] for r in rs]
        if names(recs) != names(arecs) or (P, E) != (aP, aE):      # fields or cases added or removed by architecture
            if k == 18 and len(arecs) > len(recs) and names(arecs)[:len(recs)] == names(recs) and (aP == P or E == 0): change = 't'
            else: change = 's'
        elif k == 18 and P > 1:
            x, a = MX.get((path, n)), MA.get((path, n))
            if x and a and 'mask' not in x and 'mask' in a: change = 'p'
        if change: rows.append((im['uuid'], int(off), change, n))
rows.sort()
print(len(rows), 'rows;', unread, 'types with an unreadable record left out', file=sys.stderr)
if len(sys.argv) > 5:
    ROW = re.compile(r'^\s*\{"([0-9a-f]{32})",\s*(0x[0-9a-f]+),\s*\'(.)\'\},?\s*/\*\s*(.*?)\s*\*/')
    want = {(m.group(1), int(m.group(2), 16)): (m.group(3), m.group(4)) for l in open(sys.argv[5]) if (m := ROW.match(l))}
    got = {(u, o): (c, n) for u, o, c, n in rows}
    print('table %d, generated %d, both %d, same change %d' % (len(want), len(got), len(want.keys() & got.keys()),
          sum(want[k][0] == got[k][0] for k in want.keys() & got.keys())), file=sys.stderr)
    for k in sorted(want.keys() - got.keys()): print('only in table:', k, want[k], file=sys.stderr)
    for k in sorted(k for k in want.keys() & got.keys() if want[k][0] != got[k][0]): print('change differs:', want[k], got[k], file=sys.stderr)
for u, o, c, n in rows: print('    {"%s", %#x, \'%s\'}, /* %s */' % (u, o, c, n))
