# mk-L13.py — derivă GG-L13-Construire.command din GG-L12-Construire.command r1 (f1facb68, PASS 120/0 la 14.12 23:49).
# Aceeași probă privată pe MacBook, cu baza mutată cu o treaptă: candidatul e L13 (= L12 + 34 + 35 r2 + 36 + 37),
# referința instalată e L12 (S17). Pasul 1: redenumirea sistematică L12 → L13, L11 → L12 (fără fișierele încorporate);
# pasul 2: schimbările țintite (antet, patch-urile 34–37, fixture-ul NUME, MEMLAZY L12/L13, BUGET, NUME, sfârșitul).
# python3 mk-L13.py GG-L12-Construire.command GG-L13-Construire.command   (rulat în container, nu pe MacBook)
import re, sys, hashlib
src, dst = sys.argv[1], sys.argv[2]
base = open(src, encoding='utf-8').read()
if hashlib.sha256(base.encode()).hexdigest()[:8] != 'f1facb68': sys.exit('baza nu e GG-L12-Construire r1 f1facb68')

i = base.index('set -u\n')
body = base[i:]
# blocul MEMLAZY al lui L12 (L11 față de L12, criteriul 33) se înlocuiește întreg; îl scot înainte de redenumire
m0 = body.index('echo "=== 13b: MEMLAZY (patch 33)')
m1 = body.index('echo "GG_L12_MEM=$([ $MF = 0 ] && echo PASS || echo FAIL)"\n')
m1 += len('echo "GG_L12_MEM=$([ $MF = 0 ] && echo PASS || echo FAIL)"\n')
body = body[:m0] + '@@MEMLAZY@@\n' + body[m1:]
# --- pasul 1: redenumirea
body = re.sub(r'(?<![A-Za-z0-9])L1([12])(?![0-9])', lambda m: 'L13' if m.group(1) == '2' else 'L12', body)
body = re.sub(r'\b(PV|HO|priv|to|o)11\b', r'\g<1>12', body)
for a, b in [('ce95fb93e01d7bd7fadcb9da15d23adad415491cae4d88ab613818cd339f698c', 'ddf1cae9c75783975b45d20f4563f4c1a0df84740714e48762036eed0d584e20'),
             ('ce95fb93', 'ddf1cae9'), ('D69C6E80-C092-350B-ADF4-4DE761A0E9A0', '43C31318-2AC6-3590-9B55-A02C5EF267EE'), ('D69C6E80', '43C31318')]:
    body = body.replace(a, b)
for tag in ('DISTEOF', 'MEMEOF', 'BURSTEOF', 'MOPLEOF', 'XSPI'):
    p = re.compile(r"(<<'%s'\n)(.*?)(\n%s\n)" % (tag, tag), re.S)
    ob = p.findall(base)
    if len(ob) != 1 or len(p.findall(body)) != 1: sys.exit('fișierul încorporat %s' % tag)
    body = p.sub(lambda m: m.group(1) + ob[0][1] + m.group(3), body)
s = body

def rep(old, new, n=1):
    global s
    c = s.count(old)
    if c != n: sys.exit('nepotrivire (%d în loc de %d): %r' % (c, n, old[:160]))
    s = s.replace(old, new)

# --- pasul 2
# dosarele iMac cu litere mici (l12 → l13) și calea de control SSH
for a, b in [('"$D/l12"', '"$D/l13"'), ('CP="/tmp/gg-l12-%C"', 'CP="/tmp/gg-l13-%C"'), ('FB="$D/l12/fx-$S"', 'FB="$D/l13/fx-$S"'), ('l12-fx-$S', 'l13-fx-$S')]:
    if body.count(a) < 1: sys.exit('lipsește ' + a)
    body = body.replace(a, b)
