# mk11.py — S11 = S10 + libhao L6 1758a308 -> L8 9d6e9f36 (GG-HAO-MAINSTACK-KEEP r1, GG-ISS-071). K1n, identitatea r5i rămân.
# Generează GG-SNAPSHOT-S11.command și GG-S11-Instalare.command din cele S10 (GG-S10/tranzactie), schimbând doar parametrii și textele.
import hashlib, os, re
K1N = 'a9e66d03e495d7615e69c308544c03ff3bc62c03607486d414b8dec5befa4865'; K1NU = 'ACA15A8C-DD27-379D-86C7-189263697B8E'
L6 = '1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910'
L8 = '9d6e9f3664eb25981acf44cce1e4181db3c0fc9f4ba4d44308f5bdb79339ff00'; L8U = 'BD6FB254-2C88-3BD9-9C8B-3ACD598E27F7'
L8REP = 'b34dfa9f89194e0fe8e101794c63e555041d30f43a2144c3bf9482f927376204'   # rapoarte/L8-Construire-20261212-004031.txt (PASS=48, FAIL unic = alarma falsă ffi_bridge.c)
S10SNAP = '84C69357-6EE3-4BC4-9DD6-770570F78DB8'; S9SNAP = 'C717523B-48D3-4BD6-8DCF-E851448E800C'
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-S10', 'tranzactie')
s = open(os.path.join(SRC, 'GG-SNAPSHOT-S10.command'), encoding='utf-8').read()
lines = s.split('\n')
hdr = f'''# GG-SNAPSHOT-S11 — tranzacția de sistem a S11 (GG-ISS-071: libhao L8 = L6 + GG-HAO-MAINSTACK-KEEP r1; K1n și identitatea r5i rămân),
# pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8/S9/S10 (același mecanism):
#   1. referința = snapshotul S10 84C69357 (RootTo; GG-S10-Instalare 11.12 23:30, acceptat Dupa-S10 68/0/0), fixat aici; lanțul păstrat: 84C69357,
#      C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: L  usr/lib/hao/libhao.dylib  L6 1758a308 -> L8 {L8[:8]} (UUID {L8U[:8]}; arbore L6 9c35a9bb + patch 27 MAINSTACK-KEEP r1 b4b33ecd = 42612d45;
#                 exporturi identice cu L6; stiva oaspete a firului principal rămâne mapată după dispatch_main; GG-L8-Construire PASS 48, log stream viu)
#              K  usr/lib/hao/libGGKeplerFramebuffer.dylib  K1n a9e66d03 RĂMÂNE. I  usr/lib/hao/libhao_identity.dylib  r5i 68cacc08 RĂMÂNE. Doar verificate.
#      OBJC-GAP r1, symptomsd 6acdb231, libGGGap, Spotlight, ingress, definițiile, if/, lansatorul, trusted-cdhashes: neschimbate, doar verificate.
#      AOT: cheia = LC_UUID libhao, deci cache-urile L6 devin învechite și hao.aot --auto le reface după primul login. Nu se șterge niciun snapshot.
#      KC și EFI: neatinse (legarea dinamică EFI ↔ KC, GG-ISS-072, vine separat, după designul Core 2).
#      modelmanagerd rămâne dezactivat (Data, din S10).
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data, OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, K1, identitatea, macOS în afara căii L de mai sus.
# Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN · --verify
#   · --rollback --approve RTOKEN (calea L ca în 84C69357, snapshot nou cu conținutul referinței).'''.split('\n')
assert len(hdr) == 15 and lines[16].startswith('# Rapoarte') and lines[17] == 'set -u'
lines[1:16] = hdr
s = '\n'.join(lines)
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)
a = s.index('REF_UUID=C717523B'); b = s.index('\n', a)
s = s[:a] + f'REF_UUID={S10SNAP}     # snapshotul S10 (instalat 11.12 23:30, Dupa-S10 68/0/0), RootTo acum' + s[b:]
rep('KEEP_SNAPS="C717523B:S9 ', 'KEEP_SNAPS="84C69357:S10 C717523B:S9 ')
a = s.index('# --- L: libhao L6 1758a308 RĂMÂNE'); b = s.index("I_ID='@rpath/libhao_identity.dylib'")
s = s[:a] + f'''# --- L: libhao L6 1758a308 -> L8 (GG-ETAPA2/build/L8-candidat.txt: L6 + patch 27 GG-HAO-MAINSTACK-KEEP r1; proba privată GG-L8-Construire)
L_REL=usr/lib/hao/libhao.dylib; L_OLD=$CUR_LIBHAO
L_NEW={L8}   # FIXAT: GG_L8_LIBHAO_SHA256
L_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L8-{L8[:8]}.dylib"   # copie fixată (o face GG-S11-Instalare din build/libhao-L8.dylib)
L_UUID_NEW={L8U}
L_ID='@rpath/libhao.dylib'; L_ADD=""; L_REM=""; L_NAME=libhao-L8
# --- K: K1n a9e66d03 RĂMÂNE (din S10, doar verificat)
K_REL=usr/lib/hao/libGGKeplerFramebuffer.dylib; K_OLD={K1N}
K_NEW=""
K_SRC=""
K_BASE=""
K_UUID_NEW={K1NU}
K_ID=/usr/lib/hao/libGGKeplerFramebuffer.dylib; K_ADD=""; K_NAME=K1n; K_BASE_NAME=K1n
# --- I: identitatea r5i 68cacc08 RĂMÂNE (doar verificată)
I_REL=usr/lib/hao/libhao_identity.dylib; I_OLD=68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32
I_NEW=""
I_SRC=""
''' + s[b:]
rep('K_LIBADD="> lib /usr/lib/libc++.1.dylib "; I_LIBADD=""', 'K_LIBADD=""; I_LIBADD=""')
rep('# S10: doar K', '# S11: nu (K1n, r5i rămân)')
rep('# S10: nu (libhao L6 rămâne)', '# S11: libhao L8')
rep('scoase exact cele $(printf \'%s\\n\' $L_REM | /usr/bin/grep -c .) ale gărzii PLANWORD, noi: $add ✓"', 'scoase: [$rem], noi: [$add] (L8: exporturi identice cu L6) ✓"')
rep('"[$(ts)] GG-SNAPSHOT-S10 $MODE (K1n; identitate r5i și libhao L6 neschimbate; referința C717523B = S9;', '"[$(ts)] GG-SNAPSHOT-S11 $MODE (libhao L8; K1n și identitate r5i neschimbate; referința 84C69357 = S10;')
rep('B referința (C717523B) + volum viu', 'B referința (84C69357) + volum viu')
rep('C sistem (K1n) · D', 'C sistem (libhao L8) · D')
rep('C calea K din C717523B · D', 'C calea libhao din 84C69357 · D')
rep('(S10, peste S9) $MODE', '(S11, peste S10) $MODE')
rep('log "module în S10: ${MODS:-niciunul}; referința = snapshotul S9 $REF_SHORT;', 'log "module în S11: ${MODS:-niciunul}; referința = snapshotul S10 $REF_SHORT;')
rep('(payload-ul S10 pe iMac: $MODS;', '(payload-ul S11 pe iMac: $MODS;')
rep('volumul cu snapshotul $REF_SHORT (S9) ---', 'volumul cu snapshotul $REF_SHORT (S10) ---')
rep('nu $REF_SHORT = S9 (starea s-a schimbat; nu aplic).', 'nu $REF_SHORT = S10 (starea s-a schimbat; nu aplic).')
rep('pe volumul viu: S10 se aplică doar cu', 'pe volumul viu: S11 se aplică doar cu')
rep('(starea S9; gol = absent).', '(starea S10; gol = absent).')
rep('die "referința nu are legătura $Y_REL -> $Y_LINK (starea S9)."', 'die "referința nu are legătura $Y_REL -> $Y_LINK (starea S10)."')
rep('# --- copii independente pe iMac ale fișierelor S9 peste care scrie S10 (referința de rollback rămâne snapshotul C717523B)',
    '# --- copii independente pe iMac ale fișierelor S10 peste care scrie S11 (referința de rollback rămâne snapshotul 84C69357)')
