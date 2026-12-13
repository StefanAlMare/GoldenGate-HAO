import re
s = open('L9.command', encoding='utf-8').read()
L = s.split('\n')
def find(prefix, start=0):
    for i in range(start, len(L)):
        if L[i].startswith(prefix): return i
    raise SystemExit('nf: ' + prefix)
# 1. header (lines 2..14 -> index 1..13)
i14 = find('# Rezultat: GG-ETAPA2/build/libhao-L9.dylib')
L[1:i14 + 1] = [
 '# GG-L10-Construire r1 (13.12.2026; GG-ISS-068 AirDrop; regula proprietar „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.',
 '# Candidatul libhao L10 = L9 instalat în S11 (4195ee07 = L8 + 28 XPC-USERSESSION r2) + 29 GG-HAO-SWIFT-ACFUNCS r1',
 '#   (GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch 4a50cf88) = c29c81e2. Reparația: țintele actorilor Swift distributed din cod oaspete',
 '#   (__swift5_acfuncs) devin vizibile pentru runtime-ul Swift nativ: importul swift_findAccessibleFunction al lui libswiftDistributed',
 '#   e legat la HAO (căutarea nativă întâi, apoi indexul oaspete). Pentru toate procesele traduse cu actori distributed (rapportd: PairVerify).',
 '# Pași: 0 intrări (20 patch-uri fixate, fixture-ul ACFUNCS compilat pe iMac: oracol x86_64, oaspete arm64 -Onone/-O); 1 arborele + 26 + 27',
 '#   + 28 r2 (= L9 4195ee07) + 29 (= c29c81e2), compilarea L10 + hao-r privat; 2 față de L9 instalat (exporturi identice); 3 ACFUNCS: martorul',
 '#   pe HAO instalat (L9) trebuie să dea ExecuteDistributedTargetError, L10 (JIT, -O, interpretor, AOT) = oracolul; 4 ERRBOX, 5 GENRES și 07,',
 '#   6 USDZ, 7 STACKWORDS, 8 jurnalul, 9 MAINSTACK (regresii, pe L10); 10 XPC-USERSESSION r2 în binar (codul lui 28 neschimbat față de L9).',
 '# Rezultat: GG-ETAPA2/build/libhao-L10.dylib + GG-ETAPA2/build/L10-candidat.txt. Raport: GG-ETAPA2/rapoarte/L10-Construire-<ora>.txt.',
]
s = '\n'.join(L)
# final-line comment
s = s.replace('# Linia finală: GG_L9_CONSTRUIRE=PASS|FAIL (regresii PASS și testul ca root PASS).', '# Linia finală: GG_L10_CONSTRUIRE=PASS|FAIL (ACFUNCS și regresiile PASS).')
# 2. paths
s = s.replace('mkdir -p "$D/rapoarte" "$D/build" "$D/l9"; OUT="$D/rapoarte/L9-Construire-$S.txt"; CP="/tmp/gg-l9-%C"; FB="$D/l9/fx-$S"',
              'mkdir -p "$D/rapoarte" "$D/build" "$D/l10"; OUT="$D/rapoarte/L10-Construire-$S.txt"; CP="/tmp/gg-l10-%C"; FB="$D/l10/fx-$S"')
# 3. patches
o = '28=$G/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch=c801dd0d"'
assert s.count(o) == 1
s = s.replace(o, '28=$G/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch=c801dd0d 29=$G/GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch=4a50cf88"')
s = s.replace('echo "  19 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2); scoase rămân:',
              'echo "  20 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29); scoase rămân:')
# 4. drop XR (root test) lines, add the ACFUNCS fixture
L = s.split('\n')
i = find('XR="$D/GG-L9-XUS-Root.command"')
assert L[i + 1].startswith('echo "  testul ca root:')
DIST = open('dist.swift', encoding='utf-8').read().rstrip('\n')
L[i:i + 2] = ["cat > \"$FB/dist.swift\" <<'DISTEOF'"] + DIST.split('\n') + ['DISTEOF',
 '[ "$(shasum -a 256 "$FB/dist.swift" | cut -c1-8)" = 2f517776 ] || { echo "STOP: fixture-ul ACFUNCS (dist.swift) nu are sha256 2f517776"; exit 1; }',
 'echo "  fixture-ul ACFUNCS: dist.swift 2f517776 (actor distributed + sistem de actori care execută ținta prin executeDistributedTarget)"']