s = body
HEAD = '''#!/bin/bash
# GG-L13-Construire r1 (15.12.2026; GG-ISS-053, GG-ISS-080; regula Alex „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.
# Derivată din GG-L12-Construire r1 (f1facb68, PASS 120/0 la 14.12 23:49) prin mk-L13.py: aceleași regresii, aceeași construcție, baza mutată
#   cu o treaptă (candidatul L13, referința instalată L12 din S17).
# CANDIDATUL libhao L13 = L12 instalat în S17 (ddf1cae9; arborele adfdfbc4) + patru reparații HAO, pentru toate procesele:
#   34 GG-HAO-CODE-BUDGET r1 (8662d157; GG-ISS-053): sub o limită de memorie, când amprenta ajunge la o rezervă de limită (1/8, cel puțin
#      1,5 MB), codul nou se oprește ca la cache plin și restul rulează prin interpretor; fără limită nu se schimbă nimic.
#   35 GG-HAO-AOT-GUEST-INDEX r2 (4aedf287; GG-ISS-053): formatul AOT v11 aduce indexul blocurilor în ordinea adreselor oaspete în fișier,
#      verificat la încărcare; cache-ul leneș nu mai alocă și nu mai sortează indexul în fiecare proces. r2 = r1 + patru unelte HAO lăsate pe v10.
#   36 GG-HAO-USD-TABLES-RELEASE r1 (b0aabacd; GG-ISS-053): tabelele închiderii USD stau în memorie anonimă și se eliberează după decizie.
#   37 GG-HAO-AOT-NAME-GUESTID r1 (7167ac8e; GG-ISS-080): un program care are LC_UUID-ul altui program, cu alte comenzi de încărcare
#      (VoiceOver Utility și copia din VoiceOverUtilityCacheBuilder), primește <uuid>-<guest_id>.aot; numele se alege sub blocarea dosarului.
#   W^X, verificările cache-ului și modelul de securitate AOT nu se schimbă (PATCH-30 MAPPED-ADMIT rămâne neaprobat și în afara lui L13).
# Pași: 0 intrări (27 de patch-uri fixate; fixture-urile compilate pe iMac, plus NUME: două programe cu același LC_UUID);
#   1 arborele (= L12 adfdfbc4) + 34 + 35 r2 + 36 + 37, compilarea L13, hao-r privat (protejat), hao-o (L13) și hao-o12 (L12) deschise;
#   2 față de L12 instalat (exporturi identice, mesajele lui 34, 35, 37 în binar); T modul lansatoarelor; 3–10 regresiile pe L13;
#   11 AOTBURST pe L13 (cache v11); 12 DSC (= L12, închiderea USD neschimbată); 13 MEMORIA fără regres (36);
#   13b MEMLAZY: același program cu cache AOT leneș pe L12 și pe L13 (v10 față de v11), amprenta din vmmap, de două ori fiecare;
#   13c NUME (37): fixture-ul pe L12 (martor: coliziunea există) și pe L13 (ambele cache-uri valabile, în ambele ordini și în paralel),
#       apoi VoiceOver Utility real, cele două copii generate în paralel într-un dosar privat;
#   14 REFUZURI (31 și 33) și BUGET (34), în construcția de test TEST_SWITCHES (HAO_AOT_LIMIT_KB ține locul limitei; nu se livrează).
# Pe MacBook uneltele de dezvoltare pot fi shim-uri: comanda nu pornește acolo otool, nm sau strings (cititorul Mach-O e mo.pl, în perl).
# Rezultat: GG-ETAPA2/build/libhao-L13.dylib + GG-ETAPA2/build/L13-candidat.txt. Raport: GG-ETAPA2/rapoarte/L13-Construire-<ora>.txt.
# Nimic nu se instalează: L13 intră în sistem doar printr-o tranzacție S18 separată (cu cache-urile AOT refăcute), cu acordul proprietarului.
# Linia finală: GG_L13=PASS|FAIL (regresii, ACFUNCS, WX, DSC, MEMLAZY, NUME și BUGET PASS).
'''
s = HEAD + s
# E2 patch-urile 34–37
rep('33=$G/GG-S17/libhao/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch=bc16e356"',
    '33=$G/GG-S17/libhao/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch=bc16e356 34=$G/GG-S18/libhao/34-GG-HAO-CODE-BUDGET-r1.patch=8662d157 '
    '35=$G/GG-S18/libhao/35-GG-HAO-AOT-GUEST-INDEX-r2.patch=4aedf287 36=$G/GG-S18/libhao/36-GG-HAO-USD-TABLES-RELEASE-r1.patch=b0aabacd '
    '37=$G/GG-S18/libhao/37-GG-HAO-AOT-NAME-GUESTID-r1.patch=7167ac8e"')
rep('echo "  23 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29 31 32 33); ',
    'echo "  27 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29 31 32 33 34 35r2 36 37); ')
rep('30 (MAPPED-ADMIT r1) nu intră în L13 (neaprobat)"', '30 (MAPPED-ADMIT r1) nu intră în L13 (neaprobat); 35 r1 înlocuit de r2"')
# E3 fixture-ul NUME (37), compilat pe iMac: aceleași instrucțiuni (chain), uu-b are un LC_RPATH în plus, același LC_UUID
rep('  || { echo "STOP: suma SPARSE diferă (oracolul: $BS; așteptat $(cat "$FB/burst-sparse.exp"), sum=392570472)"; exit 1; }\n',
    '  || { echo "STOP: suma SPARSE diferă (oracolul: $BS; așteptat $(cat "$FB/burst-sparse.exp"), sum=392570472)"; exit 1; }\n'
    '( cd "$FB" && xcrun clang -arch arm64e -O1 -Wl,-headerpad,0x1000 -o uu-a.arm64e bu-chain.c bu-chain.S && cp uu-a.arm64e uu-b.arm64e \\\n'
    '  && xcrun install_name_tool -add_rpath /usr/lib/gg-l13-nume uu-b.arm64e && codesign -f -s - uu-a.arm64e uu-b.arm64e ) > "$FB/uu.log" 2>&1 \\\n'
    '  || { tail -6 "$FB/uu.log"; echo "STOP: fixture-ul NUME nu s-a construit"; exit 1; }\n'
    'uuo(){ otool -l "$1" | awk \'$1 == "cmd" && $2 == "LC_UUID" {f=1} f && $1 == "uuid" {print $2; exit}\'; }\n'
    'UA=$(uuo "$FB/uu-a.arm64e"); UB=$(uuo "$FB/uu-b.arm64e"); RA=$(otool -l "$FB/uu-a.arm64e" | grep -c LC_RPATH); RB=$(otool -l "$FB/uu-b.arm64e" | grep -c LC_RPATH)\n'
    '[ -n "$UA" ] && [ "$UA" = "$UB" ] && [ "$RA" = 0 ] && [ "$RB" = 1 ] && ! cmp -s "$FB/uu-a.arm64e" "$FB/uu-b.arm64e" \\\n'
    '  && echo "  NUME compilat (chain, arm64e -O1): uu-a și uu-b au același LC_UUID $UA, uu-b are un LC_RPATH în plus (alte comenzi de încărcare), semnate ad hoc" \\\n'
    '  || { echo "STOP: fixture-ul NUME nu are forma cerută (UUID $UA / $UB, LC_RPATH $RA / $RB)"; exit 1; }\n')
