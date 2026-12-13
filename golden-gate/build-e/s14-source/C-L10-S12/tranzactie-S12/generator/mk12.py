# mk12.py — S12 = S11 + libhao L9 666f6f2a -> L10 752866dd (GG-HAO-SWIFT-ACFUNCS r1, GG-ISS-068). K1n, identitatea r5i rămân.
# Generează GG-SNAPSHOT-S12.command, GG-S12-Instalare.command și GG-S12-Dupa.command din cele S11 (r2), schimbând doar
# parametrii, textele și, în Dupa, criteriul tehnic GG-ISS-068 (PairVerify în loc de bluetoothd/RPIdentity).
# Folosire: python3 mk12.py <dosar cu cele 3 fișiere S11> <dosar de ieșire> <sha256 GG-SNAPSHOT-S12 (gol la prima trecere)>
import hashlib, os, sys
SRC, DST = sys.argv[1], sys.argv[2]
L9 = '666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f'; L9U = 'FC8BC121-EFBB-301A-8C35-3B483D5624E7'
L10 = '752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7'; L10U = '0B960629-8BE2-3460-8C17-19E2DEC3E8D9'
L10REP = '950068ff625904579de55a70b6963d7adc40c30170059b75e3f87c9b2157a1f6'   # rapoarte/L10-Construire-20261213-010011.txt
L10C = '4196ee0bd4c9dcfd6aacd10aec33b8ed487675484ecd2f0a5c6ab47366e233dd'     # build/L10-candidat.txt
S11SNAP = '41290CA7-AA27-416A-A77B-EAB55C3806CB'
P29 = '4a50cf88'

def rd(n): return open(os.path.join(SRC, n), encoding='utf-8').read()
class T:
    def __init__(self, s): self.s = s
    def rep(self, a, b, n=1):
        c = self.s.count(a); assert c == n, (a[:100], c, n); self.s = self.s.replace(a, b)
    def lines(self, i, j, new):   # înlocuiește liniile i..j (1-based, inclusiv)
        L = self.s.split('\n'); L[i - 1:j] = new.split('\n'); self.s = '\n'.join(L)

