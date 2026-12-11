# mk9b.py — varianta S9 fără libhao nou (06 GENRES-BARE e necesar: GG-L7-Construire 11.12 19:22, GENRES fără 06 ≠ nativ). Generează GG-SNAPSHOT-S9.command (motorul) și GG-S9-Instalare.command din cele S8, schimbând doar parametrii.
# Folosire: python3 mk9b.py R5I_SHA R5I_UUID   (din directorul GG-S9/tranzactie; sursele S8 în ../../GG-ISS070/S8)
import hashlib, sys, os
R5I, R5IU = sys.argv[1:3]
K1M = 'a03a3876492778954115284347e2f41197b3487feba6e4feb06adec87a06d90c'; K1MU = 'C5A139EC-5612-35C2-8C41-36D71640674D'
K1H = 'd879e3c6041d4eafaec0a518085c8cf715016028eb12c63bbe756ae155caac00'
L6 = '1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910'; L6U = 'C8A4CAEE-E893-3091-85F8-D02464790787'
R5H = '3e5e48fdf658ff134e52de8f18eb6a7ab10d96c0b7af69f4d9ce5df0bbda540a'
S8SNAP = '77A5E856-317A-4FBD-992F-FFF5657DA920'
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-ISS070', 'S8')

# ================= motorul =================
src = open(os.path.join(SRC, 'GG-SNAPSHOT-S8.command'), encoding='utf-8').read()
lines = src.split('\n')
hdr = f'''# GG-SNAPSHOT-S9 — tranzacția de sistem a S9 (GG-ISS-070 garda de meniuri + curățenia S9: identitatea fără copia ARCHIVE;
# libhao L6 rămâne, 06 GENRES-BARE fiind necesar), pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8 (același mecanism):
#   1. referința = snapshotul S8 77A5E856 (RootTo; GG-S8-Instalare 11.12), fixat aici; lanțul păstrat: 77A5E856, B5383CCA (S7), 45D942CC,
#      852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: K  usr/lib/hao/libGGKeplerFramebuffer.dylib  K1h d879e3c6 -> K1m {K1M[:8]} (UUID {K1MU[:8]}; + GG-HAO-MENUGUARD r1,
#                 exporturi noi exact _gg_hao_menuguard_install/_stats; GG-ISS070-Garda 11.12 19:00 PASS)
#              L  usr/lib/hao/libhao.dylib  L6 1758a308 RĂMÂNE (GG-L7-Construire 11.12 19:22: fără 06 GENRES-BARE, GENRES diferă de
#                 nativ, semnal 11; 06 e necesar, L7 respins). Doar verificat, ca restul.
#              I  usr/lib/hao/libhao_identity.dylib  r5h 3e5e48fd -> r5i {R5I[:8]} (fără copia gărzii ARCHIVE; exporturi identice; GG-S9-Identitate PASS)
#      OBJC-GAP r1, symptomsd 6acdb231, libGGGap, Spotlight, ingress, definițiile, if/, lansatorul, trusted-cdhashes: neschimbate, doar verificate.
#      AOT: libhao neschimbat, cache-urile rămân valabile (K1 și identitatea sunt native). Nu se șterge niciun snapshot.
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data, OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, libhao, macOS în afara celor două căi de mai sus.
# Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN · --verify
#   · --rollback --approve RTOKEN (cele două căi ca în 77A5E856, snapshot nou cu conținutul referinței).
# Rapoarte Snap-S9--<mod>-<oră>.txt în ~/Desktop/Golden/GG-SNAPSHOT-S9/rapoarte/. Apelat de GG-ETAPA2/GG-S9-Instalare.command.'''.split('\n')
assert len(hdr) == 16 and lines[0] == '#!/bin/bash' and lines[17] == 'set -u', (len(hdr), lines[17])
lines[1:17] = hdr
s = '\n'.join(lines)
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)

