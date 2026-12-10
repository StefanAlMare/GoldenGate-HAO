#!/bin/bash
# GG-C2-69 · CORE2 · calificarea PRIVATĂ a libhao C2-L1 (PATCH-029) pe P5Q în GOLDEN. Rulat pe iMac, fără sudo, o parolă (SSH).
# NIMIC INSTALAT: /usr/lib/hao, Cryptex, System neatinse. Pe Golden se lucrează doar în ~/Developer/GG-C2-69 (șters la final).
# Lecție MBP91 (GG-L1-Calificare r2), aplicată cu artefacte CORE2: libhao + hao-r construite pe iMac din R6G/src-c2l1 (profil Penryn).
#   0 iMac: C2-L1 (sha fixat) + hao-r privat (rpath = oglinda privată) + fixture-uri (errnil, GENRES, 07, martorul USD, dlsym)
#   2 față de libhao instalat: dependențe, exporturi păstrate, LC_UUID nou
#   3 ERRBOX (familia searchpartyd/findmylocateagent) față de oracolul nativ · 4 GENRES + 07 · 5 USDZ · 6 Preview + cub 120 s
# Linia finală: GG_C2_69=PASS|FAIL. Raport: GG-CORE2/R6G/rapoarte/l1-<ora>.txt
set -u
G="$HOME/Desktop/Golden"; C="$G/GG-CORE2/R6G"; SRC="$C/src-c2l1"; BL="$C/build-c2l1"; S=$(date +%Y%m%d-%H%M%S); mkdir -p "$C/rapoarte"; OUT="$C/rapoarte/l1-$S.txt"
FB="$C/fx-$S"; T=OWNER@HOST; CP=$(mktemp -u /tmp/gg-c2-69.XXXXXX); RM=~/Developer/GG-C2-69
O=(-o ControlPath="$CP" -o ConnectTimeout=60 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
AD="$G/GG-AIRDROP-R1"; U="$G/GG-ETAPA2/usdz/r13"; CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"
CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib
LSHA=$(cut -d' ' -f1 "$C/build-c2l1.sha256" 2>/dev/null)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; rm -rf "${FB:?}"; }; trap fin EXIT
{
echo "GG_C2_69 start $(date '+%F %T')"
echo "=== 0: iMac"
[ -n "$LSHA" ] && [ "$(shasum -a 256 "$BL/libhao.dylib" | cut -d' ' -f1)" = "$LSHA" ] && echo "  C2-L1 ${LSHA:0:16} ✓" || { echo "STOP: C2-L1 lipsă sau diferit"; exit 1; }
mkdir -p "$FB/b" "$FB/mc" "$FB/x86" "$FB/arm" "$FB/hr" || exit 1
SDKROOT=$(xcrun --sdk macosx26.5 --show-sdk-path); export SDKROOT
( cd "$SRC" && make PROFILE=penryn B="$FB/hr" MACOS_MIN=26.0 CC="clang -include $G/GG-CORE2/C2-01/shim/gg_c2_sdk26_shim.h" HAO_LIBDIR="$RM/priv" \
   FRONT_LD="-Wl,-rpath,$RM/priv -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" "$FB/hr/hao" ) > "$FB/hr.log" 2>&1 && echo "  hao-r privat (rpath $RM/priv) ✓" || { tail -5 "$FB/hr.log"; echo "STOP: hao-r"; exit 1; }
cp "$AD/GENRES-BARE-r1/fixture/gg.swift" "$AD/GENRES-BARE-r1/fixture/c.swift" "$AD/ERRBOX-XI-r1/fixture/errnil.swift" "$FB/" || { echo "STOP: fixture-uri"; exit 1; }
RP=$RM/t/lib
( cd "$FB" && F=(-sdk "$SDKROOT" -swift-version 5 -module-cache-path "$FB/mc") &&
  xcrun swiftc -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-x86_64 &&
  xcrun swiftc -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-arm64-Onone &&
  xcrun swiftc -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library errnil.swift -o e-arm64-O &&
  xcrun swiftc -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o libGGGen.dylib &&
  xcrun swiftc -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib &&
  xcrun swiftc -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I x86 -L . -lGGGen -Xlinker -rpath -Xlinker "$RP" c.swift -o c-x86_64 &&
  xcrun swiftc -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker "$RP" c.swift -o c-arm64 ) > "$FB/sw.log" 2>&1 \
  && echo "  fixture-uri Swift (errnil, GENRES) ✓" || { grep -m6 error "$FB/sw.log"; echo "STOP: Swift"; exit 1; }
B="$FB/b"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$U/gg_usd_martor.cpp" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$U/gg_usd_martor.cpp" 2>> "$B/g.log" || { tail -4 "$B/g.log"; echo "STOP: cioturi"; exit 1; }
for a in arm64 x86_64; do xcrun clang++ -arch $a -std=c++17 -O1 -march=$([ $a = x86_64 ] && echo penryn || echo armv8-a) "$U/gg_usd_martor.cpp" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2>> "$B/g.log" && codesign -f -s - "$B/martor-$a" >/dev/null 2>&1 || { tail -4 "$B/g.log"; echo "STOP: martor $a"; exit 1; }; done
for a in arm64 x86_64; do DL="$B/dl-$a"; mkdir -p "$DL"; P="$U/gg_dlsym_libs.c"
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_B -install_name @loader_path/libggb.dylib -o "$DL/libggb.dylib" "$P" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_A -install_name @loader_path/libgga.dylib -o "$DL/libgga.dylib" "$P" "$DL/libggb.dylib" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_C -install_name @loader_path/libggc.dylib -o "$DL/libggc.dylib" "$P" "$DL/libgga.dylib" && \
  codesign -f -s - "$DL"/libgg?.dylib >/dev/null 2>&1 || { echo "STOP: dlsym $a"; exit 1; }; done 2>> "$B/g.log"
printf '#include <stdio.h>\nextern void gg_absent_fn(void);\nint main(int c, char **v){ if (c > 5) gg_absent_fn(); puts("GG-C-OK"); return 0; }\n' > "$B/sb.c"
printf '#include <stdio.h>\nint main(void){ puts("GG-C-OK"); return 0; }\n' > "$B/sl.c"
xcrun clang -arch arm64 -mmacosx-version-min=11.0 -Wl,-no_fixup_chains "$B/sl.c" -o "$B/sl-arm" && xcrun clang -arch arm64 -mmacosx-version-min=11.0 -Wl,-no_fixup_chains -Wl,-U,_gg_absent_fn "$B/sb.c" -o "$B/sb-arm" && codesign -f -s - "$B/sl-arm" "$B/sb-arm" >/dev/null 2>&1 || { echo "STOP: 07"; exit 1; }
xcrun clang -arch x86_64 -march=penryn -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$B/gg-win" && codesign -f -s - "$B/gg-win" >/dev/null 2>&1 && cp "$CUB" "$B/gg-cub.usdz" || { echo "STOP: gg-win/cub"; exit 1; }
echo "  martorul USD, dlsym, 07, gg-win, cubul ✓"
echo "=== conexiune Golden (singura parolă)"
ssh "${O[@]}" -o ControlMaster=yes -o ControlPersist=90m -fN $T || { echo "STOP: SSH"; exit 1; }
[ "$(ssh "${O[@]}" $T sw_vers -buildVersion)" = 26B131 ] || { echo "STOP: P5Q nu e în Golden"; exit 1; }
ssh "${O[@]}" $T 'rm -rf "${HOME:?}/Developer/GG-C2-Compilare" "${HOME:?}/GG-E0/c2-68"; echo "  curățat restul GG-C2-68: $(ls -d ~/Developer/GG-C2-Compilare ~/GG-E0/c2-68 2>/dev/null | wc -l | tr -d " ") directoare rămase; procese test: $(ps -axo command | grep -cE "[p]rimary-file src/|[c]2-68/matrice")"
  echo "  pornit $(sysctl -n kern.boottime | sed -E "s/^[{] sec = ([0-9]+),.*/\1/" | xargs -I{} date -r {} +%T); load $(sysctl -n vm.loadavg); agent pcq: $(launchctl print gui/$(id -u)/ro.goldengate.pcq 2>/dev/null | awk "/state =/{print \$3; exit}")"' && \
ssh "${O[@]}" $T "rm -rf '$RM'; mkdir -p '$RM/in/fx'" && \
scp -q "${O[@]}" "$BL/libhao.dylib" "$FB/hr/hao" "$T:$RM/in/" && \
scp -q "${O[@]}" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O" "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64" "$B/martor-arm64" "$B/martor-x86_64" "$B/sl-arm" "$B/sb-arm" "$T:$RM/in/fx/" && \
scp -q -r "${O[@]}" "$B/dl-arm64" "$B/dl-x86_64" "$B/gg-win" "$B/gg-cub.usdz" "$T:$RM/in/" || { echo "STOP: copierea pe Golden"; exit 1; }
echo "  (la pasul 6 Preview se deschide pe ecranul P5Q cel mult 2 minute)"
perl -e 'alarm 5400; exec @ARGV' ssh "${O[@]}" $T "LSHA=$LSHA bash -s" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-C2-69"; PV="$M/priv"; W="$M/t"; HL=/usr/lib/hao; KP="$M/keep"; H="$M/hao-r"
PB=/System/Applications/Preview.app/Contents/MacOS/Preview; DR="$HOME/Library/Logs/DiagnosticReports"
nou(){ rm -f "$2.nou" && cp "$1" "$2.nou" && mv -f "$2.nou" "$2"; }
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "  INFO  $*"; }
fin(){ pkill -f "$M/t/" 2>/dev/null; cd "$HOME" && rm -rf "${M:?}"; [ -e "$M" ] && echo "ATENȚIE: a rămas $M" || echo "ZERO LEFTOVERS pe Golden"
  echo; echo "REZULTAT C2-L1: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "GG_C2_69_VERDICT=$([ $FAIL = 0 ] && [ $PASS -gt 0 ] && echo PASS || echo FAIL)"; exit 0; }
stop(){ ko "STOP: $1"; fin; }
echo "=== 2: față de libhao instalat"
N="$M/in/libhao.dylib"; [ "$(shasum -a 256 "$N" | cut -d' ' -f1)" = "$LSHA" ] || stop "C2-L1 sosit diferit"
L0=$(shasum -a 256 "$HL/libhao.dylib" | cut -d' ' -f1); U0=$(otool -l "$HL/libhao.dylib" | awk '/LC_UUID/{getline;getline;print $2; exit}'); UN=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "  instalat: ${L0:0:16} UUID $U0 · candidat: ${LSHA:0:16} UUID $UN"
[ -n "$UN" ] && [ "$UN" != "$U0" ] && ok "LC_UUID nou (cache-urile AOT se refac)" || ko "LC_UUID lipsă sau egal"
d0=$(otool -L "$HL/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice" || ko "dependențe diferite: [$d1] față de [$d0]"
nm -gU "$HL/libhao.dylib" | awk '{print $3}' | sort > "$M/ex0.txt"; nm -gU "$N" | awk '{print $3}' | sort > "$M/ex1.txt"
rem=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' '); add=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' ')
[ -z "${rem// /}" ] && ok "toate cele $(wc -l < "$M/ex0.txt" | tr -d ' ') exporturi păstrate" || ko "exporturi pierdute: $rem"
echo "GG_C2_L1_L_ADD=${add:-niciunul}"
echo "=== mediul privat = oglinda /usr/lib/hao, doar libhao.dylib = C2-L1"
mkdir -p "$PV" && cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || stop "copierea /usr/lib/hao"
nou "$N" "$PV/libhao.dylib"; dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; cmp -s "$f" "$PV/$r" || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (fără libhao.dylib)" || stop "oglinda diferă în $dif fișiere"
chmod -R go-w "$PV"; cp "$M/in/hao" "$H" && chmod +x "$H"
mkdir -p "$W/lib" && cd "$W" || stop "$W"; cp "$M/in/fx/"* . && mv libGGGen.dylib lib/ && cp -Rp "$M/in/dl-arm64" "$M/in/dl-x86_64" . || stop "fixture"
t 60 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" > v.out 2> v.err; grep -q GG-C-OK v.out && ok "hao-r privat pornește un program arm64 cu C2-L1" || stop "hao-r: $(head -3 v.err | tr '\n' ' ' | cut -c1-200)"
echo "=== 3: ERRBOX (familia searchpartyd/findmylocateagent) față de oracolul nativ"
er(){ local w=$1; local cmd=(); case $w in oracol) cmd=(./e-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-Onone");; candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-O");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/e-arm64-Onone");; esac
  t 300 "${cmd[@]}" < /dev/null > e-$w.raw 2>&1; echo $? > e-$w.rc; grep '^REZ' e-$w.raw > e-$w.txt; }
