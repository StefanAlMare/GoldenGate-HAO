"""mpenum_check.py TABLE.inc X86.json ARM.json: computes every row of TABLE from the two dumps and compares."""
import json, re, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0]); import mpenum_calc as C
ROW = re.compile(r'^\s*\{"([0-9a-f]{32})",\s*(0x[0-9a-f]+),\s*(\d+),\s*(\d+),\s*(0x[0-9a-f]+|\d+),\s*(\d+),\s*(0x[0-9a-f]+|\d+),'
                 r'\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*"((?:\\x[0-9a-f]{2})*)",\s*"((?:\\x[0-9a-f]{2})*)"\},?\s*/\*\s*(.*?)\s*\*/')
table, xj, aj = sys.argv[1:4]
def load(p):
    d = json.load(open(p))['images']; by_uuid = {}; by_name = {}
    for path, im in d.items():
        for r in im['records']:
            if 'offset' in r:
                by_uuid[(im['uuid'], r['offset'])] = (path, r)
                by_name.setdefault((path, r.get('name')), []).append(r)
    return by_uuid, by_name
X, XN = load(xj)
A, AN = (load(aj) if aj != '-' else ({}, {}))
stats = {}; bad = []
def AREA(r): return r['mask_offset'] + len(r.get('mask', '')) // 2      # payload area: at least through the last mask byte
def note(k, item=None):
    stats[k] = stats.get(k, 0) + 1
    if item and len([b for b in bad if b[0] == k]) < 4: bad.append((k, item))
for line in open(table):
    m = ROW.match(line)
    if not m: continue
    u, off, P, E, xxi, fl, axi, xet, aet, mo, mc, mx, ma, name = m.groups()
    off = int(off, 16); P, E, xxi, fl, axi = int(P), int(E), int(xxi, 0), int(fl), int(axi, 0)
    note('rows')
    if (u, off) not in X: note('no x86 record', name); continue
    path, xr = X[(u, off)]
    if xr.get('payload') != P or xr.get('empty') != E: note('P/E differ', (name, xr.get('payload'), xr.get('empty'), P, E)); continue
    if 'mask' not in xr: note('x86 record without spare bits', name); continue
    lx = C.Layout(P, E, C.bits(xr['mask'], xr['mask_offset']), 8 * AREA(xr))
    if lx.xi is not None and lx.xi != xxi: note('x86 XI differs', (name, lx.xi, xxi, xr))
    elif lx.xi is None: note('x86 extra tag bits', (name, xxi, xet, xr))
    else: note('x86 XI same')
    if int(xet) != lx.extra_bits: note('x86 extra bits differ', (name, lx.extra_bits, xet))
    if not A: continue
    ar = [r for r in AN.get((path, name), [])]
    if len(ar) != 1: note('arm record count %d' % len(ar), name); continue
    ar = ar[0]
    if 'mask' not in ar: note('arm record without spare bits')
    X2, A2 = C.spare_of(xr), C.spare_of(ar)
    area = 8 * max(AREA(xr), AREA(ar) if 'mask' in ar else 0)
    lx, la, flags = C.row(P, E, X2, A2, area // 8)
    if la.xi != axi: note('arm XI differs', (name, la.xi, axi, ar))
    else: note('arm XI same')
    if int(aet) != la.extra_bits: note('arm extra bits differ', (name, la.extra_bits, aet))
    if flags != fl: note('flags differ %d->%d' % (flags, fl), (name, P, E, xr['mask_offset'], xr['mask'], ar.get('mask_offset'), ar.get('mask')))
    else: note('flags same')
    want = (int(mo), int(mc), bytes.fromhex(mx.replace('\\x', '')), bytes.fromhex(ma.replace('\\x', '')))
    got = (0, 0, b'', b'') if flags & 4 else C.masks(X2, A2)
    if want != got: note('masks differ', (name, want, got))
    else: note('masks same')
print(json.dumps(stats, indent=1))
for k, it in bad: print(k, '|', str(it)[:400])
