#!/usr/bin/env python3
"""GG-USDZ-R8 r1 (09.12.2026, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §4–§5) — DOAR CITIRE.

Extrage din cache-ul dyld arm64e real (cel citit de HAO) imaginile cerute, pe CALE EXACTĂ, ca analiza căderii r7
(libusd_ms+0x1223ae8, acces la 0xd8) și a constructorilor OpenUSD să se facă pe iMac/în container, fără a mai rula
nimic pe MacBook. Extinde gg_dsc_sym.py (r6): aceeași citire a cache-ului (fișierul principal + subcache-urile),
plus: informația de alunecare (slide info v3/v5, lanțurile de pointeri), arborele de exporturi, LC_FUNCTION_STARTS,
tabela de simboluri a imaginii (globale + importuri), secțiunile (pxrctor/pxrdtor, __mod_init_func/__init_offsets),
și numirea țintelor din afara imaginii: fiecare BL/B, fiecare încărcare ADRP+LDR / ADRP+ADD din cod și fiecare
pointer din segmentele de date ale imaginii este rezolvat la imaginea-proprietar și la exportul EXACT de la acea
adresă (nu „cel mai apropiat simbol”). Insulele de ramificare (mapările __TEXT_STUBS) sunt decodate până la slot.

Folosire: gg_dsc_r8.py <cache arm64e principal> <director de ieșire> [cale_exacta ...]
Fără căi: libusd_ms, CoreUSDEdit (binarul principal, nu Libraries/SpatialSync.dylib), libc++, libdyld.
Scrie doar în <director de ieșire>. Cache-ul este doar citit."""
import bisect
import glob
import hashlib
import os
import struct
import sys
import time
import traceback
from array import array

LC_REQ_DYLD = 0x80000000
LC_SEGMENT_64, LC_SYMTAB, LC_DYSYMTAB, LC_UUID, LC_ID_DYLIB = 0x19, 0x2, 0xB, 0x1B, 0xD
LC_FUNCTION_STARTS, LC_DYLD_INFO, LC_DYLD_INFO_ONLY = 0x26, 0x22, 0x22 | LC_REQ_DYLD
LC_DYLD_EXPORTS_TRIE, LC_DYLD_CHAINED_FIXUPS = 0x33 | LC_REQ_DYLD, 0x34 | LC_REQ_DYLD
LOADS = {0xC: 'load', 0x18 | LC_REQ_DYLD: 'weak', 0x1F | LC_REQ_DYLD: 'reexport', 0x20: 'lazy', 0x23 | LC_REQ_DYLD: 'upward'}
SECT_TYPE = {0: 'regular', 1: 'zerofill', 2: 'cstrings', 3: '4byte_lit', 4: '8byte_lit', 5: 'literal_ptrs',
             6: 'non_lazy_ptrs', 7: 'lazy_ptrs', 8: 'symbol_stubs', 9: 'mod_init_func', 0xA: 'mod_term_func',
             0xB: 'coalesced', 0xC: 'gb_zerofill', 0xD: 'interposing', 0xE: '16byte_lit', 0xF: 'dtrace_dof',
             0x10: 'lazy_dylib_ptrs', 0x11: 'tlv_regular', 0x12: 'tlv_zerofill', 0x13: 'tlv_variables',
             0x14: 'tlv_variable_ptrs', 0x15: 'tlv_init_func_ptrs', 0x16: 'init_func_offsets'}
MAP_TEXT_STUBS = 0x8
DEFAULT = ['/usr/lib/usd/libusd_ms.dylib',
           '/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit',
           '/usr/lib/libc++.1.dylib',
           '/usr/lib/system/libdyld.dylib']
FULL = {'/usr/lib/usd/libusd_ms.dylib', '/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit',
        '/usr/lib/libc++.1.dylib'}
