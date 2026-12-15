#!/bin/bash
# test-r3.sh CLASIFICATOR — scenarii sintetice pentru gg-aot-clasificare r3 (L13: nume <uuid>-<guest_id>.aot); rulat în container
set -eu; C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); T=$(mktemp -d); cd "$T"; mkdir -p bin aot aot12
python3 -I - <<'PY'
import struct
def macho(p, u):
    lc = struct.pack('<II', 0x1b, 24) + bytes.fromhex(u); open(p, 'wb').write(struct.pack('<IiiIIIII', 0xfeedfacf, 0x0100000c, 2, 2, 1, len(lc), 0, 0) + lc + b'\0' * 64)
def cache(p, u, g):
    h = bytearray(144); h[:8] = b'HAOAOT2\0'; struct.pack_into('<II', h, 8, 11, 144); h[16:32] = bytes.fromhex(u); struct.pack_into('<Q', h, 56, g); open(p, 'wb').write(h)
U1 = '1' * 32; U2 = 'd91748a9fec03379a2e744c359677a93'
macho('bin/P1', U1); macho('bin/P2', U2); macho('bin/P3', U2)
for d in ('aot', 'aot12'): cache(d + '/%s.aot' % U1, U1, 0x11); cache(d + '/%s.aot' % U2, U2, 0x1111)
cache('aot/%s-0000000000002222.aot' % U2, U2, 0x2222)
PY
B=$T/bin; f=0
printf 'hao-aot: [1/3] %s/P1: valid\nhao-aot: [2/3] %s/P2: valid\nhao-aot: [3/3] %s/P3: valid\nhao-aot: 3 valid, 0 missing, 0 stale, 0 not checkable, 0 listed but not present, 0 native\n' $B $B $B > c13; : > m13
perl "$C" c13 m13 "$T/aot" | grep -q 'REZUMAT .* valid=3 stale=0 .* coliziuni=0 .* erori_parser=0 .* fisiere=3 orfane=0 .* nume_guest=1 nume_gresite=0$' && echo "PASS L13: 3 valide, 0 coliziuni, 1 nume guest" || { echo FAIL L13; f=1; }
printf 'hao-aot: [1/3] %s/P1: valid\nhao-aot: [2/3] %s/P2: valid\nhao-aot: [3/3] %s/P3: stale\nhao-aot: 2 valid, 0 missing, 1 stale, 0 not checkable, 0 listed but not present, 0 native\n' $B $B $B > c12
printf 'hao-aot: %s/P3: stale (%s/d91748a9fec03379a2e744c359677a93.aot: guest load commands differ)\n' $B "$T/aot12" > m12
perl "$C" c12 m12 "$T/aot12" | grep -q 'REZUMAT .* coliziuni=1 stale_reale=0 erori_parser=0' && echo "PASS L12: coliziunea VoiceOver recunoscută ca în r2" || { echo FAIL L12; f=1; }
printf 'hao-aot: %s/P3: stale (%s/d91748a9fec03379a2e744c359677a93-0000000000002222.aot: guest load commands differ)\n' $B "$T/aot" > m13s
printf 'hao-aot: [1/3] %s/P1: valid\nhao-aot: [2/3] %s/P2: valid\nhao-aot: [3/3] %s/P3: stale\nhao-aot: 2 valid, 0 missing, 1 stale, 0 not checkable, 0 listed but not present, 0 native\n' $B $B $B > c13s
perl "$C" c13s m13s "$T/aot" | grep -q 'COLIZIUNE d91748a9fec03379a2e744c359677a93 .*fișierul d91748a9fec03379a2e744c359677a93-0000000000002222.aot' && echo "PASS motiv pe numele guest: clasificat pe fișierul numit de HAO" || { echo FAIL guest-motiv; f=1; }
python3 -I -c "
import struct; h=bytearray(144); h[:8]=b'HAOAOT2\0'; h[16:32]=bytes.fromhex('d91748a9fec03379a2e744c359677a93'); struct.pack_into('<Q',h,56,0x4444); open('aot/d91748a9fec03379a2e744c359677a93-0000000000003333.aot','wb').write(h)
open('aot/'+'9'*32+'.aot','wb').write(bytes(144))"
o=$(perl "$C" c13 m13 "$T/aot"); echo "$o" | grep -q '^NUME_GRESIT d91748a9fec03379a2e744c359677a93-0000000000003333.aot' && echo "$o" | grep -q "^ORFAN 9\{32\}\.aot" && echo "$o" | grep -q 'nume_guest=2 nume_gresite=1$' && echo "PASS NUME_GRESIT și ORFAN" || { echo FAIL nume; f=1; }
mv aot/d91748a9fec03379a2e744c359677a93.aot aot/x; mv aot/d91748a9fec03379a2e744c359677a93-0000000000002222.aot aot/y; mv aot/d91748a9fec03379a2e744c359677a93-0000000000003333.aot aot/z
perl "$C" c13 m13 "$T/aot" | grep -q 'EROARE_PARSER .*/P2: valid după hao, dar niciun' && echo "PASS EROARE_PARSER când lipsesc ambele nume" || { echo FAIL parser; f=1; }
[ $f = 0 ] && echo "TEST r3: PASS" || echo "TEST r3: FAIL"