est(){ local r; r=$(cat e-$1.rc); if [ "$r" = 0 ] && cmp -s e-oracol.txt e-$1.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 e-$1.txt | cut -c5-90)"; fi; }
er oracol; grep -q 'REZ gata viu=.* SFARSIT' e-oracol.txt || stop "oracolul errnil nu s-a încheiat curat"
for m in cand candO interp; do er $m; [ "$(est $m)" = "=" ] && ok "errnil $m = nativ ($(grep -c . e-oracol.txt) linii)" || { ko "errnil $m: $(est $m)"; diff e-oracol.txt e-$m.txt | head -4 | sed 's/^/    /'; }; done
echo "=== 4: GENRES rev. 4 și 07"
F="$W/c-arm64"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
run(){ local w=$1 k=$2; shift 2; local cmd=(); case $w in oracol) cmd=(./c-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; esac
  t 900 "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; echo $? > o-$w-$k.rc; grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ local r; r=$(cat o-$1-$2.rc); if [ "$r" = 0 ] && cmp -s o-oracol-$2.txt o-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 o-$1-$2.txt | cut -c5-70)"; fi; }
run oracol all $ALL; run oracol dall d $DEC; grep -q 'REZ gata viu=0 SFARSIT' o-oracol-all.txt || stop "oracolul GENRES nu s-a încheiat curat"
for m in "cand all" "cand dall" "interp all"; do set -- $m; a=($ALL); [ $2 = dall ] && a=(d $DEC); run $1 $2 "${a[@]}"
  [ "$(st $1 $2)" = "=" ] && ok "GENRES $1/$2 = nativ" || ko "GENRES $1/$2: $(st $1 $2)"; done
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" < /dev/null > sl.out 2> sl.err; echo $? > sl.rc; t 30 env HAO_NO_AOT=1 "$H" -- "$W/sb-arm" < /dev/null > sb.out 2> sb.err
[ "$(cat sl.out)" = GG-C-OK ] && [ "$(cat sl.rc)" = 0 ] && ! grep -q dyld_stub_binder sl.err && ok "07: fără linia dyld_stub_binder" || ko "07: rc $(cat sl.rc), $(head -2 sl.err | tr '\n' ' ' | cut -c1-160)"
grep -q 'unresolved import gg_absent_fn' sb.err && [ "$(cat sb.out)" = GG-C-OK ] && ok "07: importul lipsă e raportat" || inf "07 import lipsă: [$(head -1 sb.err | cut -c1-100)]"
echo "=== 5: USDZ"
for tst in alias dlopen; do t 300 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/martor-arm64" $tst < /dev/null > m-$tst.out 2> m-$tst.err; rc=$?
  r=$(grep -m1 -o '^GG_M END .*' m-$tst.out | awk '{print $4}'); dup=$(grep -c 'USD world: NATIVE copy of' m-$tst.err)
  [ "$r" = PASS ] && [ "$dup" = 0 ] && ok "martor $tst: PASS ($(sig $rc))" || ko "martor $tst: ${r:-fără rezultat} ($(sig $rc)), copii native $dup"; done