WATCH = ('_dyld_register', '_dyld_image_count', '_dyld_get_image', 'dyld_image_header', 'getsectiondata', 'getsectbyname',
         'getsegbyname', 'dlsym', 'dlopen', 'dladdr', 'dispatch_once', '__cxa_guard', 'pthread_once', '__call_once',
         '_tlv_bootstrap', '__cxa_atexit', '__cxa_thread_atexit', 'objc_', 'os_unfair_lock', 'pthread_key_create',
         'ArchGetProgramName', 'Arch_', 'TfType', 'TfRegistryManager', 'TfDiagnosticMgr', 'PlugRegistry', 'TfSingleton',
         'TfStaticData', 'TfMallocTag', 'Tf_', 'ArchInitConfig', 'Arch_InitConfig', 'Arch_ConstructorEntry')


def u32(b, o):
    return struct.unpack_from('<I', b, o)[0]


def u64(b, o):
    return struct.unpack_from('<Q', b, o)[0]


def uleb(b, i):
    r = s = 0
    while True:
        x = b[i]
        i += 1
        r |= (x & 0x7F) << s
        s += 7
        if x < 0x80:
            return r, i


class Map:
    __slots__ = ('addr', 'size', 'fileoff', 'fh', 'path', 'soff', 'ssize', 'flags', 'initprot', 'si')

    def __init__(self, addr, size, fileoff, fh, path, soff, ssize, flags, initprot):
        self.addr, self.size, self.fileoff, self.fh, self.path = addr, size, fileoff, fh, path
        self.soff, self.ssize, self.flags, self.initprot, self.si = soff, ssize, flags, initprot, None


