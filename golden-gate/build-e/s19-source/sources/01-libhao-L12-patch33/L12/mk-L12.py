# mk-L12.py — derivă GG-L12-Construire.command din GG-L11-AOT.command r1 (19c5b16b, PASS 110/0 la 14.12 15:18).
# Aceeași probă privată pe MacBook, cu baza mutată cu o treaptă: candidatul e L12 (= L11 + 33 GG-HAO-WX-VERIFY-ON-ENTRY r1),
# referința instalată e L11 (S16). Pasul 1: redenumirea sistematică L11 → L12, L10 → L11 (fără fișierele încorporate);
# pasul 2: schimbările țintite (antet, patch-ul 33, lansatorul de comparație hao-o11, verificările lui 33, MEMLAZY, sfârșitul).
# python3 mk-L12.py GG-L11-AOT.command burst.pl(r2) GG-L12-Construire.command   (rulat în container, nu pe MacBook)
import re, sys, hashlib
src, burst, dst = sys.argv[1], sys.argv[2], sys.argv[3]
base = open(src, encoding='utf-8').read()
if hashlib.sha256(base.encode()).hexdigest()[:8] != '19c5b16b': sys.exit('baza nu e GG-L11-AOT r1 19c5b16b')
bp = open(burst, encoding='utf-8').read()
if hashlib.sha256(bp.encode()).hexdigest()[:8] != '1df3781b': sys.exit('burst.pl nu e r2 1df3781b')

# --- pasul 1: redenumirea (corpul, după antet)
i = base.index('set -u\n')
body = base[i:]
body = re.sub(r'(?<![A-Za-z0-9])L1([01])(?![0-9])', lambda m: 'L12' if m.group(1) == '1' else 'L11', body)
body = re.sub(r'\b(PV|HO|priv|to|o)10\b', r'\g<1>11', body)
for a, b in [('752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7', 'ce95fb93e01d7bd7fadcb9da15d23adad415491cae4d88ab613818cd339f698c'),
             ('752866dd', 'ce95fb93'), ('0B960629-8BE2-3460-8C17-19E2DEC3E8D9', 'D69C6E80-C092-350B-ADF4-4DE761A0E9A0'), ('0B960629', 'D69C6E80')]:
    body = body.replace(a, b)