# parametrii (înainte de înlocuirile generale)
a = s.index('REF_UUID=B5383CCA'); b = s.index('\n', a)
s = s[:a] + f'REF_UUID={S8SNAP}     # snapshotul S8 (instalat 11.12, Dupa-S8 43/1 cu ISS-070 deschis), RootTo acum' + s[b:]
rep('KEEP_SNAPS="B5383CCA:S7 45D942CC:S6', 'KEEP_SNAPS="77A5E856:S8 B5383CCA:S7 45D942CC:S6')
a = s.index('CUR_LIBHAO=2b148d7e'); b = s.index('# --- M: rootul adaptorului')
s = s[:a] + f'''CUR_LIBHAO={L6}; CUR_LIB_UUID={L6U}   # L6, instalat în S8
CUR_LIB_COPY="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L6-1758a308.dylib"   # copia L6 de pe iMac (baza exporturilor la --selftest)
# --- L: libhao L6 1758a308 RĂMÂNE (GG-L7-Construire 11.12 19:22: GENRES fără 06 ≠ nativ, semnal 11; 06 necesar, L7 respins)
L_REL=usr/lib/hao/libhao.dylib; L_OLD=$CUR_LIBHAO; L_NEW=""; L_SRC=""; L_UUID_NEW=""
L_ID='@rpath/libhao.dylib'; L_ADD=""; L_REM=""; L_NAME=libhao-L6
# --- K: K1h d879e3c6 -> K1m (GG-ISS070-GARDA/build: K1h + GG-HAO-MENUGUARD r1; proba GG-ISS070-Garda 11.12 19:00 PASS)
K_REL=usr/lib/hao/libGGKeplerFramebuffer.dylib; K_OLD={K1H}
K_NEW={K1M}
K_SRC="$UH/Desktop/Golden/GG-ISS070-GARDA/build/libGGKeplerFramebuffer-K1m-{K1M[:8]}.dylib"   # copie fixată (o face GG-S9-Instalare)
K_BASE="$UH/Desktop/Golden/GG-VREME-R5/K1h/build/libGGKeplerFramebuffer.dylib"   # K1h d879e3c6 (baza exporturilor la --selftest)
K_UUID_NEW={K1MU}
K_ID=/usr/lib/hao/libGGKeplerFramebuffer.dylib; K_ADD="_gg_hao_menuguard_install _gg_hao_menuguard_stats"; K_NAME=K1m; K_BASE_NAME=K1h
# --- I: identitatea r5h 3e5e48fd -> r5i (fără copia gărzii ARCHIVE; proba GG-S9-Identitate PASS: exporturi identice, UUID-uri admise identice)
I_REL=usr/lib/hao/libhao_identity.dylib; I_OLD={R5H}
I_NEW={R5I}
I_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libhao_identity-r5i-{R5I[:8]}.dylib"   # copie fixată (o face GG-S9-Instalare)
I_ID='@rpath/libhao_identity.dylib'; I_NEXP=22; I_NAME=identitate-r5i
''' + s[b:]
# textele
rep('"[$(ts)] GG-SNAPSHOT-S8 $MODE (libhao L6; referința B5383CCA = S7; K1h, identitate,', '"[$(ts)] GG-SNAPSHOT-S9 $MODE (K1m, identitate r5i, libhao L6 neschimbat; referința 77A5E856 = S8;')
rep('B referința (B5383CCA) + volum viu', 'B referința (77A5E856) + volum viu')
rep('C sistem (libhao L6) · D', 'C sistem (K1m, identitate r5i) · D')
rep('C calea libhao din B5383CCA · D', 'C cele două căi din 77A5E856 · D')
rep('(S8, peste S7) $MODE', '(S9, peste S8) $MODE')
rep('log "module în S8: ${MODS:-niciunul}; referința = snapshotul S7 $REF_SHORT;', 'log "module în S9: ${MODS:-niciunul}; referința = snapshotul S8 $REF_SHORT;')
rep('(payload-ul S8 pe iMac: $MODS;', '(payload-ul S9 pe iMac: $MODS;')
rep('volumul cu snapshotul $REF_SHORT (S7) ---', 'volumul cu snapshotul $REF_SHORT (S8) ---')
rep('nu $REF_SHORT = S7 (starea s-a schimbat; nu aplic).', 'nu $REF_SHORT = S8 (starea s-a schimbat; nu aplic).')
rep('pe volumul viu: S8 se aplică doar cu', 'pe volumul viu: S9 se aplică doar cu')
rep('(starea S7; gol = absent).', '(starea S8; gol = absent).')
rep('die "referința nu are legătura $Y_REL -> $Y_LINK (starea S7)."', 'die "referința nu are legătura $Y_REL -> $Y_LINK (starea S8)."')
rep('# --- copii independente pe iMac ale fișierelor S7 peste care scrie S8 (referința de rollback rămâne snapshotul B5383CCA)',
    '# --- copii independente pe iMac ale fișierelor S8 peste care scrie S9 (referința de rollback rămâne snapshotul 77A5E856)')