# ---------------------------------------------------------------- 1. motorul GG-SNAPSHOT-S12
e = T(rd('GG-SNAPSHOT-S11.command'))
# faza însăși întâi: S11 -> S12 peste tot (Snap-S11, GG_SNAP_S11, VIATA_SNAP_S11, GG-S11-*, S11r1, s11r1); referințele S10 -> S11 vin după
n11 = e.s.count('S11'); n11l = e.s.count('s11')
e.s = e.s.replace('S11', 'S12').replace('s11', 's12')
assert e.s.split('\n')[1].startswith('# GG-SNAPSHOT-S12 r2') and e.s.split('\n')[17] == 'set -u'
e.lines(2, 17, f'''# GG-SNAPSHOT-S12 r1 — tranzacția de sistem a S12 (libhao L10 = L9 + GG-HAO-SWIFT-ACFUNCS r1 [ISS-068]; K1n, r5i rămân),
# pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8/S9/S10/S11 (același mecanism):
#   1. referința = snapshotul S11 41290CA7 (RootTo; GG-S11-Instalare 12.12 16:47; Dupa-S11 74/5/0, cele 5 FAIL = GG-ISS-068, nereparat în L9),
#      fixat aici; lanțul păstrat: 41290CA7, 84C69357 (S10, referința acceptată), C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4,
#      46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: L  usr/lib/hao/libhao.dylib  L9 666f6f2a -> L10 {L10[:8]} (UUID {L10U[:8]}; arbore L9 4195ee07 + 29 SWIFT-ACFUNCS r1 {P29} = c29c81e2;
#                 exporturi identice cu L9; țintele actorilor Swift distributed din cod oaspete vizibile pentru runtime-ul nativ; GG-L10-Construire PASS 65/0)
#              K  usr/lib/hao/libGGKeplerFramebuffer.dylib  K1n a9e66d03 RĂMÂNE. I  usr/lib/hao/libhao_identity.dylib  r5i 68cacc08 RĂMÂNE. Doar verificate.
#      OBJC-GAP r1, symptomsd 6acdb231, libGGGap, Spotlight, ingress, definițiile, if/, lansatorul, trusted-cdhashes: neschimbate, doar verificate.
#      AOT: cheia = LC_UUID libhao, deci cache-urile L9 devin învechite și hao.aot --auto le reface după primul login. Nu se șterge niciun snapshot.
#      KC și EFI: neatinse. modelmanagerd rămâne dezactivat (Data, din S10).
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data, OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, K1, identitatea, macOS în afara căii L de mai sus.
# Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN · --verify
#   · --rollback --approve RTOKEN (calea L ca în 41290CA7, snapshot nou cu conținutul referinței).
# Rapoarte Snap-S12--<mod>-<oră>.txt în ~/Desktop/Golden/GG-SNAPSHOT-S12/rapoarte/. Apelat de GG-ETAPA2/GG-S12-Instalare.command.''')
# a) referințele la S10 ca referință a tranzacției -> S11 (înainte de S11 -> S12)
e.rep('referința 84C69357 = S10;', 'referința 41290CA7 = S11;')
e.rep('B referința (84C69357)', 'B referința (41290CA7)')
e.rep('C calea libhao din 84C69357', 'C calea libhao din 41290CA7')
e.rep('REF_UUID=84C69357-6EE3-4BC4-9DD6-770570F78DB8     # snapshotul S10 (instalat 11.12 23:30, Dupa-S10 68/0/0), RootTo acum',
      f'REF_UUID={S11SNAP}     # snapshotul S11 (instalat 12.12 16:47, Dupa-S11 74/5/0: doar GG-ISS-068), RootTo acum')
e.rep('KEEP_SNAPS="84C69357:S10 ', 'KEEP_SNAPS="41290CA7:S11 84C69357:S10 ')
e.rep('(S12, peste S10)', '(S12, peste S11)')
e.rep('referința = snapshotul S10 $REF_SHORT', 'referința = snapshotul S11 $REF_SHORT')
e.rep('(S10) ---"', '(S11) ---"')
e.rep('nu $REF_SHORT = S10 (starea', 'nu $REF_SHORT = S11 (starea')
e.rep('(starea S10; gol = absent)', '(starea S11; gol = absent)')
e.rep('(starea S10)."', '(starea S11)."')
e.rep('# --- copii independente pe iMac ale fișierelor S10 peste care scrie S12 (referința de rollback rămâne snapshotul 84C69357)',
      '# --- copii independente pe iMac ale fișierelor S11 peste care scrie S12 (referința de rollback rămâne snapshotul 41290CA7)')
e.rep('CP4="$OUT/copii-S10"', 'CP4="$OUT/copii-S11"')
e.rep('log "copie S10 pe iMac', 'log "copie S11 pe iMac')
e.rep('die "copia $b din S10 nu', 'die "copia $b din S11 nu')
e.rep("niciun snapshot de dinainte șters (84C69357, ", "niciun snapshot de dinainte șters (41290CA7, 84C69357, ")
e.rep('libhao din 84C69357, snapshot nou cu continutul S10); Cryptex si Data neatinse de S12', 'libhao din 41290CA7, snapshot nou cu continutul S11); Cryptex si Data neatinse de S12')
# b) libhao curent L6 -> L9 (instalat în S11), nou L9 -> L10
e.rep('CUR_LIBHAO=1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910; CUR_LIB_UUID=C8A4CAEE-E893-3091-85F8-D02464790787   # L6, instalat în S8',
      f'CUR_LIBHAO={L9}; CUR_LIB_UUID={L9U}   # L9, instalat în S11')