# fișierele încorporate (fixture-uri, cititorul Mach-O) rămân bit cu bit ca în bază: au sha256 verificate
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
# E1 antetul
HEAD = '''#!/bin/bash
# GG-L12-Construire r1 (14.12.2026; GG-ISS-053; regula Alex „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.
# Derivată din GG-L11-AOT r1 (19c5b16b, PASS 110/0 la 14.12 15:18) prin mk-L12.py: aceleași regresii, aceeași construcție, baza mutată
#   cu o treaptă (candidatul L12, referința instalată L11 din S16).
# DE CE: pe S16 (L11) jetsam oprește findmylocateagent la 23–34 MB (32 de opriri, media 32 MB), pe L10 la 15–30 MB (56 de opriri,
#   media 21 MB) (jurnalul nucleului 14.12 01:52–21:19). Cauza dedusă din date și din sursă: patch-ul 31 citește înapoi, prin maparea
#   executabilă, fiecare pagină din rafala de 64 KB copiată din cache-ul AOT leneș, iar nucleul Intel socotește o pagină în amprenta
#   procesului pentru fiecare mapare a ei (osfmk/i386 pmap_enter_options); blobul de 37 MB al lui findmylocateagent îl face cu ~10 MB
#   mai greu, sub o limită de 15 MB.
# CANDIDATUL libhao L12 = L11 instalat în S16 (ce95fb93; arborele 7f523c7e = L10 c29c81e2 + 31 + 32) + 33 GG-HAO-WX-VERIFY-ON-ENTRY r1
#   (GG-S17/libhao/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch bc16e356) = adfdfbc4, jit.c e5f7dc68. 33: o pagină se citește înapoi când un bloc
#   de pe ea intră prima dată, nu când e scrisă, și se verifică față de fișierul cache-ului, nu față de altă mapare a aceleiași memorii.
#   W^X nu se relaxează; garanția lui 31 rămâne (niciun bloc nu rulează de pe o pagină neverificată). Doar HAO, pentru toate procesele.
# Pași: 0 intrări (23 de patch-uri fixate; fixture-urile compilate pe iMac, plus SPARSE: 24000 de funcții, apelată una din 400);
#   1 arborele (= L11 7f523c7e) + 33, compilarea L12, hao-r privat (protejat), hao-o (L12) și hao-o11 (L11) deschise, pentru test;
#   2 față de L11 instalat (exporturi identice, contoarele lui 33 în binar); T modul lansatoarelor; 3–10 regresiile pe L12;
#   11 AOTBURST (31 și 33: pagini citite la intrare, niciuna refuzată); 12 DSC (= L11); 13 MEMORIA fără regres (JIT);
#   13b MEMLAZY (33): același program cu cache AOT leneș pe L11 și pe L12, amprenta fizică din vmmap, de două ori fiecare;
#   14 REFUZURI (31 și 33, construcția de test TEST_SWITCHES, nu se livrează).
# Pe MacBook uneltele de dezvoltare pot fi shim-uri: comanda nu pornește acolo otool, nm sau strings (cititorul Mach-O e mo.pl, în perl).
# Rezultat: GG-ETAPA2/build/libhao-L12.dylib + GG-ETAPA2/build/L12-candidat.txt. Raport: GG-ETAPA2/rapoarte/L12-Construire-<ora>.txt.
# Nimic nu se instalează: L12 intră în sistem doar printr-o tranzacție S17 separată (cu cache-urile AOT refăcute), cu acordul proprietarului.
# Linia finală: GG_L12=PASS|FAIL (regresii, ACFUNCS, WX, DSC și MEMLAZY PASS).
'''
s = HEAD + s
# E2 nume, comanda nu rulează în paralel cu altă comandă L11/L12
rep('mkdir -p "$D/rapoarte" "$D/build" "$D/l11"; OUT="$D/rapoarte/L12-AOT-$S.txt"; CP="/tmp/gg-l11a-%C"; FB="$D/l11/fxa-$S"',
    'mkdir -p "$D/rapoarte" "$D/build" "$D/l12" "$D/_to_delete"; OUT="$D/rapoarte/L12-Construire-$S.txt"; CP="/tmp/gg-l12-%C"; FB="$D/l12/fx-$S"')
rep('pgrep -f "GG-L12-Construire.command" > /dev/null && { echo "STOP: GG-L12-Construire încă rulează pe iMac; pornește GG-L12-AOT după ce se termină"; exit 1; }\n',
    'pgrep -f "GG-L11-(Construire|AOT)\\.command" > /dev/null && { echo "STOP: o comandă GG-L11 încă rulează pe iMac; pornește GG-L12-Construire după ce se termină"; exit 1; }\n')
rep('echo "GG_L12_AOT start $(date \'+%F %T\')"', 'echo "GG_L12_CONSTRUIRE start $(date \'+%F %T\')"')
# E3 patch-ul 33
rep('32=$G/GG-S16/libhao/32-HAO-DSC-TABLES-r1.patch=b3771928"',
    '32=$G/GG-S16/libhao/32-HAO-DSC-TABLES-r1.patch=b3771928 33=$G/GG-S17/libhao/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch=bc16e356"')
rep('echo "  22 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29 31 32); ',
    'echo "  23 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29 31 32 33); ')
