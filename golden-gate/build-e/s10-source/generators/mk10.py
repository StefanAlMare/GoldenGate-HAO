# mk10.py — S10 = S9 + K1m a03a3876 -> K1n a9e66d03 (GG-KEPLER-AIR-I16 r1, GG-ISS-069). Identitatea r5i și libhao L6 rămân.
# Generează GG-SNAPSHOT-S10.command și GG-S10-Instalare.command din cele S9 (GG-S9/tranzactie), schimbând doar parametrii și textele.
import hashlib, os, re
K1M = 'a03a3876492778954115284347e2f41197b3487feba6e4feb06adec87a06d90c'
K1N = 'a9e66d03e495d7615e69c308544c03ff3bc62c03607486d414b8dec5befa4865'; K1NU = 'ACA15A8C-DD27-379D-86C7-189263697B8E'
R5I = '68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32'
S9SNAP = 'C717523B-48D3-4BD6-8DCF-E851448E800C'; S8SNAP = '77A5E856-317A-4FBD-992F-FFF5657DA920'
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-S9', 'tranzactie')
s = open(os.path.join(SRC, 'GG-SNAPSHOT-S9.command'), encoding='utf-8').read()
lines = s.split('\n')
hdr = f'''# GG-SNAPSHOT-S10 — tranzacția de sistem a S10 (GG-ISS-069: GG-KEPLER-AIR-I16 r1 pentru GT 650M; identitatea r5i și libhao L6 rămân),
# pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8/S9 (același mecanism):
#   1. referința = snapshotul S9 C717523B (RootTo; GG-S9-Instalare 11.12 20:32, acceptat Dupa-S9 52/0/0), fixat aici; lanțul păstrat: C717523B,
#      77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: K  usr/lib/hao/libGGKeplerFramebuffer.dylib  K1m a03a3876 -> K1n {K1N[:8]} (UUID {K1NU[:8]}; + AirI16.mm r1 calificat pe Core 2 K1j;
#                 exporturi noi exact _gg_hao_air_i16_install/_stats; bibliotecă nouă încărcată exact /usr/lib/libc++.1.dylib; GG-S10-Construire PASS)
#              L  usr/lib/hao/libhao.dylib  L6 1758a308 RĂMÂNE. I  usr/lib/hao/libhao_identity.dylib  r5i 68cacc08 RĂMÂNE. Doar verificate.
#      OBJC-GAP r1, symptomsd 6acdb231, libGGGap, Spotlight, ingress, definițiile, if/, lansatorul, trusted-cdhashes: neschimbate, doar verificate.
#      AOT: libhao neschimbat, cache-urile rămân valabile (K1 e nativ). Nu se șterge niciun snapshot.
#      Proba K1n (GG-S10-Construire): în proces, ambele GPU; martor pe GT 650M = defectul (w16 gol, r16 refuzat, MPS bilinear gol); armat = tot PASS.
#      modelmanagerd NU e în această tranzacție: se dezactivează pe Data, cu MacBook-ul pornit, în GG-S10-Dupa (decizia lui Alex 22:48).
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data, OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, libhao, identitatea, macOS în afara căii K de mai sus.
# Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN · --verify
#   · --rollback --approve RTOKEN (calea K ca în C717523B, snapshot nou cu conținutul referinței).
# Rapoarte Snap-S10--<mod>-<oră>.txt în ~/Desktop/Golden/GG-SNAPSHOT-S10/rapoarte/. Apelat de GG-ETAPA2/GG-S10-Instalare.command.'''.split('\n')
assert len(hdr) == 16 and lines[17] == 'set -u'
lines[1:17] = hdr
s = '\n'.join(lines)
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)
a = s.index('REF_UUID=77A5E856'); b = s.index('\n', a)
s = s[:a] + f'REF_UUID={S9SNAP}     # snapshotul S9 (instalat 11.12 20:32, Dupa-S9 52/0/0), RootTo acum' + s[b:]
rep('KEEP_SNAPS="77A5E856:S8 ', 'KEEP_SNAPS="C717523B:S9 77A5E856:S8 ')
a = s.index('# --- K: K1h d879e3c6 -> K1m'); b = s.index("I_ID='@rpath/libhao_identity.dylib'")
s = s[:a] + f'''# --- K: K1m a03a3876 -> K1n (GG-S10/build: K1m + GG-KEPLER-AIR-I16 r1; proba GG-S10-Construire 11.12 23:11 PASS)
K_REL=usr/lib/hao/libGGKeplerFramebuffer.dylib; K_OLD={K1M}
K_NEW={K1N}
K_SRC="$UH/Desktop/Golden/GG-S10/build/libGGKeplerFramebuffer-K1n-{K1N[:8]}.dylib"   # copie fixată (o face GG-S10-Instalare)
K_BASE="$UH/Desktop/Golden/GG-ISS070-GARDA/build/libGGKeplerFramebuffer-K1m-{K1M[:8]}.dylib"   # K1m a03a3876 (baza exporturilor la --selftest)
K_UUID_NEW={K1NU}
K_ID=/usr/lib/hao/libGGKeplerFramebuffer.dylib; K_ADD="_gg_hao_air_i16_install _gg_hao_air_i16_stats"; K_NAME=K1n; K_BASE_NAME=K1m
# --- I: identitatea r5i 68cacc08 RĂMÂNE (doar verificată)
I_REL=usr/lib/hao/libhao_identity.dylib; I_OLD={R5I}
I_NEW=""
I_SRC=""
''' + s[b:]
rep("I_ID='@rpath/libhao_identity.dylib'; I_NEXP=22; I_NAME=identitate-r5i", "I_ID='@rpath/libhao_identity.dylib'; I_NEXP=22; I_NAME=identitate-r5i")
rep('K_LIBADD=""; I_LIBADD=""', 'K_LIBADD="> lib /usr/lib/libc++.1.dylib "; I_LIBADD=""')
rep('"[$(ts)] GG-SNAPSHOT-S9 $MODE (K1m, identitate r5i, libhao L6 neschimbat; referința 77A5E856 = S8;', '"[$(ts)] GG-SNAPSHOT-S10 $MODE (K1n; identitate r5i și libhao L6 neschimbate; referința C717523B = S9;')
rep('B referința (77A5E856) + volum viu', 'B referința (C717523B) + volum viu')
rep('C sistem (K1m, identitate r5i) · D', 'C sistem (K1n) · D')
rep('C cele două căi din 77A5E856 · D', 'C calea K din C717523B · D')
rep('(S9, peste S8) $MODE', '(S10, peste S9) $MODE')
rep('log "module în S9: ${MODS:-niciunul}; referința = snapshotul S8 $REF_SHORT;', 'log "module în S10: ${MODS:-niciunul}; referința = snapshotul S9 $REF_SHORT;')
rep('(payload-ul S9 pe iMac: $MODS;', '(payload-ul S10 pe iMac: $MODS;')
rep('volumul cu snapshotul $REF_SHORT (S8) ---', 'volumul cu snapshotul $REF_SHORT (S9) ---')
rep('nu $REF_SHORT = S8 (starea s-a schimbat; nu aplic).', 'nu $REF_SHORT = S9 (starea s-a schimbat; nu aplic).')
rep('pe volumul viu: S9 se aplică doar cu', 'pe volumul viu: S10 se aplică doar cu')
rep('(starea S8; gol = absent).', '(starea S9; gol = absent).')
rep('die "referința nu are legătura $Y_REL -> $Y_LINK (starea S8)."', 'die "referința nu are legătura $Y_REL -> $Y_LINK (starea S9)."')
rep('# --- copii independente pe iMac ale fișierelor S8 peste care scrie S9 (referința de rollback rămâne snapshotul 77A5E856)',
    '# --- copii independente pe iMac ale fișierelor S9 peste care scrie S10 (referința de rollback rămâne snapshotul C717523B)')
