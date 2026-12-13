# GG-ISS-077: indexul static al conformanțelor Swift din cache-ul x86_64 (doar citire).
# Pentru fiecare conformanță: imaginea ei, imaginea protocolului, a tipului (descriptor) sau a clasei ObjC (pointer sau nume).
import struct, os, sys, bisect, json, mmap, collections, time
B = sys.argv[1]; OUT = sys.argv[2]
t0 = time.time()
files = ['dyld_shared_cache_x86_64'] + ['dyld_shared_cache_x86_64.%02d' % i for i in range(1, 9)]
maps = []
mm = {}
for fn in files:
    p = os.path.join(B, fn)
    if not os.path.exists(p): continue
    f = open(p, 'rb'); m = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ); mm[fn] = m
    mo, mc = struct.unpack_from('<II', m, 16)
    for i in range(mc):
        a, s, o = struct.unpack_from('<QQQ', m, mo + i * 32)
        maps.append((a, a + s, fn, o))
maps.sort(); starts = [x[0] for x in maps]
def loc(a):
    i = bisect.bisect_right(starts, a) - 1
    if i < 0: return None
    s, e, fn, o = maps[i]
    if a >= e: return None
    return mm[fn], o + a - s
def rd(a, n):
    l = loc(a)
    if not l: return None
    m, o = l; return m[o:o + n]
def i32(a):
    b = rd(a, 4); return struct.unpack('<i', b)[0] if b and len(b) == 4 else None
def u32(a):
    b = rd(a, 4); return struct.unpack('<I', b)[0] if b and len(b) == 4 else None
def ptr(a):
    b = rd(a, 8)
    if not b or len(b) < 8: return 0
    v = struct.unpack('<Q', b)[0] & 0xFFFFFFFFFF
    return v + 0x7ff800000000 if v else 0
def cstr(a, n=256):
    b = rd(a, n)
    return b.split(b'\0')[0].decode('utf-8', 'replace') if b else None
main = mm['dyld_shared_cache_x86_64']
io, ic = struct.unpack_from('<II', main, 0x1c0)
images = []
for i in range(ic):
    addr, mt, ino, po, pad = struct.unpack_from('<QQQII', main, io + i * 32)
    path = main[po:po + 1024].split(b'\0')[0].decode()
    images.append((addr, path))
segs = []; secs = {}
for idx, (addr, path) in enumerate(images):
    h = rd(addr, 32)
    if not h: continue
    magic, ct, cs, ft, ncmds, sz, fl, rs = struct.unpack('<IiiIIIII', h)
    lc = rd(addr + 32, sz); o = 0; ss = {}
    for k in range(ncmds):
        cmd, cs_ = struct.unpack_from('<II', lc, o)
        if cmd == 0x19:
            segname = lc[o + 8:o + 24].split(b'\0')[0].decode()
            vm, vs = struct.unpack_from('<QQ', lc, o + 24); ns = struct.unpack_from('<I', lc, o + 64)[0]
            if segname != '__LINKEDIT' and vs: segs.append((vm, vm + vs, idx))
            for j in range(ns):
                so = o + 72 + j * 80
                sn = lc[so:so + 16].split(b'\0')[0].decode(); sg = lc[so + 16:so + 32].split(b'\0')[0].decode()
                sa, sz2 = struct.unpack_from('<QQ', lc, so + 32)
                if sn in ('__swift5_proto', '__swift5_types', '__swift5_types2', '__swift5_protos', '__objc_classlist'):
                    ss[sn] = (sa, sz2)
        o += cs_
    secs[idx] = ss
segs.sort(); sstarts = [s[0] for s in segs]
def owner(a):
    if not a: return None
    i = bisect.bisect_right(sstarts, a) - 1
    if i >= 0 and a < segs[i][1]: return segs[i][2]
    return None
refp = collections.Counter(); reft = collections.Counter(); refc = collections.Counter()
names = collections.defaultdict(list)   # nume clasă ObjC (tip 2) → conformanțe
unres = collections.Counter(); ndesc = 0; per_img_ext = collections.defaultdict(list)
for idx, ss in secs.items():
    if '__swift5_proto' not in ss: continue
    sa, sz = ss['__swift5_proto']
    for e in range(sa, sa + sz, 4):
        r = i32(e)
        if r is None: unres['rec'] += 1; continue
        d = e + r; ndesc += 1
        pr = i32(d)
        if pr is None: unres['desc'] += 1; continue
        pa = d + (pr & ~1)
        if pr & 1: pa = ptr(pa)
        po = owner(pa)
        if po is None: unres['proto'] += 1
        elif po != idx: refp[po] += 1; per_img_ext[po].append(('P', idx, d))
        fl = u32(d + 12) or 0; kind = (fl >> 3) & 7
        tr = i32(d + 4); base = d + 4
        if tr is None: unres['type'] += 1; continue
        if kind == 0: ta = base + tr
        elif kind == 1: ta = ptr(base + tr)
        elif kind == 2:
            n = cstr(base + tr); names[n].append(idx); continue
        else:
            ta = ptr(base + tr)
            to = owner(ta)
            if to is None: unres['class'] += 1
            elif to != idx: refc[to] += 1; per_img_ext[to].append(('C', idx, d))
            continue
        to = owner(ta)
        if to is None: unres['typedesc'] += 1
        elif to != idx: reft[to] += 1; per_img_ext[to].append(('T', idx, d))
res = {'cache_uuid': main[88:104].hex(), 'images': len(images), 'descriptors': ndesc, 'unresolved': dict(unres),
       'per_image': {images[i][1]: {'proto': refp[i], 'type': reft[i], 'objc_ptr': refc[i],
                                     'swift_sections': sorted(secs.get(i, {}).keys())} for i in range(len(images)) if refp[i] or reft[i] or refc[i] or secs.get(i)},
       'objc_names': {n: sorted(set(images[i][1] for i in v)) for n, v in names.items()},
       'secs_classlist': {images[i][1]: secs[i]['__objc_classlist'] for i in secs if '__objc_classlist' in secs[i]},
       'seconds': round(time.time() - t0, 1)}
json.dump(res, open(OUT, 'w'))
print('GATA', ndesc, dict(unres), len(names), round(time.time() - t0, 1))
