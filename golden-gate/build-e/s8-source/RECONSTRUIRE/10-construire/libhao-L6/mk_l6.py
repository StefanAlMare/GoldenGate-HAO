import re
L=open('base-L5.command',encoding='utf-8').read().split('\n')
# indices 0-based; line n -> L[n-1]
def cut(a,b): # remove lines a..b inclusive (1-based), return removed
    pass
body=L[16:]  # from line 17 ('set -u')
s='\n'.join(body)
# global rename
s=s.replace('GG-L5','GG-L6').replace('GG_L5_','GG_L6_').replace('L5-Construire','L6-Construire').replace('L5-candidat','L6-candidat')
s=s.replace('libhao-L5','libhao-L6').replace('"$D/l5"','"$D/l6"').replace('$D/l5/','$D/l6/').replace('gg-l5-','gg-l6-').replace('make-L5','make-L6')
s=s.replace('REZULTAT L5','REZULTAT L6').replace('compilare libhao L5','compilare libhao L6').replace('libhao L5 nu se compilează','libhao L6 nu se compilează')
def rep(a,b,n=1):
    global s
    c=s.count(a); assert c==n,(c,a[:100]); s=s.replace(a,b)
rep(' 22=$L/22-HAO-PLANWORD-GUARD-r1.patch=99ebb7c5 23=$L/23-HAO-PLANWORD-GUARD-r2.patch=c03bcae6 24=$L/24-HAO-STACKWORDS-r5.patch=0397f8ab 25=$L/25-HAO-LOWLIMIT-LAZY-r1.patch=062c4520"',
    ' 26=$L/26-HAO-STACKWORDS-L1-r1.patch=59b5d58f"')
rep('echo "  20 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 22 23 24r5 25); T-GUEST-STIVA nu intră"',
    'echo "  17 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26); scoase: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY)"')
rep('[ "$L0" = b1df476d738794ca634325e6ac44c2ae94555c161a8d003b8ce29faf87db5082 ] && ok "instalat = libhao L4 b1df476d (S6; referința exporturilor)" || stop "libhao instalat ${L0:0:16} nu e L4 b1df476d"',
    '[ "$L0" = 2b148d7e79ed083b07c8489f8a399d2275c6971764dd07a61545ccb3846aaac2 ] && ok "instalat = libhao L5 2b148d7e (S7; referința exporturilor)" || stop "libhao instalat ${L0:0:16} nu e L5 2b148d7e"')
rep('echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 + 22 + 23 + 24 r5 (= L4 7f2886fa) + 25 LOWLIMIT-LAZY r1"',
    'echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 (= L1 c3c11435) + 26 STACKWORDS-L1 r1 (fără 22, 23, 25)"')
