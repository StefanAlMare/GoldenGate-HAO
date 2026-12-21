#!/usr/bin/env python3
"""MBP91 - proba uneltei de editari pe cache-ul S4 instalat (72C64D87), doar in memorie: nu scrie niciun fisier de cache.
Asaza garda la o adresa libera inventata, calculeaza editarile, le aplica intr-o copie din memorie, le reciteste, apoi strica pe rand
cate un lucru si cere refuz. Folosire: gg_s5_proba.py PRODUCER ISS042_TOOLS FAMILIE_S4 GARDA.dylib"""
import struct
import subprocess
import sys
from pathlib import Path
P, X42, FAM, GUARD = sys.argv[1:5]
sys.path[:0] = [str(Path(P) / 'tools/shared-cache/src'), X42, str(Path(__file__).resolve().parent)]
import gg_s5_edits as e  # noqa: E402
import gg_iss042_exports as x  # noqa: E402
from dyld_rebuild.candidate import CandidateFamily  # noqa: E402

BASE = 0x7ff8280c0000                                     # liber: dupa libGGMetalABI, inaintea maparii urmatoare
head = open(FAM + '/dyld_shared_cache_x86_64', 'rb').read(512)
fam = CandidateFamily(FAM + '/dyld_shared_cache_x86_64', image_count=struct.unpack_from('<I', head, 452)[0], subcache_count=struct.unpack_from('<I', head, 396)[0])
raw = open(GUARD, 'rb').read(); size = (len(raw) + 4095) & ~4095
assert all(m.address + m.size <= BASE or m.address >= BASE + size for f in fam.files for m in f.mappings), 'adresa de proba nu e libera'


class Copie:
    """Familia S4 + garda + editari, fara scriere. Garda e citita plat: segmentele ei au vmaddr = fileoff in __TEXT si __LINKEDIT relativ."""
    def __init__(self):
        self.main, self.files, self.images, self.over = fam.main, fam.files, list(fam.images) + [(e.GUARD, BASE)], {}; self.rau = []
        self.segs = []; pos = 32; self.img = bytearray(raw)
        for _ in range(struct.unpack_from('<I', raw, 16)[0]):
            cmd, n = struct.unpack_from('<II', raw, pos)
            if cmd == 0x19:
                vm, vs, fo, fs = struct.unpack_from('<QQQQ', raw, pos + 24); self.segs.append((BASE + vm, vs, fo, fs)); struct.pack_into('<Q', self.img, pos + 24, BASE + vm)
                for q in range(pos + 72, pos + n, 80): struct.pack_into('<Q', self.img, q + 32, BASE + struct.unpack_from('<Q', raw, q + 32)[0])
            pos += n

    def read(self, a, n):
        if BASE <= a < BASE + (1 << 20):
            for vm, vs, fo, fs in self.segs:
                if vm <= a and a + n <= vm + vs: return bytes(self.img[fo + a - vm:fo + a - vm + n]).ljust(n, b'\0')
            raise KeyError(hex(a))
        b = fam.read(a, n)
        hit = [(k, v) for k, v in self.over.items() if k < a + n and a < k + len(v)] + [(k, v) for k, v in self.rau if a <= k < a + n]
        if hit:
            b = bytearray(b)
            for k, v in hit:
                for i, c in enumerate(v):
                    if a <= k + i < a + n: b[k + i - a] = c
        return bytes(b)

    def locate(self, a, n=1): return fam.locate(a, n)

    def scrie(self, edits):
        for a, _, n in edits: self.over[a] = n


uuid = subprocess.check_output(['/usr/bin/dwarfdump', '--uuid', GUARD], text=True).split()[1]
bad = 0


def refuza(nume, f):
    global bad
    try: f(); print('FAIL  %s: acceptat' % nume); bad += 1
    except e.Refuz as r: print('PASS  refuz la %s: %s' % (nume, r))


c = Copie(); edits, rep = e.plan(c, uuid)
print('PASS  10 editari, %d octeti, in %d fisiere' % (sum(len(n) for _, _, n in edits), len({c_f.path.name for a, _, _ in edits for c_f in [fam.locate(a, 1)[0]]})))
for r in rep['rows']: print('INFO ', r['issue'], r.get('address') or r['field'], r['old'], '->', r['new'], r.get('jump', ''))
refuza('familie needitata, la recitire', lambda: e.check(c, uuid))
c.scrie(edits); print('PASS  recitirea familiei editate:', e.check(c, uuid))
refuza('a doua aplicare', lambda: e.plan(c, uuid))
refuza('alt UUID al garzii', lambda: e.plan(Copie(), '00000000-0000-0000-0000-000000000000'))
for nume, a, n in [('un octet schimbat la apelul Wi-Fi', 0x7ffc0aedc484, 1), ('un octet schimbat in zona Spotlight', 0x7ff927d9cf00, 1), ('alt offset al variabilei', e.IVAR_OFFSET, 1),
                   ('spatiul liber ocupat', e.FREE + 300, 1), ('alta implementare Apple', 0x7ff921a16fd0, 1), ('alt nume de metoda', 0x7ff921a17058, 1), ('alt tip de metoda', 0x7ff921a1705c, 1)]:
    d = Copie(); d.over[a] = bytes([fam.read(a, 1)[0] ^ 0x41]); refuza(nume, lambda: e.plan(d, uuid))
for nume, a in [('salt stricat', e.FREE + 17), ('alta instructiune in salt', e.FREE + 8), ('camp de metoda stricat', 0x7ff921a17060), ('octet strain dupa salturi', e.FREE + 100)]:
    d = Copie(); d.scrie(edits); d.rau = [(a, bytes([d.read(a, 1)[0] ^ 0x41]))]; refuza(nume + ', la recitire', lambda: e.check(d, uuid))
fam.close(); print('GG_S5_EDITARI_PROBA=' + ('FAIL' if bad else 'PASS')); sys.exit(bad != 0)