rep('CP4="$OUT/copii-S9"', 'CP4="$OUT/copii-S10"')
rep('log "copie S9 pe iMac ($CP4)', 'log "copie S10 pe iMac ($CP4)')
rep('die "copia $b din S9 nu se verifică."', 'die "copia $b din S10 nu se verifică."')
rep('verificate privat de GG-S10-Construire)', 'verificate privat de GG-L8-Construire)')
rep('(UUID $uk, cel calificat de GG-S10-Construire) ✓"', '(UUID $uk, cel calificat de GG-S10-Construire) ✓"')
rep('(S10: module $MODS; identitate r5i, libhao L6, OBJC-GAP,', '(S11: module $MODS; K1n, identitate r5i, OBJC-GAP,')
rep("niciun snapshot de dinainte șters (C717523B, 77A5E856, B5383CCA,", "niciun snapshot de dinainte șters (84C69357, C717523B, 77A5E856, B5383CCA,")
rep('"faza": "S10"', '"faza": "S11"')
rep('"rollback_ordine": "GG-S10-Instalare --revenire (GG-SNAPSHOT-S10 --rollback: K1 din C717523B, snapshot nou cu continutul S9); Cryptex si Data neatinse de S10"',
    '"rollback_ordine": "GG-S11-Instalare --revenire (GG-SNAPSHOT-S11 --rollback: libhao din 84C69357, snapshot nou cu continutul S10); Cryptex si Data neatinse de S11"')
