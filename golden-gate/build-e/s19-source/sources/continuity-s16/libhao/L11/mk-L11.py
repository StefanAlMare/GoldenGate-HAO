# mk-L11.py: GG-L10-Construire.command (793c1381) -> GG-L11-Construire.command; fiecare înlocuire verificată ca număr exact.
import sys, re, hashlib
D = sys.argv[1]
src = open(D + '/L10.command', encoding='utf-8').read()
assert hashlib.sha256(src.encode()).hexdigest().startswith('793c1381')
mo = open(D + '/mo.pl', encoding='utf-8').read(); mem = open(D + '/mem.swift', encoding='utf-8').read()
bur = open(D + '/burst.pl', encoding='utf-8').read(); stp = open(D + '/steps_new.sh', encoding='utf-8').read()
def rep(s, old, new, n=1):
    c = s.count(old)
    if c != n: raise SystemExit('nepotrivire (%d în loc de %d): %r' % (c, n, old[:140]))
    return s.replace(old, new)
i = src.index('set -u\n'); body = src[i:]
HDR = '''#!/bin/bash
# GG-L11-Construire r1 (14.12.2026; GG-ISS-053; regula Alex „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.
# Candidatul libhao L11 = L10 instalat din S12 (c29c81e2 = L9 + 29 SWIFT-ACFUNCS r1) + 31 GG-HAO-WX-PAGEONCE r1
#   (GG-S16/libhao/31-HAO-WX-PAGEONCE-r1.patch ead91ab7, = 623ac83a) + 32 GG-HAO-DSC-TABLES r1 (GG-S16/libhao/32-HAO-DSC-TABLES-r1.patch b3771928) = 7f523c7e.
#   31: fiecare pagină de cod tradus se scrie o singură dată, întreagă, și se citește înapoi prin maparea executabilă; o pagină care nu se
#   citește înapoi se refuză și se ocolește (căderile findmylocateagent pe pagini parțial vizibile). 32: tabelele cache-ului arm64e mai mici
#   (slide info mapat, căile imaginilor pe loc, D.ranges cu numărul exact). Ambele pentru toate procesele HAO.
# Pași: 0 intrări (22 de patch-uri fixate; fixture-urile compilate pe iMac: ACFUNCS, ERRBOX, GENRES, STACKWORDS, MEM, AOTBURST copy/chain/threads
#   N=2000); 1 arborele (= L10 c29c81e2) + 31 + 32, compilarea L11 + hao-r privat; 2 față de L10 instalat (exporturi identice, hao_wx_same ascunsă);
#   3–10 regresiile pe L11 (ACFUNCS, ERRBOX, GENRES și 07, USDZ, STACKWORDS, jurnalul, MAINSTACK, XPC-USERSESSION); 11 AOTBURST (31);
#   12 DSC (32); 13 MEMORIA (32; heap/vmmap reale, niciun shim); 14 REFUZURI (31; construcția de test TEST_SWITCHES, nu se livrează).
# Pe MacBook uneltele de dezvoltare pot fi shim-uri: comanda nu pornește acolo otool, nm sau strings (cititorul Mach-O e mo.pl, în perl).
# Rezultat: GG-ETAPA2/build/libhao-L11.dylib + GG-ETAPA2/build/L11-candidat.txt. Raport: GG-ETAPA2/rapoarte/L11-Construire-<ora>.txt.
# Linia finală: GG_L11_CONSTRUIRE=PASS|FAIL (regresiile, ACFUNCS, WX și DSC PASS).
'''
# --- redenumirea globală L10 -> L11 (L10 era candidatul); referințele la HAO-ul instalat se corectează după
body = body.replace('GG-L10', 'GG-L11').replace('gg-l10', 'gg-l11').replace('"$D/l10"', '"$D/l11"').replace('$D/l10/', '$D/l11/').replace('L10', 'L11')
assert 'l10' not in body.replace('GG-L11', ''), [m.start() for m in re.finditer('l10', body)][:5]
# --- intrări
body = rep(body, '29=$G/GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch=4a50cf88"',
  '29=$G/GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch=4a50cf88 31=$G/GG-S16/libhao/31-HAO-WX-PAGEONCE-r1.patch=ead91ab7 32=$G/GG-S16/libhao/32-HAO-DSC-TABLES-r1.patch=b3771928"')
