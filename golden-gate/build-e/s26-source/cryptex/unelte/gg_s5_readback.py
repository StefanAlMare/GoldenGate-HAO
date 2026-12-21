#!/usr/bin/env python3
"""MBP91 - Cryptex S5, pasul 3: familia noua fata de familia S4 instalata (72C64D87). PASS numai daca:
  1 fisierele sunt complete si fiecare semnatura e valabila, pagina cu pagina;
  2 singura imagine noua e libGGAVCGuard, la coada; toate cele 3946 vechi au aceeasi adresa, acelasi UUID si aceleasi exporturi
    (deci si redirectionarile S4 Metal, pthread, libSystem.B, MTLCompiler);
  3 __TEXT si datele tuturor imaginilor vechi sunt identice, in afara celor 10 editari S5 si a tabelelor ObjC/Swift refacute de producator
    (numai sectiunile numite in TABELE, numarate in raport);
  4 cele 10 editari se citesc inapoi pornind de la tabelul de metode, iar garda din cache e cea construita;
  5 cele 24 de sloturi de interpunere sunt exact cele din S4, cu aceleasi tinte.
Folosire: gg_s5_readback.py R5B_READBACK ISS042 PRODUCER UUID_GARDA GARDA.dylib FAMILIE_NOUA FAMILIE_S4 SLOTURI_NOI SLOTURI_S4 RAPORT.json"""
import importlib.util
import json
import mmap
import struct
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

TABELE = {('/usr/lib/libobjc.A.dylib', '__objc_opt_ro'), ('/usr/lib/libobjc.A.dylib', '__OBJC_RO'), ('/usr/lib/libobjc.A.dylib', '__OBJC_RW'),
          ('/usr/lib/libswiftPrespecialized.dylib', '__const')}


class Fail(Exception): pass


def need(ok, t):
    if not ok: raise Fail(t)


def familie(new, old, uuid, guard_file):
    """Punctele 2-4; primeste doua familii deschise, ca sa poata fi probata si pe o familie din memorie."""
    import gg_iss042_exports as x
    import gg_s5_compara as c
    import gg_s5_edits as e
    from dyld_rebuild.cache import commands
    out = {}
    g, _ = e.targets(new, uuid)
    _, rep = e.plan_ranges(new)
    r = c.compara(new, old, [tuple(t) for t in rep])
    need(r['images_old'] == 3946 and r['images_new'] == 3947 and r['added'] == [e.GUARD], 'imagini: %s %s %s' % (r['images_old'], r['images_new'], r['added']))
    need(not r['moved'] and not r['uuid'] and not r['exports'], 'imagini mutate/UUID/exporturi: %s %s %s' % (r['moved'][:3], r['uuid'][:3], r['exports'][:3]))
    tabele, rau = [], []
    for kind in ('text', 'data'):
        for path, n, size, rows in r[kind]:
            own = all((path, d[1]) in TABELE or (path, d[0]) in TABELE for d in r['all'][kind][path])
            (tabele if own else rau).append([path, n, size, rows[:3]])
    out['2_3_comparatie'] = dict(text_octeti=r['text_bytes'], date_octeti=r['data_bytes'], tabele=tabele, diferite=rau[:20])
    need(not rau, 'imagini diferite in afara editarilor: %s' % rau[:4])
    out['4_editari'] = e.check(new, uuid)
    data = Path(guard_file).read_bytes(); pos, same = 32, 0
    live = {}
    for _, cmd, raw in commands(new, g['address']):
        if cmd == 0x19:
            for j in range(struct.unpack_from('<I', raw, 64)[0]):
                s = raw[72 + 80 * j:152 + 80 * j]; live[s[:16].rstrip(b'\0')] = struct.unpack_from('<QQI', s, 32) + (struct.unpack_from('<I', s, 64)[0],)
    for _ in range(struct.unpack_from('<I', data, 16)[0]):
        cmd, n = struct.unpack_from('<II', data, pos)
        if cmd == 0x19:
            for j in range(struct.unpack_from('<I', data, pos + 64)[0]):
                q = pos + 72 + 80 * j; name = data[q:q + 16].rstrip(b'\0'); _, size, off = struct.unpack_from('<QQI', data, q + 32); flags = struct.unpack_from('<I', data, q + 64)[0]
                need(name in live and live[name][1] == size, 'sectiunea garzii difera: %s' % name)
                need(flags & 0xff not in (9, 10, 13, 17, 18, 19, 20, 21, 22) and not name.startswith(b'__objc_'), 'garda are constructor, TLS, interpunere sau ObjC: %s' % name)
                if name in (b'__cstring', b'__const', b'__oslogstring') and data[pos + 8:pos + 24].rstrip(b'\0') == b'__TEXT':
                    need(bytes(new.read(live[name][0], size)) == data[off:off + size], 'continut diferit in ' + name.decode())
                if name == b'__text':
                    a, b = bytes(new.read(live[name][0], size)), data[off:off + size]; same = sum(p != q for p, q in zip(a, b))
        pos += n
    out['4_garda'] = dict(adresa=hex(g['address']), uuid=g['uuid'], text_octeti_relocati=same)
    return out