s = '\n'.join(L)
# 5. RP and compile block
s = s.replace('RP=/Users/gg-user/Developer/GG-L9/t/lib', 'RP=/Users/gg-user/Developer/GG-L10/t/lib')
o = 'stiva_c.swift -o s-arm64-O ) > "$FB/sw.log" 2>&1 \\'
assert s.count(o) == 1
s = s.replace(o, 'stiva_c.swift -o s-arm64-O &&\n'
  '  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library dist.swift -o d-x86_64 &&\n'
  '  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library dist.swift -o d-arm64-Onone &&\n'
  '  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library dist.swift -o d-arm64-O ) > "$FB/sw.log" 2>&1 \\')
s = s.replace('&& echo "  fixture-uri Swift compilate pe iMac (errnil, GENRES rev. 4, STACKWORDS:',
              '&& echo "  fixture-uri Swift compilate pe iMac (ACFUNCS dist: x86_64 oracol, arm64 -Onone/-O; errnil, GENRES rev. 4, STACKWORDS:')
# 6. drop the sudo block
L = s.split('\n')
i = find('echo "=== parola sudo a MacBook-ului')
j = find('echo "  parola acceptată', i)
L[i:j + 1] = ['echo "  fără sudo: L10 nu schimbă codul XPC al lui 28 r2 (testat ca root pe L9: L9-XUS-Root PASS 27/27); de aici merge singur, circa 30–60 de minute"']
s = '\n'.join(L)
# 7. scp list: add the dist fixtures
o = '"${SCP[@]}" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O"'
assert s.count(o) == 1
s = s.replace(o, '"${SCP[@]}" "$FB/d-x86_64" "$FB/d-arm64-Onone" "$FB/d-arm64-O" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O"')
# 8. installed-libhao check: L9
o = re.search(r'\[ "\$L0" = 1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910 \][^\n]*', s).group(0)
s = s.replace(o, '[ "$L0" = 666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f ] && ok "instalat = libhao L9 666f6f2a (S11; referința exporturilor și martorul defectului)" || stop "libhao instalat ${L0:0:16} nu e L9 666f6f2a"')
s = s.replace('+ 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2"\nmkdir -p "$M/arbore"', '+ 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2 (= L9) + 29 SWIFT-ACFUNCS r1"\nmkdir -p "$M/arbore"')
# 9. apply 29 after 28's digest check
o = re.search(r'\[ "\$\(dig \| cut -c1-8\)" = 4195ee07 \][^\n]*', s).group(0)
s = s.replace(o, o + '\n'
  'patch -p1 --fuzz=0 --dry-run < "$M/in/29.patch" > "$M/p-29.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/29.patch" >> "$M/p-29.log" 2>&1 || { cat "$M/p-29.log"; stop "29 nu se aplică fără fuzz"; }\n'
  '[ -z "$(find . \\( -name \'*.rej\' -o -name \'*.orig\' \\) ! -path \'./build/*\')" ] || stop "patch 29 a lăsat .rej/.orig"\n'
  '[ "$(dig | cut -c1-8)" = c29c81e2 ] && [ "$(shasum -a 256 src/swift.c | cut -c1-8)" = d87a09ca ] && ok "+ 29 SWIFT-ACFUNCS r1 = c29c81e2, swift.c d87a09ca (verificat în VM pe arborele reconstruit)" || stop "digestul după 29 diferă de c29c81e2"')
# 10. warnings: swift.c too
s = s.replace("nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session)\\.c:[0-9]+:[0-9]+: warning' \"$M/make-L9.log\")",
              "nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift)\\.c:[0-9]+:[0-9]+: warning' \"$M/make-L9.log\")")
s = s.replace('ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c fără avertismente (fișierele schimbate de 26, 27 și 28)"',
              'ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c fără avertismente (fișierele schimbate de 26, 27, 28 și 29)"')
s = s.replace("$(grep -m2 -E '(^|/)(bridge|runtime|swiftcc|xpc_session)\\.c:[0-9]+:[0-9]+: warning'",
              "$(grep -m2 -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift)\\.c:[0-9]+:[0-9]+: warning'")
