#!/usr/bin/env python3
# CORE2 · GG-C2U-08 · GG-C2-ISS-086 · dyld r2
# Pornește DOAR din dyld-ul Apple 26B131 al HAO (sha 2fc4e0d5…), nu din c895e23c (r1), și aplică două editări
# în felia x86_64, apoi rescrie în loc hash-urile paginilor atinse din semnătura ad hoc:
#   1. disk-images-never-unload  (r1): mach_o::Image::dyldNeverUnloads() întoarce true (B0 01 C3 = mov al,1; ret)
#   2. stay-on-disk-dyld         (nou): în start(), saltul care repornește procesul în copia dyld din cache-ul
#      partajat când UUID-ul de pe disc e egal cu cel din cache (75 31 = jne restart) devine NOP (66 90).
#      Fără el, editarea 1 rulează doar câteva microsecunde: dyld sare în copia din cache (needitată), cum arată
#      rapoartele 14.12 (dyld la 0x7ff8…, în regiunea cache-ului, UUID 2d6e2e57… identic cu cel de pe disc).
#      Ramura DYLD_IN_CACHE=1 a instalărilor interne rămâne neatinsă (doar forțare manuală).
# Nimic altceva nu se schimbă: UUID-ul, feliile arm64e/arm64, identificatorul, flag-urile, blob-urile rămân byte cu byte.
# Folosire: gg_c2u_dyld_r2.py <dyld-apple-2fc4e0d5> <dyld-ieșire>
import hashlib, struct, sys

IN_SHA = '2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04'
IDENT  = b'com.apple.darwin.ignition'
EDITS = [
    # (id, offset în felia x86_64 (__TEXT vmaddr 0 = fileoff 0), octeți așteptați, octeți noi)
    ('disk-images-never-unload', 0x89824,
     bytes.fromhex('554889e541574156534883ec484889fbe8'), bytes.fromhex('b001c3')),
    ('stay-on-disk-dyld', 0x1fe4e,
     bytes.fromhex('84db7531e95d010000'), bytes.fromhex('84db6690')),
]

def die(m):
    print('OPRIT:', m); sys.exit(1)

src, dst = sys.argv[1], sys.argv[2]
orig = open(src, 'rb').read()
b = bytearray(orig)
if hashlib.sha256(b).hexdigest() != IN_SHA:
    die('dyld-ul de intrare nu e originalul Apple al HAO (2fc4e0d5…)')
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
for eid, off, find, repl in EDITS:
    if bytes(s[off:off + len(find)]) != find:
        die('locul editării %s nu are octeții așteptați' % eid)
ncmds = struct.unpack_from('<I', s, 16)[0]
off, sigoff, uuid = 32, None, None
for _ in range(ncmds):
    cmd, sz = struct.unpack_from('<II', s, off)
    if cmd == 0x1d:
        sigoff = struct.unpack_from('<I', s, off + 8)[0]
    if cmd == 0x1b:
        uuid = bytes(s[off + 8:off + 24])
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

def page_hash(f, i):
    page = 1 << f['ps']
    return HT[f['ht']](bytes(s[i * page:min((i + 1) * page, f['limit'])])).digest()[:f['hs']]

for cd in cds:
    f = cd_fields(cd)
    ident = bytes(s[cd + f['identOff']:cd + f['identOff'] + len(IDENT) + 1])
    if ident != IDENT + b'\0' or f['flags'] != 0x2:
        die('semnătura nu e ad hoc com.apple.darwin.ignition')
    if f['ht'] not in HT:
        die('tip de hash necunoscut')
    for i in range(f['nCode']):
        slot = cd + f['hashOff'] + i * f['hs']
        if page_hash(f, i) != bytes(s[slot:slot + f['hs']]):
            die('semnătura de intrare nu se verifică la pagina %d' % i)

for eid, off, find, repl in EDITS:
    s[off:off + len(repl)] = repl
touched = {}
for cd in cds:
    f = cd_fields(cd)
    page = 1 << f['ps']
    pages = set()
    for eid, off, find, repl in EDITS:
        pages |= {off // page, (off + len(repl) - 1) // page}
    for i in pages:
        slot = cd + f['hashOff'] + i * f['hs']
        s[slot:slot + f['hs']] = page_hash(f, i)
    for i in range(f['nCode']):
        slot = cd + f['hashOff'] + i * f['hs']
        if page_hash(f, i) != bytes(s[slot:slot + f['hs']]):
            die('verificarea după editare a picat la pagina %d' % i)
    touched[cd] = sorted(pages)
del s
open(dst, 'wb').write(b)
diff = [i for i in range(len(b)) if b[i] != orig[i]]
print('UUID x86_64 (neschimbat):', uuid.hex())
for eid, off, find, repl in EDITS:
    print('editare %-26s felie+%#x  %s -> %s' % (eid, off, find[:len(repl)].hex(), repl.hex()))
print('pagini rescrise per CodeDirectory:', {hex(k): v for k, v in touched.items()})
print('ieșire', hashlib.sha256(b).hexdigest(), len(b), 'B')
print('octeți schimbați:', len(diff), 'în [%#x, %#x]' % (diff[0], diff[-1]) if diff else '')
print('GG_C2U_DYLD_R2=PASS')