def sloturi(a, b):
    need(len(a) == len(b) == 24, 'sloturi: %d si %d, nu 24' % (len(a), len(b)))
    key = lambda L: sorted((s['symbol'], s['location'], s['kind'], s['implementation'], s['interposed_by'], s['addend']) for s in L)
    need(key(a) == key(b), 'sloturile de interpunere difera de S4')
    return 24


def semnatura(path):
    from dyld_rebuild.codesign import inspect
    with open(path, 'rb') as f, mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ) as m: return inspect(m, verify_pages=True)['pages']


def main():
    R5B, ISS042, PRODUCER, UUID, GUARD, NEW, OLD, PN, PO, REPORT = sys.argv[1:11]
    sys.path[:0] = [str(Path(__file__).resolve().parent), ISS042, str(Path(PRODUCER) / 'tools/shared-cache/src')]
    spec = importlib.util.spec_from_file_location('r5b', R5B); rb = importlib.util.module_from_spec(spec); spec.loader.exec_module(rb)
    from gg_s5_compara import open_family
    res = dict(schema=1, kind='GG-MBP91/S5-family-readback', new=NEW, old=OLD, checks={})
    try:
        fn, fo = rb.Family(NEW), rb.Family(OLD)
        res['cache_uuid'] = dict(old=fo.uuid, new=fn.uuid)
        need(fo.uuid.startswith('72c64d87'), 'referinta nu e cache-ul S4 instalat')
        with ThreadPoolExecutor(3) as ex: pages = dict(zip(fn.names, ex.map(lambda n: semnatura(Path(NEW) / n), fn.names)))
        res['checks']['1_semnaturi'] = pages; print('1 fisiere si semnaturi: %d fisiere, %d pagini PASS' % (len(pages), sum(pages.values())), flush=True)
        a, b = open_family(Path(NEW) / rb.BASE), open_family(Path(OLD) / rb.BASE)
        c = familie(a, b, UUID, GUARD); res['checks'].update(c)
        print('2 imagini: 3946 neschimbate ca adresa, UUID si exporturi; una noua PASS')
        print('3 continut: %d B __TEXT si %d B date PASS; tabele refacute: %s' % (c['2_3_comparatie']['text_octeti'], c['2_3_comparatie']['date_octeti'], [t[:3] for t in c['2_3_comparatie']['tabele']]))
        print('4 cele 10 editari recitite, garda la %s PASS' % c['4_garda']['adresa'])
        res['checks']['5_sloturi'] = sloturi(json.loads(Path(PN).read_text()), json.loads(Path(PO).read_text())); print('5 sloturi de interpunere: 24, ca in S4 PASS')
        res['verdict'] = 'PASS'
    except Exception as error:
        res['verdict'], res['reason'] = 'FAIL', '%s: %s' % (type(error).__name__, error); print('diferenta:', res['reason'][:1500])
    Path(REPORT).write_text(json.dumps(res, indent=1) + '\n'); print('GG_S5_READBACK=' + res['verdict']); return res['verdict'] != 'PASS'


if __name__ == '__main__': sys.exit(main())
