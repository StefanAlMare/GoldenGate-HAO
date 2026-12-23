"""mpenum_gen.py X86.json ARM.json OS_VERSION BUILD OUT.inc: mpenum_gen.inc (row format 2) generated from the two
caches' __swift5_mpenum records (dumps of tools/mpenum_dump.py) by tools/mpenum_calc.py. A row for every x86_64 enum
record with common spare bits whose image has one record of the same qualified name in the arm64e cache, with the
same payload and empty case counts. Prints what it leaves out."""
import json, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0]); import mpenum_calc as C
xj, aj, version, build, out = sys.argv[1:6]
X, A = json.load(open(xj))['images'], json.load(open(aj))['images']
def cstr(b): return '"' + ''.join('\\x%02x' % c for c in b) + '"'
rows, left = [], {}
def leave(why): left[why] = left.get(why, 0) + 1
for path, im in X.items():
    for r in im['records']:
        if 'mask' not in r: continue                       # rule C: no common spare bits
        if path not in A: leave('image not in the arm64e cache'); continue
        same = [a for a in A[path]['records'] if a.get('name') == r['name'] and a.get('kind') == r['kind']]
        if len(same) != 1: leave('%d arm64e records of that name' % len(same)); continue
        a = same[0]
        if (a.get('payload'), a.get('empty')) != (r['payload'], r['empty']): leave('case counts differ'); continue
        X2, A2 = C.spare_of(r), C.spare_of(a)
        area = max(r['mask_offset'] + len(r['mask']) // 2, a['mask_offset'] + len(a['mask']) // 2 if 'mask' in a else 0)
        lx, la, flags = C.row(r['payload'], r['empty'], X2, A2, area)
        mo, mc, mx, ma = (0, 0, b'', b'') if flags & 4 else C.masks(X2, A2)
        rows.append((im['uuid'], r['offset'], '    {"%s", %#x, %d, %d, %#x, %d, %#x, %d, %d, %d, %d, %s, %s}, /* %s */' % (
            im['uuid'], r['offset'], r['payload'], r['empty'], lx.xi, flags, la.xi, lx.extra_bits, la.extra_bits,
            mo, mc, cstr(mx), cstr(ma), r['name'])))
rows.sort()
head = open(__file__.rsplit('/', 2)[0] + '/gen-26C62/mpenum_gen.inc').read()
head = head[head.index(' * enums whose payloads'):head.index('#if HAO_GEN_FORMAT')]
head = head.replace(' * The generator is not part of this repository.', ' * Generator: r2-26c62/tools/mpenum_{dump,calc,gen}.py (INSTALLER); it reproduces every row of the 26B131 table\n * kept for 26C62 (2216, same declarations).')
text = ('/* Generated from macOS %s (%s): the native (x86_64 cache) multi-payload\n' % (version, build) + head +
        '#if HAO_GEN_FORMAT != 1\n#error "mpenum_gen.inc is table format 1: include hao/gen_stamp.h first"\n#endif\n'
        '#if defined(HAO_MPENUM_ROWS) && HAO_MPENUM_ROWS != 2\n#error "mpenum_gen.inc rows are format 2"\n#endif\n' +
        '\n'.join(r[2] for r in rows) + '\n')
open(out, 'x').write(text)
print(len(rows), 'rows; left out:', json.dumps(left))
