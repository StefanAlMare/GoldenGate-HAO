#!/usr/bin/env python3
"""GG-USDZ r6 — read-only, real size: GG-CORE-USD-GUEST r4 on this Mac's real caches, before anything is built.

Usage: gg_usd_world.py <arm64e cache main file> <out.txt>
Mirrors libhao 10 r4 (dsc.c usd_tables / usd_reaches / hao_dsc_usd_world, runtime.c usd_world):
  closure r3 (USD_ARM)  = arm64e cache images under /usr/lib/usd/ or with a strong / re-exported dependency in it
  closure r4 (USD_FULL) = least fixed point over the arm64e strong / re-exported dependencies AND the native x86_64
                          cache's eager dependencies of the same image (load, weak, re-export, upward), read in place
                          from the native cache dyld mapped in this python process (_dyld_get_shared_cache_range);
                          native-only images are nodes too (they cannot run as guest code)
  guest-only = no native copy (_dyld_shared_cache_contains_path) and no file
  world ON for an app = from its arm64e main executable's dependencies (LC_LOAD_*, LC_LAZY_LOAD_DYLIB and the
             LC_LAZY_LOAD_DYLIB_INFO paths) through guest-only cache images (every kind), a member of closure r3.
Then, for every app with the world on (Preview), a static simulation of the images its process loads, under r3 and
under r4: a guest image loads its arm64e dependencies (every kind, lazy ones too: an over-approximation), each as
guest code when guest-only or in the closure, else native; a native image loads its native cache dependencies
(every eager kind) natively. An image in both sets = a second copy. r3 must predict what Preview r4/r5 showed
(SceneKit, ModelIO, libusd_ms twice); r4 must predict none. Gate: GG_USD_R4=PASS|STOP.
Every app in /System/Applications, /System/Applications/Utilities, /Applications, /System/Library/CoreServices.
Nothing is written except out.txt; the caches and the apps are only read."""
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


CORE = ('/usr/lib/libSystem.B.dylib', '/usr/lib/libobjc.A.dylib', '/usr/lib/libc++.1.dylib', '/usr/lib/swift/libswiftCore.dylib',
        '/System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation',
        '/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation',
        '/System/Library/Frameworks/AppKit.framework/Versions/C/AppKit',
        '/System/Library/Frameworks/SwiftUI.framework/Versions/A/SwiftUI',
        '/System/Library/Frameworks/SwiftUICore.framework/Versions/A/SwiftUICore',
        '/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore',
        '/System/Library/Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics',
        '/System/Library/Frameworks/Metal.framework/Versions/A/Metal',
        '/System/Library/Frameworks/CoreText.framework/Versions/A/CoreText',
        '/System/Library/Frameworks/ImageIO.framework/Versions/A/ImageIO',
        '/System/Library/Frameworks/Security.framework/Versions/A/Security',
        '/System/Library/Frameworks/IOKit.framework/Versions/A/IOKit',
        '/System/Library/Frameworks/CoreServices.framework/Versions/A/CoreServices',
        '/System/Library/Frameworks/PDFKit.framework/Versions/A/PDFKit')
EAGER = (LOAD, WEAK, REEXPORT, UPWARD)