rep('CP4="$OUT/copii-S7"', 'CP4="$OUT/copii-S8"')
rep('log "copie S7 pe iMac ($CP4)', 'log "copie S8 pe iMac ($CP4)')
rep('die "copia $b din S7 nu se verifică."', 'die "copia $b din S8 nu se verifică."')
rep('verificate privat de GG-L6-Construire)', 'verificate privat de GG-ISS070-Garda, GG-S9-Identitate)')
rep('lipsește din GG-VREME-R4/K1g/build (comparația', 'lipsește din GG-VREME-R5/K1h/build (comparația')
rep('(UUID $uk, cel calificat de GG-VREME-R5) ✓"', '(UUID $uk, cel calificat de GG-ISS070-Garda) ✓"')
rep('log "  identitate r5h: $ni exporturi (comparația exactă cu r5g se face în --preflight) ✓" || die "identitatea r5h are $ni exporturi, nu $I_NEXP."',
    'log "  identitate r5i: $ni exporturi (comparația exactă cu r5h se face în --preflight) ✓" || die "identitatea r5i are $ni exporturi, nu $I_NEXP."')
rep('(S8: module $MODS; K1h, identitate, OBJC-GAP,', '(S9: module $MODS; libhao L6, OBJC-GAP,')
rep("niciun snapshot de dinainte șters (B5383CCA, 45D942CC, 852213D1,", "niciun snapshot de dinainte șters (77A5E856, B5383CCA, 45D942CC, 852213D1,")
rep('"faza": "S8"', '"faza": "S9"')
rep('"rollback_ordine": "GG-S8-Instalare --revenire (GG-SNAPSHOT-S8 --rollback: calea libhao din B5383CCA, snapshot nou cu continutul S7); Cryptex si Data neatinse de S8"',
    '"rollback_ordine": "GG-S9-Instalare --revenire (GG-SNAPSHOT-S9 --rollback: K1 si identitatea din 77A5E856, snapshot nou cu continutul S8); Cryptex si Data neatinse de S9"')
rep('=PASS (S8; snapshot nou $rt', '=PASS (S9; snapshot nou $rt')
rep('AOT refăcut de hao.aot după primul login; B5383CCA, 45D942CC, 852213D1,', 'AOT refăcut de hao.aot după primul login; 77A5E856, B5383CCA, 45D942CC, 852213D1,')
rep('log "Pasul următor: discul în MacBook, pornire, apoi GG-S8-Dupa."', 'log "Pasul următor: discul în MacBook, pornire, apoi GG-S9-Dupa."')
rep('MODS="${MODS:+$MODS }L"                                        # S8: libhao L6', 'MODS="${MODS:+$MODS }L"                                        # S9: nu (libhao L6 rămâne)')
rep('[[ -n $I_NEW ]] && MODS="${MODS:+$MODS }I"   # S8: L', '[[ -n $I_NEW ]] && MODS="${MODS:+$MODS }I"   # S9: K I')
rep('module $MODS ($L_NAME ${L_NEW:0:8}); K1h ${K_OLD:0:8}, identitate r5h, OBJC-GAP r1,', 'module $MODS (K1m ${K_NEW:0:8}, identitate r5i ${I_NEW:0:8}); libhao L6 ${CUR_LIBHAO:0:8}, OBJC-GAP r1,')
rep('neatinse; AOT refăcut de hao.aot după primul login; 77A5E856', 'neatinse; AOT valabil (libhao neschimbat); 77A5E856')
rep('"identitate": "%s", "objc_gap"', '"identitate_dupa": "%s", "objc_gap"')
rep('"kepler": "%s", "libGGGap"', '"kepler_dupa": "%s", "libGGGap"')
# identificatori de fază
for a_, b_ in [('GG-SNAPSHOT-S8', 'GG-SNAPSHOT-S9'), ('GG_SNAP_S8', 'GG_SNAP_S9'), ('VIATA_SNAP_S8', 'VIATA_SNAP_S9'), ('Snap-S8', 'Snap-S9'),
               ('GG-S8-tranzactie', 'GG-S9-tranzactie'), ('GG-S8-inventar', 'GG-S9-inventar'), ('S8r1:', 'S9r1:'), ('gg-snap-s8r1', 'gg-snap-s9r1'),
               ('GG-S8-Instalare', 'GG-S9-Instalare'), ('gg-s8-', 'gg-s9-')]:
    s = s.replace(a_, b_)
