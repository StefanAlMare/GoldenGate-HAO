#!/usr/bin/env python3
"""GG-USDZ r6 — read-only: names the guest frames of a HAO fault report (GG-ISS-032).

Usage: gg_dsc_sym.py <arm64e cache main file> <stderr of the run> <out.txt>
Every "(IMAGE+0xOFF, file vmaddr 0xADDR)" in the report (guest pc, lr, x29 chain of T-GUEST-STIVA) is named by
the nearest symbol at or below ADDR in its arm64e cache image: the image's own symbol table (globals, through
its __LINKEDIT) and the cache's local symbols (<cache>.symbols, dyld_cache_local_symbols_info). Demangled with
c++filt / swift-demangle when present. Nothing is written except out.txt; the cache is only read."""
import bisect
import glob
import re
import shutil
import struct
import subprocess
import sys

LC_SEGMENT_64, LC_SYMTAB = 0x19, 0x2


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
        self.h = self.files[0][1]
        self.h.seek(0)
        self.hdr = self.h.read(0x200)
        self.base = self.files[0][2][0][0]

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


def segs_and_symtab(c, a):
    h = c.read(a, 32)
    ncmds, sizeofcmds = struct.unpack_from('<II', h, 16)
    lc = c.read(a + 32, sizeofcmds)
    o, segs, st = 0, {}, None
    for _ in range(ncmds):
        cmd, size = struct.unpack_from('<II', lc, o)
        if size < 8:
            break
        if cmd == LC_SEGMENT_64:
            name = lc[o + 8:o + 24].split(b'\0', 1)[0].decode()
            vmaddr, vmsize, fileoff, filesize = struct.unpack_from('<QQQQ', lc, o + 24)
            segs[name] = (vmaddr, vmsize, fileoff, filesize)
        elif cmd == LC_SYMTAB:
            st = struct.unpack_from('<IIII', lc, o + 8)
        o += size
    return segs, st


def globals_of(c, segs, st):
    out = []
    if not st or '__LINKEDIT' not in segs:
        return out
    symoff, nsyms, stroff, strsize = st
    le = segs['__LINKEDIT']
    if nsyms > 2000000 or strsize > 1 << 28:
        return out
    try:
        syms = c.read(le[0] + symoff - le[2], 16 * nsyms)
        strs = c.read(le[0] + stroff - le[2], strsize)
    except KeyError:
        return out
    for k in range(nsyms):
        strx, typ, sect, desc, val = struct.unpack_from('<IBBHQ', syms, 16 * k)
        if (typ & 0xE0) or (typ & 0x0E) != 0x0E or not val or strx >= len(strs):
            continue
        out.append((val, strs[strx:strs.find(b'\0', strx)].decode('utf-8', 'replace')))
    return out


def locals_of(main, base, want):
    """{image header address: [(value, name)]} for the images in want, from <main>.symbols"""
    out = {a: [] for a in want}
    try:
        f = open(main + '.symbols', 'rb')
    except OSError:
        return out, 'fără ' + main + '.symbols'
    h = f.read(0x200)
    lso, lss = struct.unpack_from('<QQ', h, 0x48)
    if not lso or not lss:
        return out, '.symbols fără simboluri locale'
    f.seek(lso)
    info = f.read(24)
    nlo, nlc, so, ss, eo, ec = struct.unpack('<6I', info)
    f.seek(lso + eo)
    ents = f.read(16 * ec)
    pick = []
    for width in (16, 12):
        cand = []
        for k in range(ec):
            if width == 16:
                off, start, cnt = struct.unpack_from('<QII', ents, 16 * k)
            else:
                off, start, cnt = struct.unpack_from('<III', ents, 12 * k)
            cand.append((base + off, start, cnt))
        hit = sum(1 for a, _, _ in cand if a in want)
        if hit:
            pick = cand
            break
    f.seek(lso + so)
    strs = f.read(ss)
    for a, start, cnt in pick:
        if a not in want or cnt > 5000000:
            continue
        f.seek(lso + nlo + 16 * start)
        raw = f.read(16 * cnt)
        for k in range(cnt):
            strx, typ, sect, desc, val = struct.unpack_from('<IBBHQ', raw, 16 * k)
            if (typ & 0xE0) or (typ & 0x0E) != 0x0E or not val or strx >= len(strs):
                continue
            out[a].append((val, strs[strx:strs.find(b'\0', strx)].decode('utf-8', 'replace')))
    return out, '%d intrări locale' % ec


def demangle(names):
    tools = [t for t in ('/usr/bin/c++filt', shutil.which('swift-demangle') or '') if t and shutil.which(t)]
    res = list(names)
    for t in tools:
        try:
            r = subprocess.run([t] + (['--simplified'] if 'swift' in t else []), input='\n'.join(res) + '\n',
                               capture_output=True, text=True, timeout=60)
            if r.returncode == 0:
                got = r.stdout.split('\n')
                if len(got) >= len(res):
                    res = got[:len(res)]
        except Exception:
            pass
    return res


def main():
    main_, err, out = sys.argv[1], sys.argv[2], sys.argv[3]
    text = open(err, encoding='utf-8', errors='replace').read().split('\n')
    rx = re.compile(r'\(([^()+, ]+)\+0x([0-9a-f]+), file vmaddr 0x([0-9a-f]+)\)')
    addrs = []
    for l in text:
        for m in rx.finditer(l):
            addrs.append(int(m.group(3), 16))
    if not addrs:
        open(out, 'w').write('nicio adresă oaspete în raport\n')
        print('  nicio adresă oaspete în raport')
        return
    c = Cache(main_)
    imgs = c.images()
    ranges = []
    seen = set()
    for p, a in imgs:
        if a in seen:
            continue
        seen.add(a)
        try:
            segs, st = segs_and_symtab(c, a)
        except Exception:
            continue
        t = segs.get('__TEXT')
        if t:
            ranges.append((t[0], t[0] + t[1], p, a, segs, st))
    ranges.sort()
    starts = [r[0] for r in ranges]
    owner = {}
    for x in set(addrs):
        i = bisect.bisect_right(starts, x) - 1
        if i >= 0 and x < ranges[i][1]:
            owner[x] = ranges[i]
    want = {r[3] for r in owner.values()}
    loc, why = locals_of(main_, c.base, want)
    tables = {}
    for r in owner.values():
        if r[3] in tables:
            continue
        syms = sorted(set(globals_of(c, r[4], r[5]) + loc.get(r[3], [])))
        tables[r[3]] = ([v for v, _ in syms], [n for _, n in syms])
    named = {}
    for x, r in owner.items():
        vals, names = tables[r[3]]
        i = bisect.bisect_right(vals, x) - 1
        named[x] = (r[2].split('/')[-1], names[i] if i >= 0 else '?', x - vals[i] if i >= 0 else x - r[0])
    order = sorted(named)
    dm = dict(zip(order, demangle([named[x][1] for x in order])))
    lines = ['simboluri: %s; %d adrese oaspete, %d numite' % (why, len(set(addrs)), len(named))]
    for l in text:
        if rx.search(l):
            def sub(m):
                x = int(m.group(3), 16)
                if x not in named:
                    return m.group(0)
                img, _, d = named[x]
                return '(%s`%s+%#x)' % (img, dm.get(x, named[x][1])[:220], d)
            lines.append(rx.sub(sub, l))
    open(out, 'w').write('\n'.join(lines) + '\n')
    print('\n'.join(lines[:80]))


if __name__ == '__main__':
    main()