class NativeCache:
    """the native cache as dyld mapped it in this process, read in place (dsc.c usd_native_tables)"""

    def __init__(self):
        self.images, self.ok, self.why = [], False, ''
        f = ctypes.CDLL(None)._dyld_get_shared_cache_range
        f.restype = ctypes.c_void_p
        f.argtypes = [ctypes.POINTER(ctypes.c_size_t)]
        n = ctypes.c_size_t(0)
        base = f(ctypes.byref(n))
        if not base or n.value < 0x1000:
            self.why = 'fără cache nativ în proces'
            return
        size = n.value
        h = ctypes.string_at(base, 0x200)
        if not h.startswith(b'dyld_v1'):
            self.why = 'antet necunoscut'
            return
        self.arch = h[:16].rstrip(b'\0').decode('ascii', 'replace')
        moff, mcnt = struct.unpack_from('<II', h, 0x10)
        if not (0x20 <= moff <= 0x1000) or not (1 <= mcnt <= 64):
            self.why = 'tabela de mapări'
            return
        first, first_size = struct.unpack('<QQ', ctypes.string_at(base + moff, 16))
        first_size = min(first_size, size)
        slide = base - first
        io, ic = struct.unpack_from('<II', h, 0x1c0) if moff >= 0x1c8 else (0, 0)
        if not ic:
            io, ic = struct.unpack_from('<II', h, 0x18)
        if not ic or io < 0x20 or io + 32 * ic > first_size:
            self.why = 'lista de imagini'
            return
        ents = ctypes.string_at(base + io, 32 * ic)
        for k in range(ic):
            a, _, _, po = struct.unpack_from('<QQQI', ents, 32 * k)
            if po >= first_size:
                continue
            p = ctypes.string_at(base + po, min(4096, first_size - po)).split(b'\0', 1)[0].decode('utf-8', 'replace')
            ha = a + slide
            if not (base <= ha and ha - base <= size - 32):
                continue
            magic, _, _, _, ncmds, sizeofcmds = struct.unpack('<IiiIII', ctypes.string_at(ha, 24))
            if magic != 0xFEEDFACF or sizeofcmds > 0x100000 or ha - base + 32 + sizeofcmds > size:
                continue
            self.images.append((p, ha, ncmds, sizeofcmds))
        self.ok = True

    @staticmethod
    def cmds(ha, ncmds, sizeofcmds):
        return dylib_cmds(ctypes.string_at(ha + 32, sizeofcmds), ncmds)


def closure_of(nodes, edges, kinds_of):
    """least fixed point from /usr/lib/usd/ over the given edge kinds: reverse reachability"""
    users = {}
    for p in nodes:
        for side, k, d in edges.get(p, ()):
            if k in kinds_of[side]:
                users.setdefault(d, set()).add(p)
    members = {p for p in nodes if p.startswith('/usr/lib/usd/')}
    todo = list(members) + [d for d in users if d.startswith('/usr/lib/usd/')]
    seen_roots = set(todo)
    while todo:
        x = todo.pop()
        for u in users.get(x, ()):
            if u not in members:
                members.add(u)
                todo.append(u)
    return members