rep('"$FB/burst-sparse.arm64e" "$FB/burst-sparse.exp" "$TARGET:Developer/GG-L13/in/fx/"',
    '"$FB/burst-sparse.arm64e" "$FB/burst-sparse.exp" "$FB/uu-a.arm64e" "$FB/uu-b.arm64e" "$TARGET:Developer/GG-L13/in/fx/"')
rep('circa 60–90 de minute (două compilări: L13 și construcția de test; MEMLAZY circa 5 minute)"',
    'circa 70–100 de minute (două compilări: L13 și construcția de test; MEMLAZY circa 5 minute; NUME cu VoiceOver Utility circa 5 minute)"')
# E4 referința instalată
rep('ok "instalat = libhao L12 ddf1cae9 (S16; referința exporturilor, a cache-ului arm64e și a memoriei)"',
    'ok "instalat = libhao L12 ddf1cae9 (S17; referința exporturilor, a cache-ului arm64e și a memoriei)"')
rep('citește L12 instalat: UUID 43C31318, 897 exporturi (ca raportul L12-AOT 14.12 15:18); otool',
    'citește L12 instalat: UUID 43C31318, 897 exporturi (ca raportul L12-Construire 14.12 23:49); otool')
# E5 arborele: + 34 35 36 37
rep('+ 29 SWIFT-ACFUNCS r1 (= L10) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1 (= L12) + 33 WX-VERIFY-ON-ENTRY r1"',
    '+ 29 SWIFT-ACFUNCS r1 (= L10) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1 (= L11) + 33 WX-VERIFY-ON-ENTRY r1 (= L12) + 34 CODE-BUDGET r1 + 35 AOT-GUEST-INDEX r2 + 36 USD-TABLES-RELEASE r1 + 37 AOT-NAME-GUESTID r1"')
rep('for n in 31 32 33; do patch -p1', 'for n in 31 32 33 34 35 36 37; do patch -p1')
rep('ok "+ 32 DSC-TABLES r1 = 7f523c7e (= arborele L12 instalat), dsc.c bccc5548"', 'ok "+ 32 DSC-TABLES r1 = 7f523c7e (= arborele L11), dsc.c bccc5548"')
rep('  else [ "$(dig | cut -c1-8)" = adfdfbc4 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = e5f7dc68 ] && ok "+ 33 WX-VERIFY-ON-ENTRY r1 = adfdfbc4, jit.c e5f7dc68 (singurul fișier schimbat; verificat în container)" || stop "digestul după 33 diferă de adfdfbc4"; fi; done',
    '  elif [ $n = 33 ]; then [ "$(dig | cut -c1-8)" = adfdfbc4 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = e5f7dc68 ] && ok "+ 33 WX-VERIFY-ON-ENTRY r1 = adfdfbc4 (= arborele L12 instalat), jit.c e5f7dc68" || stop "digestul după 33 diferă de adfdfbc4"\n'
    '  elif [ $n = 34 ]; then [ "$(dig | cut -c1-8)" = cd9207e3 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = b287d92d ] && ok "+ 34 CODE-BUDGET r1 = cd9207e3, jit.c b287d92d (singurul fișier schimbat; verificat în container)" || stop "digestul după 34 diferă de cd9207e3"\n'
    '  elif [ $n = 35 ]; then [ "$(dig | cut -c1-8)" = 927f2693 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = c1bcff08 ] && [ "$(shasum -a 256 src/aot_policy.c | cut -c1-8)" = ce82af61 ] && [ "$(shasum -a 256 include/hao/aot.h | cut -c1-8)" = cec08eb6 ] && ok "+ 35 AOT-GUEST-INDEX r2 = 927f2693, jit.c c1bcff08, aot_policy.c ce82af61, aot.h cec08eb6 (15 fișiere; verificat în container)" || stop "digestul după 35 diferă de 927f2693"\n'
    '  elif [ $n = 36 ]; then [ "$(dig | cut -c1-8)" = 310a803c ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = f0547a1d ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 4ee044a0 ] && ok "+ 36 USD-TABLES-RELEASE r1 = 310a803c, dsc.c f0547a1d, runtime.c 4ee044a0 (verificat în container)" || stop "digestul după 36 diferă de 310a803c"\n'
    '  else [ "$(dig | cut -c1-8)" = 6a73b999 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = f1430c73 ] && [ "$(shasum -a 256 tools/hao-install.py | cut -c1-8)" = 8db1d9c2 ] && ok "+ 37 AOT-NAME-GUESTID r1 = 6a73b999, jit.c f1430c73, hao-install.py 8db1d9c2 (6 fișiere; verificat în container)" || stop "digestul după 37 diferă de 6a73b999"; fi; done')
rep('fără avertismente (fișierele schimbate de 26, 27, 28, 29, 31, 32 și 33)"', 'fără avertismente (fișierele schimbate de 26, 27, 28, 29, 31, 32, 33, 34, 35, 36 și 37)"')
rep("nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift|jit|swiftmeta|dsc)\\.c:[0-9]+:[0-9]+: warning|(^|/)runtime\\.h:[0-9]+:[0-9]+: warning' \"$M/make-L13.log\")",
    "nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift|jit|swiftmeta|dsc|aot_policy)\\.c:[0-9]+:[0-9]+: warning|(^|/)(runtime|aot)\\.h:[0-9]+:[0-9]+: warning' \"$M/make-L13.log\")")
rep('&& ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c, jit.c, swiftmeta.c, dsc.c și runtime.h fără avertismente',
    '&& ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c, jit.c, swiftmeta.c, dsc.c, aot_policy.c, runtime.h și aot.h fără avertismente')
