#!/bin/bash
# GG-RECON-R30 — identitatea K1 combinată cu upstream f3abab48 + TEST PRIVAT al perechii noi (libhao 680bbd02 + identitate) pe MacBook.
# Pe MacBook, FĂRĂ instalare (scrie doar în ~/Developer/GG-RECON-R1/{identity,private,test} și /tmp/gg-r30):
# (0) așteaptă să se termine testele Toolchain (swift-build, xcodebuild, GG-BUILD...), dacă rulează;
# (1) compilează libhao_identity: process_identity.c + oslog.c upstream, native_bundle_identity.gg.c = K1 + upstream (îmbinare fără conflicte);
# (2) verifică: exporturile K1 instalate sunt toate prezente, funcțiile noi upstream există, aceleași dependențe, marcajele Kepler/arhivă prezente;
# (3) test privat: hao-stub legat de directorul privat (libhao nou + identitate nouă), xcrun tradus privat (reparația noastră), programe ARM C/ObjC/Swift
#     traduse privat, comparate cu aceleași programe rulate prin HAO-ul instalat. HAO instalat nu se atinge (se verifică hash-ul înainte/după).
set -u
D="${GG_R30_DIR:-$HOME/Desktop/Golden/GG-SWIFT-CC-R5}"
TARGET="${1:-OWNER@<IP-LAN>}"
OUT="$D/Raport-R30-$(date +%Y%m%d-%H%M%S).txt"; BO="$D/GG-RECON-R1/build-out"; mkdir -p "$BO"
K="$HOME/Desktop/Golden/GG-METAL-KEPLER-R1-Candidat/source"; IDS="$D/GG-RECON-R1/identity/native_bundle_identity.gg.c"
IDS_SHA=b71492d75d6e997697e966a85fba473e91ebdc60a8cf579a23cf6bc7d00de323
CP="/tmp/gg-r30-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=90m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin:/opt/local/bin:$PATH
X="$HOME/Developer/GoldenGate-XCRUN-R1"; W="$HOME/Developer/GG-RECON-R1"; S="$W/source"; I="$HOME/Developer/GG-MENUBAR-R1-in/r30"; T=/tmp/gg-r30
rm -rf "$T"; mkdir -p "$T/bin"; R="$T/report.txt"; exec >"$R" 2>&1
ok=0; bad=0
st(){ if [ "$2" -eq 0 ]; then echo "PASS  $1"; ok=$((ok+1)); else echo "FAIL  $1 (rc=$2)"; bad=$((bad+1)); fi; }
for k in $(seq 1 240); do pgrep -qx swift-build || pgrep -qx swift-package || pgrep -qx xcodebuild || pgrep -qf GG-BUILD- || break; [ $k = 1 ] && echo "aștept testele Toolchain ($(date +%T))..."; sleep 30; done
echo "start $(date +%T)  uptime: $(uptime | sed 's/.*up/up/')"
H0=$(shasum -a 256 /usr/lib/hao/libhao.dylib /usr/lib/hao/libhao_identity.dylib /usr/libexec/hao | cut -c1-16 | tr '\n' ' '); echo "HAO instalat înainte: $H0"
[ -f "$S/build/libhao.dylib" ] || { echo "STOP: lipsește candidatul R29 ($S/build)"; echo GG_R30_REMOTE_END; exit 0; }
if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
echo; echo "=== 1. libhao_identity K1 + upstream"
ID="$W/identity"; rm -rf "$ID"; mkdir -p "$ID/o"
cp "$S/src/process_identity.c" "$S/src/oslog.c" "$ID/"; cp "$I/native_bundle_identity.gg.c" "$I"/*.h "$ID/"
F=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$S/include" -I "$ID")
for f in process_identity oslog native_bundle_identity.gg; do $CC "${F[@]}" -c "$ID/$f.c" -o "$ID/o/$f.o" 2>"$ID/o/$f.log"; r=$?; st "compilare $f (avertismente $(grep -c 'warning:' "$ID/o/$f.log"))" $r; [ $r = 0 ] || tail -12 "$ID/o/$f.log" | cut -c1-200; done
$CC "${F[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache "$ID/o/process_identity.o" "$ID/o/oslog.o" "$ID/o/native_bundle_identity.gg.o" -lobjc -Wl,-U,_hao_cli_routed_start_version -o "$ID/libhao_identity.dylib" 2>"$ID/o/link.log"; r=$?; st "legare libhao_identity" $r; [ $r = 0 ] || tail -12 "$ID/o/link.log"
codesign -s - -f "$ID/libhao_identity.dylib" >/dev/null 2>&1; codesign --verify --strict "$ID/libhao_identity.dylib" >/dev/null 2>&1; st "semnătură ad-hoc" $?
N="$ID/libhao_identity.dylib"; O=/usr/lib/hao/libhao_identity.dylib
echo "identitate nouă: $(shasum -a 256 "$N" | cut -c1-64) $(stat -f %z "$N") B"
echo; echo "=== 2. verificări identitate"
nm -gU "$O" | awk '{print $NF}' | sort -u > "$T/eo"; nm -gU "$N" | awk '{print $NF}' | sort -u > "$T/en"
miss=$(comm -23 "$T/eo" "$T/en" | tr '\n' ' '); echo "exporturi: K1 instalat $(wc -l < "$T/eo" | tr -d ' '), nou $(wc -l < "$T/en" | tr -d ' '); noi: $(comm -13 "$T/eo" "$T/en" | tr '\n' ' ')"
[ -z "$miss" ]; st "toate exporturile K1 prezente${miss:+ (lipsă: $miss)}" $?
for s in _hao_identity_routed_start _hao_identity_method_epoch _hao_identity_methods_changed _hao_identity_set_bundle_principal; do grep -qx "$s" "$T/en"; st "upstream $s" $?; done
otool -L "$O" | tail -n +2 | awk '{print $1}' > "$T/do"; otool -L "$N" | tail -n +2 | awk '{print $1}' > "$T/dn"; diff -q "$T/do" "$T/dn" >/dev/null; st "aceleași dependențe ca K1 ($(tr '\n' ' ' < "$T/dn"))" $?
mk(){ strings -a "$1" | grep -E 'GG_E_KEPLER|GG_E_R2_ARCHIVE ADMISSION|libGGKeplerFramebuffer' | sort -u | tr '\n' '|'; }
[ "$(mk "$O")" = "$(mk "$N")" ] && [ -n "$(mk "$N")" ]; st "marcaje Kepler/arhivă identice cu K1 ($(mk "$N" | cut -c1-120))" $?
echo; echo "=== 3. test privat (libhao 680bbd02 + identitatea nouă; HAO instalat neatins)"
P="$W/private"; rm -rf "$P"; mkdir -p "$P"; cp "$S/build/libhao.dylib" "$N" "$P/"; mkdir -p "$P/front"; cp "$S/build/front/stub.o" "$P/front/stub.o"
( cd "$S" && rm -f build/hao-stub && /Library/Developer/CommandLineTools/usr/bin/make CC="$CC" B=build HAO_LIBDIR="$P" build/hao-stub ) > "$T/stub.log" 2>&1; st "hao-stub privat (rpath $P)" $?
cp "$S/build/hao-stub" "$P/hao-stub"; otool -l "$P/hao-stub" | grep -A2 LC_RPATH | grep path | sed 's/^/  rpath: /'
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld
TT="$W/test"; rm -rf "$TT"; mkdir -p "$TT/prog" "$TT/w"; cd "$TT/w"
emb(){ ( cd "$S" && $PY tools/hao-embed --stub "$P/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$TT/prog/$1" "$2" ) > "$T/emb-$1.log" 2>&1; [ -x "$TT/prog/$1" ] || { tail -4 "$T/emb-$1.log" | cut -c1-220 | sed 's/^/  emb: /'; false; }; }
cmpout(){ # nume  comandă-instalat  comandă-privat
  a=$(eval "$2" 2>&1); ra=$?; b=$(eval "$3" 2>&1); rb=$?
  echo "  instalat rc=$ra: $(echo "$a" | head -2 | tr '\n' ' ' | cut -c1-110)"; echo "  privat   rc=$rb: $(echo "$b" | head -2 | tr '\n' ' ' | cut -c1-110)"
  [ $rb = 0 ] && [ "$a" = "$b" ]; st "$1 (privat = instalat)" $?; }
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c
printf '#import <Foundation/Foundation.h>\nint main(void){@autoreleasepool{printf("GG-OBJC %%s %%lu\\n",[[[NSProcessInfo processInfo] processName] UTF8String],(unsigned long)[[NSArray arrayWithObjects:@1,@2,@3,nil] count]);}return 0;}\n' > o.m
printf 'import Foundation\nlet a = [3,1,2].sorted()\nlet d: [String:Int?] = ["x": nil, "y": 2]\nprint("GG-SWIFT", a, d["x"] as Any, d["y"]! as Any, ProcessInfo.processInfo.processName)\n' > s.swift
/usr/bin/clang -arch arm64 -isysroot "$SDK" c.c -o c-arm 2>&1 | head -3; /usr/bin/clang -arch arm64 -isysroot "$SDK" -fobjc-arc -framework Foundation o.m -o o-arm 2>&1 | head -3
/usr/bin/swiftc -target arm64-apple-macos27.0 -sdk "$SDK" s.swift -o s-arm 2>&1 | head -3
for p in c o s; do [ -x ./$p-arm ] && { emb $p "$TT/w/$p-arm"; st "hao-embed $p privat" $?; }; done
cmpout "C" "./c-arm" "$TT/prog/c"
# numele procesului diferă legitim: rutat prin HaoExec (instalat) = „hao” (argv0 pierdut, reparat upstream f3abab48); stub încorporat = numele programului
cmpout "ObjC/Foundation" "./o-arm | awk '{\$2=\"X\"}1'" "$TT/prog/o | awk '{\$2=\"X\"}1'"
[ "$("$TT/prog/o" 2>/dev/null | awk '{print $2}')" = o ]; st "ObjC processName privat = numele programului (o)" $?
cmpout "Swift/Foundation (Optional nil)" "./s-arm | awk '{\$NF=\"X\"}1'" "$TT/prog/s | awk '{\$NF=\"X\"}1'"
[ "$("$TT/prog/s" 2>/dev/null | awk '{print $NF}')" = s ]; st "Swift processName privat = numele programului (s)" $?
echo; echo "--- xcrun privat tradus (reparația GG-XCRUN-R1 pe runtime-ul nou)"
emb xcrun /usr/bin/xcrun; st "hao-embed xcrun privat" $?
XR="$TT/prog/xcrun"
if [ -x "$XR" ]; then
  for a in "--version" "--find clang" "--sdk macosx --show-sdk-path" "--sdk macosx --show-sdk-version"; do o=$($XR $a 2>&1); r=$?; echo "  xcrun $a -> $(echo "$o" | head -1 | cut -c1-100)"; st "xcrun $a" $r; done
  printf '#include <stdio.h>\nint main(void){puts("GG-OK");return 0;}\n' > h.c
  for ar in x86_64 arm64; do $XR clang -arch $ar h.c -o h-$ar > "$T/cl-$ar.log" 2>&1; r=$?; st "xcrun clang -arch $ar" $r; [ $r = 0 ] && { [ "$(./h-$ar 2>&1)" = GG-OK ]; st "rulează h-$ar" $?; }; done
fi
H1=$(shasum -a 256 /usr/lib/hao/libhao.dylib /usr/lib/hao/libhao_identity.dylib /usr/libexec/hao | cut -c1-16 | tr '\n' ' ')
[ "$H0" = "$H1" ]; st "HAO instalat neschimbat ($H1)" $?
echo; echo "REZULTAT R30: PASS=$ok FAIL=$bad   (sfârșit $(date +%T))"
echo GG_R30_REMOTE_END
EOF
{
echo "GG_R30 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IDS" | cut -c1-64)" = "$IDS_SHA" ] || { echo "STOP: sursa identității nu are hash-ul așteptat"; exit 1; }
"${SSH[@]}" 'mkdir -p "$HOME/Developer/GG-MENUBAR-R1-in/r30"' 2>&1
scp -q -o ControlPath="$CP" "$IDS" "$K/archive_guard.h" "$K/archive_policy.h" "$K/signature.h" "$K/gg_archive_activation.h" "$K/gg_cache_provider.h" "$K/gg_kepler_activation.h" "$TARGET:Developer/GG-MENUBAR-R1-in/r30/" 2>&1
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-MENUBAR-R1-in/r30.sh"; nohup bash "$HOME/Developer/GG-MENUBAR-R1-in/r30.sh" >/dev/null 2>&1 & echo "pornit (pid $!)"' 2>&1
echo "Așteaptă testele Toolchain, apoi compilează identitatea și testează privat pe MacBook (cca. 10-15 min). Rulează în fundal..."
for i in $(seq 1 900); do sleep 20; "${SSH[@]}" 'grep -q GG_R30_REMOTE_END /tmp/gg-r30/report.txt 2>/dev/null' 2>/dev/null && break; printf '.'; done; echo
"${SSH[@]}" 'cat /tmp/gg-r30/report.txt' 2>&1
scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-RECON-R1/identity/libhao_identity.dylib" "$BO/libhao_identity-k1u.dylib" 2>/dev/null && echo "copiat build-out/libhao_identity-k1u.dylib"
"${SSH[@]}" 'rm -rf /tmp/gg-r30' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R30_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