rep('CP4="$OUT/copii-S8"', 'CP4="$OUT/copii-S9"')
rep('log "copie S8 pe iMac ($CP4)', 'log "copie S9 pe iMac ($CP4)')
rep('die "copia $b din S8 nu se verifică."', 'die "copia $b din S9 nu se verifică."')
rep('verificate privat de GG-ISS070-Garda, GG-S9-Identitate)', 'verificate privat de GG-S10-Construire)')
rep('lipsește din GG-VREME-R5/K1h/build (comparația', 'lipsește din GG-ISS070-GARDA/build (comparația')
rep('(UUID $uk, cel calificat de GG-ISS070-Garda) ✓"', '(UUID $uk, cel calificat de GG-S10-Construire) ✓"')
rep('(S9: module $MODS; libhao L6, OBJC-GAP,', '(S10: module $MODS; identitate r5i, libhao L6, OBJC-GAP,')
rep("niciun snapshot de dinainte șters (77A5E856, B5383CCA,", "niciun snapshot de dinainte șters (C717523B, 77A5E856, B5383CCA,")
rep('"faza": "S9"', '"faza": "S10"')
rep('"rollback_ordine": "GG-S9-Instalare --revenire (GG-SNAPSHOT-S9 --rollback: K1 si identitatea din 77A5E856, snapshot nou cu continutul S8); Cryptex si Data neatinse de S9"',
    '"rollback_ordine": "GG-S10-Instalare --revenire (GG-SNAPSHOT-S10 --rollback: K1 din C717523B, snapshot nou cu continutul S9); Cryptex si Data neatinse de S10"')