# E6 pasul 2
rep('[ "$SN" != "$L0" ] && ok "L13 e alt binar decât L12 instalat (sha256 ${SN:0:8})" || ko "L13 are același sha256 ca L12 instalat (33 nu a intrat)"',
    '[ "$SN" != "$L0" ] && ok "L13 e alt binar decât L12 instalat (sha256 ${SN:0:8})" || ko "L13 are același sha256 ca L12 instalat (34–37 nu au intrat)"')
rep('ok "LC_UUID nou (cache-urile AOT ale L12 devin învechite: S17 le reface cu L13)"', 'ok "LC_UUID nou (cache-urile AOT ale L12 devin învechite: S18 le reface cu L13, format v11)"')
rep('[ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul de test HAO_WX_REFUSE nu e în L13"',
    '[ "$(mo count \'code budget: footprint\' "$N")" -ge 1 ] && [ "$(mo count \'GG_HAO_CODE_BUDGET r1 stop\' "$N")" -ge 1 ] && ok "34: mesajul și linia de jurnal ale bugetului de cod sunt în binar" || ko "34: mesajele bugetului de cod lipsesc din binar"\n'
    '[ "$(mo count \'guest index padding not zero\' "$N")" -ge 1 ] && [ "$(mo count \'guest offsets not increasing\' "$N")" -ge 1 ] && ok "35: verificările indexului v11 sunt în binar" || ko "35: verificările indexului v11 lipsesc din binar"\n'
    '[ "$(mo count \'%s-%016llx.%s\' "$N")" -ge 1 ] && ok "37: numele <uuid>-<guest_id> e în binar" || ko "37: formatul numelui <uuid>-<guest_id> lipsește din binar"\n'
    '[ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul de test HAO_WX_REFUSE nu e în L13"')
rep('  echo "GG_L13_TREE=L12 7f523c7e (L10 c29c81e2 + 31 WX-PAGEONCE r1 ead91ab7 + 32 DSC-TABLES r1 b3771928) + 33 WX-VERIFY-ON-ENTRY r1 bc16e356 = adfdfbc4"; }',
    '  echo "GG_L13_TREE=L12 adfdfbc4 + 34 CODE-BUDGET r1 8662d157 + 35 AOT-GUEST-INDEX r2 4aedf287 + 36 USD-TABLES-RELEASE r1 b0aabacd + 37 AOT-NAME-GUESTID r1 7167ac8e = 6a73b999"; }')
# E7 pașii 11–13: textele
rep('echo "=== 11: AOTBURST pe L13 (GG-ISS-053, patch 31 și 33): ', 'echo "=== 11: AOTBURST pe L13 (GG-ISS-053, patch 31, 33 și 35: cache v11): ')
rep('echo "=== 12: DSC (patch 32): liniile cache-ului arm64e pe L13 = pe L12 instalat', 'echo "=== 12: DSC (patch 32 și 36): liniile cache-ului arm64e pe L13 = pe L12 instalat')
rep('echo "=== 13: MEMORIA: același program oaspete pe L12 instalat și pe L13, cu HAO_NO_AOT=1 (heap, vmmap): fără regres (33 nu atinge JIT-ul)"',
    'echo "=== 13: MEMORIA: același program oaspete pe L12 instalat și pe L13, cu HAO_NO_AOT=1 (heap, vmmap): fără regres (36: tabelele USD eliberate; 34 fără limită nu schimbă nimic)"')
rep('    [ "$by_c" -le $((by_i+65536)) ] && ok "MEMORIA: Malloc viu L13 $by_c B, L12 $by_i B: fără regres (toleranță 64 KB)" || { DF=1; ko "MEMORIA: Malloc viu L13 $by_c B, peste L12 $by_i B + 64 KB"; }; fi\n',
    '    [ "$by_c" -le $((by_i+65536)) ] && ok "MEMORIA: Malloc viu L13 $by_c B, L12 $by_i B: fără regres (toleranță 64 KB)" || { DF=1; ko "MEMORIA: Malloc viu L13 $by_c B, peste L12 $by_i B + 64 KB"; }\n'
    '    inf "MEMORIA (36): Malloc viu L13 − L12 = $(( (by_c-by_i)/1024 )) KB (negativ = tabele USD eliberate în acest program)"; fi\n')