rep('30 (MAPPED-ADMIT r1) nu intră în L12"', '30 (MAPPED-ADMIT r1) nu intră în L12 (neaprobat)"')
# E4 generatorul AOTBURST r2 (modul sparse) și fixture-ul SPARSE
ob = re.search(r"(cat > \"\$FB/burst.pl\" <<'BURSTEOF'\n)(.*?)(\nBURSTEOF\n)", s, re.S)
s = s[:ob.start(2)] + bp.rstrip('\n') + s[ob.end(2):]
rep('[ "$(shasum -a 256 "$FB/burst.pl" | cut -c1-8)" = 034405d0 ] || { echo "STOP: generatorul AOTBURST (burst.pl) nu are sha256 034405d0"; exit 1; }',
    '[ "$(shasum -a 256 "$FB/burst.pl" | cut -c1-8)" = 1df3781b ] || { echo "STOP: generatorul AOTBURST (burst.pl r2) nu are sha256 1df3781b"; exit 1; }')
rep('generatorul AOTBURST: burst.pl 034405d0 (aceleași programe ca tests/guest/aotburst.sh, în perl)"',
    'generatorul AOTBURST: burst.pl r2 1df3781b (copy, chain, threads ca r1 034405d0, verificat; nou: sparse)"')
rep('  || { echo "STOP: sumele AOTBURST diferă (oracolul copy: $BO; așteptat $(cat "$FB/burst-copy.exp"))"; exit 1; }\n',
    '  || { echo "STOP: sumele AOTBURST diferă (oracolul copy: $BO; așteptat $(cat "$FB/burst-copy.exp"))"; exit 1; }\n'
    '( cd "$FB" && perl burst.pl bu-sparse.c 24000 sparse 400 > burst-sparse.exp && xcrun clang -arch arm64e -O1 -o burst-sparse.arm64e bu-sparse.c bu-sparse.S \\\n'
    '  && xcrun clang -arch x86_64 -O1 -o burst-sparse.x86_64 bu-sparse.c bu-sparse.S ) > "$FB/bs.log" 2>&1 || { tail -6 "$FB/bs.log"; echo "STOP: fixture-ul SPARSE nu s-a compilat"; exit 1; }\n'
    'BS=$("$FB/burst-sparse.x86_64" 2>&1 | head -1)\n'
    '[ "$BS" = "$(cat "$FB/burst-sparse.exp")" ] && [ "$BS" = sum=392570472 ] && echo "  SPARSE compilat (24000 de funcții, apelată una din 400; arm64e -O1): oracolul x86_64 rulat pe iMac = suma calculată ($BS)" \\\n'
    '  || { echo "STOP: suma SPARSE diferă (oracolul: $BS; așteptat $(cat "$FB/burst-sparse.exp"), sum=392570472)"; exit 1; }\n')
rep('"$FB/burst-copy.exp" "$FB/burst-chain.exp" "$FB/burst-threads.exp" "$TARGET:Developer/GG-L12/in/fx/"',
    '"$FB/burst-copy.exp" "$FB/burst-chain.exp" "$FB/burst-threads.exp" "$FB/burst-sparse.arm64e" "$FB/burst-sparse.exp" "$TARGET:Developer/GG-L12/in/fx/"')
rep('circa 60–90 de minute (două compilări: L12 și construcția de test)"', 'circa 60–90 de minute (două compilări: L12 și construcția de test; MEMLAZY circa 5 minute)"')
# E5 referința instalată
rep('ok "instalat = libhao L11 ce95fb93 (S12–S15; referința exporturilor, a cache-ului arm64e și a memoriei)"',
    'ok "instalat = libhao L11 ce95fb93 (S16; referința exporturilor, a cache-ului arm64e și a memoriei)"')
rep('citește L11 instalat: UUID D69C6E80, 897 exporturi (ca raportul L11); otool', 'citește L11 instalat: UUID D69C6E80, 897 exporturi (ca raportul L11-AOT 14.12 15:18); otool')
# E6 arborele: + 33
rep('+ 29 SWIFT-ACFUNCS r1 (= L11) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1"',
    '+ 29 SWIFT-ACFUNCS r1 (= L10) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1 (= L11) + 33 WX-VERIFY-ON-ENTRY r1"')
