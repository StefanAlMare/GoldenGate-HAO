#!/usr/bin/env python3
# mkdupa19.py — derivă GG-S19-Dupa r1 din GG-S18-Dupa r1 2747ea66: aceleași verificări ale S18, identitatea r5k în loc de r5j,
# secțiunea SwiftPM pe lansatorul instalat (pas 0s) și memoria informativă (S19 nu schimbă nimic din memorie).
# Utilizare: python3 mkdupa19.py <GG-S18-Dupa.command> <ieșire GG-S19-Dupa.command> "<dd.mm.yyyy HH:MM>"
import hashlib, re, sys
src, dst, stamp = sys.argv[1], sys.argv[2], sys.argv[3]
raw = open(src, 'rb').read()
assert hashlib.sha256(raw).hexdigest() == '2747ea667adf9d3661ae3a522b43ab491438097d04830c179f028b6bcc6a8c31', 'sursa nu e GG-S18-Dupa r1 2747ea66'
t = raw.decode('utf-8')
L = t.split('\n')
assert L[0] == '#!/bin/bash' and L[18] == 'set -u' and L[1].startswith('# GG-S18-Dupa r1 ') and L[17].startswith('# Raport: ')
HDR = r'''# GG-S19-Dupa r1 (@STAMP@) — acceptanța S19 (identitatea HAO r5k 08257ea8 = r5j + GG-HAO-CF-IDENTITY r3, GG-ISS-010; cauza comună pentru
#   SwiftPM GG-ISS-011 și xcodebuild GG-ISS-009), după pornirea din snapshotul S19. DOAR CITIRE, fără sudo, fără întrebări (doar parola SSH o dată); nu schimbă
#   nimic în sistemul MacBook-ului (verdictul HAO în ~/Developer/GG-S19D, SwiftPM în ~/Developer/GG-S19S, ambele șterse la sfârșit). Derivată din GG-S18-Dupa r1
#   2747ea66 prin mkdupa19.py: aceleași verificări ca în S18 (libhao L13, K1q, cele 959 cache-uri, garda G6, meniul, căderile), plus SwiftPM pe lansatorul real.
# Credit: KGP / HAO-X299 (kgp-macPro/HAO-X299 @ 5f82c2ee, patch 0004); lythka / HAO și contributorii.
#   pas 0   ce a pornit: snapshotul S19 din GG-S19-tranzactie.json; identitatea r5k pe disc și încărcată de sharingd; libhao L13, K1q, garda AVC r2,
#           avconferenced, ingress, OBJC-GAP, symptomsd, lansatorul d838eee0 neschimbate; cache-ul Cryptex 72C64D87 neatins; (iMac) sondele arm64 idprobe3, cprobe
#   pas 0a–0e cache-urile din usr/lib/hao/aot = manifestul 74aa279e (neschimbat din S18), verdictul HAO L13, garda G6, marcajul --auto, modelmanagerd
#   pas 0s  SwiftPM pe lansatorul instalat. Martorul (regula I): același lansator d838eee0 cu r5j, în S18, dădea defectul (SPM-R4-20261215-152635, SPM-R5-20261215-153841).
#           B  un program pornit prin /usr/libexec/hao încarcă /usr/lib/hao/libhao_identity.dylib = r5k (comutatorul onorat)
#           I  sonda Swift, direct și prin „hao --”: Bundle.main și numele = programul (S18: DIFERIT pe ambele); lansatorul rămâne restricționat
#           C  program C care încarcă CoreFoundation târziu: pachetul principal = programul (cârligul de după dlopen)
#           T  swiftc fără DEVELOPER_DIR și fără -tools-directory își ia bibliotecile Swift din Xcode (S18: din CommandLineTools)
#           L  legarea x86_64, ținta macOS 12, fără ajutor: GG_SWIFTC_OK (S18: 300 s fără rezultat)
#           X  xcodebuild -resolvePackageDependencies: rc 0, fără unableToFind (S18: rc 74, „hao: error … unableToFind(tool: swift)”)
#           S  swift build --arch x86_64, pachet fără platforms, fără -Xswiftc -tools-directory: GG_PKG_OK (S18/R3: cădea la bibliotecile de compatibilitate)
#   pas 1–3 și meniul: ca în S18 (jurnalul, căderile, sandbox, bugetul de cod, garda de meniuri r3 în Finder)
#   memorie GG-ISS-053: informativ (S19 nu schimbă nimic din memorie): findmylocateagent față de S18 (15,6 MB din 31 opriri în 42 min).
# Linii finale: GG_DUPA19_IDENTITATE, _SWIFTPM, _AOT, _HAO, _VOICEOVER, _K1Q, _MENIU, _BUGET, _MEMORIE, _SANDBOX, _BOOTARG, _ISS053, _JETSAM, _CADERI, _ISS063,
#   _ISS070; GG_S19_DUPA=PASS|FAIL.
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Dupa-S19-<ora>.txt (+ dosar). Revenire: GG-S19-Instalare.command --revenire (discul la iMac) sau pornire din S18 CFDD2F97.'''.replace('@STAMP@', stamp)
t = '\n'.join([L[0]] + HDR.split('\n') + L[18:])