rep('=PASS (S10; snapshot nou $rt', '=PASS (S11; snapshot nou $rt')
rep('module $MODS (K1n ${K_NEW:0:8}); identitate r5i ${I_OLD:0:8}, libhao L6 ${CUR_LIBHAO:0:8}, OBJC-GAP r1,', 'module $MODS ($L_NAME ${L_NEW:0:8}); K1n ${K_OLD:0:8}, identitate r5i ${I_OLD:0:8}, OBJC-GAP r1,')
rep('neatinse; AOT valabil (libhao neschimbat); 77A5E856', 'neatinse; AOT refăcut de hao.aot după primul login; C717523B, 77A5E856')
rep('log "Pasul următor: discul în MacBook, pornire, apoi GG-S10-Dupa."', 'log "Pasul următor: discul în MacBook, pornire, apoi GG-S11-Dupa."')
for a_, b_ in [('GG-SNAPSHOT-S10', 'GG-SNAPSHOT-S11'), ('GG_SNAP_S10', 'GG_SNAP_S11'), ('VIATA_SNAP_S10', 'VIATA_SNAP_S11'), ('Snap-S10', 'Snap-S11'),
               ('GG-S10-tranzactie', 'GG-S11-tranzactie'), ('GG-S10-inventar', 'GG-S11-inventar'), ('S10r1:', 'S11r1:'), ('gg-snap-s10r1', 'gg-snap-s11r1'),
               ('GG-S10-Instalare', 'GG-S11-Instalare'), ('gg-s10-', 'gg-s11-')]:
    s = s.replace(a_, b_)
rest = [l for l in s.split('\n')[17:] if re.search(r'S10|S9|C717523B|K1m|PLANWORD|libhao L6', l) and not l.lstrip().startswith('#') and 'KEEP_SNAPS' not in l]
for l in rest: print('MOTOR:', l[:220])
open('GG-SNAPSHOT-S11.command', 'w', encoding='utf-8').write(s)
ssha = hashlib.sha256(s.encode()).hexdigest()