MEMLAZY = r'''echo "=== 13b: MEMLAZY (patch 35): SPARSE cu cache AOT leneș pe L12 (hao-o12, v10) și pe L13 (hao-o, v11): amprenta fizică (vmmap), de două ori fiecare"
MF=0; ES=$(cat burst-sparse.exp)
kbv(){ perl -ne 'if(/^Physical footprint:\s+([\d.]+)([KMG])/){ my %m=(K=>1,M=>1024,G=>1048576); printf "%d\n",$1*$m{$2}; exit }' "$1" 2>/dev/null; }
hver(){ perl -e 'open(my $h,"<",$ARGV[0]) or exit 1; binmode $h; read($h,my $b,16)==16 or exit 1; print substr($b,0,7) eq "HAOAOT2" ? unpack("V",substr($b,8,4)) : "x", "\n"' "$1" 2>/dev/null; }
ml(){ local k=$1 hh=$2 v=$3 p i=0; perl -e 'alarm 240; exec @ARGV' env HAO_CACHE="$W/am-$v" "$hh" --stats -- "$W/burst-sparse.arm64e" 25 < /dev/null > ml-$k.out 2> ml-$k.err & p=$!
  while [ $i -lt 180 ] && ! grep -q 'GG-SPARSE pornit' ml-$k.out 2>/dev/null; do sleep 1; i=$((i+1)); kill -0 $p 2>/dev/null || break; done; sleep 3
  if kill -0 $p 2>/dev/null; then perl -e 'alarm 60; exec @ARGV' "$VP" --summary $p > ml-$k.vm 2>&1 < /dev/null; fi
  wait $p; echo $? > ml-$k.rc; }
chmod +x burst-sparse.arm64e; codesign -s - -f burst-sparse.arm64e > /dev/null 2>&1
if [ -z "$VP" ]; then MF=1; ko "MEMLAZY: vmmap real negăsit (doar shim); amprenta nu se poate măsura"
else
  for v in 12 13; do hh="$HO"; [ $v = 12 ] && hh="$HO12"; mkdir -m 700 am-$v
    lung 1800 "AOT L$v burst sparse" "$hh" --aot --cache "$W/am-$v" "$W/burst-sparse.arm64e" > am-$v.log 2>&1; done
  fa=$(find am-12 -type f -name '*.aot' | head -1); fb=$(find am-13 -type f -name '*.aot' | head -1)
  [ -n "$fa" ] && [ -n "$fb" ] || { MF=1; ko "MEMLAZY: cache AOT negenerat (L12 ${fa:-niciunul}, L13 ${fb:-niciunul}): $(tail -1 am-12.log | cut -c1-100) / $(tail -1 am-13.log | cut -c1-100)"; }
  va=$(hver "$fa"); vb=$(hver "$fb")
  [ "$va" = 10 ] && [ "$vb" = 11 ] && ok "35: L12 scrie formatul v10, L13 formatul v11 (indexul oaspete în fișier); $(stat -f %z "$fa") B față de $(stat -f %z "$fb") B" || { MF=1; ko "35: versiunile cache-urilor: L12 ${va:-?}, L13 ${vb:-?} (așteptat 10 și 11)"; }
  ml a1 "$HO12" 12; ml b1 "$HO" 13; ml a2 "$HO12" 12; ml b2 "$HO" 13
  for k in a1 b1 a2 b2; do l=$(grep '^hao-jit: aot_blocks=' ml-$k.err | tail -1); f=$(kbv ml-$k.vm); r=$(cat ml-$k.rc)
    bl=$(num aot_blocks "$l"); lb=$(num aot_lazy_blobs "$l"); lk=$(num aot_lazy_kb "$l"); rf=$(num wx_refused "$l"); la=$(num aot_lazy_late "$l")
    eval "fp_$k=\"$f\""; LV=L12; [ "${k:0:1}" = b ] && LV=L13
    echo "    $k $LV: amprentă ${f:-?} KB; aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_kb=${lk:-?} aot_lazy_late=${la:-?} wx_refused=${rf:-?} ($(sig $r))"
    [ "$r" = 0 ] && [ "$(head -1 ml-$k.out)" = "$ES" ] && grep -q 'GG-SPARSE gata' ml-$k.out && [ -n "$f" ] && [ "${bl:-0}" -gt 0 ] && [ "${lb:-0}" -ge 1 ] && [ "${rf:-x}" = 0 ] \
      && ok "MEMLAZY $k ($LV): $ES = oracolul, din cache leneș, amprenta citită, 0 pagini refuzate" \
      || { MF=1; ko "MEMLAZY $k ($LV): [$(head -1 ml-$k.out)] față de [$ES], $(sig $r), amprentă ${f:-?}, blobs=${lb:-?} refused=${rf:-?}; $(grep -m1 -E 'ignored|^hao' ml-$k.err | cut -c1-140)"; }; done
  if [ -n "$fp_a1" ] && [ -n "$fp_a2" ] && [ -n "$fp_b1" ] && [ -n "$fp_b2" ]; then
    lo12=$fp_a1; [ "$fp_a2" -lt "$lo12" ] && lo12=$fp_a2; hi13=$fp_b1; [ "$fp_b2" -gt "$hi13" ] && hi13=$fp_b2
    if [ "$hi13" -le $((lo12+256)) ]; then ok "MEMLAZY: L13 fără regres față de L12 (L12 $fp_a1 și $fp_a2 KB, L13 $fp_b1 și $fp_b2 KB; toleranță 256 KB); diferența celor mai mici: $(( (fp_b1<fp_b2?fp_b1:fp_b2) - lo12 )) KB"
    else MF=1; ko "MEMLAZY: L13 peste L12 cu mai mult de 256 KB (L12 $fp_a1 și $fp_a2 KB, L13 $fp_b1 și $fp_b2 KB): L13 nu se recomandă"; fi
    echo "GG_L13_MEMLAZY_KB=L12 $fp_a1 $fp_a2; L13 $fp_b1 $fp_b2" >> "$M/L13-candidat.txt"
  else MF=1; ko "MEMLAZY: amprenta nu s-a citit pentru toate rulările (L12 ${fp_a1:-?} ${fp_a2:-?}, L13 ${fp_b1:-?} ${fp_b2:-?}): $(head -1 ml-a1.vm | cut -c1-100)"; fi
  ni=$(cat am-*.log ml-*.err 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "MEMLAZY: HAO_CACHE și --stats onorate (nicio linie „ignored (”)" || { MF=1; ko "MEMLAZY: $ni linii „ignored (”"; }
fi
echo "GG_L13_MEM=$([ $MF = 0 ] && echo PASS || echo FAIL)"
echo "=== 13c: NUME (patch 37, GG-ISS-080): două programe cu același LC_UUID și comenzi de încărcare diferite își păstrează fiecare cache-ul"
NF=0; EU=$(cat burst-chain.exp); chmod +x uu-a.arm64e uu-b.arm64e
hdr(){ perl -e 'open(my $h,"<",$ARGV[0]) or exit 1; binmode $h; read($h,my $b,144)==144 or exit 1; printf "%s %d %s %016x\n", (substr($b,0,7) eq "HAOAOT2" ? "HAOAOT2" : "x"), unpack("V",substr($b,8,4)), unpack("H32",substr($b,16,16)), unpack("Q<",substr($b,56,8))' "$1" 2>/dev/null; }
chk(){ local c=$2; case $c in /*) ;; *) c="$W/$c";; esac; t 300 "$1" --aot --check --cache "$c" "$3" < /dev/null 2>&1 | grep -E ': (valid|stale|missing)' | tail -1; }
gen2(){ local hh=$1 d=$2 o=$3; mkdir -p -m 700 "$W/$d" || return 1; for p in $o; do t 300 "$hh" --aot --cache "$W/$d" "$W/uu-$p.arm64e" < /dev/null >> "$W/$d.log" 2>&1; done; }
cnt(){ ls "$1" 2>/dev/null | grep -c -E '^[0-9a-f]{32}(-[0-9a-f]{16})?\.aot$'; }
nok(){ local hh=$1 d=$2 p; for p in a b; do chk "$hh" "$d" "$W/uu-$p.arm64e" | grep -q ': valid' || return 1; done; }
gen2 "$HO12" nu-12 "a b"
ca=$(chk "$HO12" nu-12 "$W/uu-a.arm64e"); cb=$(chk "$HO12" nu-12 "$W/uu-b.arm64e")
echo "    L12: a [$(printf '%s' "$ca" | sed 's/.*arm64e: //' | cut -c1-140)]; b [$(printf '%s' "$cb" | sed 's/.*arm64e: //' | cut -c1-140)]; fișiere $(cnt nu-12)"
if printf '%s' "$ca" | grep -q ': stale' && printf '%s' "$cb" | grep -q ': valid' && printf '%s' "$ca" | grep -q 'guest load commands differ' && [ "$(cnt nu-12)" = 1 ]; then
  ok "martorul L12: coliziunea există (un singur <uuid>.aot; a e respins cu „guest load commands differ”, ca VoiceOver Utility în S17)"
else NF=1; ko "martorul L12 nu arată coliziunea așteptată (a [$ca], b [$cb], $(cnt nu-12) fișiere): fixture-ul nu reproduce GG-ISS-080"; fi
gen2 "$HO" nu-13 "a b"
ls nu-13 | sed 's/^/    L13 a, b: /'
if nok "$HO" nu-13 && [ "$(cnt nu-13)" = 2 ]; then
  fu=$(ls nu-13 | grep -E '^[0-9a-f]{32}\.aot$'); fg=$(ls nu-13 | grep -E '^[0-9a-f]{32}-[0-9a-f]{16}\.aot$'); hu=$(hdr "nu-13/$fu"); hg=$(hdr "nu-13/$fg")
  if [ -n "$fu" ] && [ -n "$fg" ] && [ "${fg:0:32}" = "${fu:0:32}" ] && [ "$(echo "$hu" | cut -d' ' -f1-3)" = "HAOAOT2 11 ${fu:0:32}" ] && [ "$(echo "$hg" | cut -d' ' -f1-3)" = "HAOAOT2 11 ${fu:0:32}" ] \
     && [ "$(echo "$hg" | cut -d' ' -f4)" = "${fg:33:16}" ] && [ "$(echo "$hu" | cut -d' ' -f4)" != "${fg:33:16}" ]; then
    ok "L13: ambele programe au cache valabil: $fu (primul generat) și $fg (antetul numește același LC_UUID și guest_id-ul din nume, v11)"
  else NF=1; ko "L13: numele sau anteturile nu se potrivesc ($fu: $hu; $fg: $hg)"; fi
else NF=1; ko "L13: a [$(chk "$HO" nu-13 "$W/uu-a.arm64e" | cut -c1-140)], b [$(chk "$HO" nu-13 "$W/uu-b.arm64e" | cut -c1-140)], $(cnt nu-13) fișiere (așteptat 2 valabile)"; fi
for p in a b; do t 180 env HAO_CACHE="$W/nu-13" "$HO" --stats "$W/uu-$p.arm64e" < /dev/null > nr-$p.out 2> nr-$p.err; r=$?; l=$(grep '^hao-jit: aot_blocks=' nr-$p.err | tail -1); bl=$(num aot_blocks "$l")
  [ "$r" = 0 ] && [ "$(head -1 nr-$p.out)" = "$EU" ] && [ "${bl:-0}" -gt 0 ] && ! grep -q 'ignored (' nr-$p.err && ok "L13: uu-$p rulează din cache-ul lui (aot_blocks=$bl), $EU = oracolul" \
    || { NF=1; ko "L13: uu-$p [$(head -1 nr-$p.out)] $(sig $r), aot_blocks=${bl:-?}; $(grep -m1 -E 'ignored|^hao' nr-$p.err | cut -c1-140)"; }; done
gen2 "$HO" nu-13r "b a"
nok "$HO" nu-13r && [ "$(cnt nu-13r)" = 2 ] && ok "L13, ordinea inversă (b, apoi a): ambele valabile, $(ls nu-13r | tr '\n' ' ')" || { NF=1; ko "L13, ordinea inversă: $(ls nu-13r | tr '\n' ' ')"; }
gen2 "$HO" nu-13s "a b"; gen2 "$HO" nu-13s "b a"
nok "$HO" nu-13s && [ "$(cnt nu-13s)" = 2 ] && ok "L13, a doua generare peste aceleași cache-uri: tot 2 fișiere, ambele valabile (sărite sau refăcute pe loc)" || { NF=1; ko "L13, a doua generare: $(ls nu-13s | tr '\n' ' ')"; }
pr=0; for k in 1 2 3 4 5; do d=nu-p$k; mkdir -m 700 $d
  t 300 "$HO" --aot --cache "$W/$d" "$W/uu-a.arm64e" < /dev/null > $d-a.log 2>&1 & q1=$!; t 300 "$HO" --aot --cache "$W/$d" "$W/uu-b.arm64e" < /dev/null > $d-b.log 2>&1 & q2=$!
  wait $q1; wait $q2; nok "$HO" $d && [ "$(cnt $d)" = 2 ] && pr=$((pr+1)); done
[ $pr = 5 ] && ok "L13, generare în paralel (ca hao --aot, care rulează până la 4 programe deodată): 5 din 5 runde cu ambele cache-uri valabile (blocarea dosarului)" || { NF=1; ko "L13, generare în paralel: doar $pr din 5 runde cu ambele valabile"; }
VO1="/System/Applications/Utilities/VoiceOver Utility.app/Contents/MacOS/VoiceOver Utility"
VO2="/System/Applications/Utilities/VoiceOver Utility.app/Contents/OtherBinaries/VoiceOverUtilityCacheBuilder.app/Contents/MacOS/VoiceOver Utility"
if [ -f "$VO1" ] && [ -f "$VO2" ]; then mkdir -m 700 vo
  ( lung 1200 "AOT L13 VoiceOver Utility" "$HO" --aot --cache "$W/vo" "$VO1" > vo-1.log 2>&1 ) & q1=$!
  ( lung 1200 "AOT L13 copia din VoiceOverUtilityCacheBuilder" "$HO" --aot --cache "$W/vo" "$VO2" > vo-2.log 2>&1 ) & q2=$!
  wait $q1; wait $q2
  v1=$(chk "$HO" vo "$VO1"); v2=$(chk "$HO" vo "$VO2")
  echo "    VoiceOver Utility: [$(printf '%s' "$v1" | sed 's/.*VoiceOver Utility: //' | cut -c1-140)]"; echo "    copia CacheBuilder: [$(printf '%s' "$v2" | sed 's/.*VoiceOver Utility: //' | cut -c1-140)]"
  printf '%s' "$v1" | grep -q ': valid' && printf '%s' "$v2" | grep -q ': valid' && [ "$(cnt vo)" = 2 ] && [ "$(ls vo | cut -c1-8 | sort -u)" = d91748a9 ] \
    && ok "GG-ISS-080 real: VoiceOver Utility și copia din VoiceOverUtilityCacheBuilder au fiecare cache valabil ($(ls vo | tr '\n' ' ')), generate în paralel" \
    || { NF=1; ko "GG-ISS-080 real: [$v1] [$v2], fișiere: $(ls vo | tr '\n' ' ')"; }
  rm -rf vo
else inf "VoiceOver Utility nu e la calea din S17: proba reală sărită (fixture-ul rămâne dovada)"; fi
ni=$(cat nu-*.log nr-*.err vo-*.log 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "NUME: --cache și HAO_CACHE onorate (nicio linie „ignored (”)" || { NF=1; ko "NUME: $ni linii „ignored (”"; }
echo "GG_L13_NUME=$([ $NF = 0 ] && echo PASS || echo FAIL)"
'''
rep('@@MEMLAZY@@\n', MEMLAZY)
# E8 pasul 14: + BUGET (34) în construcția de test
rep('echo "=== 14: REFUZURI (patch 31 și 33): ', 'echo "=== 14: REFUZURI (patch 31 și 33) și BUGET (34): ')
BUDGET = r'''  echo "  --- BUGET (34): HAO_AOT_LIMIT_KB ține locul limitei de memorie a nucleului (comutator de test, doar în construcția de test)"
  BX=$(cat burst-copy.exp)
  t 900 env HAO_NO_AOT=1 HAO_AOT_LIMIT_KB=4096 "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > bj.out 2> bj.err; r=$?
  bm=$(grep -m1 'code budget: footprint' bj.err)
  [ "$r" = 0 ] && [ "$(head -1 bj.out)" = "$BX" ] && [ -n "$bm" ] && ! grep -q 'ignored (' bj.err \
    && ok "34 JIT: limita de 4096 KB onorată, codul nou s-a oprit ($(printf '%s' "$bm" | sed 's/.*code budget: //' | cut -c1-120)); programul a dat tot oracolul, restul prin interpretor" \
    || { BF=1; ko "34 JIT: [$(head -1 bj.out)] față de [$BX], $(sig $r), mesajul: [${bm:-lipsă}]; $(grep -m1 -E 'ignored|^hao' bj.err | cut -c1-140)"; }
  t 600 env HAO_NO_AOT=1 "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > bn.out 2> bn.err; r=$?
  [ "$r" = 0 ] && [ "$(head -1 bn.out)" = "$BX" ] && ! grep -q 'code budget' bn.err && ok "34 fără limită: nimic nu se schimbă (niciun mesaj code budget), oracolul" \
    || { BF=1; ko "34 fără limită: [$(head -1 bn.out)] $(sig $r); $(grep -m1 'code budget' bn.err | cut -c1-140)"; }
  fk=$(printf '%s' "$bm" | sed -n 's/.*footprint \([0-9]*\) KB.*/\1/p')
  if [ -n "$fk" ]; then lk=$((fk+1024))
    t 900 env HAO_CACHE="$W/at-copy" HAO_AOT_LIMIT_KB=$lk "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > ba.out 2> ba.err; r=$?
    l=$(grep '^hao-jit: aot_blocks=' ba.err | tail -1); lb=$(num aot_lazy_blobs "$l"); bm2=$(grep -m1 'code budget: footprint' ba.err)
    if [ "$r" = 0 ] && [ "$(head -1 ba.out)" = "$BX" ] && [ "${lb:-0}" -ge 1 ] && [ -n "$bm2" ]; then ok "34 AOT leneș: limita $lk KB, cache încărcat leneș, copierea s-a oprit ($(printf '%s' "$bm2" | sed 's/.*code budget: //' | cut -c1-100)); oracolul"
    elif [ "$r" = 0 ] && [ "$(head -1 ba.out)" = "$BX" ]; then inf "34 AOT leneș: limita $lk KB: oracolul; cache leneș=${lb:-?}, mesajul [${bm2:-niciunul}] (amprenta din proces a fost alta decât în prima rulare)"
    else BF=1; ko "34 AOT leneș: [$(head -1 ba.out)] față de [$BX], $(sig $r); $(grep -m1 -E 'ignored|^hao' ba.err | cut -c1-140)"; fi
  fi
  t 300 env HAO_NO_AOT=1 HAO_AOT_LIMIT_KB=4096 "$HT" -- "$W/s-arm64-O" < /dev/null > bs.raw 2>&1; grep '^REZ' bs.raw > bs.txt
  cmp -s s-oracol-all.txt bs.txt && ok "34 JIT cu limită, STACKWORDS (-O): oracolul (71 linii) cu codul nou oprit" || { BF=1; ko "34 STACKWORDS cu limită: $(diff s-oracol-all.txt bs.txt | grep -c '^[<>]') linii diferite"; }
  sleep 2; nbl=$(log show --start "$T14" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_CODE_BUDGET"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c 'GG_HAO_CODE_BUDGET r1 stop')
  [ "$nbl" -ge 1 ] && ok "34: oprirea e și în jurnalul unificat ($nbl linii GG_HAO_CODE_BUDGET r1 stop)" || inf "34: nicio linie GG_HAO_CODE_BUDGET în jurnalul unificat (mesajul de diagnostic o arată)"
'''
rep('RF=0; T14=$(date "+%Y-%m-%d %H:%M:%S"); cd "$A" || stop "arborele"', 'RF=0; BF=0; T14=$(date "+%Y-%m-%d %H:%M:%S"); cd "$A" || stop "arborele"')
rep('else RF=1; ko "construcția de test nu s-a făcut: ', BUDGET + 'else RF=1; BF=1; ko "construcția de test nu s-a făcut: ')
rep('echo "GG_L13_WX=$([ $WF = 0 ] && [ $RF = 0 ] && echo PASS || echo FAIL)"\n',
    'echo "GG_L13_WX=$([ $WF = 0 ] && [ $RF = 0 ] && echo PASS || echo FAIL)"\necho "GG_L13_BUGET=$([ $BF = 0 ] && echo PASS || echo FAIL)"\n')