def rep(old, new, n=1):
    global t
    c = t.count(old)
    assert c == n, (c, n, old[:120])
    t = t.replace(old, new)

rep('OUT="$R/rapoarte/Dupa-S18-$S.txt"; D="$R/rapoarte/Dupa-S18-$S"', 'OUT="$R/rapoarte/Dupa-S19-$S.txt"; D="$R/rapoarte/Dupa-S19-$S"')
rep('TXJ="$G/GG-SNAPSHOT-S18/GG-S18-tranzactie.json"', 'TXJ="$G/GG-SNAPSHOT-S19/GG-S19-tranzactie.json"')
rep('R5J=3f3fa2282dbcf742497433f978eaba9710704d45b4cc4fec4689a5adc62e8800   # GG_ISS075_R5J=PASS (ISS075-Identitate-r5j-20261214-032201.txt)\n',
    'R5K=08257ea817fdbb5d480a190768dfb8336f42978680be3390fda73dad64fcc9fc   # GG_CFID_R5K=PASS r3 (CFID-r5k-20261215-165245.txt); înainte r5j 3f3fa228 (S15–S18)\n'
    'IDP="$G/GG-S18/CFID/src/idprobe3.swift"; IDPSHA=5c3cd83d0698a9cf8f9453e45701e6395b57854145b14edb883a2bf1a7ea524e   # sonda de identitate 3 r2\n'
    'CPR="$G/GG-S18/CFID/src/cprobe.c"; CPRSHA=1ff61838e8b9e6bf8ab756e0fd901091e91c7b2eaca5ffe0b202eaaa6f2d247e   # programul C cu CoreFoundation încărcat târziu\n')
rep('FMS17=20593; FMPRAG=18545   # KB: findmylocateagent la oprirea jetsam în S17 (media din 11 opriri) și pragul S18 (cu 2 MB mai puțin)\n',
    '# memoria: informativă în S19; referința S18 = findmylocateagent la oprirea jetsam, media 15,6 MB din 31 opriri (Dupa-S18-20261215-130826)\n')
rep('CP="/tmp/gg-s18dupa-%C"; PASS=0;', 'CP="/tmp/gg-s19dupa-%C"; PASS=0;')
rep('VVO="?"; VMEN="?"\n', 'VVO="?"; VMEN="?"; VID="?"; VSPM="?"\n')
rep('fin(){ echo "=== rezumat S18-Dupa: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"\n',
    'fin(){ echo "=== rezumat S19-Dupa: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"\n  echo "GG_DUPA19_IDENTITATE=${VID}"; echo "GG_DUPA19_SWIFTPM=${VSPM}"\n')
