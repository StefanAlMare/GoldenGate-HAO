#!/usr/bin/env python3
"""GG-DIAG-DSC-UUIDTEXT r1 (GG-ISS-057) — the unified log's string file for a dyld shared cache.

log show composes a message logged by an image of the shared cache from /private/var/db/uuidtext/dsc/<CACHE UUID>
(format "hcsd" v2). macOS made that file for the Apple cache and for R7R4 (8B9DEF43), but not for the GG caches
after it, so their messages print as "<compose failure [shared UUID]>". This tool makes the file from the cache
family itself (read only), the same for every GG cache build:

  gen    <cache main file> <out file>         write the file (named by the cache UUID when <out> is a folder)
  dump   <hcsd file>                          header, layout and order of a file (read only)
  verify <cache main file> <hcsd file>        does the file describe this cache: every image and every string
                                              range, byte for byte (read only); with a file made by macOS this is
                                              the differential witness of the generator

Format (hcsd v2, little endian): header {char magic[4]="hcsd"; u16 major=2; u16 minor=0; u32 nranges; u32 nuuids},
then nranges x {u64 range_offset; u32 data_offset; u32 range_size; u64 uuid_index}, then nuuids x {u64 text_offset;
u32 text_size; u8 uuid[16]; u32 path_offset}, then the data (strings of the ranges, paths).
Offsets in the cache are from the shared region start (sharedRegionStart); data_offset and path_offset are file
offsets. Ranges: __TEXT,__cstring, __TEXT,__oslogstring and __CTF,__ctf of every image (the strings and type info a
log message can name). Layout, as macOS writes it (proved byte for byte on the R7R4R1 pair 8B9DEF43, 09.12): uuids
sorted by __TEXT address, ranges sorted by address; the bytes of the ranges image by image in the cache's own image
order (each image's ranges by address), then the paths in the cache's own image order."""
import glob
import os
import struct
import sys

LC_SEGMENT_64, LC_UUID = 0x19, 0x1b
RANGE_SECTIONS = (('__TEXT', '__cstring'), ('__TEXT', '__oslogstring'), ('__CTF', '__ctf'))


class Cache:
    def __init__(self, main):
        names = [main] + sorted(p for p in glob.glob(main + '.*')
                                if not p.endswith(('.map', '.symbols', '.atlas', '.json')))
        self.files = []
        for p in names:
            fh = open(p, 'rb')
            h = fh.read(0x300)
            if not h.startswith(b'dyld_v1'):
                continue
            moff, mcnt = struct.unpack_from('<II', h, 16)
            fh.seek(moff)
            maps = [struct.unpack_from('<QQQ', fh.read(32)) for _ in range(mcnt)]
            self.files.append((p, fh, maps))
        fh = self.files[0][1]
        fh.seek(0)
        self.hdr = fh.read(0x300)
        self.uuid = self.hdr[88:104]
        self.base = struct.unpack_from('<Q', self.hdr, 224)[0]
        self.sub = len(self.files) - 1

    def read(self, addr, n):
        for p, fh, maps in self.files:
            for a, s, fo in maps:
                if a <= addr and addr + n <= a + s:
                    fh.seek(fo + addr - a)
                    b = fh.read(n)
                    if len(b) == n:
                        return b
        raise KeyError('%#x+%#x' % (addr, n))

    def images(self):
        """The cache's images in its own order (dyld_cache_image_text_info): uuid, __TEXT address and size, path,
        and the string sections of the image's __TEXT."""
        fh = self.files[0][1]
        toff, tcnt = struct.unpack_from('<QQ', self.hdr, 136)
        fh.seek(toff)
        tinfo = fh.read(32 * tcnt)
        out = []
        for k in range(tcnt):
            uuid = tinfo[32 * k:32 * k + 16]
            la, tsz, po = struct.unpack_from('<QII', tinfo, 32 * k + 16)
            fh.seek(po)
            path = fh.read(4096).split(b'\0', 1)[0]
            mh = self.read(la, 32)
            ncmds, sz = struct.unpack_from('<II', mh, 16)
            lc = self.read(la + 32, sz)
            o, secs, luuid = 0, [], None
            for _ in range(ncmds):
                cmd, size = struct.unpack_from('<II', lc, o)
                if size < 8:
                    raise ValueError('%s: bad load command' % path)
                if cmd == LC_SEGMENT_64:
                    for j in range(struct.unpack_from('<I', lc, o + 64)[0]):
                        so = o + 72 + 80 * j
                        sn = lc[so:so + 16].split(b'\0', 1)[0].decode()
                        sg = lc[so + 16:so + 32].split(b'\0', 1)[0].decode()
                        addr, ssz = struct.unpack_from('<QQ', lc, so + 32)
                        if (sg, sn) in RANGE_SECTIONS and ssz:
                            secs.append((addr, ssz, sg + ',' + sn))
                elif cmd == LC_UUID:
                    luuid = lc[o + 8:o + 24]
                o += size
            if luuid is not None and luuid != uuid:
                raise ValueError('%s: LC_UUID %s != image text info %s' % (path, luuid.hex(), uuid.hex()))
            out.append(dict(uuid=uuid, la=la, tsz=tsz, path=path, secs=sorted(secs)))
        return out