rep('măsurarea rămâne pentru acceptanța S16"', 'măsurarea rămâne pentru acceptanța S18"')
# E9 sfârșitul
rep('Y=$(grep -m1 -o \'GG_L13_DSC=[A-Z]*\' "$OUT" | cut -d= -f2); Z=$(grep -m1 -o \'GG_L13_MEM=[A-Z]*\' "$OUT" | cut -d= -f2)\n',
    'Y=$(grep -m1 -o \'GG_L13_DSC=[A-Z]*\' "$OUT" | cut -d= -f2); Z=$(grep -m1 -o \'GG_L13_MEM=[A-Z]*\' "$OUT" | cut -d= -f2)\n'
    'NU=$(grep -m1 -o \'GG_L13_NUME=[A-Z]*\' "$OUT" | cut -d= -f2); BG=$(grep -m1 -o \'GG_L13_BUGET=[A-Z]*\' "$OUT" | cut -d= -f2)\n')
rep('[ "${Y:-}" = PASS ] && [ "${Z:-}" = PASS ] && F=PASS', '[ "${Y:-}" = PASS ] && [ "${Z:-}" = PASS ] && [ "${NU:-}" = PASS ] && [ "${BG:-}" = PASS ] && F=PASS')
rep('echo "Probă privată: regresii ${V:-FAIL}; ACFUNCS ${A:-FAIL}; WX (31, 33) ${X:-FAIL}; DSC și memoria (32) ${Y:-FAIL}; MEMLAZY (33) ${Z:-FAIL}"; echo "GG_L13=$F"',
    'echo "Probă privată: regresii ${V:-FAIL}; ACFUNCS ${A:-FAIL}; WX (31, 33) ${X:-FAIL}; DSC și memoria (32, 36) ${Y:-FAIL}; MEMLAZY (35) ${Z:-FAIL}; NUME (37) ${NU:-FAIL}; BUGET (34) ${BG:-FAIL}"; echo "GG_L13=$F"')
# nimic din L11 nu mai e o referință vie (în afara istoriei arborelui)
left = [l for l in s.split('\n') if re.search(r'(?<![A-Za-z0-9])L11(?![0-9])', l) and '(= L11)' not in l and 'arborele L11' not in l and not l.startswith('// ')]
if left: sys.exit('au rămas referințe L11: %r' % [x[:200] for x in left[:4]])
open(dst, 'w', encoding='utf-8').write(s)
print('ok', hashlib.sha256(s.encode()).hexdigest()[:8])
