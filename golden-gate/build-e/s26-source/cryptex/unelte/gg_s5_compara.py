#!/usr/bin/env python3
"""MBP91 - compara doua familii de cache x86_64, imagine cu imagine, prin adresa (doar citire).
  toate imaginile vechi: aceeasi cale, ordine, adresa si UUID; __TEXT intreg (antet, cod, siruri, liste de metode) octet cu octet;
  segmentele de date: octetii bruti; tabelul de exporturi: octetii.
In antet se ignora numai pozitiile in fisier (se muta cand creste fisierul); adresele, marimile si restul comenzilor se compara.
Diferentele admise se dau ca intervale; orice altceva se raporteaza cu imaginea, sectiunea si adresa."""
import struct
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path


def open_family(main):
    from dyld_rebuild.candidate import CandidateFamily
    head = open(main, 'rb').read(512)
    return CandidateFamily(str(main), image_count=struct.unpack_from('<I', head, 452)[0], subcache_count=struct.unpack_from('<I', head, 396)[0])


def spans(a, b, base):
    out = []
    for i in range(0, len(a), 65536):
        x, y = a[i:i + 65536], b[i:i + 65536]
        if x != y:
            for k in range(len(x)):
                if x[k] != y[k]:
                    p = base + i + k
                    if out and p - out[-1][1] < 8: out[-1][1] = p + 1
                    else: out.append([p, p + 1])
    return out


def pozitii(family, address):
    """Campurile din antet care sunt pozitii in fisier, nu adrese."""
    from dyld_rebuild.cache import commands
    out = []
    for at, cmd, raw in commands(family, address):
        if cmd == 0x19:
            out.append((at + 40, at + 48))
            out += [(at + 72 + 80 * j + 48, at + 72 + 80 * j + 52) for j in range(struct.unpack_from('<I', raw, 64)[0])]
        elif cmd == 2: out += [(at + 8, at + 12), (at + 16, at + 20)]
        elif cmd == 0xb: out += [(at + k, at + k + 4) for k in (32, 40, 48, 56, 64, 72)]
        elif cmd in (0x22, 0x80000022): out += [(at + k, at + k + 4) for k in (8, 16, 24, 32, 40)]
        elif cmd in (0x26, 0x29, 0x1d, 0x1e, 0x2b, 0x2e, 0x39, 0x3a, 0x80000033, 0x80000034): out.append((at + 8, at + 12))
    return out


def compara(new, old, allowed=()):
    import gg_iss042_exports as x
    from dyld_rebuild.cache import commands
    r = dict(images_old=len(old.images), images_new=len(new.images), added=[p for p, _ in new.images[len(old.images):]],
             moved=[p for (p, a), (q, b) in zip(old.images, new.images) if p != q or a != b], uuid=[], text=[], data=[], exports=[], text_bytes=0, data_bytes=0, all=dict(text={}, data={}))
    if r['moved']: return r
    def one(item):
        path, address = item; out = dict(path=path, text=[], data=[], tb=0, db=0, uuid=False, exports=False)
        io, inn = x.image_info(old, address), x.image_info(new, address)
        out['uuid'] = io['uuid'] != inn['uuid']
        out['exports'] = bytes(old.read(io['trie_address'], io['trie_size'])) != bytes(new.read(inn['trie_address'], inn['trie_size']))
        skip = pozitii(old, address)
        for _, cmd, raw in commands(old, address):
            if cmd != 0x19: continue
            name = raw[8:24].rstrip(b'\0').decode(); vm, size = struct.unpack_from('<QQ', raw, 24)
            if name == '__LINKEDIT' or not size: continue
            kind = 'text' if name == '__TEXT' else 'data'
            secs = [(raw[72 + 80 * j:88 + 80 * j].rstrip(b'\0').decode(), *struct.unpack_from('<QQ', raw, 104 + 80 * j)) for j in range(struct.unpack_from('<I', raw, 64)[0])]
            for at in range(vm, vm + size, 1 << 24):
                n = min(1 << 24, vm + size - at)
                try: a, b = bytes(new.read(at, n)), bytes(old.read(at, n))
                except Exception:                   # segment care trece peste o margine de mapare: pe pagini
                    a = b = b''
                    for q in range(at, at + n, 4096):
                        k = min(4096, at + n - q); a += bytes(new.read(q, k)); b += bytes(old.read(q, k))
                out['tb' if kind == 'text' else 'db'] += n
                if a != b:
                    if kind == 'text':
                        a, b = bytearray(a), bytearray(b)
                        for l, h in skip:
                            if at <= l and h <= at + n: a[l - at:h - at] = b[l - at:h - at] = bytes(h - l)
                    for s, e in spans(a, b, at):
                        if any(l <= s and e <= h for l, h in allowed): continue
                        out[kind].append([name, next((c for c, l, z in secs if l <= s < l + z), 'antet/intre sectiuni'), hex(s), e - s])
        return out
    with ThreadPoolExecutor(6) as ex:
        for o in ex.map(one, old.images):
            r['text_bytes'] += o['tb']; r['data_bytes'] += o['db']
            for k in ('text', 'data'):
                if o[k]:
                    r['all'][k][o['path']] = o[k]; r[k].append([o['path'], len(o[k]), sum(d[3] for d in o[k]), o[k][:6]])
            for k in ('uuid', 'exports'):
                if o[k]: r[k].append(o['path'])
    return r


if __name__ == '__main__':                          # PRODUCER ISS042_TOOLS NOU/main VECHI/main
    sys.path[:0] = [str(Path(sys.argv[1]) / 'tools/shared-cache/src'), sys.argv[2]]
    a, b = open_family(sys.argv[3]), open_family(sys.argv[4])
    r = compara(a, b)
    print('imagini', r['images_old'], r['images_new'], 'adaugate', r['added'], 'mutate', len(r['moved']), 'UUID', len(r['uuid']), 'exporturi', r['exports'])
    print('__TEXT comparat %d B, imagini diferite %d' % (r['text_bytes'], len(r['text']))); [print('  T', *v) for v in r['text'][:40]]
    print('date comparate %d B, imagini diferite %d' % (r['data_bytes'], len(r['data']))); [print('  D', *v[:3], v[3][:2]) for v in r['data'][:40]]