def parse(b):
    if b[:4] != b'hcsd':
        raise ValueError('not an hcsd file')
    major, minor, nr, nu = struct.unpack_from('<HHII', b, 4)
    if major != 2:
        raise ValueError('hcsd version %d.%d (this tool reads 2)' % (major, minor))
    o = 16
    ranges = [struct.unpack_from('<QIIQ', b, o + 24 * k) for k in range(nr)]
    o += 24 * nr
    uuids = []
    for k in range(nu):
        to, ts = struct.unpack_from('<QI', b, o + 32 * k)
        u = b[o + 32 * k + 12:o + 32 * k + 28]
        po = struct.unpack_from('<I', b, o + 32 * k + 28)[0]
        uuids.append((to, ts, u, po, b[po:b.index(b'\0', po)]))
    return major, minor, ranges, uuids, o + 32 * nu


def gen(c):
    imgs = c.images()
    order = sorted(range(len(imgs)), key=lambda k: imgs[k]['la'])     # uuid array: by __TEXT address
    idx = {k: n for n, k in enumerate(order)}
    nr = sum(len(im['secs']) for im in imgs)
    nu = len(imgs)
    o = 16 + 24 * nr + 32 * nu
    data, rs = [], []
    for k, im in enumerate(imgs):                                       # bytes: the cache's own image order
        for addr, size, sn in im['secs']:
            rs.append((addr - c.base, o, size, idx[k]))
            data.append(c.read(addr, size))
            o += size
    pathoff = {}
    paths = []
    for k, im in enumerate(imgs):                                       # paths: the cache's own image order
        pathoff[k] = o
        paths.append(im['path'] + b'\0')
        o += len(im['path']) + 1
    if o >= 1 << 32:
        raise ValueError('file larger than 4 GiB: data_offset is 32-bit')
    rs.sort()                                                           # range array: by address
    rdesc = [struct.pack('<QIIQ', *r) for r in rs]
    udesc = [struct.pack('<QI', imgs[k]['la'] - c.base, imgs[k]['tsz']) + imgs[k]['uuid'] + struct.pack('<I', pathoff[k])
             for k in order]
    return b''.join([b'hcsd', struct.pack('<HHII', 2, 0, nr, nu)] + rdesc + udesc + data + paths)