rep('for n in 31 32; do patch -p1', 'for n in 31 32 33; do patch -p1')
rep('  else [ "$(dig | cut -c1-8)" = 7f523c7e ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = bccc5548 ] && ok "+ 32 DSC-TABLES r1 = 7f523c7e, dsc.c bccc5548 (verificat în VM)" || stop "digestul după 32 diferă de 7f523c7e"; fi; done',
    '  elif [ $n = 32 ]; then [ "$(dig | cut -c1-8)" = 7f523c7e ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = bccc5548 ] && ok "+ 32 DSC-TABLES r1 = 7f523c7e (= arborele L11 instalat), dsc.c bccc5548" || stop "digestul după 32 diferă de 7f523c7e"\n'
    '  else [ "$(dig | cut -c1-8)" = adfdfbc4 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = e5f7dc68 ] && ok "+ 33 WX-VERIFY-ON-ENTRY r1 = adfdfbc4, jit.c e5f7dc68 (singurul fișier schimbat; verificat în container)" || stop "digestul după 33 diferă de adfdfbc4"; fi; done')
rep('fără avertismente (fișierele schimbate de 26, 27, 28, 29, 31 și 32)"', 'fără avertismente (fișierele schimbate de 26, 27, 28, 29, 31, 32 și 33)"')
# E7 pasul 2: L12 e nou (nu o reproducere)
rep('[ "$SN" = ce95fb93e01d7bd7fadcb9da15d23adad415491cae4d88ab613818cd339f698c ] && [ "$UN" = D69C6E80-C092-350B-ADF4-4DE761A0E9A0 ] && ok "L12 reprodus bit cu bit: ce95fb93, UUID D69C6E80 (ca în GG-L12-Construire 13:07)" || ko "L12 NU e reprodus: $SN / $UN (așteptat ce95fb93 / D69C6E80)"\n',
    '[ "$SN" != "$L0" ] && ok "L12 e alt binar decât L11 instalat (sha256 ${SN:0:8})" || ko "L12 are același sha256 ca L11 instalat (33 nu a intrat)"\n')
rep('ok "LC_UUID nou (cache-urile AOT ale L11 devin învechite și se refac)"', 'ok "LC_UUID nou (cache-urile AOT ale L11 devin învechite: S17 le reface cu L12)"')
rep('[ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul de test HAO_WX_REFUSE nu e în L12"',
    '[ "$(mo count \'aot_lazy_late=\' "$N")" -ge 1 ] && [ "$(mo count \'aot_lazy_late_refused=\' "$N")" -ge 1 ] && ok "contoarele lui 33 (aot_lazy_late, aot_lazy_late_refused) sunt în binar" || ko "contoarele lui 33 lipsesc din binar"\n'
    '[ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul de test HAO_WX_REFUSE nu e în L12"')
rep('  echo "GG_L12_TREE=L11 c29c81e2 (L9 4195ee07 + 29 SWIFT-ACFUNCS r1 4a50cf88) + 31 WX-PAGEONCE r1 ead91ab7 (= 623ac83a) + 32 DSC-TABLES r1 b3771928 = 7f523c7e"; }',
    '  echo "GG_L12_TREE=L11 7f523c7e (L10 c29c81e2 + 31 WX-PAGEONCE r1 ead91ab7 + 32 DSC-TABLES r1 b3771928) + 33 WX-VERIFY-ON-ENTRY r1 bc16e356 = adfdfbc4"; }')