t = t.replace('GG_DUPA18_', 'GG_DUPA19_')
rep('[ "$FAIL" = 0 ] && echo "GG_S18_DUPA=PASS" || echo "GG_S18_DUPA=FAIL"', '[ "$FAIL" = 0 ] && echo "GG_S19_DUPA=PASS" || echo "GG_S19_DUPA=FAIL"')
rep('echo "GG_S18_DUPA_END $(date \'+%F %T\')"; echo "Spune-mi „gata S18”."', 'echo "GG_S19_DUPA_END $(date \'+%F %T\')"; echo "Spune-mi „gata S19”."')
rep('echo "GG_S18_DUPA r1 start $(date \'+%F %T\')"', 'echo "GG_S19_DUPA r1 start $(date \'+%F %T\')"')
rep("DP=$(pgrep -f 'GG-S1[1-7]-(Dupa|Restart|Instalare|Pregatire|Final|AirDrop|Urmarire|Sonda[A-Z0-9-]*|Test-[A-Z]+)\\.command|GG-S18-(Instalare|Pregatire)\\.command|GG-L1[0-9]-Construire\\.command|GG-SPM-R3\\.command|GG-K1q-Construire\\.command|GG-ISS0(53|68|70|75|76)-[A-Za-z0-9-]+\\.command' | tr '\\n' ' ')",
    "DP=$(pgrep -f 'GG-S1[1-8]-(Dupa|Restart|Instalare|Pregatire|Final|AirDrop|Urmarire|Sonda[A-Z0-9-]*|Test-[A-Z]+)\\.command|GG-S19-(Instalare|Pregatire)\\.command|GG-L1[0-9]-Construire\\.command|GG-SPM-R[0-9]\\.command|GG-CFID-[A-Za-z0-9-]+\\.command|GG-K1[a-z]-Construire\\.command|GG-ISS0(53|68|70|75|76)-[A-Za-z0-9-]+\\.command' | tr '\\n' ' ')")
# sondele arm64, compilate pe iMac înainte de parola SSH (aceleași comenzi ca GG-CFID r2 pas 0, care au mers pe iMac la 16:43)
rep('gg_mb_gaseste "$T" || { echo "GG_S18_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA\n',
    r'''echo "=== pas 0 (iMac): sondele arm64 pentru SwiftPM (idprobe3 ${IDPSHA:0:8}, cprobe ${CPRSHA:0:8}; ≤1 min)"
SO="$D/sonde"; mkdir -p "$SO"; SONDE=0
if [ "$(shasum -a 256 "$IDP" 2>/dev/null | cut -d' ' -f1)" = "$IDPSHA" ] && [ "$(shasum -a 256 "$CPR" 2>/dev/null | cut -d' ' -f1)" = "$CPRSHA" ]; then
  sw=$(xcrun --find swiftc 2>/dev/null); cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
  [ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
  if [ -x "$sw" ] && [ -x "$cc" ] && [ -d "$sdk" ] \
     && perl -e 'alarm 240; exec @ARGV' "$sw" -target arm64-apple-macos14.0 -sdk "$sdk" -O "$IDP" -o "$SO/idprobe3" > "$SO/swiftc.log" 2>&1 \
     && codesign --force --sign - "$SO/idprobe3" >/dev/null 2>&1 && [ "$(lipo -archs "$SO/idprobe3" 2>/dev/null)" = arm64 ] \
     && perl -e 'alarm 120; exec @ARGV' "$cc" -arch arm64 -mmacosx-version-min=14.0 -isysroot "$sdk" -O2 -Wall "$CPR" -o "$SO/cprobe" > "$SO/clang.log" 2>&1 \
     && codesign --force --sign - "$SO/cprobe" >/dev/null 2>&1 && [ "$(lipo -archs "$SO/cprobe" 2>/dev/null)" = arm64 ]; then
    SONDE=1; S_ID=$(shasum -a 256 "$SO/idprobe3" | cut -d' ' -f1); S_CP=$(shasum -a 256 "$SO/cprobe" | cut -d' ' -f1)
    inf "sondele arm64 compilate pe iMac: idprobe3 ${S_ID:0:8}, cprobe ${S_CP:0:8} ($("$sw" --version 2>&1 | head -1 | cut -c1-70))"
  else nv "sondele arm64 nu s-au compilat pe iMac (B, I și C se sar; T, L, X și S rulează):"; tail -4 "$SO/swiftc.log" "$SO/clang.log" 2>/dev/null | sed 's/^/    /'; fi
else nv "sursele sondelor lipsesc sau diferă ($IDP ${IDPSHA:0:8}, $CPR ${CPRSHA:0:8}): B, I și C se sar"; fi
gg_mb_gaseste "$T" || { echo "GG_S19_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
''')
rep('/tmp/gg-(a28|dif|s8|s9|s10|s16|s17|s18|avcq)', '/tmp/gg-(a28|dif|s8|s9|s10|s16|s17|s18|s19|avcq|l13|spm|cfid)')
rep('[ -n "$WANT" ] || stop "tranzacția S18 nu e înregistrată ($TXJ): GG-S18-Instalare n-a ajuns la capăt"',
    '[ -n "$WANT" ] || stop "tranzacția S19 nu e înregistrată ($TXJ): GG-S19-Instalare n-a ajuns la capăt"')