def dump(b):
    major, minor, ranges, uuids, end = parse(b)
    print('hcsd %d.%d: %d ranges, %d uuids, descriptors end %#x, file %d B' % (major, minor, len(ranges), len(uuids), end, len(b)))
    ro = [r[0] for r in ranges]
    print('ranges sorted by range_offset: %s; data_offset ascending: %s' % (ro == sorted(ro), [r[1] for r in ranges] == sorted(r[1] for r in ranges)))
    to = [u[0] for u in uuids]
    print('uuids sorted by text_offset: %s; path_offset ascending: %s' % (to == sorted(to), [u[3] for u in uuids] == sorted(u[3] for u in uuids)))
    if ranges:
        print('data: first %#x .. last end %#x; paths: first %#x .. last %#x' % (min(r[1] for r in ranges), max(r[1] + r[2] for r in ranges), min(u[3] for u in uuids), max(u[3] for u in uuids)))
    for r in ranges[:4] + ranges[-2:]:
        print('  range off %#x data %#x size %#x uuid#%d' % r)
    for u in uuids[:3] + uuids[-2:]:
        print('  uuid text %#x size %#x %s path@%#x %s' % (u[0], u[1], u[2].hex().upper(), u[3], u[4].decode(errors='replace')))


def verify(c, b):
    major, minor, ranges, uuids, end = parse(b)
    imgs = c.images()
    by_uuid = {(im['uuid'], im['la'] - c.base): im for im in imgs}    # one UUID can name two images (liboah/libRosetta)
    bad = 0
    seen = set()
    for to, ts, u, po, path in uuids:
        im = by_uuid.get((u, to))
        if im is None:
            bad += 1
            print('  uuid %s (%s) is not an image of this cache' % (u.hex().upper(), path.decode(errors='replace'))) if bad <= 20 else None
            continue
        seen.add((u, to))
        if (to, ts, path) != (im['la'] - c.base, im['tsz'], im['path']):
            bad += 1
            print('  %s: file text %#x/%#x %s, cache %#x/%#x %s' % (u.hex().upper(), to, ts, path, im['la'] - c.base, im['tsz'], im['path'])) if bad <= 20 else None
    miss = [im for im in imgs if (im['uuid'], im['la'] - c.base) not in seen]
    want = {}
    for im in imgs:
        for addr, size, sn in im['secs']:
            want[addr - c.base] = (size, (im['uuid'], im['la'] - c.base), sn)
    rbad = 0
    got = set()
    for off, do, size, ui in ranges:
        w = want.get(off)
        same = w is not None and w[0] == size and ui < len(uuids) and (uuids[ui][2], uuids[ui][0]) == w[1] and b[do:do + size] == c.read(c.base + off, size)
        if not same:
            rbad += 1
            if rbad <= 20:
                print('  range %#x size %#x uuid#%d: %s' % (off, size, ui, 'not a string section of this cache' if w is None else 'differs from the cache'))
        else:
            got.add(off)
    rmiss = [o for o in want if o not in got]
    print('images: %d in file, %d in cache, %d not matching, %d of the cache missing' % (len(uuids), len(imgs), bad, len(miss)))
    print('ranges: %d in file, %d string sections in cache, %d not matching, %d of the cache missing' % (len(ranges), len(want), rbad, len(rmiss)))
    for o in rmiss[:10]:
        print('  missing range %#x size %#x %s' % (o, want[o][0], want[o][2]))
    return bad == 0 and rbad == 0 and not miss and not rmiss


def main(a):
    if len(a) == 3 and a[0] == 'gen':
        c = Cache(a[1])
        out = a[2]
        if os.path.isdir(out):
            out = os.path.join(out, c.uuid.hex().upper())
        b = gen(c)
        with open(out + '.part', 'wb') as f:
            f.write(b)
        os.replace(out + '.part', out)
        print('GG_DSC_UUIDTEXT gen %s: %d B, cache %s (%d subcaches)' % (out, len(b), c.uuid.hex().upper(), c.sub))
        return 0
    if len(a) == 2 and a[0] == 'dump':
        dump(open(a[1], 'rb').read())
        return 0
    if len(a) == 3 and a[0] == 'verify':
        c = Cache(a[1])
        ok = verify(c, open(a[2], 'rb').read())
        print('GG_DSC_UUIDTEXT verify %s: %s' % (os.path.basename(a[2]), 'PASS' if ok else 'FAIL'))
        return 0 if ok else 1
    print(__doc__)
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