e.rep('CUR_LIB_COPY="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L6-1758a308.dylib"   # copia L6 de pe iMac (baza exporturilor la --selftest)',
      'CUR_LIB_COPY="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L9-666f6f2a.dylib"   # copia L9 de pe iMac (fixată de GG-S11-Instalare; baza exporturilor la --selftest)')
e.rep('# --- L: libhao L6 1758a308 -> L9 (GG-ETAPA2/build/L9-candidat.txt: L6 + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2; probele GG-L9-Construire + GG-L9-XUS-Root)',
      '# --- L: libhao L9 666f6f2a -> L10 (GG-ETAPA2/build/L10-candidat.txt: L9 + 29 SWIFT-ACFUNCS r1; proba privată GG-L10-Construire)')
e.rep(f'L_NEW={L9}   # FIXAT: GG_L9_LIBHAO_SHA256', f'L_NEW={L10}   # FIXAT: GG_L10_LIBHAO_SHA256')
e.rep('L_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L9-666f6f2a.dylib"   # copie fixată (o face GG-S12-Instalare din build/libhao-L9.dylib)',
      f'L_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L10-{L10[:8]}.dylib"   # copie fixată (o face GG-S12-Instalare din build/libhao-L10.dylib)')
e.rep(f'L_UUID_NEW={L9U}', f'L_UUID_NEW={L10U}')
e.rep('L_NAME=libhao-L9', 'L_NAME=libhao-L10')
e.rep('# S12: libhao L9', '# S12: libhao L10')

e.rep('(L9: exporturi identice cu L6) ✓"', '(L10: exporturi identice cu L9) ✓"')
e.rep('verificate privat de GG-L9-Construire)', 'verificate privat de GG-L10-Construire)')
e.rep('(libhao L9; K1n și identitate r5i neschimbate;', '(libhao L10; K1n și identitate r5i neschimbate;')
e.rep('C sistem (libhao L9)', 'C sistem (libhao L10)')
REFOK = ('41290CA7', 'instalat în S11', 'fixată de GG-S11-Instalare', 'Motorul S8/S9/S10/S11', '(S12, peste S11)', 'snapshotul S11 $REF_SHORT', '(S11) ---', '= S11 (starea', '(starea S11', 'fișierelor S11 peste', 'copii-S11', 'copie S11 pe', 'din S11 nu', 'continutul S11')
assert 'L9 666f6f2a -> L10' in e.s
for l in e.s.split('\n'):
    if 'S11' in l: assert any(k in l for k in REFOK), l
for bad in ('1758a308', 'C8A4CAEE', 'libhao-L9"', 'L_NAME=libhao-L9\n'):
    assert bad not in e.s, bad
ENG = e.s
os.makedirs(DST, exist_ok=True)
open(os.path.join(DST, 'GG-SNAPSHOT-S12.command'), 'w', encoding='utf-8').write(ENG)
ESHA = hashlib.sha256(ENG.encode('utf-8')).hexdigest()
print('motor', ESHA[:8], 'S11->S12:', n11, n11l)

