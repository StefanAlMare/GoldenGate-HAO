#!/usr/bin/env python3
"""GG-USDZ-R1 — read-only census of one image of the arm64e dyld shared cache (GG-ISS-032).
r2 (09.12.2026, mandatul R8 §4.2): imaginea se alege după CALEA EXACTĂ din cache. r1 lua prima potrivire a unui
subșir, iar pentru „CoreUSDEdit” a analizat .../CoreUSDEdit.framework/Versions/A/Libraries/SpatialSync.dylib în locul
binarului principal. Un argument care nu începe cu „/” este acceptat doar dacă numește UN SINGUR binar (numele de
bază egal); altfel scriptul se oprește și listează candidații. Dependențele LC_LOAD_* sunt verificate una câte una:
prezente în cache-ul arm64e (cale exactă), prezente în cache-ul nativ x86_64 al acestui Mac.

Usage: gg_dsc_imports_r2.py <cache main file> <exact image path | unique basename> <out.tsv>
Prints: the image, its dependencies (LC_LOAD_*), its imported symbols per library (undefined
externals of its symbol table), classified by the C++ ABI risk at the arm64/x86_64 boundary:
  RTTI     __ZTI* / __ZTS* of another library (derives from, catches or dynamic_casts a native class)
  VTABLE   __ZTV* of another library (constructs or derives from a native polymorphic class)
  STRING   a std::string in the signature (libc++ layouts differ)
  VEC      std::vector<std::string>
  TYPEINFO std::type_info in the signature
  FUNC     std::function
  SHPTR    std::shared_ptr / weak_ptr
  VTVALUE  VtValue / VtDictionary (OpenUSD containers holding std::string / type_info)
  CXX      any other C++ symbol, C  a C symbol
Writes every import as <library> TAB <class> TAB <mangled> TAB <demangled> to out.tsv.
Nothing is written anywhere else; the cache is only read."""
import glob
import os
import struct
import subprocess
import sys

LC_REQ_DYLD = 0x80000000
LC_SEGMENT_64, LC_SYMTAB, LC_DYSYMTAB = 0x19, 0x2, 0xB
LOADS = {0xC: 'load', 0x18 | LC_REQ_DYLD: 'weak', 0x1F | LC_REQ_DYLD: 'reexport', 0x20: 'lazy', 0x23 | LC_REQ_DYLD: 'upward'}


class Cache:
    def __init__(self, main):
        self.files = []  # (path, fh, [(addr, size, fileoff)])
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

    def cstr(self, addr, lim=4096):
        b = self.read(addr, lim)
        return b.split(b'\0', 1)[0].decode('utf-8', 'replace')

    def images(self):
        ioff, icnt = struct.unpack_from('<II', self.hdr, 448)
        if not icnt:
            ioff, icnt = struct.unpack_from('<II', self.hdr, 24)
        fh = self.h
        out = []
        for k in range(icnt):
            fh.seek(ioff + 32 * k)
            addr, _, _, poff = struct.unpack('<QQQI', fh.read(28))
            fh.seek(poff)
            out.append((fh.read(1024).split(b'\0', 1)[0].decode(), addr))
        return out


def demangle(names):
    try:
        r = subprocess.run(['c++filt', '-_'], input='\n'.join(names), capture_output=True, text=True, timeout=120)
        d = r.stdout.split('\n')
        if len(d) >= len(names):
            return d[:len(names)]
    except Exception:
        pass
    return list(names)


def klass(m, d):
    if m.startswith('__ZTI') or m.startswith('__ZTS'):
        return 'RTTI'
    if m.startswith('__ZTV'):
        return 'VTABLE'
    if 'type_info' in d:
        return 'TYPEINFO'
    if 'vector<std::__1::basic_string' in d:
        return 'VEC'
    if 'basic_string<' in d:
        return 'STRING'
    if 'function<' in d:
        return 'FUNC'
    if 'shared_ptr<' in d or 'weak_ptr<' in d:
        return 'SHPTR'
    if 'VtValue' in d or 'VtDictionary' in d:
        return 'VTVALUE'
    return 'CXX' if m.startswith('__Z') else 'C'


