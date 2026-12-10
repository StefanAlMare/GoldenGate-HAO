#!/usr/bin/env python3
"""GG-USDZ-R9 recensământ TLV r1 (09.12.2026, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §4–§6, §10) — DOAR CITIRE.

Pentru FIECARE imagine din cache-ul dyld arm64e real (cel citit de HAO) care are variabile thread_local
(__thread_vars, S_THREAD_LOCAL_VARIABLES): șablonul (S_THREAD_LOCAL_REGULAR + ZEROFILL) și fiecare descriptor,
judecate EXACT cu regulile patch-ului 15-DSC-TLV-TEMPLATE r1 (dsc.c + hao_tlv_setup):
  - șablonul trebuie să fie într-un singur segment (altfel hao_dsc_load refuză imaginea);
  - descriptor clasic: offset < mărimea șablonului;
  - descriptor „packed”: offset = mărime << 32 | distanța int32 de la câmpul offset la șablon, cheie = offsetul
    variabilei << 32 | …; admis numai dacă distanța și mărimea numesc exact șablonul și variabila e în el;
  - orice alt descriptor = RESPINS (patch-ul 15 ar opri procesul care încarcă imaginea).
Plus: dacă imaginea are copie nativă în cache-ul x86_64 al acestui Mac (_dyld_shared_cache_contains_path) sau
fișier pe disc; fără nici una, imaginea rulează ca cod oaspete sub HAO și pe R6E, deci TLV-urile ei sunt astăzi
în afara blocului (expunerea reală a defectului, fără 10).
Folosire: gg_tlv_census.py <cache arm64e principal> <fișier .tsv de ieșire>
Ultima linie: GG_TLV_CENSUS=PASS|FAIL ... (FAIL = există imagini pe care 15 le-ar refuza sau opri)."""
import ctypes
import os
import struct
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gg_dsc_r8 import Cache, Image  # noqa: E402  (citirea cache-ului din R8, fixată prin sha în comandă)

S_TLV_REGULAR, S_TLV_ZEROFILL, S_TLV_VARIABLES = 0x11, 0x12, 0x13


def native_probe():
    try:
        lib = ctypes.CDLL('/usr/lib/libSystem.B.dylib')
        f = lib._dyld_shared_cache_contains_path
        f.restype, f.argtypes = ctypes.c_bool, [ctypes.c_char_p]
        return lambda p: bool(f(p.encode()))
    except Exception:
        return None


