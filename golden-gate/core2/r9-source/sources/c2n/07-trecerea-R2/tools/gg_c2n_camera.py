#!/usr/bin/env python3
# gg_c2n_camera · CORE2 · GG-C2-ISS-077 (= GG-C2-ISS-048 pe primul Core 2): camera USB fără imagine în Golden pe P5Q.
# Cauza dovedită (GG-C2-77): IOUSBHost.framework 26B131 cheamă selectorul 10 (createIOBuffer) al AppleUSBHostFrameworkClient cu 2 scalari,
# iar IOUSBHostFamily 49D040EF din Tahoe (kernelul Golden) așteaptă 1 => kIOReturnBadArgument înainte de alocare, fluxul nu pornește.
# Reparația (aceeași ca R6H/edits/iousbhost-iodata-scalars.json): numărul de scalari devine 1 (mov ecx,2 -> mov ecx,1), sistemic pentru
# orice client IOUSBHost x86_64 din cache. Același număr de octeți; hash-ul paginii din semnătura subcache-ului se actualizează.
# Locul în familia Cryptex C2N-B (R7R4R1 + adaptor fără Intel): dyld_shared_cache_x86_64.04 @0x1c61f05f (același ca R6H, at 476180575).
# Contextul de 13 octeți nu e unic: varianta cu ecx=1 există natural la 0xb41202c (alt apel, urmat de xor r8d,r8d). De aceea
# contextul fixat are 19 octeți (include mov r8,r14 ; mov r9,r12), unic în ambele stări (verificat 13.12.2026 pe c2nb p2).
# uz: gg_c2n_camera.py check|apply|revert DIR_DYLD   (check: 0=original, 10=reparat, altceva=necunoscut/eroare)
import hashlib, mmap, os, struct, sys
FILE = 'dyld_shared_cache_x86_64.04'
CTX_OFF = 0x1c61f05f
OLD = bytes.fromhex('be0a0000004889dab9020000004d89f04d89e1')   # mov esi,10 ; mov rdx,rbx ; mov ecx,2 ; mov r8,r14 ; mov r9,r12
NEW = bytes.fromhex('be0a0000004889dab9010000004d89f04d89e1')   # mov esi,10 ; mov rdx,rbx ; mov ecx,1 ; mov r8,r14 ; mov r9,r12

def state(f):
    f.seek(CTX_OFF); b = f.read(len(OLD))
    return 0 if b == OLD else 1 if b == NEW else -1

def unique(path):
    with open(path, 'rb') as f:
        m = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
        n = 0
        for pat in (OLD, NEW):
            i = m.find(pat)
            while i != -1:
                n += 1; i = m.find(pat, i + 1)
        m.close()
    return n

def cs(f, off, n, fix):
    """0 = hash-urile paginilor atinse corespund; 1 = nu corespund; <0 = format necunoscut. fix=True rescrie hash-urile."""
    f.seek(0); h = f.read(0x200)
    if not h.startswith(b'dyld_v1'): return -1
    cso, css = struct.unpack_from('<QQ', h, 0x28)
    f.seek(cso); sb = f.read(12)
    if len(sb) != 12: return -1
    magic, _, cnt = struct.unpack('>III', sb)
    if magic != 0xfade0cc0: return -1
    bad = 0; seen = 0
    for i in range(cnt):
        f.seek(cso + 12 + 8 * i); _, o = struct.unpack('>II', f.read(8))
        f.seek(cso + o); cd = f.read(44)
        if struct.unpack_from('>I', cd, 0)[0] != 0xfade0c02: continue
        seen += 1
        hoff = struct.unpack_from('>I', cd, 16)[0]; ncode = struct.unpack_from('>I', cd, 28)[0]
        hs, ht, psz = cd[36], cd[37], cd[39]
        if ht != 2 or hs != 32: return -2
        pg = 1 << psz
        for p in range(off // pg, (off + n - 1) // pg + 1):
            if p >= ncode: return -1
            f.seek(p * pg); d = hashlib.sha256(f.read(pg)).digest()
            so = cso + o + hoff + p * 32; f.seek(so); cur = f.read(32)
            if cur != d:
                if fix:
                    f.seek(so); f.write(d); print('   hash pagină %d actualizat' % p)
                else:
                    bad += 1
    if not seen: return -1
    return 1 if bad else 0

def main(a):
    if len(a) != 3 or a[1] not in ('check', 'apply', 'revert'):
        print('uz: gg_c2n_camera.py check|apply|revert DIR_DYLD', file=sys.stderr); return 2
    mode = a[1]; path = os.path.join(a[2], FILE)
    if not os.path.isfile(path): print('lipsește %s' % path); return 3
    with open(path, 'rb' if mode == 'check' else 'r+b') as f:
        s = state(f)
        print('IOUSBHost createIOBuffer (%s @0x%x): %s' % (FILE, CTX_OFF, {0: 'original', 1: 'reparat'}.get(s, 'NECUNOSCUT')))
        if s < 0: print('stare necunoscută: nu scriu'); return 4
        u = unique(path)
        if u != 1: print('contextul apare de %d ori în fișier (trebuie 1): nu scriu' % u); return 4
        if mode == 'check':
            r = cs(f, CTX_OFF, len(OLD), False)
            if r: print('semnătura nu corespunde paginii (cod %d)' % r); return 5
            print('semnătură OK'); return 10 if s == 1 else 0
        want = 1 if mode == 'apply' else 0
        if s == want: print('deja în starea cerută'); return 0
        if cs(f, CTX_OFF, len(OLD), False): print('semnătura nu corespunde înainte de scriere: nu scriu'); return 5
        f.seek(CTX_OFF); f.write(NEW if want else OLD); f.flush()
        if cs(f, CTX_OFF, len(OLD), True) < 0: return 7
        f.flush()
        if state(f) != want or cs(f, CTX_OFF, len(OLD), False): print('citire înapoi eșuată'); return 8
        print('IOUSBHost createIOBuffer: %s ✓' % ('reparat (1 scalar)' if want else 'original (2 scalari)')); return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv))