rest = [l for l in s.split('\n')[17:] if ('S8' in l or 'B5383CCA' in l) and not l.lstrip().startswith('#') and 'KEEP_SNAPS' not in l and 'B5383CCA:S7' not in l and 'B5383CCA, 45D942CC' not in l]
for l in rest: print('RAMAS S8/B5383CCA:', l[:200])
open('GG-SNAPSHOT-S9.command', 'w', encoding='utf-8').write(s)
ssha = hashlib.sha256(s.encode()).hexdigest()

# ================= instalarea =================
s = open(os.path.join(SRC, 'GG-S8-Instalare.command'), encoding='utf-8').read()
old_hdr = s[s.index('# GG-S8-Instalare r1'):s.index('set -u')]
new_hdr = f'''# GG-S9-Instalare r1 — instalarea S9 (GG-ISS-070 garda de meniuri K1m; curățenia S9: identitatea r5i fără copia ARCHIVE; libhao L6
# rămâne, 06 necesar), pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ. Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S9 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S8 77A5E856: K1h d879e3c6 -> K1m {K1M[:8]}; identitatea r5h 3e5e48fd -> r5i {R5I[:8]}; libhao L6 1758a308 neschimbat.
#   Cryptex (perechea S4 7cf929cb), Data, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse.
#   Precondiții: GG_ISS070_GARDA_VERDICT=PASS (K1m), GG_S9_IDENTITATE=PASS (r5i), pe exact aceste sha-uri; libhao instalat = L6.
# NU atinge: Cryptex, Data, AOT, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (77A5E856, B5383CCA … BE08ECE5 rămân).
# Revenire completă la S8 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S9-Instalare.command --revenire
#   (GG-SNAPSHOT-S9 --rollback: snapshot nou cu conținutul S8 77A5E856, selectat pentru pornire).
# După pornire: GG-S9-Dupa (acceptanța diferențială: meniuri, Vremea, AirDrop în ambele sensuri, jurnalele gărzilor).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S9-<ora>.txt. Linia finală: GG_S9_INSTALARE=PASS|FAIL.
'''
assert old_hdr.count('\n') == new_hdr.count('\n'), (old_hdr.count('\n'), new_hdr.count('\n'))
s = s.replace(old_hdr, new_hdr)
rep('OUT="$R/rapoarte/Instalare-S8-$TS.txt"', 'OUT="$R/rapoarte/Instalare-S9-$TS.txt"')
a = s.index('S="$G/GG-SNAPSHOT-S8/GG-SNAPSHOT-S8.command"; SSHA='); b = s.index('\n', a)
s = s[:a] + f'S="$G/GG-SNAPSHOT-S9/GG-SNAPSHOT-S9.command"; SSHA={ssha}' + s[b:]
rep('L6B="$R/build/libhao-L6.dylib"; L6SHA=1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910; L6F="$R/build/libhao-L6-${L6SHA:0:8}.dylib"',
    f'KMB="$G/GG-ISS070-GARDA/build/libGGKeplerFramebuffer.dylib"; KMSHA={K1M}; KMF="$G/GG-ISS070-GARDA/build/libGGKeplerFramebuffer-K1m-${{KMSHA:0:8}}.dylib"\n'
    f'IDB="$R/build/libhao_identity-r5i.dylib"; IDSHA={R5I}; IDF="$R/build/libhao_identity-r5i-${{IDSHA:0:8}}.dylib"')
rep('REF_SNAP=B5383CCA-9A42-4001-89C4-4E23A2BF892A', f'REF_SNAP={S8SNAP}')
rep('KEEP="B5383CCA 45D942CC 852213D1', 'KEEP="77A5E856 B5383CCA 45D942CC 852213D1')
s = s.replace('GG_S8_INSTALARE', 'GG_S9_INSTALARE').replace('GG-SNAPSHOT-S8', 'GG-SNAPSHOT-S9').replace('Snap-S8', 'Snap-S9').replace('gg-s8-', 'gg-s9-').replace('GG_SNAP_S8_', 'GG_SNAP_S9_')
rep('(libhao ca în S7 B5383CCA, snapshot nou)', '(K1 și identitatea ca în S8 77A5E856, snapshot nou)')
rep('stop "nu găsesc tranzacția S8 înregistrată; nimic de revenit (MacBook-ul e pe S7)"', 'stop "nu găsesc tranzacția S9 înregistrată; nimic de revenit (MacBook-ul e pe S8)"')
rep('fin "PASS revenire: snapshot nou cu conținutul S7 B5383CCA (K1h + libhao L5), selectat pentru pornire"',
    'fin "PASS revenire: snapshot nou cu conținutul S8 77A5E856 (K1h + libhao L6 + identitatea r5h), selectat pentru pornire"')