# ---------------------------------------------------------------- 2. GG-S12-Instalare
i = T(rd('GG-S11-Instalare.command'))
assert i.s.split('\n')[1].startswith('# GG-S11-Instalare r2') and i.s.split('\n')[12] == 'set -u'
i.lines(2, 12, f'''# GG-S12-Instalare r2 — instalarea S12 (libhao L10 = L9 + GG-HAO-SWIFT-ACFUNCS r1 [ISS-068: AirDrop dublură, PairVerify Rapport]), pe iMac,
# din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ. Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S12 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S11 41290CA7: libhao L9 666f6f2a -> L10 {L10[:8]}; K1n a9e66d03 și identitatea r5i 68cacc08 neschimbate.
#   Cryptex (perechea S4 7cf929cb), Data, KC, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse. AOT: refăcut de hao.aot după primul login.
#   Precondiție: GG-L10-Construire 13.12 01:00 (PASS 65/0, ACFUNCS PASS) pe exact L10 de mai sus (raport și candidat fixate prin sha).
#   r2 (01:35): r1 cerea în raport linia GG_L10_CONSTRUIRE=PASS, care e scrisă doar pe ecran; acum: VERDICT PASS + ACF PASS + linia de sfârșit.
# NU atinge: Cryptex, Data, KC, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (41290CA7, 84C69357, C717523B … BE08ECE5 rămân).
# Revenire la S11 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S12-Instalare.command --revenire
#   (GG-SNAPSHOT-S12 --rollback: snapshot nou cu conținutul S11 41290CA7, selectat pentru pornire). S10 rămâne prin GG-S11-Instalare --revenire.
# După pornire: GG-S12-Dupa (AirDrop o singură dată pe iMac și iPhone, PairVerify fără ExecuteDistributedTargetError, transferuri SHA-256, regresii).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S12-<ora>.txt. Linia finală: GG_S12_INSTALARE=PASS|FAIL.''')
i.rep('S="$G/GG-SNAPSHOT-S11/GG-SNAPSHOT-S11.command"; SSHA=28cdca68a2bdec71bfc57df51a700fbfc7214cabbb48f584136d649269721c5a',
      f'S="$G/GG-SNAPSHOT-S12/GG-SNAPSHOT-S12.command"; SSHA={ESHA}')
a = i.s.index('L9B="$R/build/libhao-L9.dylib"'); b = i.s.index('SYS_UUID=')
i.s = i.s[:a] + (f'L10B="$R/build/libhao-L10.dylib"; L10SHA={L10}; L10F="$R/build/libhao-L10-${{L10SHA:0:8}}.dylib"; L10C="$R/build/L10-candidat.txt"; L10CSHA={L10C}\n'
                 f'L10REP="$R/rapoarte/L10-Construire-20261213-010011.txt"; L10REPSHA={L10REP}\n') + i.s[b:]
i.rep('REF_SNAP=84C69357-6EE3-4BC4-9DD6-770570F78DB8', f'REF_SNAP={S11SNAP}')
i.rep('KEEP="84C69357 ', 'KEEP="41290CA7 84C69357 ')
i.rep('echo "=== revenire: GG-SNAPSHOT-S11 --rollback (libhao ca în S10 84C69357, snapshot nou)"', 'echo "=== revenire: GG-SNAPSHOT-S11 --rollback (libhao ca în S11 41290CA7, snapshot nou)"')
i.rep('nimic de revenit (MacBook-ul e pe S10)"', 'nimic de revenit (MacBook-ul e pe S11)"')
i.rep('fin "PASS revenire: snapshot nou cu conținutul S10 84C69357 (K1n + identitatea r5i + libhao L6), selectat pentru pornire"',
      'fin "PASS revenire: snapshot nou cu conținutul S11 41290CA7 (K1n + identitatea r5i + libhao L9), selectat pentru pornire"')