def main():
    cache_main, out = sys.argv[1], sys.argv[2]
    lib = ctypes.CDLL(None)
    has = lib._dyld_shared_cache_contains_path
    has.restype = ctypes.c_bool
    has.argtypes = [ctypes.c_char_p]
    native_memo = {}

    def guest_only(p):
        if p not in native_memo:
            native_memo[p] = not has(p.encode()) and not os.path.exists(p)
        return native_memo[p]

    lines = []
    c = Cache(cache_main)
    imgs = c.images()
    canon, by_addr = {}, {}
    for p, a in imgs:
        if a not in by_addr:
            by_addr[a] = p
        canon[p] = by_addr[a]
    arm_raw, info_in_cache = {}, 0
    for a, p in by_addr.items():
        h = c.read(a, 32)
        ncmds, sizeofcmds = struct.unpack_from('<II', h, 16)
        cmds = dylib_cmds(c.read(a + 32, sizeofcmds), ncmds)
        arm_raw[p] = [(k, d) for k, *r in cmds if k != 'info' for d in r]
        info_in_cache += sum(1 for x in cmds if x[0] == 'info')
    nat = NativeCache()
    if not nat.ok:
        lines.append('cache-ul nativ nu a putut fi citit în proces: ' + nat.why)
        lines.append('GG_USD_R4=STOP (cache-ul nativ necitit)')
        open(out, 'w').write('\n'.join(lines) + '\n')
        print('\n'.join(lines))
        return
    # native nodes: one per header; the arm64e image under any of its paths, else native-only (its first path)
    groups = {}
    for p, ha, nc, sz in nat.images:
        groups.setdefault(ha, []).append((p, nc, sz))
    nat_node_of_path, nat_hdr = {}, {}
    n_only = 0
    for ha, g in groups.items():
        arm = next((canon[p] for p, _, _ in g if p in canon), None)
        node = arm if arm else g[0][0]
        n_only += arm is None
        for p, _, _ in g:
            nat_node_of_path[p] = node
        nat_hdr.setdefault(node, (ha, g[0][1], g[0][2]))

    def node_of(p):
        return canon.get(p) or nat_node_of_path.get(p) or p

    edges = {}
    for p, ds in arm_raw.items():
        edges[p] = [('arm', k, node_of(d)) for k, d in ds]
    nat_deps = {}
    for node, (ha, nc, sz) in nat_hdr.items():
        ds = [(k, node_of(d)) for k, *r in NativeCache.cmds(ha, nc, sz) if k != 'info' for d in r]
        nat_deps[node] = ds
        edges.setdefault(node, [])
        edges[node] = edges[node] + [('nat', k, d) for k, d in ds]
    nodes = set(edges)
    r3 = closure_of(nodes, edges, {'arm': STRONG, 'nat': ()})
    r4 = closure_of(nodes, edges, {'arm': STRONG, 'nat': EAGER})
    lines.append('cache arm64e: %s | %d imagini (%d adrese) | comenzi LC_LAZY_LOAD_DYLIB_INFO: %d'
                 % (cache_main, len(imgs), len(by_addr), info_in_cache))
    lines.append('cache nativ (în proces): %s | %d intrări, %d imagini, %d doar-native'
                 % (nat.arch, len(nat.images), len(groups), n_only))
    lines.append('închiderea USD r3 (doar comenzile arm64e tari/re-exportate): %d imagini' % len(r3))
    lines.append('închiderea USD r4 (+ comenzile încărcate ale copiei native): %d imagini (%d în plus față de r3)'
                 % (len(r4), len(r4 - r3)))
    for p in sorted(r4 - r3):
        why = next((d for k, d in nat_deps.get(p, ()) if k in EAGER and (d in r4 or d.startswith('/usr/lib/usd/'))), '?')
        lines.append('  r4+ %s%s  <- nativ %s' % (p, '  (DOAR-NATIVĂ: nu poate rula oaspete)' if p not in arm_raw else '', why))
    core_in = [p for p in CORE if p in r4]
    go_members = sorted(p for p in r3 if guest_only(p))
    lines.append('membri r3 fără copie nativă (clienți USD doar-arm64e): %d' % len(go_members))

    def world(roots):
        seen, queue = set(), []
        for r in roots:
            r = canon.get(r, r)
            if r in arm_raw and r not in seen:
                seen.add(r)
                if guest_only(r):
                    queue.append(r)
        i = 0
        while i < len(queue):
            u = queue[i]
            i += 1
            if u in r3:
                return u, queue
            for k, d in arm_raw.get(u, ()):
                d = canon.get(d, d)
                if d in arm_raw and d not in seen:
                    seen.add(d)
                    if guest_only(d):
                        queue.append(d)
        return None, queue

    def simulate(roots, closure):
        guest, native, parent = set(), set(), {}
        stack = [(canon.get(r, r), '<program>') for r in roots]
        while stack:
            p, by = stack.pop()
            if p in arm_raw and (guest_only(p) or p in closure):
                if p in guest:
                    continue
                guest.add(p)
                parent.setdefault(('g', p), by)
                for k, d in arm_raw.get(p, ()):
                    stack.append((canon.get(d, d), p))
                continue
            n = nat_node_of_path.get(p) or (p if p in nat_deps else None)
            if not n or n in native:
                continue
            native.add(n)
            parent.setdefault(('n', n), by)
            nstack = [n]
            while nstack:
                x = nstack.pop()
                for k, d in nat_deps.get(x, ()):
                    if k in EAGER and d in nat_deps and d not in native:
                        native.add(d)
                        parent.setdefault(('n', d), x)
                        nstack.append(d)
        return guest, native, parent

    apps = []
    for d in ('/System/Applications', '/System/Applications/Utilities', '/Applications', '/System/Library/CoreServices'):
        apps += sorted(glob.glob(d + '/*.app'))
    on, off, skip, sims = [], [], [], []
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
        if why:
            sims.append((app, roots))
    lines.append('aplicații: %d cu felie arm64e analizate, %d sărite' % (len(on) + len(off), len(skip)))
    lines.append('LUMEA USD PORNITĂ în %d aplicații:' % len(on))
    for app, why, n in on:
        lines.append('  ON  %s  <- %s (%d imagini doar-arm64e atinse)' % (app, why, n))
    lines.append('lumea USD OPRITĂ (nativ, ca înainte de 10) în %d aplicații' % len(off))
    for s_ in skip:
        lines.append('  sărit: ' + s_)
    lines.append('GG_USD_WORLD on=%d off=%d skip=%d' % (len(on), len(off), len(skip)))
    total_dup4, model_ok = 0, True
    for app, roots in sims:
        g3, n3, par3 = simulate(roots, r3)
        g4, n4, par4 = simulate(roots, r4)
        d3, d4 = sorted(g3 & n3), sorted(g4 & n4)
        total_dup4 += len(d4)
        lines.append('SIMULARE %s: r3 -> %d oaspete, %d native, %d DUBLE | r4 -> %d oaspete, %d native, %d DUBLE'
                     % (app, len(g3), len(n3), len(d3), len(g4), len(n4), len(d4)))
        for p in d3:
            chain, x = [], p
            for _ in range(6):
                x = par3.get(('n', x))
                if not x or x == '<program>':
                    break
                chain.append(x)
            lines.append('  r3 DUBLU %s  <- nativ prin %s' % (p, ' <- '.join(chain) or '?'))
        want = {'/System/Library/Frameworks/SceneKit.framework/Versions/A/SceneKit',
                '/System/Library/Frameworks/ModelIO.framework/Versions/A/ModelIO', '/usr/lib/usd/libusd_ms.dylib'}
        if 'Preview.app' in app:
            model_ok = want <= set(d3)
            lines.append('  modelul reproduce copiile duble văzute în r4/r5 (SceneKit, ModelIO, libusd_ms): %s'
                         % ('DA' if model_ok else 'NU (lipsesc: %s)' % ', '.join(sorted(want - set(d3)))))
        for p in d4:
            chain, x = [], p
            for _ in range(6):
                x = par4.get(('n', x))
                if not x or x == '<program>':
                    break
                chain.append(x)
            lines.append('  r4 DUBLU %s  <- nativ prin %s' % (p, ' <- '.join(chain) or '?'))
        for p in sorted(g4 - g3):
            lines.append('  r4 oaspete în plus: %s' % p)
    if core_in:
        verdict = 'STOP (r4 ar trece pe cod oaspete cadre de bază: %s)' % ', '.join(p.split('/')[-1] for p in core_in)
    elif total_dup4:
        verdict = 'STOP (r4 tot ar lăsa %d copii duble)' % total_dup4
    else:
        verdict = 'PASS (r4: 0 copii duble prezise; %d imagini în închidere, %d în plus față de r3; modelul %s)' % (
            len(r4), len(r4 - r3), 'confirmat de r5' if model_ok else 'NECONFIRMAT de r5')
    lines.append('GG_USD_R4=' + verdict)
    with open(out, 'w') as f:
        f.write('\n'.join(lines) + '\n')
    keep = ('cache', 'închiderea', 'membri', 'aplicații', 'LUMEA', '  ON', 'lumea', 'GG_USD_WORLD', 'SIMULARE', '  r3 DUBLU',
            '  r4 DUBLU', '  modelul', 'GG_USD_R4')
    print('\n'.join(l for l in lines if l.startswith(keep)))
    plus = [l for l in lines if l.startswith(('  r4+', '  r4 oaspete'))]
    print('\n'.join(plus[:60]) + ('\n  … încă %d (în %s)' % (len(plus) - 60, out) if len(plus) > 60 else ''))


if __name__ == '__main__':
    main()