# E8 pasul T
rep('echo "=== T: modul lansatoarelor (cauza contoarelor lipsă din GG-L12-Construire 13:07)"', 'echo "=== T: modul lansatoarelor (hao-r protejat, ca lansatorul instalat; hao-o și hao-o11 deschise, doar pentru test)"')
rep(' — explică contoarele \'?\' din 13:07" ||', ' (ca lansatorul instalat)" ||')
# E9 pasul 11: contoarele lui 33
rep('echo "=== 11: AOTBURST pe L12 (GG-ISS-053, patch 31): ', 'echo "=== 11: AOTBURST pe L12 (GG-ISS-053, patch 31 și 33): ')
rep('WF=0; chmod +x burst-copy.x86_64;', 'WF=0; LA=0; chmod +x burst-copy.x86_64;')
rep('wx=$(num wx_writes "$l"); rf=$(num wx_refused "$l")\n  echo "    ${m}: aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_bursts=${bu:-?} wx_writes=${wx:-?} wx_refused=${rf:-?} ($(sig $r))"\n',
    'wx=$(num wx_writes "$l"); rf=$(num wx_refused "$l"); la=$(num aot_lazy_late "$l"); lr=$(num aot_lazy_late_refused "$l")\n'
    '  echo "    ${m}: aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_bursts=${bu:-?} wx_writes=${wx:-?} wx_refused=${rf:-?} aot_lazy_late=${la:-?} aot_lazy_late_refused=${lr:-?} ($(sig $r))"\n'
    '  LA=$((LA+${la:-0})); [ "${lr:-x}" = 0 ] || { WF=1; ko "AOTBURST ${m}: aot_lazy_late_refused=${lr:-?} (o pagină citită la intrare nu a fost cea scrisă, sau contorul lipsește)"; }\n')
rep('ni=$(cat ab-*.err ai-*.err aj-*.err 2>/dev/null | grep -c \'ignored (\');',
    '[ "$LA" -ge 1 ] && ok "33: $LA pagini citite înapoi abia când un bloc de pe ele a intrat (lazy_verify), niciuna refuzată" || { WF=1; ko "33: nicio pagină citită la intrare (aot_lazy_late=0): calea nouă nu a fost folosită"; }\n'
    'ni=$(cat ab-*.err ai-*.err aj-*.err 2>/dev/null | grep -c \'ignored (\');')
# E10 pasul 13: fără regres pe JIT (33 nu atinge JIT-ul), apoi 13b MEMLAZY
rep('echo "=== 13: MEMORIA (patch 32): același program oaspete pe L11 instalat și pe L12, cu HAO_NO_AOT=1 (heap, vmmap)"',
    'echo "=== 13: MEMORIA: același program oaspete pe L11 instalat și pe L12, cu HAO_NO_AOT=1 (heap, vmmap): fără regres (33 nu atinge JIT-ul)"')
rep('  else case " $sz_i " in *" 768KB[1] "*) case " $sz_c " in *" 768KB[1] "*) DF=1; ko "MEMORIA: blocul de 768 KB (D.ranges) e tot în L12";; *) ok "MEMORIA: blocul de 768 KB (D.ranges, 24 B × 32768) a dispărut în L12";; esac;; *) inf "MEMORIA: nici L11 nu are aici blocul de 768 KB";; esac\n'
    '    [ "$by_c" -lt "$by_i" ] && ok "MEMORIA: Malloc viu L12 $by_c B < L11 $by_i B (−$(( (by_i-by_c)/1024 )) KB)" || { DF=1; ko "MEMORIA: Malloc viu L12 $by_c B, nu mai mic decât L11 $by_i B"; }; fi\n',
    '  else case " $sz_c " in *" 768KB[1] "*) DF=1; ko "MEMORIA: blocul de 768 KB (D.ranges) a reapărut în L12";; *) ok "MEMORIA: blocul de 768 KB (D.ranges) rămâne scos în L12 (32)";; esac\n'
    '    [ "$by_c" -le $((by_i+65536)) ] && ok "MEMORIA: Malloc viu L12 $by_c B, L11 $by_i B: fără regres (toleranță 64 KB)" || { DF=1; ko "MEMORIA: Malloc viu L12 $by_c B, peste L11 $by_i B + 64 KB"; }; fi\n')
