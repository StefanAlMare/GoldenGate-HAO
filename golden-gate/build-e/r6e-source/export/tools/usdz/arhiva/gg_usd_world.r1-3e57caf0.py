#!/usr/bin/env python3
"""GG-USDZ r5 — read-only, real size: which apps would turn on the OpenUSD guest world (GG-CORE-USD-GUEST r3).

Usage: gg_usd_world.py <arm64e cache main file> <out.txt>
Mirrors libhao 10 r3 (dsc.c hao_dsc_usd_closure + hao_dsc_usd_world, runtime.c usd_world) on this Mac's real
arm64e cache and real apps:
  closure  = cache images under /usr/lib/usd/ or with a strong / re-exported dependency in the closure
  guest-only = no native copy (not in this Mac's x86_64 cache: _dyld_shared_cache_contains_path) and no file
  world ON for an app = from its arm64e main executable's dependencies (LC_LOAD_*, LC_LAZY_LOAD_DYLIB and the
             LC_LAZY_LOAD_DYLIB_INFO paths) through guest-only cache images (every dependency kind), a member
             of the closure is reached.
Every app in /System/Applications, /System/Applications/Utilities, /Applications, /System/Library/CoreServices.
Nothing is written except out.txt; the cache and the apps are only read."""
import ctypes
import glob
import os
import plistlib
import struct
import sys

LC_REQ_DYLD = 0x80000000
LOAD, WEAK, REEXPORT, LAZY, UPWARD = 0xC, 0x18 | LC_REQ_DYLD, 0x1F | LC_REQ_DYLD, 0x20, 0x23 | LC_REQ_DYLD
ALL = (LOAD, WEAK, REEXPORT, LAZY, UPWARD)
STRONG = (LOAD, REEXPORT)
LC_LAZY_INFO = 0x3A


class Cache:
    def __init__(self, main):
        self.files = []
        names = [main] + sorted(p for p in glob.glob(main + '.*')
                                if not p.endswith(('.map', '.symbols', '.atlas', '.json')))
        for p in names:
            fh = open(p, 'rb')
            h = fh.read(0x200)
            if not h.startswith(b'dyld_v1'):
                continue
            moff, mcnt = struct.unpack_from('<II', h, 16)
            fh.seek(moff)
            maps = [struct.unpack_from('<QQQ', fh.read(32)) for _ in range(mcnt)]
            self.files.append((p, fh, maps))
        if not self.files:
            raise SystemExit('nu e un cache dyld: ' + main)
        self.h = self.files[0][1]
        self.h.seek(0)
        self.hdr = self.h.read(0x200)

    def read(self, addr, n):
        for p, fh, maps in self.files:
            for a, s, fo in maps:
                if a <= addr < a + s:
                    fh.seek(fo + addr - a)
                    return fh.read(n)
        raise KeyError(hex(addr))

    def images(self):
        ioff, icnt = struct.unpack_from('<II', self.hdr, 448)
        if not icnt:
            ioff, icnt = struct.unpack_from('<II', self.hdr, 24)
        out = []
        for k in range(icnt):
            self.h.seek(ioff + 32 * k)
            addr, _, _, poff = struct.unpack('<QQQI', self.h.read(28))
            self.h.seek(poff)
            out.append((self.h.read(1024).split(b'\0', 1)[0].decode(), addr))
        return out


def dylib_cmds(lc, ncmds):
    """(kind, path) for each dylib load command; lazy-info commands as ('info', dataoff, datasize)"""
    out, o = [], 0
    for _ in range(ncmds):
        if o + 8 > len(lc):
            break
        cmd, size = struct.unpack_from('<II', lc, o)
        if size < 8 or o + size > len(lc):
            break
        if cmd in ALL and size >= 24:
            noff = struct.unpack_from('<I', lc, o + 8)[0]
            if 24 <= noff < size:
                out.append((cmd, lc[o + noff:o + size].split(b'\0', 1)[0].decode('utf-8', 'replace')))
        elif cmd == LC_LAZY_INFO and size >= 16:
            dataoff, datasize = struct.unpack_from('<II', lc, o + 8)
            out.append(('info', dataoff, datasize))
        o += size
    return out


def arm64e_slice(path):
    with open(path, 'rb') as f:
        b = f.read()
    magic = struct.unpack_from('>I', b, 0)[0]
    if magic in (0xCAFEBABE, 0xCAFEBABF):
        n = struct.unpack_from('>I', b, 4)[0]
        wide = magic == 0xCAFEBABF
        for k in range(n):
            if wide:
                ct, cs, off, size = struct.unpack_from('>iiQQ', b, 8 + 32 * k)
            else:
                ct, cs, off, size = struct.unpack_from('>iiII', b, 8 + 20 * k)
            if ct == 0x0100000C and (cs & 0xFF) == 2:   # arm64e (not arm64e.x1 if both: the first arm64e)
                return b[off:off + size]
        for k in range(n):
            ct, cs, off, size = struct.unpack_from('>iiII', b, 8 + 20 * k) if not wide else struct.unpack_from('>iiQQ', b, 8 + 32 * k)
            if ct == 0x0100000C:
                return b[off:off + size]
        return None
    if struct.unpack_from('<I', b, 0)[0] == 0xFEEDFACF and struct.unpack_from('<i', b, 4)[0] == 0x0100000C:
        return b
    return None