body = rep(body, 'echo "  20 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29); scoase rămân: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY), 28 r1 (oprește procesul)"',
  'echo "  22 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29 31 32); scoase rămân: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY), 28 r1 (oprește procesul); 30 (MAPPED-ADMIT r1) nu intră în L11"')
FX = ('''cat > "$FB/mem.swift" <<'MEMEOF'
''' + mem + '''MEMEOF
[ "$(shasum -a 256 "$FB/mem.swift" | cut -c1-8)" = 56215314 ] || { echo "STOP: fixture-ul MEM (mem.swift) nu are sha256 56215314"; exit 1; }
cat > "$FB/burst.pl" <<'BURSTEOF'
''' + bur + '''BURSTEOF
[ "$(shasum -a 256 "$FB/burst.pl" | cut -c1-8)" = 034405d0 ] || { echo "STOP: generatorul AOTBURST (burst.pl) nu are sha256 034405d0"; exit 1; }
echo "  fixture-ul MEM: mem.swift 56215314 (program oaspete viu ~40 s, pentru heap/vmmap); generatorul AOTBURST: burst.pl 034405d0 (aceleași programe ca tests/guest/aotburst.sh, în perl)"
''')
body = rep(body, 'echo "  fixture-ul ACFUNCS: dist.swift 2f517776 (actor distributed + sistem de actori care execută ținta prin executeDistributedTarget)"\n',
  'echo "  fixture-ul ACFUNCS: dist.swift 2f517776 (actor distributed + sistem de actori care execută ținta prin executeDistributedTarget)"\n' + FX)
BU = '''( cd "$FB" && for m in copy chain threads; do perl burst.pl "bu-$m.c" 2000 $m > "burst-$m.exp" || exit 1
    xcrun clang -arch arm64e -O1 -o "burst-$m.arm64e" "bu-$m.c" "bu-$m.S" || exit 1; done
  xcrun clang -arch x86_64 -O1 -o burst-copy.x86_64 bu-copy.c bu-copy.S && \\
  "$SWI" -target arm64-apple-macos14.0 -sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc" -O -parse-as-library mem.swift -o mem-arm64 ) > "$FB/bu.log" 2>&1 \\
  || { tail -6 "$FB/bu.log"; echo "STOP: fixture-urile AOTBURST/MEM nu s-au compilat"; exit 1; }
BO=$("$FB/burst-copy.x86_64" 2>&1 | head -1)
[ "$BO" = "$(cat "$FB/burst-copy.exp")" ] && [ "$BO" = sum=3783155484 ] && [ "$(cat "$FB/burst-chain.exp")" = sum=4002000 ] && [ "$(cat "$FB/burst-threads.exp")" = sum=10005000 ] \\
  && echo "  AOTBURST compilat (copy, chain, threads; N=2000; arm64e -O1): oracolul copy x86_64 rulat pe iMac = suma calculată ($BO); chain și threads: sume calculate; MEM compilat (arm64 -O)" \\
  || { echo "STOP: sumele AOTBURST diferă (oracolul copy: $BO; așteptat $(cat "$FB/burst-copy.exp"))"; exit 1; }
'''
body = rep(body, 'cp "$CUB" "$B/gg-cub.usdz" || { echo "STOP: cubul"; exit 1; }\n', 'cp "$CUB" "$B/gg-cub.usdz" || { echo "STOP: cubul"; exit 1; }\n' + BU)
body = rep(body, '"$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-L11/in/fx/"',
  '"$B/martor-arm64" "$B/martor-x86_64" "$FB/mem-arm64" "$FB/burst-copy.arm64e" "$FB/burst-chain.arm64e" "$FB/burst-threads.arm64e" "$FB/burst-copy.x86_64" "$FB/burst-copy.exp" "$FB/burst-chain.exp" "$FB/burst-threads.exp" "$TARGET:Developer/GG-L11/in/fx/"')