MEMLAZY = r'''echo "=== 13b: MEMLAZY (patch 33): SPARSE cu cache AOT leneș pe L11 (hao-o11) și pe L12 (hao-o): amprenta fizică (vmmap), de două ori fiecare"
MF=0; ES=$(cat burst-sparse.exp)
kbv(){ perl -ne 'if(/^Physical footprint:\s+([\d.]+)([KMG])/){ my %m=(K=>1,M=>1024,G=>1048576); printf "%d\n",$1*$m{$2}; exit }' "$1" 2>/dev/null; }
ml(){ local k=$1 hh=$2 v=$3 p i=0; perl -e 'alarm 240; exec @ARGV' env HAO_CACHE="$W/am-$v" "$hh" --stats -- "$W/burst-sparse.arm64e" 25 < /dev/null > ml-$k.out 2> ml-$k.err & p=$!
  while [ $i -lt 180 ] && ! grep -q 'GG-SPARSE pornit' ml-$k.out 2>/dev/null; do sleep 1; i=$((i+1)); kill -0 $p 2>/dev/null || break; done; sleep 3
  if kill -0 $p 2>/dev/null; then perl -e 'alarm 60; exec @ARGV' "$VP" --summary $p > ml-$k.vm 2>&1 < /dev/null; fi
  wait $p; echo $? > ml-$k.rc; }
chmod +x burst-sparse.arm64e; codesign -s - -f burst-sparse.arm64e > /dev/null 2>&1
if [ -z "$VP" ]; then MF=1; ko "MEMLAZY: vmmap real negăsit (doar shim); amprenta nu se poate măsura"
else
  for v in 11 12; do hh="$HO"; [ $v = 11 ] && hh="$HO11"; mkdir -m 700 am-$v
    lung 1800 "AOT L$v burst sparse" "$hh" --aot --cache "$W/am-$v" "$W/burst-sparse.arm64e" > am-$v.log 2>&1; done
  na=$(find am-11 -type f | wc -l | tr -d ' '); nb=$(find am-12 -type f | wc -l | tr -d ' ')
  [ "$na" -gt 0 ] && [ "$nb" -gt 0 ] || { MF=1; ko "MEMLAZY: cache AOT negenerat (L11 $na fișiere, L12 $nb): $(tail -1 am-11.log | cut -c1-100) / $(tail -1 am-12.log | cut -c1-100)"; }
  ml a1 "$HO11" 11; ml b1 "$HO" 12; ml a2 "$HO11" 11; ml b2 "$HO" 12
  for k in a1 b1 a2 b2; do l=$(grep '^hao-jit: aot_blocks=' ml-$k.err | tail -1); f=$(kbv ml-$k.vm); r=$(cat ml-$k.rc)
    bl=$(num aot_blocks "$l"); lb=$(num aot_lazy_blobs "$l"); lk=$(num aot_lazy_kb "$l"); rf=$(num wx_refused "$l"); la=$(num aot_lazy_late "$l")
    eval "fp_$k=\"$f\""; LV=L11; [ "${k:0:1}" = b ] && LV=L12
    echo "    $k $LV: amprentă ${f:-?} KB; aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_kb=${lk:-?} aot_lazy_late=${la:-?} wx_refused=${rf:-?} ($(sig $r))"
    [ "$r" = 0 ] && [ "$(head -1 ml-$k.out)" = "$ES" ] && grep -q 'GG-SPARSE gata' ml-$k.out && [ -n "$f" ] && [ "${bl:-0}" -gt 0 ] && [ "${lb:-0}" -ge 1 ] && [ "${rf:-x}" = 0 ] \
      && ok "MEMLAZY $k ($LV): $ES = oracolul, din cache leneș, amprenta citită, 0 pagini refuzate" \
      || { MF=1; ko "MEMLAZY $k ($LV): [$(head -1 ml-$k.out)] față de [$ES], $(sig $r), amprentă ${f:-?}, blobs=${lb:-?} refused=${rf:-?}; $(grep -m1 -E 'ignored|^hao' ml-$k.err | cut -c1-140)"; }; done
  if [ -n "$fp_a1" ] && [ -n "$fp_a2" ] && [ -n "$fp_b1" ] && [ -n "$fp_b2" ]; then
    lo11=$fp_a1; [ "$fp_a2" -lt "$lo11" ] && lo11=$fp_a2; hi12=$fp_b1; [ "$fp_b2" -gt "$hi12" ] && hi12=$fp_b2
    if [ $((hi12+1024)) -le "$lo11" ]; then ok "MEMLAZY: L12 ține mai puțină memorie decât L11 cu cel puțin $(( (lo11-hi12)/1024 )) MB (L11 $fp_a1 și $fp_a2 KB, L12 $fp_b1 și $fp_b2 KB): mecanismul se confirmă"
    else MF=1; ko "MEMLAZY: L12 nu e cu cel puțin 1 MB sub L11 (L11 $fp_a1 și $fp_a2 KB, L12 $fp_b1 și $fp_b2 KB): mecanismul dedus nu se confirmă, L12 nu se recomandă"; fi
    echo "GG_L12_MEMLAZY_KB=L11 $fp_a1 $fp_a2; L12 $fp_b1 $fp_b2" >> "$M/L12-candidat.txt"
  else MF=1; ko "MEMLAZY: amprenta nu s-a citit pentru toate rulările (L11 ${fp_a1:-?} ${fp_a2:-?}, L12 ${fp_b1:-?} ${fp_b2:-?}): $(head -1 ml-a1.vm | cut -c1-100)"; fi
  ni=$(cat am-*.log ml-*.err 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "MEMLAZY: HAO_CACHE și --stats onorate (nicio linie „ignored (”)" || { MF=1; ko "MEMLAZY: $ni linii „ignored (”"; }
fi
echo "GG_L12_MEM=$([ $MF = 0 ] && echo PASS || echo FAIL)"
'''
rep('echo "GG_L12_DSC=$([ $DF = 0 ] && echo PASS || echo FAIL)"\n', 'echo "GG_L12_DSC=$([ $DF = 0 ] && echo PASS || echo FAIL)"\n' + MEMLAZY)
# E11 pasul 14: refuzurile ajung și la citirea la intrare
rep('echo "=== 14: REFUZURI (patch 31): ', 'echo "=== 14: REFUZURI (patch 31 și 33): ')
rep('  nrs=$(cat rt-*.err rj-*.err 2>/dev/null | grep -c \'hao-refusal v1 kind=wx\'); sleep 2\n',
    '  lrs=0; for f in rt-*.err; do l=$(grep \'^hao-jit: aot_blocks=\' "$f" | tail -1); x=$(num aot_lazy_late_refused "$l"); lrs=$((lrs+${x:-0})); done\n'
    '  [ "$lrs" -ge 1 ] && ok "33: comutatorul ajunge și la citirea la intrare ($lrs pagini refuzate în lazy_verify, ocolite), programele dau tot oracolul" || { RF=1; ko "33: nicio citire la intrare refuzată de comutator (aot_lazy_late_refused=0 în toate rulările)"; }\n'
    '  nrs=$(cat rt-*.err rj-*.err 2>/dev/null | grep -c \'hao-refusal v1 kind=wx\'); sleep 2\n')
