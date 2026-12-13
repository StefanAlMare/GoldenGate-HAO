#!/usr/bin/env python3
# GG-C2N-VERIF-SEMNATURA R1 · CORE2 · verifică hash-urile de pagină din CodeDirectory (semnătura ad-hoc)
# pentru un Mach-O x86_64 (LC_CODE_SIGNATURE) sau un subcache dyld (antet: codeSignatureOffset/Size la 0x28/0x30).
# Doar citire. Ieșire: 0 = toate paginile corespund, 1 = diferențe, 2 = format necunoscut.
import hashlib, struct, sys

def be32(b, o): return struct.unpack_from('>I', b, o)[0]

def blob_of(data):
    if data[:4] == b'\xcf\xfa\xed\xfe':                       # MH_MAGIC_64
        ncmds = struct.unpack_from('<I', data, 16)[0]; off = 32
        for _ in range(ncmds):
            cmd, size = struct.unpack_from('<II', data, off)
            if cmd == 0x1d:                                    # LC_CODE_SIGNATURE
                o, s = struct.unpack_from('<II', data, off + 8); return o, s, 'Mach-O'
            off += size
        return None
    if data[:6] == b'dyld_v':
        o, s = struct.unpack_from('<QQ', data, 0x28); return o, s, 'subcache dyld'
    return None

def verify(path):
    data = open(path, 'rb').read()
    r = blob_of(data)
    if not r: print(f'{path}: format necunoscut'); return 2
    so, ss, kind = r; sb = data[so:so + ss]
    if be32(sb, 0) != 0xfade0cc0: print(f'{path}: SuperBlob lipsă'); return 2
    bad = 0; checked = 0; cds = 0
    for i in range(be32(sb, 8)):
        typ, bo = struct.unpack_from('>II', sb, 12 + 8 * i)
        if be32(sb, bo) != 0xfade0c02: continue                # CodeDirectory
        cd = sb[bo:]; cds += 1
        hoff = be32(cd, 16); nspecial = be32(cd, 24); ncode = be32(cd, 28); limit = be32(cd, 32)
        hsize, htype = cd[36], cd[37]; pshift = cd[39]
        if cd[8:12] and be32(cd, 8) >= 0x20300:
            lim64 = struct.unpack_from('>Q', cd, 56)[0]
            if lim64: limit = lim64
        hf = {1: hashlib.sha1, 2: hashlib.sha256}.get(htype)
        if not hf: print(f'{path}: tip hash {htype} necunoscut'); return 2
        ps = 1 << pshift if pshift else limit
        for p in range(ncode):
            page = data[p * ps:min((p + 1) * ps, limit)]
            want = cd[hoff + p * hsize:hoff + (p + 1) * hsize]
            got = hf(page).digest()[:hsize]
            checked += 1
            if got != want: bad += 1; print(f'  pagina {p}: diferă')
    print(f'{path}: {kind}, {cds} CodeDirectory, {checked} pagini verificate, {bad} diferite')
    return 1 if bad or not cds else 0

if __name__ == '__main__':
    rc = 0
    for p in sys.argv[1:]: rc = max(rc, verify(p))
    sys.exit(rc)
