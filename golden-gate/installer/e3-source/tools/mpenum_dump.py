"""mpenum_dump.py CACHE OUT.json: every __swift5_mpenum record (ReflectionRecords.h MultiPayloadEnumDescriptor) of
every image of a dyld shared cache read as a file (x86_64 slide info v2, arm64e v3/v5), with the enum it names:
{install name: {"uuid", "records": [{qualified name, descriptor offset from the image header, payload cases,
empty cases, header word, mask offset, mask hex}]}}."""
import json, struct, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
sys.path.insert(0, '/path/to/installer/R4.1/hao/runtime/tools')
import hao_macho, swift_types as S


class View:
    def __init__(self, c):
        self.c, self.read = c, c.read_vm
        mm = c.files[0]
        arch = bytes(mm[:16]).split(b'\0')[0].decode().split()[-1]
        self.arch, self.mask, self.add = arch, None, None
        for f in c.files:
            mo, mc = struct.unpack_from('<II', f, 0x138)
            for k in range(mc):
                _, _, _, so, ss, _, _, _ = struct.unpack_from('<QQQQQQII', f, mo + 56 * k)
                if not ss: continue
                ver = struct.unpack_from('<I', f, so)[0]
                if ver == 2: enc = ('v2',) + struct.unpack_from('<QQ', f, so + 24)
                elif ver in (3, 5): enc = ('v%d' % ver, struct.unpack_from('<Q', f, so + 16)[0])
                else: raise SystemExit('slide info version %d' % ver)
                if self.mask is None: self.mask = enc
                elif enc != self.mask: raise SystemExit('two slide encodings')

    def q(self, a): return struct.unpack('<Q', bytes(self.read(a, 8)))[0]
    def u32(self, a): return struct.unpack('<I', bytes(self.read(a, 4)))[0]
    def i32(self, a): return struct.unpack('<i', bytes(self.read(a, 4)))[0]
    def rel(self, a): return a + self.i32(a)
    def cstr(self, a, limit=4096): return bytes(self.read(a, limit)).split(b'\0', 1)[0].decode('latin1')

    def ptr(self, a):
        r = self.q(a)
        if not r: return 0
        if self.mask[0] == 'v2':
            r &= ~self.mask[1]
            return r + self.mask[2] if r else 0
        if self.mask[0] == 'v3':
            return (r & 0xFFFFFFFF) + self.mask[1] if r >> 63 else ((r & 0x7FFFFFFFFFF) | ((r >> 43) & 0xFF) << 56)
        return (r & 0x3FFFFFFFF) + self.mask[1]       # v5: runtimeOffset (34 bits) + value_add


def dump(path):
    c = hao_macho.Cache(path); v = View(c); out = {}
    for p, _ in c.paths:
        im = c.image(p)
        secs = [(a, e) for a, e, sg, sn in im.sects if sn == '__swift5_mpenum']
        if not secs: continue
        recs = []
        for a, e in secs:
            q = a
            while e - q >= 8:
                header = v.u32(q + 4); words = header >> 16
                if not words: raise SystemExit('%s: empty record at %#x' % (p, q))
                name = v.rel(q); b = bytes(v.read(name, 5)); d = None
                if b[:1] in (b'\1', b'\2'):
                    t = name + 1 + struct.unpack('<i', b[1:5])[0]
                    d = t if b[:1] == b'\1' else v.ptr(t)
                r = dict(header=header)
                if d:
                    flags = v.u32(d)
                    r['kind'] = flags & 0x1f
                    r['name'] = S.name_of(v, d)
                    r['offset'] = d - im.base
                    if flags & 0x1f == 18:
                        r['payload'] = v.u32(d + 20) & 0xFFFFFF
                        r['empty'] = v.u32(d + 24)
                else:
                    r['mangled'] = v.cstr(name, 200)
                if header & 1 and words >= 2:
                    pl = v.u32(q + 8); off, n = pl >> 16, pl & 0xffff
                    r['mask_offset'] = off; r['mask'] = bytes(v.read(q + 12, n)).hex()
                recs.append(r)
                q += 4 + 4 * words
        out[p] = dict(uuid=(im.uuid or '').lower(), records=recs)
    return v.arch, out


if __name__ == '__main__':
    arch, out = dump(sys.argv[1])
    json.dump(dict(arch=arch, cache=sys.argv[1], images=out), open(sys.argv[2], 'x'), indent=0)
    print(arch, len(out), 'images,', sum(len(x['records']) for x in out.values()), 'records')