# E12 sfârșitul: L12 e un binar nou; copia veche (dacă există) se mută, nu se suprascrie
rep('LB="$D/build/libhao-L12-reprodus.dylib"; LOK=0\n',
    'LB="$D/build/libhao-L12.dylib"; LC="$D/build/L12-candidat.txt"; LOK=0\n'
    'for x in "$LB" "$LC"; do [ -e "$x" ] && mv "$x" "$D/_to_delete/${x##*/}.$S"; done\n')
rep('"${SCP[@]}" "$TARGET:Developer/GG-L12/L12-candidat.txt" "$D/build/L12-AOT-candidat.txt" 2>/dev/null; then',
    '"${SCP[@]}" "$TARGET:Developer/GG-L12/L12-candidat.txt" "$LC" 2>/dev/null; then')
rep('(+ build/L12-AOT-candidat.txt); trebuie să fie ce95fb93, ca build/libhao-L12.dylib"',
    '(+ build/L12-candidat.txt); trebuie să fie cel din L12-candidat.txt"')
rep('mv "$FB" "$D/_to_delete/l11-fx-$S" 2>/dev/null; echo "  fixture-urile iMac mutate în GG-ETAPA2/_to_delete/l11-fx-$S (nimic șters pe iMac)"',
    'mv "$FB" "$D/_to_delete/l12-fx-$S" 2>/dev/null; echo "  fixture-urile iMac mutate în GG-ETAPA2/_to_delete/l12-fx-$S (nimic șters pe iMac)"')
