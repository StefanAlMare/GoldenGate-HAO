#!/bin/bash
# GG-L2-Construire r2 (10.12; r2: alarmele gărzii se numără fără linia proprie a comenzii `log show`; GG-ISS-056 sharingd / AirDrop iMac→MacBook) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT.
# Candidatul libhao L2 pentru tranzacția S4 = arborele L1 c3c11435 (instalat acum: libhao L1 fbafeff5)
#   + 22 GG-HAO-PLANWORD-GUARD r1 (GG-ETAPA2/libhao/22-HAO-PLANWORD-GUARD-r1.patch 99ebb7c5): nicio adresă de plan HAO
#   nu mai ajunge în registrele aplicației (rezultatele oricărui apel nativ x0-x3, x21, inclusiv reluarea async, și
#   argumentele callback-urilor); la prima apariție pe drum: o linie „GG_HAO_PLANWORD” în jurnal, cu drumul exact.
# Pași: 0 pinii intrărilor și fixture-urile (iMac); 1 arborele c3c11435 + 22 = 63830ec8, compilarea L2 + hao-r privat;
#   2 față de L1 instalat: dependențe identice, exporturi păstrate, exporturile noi (L_ADD), LC_UUID nou;
#   3 ERRBOX, 4 GENRES și 07, 5 USDZ (regresie, ca L1); 6 garda nu dă alarme false, simbolul e în binar.
# Preview (pasul 6 din L1) nu se mai rulează: nimic de pe ecran nu e atins.
# Rezultat: GG-ETAPA2/build/libhao-L2.dylib + GG-ETAPA2/build/L2-candidat.txt. Raport: GG-ETAPA2/rapoarte/L2-Construire-<ora>.txt.
# Linia finală: GG_L2_CONSTRUIRE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; L="$D/libhao"; U="$D/usdz"; AD="$G/GG-AIRDROP-R1"; GB="$AD/GENRES-BARE-r1"; EB="$AD/ERRBOX-XI-r1"
S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/build" "$D/l2"; OUT="$D/rapoarte/L2-Construire-$S.txt"; CP="/tmp/gg-l2-%C"; FB="$D/l2/fx-$S"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; PM="$U/r13/gg_usd_martor.cpp"; PL="$U/r13/gg_dlsym_libs.c"; CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib
PATCHES="06=$GB/06-GENRES-BARE-r1.patch=62e038eb 07=$GB/07-STUB-BINDER-QUIET-r1.patch=44704b34 08=$L/08-CXXSTR-VEC-r1.patch=14ca3a53 09=$L/09-CXX-TYPEINFO-r1.patch=d5cf2fdd 10=$L/10-USD-GUEST-r4.patch=1e4488cd 11=$L/11-SWIFT-LAYOUT-STATE-r1.patch=56a6c236 12=$L/12-OBJC-DATA-MASK-r1.patch=cedcc836 13=$L/13-DYLD-IMAGE-NOTIFY-r1.patch=4a451966 14=$L/14-OBJC-BATCH-PREPARE-r1.patch=063f1b6f 15=$L/15-DSC-TLV-TEMPLATE-r2.patch=f24f92db 16=$L/16-GUEST-DLOPEN-PLACEMENT-r2.patch=1d8d7acc 17=$EB/08-ERRBOX-XI-r1.patch=597a63fb 18=$L/18-GUEST-DLSYM-DEPENDENTS-r1.patch=e491740a 19=$L/19-DSC-A64-PAC-DECODE-r1.patch=62c550ec 20=$L/20-OBJC-SEL-BOUNDARY-r1.patch=01768c08 21=$L/21-OBJC-IMP-EMPTY-TYPES-r1.patch=f8466977 22=$L/22-HAO-PLANWORD-GUARD-r1.patch=99ebb7c5"
{
echo "GG_L2_CONSTRUIRE start $(date '+%F %T')"
echo "=== 0: intrări"
mkdir -p "$FB/in" "$FB/x86" "$FB/arm" "$FB/mc" "$FB/b" || { echo "STOP: $FB"; exit 1; }
for e in $PATCHES; do n=${e%%=*}; r=${e#*=}; f=${r%=*}; h=${r##*=}
  [ "$(shasum -a 256 "$f" 2>/dev/null | cut -c1-8)" = "$h" ] || { echo "STOP: $n ($f) lipsește sau nu are sha256 ${h}…"; exit 1; }
  cp "$f" "$FB/in/$n.patch" || { echo "STOP: copierea $n"; exit 1; }; done
echo "  17 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 22); T-GUEST-STIVA nu intră"
[ "$(shasum -a 256 "$PM" 2>/dev/null | cut -c1-8)" = 6fed174d ] || { echo "STOP: martorul r5 lipsește sau diferă"; exit 1; }
[ "$(shasum -a 256 "$PL" 2>/dev/null | cut -c1-8)" = 3bb44f68 ] || { echo "STOP: bibliotecile de test dlsym (r13/gg_dlsym_libs.c) lipsesc sau diferă"; exit 1; }
for f in "$GB/fixture/gg.swift" "$GB/fixture/c.swift" "$EB/fixture/errnil.swift"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; cp "$f" "$FB/"; done
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); RP=/Users/gg/Developer/GG-L2/t/lib
( cd "$FB" && F=(-sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc") &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-arm64-Onone &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library errnil.swift -o e-arm64-O &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o libGGGen.dylib &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I x86 -L . -lGGGen -Xlinker -rpath -Xlinker "$RP" c.swift -o c-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker "$RP" c.swift -o c-arm64 ) > "$FB/sw.log" 2>&1 \
  && echo "  fixture-uri Swift compilate pe iMac (errnil x86_64/arm64 -Onone/-O, GENRES rev. 4: libGGGen nativ x86_64, ca în ERRBOX-R1)" || { grep -m6 error "$FB/sw.log"; echo "STOP: fixture-urile nu s-au compilat"; exit 1; }
B="$FB/b"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$PM" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$PM" 2>> "$B/g.log" || { tail -6 "$B/g.log"; echo "STOP: cioturile martorului"; exit 1; }
for a in arm64 x86_64; do
  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2> "$B/g-$a.log" && codesign -f -s - "$B/martor-$a" > /dev/null 2>&1 || { tail -6 "$B/g-$a.log"; echo "STOP: martorul $a"; exit 1; }; done
for a in arm64 x86_64; do DL="$B/dl-$a"; mkdir -p "$DL"
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_B -install_name @loader_path/libggb.dylib -o "$DL/libggb.dylib" "$PL" 2>> "$B/g-dl.log" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_A -install_name @loader_path/libgga.dylib -o "$DL/libgga.dylib" "$PL" "$DL/libggb.dylib" 2>> "$B/g-dl.log" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_C -install_name @loader_path/libggc.dylib -o "$DL/libggc.dylib" "$PL" "$DL/libgga.dylib" 2>> "$B/g-dl.log" && \
  codesign -f -s - "$DL"/libgg?.dylib > /dev/null 2>&1 || { tail -6 "$B/g-dl.log"; echo "STOP: bibliotecile de test dlsym $a"; exit 1; }
  da=$(otool -L "$DL/libgga.dylib" | grep -c '@loader_path/libggb.dylib'); dc=$(otool -L "$DL/libggc.dylib" | grep -c '@loader_path/libgga.dylib'); dcb=$(otool -L "$DL/libggc.dylib" | grep -c 'libggb')
  [ "$da" = 1 ] && [ "$dc" = 1 ] && [ "$dcb" = 0 ] && [ "$(lipo -archs "$DL/libgga.dylib")" = $a ] || { echo "STOP: bibliotecile de test dlsym $a nu au forma cerută"; exit 1; }
done
echo "  martorul OpenUSD r5 compilat (arm64 oaspete, x86_64 nativ) + bibliotecile de test dlsym (libgga → libggb, libggc → libgga)"
for f in "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$B/gg-win" 2>"$B/g-win.log" && codesign -f -s - "$B/gg-win" >/dev/null 2>&1 || { tail -4 "$B/g-win.log"; echo "STOP: gg-win"; exit 1; }
cp "$CUB" "$B/gg-cub.usdz" || { echo "STOP: cubul"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=90m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L2"; mkdir -p "${HOME:?}/Developer/GG-L2/in/fx"' && \
"${SCP[@]}" "$FB/in/"*.patch "$TARGET:Developer/GG-L2/in/" && \
"${SCP[@]}" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O" "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64" "$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-L2/in/fx/" && \
"${SCP[@]}" -r "$B/dl-arm64" "$B/dl-x86_64" "$B/gg-win" "$B/gg-cub.usdz" "$TARGET:Developer/GG-L2/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 5400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-L2"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; HL=/usr/lib/hao; KP="$M/keep"
PB=/System/Applications/Preview.app/Contents/MacOS/Preview; DR="$HOME/Library/Logs/DiagnosticReports"
# un binar semnat se înlocuiește doar ca fișier NOU (inode nou): copiat peste un fișier deja încărcat, nucleul păstrează semnătura veche (R15)
nou(){ rm -f "$2.nou" && cp "$1" "$2.nou" && mv -f "$2.nou" "$2"; }
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "  INFO  $*"; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
fin(){ pkill -f "$M/t/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in"
  echo; echo "REZULTAT L2: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "GG_L2_VERDICT=$([ $FAIL = 0 ] && [ $PASS -gt 0 ] && echo PASS || echo FAIL)"; echo GG_L2_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
L0=$(shasum -a 256 "$HL/libhao.dylib" | cut -d' ' -f1)
[ "$L0" = fbafeff519f3d2ef6b3f75645bdc040cfd09e90d48cfe76d37760953f739d603 ] && ok "instalat = libhao L1 fbafeff5 (referința exporturilor)" || stop "libhao instalat ${L0:0:16} nu e L1 fbafeff5"
echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18 + 19 + 20 + 21"
mkdir -p "$M/arbore" "$PV" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "baza = R3 full c8fca352" || stop "digestul bazei R3 diferă"
for n in 06 07 08 09 10 11 12 13 14 15 16 17; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }; done
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch a lăsat .rej/.orig"
[ "$(dig)" = 6db41e1f923271cda663f1f3734eb77c32c2dcdeab9e1bea4d3f4dbbe53b736a ] && ok "arborele L1 = digestul verificat offline 6db41e1f (12 patch-uri, fără fuzz)" || stop "digestul arborelui L1 diferă de cel verificat offline"
[ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 34d9e99f ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = c70d9469 ] && [ "$(shasum -a 256 src/swiftvalue/Recipe.c | cut -c1-8)" = f9f5b2e1 ] && ok "runtime.c 34d9e99f (= D din R12 − T), dsc.c c70d9469 (= D), Recipe.c f9f5b2e1 (+ 17)" || stop "sha-urile fișierelor diferă"
for n in 18 19 20 21; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }
  [ $n = 18 ] && { [ "$(dig | cut -c1-8)" = e333f4da ] && ok "+ 18 = e333f4da (arborele C din R15, E din R13)" || stop "digestul după 18 diferă"; }; done
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = c3c11435 ] && ok "arborele final = c3c11435 (= F din R15)" || stop "digestul final diferă de c3c11435"
[ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = 5d667f51 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 4fd9b169 ] && [ "$(shasum -a 256 src/objc.c | cut -c1-8)" = 13226a71 ] && [ "$(shasum -a 256 src/abi.c | cut -c1-8)" = 478bbea8 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = c4cfeab0 ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = da9bf45f ] \
  && ok "dsc.c 5d667f51, runtime.c 4fd9b169, objc.c 13226a71, abi.c 478bbea8, bridge.c c4cfeab0, runtime.h da9bf45f (verificate în container și VM)" || stop "sha-urile fișierelor finale diferă"
patch -p1 --fuzz=0 --dry-run < "$M/in/22.patch" > "$M/p-22.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/22.patch" >> "$M/p-22.log" 2>&1 || { cat "$M/p-22.log"; stop "22 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 22 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 63830ec8 ] && ok "+ 22 PLANWORD-GUARD = 63830ec8 (verificat în VM)" || stop "digestul după 22 diferă de 63830ec8"
[ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = 11620fd6 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = fdc5a30c ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = 92777009 ] \
  && ok "bridge.c 11620fd6, runtime.c fdc5a30c, runtime.h 92777009" || stop "sha-urile fișierelor după 22 diferă"
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao L2" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-L1.log" 2>&1 || { grep -E 'error' "$M/make-L1.log" | head -8; stop "libhao L2 nu se compilează"; }
nw=$(grep -c -E '\.c:[0-9]+:[0-9]+: warning' "$M/make-L1.log"); [ "$nw" = 0 ] && ok "compilare fără avertismente" || inf "avertismente la compilare: $nw ($(grep -m2 -E '\.c:[0-9]+:[0-9]+: warning' "$M/make-L1.log" | cut -c1-120 | tr '\n' ' '))"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
cp build/libhao.dylib "$M/libhao-L2.dylib" || stop "copierea L2"
echo "=== 2: față de libhao L1 instalat fbafeff5"
N="$M/libhao-L2.dylib"; SN=$(shasum -a 256 "$N" | cut -d' ' -f1); UN=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "  candidat L2: sha256 $SN, $(stat -f %z "$N") B, UUID $UN"
[ -n "$UN" ] && [ "$UN" != E1F74400-F2CF-3577-A396-C5C3E499BB8E ] && ok "LC_UUID nou (cache-urile AOT ale L1 devin învechite și se refac)" || ko "LC_UUID lipsă sau egal cu L1"
d0=$(otool -L "$HL/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice cu L1" || ko "dependențe diferite: [$d1] față de [$d0]"
nm -gU "$HL/libhao.dylib" | awk '{print $3}' | sort > "$M/ex0.txt"; nm -gU "$N" | awk '{print $3}' | sort > "$M/ex1.txt"
rem=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' '); add=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' ')
[ -z "${rem// /}" ] && ok "toate cele $(wc -l < "$M/ex0.txt" | tr -d ' ') exporturi ale L1 păstrate" || ko "exporturi pierdute: $rem"
echo "  exporturi NOI (L_ADD pentru tranzacție): ${add:-niciunul}"
{ echo "GG_L2_LIBHAO_SHA256=$SN"; echo "GG_L2_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_L2_LIBHAO_UUID=$UN"; echo "GG_L2_L_ADD=$(printf '%s' "$add" | sed 's/ *$//')"
  echo "GG_L2_TREE=L1 c3c11435 + 22 99ebb7c5 = 63830ec8; L1 = R3 c8fca352 + 06 62e038eb + 07 44704b34 + 08 14ca3a53 + 09 d5cf2fdd + 10 1e4488cd + 11 56a6c236 + 12 cedcc836 + 13 4a451966 + 14 063f1b6f + 15 f24f92db + 16r2 1d8d7acc + 17 597a63fb = 6db41e1f (fără T) + 18 e491740a = e333f4da + 19 62c550ec + 20 01768c08 + 21 f8466977 = c3c11435"; } > "$M/L2-candidat.txt"
echo "=== mediul privat = oglinda /usr/lib/hao instalat, doar libhao.dylib = L2"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
nou "$N" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -d' ' -f1)" = "$SN" ] || stop "libhao L2 în priv"
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (fără libhao.dylib)" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"; H="$M/hao-r"
rm -rf "$W"; mkdir -p "$W/lib" && cd "$W" || stop "nu pot crea $W"; touch .start
cp "$M/in/fx/"* . && mv libGGGen.dylib lib/ && codesign -s - -f lib/libGGGen.dylib c-x86_64 c-arm64 e-x86_64 e-arm64-Onone e-arm64-O martor-arm64 martor-x86_64 >/dev/null 2>&1 && chmod +x martor-arm64 martor-x86_64 && cp -Rp "$M/in/dl-arm64" "$M/in/dl-x86_64" "$W/" || stop "fixture"
T3=$(date "+%Y-%m-%d %H:%M:%S")
echo "=== 3: ERRBOX (AirDrop): (any Error)?? făcut de cod generic nativ, față de oracolul nativ x86_64"
er(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./e-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-Onone");; candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-O");;
    interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/e-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aote" "$H" -- "$W/e-arm64-O");; esac
  t 180 "${cmd[@]}" "$@" < /dev/null > e-$w-$k.raw 2>&1; echo $? > e-$w-$k.rc; grep '^REZ' e-$w-$k.raw > e-$w-$k.txt; }
