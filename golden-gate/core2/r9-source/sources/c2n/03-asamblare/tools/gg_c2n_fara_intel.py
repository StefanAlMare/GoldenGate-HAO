#!/usr/bin/env python3
# GG-C2N-FARA-INTEL · CORE2 · etapa B partea 2 (mandat GG-C2N-R3; decizia proprietar 12.12 18:24: login minim, fără cod Intel).
# Scoate Intel din cele două componente HAO care nu pot fi reconstruite pe iMac, prin aceiași octeți (fără mutări în fișier):
#   identitate  libhao_identity.dylib 0c8c395f (E0) -> fără calea HD4000, fără UUID-ul Intel, fără căutarea clasei MTLIGAccelDevice,
#               fără ramurile de cod Intel (ramura NVIDIA și ramura Metal rămân neschimbate); semnătura ad-hoc: hash-urile paginilor refăcute.
#   adaptor     libGGMetalABI (UUID BAC8CC00) din subcache-ul dyld_shared_cache_x86_64.07 al familiei Cryptex f6812d1a (R7R4R1)
#               -> aceleași ștergeri în render_hook și color_hook; hash-urile paginilor din semnătura subcache-ului refăcute.
# Fiecare modificare verifică octeții vechi. Unealta refuză orice fișier necunoscut. Ieșirea are SHA-ul fixat mai jos.
# Utilizare:  identitate apply <intrare.dylib> <ieșire.dylib> | identitate check <fișier>
#             adaptor apply <dir-familie> | adaptor check <dir-familie sau dir cu dyld_shared_cache_x86_64.07>
#             scan <fișier|dir>...   cod Mach-O: orice urmă Intel GPU = eroare; fișiere de date: listate (informativ)
#             cryptex compara <montare-veche> <montare-nouă> <dir-familie>   (singura diferență admisă: subcache-ul .07)
# check: 10 = modificat (ținta), 0 = original, 3 = necunoscut.
import hashlib, os, struct, sys

NOP = {2: b'\x66\x90', 3: b'\x0f\x1f\x00', 4: b'\x0f\x1f\x40\x00', 5: b'\x0f\x1f\x44\x00\x00',
       6: b'\x66\x0f\x1f\x44\x00\x00', 7: b'\x0f\x1f\x80\x00\x00\x00\x00', 8: b'\x0f\x1f\x84\x00\x00\x00\x00\x00'}
def nops(n):
    out = b''
    while n > 0:
        k = 8 if n >= 10 or n == 8 else (n if n in NOP else n - 2)
        out += NOP[k]; n -= k
    return out

INTEL_PATH = b'/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver'
assert len(INTEL_PATH) == 116
SYM_OLD, SYM_NEW = b'_intel_uuid', b'_removed_id'
assert len(SYM_OLD) == len(SYM_NEW)

ID_IN = '0c8c395f7f5b69c27c98b67d60a9a81d9177ef90232ac7ac738a666b9e10ea85'
ID_OUT = '29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6'
ID_PATCH = [
    # _gg_native_open: comparația cu calea HD4000 (lea; mov; call strcmp; test; je) -> continuă spre deschiderea obișnuită
    (0x64a8, '488d357fa200004c89f7e8199e000085c0740e', nops(19)),
    # _gg_archive_unsupported: objc_lookUpClass("MTLIGAccelDevice") -> r15 = 0
    (0xf959, '488d3d430f0000e8930800004989c7', b'\x45\x31\xff' + nops(12)),
    # încărcarea căii și UUID-ului Intel în r13/rbx (folosite doar pe ramura Intel)
    (0xf980, '4c8d2da70d0000488d1d020a0000', nops(14)),
    # cmp r15,r12; jne -> jmp (clasa Intel nu mai există)
    (0xf9c3, '4d39fc75c8', b'\xeb\xcb' + nops(3)),
    # ramura Intel (owner(cls, cale Intel, UUID Intel)) devine inaccesibilă: int3
    (0xf9c8, '4c89e74c89ee4889dae85afbffff84c074b6', b'\xcc' * 18),
    # owner(getter, cale Intel, UUID Intel) -> continuă direct la verificarea NVIDIA
    (0xfa34, '488d35f30c0000488d154e0900004889dfe8e6faffff84c0751a', nops(26)),
    # date
    (0x10390, 'd5ce0008cae634e990e37f28f989a2cb', b'\0' * 16),  # _intel_uuid
    (0x1072e, INTEL_PATH.hex(), b'\0' * 116),        # calea HD4000
    (0x108a3, b'MTLIGAccelDevice'.hex(), b'\0' * 16),
    (0x16ba0, SYM_OLD.hex(), SYM_NEW),               # numele simbolului local
]