a = i.s.index('grep -qx "GG_L9_LIBHAO_SHA256=$L9SHA" "$L9C"'); b = i.s.index('parola\nsnapl "$DEV"')
i.s = i.s[:a] + '''[[ -f $L10C && $(sha "$L10C") == "$L10CSHA" ]] && grep -qx "GG_L10_LIBHAO_SHA256=$L10SHA" "$L10C" || stop "build/L10-candidat.txt lipsește, diferă (așteptat ${L10CSHA:0:8}) sau nu descrie L10 ${L10SHA:0:8}"
grep -qx 'GG_L10_L_ADD=' "$L10C" && grep -qx 'GG_L10_L_REM=' "$L10C" || stop "L10-candidat: exporturile nu sunt identice cu L9"
grep -qx 'GG_L10_TREE=L9 4195ee07 (L8 42612d45 + 28 XPC-USERSESSION r2 c801dd0d) + 29 SWIFT-ACFUNCS r1 4a50cf88 = c29c81e2' "$L10C" || stop "L10-candidat: nu e arborele L9 + 29 r1 = c29c81e2"
[[ -f $L10REP && $(sha "$L10REP") == "$L10REPSHA" ]] && grep -qx 'REZULTAT L10: PASS=65 FAIL=0 INFO=5' "$L10REP" && grep -qx 'GG_L10_VERDICT=PASS' "$L10REP" \\
  && grep -qx 'GG_L10_ACF=PASS' "$L10REP" && grep -qx 'GG_L10_CONSTRUIRE_END 2026-12-13 01:19:50' "$L10REP" && grep -q "$L10SHA" "$L10REP" || stop "raportul GG-L10-Construire 01:00 lipsește sau diferă (așteptat ${L10REPSHA:0:8}); nu instalez nimic"
echo "  L10: $(basename "$L10REP") PASS 65/0, ACFUNCS PASS ✓; candidatul = L9 + 29 SWIFT-ACFUNCS r1 (c29c81e2), exporturi identice ✓"
pin_copy L10 "$L10B" "$L10SHA" "$L10F"
[[ -f $R/build/libhao-L9-666f6f2a.dylib && $(sha "$R/build/libhao-L9-666f6f2a.dylib") == 666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f ]] || stop "copia fixată libhao-L9-666f6f2a.dylib (baza exporturilor) lipsește sau diferă"
''' + i.s[b:]
i.rep('stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 84C69357 (S10); nu schimb nimic"', 'stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 41290CA7 (S11); nu schimb nimic"')
i.rep('selectat pentru pornire 84C69357 (S10) ✓', 'selectat pentru pornire 41290CA7 (S11) ✓')
i.rep('nimic scris pe disc, MacBook-ul pornește ca înainte (S10)"', 'nimic scris pe disc, MacBook-ul pornește ca înainte (S11)"')
i.rep('echo "=== 3. aplicarea (~3 min): libhao L9 în snapshotul nou"', 'echo "=== 3. aplicarea (~3 min): libhao L10 în snapshotul nou"')
i.rep('referința restaurată. MacBook-ul pornește ca înainte (S10)"', 'referința restaurată. MacBook-ul pornește ca înainte (S11)"')
i.rep('echo "  Snapshot nou: libhao L9 ${L9SHA:0:8} (stiva firului principal păstrată, ISS-071; serviciile per-utilizator cerute din root -> sesiunea consolei, ISS-068); K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."',
      'echo "  Snapshot nou: libhao L10 ${L10SHA:0:8} (țintele actorilor Swift distributed din cod oaspete vizibile pentru runtime-ul nativ, ISS-068); K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."')
# revenirea folosește motorul S12 (după S11 -> S12 de mai jos), cu textul despre S11
n11 = i.s.count('S11'); i.s = i.s.replace('GG-SNAPSHOT-S11', 'GG-SNAPSHOT-S12').replace('Snap-S11', 'Snap-S12').replace('GG_SNAP_S11', 'GG_SNAP_S12') \
    .replace('GG_S11_INSTALARE', 'GG_S12_INSTALARE').replace('Instalare-S11-', 'Instalare-S12-').replace('gg-s11-', 'gg-s12-') \
    .replace('tranzacția S11 înregistrată', 'tranzacția S12 înregistrată').replace('GG-S11-Instalare.command --revenire   (RTOKEN', 'GG-S12-Instalare.command --revenire   (RTOKEN') \
    .replace('GG-ETAPA2/GG-S11-Dupa.command"', 'GG-ETAPA2/GG-S12-Dupa.command"')
rest = [l for l in i.s.split('\n') if 'S11' in l]
for l in rest: assert ('41290CA7' in l or 'GG-S11-Instalare --revenire' in l or 'conținutul S11' in l or '(S11)' in l or 'pe S11' in l or 'S11 41290CA7' in l or 'Revenire la S11' in l or 'S10 rămâne prin GG-S11' in l), l
for bad in ('L9SHA', 'L9REP', 'L9XREP', 'L9C', '84C69357 (S10)'):
    assert bad not in i.s, bad