est(){ local r; r=$(cat e-$1-$2.rc); if [ "$r" = 0 ] && cmp -s e-oracol-$2.txt e-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 e-$1-$2.txt | cut -c5-90)"; fi; }
er oracol m; grep -q 'REZ gata viu=.* SFARSIT' e-oracol-m.txt || stop "oracolul nativ errnil nu s-a încheiat curat"
grep -q 'INF raw next(): first=0 end=2' e-oracol-m.raw && ok "nativ x86_64: next() la sfârșit scrie nil-ul exterior 2" || inf "nativ raw: $(grep 'INF raw' e-oracol-m.raw)"
for m in cand candO interp; do er $m m; [ "$(est $m m)" = "=" ] && ok "errnil $m = nativ ($(grep -c . e-oracol-m.txt) linii REZ)" || { ko "errnil $m: $(est $m m)"; diff e-oracol-m.txt e-$m-m.txt | head -6 | sed 's/^/    /'; }; done
grep -q 'INF raw next(): first=0 end=1' e-cand-m.raw && ok "candidat: nil-ul exterior ajunge la codul arm64 ca 1" || ko "candidat raw: $(grep 'INF raw' e-cand-m.raw)"
mkdir -m 700 aote; lung 900 "AOT privat errnil" "$H" --aot --cache "$W/aote" "$W/e-arm64-O" > aote.log 2>&1; na=$(find aote -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then er aot m; [ "$(est aot m)" = "=" ] && ok "errnil AOT privat ($na fișiere) = nativ" || ko "errnil AOT privat: $(est aot m)"; else inf "AOT privat errnil fără cache: $(tail -1 aote.log | cut -c1-120)"; fi
echo "=== 4: GENRES rev. 4 și 07"
F="$W/c-arm64"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
run(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./c-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; aot) cmd=(env HAO_CACHE="$W/aot" "$H" -- "$F");; esac
  t 600 "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; echo $? > o-$w-$k.rc; grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ local r; r=$(cat o-$1-$2.rc); if [ "$r" = 0 ] && cmp -s o-oracol-$2.txt o-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 o-$1-$2.txt | cut -c5-70)"; fi; }