AD_IN = 'e970efef136223f58e6d0c4b6f7bf85ff7dc76962c94ae1e683aedabe073d6d2'
AD_OUT = 'e13b7557ea41238aea2d75f5ec0a0f021b6d47baa697fd21a8d8a5216820ad4e'
AD_PATCH = [
    (0x99221, '488d3584200000488d15210c00004c89ffe8a9fcffff84c0751e', nops(26)),   # render_hook
    (0x996e1, '488d35c41b0000488d15610700004c89ffe8e9f7ffff84c0751e', nops(26)),   # color_hook
    (0x99e50, 'd5ce0008cae634e990e37f28f989a2cb', b'\0' * 16),                     # intel_uuid
    (0x9b2ac, INTEL_PATH.hex(), b'\0' * 116),                                      # calea HD4000
    (0x9eeb7, SYM_OLD.hex(), SYM_NEW),                                             # numele simbolului local
]

def sha(b): return hashlib.sha256(b).hexdigest()
def die(m, rc=2): print('STOP: ' + m); sys.exit(rc)

def superblob_at(d, cs):
    m, l, n = struct.unpack_from('>III', d, cs)
    if m != 0xfade0cc0: die('semnătură necunoscută')
    cds = []
    for i in range(n):
        t, o = struct.unpack_from('>II', d, cs + 12 + 8 * i)
        if struct.unpack_from('>I', d, cs + o)[0] == 0xfade0c02: cds.append(cs + o)
    if not cds: die('fără CodeDirectory')
    return cds

def rehash(d, cs, pages):
    for b in superblob_at(d, cs):
        hashOff, = struct.unpack_from('>I', d, b + 16)
        nCode, codeLimit = struct.unpack_from('>II', d, b + 28)
        hs, ht, pg = d[b + 36], d[b + 37], d[b + 39]
        if (hs, ht) != (32, 2) or pg != 12: die('CodeDirectory neașteptat (hash %d/%d, pagină 2^%d)' % (hs, ht, pg))
        for p in sorted(pages):
            if p >= nCode: die('pagina %d în afara semnăturii' % p)
            lo = p << 12; hi = min(lo + 4096, codeLimit)
            d[b + hashOff + 32 * p: b + hashOff + 32 * p + 32] = hashlib.sha256(bytes(d[lo:hi])).digest()

def verify_pages(d, cs):
    bad = 0
    for b in superblob_at(d, cs):
        hashOff, = struct.unpack_from('>I', d, b + 16)
        nCode, codeLimit = struct.unpack_from('>II', d, b + 28)
        for p in range(nCode):
            lo = p << 12; hi = min(lo + 4096, codeLimit)
            if hashlib.sha256(bytes(d[lo:hi])).digest() != bytes(d[b + hashOff + 32 * p: b + hashOff + 32 * p + 32]): bad += 1
    return bad

def apply(d, plist):
    pages = set()
    for off, old, new in plist:
        if old is not None and bytes(d[off:off + len(new)]).hex() != old: die('octeți vechi diferiți la 0x%x' % off)
        d[off:off + len(new)] = new
        pages.update(range(off >> 12, (off + len(new) - 1 >> 12) + 1))
    return pages