open(os.path.join(DST, 'GG-S12-Instalare.command'), 'w', encoding='utf-8').write(i.s)
print('instalare', hashlib.sha256(i.s.encode()).hexdigest()[:8])

# ---------------------------------------------------------------- 3. GG-S12-Dupa
d = T(rd('GG-S11-Dupa.command'))
assert d.s.split('\n')[1].startswith('# GG-S11-Dupa r2') and d.s.split('\n')[13] == 'set -u'
d.lines(2, 13, f'''# GG-S12-Dupa r1 — acceptanța S12 (libhao L10 {L10[:8]} = L9 + GG-HAO-SWIFT-ACFUNCS r1 [ISS-068]; K1n, r5i neschimbate),
# după pornirea din snapshotul S12. Fără sudo, fără parolă: nu se instalează și nu se schimbă nimic.
# Rulează pe iMac; MacBook-ul e găsit singur.
#   pas 0  ce a pornit: snapshotul S12, libhao L10 (cu ACFUNCS și XPC-USERSESSION), K1n, r5i și celelalte componente neschimbate
#   pas 0b modelmanagerd rămâne dezactivat (din S10; doar citire)
#   pas 1  AOT: libhao nou, hao.aot --auto reface cache-urile pentru L10 după login (aștept marcajul); pas 1b log stream viu 12 s (GG-ISS-071)
#   pas 2  (proprietar) Găsire; pas 2a GG-ISS-068: AirDrop o singură dată (iMac, iPhone, fereastra redeschisă) și, în aceeași fereastră,
#          PairVerify pe iMac fără ExecuteDistributedTargetError + rapportd pe MacBook fără „threw error”; inventarul XPC-USERSESSION (28 r2);
#          AirDrop în ambele sensuri (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#   pas 2b GT 650M cu K1n-ul instalat: scriere/citire .i16 și MPS Bilinear/Lanczos trebuie PASS (regresie)
#   pas 3  opririle de memorie: modelmanagerd 0; findmylocateagent (informativ, GG-ISS-053)
#   pas 4  rapoarte de crash (și bluetoothd, rapportd, _xpc_api_misuse); pas 5 jurnalul și colectarea
# Revenire libhao: GG-S12-Instalare.command --revenire (discul la iMac). Linia finală: GG_S12_DUPA=PASS|FAIL.''')
d.rep('L9SHA8=666f6f2a; GEN="libhao fc8bc121efbb301a8c353b483d5624e7"', f'L10SHA8={L10[:8]}; GEN="libhao {L10U.replace("-", "").lower()}"')
d.rep('eq /usr/lib/hao/libhao.dylib "$L9SHA8" "libhao L9 activ (L6 + MAINSTACK-KEEP r1 + XPC-USERSESSION r2; cu 06 GENRES-BARE; fără PLANWORD-GUARD și LOWLIMIT)"',
      'eq /usr/lib/hao/libhao.dylib "$L10SHA8" "libhao L10 activ (L9 + SWIFT-ACFUNCS r1; cu 06 GENRES-BARE, MAINSTACK-KEEP, XPC-USERSESSION r2; fără PLANWORD-GUARD și LOWLIMIT)"')