rep('=PASS (S9; snapshot nou $rt', '=PASS (S10; snapshot nou $rt')
rep('log "Pasul următor: discul în MacBook, pornire, apoi GG-S9-Dupa."', 'log "Pasul următor: discul în MacBook, pornire, apoi GG-S10-Dupa."')
rep('[[ -n $I_NEW ]] && MODS="${MODS:+$MODS }I"   # S9: K I', '[[ -n $I_NEW ]] && MODS="${MODS:+$MODS }I"   # S10: doar K')
rep('# S9: nu (libhao L6 rămâne)', '# S10: nu (libhao L6 rămâne)')
rep('module $MODS (K1m ${K_NEW:0:8}, identitate r5i ${I_NEW:0:8}); libhao L6 ${CUR_LIBHAO:0:8}, OBJC-GAP r1,', 'module $MODS (K1n ${K_NEW:0:8}); identitate r5i ${I_OLD:0:8}, libhao L6 ${CUR_LIBHAO:0:8}, OBJC-GAP r1,')
for a_, b_ in [('GG-SNAPSHOT-S9', 'GG-SNAPSHOT-S10'), ('GG_SNAP_S9', 'GG_SNAP_S10'), ('VIATA_SNAP_S9', 'VIATA_SNAP_S10'), ('Snap-S9', 'Snap-S10'),
               ('GG-S9-tranzactie', 'GG-S10-tranzactie'), ('GG-S9-inventar', 'GG-S10-inventar'), ('S9r1:', 'S10r1:'), ('gg-snap-s9r1', 'gg-snap-s10r1'),
               ('GG-S9-Instalare', 'GG-S10-Instalare'), ('gg-s9-', 'gg-s10-')]:
    s = s.replace(a_, b_)
rest = [l for l in s.split('\n')[17:] if re.search(r'S9|77A5E856|K1m|r5i', l) and not l.lstrip().startswith('#') and 'KEEP_SNAPS' not in l]
for l in rest: print('MOTOR:', l[:220])
open('GG-SNAPSHOT-S10.command', 'w', encoding='utf-8').write(s)
ssha = hashlib.sha256(s.encode()).hexdigest()

s = open(os.path.join(SRC, 'GG-S9-Instalare.command'), encoding='utf-8').read()
old_hdr = s[s.index('# GG-S9-Instalare r1'):s.index('set -u')]
new_hdr = f'''# GG-S10-Instalare r1 — instalarea S10 (GG-ISS-069: K1n = K1m + GG-KEPLER-AIR-I16 r1, calificat pe Core 2), pe iMac, din contul obișnuit,
# cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ. Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S10 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S9 C717523B: K1m a03a3876 -> K1n {K1N[:8]}; identitatea r5i 68cacc08 și libhao L6 1758a308 neschimbate.
#   Cryptex (perechea S4 7cf929cb), Data, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse.
#   Precondiție: GG_S10_CONSTRUIRE=PASS pe exact k1n_sha de mai sus.
# NU atinge: Cryptex, Data, AOT, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (C717523B, 77A5E856 … BE08ECE5 rămân).
# Revenire completă la S9 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S10-Instalare.command --revenire
#   (GG-SNAPSHOT-S10 --rollback: snapshot nou cu conținutul S9 C717523B, selectat pentru pornire).
# După pornire: GG-S10-Dupa (modelmanagerd dezactivat permanent; GT 650M cu K1n instalat; meniuri, Vremea, AirDrop în ambele sensuri).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S10-<ora>.txt. Linia finală: GG_S10_INSTALARE=PASS|FAIL.
'''
assert old_hdr.count('\n') == new_hdr.count('\n'), (old_hdr.count('\n'), new_hdr.count('\n'))
s = s.replace(old_hdr, new_hdr)
rep('OUT="$R/rapoarte/Instalare-S9-$TS.txt"', 'OUT="$R/rapoarte/Instalare-S10-$TS.txt"')
a = s.index('S="$G/GG-SNAPSHOT-S9/GG-SNAPSHOT-S9.command"; SSHA='); b = s.index('\n', a)
s = s[:a] + f'S="$G/GG-SNAPSHOT-S10/GG-SNAPSHOT-S10.command"; SSHA={ssha}' + s[b:]
a = s.index('KMB="$G/GG-ISS070-GARDA'); b = s.index('SYS_UUID=')
s = s[:a] + f'KNB="$G/GG-S10/build/libGGKeplerFramebuffer.dylib"; KNSHA={K1N}; KNF="$G/GG-S10/build/libGGKeplerFramebuffer-K1n-${{KNSHA:0:8}}.dylib"\n' \
          + f'KMB="$G/GG-ISS070-GARDA/build/libGGKeplerFramebuffer-K1m-{K1M[:8]}.dylib"; KMSHA={K1M}\n' + s[b:]