def macho_cs(d):
    ncmds, = struct.unpack_from('<I', d, 16); p = 32
    for _ in range(ncmds):
        cmd, cs = struct.unpack_from('<II', d, p)
        if cmd == 0x1d: return struct.unpack_from('<I', d, p + 8)[0]
        p += cs
    die('fără LC_CODE_SIGNATURE')

def intel_scan(d, lo=0, hi=None):
    b = bytes(d[lo:hi]).lower()
    return [k for k in (b'appleintel', b'hd4000', b'mtligaccel', b'igaccel', b'intel_uuid', b'_intel') if k in b]

# urme Intel GPU (sensibil la majuscule; „Intelligence” Apple nu se potrivește)
INTEL_KEYS = (b'AppleIntel', b'HD4000', b'HD 4000', b'MTLIGAccel', b'IGAccel', b'intel_uuid', b'IntelHD', b'IntelFramebuffer',
              b'IVBVA', b'IvyBridge', b'Ivy Bridge', b'FramebufferCapri')
MACHO = (b'\xcf\xfa\xed\xfe', b'\xca\xfe\xba\xbe', b'\xce\xfa\xed\xfe')

def scan(paths):
    bad = info = n = 0
    files = []
    for p in paths:
        if os.path.isdir(p):
            for r, ds, fs in os.walk(p):
                ds.sort(); files += [os.path.join(r, f) for f in sorted(fs)]
        elif os.path.isfile(p): files.append(p)
        else: die('lipsește ' + p)
    for f in files:
        if os.path.islink(f): continue
        b = open(f, 'rb').read(); n += 1
        hits = sorted({k.decode() for k in INTEL_KEYS if k in b})
        if not hits: continue
        if b[:4] in MACHO: bad += 1; print('  INTEL în cod: %s: %s' % (f, ', '.join(hits)))
        else:
            info += 1; print('  date (informativ): %s: %s' % (f, ', '.join(hits)))
            for line in b.splitlines():
                if any(k in line for k in INTEL_KEYS): print('      ' + line[:160].decode('utf-8', 'replace'))
    print('scan: %d fișiere, cod cu Intel: %d, date cu potriviri: %d' % (n, bad, info))
    return 1 if bad else 0

KEEP = {'.fseventsd', '.Spotlight-V100', '.Trashes'}
def tree(root):
    out = {}
    for r, ds, fs in os.walk(root):
        rel = os.path.relpath(r, root)
        if rel != '.' and rel.split('/')[0] in KEEP: ds[:] = []; continue
        for x in ds + fs:
            q = x if rel == '.' else rel + '/' + x
            if q.split('/')[0] in KEEP: continue
            out[q] = os.lstat(os.path.join(r, x))
    return out

def same(a, b):
    with open(a, 'rb') as x, open(b, 'rb') as y:
        while True:
            p, q = x.read(8 << 20), y.read(8 << 20)
            if p != q: return False
            if not p: return True

def compara(old, new, fam):
    import stat as S
    a, b = tree(old), tree(new); diffs = []; nbytes = 0
    for q in sorted(set(a) | set(b)):
        if q not in a or q not in b: diffs.append((q, 'doar în ' + ('vechi' if q in a else 'nou'))); continue
        x, y = a[q], b[q]
        if (S.S_IFMT(x.st_mode), S.S_IMODE(x.st_mode), x.st_uid, x.st_gid, x.st_size) != (S.S_IFMT(y.st_mode), S.S_IMODE(y.st_mode), y.st_uid, y.st_gid, y.st_size):
            diffs.append((q, 'tip/mod/proprietar/mărime')); continue
        if S.S_ISLNK(x.st_mode):
            if os.readlink(os.path.join(old, q)) != os.readlink(os.path.join(new, q)): diffs.append((q, 'legătură'))
        elif S.S_ISREG(x.st_mode):
            nbytes += x.st_size
            if not same(os.path.join(old, q), os.path.join(new, q)): diffs.append((q, 'conținut'))
    print('cryptex: %d intrări vechi, %d noi, %.1f GB comparați' % (len(a), len(b), nbytes / 1e9))
    for q, why in diffs: print('  diferă: %s (%s)' % (q, why))
    want = [('System/Library/dyld/dyld_shared_cache_x86_64.07', 'conținut')]
    if diffs != want: print('STOP: diferențele nu sunt exact subcache-ul .07'); return 1
    n07 = os.path.join(new, want[0][0])
    if sha(open(n07, 'rb').read()) != AD_OUT or not same(n07, os.path.join(fam, 'dyld_shared_cache_x86_64.07')):
        print('STOP: .07 din Cryptex-ul nou nu e cel fără Intel'); return 1
    print('cryptex: singura diferență = .07 fără Intel (%s) ✓' % AD_OUT[:16]); return 0