def main():
    main_file, sub, out = sys.argv[1], sys.argv[2], sys.argv[3]
    c = Cache(main_file)
    imgs = c.images()
    if sub.startswith('/'):
        hits = [(p, a) for p, a in imgs if p == sub]
    else:
        hits = [(p, a) for p, a in imgs if os.path.basename(p) == sub]
    if len(hits) != 1:
        cand = [p for p, _ in imgs if sub.split('/')[-1] in p]
        raise SystemExit('selecție ambiguă sau absentă pentru „%s” (%d potriviri exacte); candidați: %s' % (
            sub, len(hits), '; '.join(cand[:12]) or 'niciunul'))
    path, base = hits[0]
    present = {p for p, _ in imgs}
    print('imagine', path, 'la', hex(base), '| fișiere cache', len(c.files))
    mh = c.read(base, 32)
    magic, _, _, _, ncmds, sizeofcmds, flags = struct.unpack_from('<IiiIIII', mh)
    lc = c.read(base + 32, sizeofcmds)
    deps, segs, st, dst = [], {}, None, None
    o = 0
    for _ in range(ncmds):
        cmd, size = struct.unpack_from('<II', lc, o)
        if cmd in LOADS:
            noff = struct.unpack_from('<I', lc, o + 8)[0]
            deps.append((LOADS[cmd], lc[o + noff:o + size].split(b'\0', 1)[0].decode()))
        elif cmd == LC_SEGMENT_64:
            name = lc[o + 8:o + 24].split(b'\0', 1)[0].decode()
            vmaddr, vmsize, fileoff = struct.unpack_from('<QQQ', lc, o + 24)
            segs[name] = (vmaddr, vmsize, fileoff)
        elif cmd == LC_SYMTAB:
            st = struct.unpack_from('<IIII', lc, o + 8)
        elif cmd == LC_DYSYMTAB:
            dst = struct.unpack_from('<IIIIII', lc, o + 8)
        o += size
    try:
        import ctypes
        _has = ctypes.CDLL(None)._dyld_shared_cache_contains_path
        _has.restype = ctypes.c_bool
        _has.argtypes = [ctypes.c_char_p]
        native = lambda p: bool(_has(p.encode()))
    except Exception:
        native = lambda p: None
    print('dependențe (%d; nativ = în cache-ul x86_64 al acestui Mac, oaspete = doar arm64e; libc++ e oaspete sub HAO):' % len(deps))
    for kind, n in deps:
        nv = native(n)
        print('  ', kind, n, '| arm64e: %s' % ('da' if n in present else 'NU (cale absentă din cache-ul arm64e)'),
              '| nativ' if nv else '| OASPETE (doar arm64e)' if nv is False else '| ?')
    if not st or '__LINKEDIT' not in segs:
        raise SystemExit('fără LC_SYMTAB / __LINKEDIT')
    symoff, nsyms, stroff, strsize = st
    le_vm, _, le_fo = segs['__LINKEDIT']
    sym_at = le_vm + symoff - le_fo
    str_at = le_vm + stroff - le_fo
    if dst and dst[5]:
        first, count = dst[4], dst[5]   # iundefsym, nundefsym
    else:
        first, count = 0, nsyms
    raw = c.read(sym_at + 16 * first, 16 * count)
    imps = []
    for k in range(count):
        strx, ntype, nsect, ndesc, nval = struct.unpack_from('<IBBHQ', raw, 16 * k)
        if (ntype & 0x0E) != 0 or not (ntype & 1) or strx >= strsize:
            continue
        name = c.cstr(str_at + strx, 2048)
        ordn = (ndesc >> 8) & 0xFF
        lib = deps[ordn - 1][1] if 1 <= ordn <= len(deps) else {0: '(self)', 0xFE: '(dynamic lookup)', 0xFF: '(executable)'}.get(ordn, '?%d' % ordn)
        imps.append((lib, name))
    print('importuri:', len(imps), '(din tabela de simboluri; nundefsym=%s)' % (dst[5] if dst else '?'))
    dem = demangle([n for _, n in imps])
    rows = [(lib, klass(n, d), n, d) for (lib, n), d in zip(imps, dem)]
    with open(out, 'w') as f:
        for r in rows:
            f.write('\t'.join(r) + '\n')
    by = {}
    for lib, k, n, d in rows:
        by.setdefault(os.path.basename(lib), {}).setdefault(k, []).append(d)
    order = ['RTTI', 'VTABLE', 'TYPEINFO', 'VEC', 'STRING', 'VTVALUE', 'FUNC', 'SHPTR', 'CXX', 'C']
    for lib in sorted(by, key=lambda x: -sum(len(v) for v in by[x].values())):
        cl = by[lib]
        print('%-34s %5d  %s' % (lib[:34], sum(len(v) for v in cl.values()),
                                 ' '.join('%s=%d' % (k, len(cl[k])) for k in order if k in cl)))
    for k in order[:8]:
        allk = [(lib, d) for lib in by for d in by[lib].get(k, [])]
        if not allk:
            continue
        print('--- %s (%d), primele 25:' % (k, len(allk)))
        for lib, d in sorted(allk)[:25]:
            print('   %s | %s' % (lib[:20], d[:190]))


if __name__ == '__main__':
    main()