old_pre = s[s.index('LQ=$(ls -t "$R"/rapoarte/L6-Construire'):s.index('parola\nsnapl')]
new_pre = '''# precondițiile: cele trei probe private, pe exact sha-urile de mai sus; copiile fixate
pin_copy() {  # ETICHETĂ BUILD SHA COPIE
  if [[ ! -f $4 ]]; then [[ -f $2 && $(sha "$2") == "$3" ]] || stop "$1: $2 lipsește sau diferă de ${3:0:8}"; cp -p "$2" "$4" || stop "nu pot face copia fixată $4"; fi
  [[ $(sha "$4") == "$3" ]] || stop "copia fixată $4 nu e ${3:0:8}"; echo "  $1 ${3:0:8} (copia fixată $(basename "$4")) ✓"; }
GQ=$(ls -t "$G"/GG-ISS070-GARDA/rapoarte/Raport-Garda-*.txt 2>/dev/null | head -1)
[[ -n $GQ ]] && grep -q "^GG_ISS070_GARDA_VERDICT=PASS sha=$KMSHA " "$GQ" || stop "ultima GG-ISS070-Garda nu e PASS pe K1m ${KMSHA:0:8} (${GQ:-niciun raport}); nu instalez nimic"
echo "  garda de meniuri: $(basename "$GQ") PASS"
IQ=$(ls -t "$R"/rapoarte/S9-Identitate-*.txt 2>/dev/null | head -1)
[[ -n $IQ ]] && grep -q "^GG_S9_IDENTITATE=PASS r5i_sha=$IDSHA " "$IQ" || stop "ultima GG-S9-Identitate nu e PASS pe r5i ${IDSHA:0:8} (${IQ:-niciun raport}); nu instalez nimic"
echo "  identitatea r5i: $(basename "$IQ") PASS"
pin_copy K1m "$KMB" "$KMSHA" "$KMF"; pin_copy r5i "$IDB" "$IDSHA" "$IDF"
'''
s = s.replace(old_pre, new_pre)
rep('stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu B5383CCA (S7); nu schimb nimic"', 'stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 77A5E856 (S8); nu schimb nimic"')
rep("selectat pentru pornire B5383CCA (S7) ✓; lanțul complet ✓", "selectat pentru pornire 77A5E856 (S8) ✓; lanțul complet ✓")
rep('nimic scris pe disc, MacBook-ul pornește ca înainte (S7)"', 'nimic scris pe disc, MacBook-ul pornește ca înainte (S8)"')
rep('echo "=== 3. aplicarea (~3 min): libhao L6 în snapshotul nou"', 'echo "=== 3. aplicarea (~3 min): K1m și identitatea r5i în snapshotul nou"')
rep('stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S7)"', 'stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S8)"')
rep('echo "  Snapshot nou: libhao L6 ${L6SHA:0:8} (fără garda PLANWORD și fără LOWLIMIT); K1h, Cryptex S4, Data, identitate, OBJC-GAP, symptomsd: neatinse."',
    'echo "  Snapshot nou: K1m ${KMSHA:0:8} (garda de meniuri), identitatea r5i ${IDSHA:0:8} (fără copia ARCHIVE); libhao L6, Cryptex S4, Data, OBJC-GAP, symptomsd: neatinse."')
rep('echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S8-Instalare.command --revenire   (RTOKEN $RTK)"', 'echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S9-Instalare.command --revenire   (RTOKEN $RTK)"')
rep('apoi ~/Desktop/Golden/GG-ETAPA2/GG-S8-Dupa.command"', 'apoi ~/Desktop/Golden/GG-ETAPA2/GG-S9-Dupa.command"')
rest = [l for l in s.split('\n')[12:] if ('S8' in l or 'L6' in l or 'B5383CCA' in l) and 'KEEP=' not in l and '77A5E856 (K1h + libhao L6' not in l]
for l in rest: print('INST RAMAS:', l[:200])
open('GG-S9-Instalare.command', 'w', encoding='utf-8').write(s)
print('motor', ssha[:8], 'instalare', hashlib.sha256(s.encode()).hexdigest()[:8])