def main():
    cache_main, out = sys.argv[1], sys.argv[2]
    has = ctypes.CDLL(None)._dyld_shared_cache_contains_path
    has.restype = ctypes.c_bool
    has.argtypes = [ctypes.c_char_p]
    native_memo = {}

    def guest_only(p):
        if p not in native_memo:
            native_memo[p] = not has(p.encode()) and not os.path.exists(p)
        return native_memo[p]

    c = Cache(cache_main)
    imgs = c.images()
    canon, path_of = {}, {}
    by_addr = {}
    for p, a in imgs:
        if a not in by_addr:
            by_addr[a] = p
        canon[p] = by_addr[a]
    deps, info_in_cache = {}, 0
    for a, p in by_addr.items():
        h = c.read(a, 32)
        ncmds, sizeofcmds = struct.unpack_from('<II', h, 16)
        cmds = dylib_cmds(c.read(a + 32, sizeofcmds), ncmds)
        deps[p] = [(k, canon.get(d, d)) for k, *r in cmds if k != 'info' for d in r]
        info_in_cache += sum(1 for x in cmds if x[0] == 'info')
    # closure: fixed point over strong / re-exported edges (dsc.c usd_reaches)
    members = {p for p in deps if p.startswith('/usr/lib/usd/')}
    users = {}
    for p, ds in deps.items():
        for k, d in ds:
            if k in STRONG:
                users.setdefault(d, []).append(p)
    todo = list(members) + [d for d in users if d.startswith('/usr/lib/usd/')]
    while todo:
        x = todo.pop()
        for u in users.get(x, ()):
            if u not in members:
                members.add(u)
                todo.append(u)
    lines = []
    lines.append('cache: %s | %d imagini (%d adrese) | închiderea USD: %d imagini | comenzi LC_LAZY_LOAD_DYLIB_INFO în cache: %d'
                 % (cache_main, len(imgs), len(by_addr), len(members), info_in_cache))
    go_members = sorted(p for p in members if guest_only(p))
    lines.append('membri ai închiderii fără copie nativă (clienți USD doar-arm64e): %d' % len(go_members))
    for p in go_members:
        lines.append('  doar-arm64e: ' + p)

    def world(roots):
        seen, queue = set(), []
        for r in roots:
            r = canon.get(r, r)
            if r in deps and r not in seen:
                seen.add(r)
                if guest_only(r):
                    queue.append(r)
        i = 0
        while i < len(queue):
            u = queue[i]
            i += 1
            if u in members:
                return u, queue
            for k, d in deps.get(u, ()):
                if d in deps and d not in seen:
                    seen.add(d)
                    if guest_only(d):
                        queue.append(d)
        return None, queue

    apps = []
    for d in ('/System/Applications', '/System/Applications/Utilities', '/Applications', '/System/Library/CoreServices'):
        apps += sorted(glob.glob(d + '/*.app'))
    on, off, skip = [], [], []
    for app in apps:
        try:
            with open(app + '/Contents/Info.plist', 'rb') as f:
                exe = plistlib.load(f).get('CFBundleExecutable')
            sl = arm64e_slice(app + '/Contents/MacOS/' + exe) if exe else None
        except Exception as e:
            skip.append('%s (%s)' % (app, type(e).__name__))
            continue
        if not sl:
            skip.append('%s (fără felie arm64e)' % app)
            continue
        ncmds, sizeofcmds = struct.unpack_from('<II', sl, 16)
        roots = []
        for x in dylib_cmds(sl[32:32 + sizeofcmds], ncmds):
            if x[0] == 'info':
                _, off_, size = x
                blob = sl[off_:off_ + size]
                if len(blob) >= 24:
                    po = struct.unpack_from('<I', blob, 0)[0]
                    if po < len(blob):
                        roots.append(blob[po:].split(b'\0', 1)[0].decode('utf-8', 'replace'))
            else:
                roots.append(x[1])
        why, guest = world(roots)
        (on if why else off).append((app, why, len(guest)))
    lines.append('aplicații: %d cu felie arm64e analizate, %d sărite' % (len(on) + len(off), len(skip)))
    lines.append('LUMEA USD PORNITĂ în %d aplicații:' % len(on))
    for app, why, n in on:
        lines.append('  ON  %s  <- %s (%d imagini doar-arm64e atinse)' % (app, why, n))
    lines.append('lumea USD OPRITĂ (nativ, ca înainte de 10) în %d aplicații:' % len(off))
    for app, why, n in off:
        lines.append('  off %s (%d imagini doar-arm64e atinse, niciuna client USD)' % (app, n))
    for s in skip:
        lines.append('  sărit: ' + s)
    lines.append('GG_USD_WORLD on=%d off=%d skip=%d' % (len(on), len(off), len(skip)))
    with open(out, 'w') as f:
        f.write('\n'.join(lines) + '\n')
    print('\n'.join(lines[:2 + len(go_members)]))
    print('\n'.join(l for l in lines if l.startswith(('aplicații', 'LUMEA', '  ON', 'lumea', 'GG_USD_WORLD'))))


if __name__ == '__main__':
    main()