# ================= instalarea =================
s = open(os.path.join(SRC, 'GG-S10-Instalare.command'), encoding='utf-8').read()
old_hdr = s[s.index('# GG-S10-Instalare r1'):s.index('set -u')]
new_hdr = f'''# GG-S11-Instalare r1 — instalarea S11 (GG-ISS-071: libhao L8 = L6 + GG-HAO-MAINSTACK-KEEP r1), pe iMac, din contul obișnuit,
# cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ. Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S11 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S10 84C69357: libhao L6 1758a308 -> L8 {L8[:8]}; K1n a9e66d03 și identitatea r5i 68cacc08 neschimbate.
#   Cryptex (perechea S4 7cf929cb), Data, KC, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse. AOT: refăcut de hao.aot după primul login.
#   Precondiție: GG-L8-Construire pe exact l8_sha de mai sus (PASS, sau raportul 00:40 al cărui singur FAIL e alarma falsă ffi_bridge.c, reparată în r2).
# NU atinge: Cryptex, Data, KC, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (84C69357, C717523B … BE08ECE5 rămân).
# Revenire completă la S10 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S11-Instalare.command --revenire
#   (GG-SNAPSHOT-S11 --rollback: snapshot nou cu conținutul S10 84C69357, selectat pentru pornire).
# După pornire: GG-S11-Dupa (log stream viu, AOT refăcut, regresii, GT 650M, AirDrop).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S11-<ora>.txt. Linia finală: GG_S11_INSTALARE=PASS|FAIL.
'''
assert old_hdr.count('\n') == new_hdr.count('\n'), (old_hdr.count('\n'), new_hdr.count('\n'))
s = s.replace(old_hdr, new_hdr)
rep('OUT="$R/rapoarte/Instalare-S10-$TS.txt"', 'OUT="$R/rapoarte/Instalare-S11-$TS.txt"')
a = s.index('S="$G/GG-SNAPSHOT-S10/GG-SNAPSHOT-S10.command"; SSHA='); b = s.index('\n', a)
s = s[:a] + f'S="$G/GG-SNAPSHOT-S11/GG-SNAPSHOT-S11.command"; SSHA={ssha}' + s[b:]
a = s.index('KNB="$G/GG-S10/build'); b = s.index('SYS_UUID=')
s = s[:a] + f'L8B="$R/build/libhao-L8.dylib"; L8SHA={L8}; L8F="$R/build/libhao-L8-${{L8SHA:0:8}}.dylib"\n' \
          + f'L8REP="$R/rapoarte/L8-Construire-20261212-004031.txt"; L8REPSHA={L8REP}\n' + s[b:]
rep(f'REF_SNAP={S9SNAP}', f'REF_SNAP={S10SNAP}')
rep('KEEP="C717523B ', 'KEEP="84C69357 C717523B ')
s = s.replace('GG_S10_INSTALARE', 'GG_S11_INSTALARE').replace('GG-SNAPSHOT-S10', 'GG-SNAPSHOT-S11').replace('Snap-S10', 'Snap-S11').replace('gg-s10-', 'gg-s11-').replace('GG_SNAP_S10_', 'GG_SNAP_S11_')
rep('(K1 ca în S9 C717523B, snapshot nou)', '(libhao ca în S10 84C69357, snapshot nou)')
rep('stop "nu găsesc tranzacția S10 înregistrată; nimic de revenit (MacBook-ul e pe S9)"', 'stop "nu găsesc tranzacția S11 înregistrată; nimic de revenit (MacBook-ul e pe S10)"')
rep('fin "PASS revenire: snapshot nou cu conținutul S9 C717523B (K1m + identitatea r5i + libhao L6), selectat pentru pornire"',
    'fin "PASS revenire: snapshot nou cu conținutul S10 84C69357 (K1n + identitatea r5i + libhao L6), selectat pentru pornire"')