d.rep('''nl=$(r 30 "grep -a -c 'GG-HAO-XPC-USERSESSION' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "XPC-USERSESSION r2 e în libhao-ul pornit (GG-ISS-068)" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește din libhao-ul pornit"''',
      '''nl=$(r 30 "grep -a -c 'GG-HAO-XPC-USERSESSION' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "XPC-USERSESSION r2 e în libhao-ul pornit (păstrat: Găsire)" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește din libhao-ul pornit"
nl=$(r 30 "grep -a -c 'swift acfuncs: %s' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "SWIFT-ACFUNCS r1 e în libhao-ul pornit (GG-ISS-068)" || ko "marcajul SWIFT-ACFUNCS lipsește din libhao-ul pornit"''')
d.rep('echo "=== pas 1: cache-urile AOT pentru L9 (hao.aot --auto, după login)"', 'echo "=== pas 1: cache-urile AOT pentru L10 (hao.aot --auto, după login)"')
d.rep('hao.aot reface cache-urile pentru L9 (marcaj', 'hao.aot reface cache-urile pentru L10 (marcaj')
d.rep('ok "AOT refăcut pentru L9:', 'ok "AOT refăcut pentru L10:')
d.rep('nv "AOT pentru L9 nu s-a terminat', 'nv "AOT pentru L10 nu s-a terminat')
d.rep('fundalul animat ca în S10 (proprietar)', 'fundalul animat ca în S11 (proprietar)')
# pas 2a: fereastra AirDrop (A..Z) în jurul celor trei întrebări
d.rep('''a=$(ask "Pe iMac deschide AirDrop (Finder → AirDrop): MacBook-ul apare O SINGURĂ dată''', '''PA=$(date '+%F %T')
a=$(ask "Pe iMac deschide AirDrop (Finder → AirDrop): MacBook-ul apare O SINGURĂ dată''')
d.rep('''n*) ko "GG-ISS-068: dublura apare după redeschiderea ferestrei AirDrop (proprietar)";; *) nv "GG-ISS-068: AirDrop redeschis";; esac''',
      '''n*) ko "GG-ISS-068: dublura apare după redeschiderea ferestrei AirDrop (proprietar)";; *) nv "GG-ISS-068: AirDrop redeschis";; esac
PZ=$(date '+%F %T')''')
# criteriul tehnic: PairVerify (iMac) + rapportd Distributed (MacBook) în locul bluetoothd/RPIdentity (ipoteza căzută la Sonda12/13)
a = d.s.index('DG="$R/rapoarte/S11-diag-$S"; mkdir -p "$DG"; XU="$DG/xpc-usersession.txt"; BTF="$DG/bluetoothd-rpidentity.txt"')
b = d.s.index('NUS=$(grep -a -c ')
d.s = d.s[:a] + '''DG="$R/rapoarte/S11-diag-$S"; mkdir -p "$DG"; XU="$DG/xpc-usersession.txt"; PVI="$DG/imac-pairverify.txt"; PVM="$DG/mb-rapportd-distributed.txt"
sleep 5
/usr/bin/log show --start "$PA" --end "$(date '+%F %T')" --info --style compact --predicate 'process == "rapportd" AND eventMessage CONTAINS "PairVerify"' 2>/dev/null | grep -a -E '^[0-9]{4}-' > "$PVI"
NE=$(grep -a -c 'PairVerify error: Error Domain=Distributed.ExecuteDistributedTargetError' "$PVI"); NPE=$(grep -a -c 'PairVerify error' "$PVI"); NC=$(grep -a -c 'PairVerify completed successfully' "$PVI")
rs 300 "'$BS'" > "$PVM" <<'RS'
/usr/bin/log show --start "$1" --info --style compact --predicate 'process == "rapportd" AND (eventMessage CONTAINS "threw error" OR eventMessage CONTAINS "not codable" OR eventMessage CONTAINS "Returning singleton")' 2>/dev/null | grep -a -E '^[0-9]{4}-' | head -20000
RS
MT=$(grep -a -c 'threw error' "$PVM"); MN=$(grep -a -c 'not codable' "$PVM"); MS=$(grep -a -c 'Returning singleton' "$PVM")
MTW=$(awk -v a="$PA" -v z="$PZ" 'substr($0,1,19) >= a && substr($0,1,19) <= z' "$PVM" | grep -a -c 'threw error')
inf "iMac, fereastra AirDrop $PA – $PZ: PairVerify reușite $NC, erori $NPE (ExecuteDistributedTargetError $NE)"
grep -a -E 'PairVerify (error|completed)' "$PVI" | tail -4 | cut -c1-200 | sed 's/^/    /'
inf "MacBook, rapportd de la pornire ($BS): apeluri distribuite primite (Returning singleton) $MS, „threw error” $MT ($MTW în fereastra AirDrop), „not codable” $MN"
if [ "$NE" -gt 0 ]; then ko "GG-ISS-068: iMac-ul primește tot ExecuteDistributedTargetError la PairVerify ($NE în fereastra AirDrop)"
elif [ "$NC" -gt 0 ]; then ok "GG-ISS-068: PairVerify pe iMac fără ExecuteDistributedTargetError în fereastra AirDrop ($NC reușite, $NPE alte erori)"
else nv "GG-ISS-068: iMac-ul nu a făcut PairVerify în fereastra AirDrop (0 reușite, 0 ExecuteDistributedTargetError)"; fi
if [ "$MT" -gt 0 ] || [ "$MN" -gt 0 ]; then ko "GG-ISS-068: rapportd pe MacBook: $MT „threw error”, $MN „not codable” de la pornire (ținta distributed tot negăsită)"
elif [ "$MS" -gt 0 ]; then ok "GG-ISS-068: rapportd pe MacBook a executat $MS apeluri distribuite fără „threw error” de la pornire"
else nv "GG-ISS-068: rapportd pe MacBook nu a primit niciun apel distribuit de la pornire"; fi
rs 300 "'$BS'" > "$XU" <<'RS'
/usr/bin/log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG-HAO-XPC-USERSESSION"' 2>/dev/null | grep -a -v -E ' log\\[[0-9]+:' | grep -a -v '^Timestamp' | head -50000
RS
''' + d.s[b:]
d.rep('''echo "GG_S11_ISS068: bluetoothd rapport redirecționat $NRG (prima ${R1:-niciuna}); fetch failed după redirecționare $NFA, după login $NFL, total $NFT; auth tag după $NAA, total $NAT; XPC-USERSESSION $NUS linii, tabel plin $NLA; _xpc_api_misuse ${XMM:-?}"''',
      '''echo "GG_S12_ISS068: iMac PairVerify reușite $NC, ExecuteDistributedTargetError $NE, alte erori $((NPE-NE)); MacBook rapportd apeluri $MS, threw $MT (fereastra $MTW), not codable $MN; XPC-USERSESSION $NUS linii, tabel plin $NLA; _xpc_api_misuse ${XMM:-?}"''')