rep(f'REF_SNAP={S8SNAP}', f'REF_SNAP={S9SNAP}')
rep('KEEP="77A5E856 ', 'KEEP="C717523B 77A5E856 ')
s = s.replace('GG_S9_INSTALARE', 'GG_S10_INSTALARE').replace('GG-SNAPSHOT-S9', 'GG-SNAPSHOT-S10').replace('Snap-S9', 'Snap-S10').replace('gg-s9-', 'gg-s10-').replace('GG_SNAP_S9_', 'GG_SNAP_S10_')
rep('(K1 și identitatea ca în S8 77A5E856, snapshot nou)', '(K1 ca în S9 C717523B, snapshot nou)')
rep('stop "nu găsesc tranzacția S9 înregistrată; nimic de revenit (MacBook-ul e pe S8)"', 'stop "nu găsesc tranzacția S10 înregistrată; nimic de revenit (MacBook-ul e pe S9)"')
rep('fin "PASS revenire: snapshot nou cu conținutul S8 77A5E856 (K1h + libhao L6 + identitatea r5h), selectat pentru pornire"',
    'fin "PASS revenire: snapshot nou cu conținutul S9 C717523B (K1m + identitatea r5i + libhao L6), selectat pentru pornire"')
old_pre = s[s.index('GQ=$(ls -t'):s.index('parola\nsnapl')]
new_pre = '''CQ=$(ls -t "$G"/GG-S10/rapoarte/S10-Construire-*.txt 2>/dev/null | head -1)
[[ -n $CQ ]] && grep -q "GG_S10_CONSTRUIRE=PASS k1n_sha=$KNSHA " "$CQ" || stop "ultima GG-S10-Construire nu e PASS pe K1n ${KNSHA:0:8} (${CQ:-niciun raport}); nu instalez nimic"
echo "  construirea și proba K1n: $(basename "$CQ") PASS"
[[ -f $KMB && $(sha "$KMB") == "$KMSHA" ]] || stop "copia K1m ${KMSHA:0:8} (baza exporturilor) lipsește: $KMB"
pin_copy K1n "$KNB" "$KNSHA" "$KNF"
'''
s = s.replace(old_pre, new_pre)
rep('stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 77A5E856 (S8); nu schimb nimic"', 'stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu C717523B (S9); nu schimb nimic"')
rep("selectat pentru pornire 77A5E856 (S8) ✓; lanțul complet ✓", "selectat pentru pornire C717523B (S9) ✓; lanțul complet ✓")
rep('nimic scris pe disc, MacBook-ul pornește ca înainte (S8)"', 'nimic scris pe disc, MacBook-ul pornește ca înainte (S9)"')
rep('echo "=== 3. aplicarea (~3 min): K1m și identitatea r5i în snapshotul nou"', 'echo "=== 3. aplicarea (~3 min): K1n în snapshotul nou"')
rep('stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S8)"', 'stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S9)"')
rep('echo "  Snapshot nou: K1m ${KMSHA:0:8} (garda de meniuri), identitatea r5i ${IDSHA:0:8} (fără copia ARCHIVE); libhao L6, Cryptex S4, Data, OBJC-GAP, symptomsd: neatinse."',
    'echo "  Snapshot nou: K1n ${KNSHA:0:8} (K1m + AIR-I16 pentru GT 650M); identitatea r5i, libhao L6, Cryptex S4, Data, OBJC-GAP, symptomsd: neatinse."')
rep('echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S9-Instalare.command --revenire   (RTOKEN $RTK)"', 'echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S10-Instalare.command --revenire   (RTOKEN $RTK)"')
rep('apoi ~/Desktop/Golden/GG-ETAPA2/GG-S9-Dupa.command"', 'apoi ~/Desktop/Golden/GG-ETAPA2/GG-S10-Dupa.command"')
rest = [l for l in s.split('\n')[12:] if re.search(r'S9|77A5E856|r5i|IDSHA|IDF|KMF', l) and 'KEEP=' not in l and 'C717523B (K1m + identitatea r5i' not in l and 'identitatea r5i, libhao' not in l]
for l in rest: print('INST:', l[:220])
open('GG-S10-Instalare.command', 'w', encoding='utf-8').write(s)
print('motor', ssha[:8], 'instalare', hashlib.sha256(s.encode()).hexdigest()[:8])