old_pre = s[s.index('CQ=$(ls -t'):s.index('parola\nsnapl')]
new_pre = '''grep -q "^GG_L8_LIBHAO_SHA256=$L8SHA\\$" "$R/build/L8-candidat.txt" 2>/dev/null || stop "build/L8-candidat.txt nu descrie L8 ${L8SHA:0:8}"
grep -q '^GG_L8_L_ADD=$' "$R/build/L8-candidat.txt" && grep -q '^GG_L8_L_REM=$' "$R/build/L8-candidat.txt" || stop "L8-candidat: exporturile nu sunt identice cu L6"
LQ=$(ls -t "$R"/rapoarte/L8-Construire-*.txt 2>/dev/null | head -1)
if [[ -n $LQ ]] && grep -q "$L8SHA" "$LQ" && grep -q '^GG_L8_VERDICT=PASS' "$LQ"; then echo "  L8: $(basename "$LQ") PASS"
elif [[ -f $L8REP && $(sha "$L8REP") == "$L8REPSHA" ]] && grep -q '^REZULTAT L8: PASS=48 FAIL=1 ' "$L8REP" \\
     && [[ $(grep -c '^  FAIL ' "$L8REP") == 1 ]] && grep -q '^  FAIL  avertismente în fișierele schimbate: src/ffi_bridge\\.c:[0-9]*:[0-9]*: warning: .ffi_prep_closure. is deprecated \\[-Wdeprecated-declarations\\] *$' "$L8REP"; then
  echo "  L8: $(basename "$L8REP") PASS=48; singurul FAIL = alarma falsă ffi_bridge.c (verificarea reparată în GG-L8-Construire r2) ✓"
else stop "nu găsesc o GG-L8-Construire acceptată pe L8 ${L8SHA:0:8} (${LQ:-niciun raport}); nu instalez nimic"; fi
pin_copy L8 "$L8B" "$L8SHA" "$L8F"
'''
s = s.replace(old_pre, new_pre)
rep('stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu C717523B (S9); nu schimb nimic"', 'stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 84C69357 (S10); nu schimb nimic"')
rep("selectat pentru pornire C717523B (S9) ✓; lanțul complet ✓", "selectat pentru pornire 84C69357 (S10) ✓; lanțul complet ✓")
rep('nimic scris pe disc, MacBook-ul pornește ca înainte (S9)"', 'nimic scris pe disc, MacBook-ul pornește ca înainte (S10)"')
rep('echo "=== 3. aplicarea (~3 min): K1n în snapshotul nou"', 'echo "=== 3. aplicarea (~3 min): libhao L8 în snapshotul nou"')
rep('stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S9)"', 'stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S10)"')
rep('echo "  Snapshot nou: K1n ${KNSHA:0:8} (K1m + AIR-I16 pentru GT 650M); identitatea r5i, libhao L6, Cryptex S4, Data, OBJC-GAP, symptomsd: neatinse."',
    'echo "  Snapshot nou: libhao L8 ${L8SHA:0:8} (stiva firului principal păstrată, GG-ISS-071); K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."')
rep('echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S10-Instalare.command --revenire   (RTOKEN $RTK)"', 'echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S11-Instalare.command --revenire   (RTOKEN $RTK)"')
rep('apoi ~/Desktop/Golden/GG-ETAPA2/GG-S10-Dupa.command"', 'apoi ~/Desktop/Golden/GG-ETAPA2/GG-S11-Dupa.command"')
rest = [l for l in s.split('\n')[12:] if re.search(r'S10|S9|C717523B|KNSHA|KMB|KNF|K1m', l) and 'KEEP=' not in l and '84C69357 (K1n' not in l and 'S10 84C69357' not in l and '(S10)' not in l and 'MacBook-ul e pe S10' not in l]
for l in rest: print('INST:', l[:220])
open('GG-S11-Instalare.command', 'w', encoding='utf-8').write(s)
print('motor', ssha[:8], 'instalare', hashlib.sha256(s.encode()).hexdigest()[:8])
