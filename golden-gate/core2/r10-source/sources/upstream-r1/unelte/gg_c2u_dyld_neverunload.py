#!/usr/bin/env python3
# CORE2 · GG-C2U-04 · GG-C2-ISS-086
# Editează dyld-ul HAO (26B131, felia x86_64): mach_o::Image::dyldNeverUnloads() întoarce true
# (B0 01 C3 = mov al,1; ret), apoi actualizează în loc hash-ul paginii atinse din semnătura ad hoc.
# Nimic altceva nu se schimbă: feliile arm64e/arm64, identificatorul, flag-urile, blob-urile rămân byte cu byte.
# Folosire: gg_c2u_dyld_neverunload.py <dyld-intrare> <dyld-ieșire>
import hashlib, struct, sys

IN_SHA   = '2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04'
FN_OFF   = 0x89824   # __ZNK6mach_o5Image16dyldNeverUnloadsEv în felia x86_64 (__TEXT vmaddr 0 = fileoff 0)
FIND     = bytes.fromhex('554889e5415741565348 83ec484889fbe8'.replace(' ', ''))
REPL     = bytes.fromhex('b001c3')
IDENT    = b'com.apple.darwin.ignition'

def die(m):
    print('OPRIT:', m); sys.exit(1)

src, dst = sys.argv[1], sys.argv[2]
b = bytearray(open(src, 'rb').read())
if hashlib.sha256(b).hexdigest() != IN_SHA:
    die('dyld-ul de intrare nu e cel de pe P5Q (2fc4e0d5…)')
magic, n = struct.unpack_from('>II', b, 0)
if magic != 0xcafebabe:
    die('nu e fișier fat')
x86 = None
for i in range(n):
    cpu, sub, off, size, align = struct.unpack_from('>iiIII', b, 8 + 20 * i)
    if cpu == 0x01000007:
        x86 = (off, size)
if not x86:
    die('lipsește felia x86_64')
base, ssize = x86
s = memoryview(b)[base:base + ssize]
if bytes(s[FN_OFF:FN_OFF + len(FIND)]) != FIND:
    die('prologul dyldNeverUnloads nu e cel așteptat')
# semnătura
ncmds = struct.unpack_from('<I', s, 16)[0]
off, sigoff, sigsize = 32, None, None
for _ in range(ncmds):
    cmd, sz = struct.unpack_from('<II', s, off)
    if cmd == 0x1d:
        sigoff, sigsize = struct.unpack_from('<II', s, off + 8)
    off += sz
if sigoff is None:
    die('felia nu are semnătură')
sm, sl, sc = struct.unpack_from('>III', s, sigoff)
cds = []
for k in range(sc):
    t, o = struct.unpack_from('>II', s, sigoff + 12 + 8 * k)
    if t == 0 or 0x1000 <= t < 0x1005:
        cds.append(sigoff + o)
if not cds:
    die('nicio CodeDirectory')
HT = {1: hashlib.sha1, 2: hashlib.sha256}

def cd_fields(cd):
    ver, flags, hashOff, identOff, nSpecial, nCode, codeLimit, hs, ht, plat, ps = struct.unpack_from('>IIIIIIIBBBB', s, cd + 8)
    return dict(flags=flags, hashOff=hashOff, identOff=identOff, nCode=nCode, limit=codeLimit, hs=hs, ht=ht, ps=ps)

for cd in cds:
    f = cd_fields(cd)
    ident = bytes(s[cd + f['identOff']:cd + f['identOff'] + len(IDENT) + 1])
    if ident != IDENT + b'\0' or f['flags'] != 0x2:
        die('semnătura nu e ad hoc com.apple.darwin.ignition')
    if f['ht'] not in HT:
        die('tip de hash necunoscut')
    page = 1 << f['ps']
    # înainte de editare: toate paginile trebuie să se potrivească
    for i in range(f['nCode']):
        d = HT[f['ht']](bytes(s[i * page:min((i + 1) * page, f['limit'])])).digest()[:f['hs']]
        slot = cd + f['hashOff'] + i * f['hs']
        if d != bytes(s[slot:slot + f['hs']]):
            die('semnătura de intrare nu se verifică la pagina %d' % i)

s[FN_OFF:FN_OFF + 3] = REPL
for cd in cds:
    f = cd_fields(cd)
    page = 1 << f['ps']
    for i in {FN_OFF // page, (FN_OFF + 2) // page}:
        d = HT[f['ht']](bytes(s[i * page:min((i + 1) * page, f['limit'])])).digest()[:f['hs']]
        slot = cd + f['hashOff'] + i * f['hs']
        s[slot:slot + f['hs']] = d
    for i in range(f['nCode']):
        d = HT[f['ht']](bytes(s[i * page:min((i + 1) * page, f['limit'])])).digest()[:f['hs']]
        slot = cd + f['hashOff'] + i * f['hs']
        if d != bytes(s[slot:slot + f['hs']]):
            die('verificarea după editare a picat la pagina %d' % i)
del s
open(dst, 'wb').write(b)
orig = open(src, 'rb').read()
diff = [i for i in range(len(b)) if b[i] != orig[i]]
print('ieșire', hashlib.sha256(b).hexdigest(), len(b), 'B')
print('octeți schimbați:', len(diff), 'în [%#x, %#x]' % (diff[0], diff[-1]) if diff else '')
print('GG_C2U_04=PASS')