# 11. step 2 rewrite (vs installed L9)
L = s.split('\n')
i = find('echo "=== 2: față de libhao L6 instalat 1758a308"')
j = find('  echo "GG_L9_TREE=', i)
L[i:j + 1] = [
 'echo "=== 2: față de libhao L9 instalat 666f6f2a"',
 'N="$M/libhao-L9.dylib"; SN=$(shasum -a 256 "$N" | cut -d\' \' -f1); UN=$(otool -l "$N" | awk \'/LC_UUID/{getline;getline;print $2; exit}\'); U0=$(otool -l "$HL/libhao.dylib" | awk \'/LC_UUID/{getline;getline;print $2; exit}\')',
 'echo "  candidat L9: sha256 $SN, $(stat -f %z "$N") B, UUID $UN (instalat: $U0)"',
 '[ -n "$UN" ] && [ -n "$U0" ] && [ "$UN" != "$U0" ] && ok "LC_UUID nou (cache-urile AOT ale L9 devin învechite și se refac)" || ko "LC_UUID lipsă sau egal cu cel instalat"',
 'd0=$(otool -L "$HL/libhao.dylib" | tail -n +2 | awk \'{print $1}\' | sort | tr \'\\n\' \' \'); d1=$(otool -L "$N" | tail -n +2 | awk \'{print $1}\' | sort | tr \'\\n\' \' \')',
 '[ "$d0" = "$d1" ] && ok "dependențe identice cu L9 instalat" || ko "dependențe diferite: [$d1] față de [$d0]"',
 'nm -gU "$HL/libhao.dylib" | awk \'{print $3}\' | sort > "$M/ex0.txt"; nm -gU "$N" | awk \'{print $3}\' | sort > "$M/ex1.txt"',
 'rem=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | tr \'\\n\' \' \'); add=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | tr \'\\n\' \' \')',
 'echo "  exporturi scoase: ${rem:-niciunul}"; echo "  exporturi noi (L_ADD pentru tranzacție): ${add:-niciunul}"',
 '[ -z "${rem// /}" ] && [ -z "${add// /}" ] && ok "exporturi identice cu L9 instalat ($(comm -12 "$M/ex0.txt" "$M/ex1.txt" | wc -l | tr -d \' \'))" || ko "exporturi diferite: scoase [$rem], noi [$add]"',
 'nm -gU "$N" | grep -q -E \'_hao_find_accessible|_acf_\' && ko "funcțiile lui 29 sunt exportate (trebuie să fie statice)" || ok "funcțiile lui 29 (hao_find_accessible, acf_*) nu sunt exportate"',
 '[ "$(strings -a "$N" | grep -c \'swift acfuncs: %s\')" -ge 1 ] && ok "mesajul de diagnostic al lui 29 e în binar" || ko "mesajul de diagnostic al lui 29 lipsește din binar"',
 '{ echo "GG_L9_LIBHAO_SHA256=$SN"; echo "GG_L9_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_L9_LIBHAO_UUID=$UN"; echo "GG_L9_L_ADD=$(printf \'%s\' "$add" | sed \'s/ *$//\')"; echo "GG_L9_L_REM=$(printf \'%s\' "$rem" | sed \'s/ *$//\')"',
 '  echo "GG_L9_TREE=L9 4195ee07 (L8 42612d45 + 28 XPC-USERSESSION r2 c801dd0d) + 29 SWIFT-ACFUNCS r1 4a50cf88 = c29c81e2"; } > "$M/L9-candidat.txt"',
]
s = '\n'.join(L)
# 12. step 10 removal (root) on the iMac side
L = s.split('\n')
i = find('echo "=== 10: GG-HAO-XPC-USERSESSION r2 ca root')
j = find('[ -f "$D/build/L9-candidat.txt" ] && echo "GG_L9_XUS=', i)
del L[i:j + 1]
s = '\n'.join(L)
s = s.replace('V=$(grep -m1 -o \'GG_L9_VERDICT=[A-Z]*\' "$OUT" | cut -d= -f2); X=$(grep -m1 -o \'GG_L9_XUS=[A-Z]*\' "$OUT" | cut -d= -f2)\nF=FAIL; [ "${V:-}" = PASS ] && [ "${X:-}" = PASS ] && F=PASS',
              'V=$(grep -m1 -o \'GG_L9_VERDICT=[A-Z]*\' "$OUT" | cut -d= -f2); A=$(grep -m1 -o \'GG_L9_ACF=[A-Z]*\' "$OUT" | cut -d= -f2)\nF=FAIL; [ "${V:-}" = PASS ] && [ "${A:-}" = PASS ] && F=PASS')
s = s.replace('echo; echo "Raport: $OUT"; echo "Regresii: ${V:-FAIL}; XPC-USERSESSION r2 ca root: ${X:-FAIL}"; echo "GG_L9_CONSTRUIRE=$F"',
              'echo; echo "Raport: $OUT"; echo "Probă privată (ACFUNCS + regresii): ${V:-FAIL}; ACFUNCS: ${A:-FAIL}"; echo "GG_L9_CONSTRUIRE=$F"')