def state(d, plist, insha, outsha):
    s = sha(bytes(d))
    if s == insha: return 0
    if outsha and s == outsha: return 10
    if all(bytes(d[o:o + len(n)]) == n for o, _, n in plist): return 10 if outsha is None else 3
    return 3

def main(a):
    if a[:1] == ['scan'] and len(a) > 1: return scan(a[1:])
    if a[:2] == ['cryptex', 'compara'] and len(a) == 5: return compara(a[2], a[3], a[4])
    if len(a) < 3: die('argumente: vezi antetul', 2)
    what, op = a[0], a[1]
    if what == 'identitate':
        d = bytearray(open(a[2], 'rb').read())
        if op == 'check':
            st = state(d, ID_PATCH, ID_IN, ID_OUT); print('identitate: %s (%s)' % ({0: 'originală E0', 10: 'fără Intel', 3: 'necunoscută'}[st], sha(bytes(d))[:16])); return st
        if op != 'apply' or len(a) != 4: die('identitate apply <intrare> <ieșire>')
        if sha(bytes(d)) != ID_IN: die('identitatea nu e 0c8c395f')
        pages = apply(d, ID_PATCH); cs = macho_cs(d); rehash(d, cs, pages)
        if verify_pages(d, cs): die('hash-uri de pagină greșite după refacere')
        left = intel_scan(d)
        if left: die('a rămas Intel: %s' % left)
        if ID_OUT and sha(bytes(d)) != ID_OUT: die('rezultat diferit de cel fixat')
        tmp = a[3] + '.tmp'; open(tmp, 'wb').write(d); os.chmod(tmp, 0o755); os.replace(tmp, a[3])
        print('identitate fără Intel: %s  pagini refăcute %s' % (sha(bytes(d)), sorted(pages))); return 0
    if what == 'adaptor':
        f = a[2] if a[2].endswith('.07') else os.path.join(a[2], 'dyld_shared_cache_x86_64.07')
        d = bytearray(open(f, 'rb').read())
        if op == 'check':
            st = state(d, AD_PATCH, AD_IN, AD_OUT); print('adaptor .07: %s (%s)' % ({0: 'original f6812d1a', 10: 'fără Intel', 3: 'necunoscut'}[st], sha(bytes(d))[:16])); return st
        if op != 'apply': die('adaptor apply <dir-familie>')
        if sha(bytes(d)) != AD_IN: die('.07 nu e cel din f6812d1a (e970efef)')
        pages = apply(d, AD_PATCH); cs, css = struct.unpack_from('<QQ', d, 0x28); rehash(d, cs, pages)
        if verify_pages(d, cs): die('hash-uri de pagină greșite după refacere')
        left = intel_scan(d, 0x94000, 0xa8000)
        if left: die('a rămas Intel în adaptor: %s' % left)
        if AD_OUT and sha(bytes(d)) != AD_OUT: die('rezultat diferit de cel fixat')
        st = os.stat(f); tmp = f + '.tmp'; open(tmp, 'wb').write(d); os.chmod(tmp, st.st_mode & 0o777); os.replace(tmp, f)
        print('adaptor fără Intel: %s  pagini refăcute %s' % (sha(bytes(d)), sorted(pages))); return 0
    die('componentă necunoscută: ' + what)

if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