body = rep(body, 'ControlPersist=90m', 'ControlPersist=180m')
body = rep(body, "perl -e 'alarm 7200; exec @ARGV'", "perl -e 'alarm 10800; exec @ARGV'")
body = rep(body, 'de aici merge singur, circa 30–60 de minute"', 'de aici merge singur, circa 60–90 de minute (două compilări: L11 și construcția de test)"')
# --- REMOTE: cititorul Mach-O
MO = ('''cat > "$M/mo.pl" <<'MOPLEOF'
''' + mo + '''MOPLEOF
mo(){ perl "$M/mo.pl" "$@" < /dev/null; }
''')
body = rep(body, 'stop(){ ko "STOP: $1"; fin; }\n', 'stop(){ ko "STOP: $1"; fin; }\n' + MO)
body = rep(body, '''[ "$L0" = 666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f ] && ok "instalat = libhao L9 666f6f2a (S11; referința exporturilor și martorul defectului)" || stop "libhao instalat ${L0:0:16} nu e L9 666f6f2a"''',
  '''[ "$L0" = 752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7 ] && ok "instalat = libhao L10 752866dd (S12–S15; referința exporturilor, a cache-ului arm64e și a memoriei)" || stop "libhao instalat ${L0:0:16} nu e L10 752866dd"
[ "$(shasum -a 256 "$M/mo.pl" | cut -c1-8)" = f60cc6d4 ] && [ "$(mo uuid "$HL/libhao.dylib")" = 0B960629-8BE2-3460-8C17-19E2DEC3E8D9 ] && [ "$(mo exports "$HL/libhao.dylib" | grep -c .)" = 897 ] \\
  && ok "cititorul Mach-O perl (mo.pl f60cc6d4) citește L10 instalat: UUID 0B960629, 897 exporturi (ca raportul L10); otool, nm și strings nu se pornesc" || stop "cititorul Mach-O mo.pl nu citește corect L10 instalat"''')
body = rep(body, '+ 28 XPC-USERSESSION r2 (= L9) + 29 SWIFT-ACFUNCS r1"', '+ 28 XPC-USERSESSION r2 (= L9) + 29 SWIFT-ACFUNCS r1 (= L10) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1"')
P3132 = '''for n in 31 32; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }
  [ -z "$(find . \\( -name '*.rej' -o -name '*.orig' \\) ! -path './build/*')" ] || stop "patch $n a lăsat .rej/.orig"
  if [ $n = 31 ]; then [ "$(dig | cut -c1-8)" = 623ac83a ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = 9a63f3de ] && [ "$(shasum -a 256 src/swiftmeta.c | cut -c1-8)" = 8af9dd1f ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = d621c764 ] \\
    && ok "+ 31 WX-PAGEONCE r1 = 623ac83a, jit.c 9a63f3de, swiftmeta.c 8af9dd1f, runtime.h d621c764 (verificat în VM pe arborele reconstruit)" || stop "digestul după 31 diferă de 623ac83a"
  else [ "$(dig | cut -c1-8)" = 7f523c7e ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = bccc5548 ] && ok "+ 32 DSC-TABLES r1 = 7f523c7e, dsc.c bccc5548 (verificat în VM)" || stop "digestul după 32 diferă de 7f523c7e"; fi; done
'''
k = body.index('ok "+ 29 SWIFT-ACFUNCS r1 = c29c81e2'); k = body.index('\n', k) + 1
body = body[:k] + P3132 + body[k:]
# --- uneltele: otool/nm/strings înlocuite cu mo
body = rep(body, 'nm -u "$M/spi"', 'mo undef "$M/spi"', 2)
body = rep(body, '''UN=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}'); U0=$(otool -l "$HL/libhao.dylib" | awk '/LC_UUID/{getline;getline;print $2; exit}')''',
  'UN=$(mo uuid "$N"); U0=$(mo uuid "$HL/libhao.dylib")')
body = rep(body, '''d0=$(otool -L "$HL/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\\n' ' ')''',
  '''d0=$(mo deps "$HL/libhao.dylib" | tr '\\n' ' '); d1=$(mo deps "$N" | tr '\\n' ' ')''')
body = rep(body, '''nm -gU "$HL/libhao.dylib" | awk '{print $3}' | sort > "$M/ex0.txt"; nm -gU "$N" | awk '{print $3}' | sort > "$M/ex1.txt"''',
  '''mo exports "$HL/libhao.dylib" > "$M/ex0.txt"; mo exports "$N" > "$M/ex1.txt"''')