rep('echo "GG_L12_AOT_END $(date \'+%F %T\')"', 'echo "GG_L12_CONSTRUIRE_END $(date \'+%F %T\')"')
rep('Y=$(grep -m1 -o \'GG_L12_DSC=[A-Z]*\' "$OUT" | cut -d= -f2)\n',
    'Y=$(grep -m1 -o \'GG_L12_DSC=[A-Z]*\' "$OUT" | cut -d= -f2); Z=$(grep -m1 -o \'GG_L12_MEM=[A-Z]*\' "$OUT" | cut -d= -f2)\n'
    'SL=$(sed -n \'s/^GG_L12_LIBHAO_SHA256=//p\' "$D/build/L12-candidat.txt" 2>/dev/null | head -1)\n')
rep('F=FAIL; [ "$(shasum -a 256 "$D/build/libhao-L12-reprodus.dylib" 2>/dev/null | cut -c1-8)" = ce95fb93 ] && [ "${V:-}" = PASS ] && [ "${A:-}" = PASS ] && [ "${X:-}" = PASS ] && [ "${Y:-}" = PASS ] && F=PASS',
    'F=FAIL; [ -n "$SL" ] && [ "$(shasum -a 256 "$D/build/libhao-L12.dylib" 2>/dev/null | cut -d\' \' -f1)" = "$SL" ] && [ "${V:-}" = PASS ] && [ "${A:-}" = PASS ] && [ "${X:-}" = PASS ] && [ "${Y:-}" = PASS ] && [ "${Z:-}" = PASS ] && F=PASS')
rep('echo "Probă privată: regresii ${V:-FAIL}; ACFUNCS ${A:-FAIL}; WX (31) ${X:-FAIL}; DSC și memoria (32) ${Y:-FAIL}"; echo "GG_L12_AOT=$F"; echo "Spune-mi „gata L1',
    'echo "Probă privată: regresii ${V:-FAIL}; ACFUNCS ${A:-FAIL}; WX (31, 33) ${X:-FAIL}; DSC și memoria (32) ${Y:-FAIL}; MEMLAZY (33) ${Z:-FAIL}"; echo "GG_L12=$F"; echo "Spune-mi „gata L1')
rep('echo "Spune-mi „gata L12 AOT”."', 'echo "Spune-mi „gata L12”."')
# nimic din L10 nu mai e o referință vie
left = [l for l in s.split('\n') if re.search(r'(?<![A-Za-z0-9])L10(?![0-9])', l) and '(= L10)' not in l and 'L10 c29c81e2' not in l and 'L10 la 15' not in l and 'pe L10 la' not in l and not l.startswith('// pe libhao L10 instalat')]   # mem.swift rămâne bit cu bit (56215314)
if left: sys.exit('au rămas referințe L10: %r' % left[:3])
open(dst, 'w', encoding='utf-8').write(s)
print('ok', hashlib.sha256(s.encode()).hexdigest()[:8])