# 13. ACFUNCS step after T3
o = 'T3=$(date "+%Y-%m-%d %H:%M:%S")\n'
assert s.count(o) == 1
ACF = r'''T3=$(date "+%Y-%m-%d %H:%M:%S")
echo "=== 3: ACFUNCS (GG-ISS-068): actor distributed oaspete executat prin executeDistributedTarget nativ, față de oracolul nativ x86_64"
chmod +x d-x86_64 d-arm64-Onone d-arm64-O 2>/dev/null; codesign -s - -f d-x86_64 d-arm64-Onone d-arm64-O > /dev/null 2>&1
dr(){ local w=$1; local cmd=()
  case $w in oracol) cmd=(./d-x86_64);; inst) cmd=(env HAO_NO_AOT=1 /usr/libexec/hao -- "$W/d-arm64-Onone");; cand) cmd=(env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/d-arm64-Onone");;
    candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/d-arm64-O");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/d-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aotd" "$H" -- "$W/d-arm64-O");; esac
  t 120 "${cmd[@]}" < /dev/null > d-$w.raw 2> d-$w.err; echo $? > d-$w.rc; grep '^REZ' d-$w.raw > d-$w.txt; }
dst(){ local r; r=$(cat d-$1.rc); if [ "$r" = 0 ] && cmp -s d-oracol.txt d-$1.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 d-$1.txt | cut -c5-120)"; fi; }
dr oracol; sed 's/^/    oracol /' d-oracol.txt
[ "$(grep -c . d-oracol.txt)" = 7 ] && grep -q '^REZ 1 salut Golden 7$' d-oracol.txt && grep -q '^REZ 6 eroare voita$' d-oracol.txt && grep -q '^REZ gata SFARSIT a1$' d-oracol.txt \
  && ok "oracolul nativ x86_64 ACFUNCS: 7 linii REZ, încheiat curat" || stop "oracolul nativ ACFUNCS nu s-a încheiat curat ($(sig "$(cat d-oracol.rc)"), $(head -2 d-oracol.txt | tr '\n' ' ' | cut -c1-160))"
dr inst; sed 's/^/    L9 instalat /' d-inst.txt | head -4
if grep -q 'ExecuteDistributedTargetError' d-inst.txt d-inst.raw d-inst.err 2>/dev/null; then ok "martorul: HAO instalat (L9) reproduce defectul ISS-068 (ExecuteDistributedTargetError)"
elif [ "$(dst inst)" = "=" ]; then ko "martorul NU reproduce: HAO instalat (L9) dă deja rezultatul oracolului (proba nu exercită defectul)"
else inf "martorul pe L9: altă eroare decât cea așteptată: $(dst inst); stderr: $(head -2 d-inst.err | tr '\n' ' ' | cut -c1-160)"; fi
AF=0
for m in cand candO interp; do dr $m; e=$(dst $m); [ "$e" = "=" ] && ok "ACFUNCS $m = oracolul (7 linii REZ)" || { AF=1; ko "ACFUNCS $m: $e"; diff d-oracol.txt d-$m.txt | head -6 | cut -c1-160 | sed 's/^/    /'; head -3 d-$m.err | cut -c1-200 | sed 's/^/    stderr: /'; }; done
grep -q "swift acfuncs: bound libswiftDistributed's swift_findAccessibleFunction import (1 slot" d-cand.err && ok "L10 a legat importul swift_findAccessibleFunction al lui libswiftDistributed (1 slot)" || { AF=1; ko "L10 nu a raportat legarea: $(grep -m1 'swift acfuncs' d-cand.err | cut -c1-200)"; }
mkdir -m 700 aotd; lung 900 "AOT privat ACFUNCS" "$H" --aot --cache "$W/aotd" "$W/d-arm64-O" > aotd.log 2>&1; na=$(find aotd -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then dr aot; e=$(dst aot); [ "$e" = "=" ] && ok "ACFUNCS AOT privat ($na fișiere) = oracolul" || { AF=1; ko "ACFUNCS AOT privat: $e"; }; else inf "AOT privat ACFUNCS fără cache: $(tail -1 aotd.log | cut -c1-120)"; fi
echo "GG_L9_ACF=$([ $AF = 0 ] && echo PASS || echo FAIL)"
'''
s = s.replace(o, ACF)
# 14. renumber the regression steps (3..9 -> 4..10)
for a, b in [('echo "=== 9: GG-HAO-XPC-USERSESSION r2 (GG-ISS-068) în binar (comportamentul: pasul 10, ca root)"', 'echo "=== 10: GG-HAO-XPC-USERSESSION r2 în binar (codul lui 28 neschimbat; comportamentul ca root dovedit pe L9: L9-XUS-Root PASS 27/27)"'),
             ('echo "=== 8: GG-ISS-071 MAINSTACK', 'echo "=== 9: GG-ISS-071 MAINSTACK'),
             ('echo "=== 7: jurnalul unificat, de la trecerea pe L9 (pasul 3)"', 'echo "=== 8: jurnalul unificat, de la trecerea pe L9 (pasul 3)"'),
             ('echo "=== 6: STACKWORDS pe L9', 'echo "=== 7: STACKWORDS pe L9'),
             ('echo "=== 5: USDZ, pe L9', 'echo "=== 6: USDZ, pe L9'),
             ('echo "=== 4: GENRES rev. 4 și 07, pe L9"', 'echo "=== 5: GENRES rev. 4 și 07, pe L9"'),
             ('echo "=== 3: ERRBOX (AirDrop), pe L9', 'echo "=== 4: ERRBOX (AirDrop), pe L9')]:
    assert s.count(a) == 1, a
    s = s.replace(a, b)