rep('[ "$OG" = "$GEN13" ] && ok "tranzacția S18: cache-urile de sistem sunt generația L13 (${GEN13:0:8}), ${ON:-?} fișiere, manifestul ${MSHA:0:8}" || ko "tranzacția S18: generația cache-urilor ${OG:-?} (așteptat L13 ${GEN13:0:8})"',
    '[ "$OG" = "$GEN13" ] && ok "tranzacția S19: cache-urile de sistem sunt tot generația L13 (${GEN13:0:8}), ${ON:-?} fișiere, manifestul ${MSHA:0:8} (neschimbate din S18)" || ko "tranzacția S19: generația cache-urilor ${OG:-?} (așteptat L13 ${GEN13:0:8})"')
rep('[ "$SNAP" = "$WANT" ] && ok "MacBook pornit din snapshotul S18 (${WANT:0:8})" || stop "MacBook-ul nu e pornit din S18 ${WANT:0:8} (snapshot ${SNAP:-?})"',
    '[ "$SNAP" = "$WANT" ] && ok "MacBook pornit din snapshotul S19 (${WANT:0:8})" || stop "MacBook-ul nu e pornit din S19 ${WANT:0:8} (snapshot ${SNAP:-?})"')
rep('[ "$MIN" -ge 120 ] || inf "folosit doar $MIN min de la pornire: verdictul de memorie e mai sigur după câteva ore de folosire normală"',
    '[ "$MIN" -ge 30 ] || inf "folosit doar $MIN min de la pornire: imaginea meniului și a căderilor e mai sigură după folosire normală"')
rep('eq /usr/lib/hao/libhao_identity.dylib "${R5J:0:8}" "identitatea r5j (GG-HAO-IDENTITY-AKS57 r2) neschimbată"',
    'eq /usr/lib/hao/libhao_identity.dylib "${R5K:0:8}" "identitatea r5k instalată (r5j GG-HAO-IDENTITY-AKS57 r2 + GG-HAO-CF-IDENTITY r3)"')
rep('ok "sharingd rulează prin /usr/lib/hao/libhao.dylib (= L13 $L13 pe disc, pornit după S18: comutatorul onorat)"',
    'ok "sharingd rulează prin /usr/lib/hao/libhao.dylib (= L13 $L13 pe disc, neschimbat din S18)"')
rep('ok "sharingd are încărcată /usr/lib/hao/libhao_identity.dylib (= r5j ${R5J:0:8} pe disc)"',
    'ok "sharingd are încărcată /usr/lib/hao/libhao_identity.dylib (= r5k ${R5K:0:8} pe disc, pornit după S19: comutatorul onorat)"')