body = rep(body, '''nm -gU "$N" | grep -q ' _hao_swift_stack_words$\'''', '''mo exports "$N" | grep -q -x '_hao_swift_stack_words\'''')
body = rep(body, 'nm -gU "$N" | grep', 'mo exports "$N" | grep', 2)
body = rep(body, '''[ "$(strings -a "$N" | grep -c 'swift acfuncs: %s')" -ge 1 ] && ok "mesajul de diagnostic al lui 29 e în binar" || ko "mesajul de diagnostic al lui 29 lipsește din binar"''',
  '''[ "$(mo count 'swift acfuncs: %s' "$N")" -ge 1 ] && ok "mesajul de diagnostic al lui 29 e în binar" || ko "mesajul de diagnostic al lui 29 lipsește din binar"
mo exports "$N" | grep -q -x '_hao_wx_same' && ko "hao_wx_same (31) e exportată (trebuie ascunsă)" || ok "hao_wx_same (31) nu e exportată"
[ "$(mo count 'did not read back through the executable mapping' "$N")" -ge 1 ] && ok "mesajele refuzului W^X ale lui 31 sunt în binar" || ko "mesajele refuzului W^X ale lui 31 lipsesc din binar"
[ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul de test HAO_WX_REFUSE nu e în L11" || ko "comutatorul de test HAO_WX_REFUSE e în L11 (trebuie doar în construcția de test)"''')
k = body.index('[ -z "$(strings -a "$N" | grep -E \'GG_HAO_PLANWORD|GG_HAO_LOWLIMIT\')" ]'); e = body.index('\n', k)
body = body[:k] + '''[ "$(mo count GG_HAO_PLANWORD "$N")" = 0 ] && [ "$(mo count GG_HAO_LOWLIMIT "$N")" = 0 ] && ok "binarul L11 nu conține GG_HAO_PLANWORD și GG_HAO_LOWLIMIT (fără resturi)" || ko "au rămas marcaje în binar: GG_HAO_PLANWORD $(mo count GG_HAO_PLANWORD "$N"), GG_HAO_LOWLIMIT $(mo count GG_HAO_LOWLIMIT "$N")"''' + body[e:]
body = rep(body, '''[ "$(otool -l "$N" | grep -c 'sectname __interpose')" -ge 1 ]''', '''[ "$(mo sect __interpose "$N")" -ge 1 ]''')
body = rep(body, '''mi=""; for s in ''', '''mo undef "$N" > "$M/und.txt"; mi=""; for s in ''')
body = rep(body, '''nm -u "$N" | grep -q -x "_$s" || mi="$mi $s"''', '''grep -q -x "_$s" "$M/und.txt" || mi="$mi $s"''')
body = rep(body, '''nm -u "$N" | grep -q -x '_xpc_connection_set_target_user_session_uid\'''', '''grep -q -x '_xpc_connection_set_target_user_session_uid' "$M/und.txt"''')
body = rep(body, '''[ "$(strings -a "$N" | grep -c 'GG-HAO-XPC-USERSESSION')" -ge 1 ]''', '''[ "$(mo count 'GG-HAO-XPC-USERSESSION' "$N")" -ge 1 ]''')
body = rep(body, 'else CC="xcrun --sdk macosx clang"; fi', 'else stop "lipsește toolchain-ul GoldenGate-XCRUN-R1 (selectorul de unelte de pe MacBook poate fi un shim și nu se pornește)"; fi')
# --- avertismentele: și fișierele lui 31 și 32
body = rep(body, "(bridge|runtime|swiftcc|xpc_session|swift)\\.c:[0-9]+:[0-9]+: warning", "(bridge|runtime|swiftcc|xpc_session|swift|jit|swiftmeta|dsc)\\.c:[0-9]+:[0-9]+: warning|(^|/)runtime\\.h:[0-9]+:[0-9]+: warning", 2)
body = rep(body, 'ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c fără avertismente (fișierele schimbate de 26, 27, 28 și 29)"',
  'ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c, jit.c, swiftmeta.c, dsc.c și runtime.h fără avertismente (fișierele schimbate de 26, 27, 28, 29, 31 și 32)"')