def judge(c, im):
    """None dacă imaginea nu are descriptori TLV; altfel un dict cu verdictul regulilor 15."""
    vars_ = [s for s in im.sects if (s[4] & 0xFF) == S_TLV_VARIABLES]
    if not vars_:
        return None
    lo, hi, reg_hi, seg, spans = 1 << 64, 0, 0, None, False
    for gn, sn, addr, size, fl in im.sects:
        t = fl & 0xFF
        if t not in (S_TLV_REGULAR, S_TLV_ZEROFILL):
            continue
        s = next((x[0] for x in im.segs if x[1] <= addr and addr + size <= x[1] + x[2]), '?')
        if seg is not None and s != seg:
            spans = True
        seg = s
        lo, hi = min(lo, addr), max(hi, addr + size)
        if t == S_TLV_REGULAR:
            reg_hi = max(reg_hi, addr + size)
    tot = hi - lo if seg is not None else 0
    r = dict(seg=seg or '-', start=lo if seg else 0, total=tot, init=(reg_hi - lo) if reg_hi > lo else 0, spans=spans,
             n=0, classic=0, classic_key=0, packed=0, rejected=0, first_bad='')
    for gn, sn, addr, size, fl in vars_:
        raw = c.read(addr, size - size % 24)
        for k in range(len(raw) // 24):
            _, key, off = struct.unpack_from('<QQQ', raw, 24 * k)
            r['n'] += 1
            if off < tot:
                r['classic'] += 1
                r['classic_key'] += key != 0
                continue
            rel = off & 0xFFFFFFFF
            rel = rel - (1 << 32) if rel & 0x80000000 else rel
            at = addr + 24 * k + 16 + rel
            if tot and off >> 32 == tot and at == lo and key >> 32 < tot:
                r['packed'] += 1
            else:
                r['rejected'] += 1
                if not r['first_bad']:
                    r['first_bad'] = '%#x:{key %#x, offset %#x}' % (addr + 24 * k, key, off)
    return r


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    t0 = time.time()
    c = Cache(sys.argv[1])
    nat = native_probe()
    rows, err = [], 0
    for path, base in c.images():
        try:
            im = Image(c, path, base)
            r = judge(c, im)
        except Exception as e:  # o imagine ilizibilă nu oprește recensământul, dar se numără
            err += 1
            rows.append((path, None, 'eroare de citire: %s' % e))
            continue
        if r is None:
            continue
        if nat is None:
            where = 'necunoscut'
        elif nat(path):
            where = 'nativ'
        elif os.path.exists(path):
            where = 'fisier'
        else:
            where = 'OASPETE'
        rows.append((path, r, where))
    tlv = [x for x in rows if x[1]]
    bad = [x for x in tlv if x[1]['rejected'] or x[1]['spans'] or (x[1]['n'] and not x[1]['total'])]
    with open(sys.argv[2], 'w') as f:
        f.write('cale\tunde\tsegment\tsablon\tmarime\tinit\tdescriptori\tclasic\tclasic_cheie_nenula\tpacked\trespinsi\tpe_mai_multe_segmente\tprimul_respins\n')
        for path, r, where in rows:
            if not r:
                f.write('%s\t-\t-\t-\t-\t-\t-\t-\t-\t-\t-\t-\t%s\n' % (path, where))
                continue
            f.write('%s\t%s\t%s\t%#x\t%#x\t%#x\t%d\t%d\t%d\t%d\t%d\t%d\t%s\n' % (
                path, where, r['seg'], r['start'], r['total'], r['init'], r['n'], r['classic'], r['classic_key'],
                r['packed'], r['rejected'], r['spans'], r['first_bad']))
    def cnt(pred):
        return sum(1 for x in tlv if pred(x))
    print('imagini cu TLV: %d (din %d citite, %d erori de citire) în %.0f s' % (len(tlv), len(c.images()), err, time.time() - t0))
    print('  descriptori: %d clasici (%d cu cheie nenulă), %d packed, %d RESPINȘI' % (
        sum(x[1]['classic'] for x in tlv), sum(x[1]['classic_key'] for x in tlv), sum(x[1]['packed'] for x in tlv),
        sum(x[1]['rejected'] for x in tlv)))
    print('  imagini: %d doar clasic, %d doar packed, %d mixte; %d cu șablon pe mai multe segmente' % (
        cnt(lambda x: x[1]['classic'] and not x[1]['packed']), cnt(lambda x: x[1]['packed'] and not x[1]['classic']),
        cnt(lambda x: x[1]['packed'] and x[1]['classic']), cnt(lambda x: x[1]['spans'])))
    g = [x for x in tlv if x[2] == 'OASPETE']
    print('  rulează ca OASPETE sub HAO și fără 10 (fără copie nativă, fără fișier): %d imagini, %d packed; azi TLV-urile lor sunt în afara blocului' % (
        len(g), sum(1 for x in g if x[1]['packed'])))
    for path, r, where in sorted(g, key=lambda x: x[0])[:60]:
        print('    %s (%d descriptori, %s, șablon %#x)' % (path, r['n'], 'packed' if r['packed'] else 'clasic', r['total']))
    for path, r, where in bad[:20]:
        print('  RESPINS de 15: %s (%s; %s)' % (path, 'șablon pe mai multe segmente' if r['spans'] else
                                               'fără șablon' if not r['total'] else 'descriptor', r['first_bad']))
    v = 'PASS' if not bad and not err else 'FAIL'
    print('GG_TLV_CENSUS=%s imagini_tlv=%d oaspete=%d packed=%d respinse=%d erori=%d' % (
        v, len(tlv), len(g), cnt(lambda x: x[1]['packed']), len(bad), err))


if __name__ == '__main__':
    main()