rep('echo "=== pas 0a: usr/lib/hao/aot = cele ${ON:-?} cache-uri din manifestul S18 ${MSHA:0:8} (~2 min pentru sha256)"',
    'echo "=== pas 0a: usr/lib/hao/aot = cele ${ON:-?} cache-uri din manifestul S18 ${MSHA:0:8}, neschimbate în S19 (~2 min pentru sha256)"')
n18d = t.count('GG-S18D'); assert n18d == 11, n18d
t = t.replace('GG-S18D', 'GG-S19D')
rep('ko "garda de meniuri r3 nu apare armată în Finder (${MN3:-0} procese cu r3): K1q nu e cel încărcat sau Finder nu a pornit după S18"',
    'ko "garda de meniuri r3 nu apare armată în Finder (${MN3:-0} procese cu r3): K1q nu e cel încărcat sau Finder nu a pornit după S19"')

# SwiftPM pe lansatorul instalat: înainte de jurnal, ca eventualele căderi ale uneltelor să intre în analiza de la pas 2–3
SPM = open(sys.argv[0].replace('mkdupa19.py', 'sectiune-swiftpm.sh'), encoding='utf-8').read()
assert SPM.endswith('\n') and SPM.startswith('echo "=== pas 0s: SwiftPM')
rep('echo "=== pas 1: jurnalul de la pornire', SPM + 'echo "=== pas 1: jurnalul de la pornire')

# memoria: informativă (S19 nu schimbă memoria; fără probe noi de memorie)
i = t.index('echo "=== memoria GG-ISS-053: findmylocateagent la oprirea jetsam, față de S17')
j = t.index('\nfin\n', i)
assert t.count('\nfin\n') == 1 and t.endswith('\nfin\n')
MEM = r'''echo "=== memoria GG-ISS-053 (informativ: S19 nu schimbă nimic din memorie): findmylocateagent la oprirea jetsam, față de S18 (15,6 MB din 31 opriri; limita fatală 15 MB)"
read -r FN FM FMIN FMAX <<< "$(kv FMLA)"
mb(){ perl -e 'my $s = sprintf "%.1f", $ARGV[0] / 1024; $s =~ tr/./,/; print $s' "${1:-0}"; }
FR=$(r 20 'pgrep -x findmylocateagent | head -1' < /dev/null)
case "${FN:-}" in
  ''|*[!0-9]*) inf "memoria findmylocateagent: analiza nu a dat rezultat"; VMEM="neanalizat (informativ)";;
  0) inf "findmylocateagent: nicio oprire de memorie de la pornire ($([ -n "$FR" ] && echo "rulează, pid $FR" || echo "nu rulează acum"))"; VMEM="0 opriri (informativ)";;
  *) inf "findmylocateagent: media la oprire $(mb "$FM") MB din $FN opriri (min $(mb "$FMIN"), max $(mb "$FMAX")); S18: 15,6 MB din 31 opriri"
     VMEM="findmylocateagent media $(mb "$FM") MB din $FN opriri (S18 15,6 MB; informativ)"
     [ "${MIN:-0}" -gt 0 ] && inf "ritm: $(( FN * 60 / MIN )) opriri pe oră (S18: 44 pe oră în primele 42 min)";;
esac'''
t = t[:i] + MEM + t[j:]

# nimic din S18 nu trebuie să rămână acolo unde S19 e cel care rulează
for bad in ['GG_S18_DUPA', 'GG_DUPA18', 'Dupa-S18-$S', 'GG-S18-tranzactie', 'gata S18', 'R5J', 'FMS17', 'FMPRAG', 'gg-s18dupa', 'GG-S18D']:
    assert bad not in t, bad
for keep in ['GG-S18-AOT-manifest-${MSHA:0:8}.txt', 'GG-S18/unelte/gg-aot-clasificare.pl', 'eq /usr/libexec/hao d838eee0']:
    assert t.count(keep) == 1, keep
open(dst, 'w', encoding='utf-8').write(t)
print('OK', dst, hashlib.sha256(t.encode()).hexdigest(), t.count('\n'), 'linii')