# --- referințele la HAO-ul instalat: L9 -> L10
body = rep(body, 'echo "=== 2: față de libhao L9 instalat 666f6f2a"', 'echo "=== 2: față de libhao L10 instalat 752866dd"')
body = rep(body, 'cache-urile AOT ale L9 devin învechite', 'cache-urile AOT ale L10 devin învechite')
body = rep(body, 'dependențe identice cu L9 instalat', 'dependențe identice cu L10 instalat')
body = rep(body, 'exporturi identice cu L9 instalat', 'exporturi identice cu L10 instalat')
body = rep(body, 'echo "GG_L11_TREE=L9 4195ee07 (L8 42612d45 + 28 XPC-USERSESSION r2 c801dd0d) + 29 SWIFT-ACFUNCS r1 4a50cf88 = c29c81e2"',
  'echo "GG_L11_TREE=L10 c29c81e2 (L9 4195ee07 + 29 SWIFT-ACFUNCS r1 4a50cf88) + 31 WX-PAGEONCE r1 ead91ab7 (= 623ac83a) + 32 DSC-TABLES r1 b3771928 = 7f523c7e"')
body = rep(body, 'oglinda /usr/lib/hao instalat (cu L9), apoi doar libhao.dylib = L11', 'oglinda /usr/lib/hao instalat (cu L10), apoi doar libhao.dylib = L11')
body = rep(body, 'oglinda priv = /usr/lib/hao (cu libhao L9)', 'oglinda priv = /usr/lib/hao (cu libhao L10)')
k = body.index("dr inst; sed 's/^/    L9 instalat /'"); e = body.index('fi\n', body.index('martorul pe L9: altă eroare')) + 3
body = body[:k] + '''dr inst; sed 's/^/    L10 instalat /' d-inst.txt | head -4
if [ "$(dst inst)" = "=" ]; then ok "HAO instalat (L10) = oracolul ACFUNCS (reparația 29 din S12 activă; referința pentru L11)"
else inf "HAO instalat (L10) diferă de oracolul ACFUNCS: $(dst inst); stderr: $(head -2 d-inst.err | tr '\\n' ' ' | cut -c1-160)"; fi
''' + body[e:]
body = rep(body, 'inf "HAO instalat (L9): tot OK — martorul NU reproduce ($(sig $ri))" || inf "HAO instalat (L9) = martorul defectului:', 'inf "HAO instalat (L10): GG-MSTACK OK ($(sig $ri))" || inf "HAO instalat (L10) diferă:')
# --- pașii noi 11–14, înainte de fin
body = rep(body, 'cp "$M/L11-candidat.txt" "$M/L11-candidat.keep" 2>/dev/null\nfin\nREMOTE\n', stp + 'cp "$M/L11-candidat.txt" "$M/L11-candidat.keep" 2>/dev/null\nfin\nREMOTE\n')
# --- iMac: fără ștergere, mutare în _to_delete
body = rep(body, 'rm -rf "$FB"\n', 'mkdir -p "$D/_to_delete" && mv "$FB" "$D/_to_delete/l11-fx-$S" 2>/dev/null; echo "  fixture-urile iMac mutate în GG-ETAPA2/_to_delete/l11-fx-$S (nimic șters pe iMac)"\n')
# --- verdictul final
k = body.index('V=$(grep -m1 -o \'GG_L11_VERDICT='); body = body[:k] + '''V=$(grep -m1 -o 'GG_L11_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2); A=$(grep -m1 -o 'GG_L11_ACF=[A-Z]*' "$OUT" | cut -d= -f2)
X=$(grep -m1 -o 'GG_L11_WX=[A-Z]*' "$OUT" | cut -d= -f2); Y=$(grep -m1 -o 'GG_L11_DSC=[A-Z]*' "$OUT" | cut -d= -f2)
F=FAIL; [ "${V:-}" = PASS ] && [ "${A:-}" = PASS ] && [ "${X:-}" = PASS ] && [ "${Y:-}" = PASS ] && F=PASS
echo; echo "Raport: $OUT"; echo "Probă privată: regresii ${V:-FAIL}; ACFUNCS ${A:-FAIL}; WX (31) ${X:-FAIL}; DSC și memoria (32) ${Y:-FAIL}"; echo "GG_L11_CONSTRUIRE=$F"
'''
out = HDR + body
r0 = out.index("<<'REMOTE'"); r1 = out.index('\nREMOTE\n')
rem = out[r0:r1]
for bad in ('otool -', 'nm -', 'strings -', 'python3', 'xcrun ', 'lipo '):
    assert bad not in rem, bad
open(D + '/GG-L11-Construire.command', 'w', encoding='utf-8').write(out)
print('ok', len(out.split('\n')), hashlib.sha256(out.encode()).hexdigest()[:8])