class Cache:
    def __init__(self, main):
        names = [main] + sorted(p for p in glob.glob(main + '.*')
                                if not p.endswith(('.map', '.symbols', '.atlas', '.json')))
        self.maps, self.files = [], []
        for p in names:
            fh = open(p, 'rb')
            h = fh.read(0x200)
            if not h.startswith(b'dyld_v1'):
                fh.close()
                continue
            moff, mcnt = struct.unpack_from('<II', h, 0x10)
            mwso, mwsc = struct.unpack_from('<II', h, 0x138) if moff >= 0x140 else (0, 0)
            self.files.append((p, fh, h))
            if mwsc:
                fh.seek(mwso)
                raw = fh.read(56 * mwsc)
                for k in range(mwsc):
                    a, s, fo, so, ss, fl, mp, ip = struct.unpack_from('<QQQQQQII', raw, 56 * k)
                    self.maps.append(Map(a, s, fo, fh, p, so, ss, fl, ip))
            else:
                fh.seek(moff)
                raw = fh.read(32 * mcnt)
                for k in range(mcnt):
                    a, s, fo, mp, ip = struct.unpack_from('<QQQII', raw, 32 * k)
                    self.maps.append(Map(a, s, fo, fh, p, 0, 0, 0, ip))
        if not self.files:
            raise SystemExit('nu e un cache dyld: ' + main)
        self.maps.sort(key=lambda m: m.addr)
        self.starts = [m.addr for m in self.maps]
        self.hdr = self.files[0][2]
        self.pages = {}

    def map_of(self, addr):
        i = bisect.bisect_right(self.starts, addr) - 1
        if i >= 0 and addr < self.maps[i].addr + self.maps[i].size:
            return self.maps[i]
        return None

    def read(self, addr, n):
        out = b''
        while n > 0:
            m = self.map_of(addr)
            if not m:
                if out:
                    return out
                raise KeyError(hex(addr))
            k = min(n, m.addr + m.size - addr)
            m.fh.seek(m.fileoff + addr - m.addr)
            out += m.fh.read(k)
            addr += k
            n -= k
        return out

    def cstr(self, addr, lim=1024):
        try:
            return self.read(addr, lim).split(b'\0', 1)[0].decode('utf-8', 'replace')
        except KeyError:
            return '?'

    def images(self):
        ioff, icnt = struct.unpack_from('<II', self.hdr, 448)
        if not icnt:
            ioff, icnt = struct.unpack_from('<II', self.hdr, 24)
        fh = self.files[0][1]
        fh.seek(ioff)
        raw = fh.read(32 * icnt)
        out = []
        for k in range(icnt):
            addr, _, _, poff = struct.unpack_from('<QQQI', raw, 32 * k)
            fh.seek(poff)
            out.append((fh.read(1024).split(b'\0', 1)[0].decode('utf-8', 'replace'), addr))
        return out

    # --- slide info (v3: arm64e până în macOS 13, v5: arm64e de la macOS 14)
    def slide(self, m):
        if m.si is None:
            m.si = False
            if m.ssize:
                m.fh.seek(m.soff)
                b = m.fh.read(m.ssize)
                ver, psz, pcnt = struct.unpack_from('<III', b, 0)
                if ver in (3, 5) and 24 + 2 * pcnt <= len(b):
                    m.si = (ver, psz, u64(b, 16), struct.unpack_from('<%dH' % pcnt, b, 24))
                else:
                    m.si = (ver, psz, 0, None)
        return m.si

    def page_slots(self, m, pi):
        key = (m.addr, pi)
        if key in self.pages:
            return self.pages[key]
        out = {}
        si = self.slide(m)
        if si and si[3] is not None and pi < len(si[3]) and si[3][pi] != 0xFFFF:
            ver, psz = si[0], si[1]
            base = m.addr + pi * psz
            data = self.read(base, min(psz, m.addr + m.size - base))
            off = si[3][pi]
            while off + 8 <= len(data):
                raw = u64(data, off)
                out[base + off] = raw
                nxt = (raw >> 52) & 0x7FF if ver == 5 else (raw >> 51) & 0x7FF
                if not nxt:
                    break
                off += 8 * nxt
        self.pages[key] = out
        return out

    def decode(self, m, raw):
        ver, _, add, _ = self.slide(m)
        if ver == 5:
            off = raw & ((1 << 34) - 1)
            if raw >> 63:
                return add + off, 'auth %s div=%#x addr=%d' % ('DA' if (raw >> 51) & 1 else 'IA', (raw >> 34) & 0xFFFF, (raw >> 50) & 1)
            hi = (raw >> 34) & 0xFF
            return add + off, ('high8=%#x' % hi if hi else 'plain')
        if raw >> 63:
            return add + (raw & 0xFFFFFFFF), 'auth %s div=%#x addr=%d' % (('IA', 'IB', 'DA', 'DB')[(raw >> 49) & 3], (raw >> 32) & 0xFFFF, (raw >> 48) & 1)
        v = raw & ((1 << 51) - 1)
        return ((v & 0x0007F80000000000) << 13) | (v & 0x000007FFFFFFFFFF), 'plain'

    def pointer(self, slot):
        """(țintă, tip, brut) dacă slotul este în lanțul de alunecare, altfel None"""
        m = self.map_of(slot)
        if not m:
            return None
        si = self.slide(m)
        if not si or si[3] is None:
            return None
        raw = self.page_slots(m, (slot - m.addr) // si[1]).get(slot)
        if raw is None:
            return None
        t, k = self.decode(m, raw)
        return t, k, raw


class Image:
    def __init__(self, c, path, base):
        self.c, self.path, self.base = c, path, base
        h = c.read(base, 32)
        magic, cpu, sub, ftype, ncmds, sizeofcmds, flags = struct.unpack_from('<IiiIIII', h)
        if magic != 0xFEEDFACF:
            raise ValueError('magic %#x' % magic)
        self.cpu, self.sub, self.ftype, self.flags = cpu, sub & 0xFFFFFF, ftype, flags
        self.rawlc = c.read(base + 32, sizeofcmds)
        self.segs, self.sects, self.deps = [], [], []
        self.symtab = self.dysymtab = self.fstarts = self.exp = self.uuid = None
        o = 0
        for _ in range(ncmds):
            cmd, size = struct.unpack_from('<II', self.rawlc, o)
            if size < 8:
                break
            lc = self.rawlc[o:o + size]
            if cmd == LC_SEGMENT_64:
                name = lc[8:24].split(b'\0', 1)[0].decode()
                vmaddr, vmsize, fileoff, filesize, maxp, initp, nsects, sflags = struct.unpack_from('<QQQQiiII', lc, 24)
                self.segs.append((name, vmaddr, vmsize, fileoff, filesize, initp))
                for s in range(nsects):
                    q = 72 + 80 * s
                    sn = lc[q:q + 16].split(b'\0', 1)[0].decode()
                    gn = lc[q + 16:q + 32].split(b'\0', 1)[0].decode()
                    addr, ssize, soff, align, reloff, nreloc, fl = struct.unpack_from('<QQIIIII', lc, q + 32)
                    self.sects.append((gn, sn, addr, ssize, fl))
            elif cmd in LOADS:
                noff = u32(lc, 8)
                self.deps.append((LOADS[cmd], lc[noff:].split(b'\0', 1)[0].decode()))
            elif cmd == LC_SYMTAB:
                self.symtab = struct.unpack_from('<IIII', lc, 8)
            elif cmd == LC_DYSYMTAB:
                self.dysymtab = struct.unpack_from('<18I', lc, 8)
            elif cmd == LC_FUNCTION_STARTS:
                self.fstarts = struct.unpack_from('<II', lc, 8)
            elif cmd == LC_DYLD_EXPORTS_TRIE:
                self.exp = struct.unpack_from('<II', lc, 8)
            elif cmd in (LC_DYLD_INFO, LC_DYLD_INFO_ONLY):
                v = struct.unpack_from('<10I', lc, 8)
                if v[9]:
                    self.exp = (v[8], v[9])
            elif cmd == LC_UUID:
                self.uuid = lc[8:24].hex()
            o += size
        self.text = next((s for s in self.segs if s[0] == '__TEXT'), None)
        self.le = next((s for s in self.segs if s[0] == '__LINKEDIT'), None)
        self._exports = None

    def le_addr(self, off):
        return self.le[1] + off - self.le[3]

    def ranges(self):
        return [(s[1], s[1] + s[2]) for s in self.segs if s[0] != '__LINKEDIT' and s[2]]

    def contains(self, a):
        return any(lo <= a < hi for lo, hi in self.ranges())

    def exports(self):
        """[(nume, flags, adresă absolută sau None, alt, import)]"""
        if self._exports is None:
            self._exports = []
            if self.exp and self.le and self.exp[1]:
                b = self.c.read(self.le_addr(self.exp[0]), self.exp[1])
                stack, seen = [(0, b'')], set()
                while stack:
                    node, pre = stack.pop()
                    if node in seen or node >= len(b):
                        continue
                    seen.add(node)
                    ts, i = uleb(b, node)
                    if ts:
                        fl, j = uleb(b, i)
                        nm = pre.decode('utf-8', 'replace')
                        if fl & 0x08:
                            ordn, j = uleb(b, j)
                            k = b.index(b'\0', j)
                            self._exports.append((nm, fl, None, ordn, b[j:k].decode('utf-8', 'replace') or nm))
                        else:
                            off, j = uleb(b, j)
                            other = None
                            if fl & 0x10:
                                other, j = uleb(b, j)
                            self._exports.append((nm, fl, None if (fl & 3) == 2 else self.base + off, other, None))
                    i += ts
                    n = b[i]
                    i += 1
                    for _ in range(n):
                        k = b.index(b'\0', i)
                        e = b[i:k]
                        i = k + 1
                        ch, i = uleb(b, i)
                        stack.append((ch, pre + e))
            self.by_addr = {}
            for nm, fl, a, _, _ in self._exports:
                if a is not None:
                    self.by_addr.setdefault(a, []).append(nm)
        return self._exports

    def name_at(self, a):
        self.exports()
        n = self.by_addr.get(a)
        return '|'.join(sorted(n)) if n else None

    def function_starts(self):
        out = []
        if self.fstarts and self.le and self.text and self.fstarts[1]:
            b = self.c.read(self.le_addr(self.fstarts[0]), self.fstarts[1])
            a, i = self.text[1], 0
            while i < len(b):
                d, i = uleb(b, i)
                if not d:
                    break
                a += d
                out.append(a)
        return out

    def symbols(self):
        """[(tip, valoare, n_desc, nume)]: globale definite și importuri (nedefinite)"""
        out = []
        if not self.symtab or not self.le:
            return out
        symoff, nsyms, stroff, strsize = self.symtab
        if nsyms > 3000000:
            return out
        raw = self.c.read(self.le_addr(symoff), 16 * nsyms)
        sa = self.le_addr(stroff)
        for k in range(nsyms):
            strx, typ, sect, desc, val = struct.unpack_from('<IBBHQ', raw, 16 * k)
            if typ & 0xE0:
                continue
            t = typ & 0x0E
            kind = 'U' if t == 0 and (typ & 1) else 'T' if t == 0x0E else 'A' if t == 2 else 'I' if t == 0xA else '?%#x' % typ
            if kind == 'U' or (typ & 1):
                out.append((kind, val, desc, self.c.cstr(sa + strx, 2048) if strx < strsize else '?'))
        return out


class World:
    def __init__(self, c):
        self.c = c
        self.list = c.images()
        self.img = {}
        rng = []
        for idx, (p, a) in enumerate(self.list):
            try:
                h = c.read(a, 32)
                ncmds, sizeofcmds = struct.unpack_from('<II', h, 16)
                lc = c.read(a + 32, sizeofcmds)
            except KeyError:
                continue
            o = 0
            for _ in range(ncmds):
                cmd, size = struct.unpack_from('<II', lc, o)
                if size < 8:
                    break
                if cmd == LC_SEGMENT_64:
                    nm = lc[o + 8:o + 24].split(b'\0', 1)[0]
                    vmaddr, vmsize = struct.unpack_from('<QQ', lc, o + 24)
                    if nm != b'__LINKEDIT' and vmsize:
                        rng.append((vmaddr, vmaddr + vmsize, idx))
                o += size
        rng.sort()
        self.rng, self.rlo = rng, [r[0] for r in rng]

    def owner(self, a):
        i = bisect.bisect_right(self.rlo, a) - 1
        for j in range(i, max(i - 4, -1), -1):
            lo, hi, idx = self.rng[j]
            if lo <= a < hi:
                return idx
        return None

    def image(self, idx):
        if idx not in self.img:
            p, a = self.list[idx]
            self.img[idx] = Image(self.c, p, a)
        return self.img[idx]

    def name(self, a):
        """(imagine, export exact sau None)"""
        idx = self.owner(a)
        if idx is None:
            m = self.c.map_of(a)
            return ('(în afara imaginilor%s)' % (', insulă __TEXT_STUBS' if m and m.flags & MAP_TEXT_STUBS else '')), None
        try:
            im = self.image(idx)
            return im.path, im.name_at(a)
        except Exception as e:
            return self.list[idx][0], '(imagine ilizibilă: %s)' % e

    def island(self, t):
        try:
            w = struct.unpack('<4I', self.c.read(t, 16))
        except Exception:
            return None
        if (w[0] & 0x9F000000) != 0x90000000:
            return None
        rd, page = w[0] & 31, adrp(t, w[0])
        if (w[1] & 0xFFC00000) == 0xF9400000 and ((w[1] >> 5) & 31) == rd:
            return page + ((w[1] >> 10) & 0xFFF) * 8
        if (w[1] & 0xFF800000) == 0x91000000 and ((w[1] >> 5) & 31) == rd:
            return page + ((w[1] >> 10) & 0xFFF)
        return None


def adrp(pc, w):
    imm = (((w >> 5) & 0x7FFFF) << 2) | ((w >> 29) & 3)
    if imm & (1 << 20):
        imm -= 1 << 21
    return (pc & ~0xFFF) + (imm << 12)


def resolve(wd, im, a):
    """numele țintei a: (proprietar, export, slot-ul prin care trece, tipul pointerului)"""
    m = wd.c.map_of(a)
    slot = kind = None
    if m and m.flags & MAP_TEXT_STUBS and not im.contains(a):
        s = wd.island(a)
        if s is not None:
            p = wd.c.pointer(s)
            if p:
                slot, a, kind = s, p[0], p[1]
        if slot is None:
            return '(insulă __TEXT_STUBS nedecodată)', None, None, None, a
    own, nm = wd.name(a)
    return own, nm, slot, kind, a


def dump_image(wd, im, out, tag, full, log):
    c = wd.c
    L = []
    L.append('imagine %s la %#x | cpu %#x/%#x tip %d flags %#x | uuid %s' % (im.path, im.base, im.cpu, im.sub, im.ftype, im.flags, im.uuid))
    for d in im.deps:
        L.append('  dep %-8s %s' % d)
    for s in im.segs:
        L.append('  seg %-16s %#x +%#x fileoff %#x filesize %#x initprot %d' % s)
    for gn, sn, addr, size, fl in im.sects:
        L.append('  sect %s,%s %#x +%#x tip %s attr %#x' % (gn, sn, addr, size, SECT_TYPE.get(fl & 0xFF, '%#x' % (fl & 0xFF)), fl & 0xFFFFFF00))
    L.append('  symtab %s dysymtab %s function_starts %s exports %s' % (im.symtab, im.dysymtab[:12] if im.dysymtab else None, im.fstarts, im.exp))
    open(os.path.join(out, tag + '.lc.txt'), 'w').write('\n'.join(L) + '\n')
    open(os.path.join(out, tag + '.lc.bin'), 'wb').write(c.read(im.base, 32) + im.rawlc)
    ex = im.exports()
    with open(os.path.join(out, tag + '.exports.tsv'), 'w') as f:
        for nm, fl, a, other, imp in sorted(ex, key=lambda e: (e[2] or 0, e[0])):
            f.write('%s\t%#x\t%s\t%s\t%s\n' % ('%#x' % a if a is not None else '-', fl, nm, '%#x' % other if other else '', imp or ''))
    fs = im.function_starts()
    open(os.path.join(out, tag + '.fstarts.txt'), 'w').write(''.join('%#x\n' % a for a in fs))
    sy = im.symbols()
    with open(os.path.join(out, tag + '.symtab.tsv'), 'w') as f:
        for kind, val, desc, nm in sy:
            o = (desc >> 8) & 0xFF
            lib = im.deps[o - 1][1] if kind == 'U' and 1 <= o <= len(im.deps) else {0: '(self)', 0xFE: '(dynamic)', 0xFF: '(exe)'}.get(o, '') if kind == 'U' else ''
            f.write('%s\t%#x\t%#x\t%s\t%s\n' % (kind, val, desc, nm, lib))
    log('  %s: %d dep, %d seg, %d secțiuni, %d exporturi, %d începuturi de funcții, %d simboluri (%d importuri)' % (
        tag, len(im.deps), len(im.segs), len(im.sects), len(ex), len(fs), len(sy), sum(1 for s in sy if s[0] == 'U')))
    if not full:
        return
    # segmentele, octet cu octet (fără __LINKEDIT)
    with open(os.path.join(out, tag + '.seg.tsv'), 'w') as f:
        for s in im.segs:
            if s[0] == '__LINKEDIT' or not s[2]:
                continue
            fn = '%s.%s.bin' % (tag, s[0].strip('_'))
            b = c.read(s[1], s[2])
            open(os.path.join(out, fn), 'wb').write(b)
            f.write('%s\t%#x\t%#x\t%s\t%s\n' % (s[0], s[1], s[2], fn, hashlib.sha256(b).hexdigest()))
    # pointerii din segmentele de date ale imaginii (lanțurile de alunecare), cu ținta numită
    n = named = 0
    with open(os.path.join(out, tag + '.ptrs.tsv'), 'w') as f:
        for s in im.segs:
            if s[0] in ('__TEXT', '__LINKEDIT') or not s[2]:
                continue
            a = s[1]
            while a < s[1] + s[2]:
                m = c.map_of(a)
                if not m:
                    a += 0x1000
                    continue
                si = c.slide(m)
                psz = si[1] if si else 0x4000
                pi = (a - m.addr) // psz
                for slot, raw in sorted(c.page_slots(m, pi).items()) if si and si[3] is not None else []:
                    if not (s[1] <= slot < s[1] + s[2]):
                        continue
                    t, k = c.decode(m, raw)
                    if im.contains(t):
                        own, nm = 'self', im.name_at(t)
                    else:
                        own, nm, _, _, _ = resolve(wd, im, t)
                    n += 1
                    named += bool(nm)
                    f.write('%#x\t%#x\t%s\t%s\t%s\n' % (slot, t, k, own, nm or ''))
                a = m.addr + (pi + 1) * psz
    log('  %s: %d pointeri în date, %d cu nume exact' % (tag, n, named))
    # codul: ținte în afara imaginii (BL/B, ADRP+LDR, ADRP+ADD), cu numele exact
    code = [x for x in im.sects if (x[4] & 0x80000400) and x[3]]
    refs = 0
    with open(os.path.join(out, tag + '.refs.tsv'), 'w') as f:
        for gn, sn, addr, size, fl in code:
            w = array('I')
            w.frombytes(c.read(addr, size - size % 4))
            if sys.byteorder != 'little':
                w.byteswap()
            nw = len(w)
            for i in range(nw):
                x = w[i]
                op = x & 0xFC000000
                if op == 0x94000000 or op == 0x14000000:
                    imm = x & 0x3FFFFFF
                    if imm & 0x2000000:
                        imm -= 0x4000000
                    t = addr + 4 * i + 4 * imm
                    if im.contains(t):
                        continue
                    own, nm, slot, k, fin = resolve(wd, im, t)
                    f.write('%#x\t%s\t%#x\t%s\t%#x\t%s\t%s\t%s\n' % (addr + 4 * i, 'bl' if op == 0x94000000 else 'b', t,
                                                               '%#x' % slot if slot else '-', fin, own, nm or '', k or ''))
                    refs += 1
                elif (x & 0x9F000000) == 0x90000000:
                    rd = x & 31
                    page = adrp(addr + 4 * i, x)
                    for j in range(i + 1, min(i + 9, nw)):
                        y = w[j]
                        if (y & 0x9F000000) == 0x90000000 and (y & 31) == rd:
                            break
                        if ((y >> 5) & 31) != rd:
                            continue
                        if (y & 0xFFC00000) == 0xF9400000:
                            a, kind = page + ((y >> 10) & 0xFFF) * 8, 'ldr'
                        elif (y & 0xFF800000) == 0x91000000:
                            a, kind = page + (((y >> 10) & 0xFFF) << (12 if y & 0x400000 else 0)), 'add'
                        else:
                            continue
                        if im.contains(a):
                            continue
                        p = c.pointer(a)
                        if p:
                            own, nm = wd.name(p[0])
                            f.write('%#x\t%s-slot\t%#x\t%#x\t%#x\t%s\t%s\t%s\n' % (addr + 4 * j, kind, a, a, p[0], own, nm or '', p[1]))
                        else:
                            own, nm = wd.name(a)
                            f.write('%#x\t%s\t%#x\t-\t%#x\t%s\t%s\t\n' % (addr + 4 * j, kind, a, a, own, nm or ''))
                        refs += 1
    log('  %s: %d referințe din cod în afara imaginii' % (tag, refs))
    # inițializatorii și secțiunile OpenUSD
    with open(os.path.join(out, tag + '.init.tsv'), 'w') as f:
        for gn, sn, addr, size, fl in im.sects:
            t = fl & 0xFF
            if t == 9:
                for k in range(size // 8):
                    p = c.pointer(addr + 8 * k)
                    f.write('mod_init_func\t%#x\t%s\t%s\n' % (addr + 8 * k, '%#x' % p[0] if p else '?', (im.name_at(p[0]) or '') if p else ''))
            elif t == 0x16:
                b = c.read(addr, size)
                for k in range(size // 4):
                    fa = im.base + u32(b, 4 * k)
                    f.write('init_offsets\t%#x\t%#x\t%s\n' % (addr + 4 * k, fa, im.name_at(fa) or ''))
            elif sn.startswith('pxr') or 'ctor' in sn or 'dtor' in sn:
                b = c.read(addr, size)
                for k in range(size // 16):
                    p = c.pointer(addr + 16 * k)
                    ver, prio = struct.unpack_from('<II', b, 16 * k + 8)
                    f.write('%s,%s\t%#x\t%s\tversion=%d priority=%d\t%s\t%s\n' % (gn, sn, addr + 16 * k, '%#x' % p[0] if p else '?(brut %#x)' % u64(b, 16 * k),
                                                                         ver, prio, p[1] if p else '', (im.name_at(p[0]) or '') if p else ''))


def main():
    t0 = time.time()
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    cache, out = sys.argv[1], sys.argv[2]
    want = sys.argv[3:] or DEFAULT
    os.makedirs(out, exist_ok=True)
    rez = open(os.path.join(out, 'rezumat.txt'), 'w')

    def log(s):
        print(s)
        rez.write(s + '\n')
        rez.flush()
    c = Cache(cache)
    log('GG-USDZ-R8 extragere r1: %s, %d fișiere, %d mapări (%d cu slide info, %d __TEXT_STUBS)' % (
        cache, len(c.files), len(c.maps), sum(1 for m in c.maps if m.ssize), sum(1 for m in c.maps if m.flags & MAP_TEXT_STUBS)))
    for m in c.maps:
        si = c.slide(m)
        log('  mapare %#x +%#x %s fl %#x prot %d slide %s' % (m.addr, m.size, os.path.basename(m.path), m.flags, m.initprot,
                                                            'v%d page %#x value_add %#x' % si[:3] if si else '-'))
    wd = World(c)
    log('imagini în cache: %d; intervale de segmente: %d (%.1f s)' % (len(wd.list), len(wd.rng), time.time() - t0))
    with open(os.path.join(out, 'imagini.tsv'), 'w') as f:
        for p, a in wd.list:
            f.write('%#x\t%s\n' % (a, p))
    exact = {p: a for p, a in wd.list}
    for k, path in enumerate(want):
        if path not in exact:
            cand = [p for p, _ in wd.list if os.path.basename(path) in p]
            log('LIPSEȘTE pe cale exactă: %s (candidați după nume: %s)' % (path, ', '.join(cand[:6]) or 'niciunul'))
            continue
        idx = next(i for i, (p, a) in enumerate(wd.list) if p == path)
        tag = ('usd', 'cue', 'cxx', 'dyld')[k] if want is DEFAULT else 'img%d' % k
        try:
            im = wd.image(idx)
            log('== %s: %s la %#x' % (tag, path, im.base))
            dump_image(wd, im, out, tag, path in FULL or want is not DEFAULT, log)
        except Exception:
            log('EROARE la %s:\n%s' % (path, traceback.format_exc()))
    # rezumat: ce atinge OpenUSD din interfața dyld / inițializare
    for tag in ('usd', 'cue'):
        for fn in (tag + '.refs.tsv', tag + '.ptrs.tsv', tag + '.symtab.tsv'):
            p = os.path.join(out, fn)
            if not os.path.exists(p):
                continue
            hits = {}
            for l in open(p):
                for w in WATCH[:16]:
                    if w in l:
                        nm = l.rstrip('\n').split('\t')
                        key = [x for x in nm if w in x][0]
                        hits[key] = hits.get(key, 0) + 1
            log('-- %s: %d nume urmărite' % (fn, len(hits)))
            for key in sorted(hits):
                log('   %5d  %s' % (hits[key], key[:200]))
    log('GG_USDZ_R8_EXTRAGERE=GATA în %.0f s' % (time.time() - t0))


if __name__ == '__main__':
    main()