run oracol all $ALL; run oracol dall d $DEC
grep -q 'REZ gata viu=0 SFARSIT' o-oracol-all.txt || stop "oracolul nativ GENRES nu s-a încheiat curat"
for m in "cand all" "cand dall" "interp all"; do set -- $m; a=($ALL); [ $2 = dall ] && a=(d $DEC); run $1 $2 "${a[@]}"
  [ "$(st $1 $2)" = "=" ] && ok "GENRES $1/$2 = nativ ($(grep -c . o-oracol-$2.txt) linii)" || ko "GENRES $1/$2: $(st $1 $2)"; done
mkdir -m 700 aot; lung 900 "AOT privat GENRES" "$H" --aot --cache "$W/aot" "$F" > aot.log 2>&1; na=$(find aot -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then run aot all $ALL; [ "$(st aot all)" = "=" ] && ok "GENRES AOT privat ($na fișiere) = nativ" || ko "GENRES AOT privat: $(st aot all)"; else inf "GENRES AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi
printf '#include <stdio.h>\nextern void gg_absent_fn(void);\nint main(int c, char **v){ if (c > 5) gg_absent_fn(); puts("GG-C-OK"); return 0; }\n' > sb.c
printf '#include <stdio.h>\nint main(void){ puts("GG-C-OK"); return 0; }\n' > sl.c
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains sl.c -o sl-arm < /dev/null > cc1.log 2>&1
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains -Wl,-U,_gg_absent_fn sb.c -o sb-arm < /dev/null > cc2.log 2>&1
codesign -s - -f sl-arm sb-arm 2>/dev/null
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" < /dev/null > sl.out 2> sl.err; echo $? > sl.rc
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sb-arm" < /dev/null > sb.out 2> sb.err
[ "$(cat sl.out)" = GG-C-OK ] && [ "$(cat sl.rc)" = 0 ] && ! grep -q 'dyld_stub_binder' sl.err && ok "07: fără linia dyld_stub_binder, programul rulează" || ko "07: rc $(cat sl.rc), stderr: $(head -2 sl.err | tr '\n' ' ' | cut -c1-160)"
grep -q 'unresolved import gg_absent_fn' sb.err && [ "$(cat sb.out)" = GG-C-OK ] && ok "07: un import cu adevărat lipsă e în continuare raportat" || inf "07 import lipsă: [$(head -1 sb.err | cut -c1-100)]"
echo "=== 5: USDZ: martorul r4, testele alias și dlopen (ca D din R12)"
for tst in alias dlopen; do
  t 180 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/martor-arm64" $tst < /dev/null > m-$tst.out 2> m-$tst.err; rc=$?
  r=$(grep -m1 -o '^GG_M END .*' m-$tst.out | awk '{print $4}'); dup=$(grep -c 'USD world: NATIVE copy of' m-$tst.err)
  grep -E '^GG_M (alias rezumat|dlopen copia|dlopen modul)' m-$tst.out | cut -c1-200 | sed 's/^/    /'
  [ "$r" = PASS ] && [ "$dup" = 0 ] && ok "martor $tst: PASS, 0 copii native după decizie ($(sig $rc))" || ko "martor $tst: ${r:-fără rezultat} ($(sig $rc)), copii native $dup"; done
[ "$(grep -c 'aceeași copie: da' m-alias.out)" -ge 6 ] && [ "$(grep -c 'aceeași copie: NU' m-alias.out)" = 0 ] && ok "alias: aceeași copie pe toate cele 6 căi (ModelIO, SceneKit, CoreUSDEdit × forma scurtă, Versions/Current)" || ko "alias: $(grep -c 'aceeași copie: da' m-alias.out) da / $(grep -c 'aceeași copie: NU' m-alias.out) NU"
for tst in dlsym-dep dlsym-real; do x=""; xn=""; [ $tst = dlsym-dep ] && { x="$W/dl-arm64"; xn="$W/dl-x86_64"; }
  t 120 "$W/martor-x86_64" $tst ${xn:+"$xn"} < /dev/null > n-$tst.out 2> n-$tst.err; rn=$(grep -m1 -o '^GG_M END .*' n-$tst.out | awk '{print $4}')
  t 180 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/martor-arm64" $tst ${x:+"$x"} < /dev/null > m-$tst.out 2> m-$tst.err; rc=$?
  r=$(grep -m1 -o '^GG_M END .*' m-$tst.out | awk '{print $4}')
  grep -E '^GG_M (dlsym|dep|real)' m-$tst.out | head -4 | cut -c1-200 | sed 's/^/    /'
  [ "$r" = PASS ] && [ "$rn" = PASS ] && ok "martor $tst: PASS ca nativul ($(sig $rc); patch-ul 18)" || ko "martor $tst: oaspete ${r:-fără rezultat} ($(sig $rc)), nativ ${rn:-fără rezultat}"; done
echo "=== 6: garda nu dă alarme false în probele de mai sus (jurnalul unificat, de la pornirea pasului 3)"
nf=$(log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD site="' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c 'GG_HAO_PLANWORD site=')   # r2: fără linia comenzii log
[ "$nf" = 0 ] && ok "GG_HAO_PLANWORD: 0 alarme în probele ERRBOX, GENRES, 07 și USDZ" || { ko "GG_HAO_PLANWORD: $nf alarme în probe"; log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD site="' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep 'GG_HAO_PLANWORD site=' | head -4 | cut -c1-230 | sed 's/^/    /'; }
nm -gU "$N" | grep -q ' _hao_pw_hit$' && ok "garda e în binar (_hao_pw_hit)" || ko "_hao_pw_hit lipsește din binar"
cp "$M/L2-candidat.txt" "$M/L2-candidat.keep" 2>/dev/null
fin
REMOTE
LB="$D/build/libhao-L2.dylib"
if "${SCP[@]}" "$TARGET:Developer/GG-L2/libhao-L2.dylib" "$LB" 2>/dev/null && "${SCP[@]}" "$TARGET:Developer/GG-L2/L2-candidat.txt" "$D/build/L2-candidat.txt" 2>/dev/null; then
  echo "libhao L2 pe iMac: $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1) (+ build/L2-candidat.txt)"
  "${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L2"; [ -e "$HOME/Developer/GG-L2" ] && echo "ATENȚIE: a rămas GG-L2" || echo "ZERO LEFTOVERS pe MacBook"'
else echo "INFO libhao L2 nu a venit pe iMac; rămâne pe MacBook în ~/Developer/GG-L2"; fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
rm -rf "$FB"
echo "GG_L2_CONSTRUIRE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
V=$(grep -m1 -o 'GG_L2_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2)
echo; echo "Raport: $OUT"; echo "GG_L2_CONSTRUIRE=${V:-FAIL}"