a=s.index('patch -p1 --fuzz=0 --dry-run < "$M/in/22.patch"'); b=s.index('rm -f build/libhao.dylib build/hao')
s=s[:a]+'''patch -p1 --fuzz=0 --dry-run < "$M/in/26.patch" > "$M/p-26.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/26.patch" >> "$M/p-26.log" 2>&1 || { cat "$M/p-26.log"; stop "26 nu se aplică fără fuzz"; }
[ -z "$(find . \\( -name '*.rej' -o -name '*.orig' \\) ! -path './build/*')" ] || stop "patch 26 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 9c35a9bb ] && ok "+ 26 STACKWORDS-L1 r1 = 9c35a9bb (verificat în container)" || stop "digestul după 26 diferă de 9c35a9bb"
[ "$(shasum -a 256 include/hao/bridge.h | cut -c1-8)" = 2902d0ed ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = 24ac4f0a ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 022d47fc ] && [ "$(shasum -a 256 src/swiftcc.c | cut -c1-8)" = 211609f1 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = fbfb4832 ] \\
  && ok "bridge.h 2902d0ed, runtime.h 24ac4f0a, runtime.c 022d47fc, swiftcc.c 211609f1 (= L4), bridge.c fbfb4832" || stop "sha-urile fișierelor după 26 diferă"
[ -z "$(grep -rl -E 'hao_pw_|GG_HAO_PLANWORD|LOWLIMIT' src include)" ] && ok "sursa nu mai conține garda PLANWORD și nici LOWLIMIT" || stop "au rămas urme PLANWORD/LOWLIMIT: $(grep -rl -E 'hao_pw_|GG_HAO_PLANWORD|LOWLIMIT' src include | tr '\\n' ' ')"
'''+s[b:]
rep('''nw=$(grep -c -E '\\.c:[0-9]+:[0-9]+: warning' "$M/make-L6.log"); nj=$(grep -c -E 'jit\\.c:[0-9]+:[0-9]+: warning' "$M/make-L6.log")
[ "$nj" = 0 ] && ok "jit.c fără avertismente (fișierul schimbat de 25)" || ko "avertismente în jit.c: $(grep -m2 -E 'jit\\.c:[0-9]+:[0-9]+: warning' "$M/make-L6.log" | cut -c1-140 | tr '\\n' ' ')"''',
'''nw=$(grep -c -E '\\.c:[0-9]+:[0-9]+: warning' "$M/make-L6.log"); nj=$(grep -c -E '(bridge|runtime|swiftcc)\\.c:[0-9]+:[0-9]+: warning' "$M/make-L6.log")
[ "$nj" = 0 ] && ok "bridge.c, runtime.c, swiftcc.c fără avertismente (fișierele schimbate de 26)" || ko "avertismente în fișierele schimbate: $(grep -m2 -E '(bridge|runtime|swiftcc)\\.c:[0-9]+:[0-9]+: warning' "$M/make-L6.log" | cut -c1-140 | tr '\\n' ' ')"''')
a=s.index('lung 3600 "compilare L5t'); b=s.index('echo "=== 2:')
s=s[:a]+s[b:]
rep('cp build/libhao.dylib "$M/libhao-L6.dylib" || stop "copierea L5"','cp build/libhao.dylib "$M/libhao-L6.dylib" || stop "copierea L6"')
a=s.index('echo "=== 2:'); b=s.index('echo "=== mediul privat = oglinda')
s=s[:a]+'''echo "=== 2: față de libhao L5 instalat 2b148d7e"
N="$M/libhao-L6.dylib"; SN=$(shasum -a 256 "$N" | cut -d' ' -f1); UN=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "  candidat L6: sha256 $SN, $(stat -f %z "$N") B, UUID $UN"
[ -n "$UN" ] && [ "$UN" != 4C130FD1-445E-3B9D-A6BF-6DA34DB39BCE ] && ok "LC_UUID nou (cache-urile AOT ale L5 devin învechite și se refac)" || ko "LC_UUID lipsă sau egal cu L5"
d0=$(otool -L "$HL/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice cu L5" || ko "dependențe diferite: [$d1] față de [$d0]"
nm -gU "$HL/libhao.dylib" | awk '{print $3}' | sort > "$M/ex0.txt"; nm -gU "$N" | awk '{print $3}' | sort > "$M/ex1.txt"
rem=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | tr '\\n' ' '); add=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | tr '\\n' ' ')
echo "  exporturi scoase: ${rem:-niciunul}"; echo "  exporturi noi (L_ADD pentru tranzacție): ${add:-niciunul}"
remx=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | grep -v '^_hao_pw_' | tr '\\n' ' '); addx=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | grep -v -x -E '_hao_shared_plans_(lo|len)' | tr '\\n' ' ')
[ -z "${remx// /}" ] && ok "exporturi scoase doar ale gărzii PLANWORD (_hao_pw_*: $(comm -23 "$M/ex0.txt" "$M/ex1.txt" | grep -c '^_hao_pw_')); celelalte $(comm -12 "$M/ex0.txt" "$M/ex1.txt" | wc -l | tr -d ' ') păstrate" || ko "exporturi pierdute în afara gărzii: $remx"
[ -z "${addx// /}" ] && ok "exporturi noi doar _hao_shared_plans_lo/_len (testul planurilor comune)" || ko "exporturi noi neașteptate: $addx"
imp=""; while IFS= read -r f; do file "$f" | grep -q 'Mach-O' || continue; [ "$f" = "$HL/libhao.dylib" ] && continue; nm -u "$f" 2>/dev/null | grep -q '_hao_pw_' && imp="$imp ${f#$HL/}"; done < <(find "$HL" -type f)
[ -z "$imp" ] && ok "nicio altă bibliotecă din /usr/lib/hao nu folosește exporturile scoase (_hao_pw_*)" || stop "exporturile scoase sunt folosite de:$imp"
{ echo "GG_L6_LIBHAO_SHA256=$SN"; echo "GG_L6_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_L6_LIBHAO_UUID=$UN"; echo "GG_L6_L_ADD=$(printf '%s' "$add" | sed 's/ *$//')"; echo "GG_L6_L_REM=$(printf '%s' "$rem" | sed 's/ *$//')"
  echo "GG_L6_TREE=L1 c3c11435 + 26 r1 59b5d58f = 9c35a9bb; L1 = R3 c8fca352 + 06..21; scoase: 22 99ebb7c5, 23 c03bcae6, 25 062c4520; 24 r5 0397f8ab înlocuit de 26"; } > "$M/L6-candidat.txt"
'''+s[b:]
rep('ok "oglinda priv = /usr/lib/hao (cu libhao L4)"','ok "oglinda priv = /usr/lib/hao (cu libhao L5)"')
rep('echo "=== mediul privat = oglinda /usr/lib/hao instalat (cu L4), apoi doar libhao.dylib = L5"','echo "=== mediul privat = oglinda /usr/lib/hao instalat (cu L5), apoi doar libhao.dylib = L6"')
s=s.replace('=== mediul privat: libhao.dylib = L5','=== mediul privat: libhao.dylib = L6').replace('stop "libhao L5 în priv"','stop "libhao L6 în priv"').replace('libhao.dylib = L5" ||','libhao.dylib = L6" ||')
s=s.replace(', pe L5','  , pe L6'.strip() if False else ', pe L6').replace('pe L5:','pe L6:').replace('(regresii, pe L5)','(regresii, pe L6)').replace('pe L5 (','pe L6 (').replace('trecerea pe L5','trecerea pe L6')
rep('ok "GG_HAO_PLANWORD r1+r2: 0 alarme pe L6','ok "GG_HAO_PLANWORD: 0 linii pe L6 (garda nu mai există)')
a=s.index("nm -gU \"$N\" | grep -q ' _hao_pw_hit$'"); b=s.index('cp "$M/L6-candidat.txt" "$M/L6-candidat.keep"')
s=s[:a]+'''nm -gU "$N" | grep -q ' _hao_swift_stack_words$' && ok "STACKWORDS e în binar (_hao_swift_stack_words)" || ko "_hao_swift_stack_words lipsește din L6"
[ -z "$(strings -a "$N" | grep -E 'GG_HAO_PLANWORD|GG_HAO_LOWLIMIT')" ] && ok "binarul L6 nu mai conține GG_HAO_PLANWORD și GG_HAO_LOWLIMIT (fără resturi)" || ko "au rămas marcaje în binar: $(strings -a "$N" | grep -o -E 'GG_HAO_(PLANWORD|LOWLIMIT)[^ ]*' | sort -u | tr '\\n' ' ')"
'''+s[b:]
hdr='''#!/bin/bash
# GG-L6-Construire r1 (11.12; GG-ISS-070 meniurile Finder, GG-ISS-067; regula Alex „fără resturi”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT.
# Candidatul libhao L6 = arborele L1 c3c11435 (R3 + 06..21) + 26 GG-HAO-STACKWORDS-L1 r1 (GG-ETAPA2/libhao/26-HAO-STACKWORDS-L1-r1.patch
#   59b5d58f) = 9c35a9bb. Scoate reparațiile încercate care nu au funcționat: GG-HAO-PLANWORD-GUARD r1/r2 (22, 23: nu au oprit căderea
#   sharingd, reparată de STACKWORDS; garda rescria cuvinte în valori Swift ale proceselor — în WindowManager chiar în secunda în care
#   au început meniurile blocate, 11.12 15:02:18) și GG-HAO-LOWLIMIT-LAZY r1 (25: nu a oprit opririle findmylocateagent). Păstrează
#   STACKWORDS r5 (AirDrop, acceptat), mutat pe L1 cu același cod. Instalat acum: libhao L5 2b148d7e (S7).
# Pași: 0 intrări (17 patch-uri fixate, fixture-urile compilate pe iMac); 1 arborele + 26 = 9c35a9bb, compilarea L6 + hao-r privat;
#   2 față de L5 instalat (exporturi: scoase doar _hao_pw_*, noi doar _hao_shared_plans_*; nimeni din /usr/lib/hao nu le folosește);
#   3 ERRBOX, 4 GENRES și 07, 5 USDZ, 6 STACKWORDS (regresii, pe L6); 7 jurnalul: STACKWORDS da, PLANWORD 0; binarul fără marcajele scoase.
# Rezultat: GG-ETAPA2/build/libhao-L6.dylib + GG-ETAPA2/build/L6-candidat.txt. Raport: GG-ETAPA2/rapoarte/L6-Construire-<ora>.txt.
# Linia finală: GG_L6_CONSTRUIRE=PASS|FAIL.
'''
s=hdr+s
open('GG-L6-Construire.command','w',encoding='utf-8').write(s); print('ok')