d.rep('''echo "GG_S11_DUPA=$V  (snapshot ${SNAP:0:8}; libhao L9 $L9SHA8; K1n a9e66d03; r5i 68cacc08)"''', '''echo "GG_S11_DUPA=$V  (snapshot ${SNAP:0:8}; libhao L10 $L10SHA8; K1n a9e66d03; r5i 68cacc08)"''')
d.rep('echo "GG_S11_DUPA r2 start', 'echo "GG_S11_DUPA r1 start')
n11 = d.s.count('S11'); n11l = d.s.count('s11')
d.s = d.s.replace('ca în S11 (proprietar)', 'ca în S1x (proprietar)').replace('S11', 'S12').replace('s11', 's12').replace('ca în S1x (proprietar)', 'ca în S11 (proprietar)')
for bad in ('L9SHA8', 'NRG', 'NFA', 'NFL', 'NFT', 'NAA', 'NAT', 'BTF', 'RPIdentity', 'fc8bc121'):
    assert bad not in d.s, bad
assert 'S11' not in d.s.replace('ca în S11 (proprietar)', ''), [l for l in d.s.split('\n') if 'S11' in l]
open(os.path.join(DST, 'GG-S12-Dupa.command'), 'w', encoding='utf-8').write(d.s)
print('dupa', hashlib.sha256(d.s.encode()).hexdigest()[:8], 'S11->S12:', n11, n11l)