for tst in dlsym-dep dlsym-real; do x=""; xn=""; [ $tst = dlsym-dep ] && { x="$W/dl-arm64"; xn="$W/dl-x86_64"; }
  t 120 "$W/martor-x86_64" $tst ${xn:+"$xn"} < /dev/null > n-$tst.out 2> n-$tst.err; rn=$(grep -m1 -o '^GG_M END .*' n-$tst.out | awk '{print $4}')
  t 300 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/martor-arm64" $tst ${x:+"$x"} < /dev/null > m-$tst.out 2> m-$tst.err; rc=$?; r=$(grep -m1 -o '^GG_M END .*' m-$tst.out | awk '{print $4}')
  [ "$r" = PASS ] && [ "$rn" = PASS ] && ok "martor $tst: PASS ca nativul" || ko "martor $tst: oaspete ${r:-?} ($(sig $rc)), nativ ${rn:-?}"; done
echo "=== 6: Preview + cubul USDZ sub C2-L1, 120 s"
mkdir -p "$KP" "$W/q" && cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz" && cp "$M/in/gg-win" "$W/gg-win" && chmod +x "$W/gg-win" || stop "cub"
s=$(date +%s); touch "$W/.s-pv"; sleep 1
env HAO_NO_AOT=1 HAO_CRASH_TRACE=1 MallocDebugReport=stderr "$H" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv.out" 2> "$KP/pv.err" &
pid=$!; e=0; while [ $e -lt 120 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
VIU=0; kill -0 $pid 2>/dev/null && VIU=1; WINS=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -2 | sed 's/^WIN //' | tr '\n' ';')
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
E="$KP/pv.err"; FR=$(grep -c -E 'was not allocated' "$E"); RF=$(grep -c 'hao-refusal v1 kind=startup' "$E")
echo "  [Preview] $([ $VIU = 1 ] && echo "în viață la $e s" || echo "$(sig $rc) după $e s") | ferestre: ${WINS:-niciuna}"
grep -E 'malloc: |\*\*\* error for object|signal [0-9]+ guest pc=|host fault sig=|hao-refusal' "$E" | head -3 | cut -c1-200 | sed 's/^/    /'
if [ "$RF" -gt 0 ]; then inf "Preview: HAO a refuzat pornirea în mediul privat: $(grep -m1 -o 'reason=.*' "$E" | cut -c1-140)"
else [ "$FR" = 0 ] && ok "Preview: fără eliberare greșită" || ko "Preview: eliberare greșită ($FR)"
  [ $VIU = 1 ] && ok "Preview în viață 120 s cu cubul" || ko "Preview cade sub C2-L1: $(sig $rc) după $e s"; fi
fin
REMOTE
echo "GG_C2_69_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
V=$(grep -m1 -o 'GG_C2_69_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2)
echo; echo "Raport: $OUT"; echo "GG_C2_69=${V:-FAIL}"