# 15. installed-HAO witnesses: (L6) -> placeholder, mirror messages
s = s.replace('HAO instalat (L6)', 'HAO instalat (@L9I@)')
s = s.replace('echo "=== mediul privat = oglinda /usr/lib/hao instalat (cu L6), apoi doar libhao.dylib = L9"', 'echo "=== mediul privat = oglinda /usr/lib/hao instalat (cu @L9I@), apoi doar libhao.dylib = L9"')
s = s.replace('ok "oglinda priv = /usr/lib/hao (cu libhao L6)"', 'ok "oglinda priv = /usr/lib/hao (cu libhao @L9I@)"')
# 16. global L9 -> L10 (names, paths, messages, keys), then restore the installed-L9 references
s = s.replace('GG-L9-Construire', 'GG-L10-Construire').replace('Developer/GG-L9', 'Developer/GG-L10').replace('GG-L9"', 'GG-L10"')
s = re.sub(r'\bL9\b', 'L10', s)
s = s.replace('GG_L9_', 'GG_L10_').replace('L9-candidat', 'L10-candidat').replace('make-L9.log', 'make-L10.log').replace('libhao-L9.dylib', 'libhao-L10.dylib')
s = s.replace('@L9I@', 'L9')
# restore the facts that are about the installed L9
fix = [('instalat = libhao L10 666f6f2a', 'instalat = libhao L9 666f6f2a'), ('nu e L10 666f6f2a', 'nu e L9 666f6f2a'),
       ('(= L10) + 29 SWIFT-ACFUNCS r1"', '(= L9) + 29 SWIFT-ACFUNCS r1"'),
       ('=== 2: față de libhao L10 instalat 666f6f2a', '=== 2: față de libhao L9 instalat 666f6f2a'),
       ('cache-urile AOT ale L10 devin', 'cache-urile AOT ale L9 devin'), ('dependențe identice cu L10 instalat', 'dependențe identice cu L9 instalat'),
       ('exporturi identice cu L10 instalat', 'exporturi identice cu L9 instalat'), ('GG_L10_TREE=L10 4195ee07', 'GG_L10_TREE=L9 4195ee07'),
       ('martorul: HAO instalat (L10)', 'martorul: HAO instalat (L9)'), ('HAO instalat (L10) dă deja', 'HAO instalat (L9) dă deja'),
       ('martorul pe L10:', 'martorul pe L9:'), ('    L10 instalat ', '    L9 instalat '),
       ('testat ca root pe L10: L10-XUS-Root', 'testat ca root pe L9: L9-XUS-Root'), ('dovedit pe L10: L10-XUS-Root', 'dovedit pe L9: L9-XUS-Root'),
       ('+ 28 r2 (= L10 4195ee07)', '+ 28 r2 (= L9 4195ee07)'), ('Candidatul libhao L10 = L10 instalat', 'Candidatul libhao L10 = L9 instalat'),
       ('martorul\n#   pe HAO instalat (L10)', 'martorul\n#   pe HAO instalat (L9)'), ('față de L10 instalat (exporturi identice)', 'față de L9 instalat (exporturi identice)'),
       ('(codul lui 28 neschimbat față de L10)', '(codul lui 28 neschimbat față de L9)'), ('(= c29c81e2), compilarea L10', '(= c29c81e2), compilarea L10')]
for a, b in fix:
    s = s.replace(a, b)
open('GG-L10-Construire.command', 'w', encoding='utf-8').write(s)
print('ok')
