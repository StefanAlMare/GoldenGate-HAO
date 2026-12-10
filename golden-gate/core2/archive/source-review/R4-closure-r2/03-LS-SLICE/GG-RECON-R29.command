#!/bin/bash
# GG-RECON-R29 — candidatul HAO reconciliat: upstream lythka/hao-runtime f3abab48 + doar cele 2 reparații Golden Gate care lipsesc upstream
# (GG-XCRUN-R1: intrarea tipizată xcrun_main; trap dyld_get_image_versions v2). Pe MacBook, FĂRĂ instalare:
# (0) așteaptă să se termine proba SwiftPM și R28, dacă rulează; (1) compilează tot (libhao, hao, hao-stub, stub.o, libhao_identity, libhao_swift_compat, codeid; -j2);
# (2) compară fiecare produs cu ce e instalat acum în /usr/lib/hao și /usr/libexec (hash, dependențe, simboluri importate din libhao);
# (3) teste de gazdă: svdeep + svbigrule (verdicte identice cu b480a208) și svepoch (memorarea upstream). Scrie doar în ~/Developer/GG-RECON-R1 și /tmp/gg-r29.
set -u
D="${GG_R29_DIR:-$HOME/Desktop/Golden/GG-SWIFT-CC-R5}"
TARGET="${1:-OWNER@<IP-LAN>}"
OUT="$D/Raport-R29-$(date +%Y%m%d-%H%M%S).txt"; BO="$D/GG-RECON-R1/build-out"; mkdir -p "$BO"
TGZ="$D/GG-RECON-R1/hao-runtime-f3abab48-gg-r1.tar.gz"; TGZ_SHA=1a30fadb4fcb62af8cd821906fd3205b4539a028a85821de19b2ffb26b9806f2
CP="/tmp/gg-r29-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=90m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin:/opt/local/bin:$PATH
X="$HOME/Developer/GoldenGate-XCRUN-R1"; W="$HOME/Developer/GG-RECON-R1"; M="$HOME/Developer/GG-MENUBAR-R1"; I="$HOME/Developer/GG-MENUBAR-R1-in"; T=/tmp/gg-r29
rm -rf "$T"; mkdir -p "$T/bin"; R="$T/report.txt"; exec >"$R" 2>&1
printf '#!/bin/sh\nshift 3\nexec "$@"\n' > "$T/bin/timeout"; chmod +x "$T/bin/timeout"
for k in $(seq 1 280); do pgrep -qx swift-build || pgrep -qx swift-package || pgrep -qx xcodebuild || pgrep -qf GG-BUILD-SwiftPM || pgrep -qf GG-MENUBAR-R1-in/r28.sh || break; [ $k = 1 ] && echo "aștept proba SwiftPM și R28 ($(date +%T))..."; sleep 30; done
echo "uptime: $(uptime | sed 's/.*up/up/')  start $(date +%T)"
echo "sursa: $(shasum -a 256 "$I/hao-runtime-f3abab48-gg-r1.tar.gz" | cut -c1-64)"
rm -rf "$W/source"; mkdir -p "$W"; tar xzf "$I/hao-runtime-f3abab48-gg-r1.tar.gz" -C "$W" || { echo "DEZARHIVARE EȘUATĂ"; echo GG_R29_REMOTE_END; exit 0; }
cd "$W/source"; echo "marcaje GG: xcrun=$(grep -c GG-XCRUN-R1 src/runtime.c) versions=$(grep -c GG-XCRUN-R1-versions-v2 src/interpose.c) memo_upstream=$(grep -c by_type_gen src/swiftvalue/Facts.c)"
if [ -x "$X/toolchain/clang" ] && [ -x "$X/bin/ar" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
MK=/Library/Developer/CommandLineTools/usr/bin/make; [ -x "$MK" ] || MK=make
echo "=== compilare completă ($(date +%T), CC=$CC)"
$MK -k -j2 CC="$CC" B=build all build/libhao_identity.dylib > "$W/build.log" 2>&1; echo "make rc=$? ($(date +%T))"
echo "avertismente: $(grep -a -c 'warning:' "$W/build.log")  erori: $(grep -a -c 'error:' "$W/build.log")"; grep -a -m8 -B1 -A3 'error:' "$W/build.log" | cut -c1-220
echo; echo "=== produse vs instalat"
cmpf(){ n=$1; b=$2; i=$3; if [ -f "$b" ]; then bs=$(shasum -a 256 "$b" | cut -c1-12); else bs=LIPSĂ; fi; if [ -f "$i" ]; then is=$(shasum -a 256 "$i" | cut -c1-12); else is=LIPSĂ; fi; echo "$n: nou=$bs instalat=$is $([ -f "$b" ] && stat -f %z "$b")B"; }
cmpf libhao.dylib build/libhao.dylib /usr/lib/hao/libhao.dylib
cmpf libhao_identity.dylib build/libhao_identity.dylib /usr/lib/hao/libhao_identity.dylib
cmpf libhao_swift_compat.dylib build/libhao_swift_compat.dylib /usr/lib/hao/libhao_swift_compat.dylib
cmpf hao build/hao /usr/libexec/hao
cmpf hao-stub build/hao-stub /usr/lib/hao/hao-stub
ls -la /usr/lib/hao /usr/libexec/hao* 2>&1 | head -30
echo "--- dependențe (otool -L)"
for f in build/libhao.dylib build/libhao_identity.dylib build/hao build/hao-stub /usr/lib/hao/libGGMetalABIIngress.dylib /usr/libexec/hao; do [ -f "$f" ] && { echo "# $f"; otool -L "$f" | tail -n +2 | sed 's/ (compat.*//' | head -12; }; done
echo "--- simboluri libhao cerute de componente instalate, absente în libhao nou"
nm -gU build/libhao.dylib 2>/dev/null | awk '{print $NF}' | sort -u > "$T/exp-new.txt"
for f in /usr/lib/hao/libGGMetalABIIngress.dylib /usr/lib/hao/libhao_identity.dylib /usr/libexec/hao build/hao build/hao-stub; do [ -f "$f" ] || continue
  nm -u "$f" 2>/dev/null | awk '{print $NF}' | grep -E '^_hao|^_HAO' | sort -u > "$T/need.txt"; miss=$(comm -23 "$T/need.txt" "$T/exp-new.txt" | head -12 | tr '\n' ' ')
  echo "$f: cere $(wc -l < "$T/need.txt") simboluri _hao*; lipsă în libhao nou: ${miss:-niciunul}"; done
nm -gU /usr/lib/hao/libhao.dylib 2>/dev/null | awk '{print $NF}' | sort -u > "$T/exp-old.txt"
echo "exporturi libhao: instalat $(wc -l < "$T/exp-old.txt"), nou $(wc -l < "$T/exp-new.txt"), dispărute: $(comm -23 "$T/exp-old.txt" "$T/exp-new.txt" | wc -l | tr -d ' ') ($(comm -23 "$T/exp-old.txt" "$T/exp-new.txt" | head -8 | tr '\n' ' '))"
export PATH="$T/bin:$PATH"
if [ -f build/libhao.dylib ]; then
echo; echo "=== svdeep / svbigrule: verdicte identice cu b480a208?"
for t in svdeep svbigrule; do
  ( cd "$M/base" && OUT="$T/base-$t" LIB="$M/base/build" N=500 sh "tests/host/$t.sh" ) > "$T/base-$t.txt" 2>&1
  ( cd "$W/source" && OUT="$T/recon-$t" LIB="$W/source/build" N=500 sh "tests/host/$t.sh" ) > "$T/recon-$t.txt" 2>&1
  echo "base $t: $(tail -1 "$T/base-$t.txt") | recon $t: $(tail -1 "$T/recon-$t.txt")"
  sed -E 's/first.*//;s/[0-9.]+ us//g' "$T/base-$t.txt" > "$T/b.txt"; sed -E 's/first.*//;s/[0-9.]+ us//g' "$T/recon-$t.txt" > "$T/p.txt"
  diff -q "$T/b.txt" "$T/p.txt" >/dev/null && echo "$t: verdicte IDENTICE" || { echo "$t: DIFERĂ"; diff "$T/b.txt" "$T/p.txt" | head -8; }
done
echo "cost repetat svdeep (µs): base | recon"; paste -d'|' <(grep -a '^depth' "$T/base-svdeep.txt" | sed -E 's/.*repeat//') <(grep -a '^depth' "$T/recon-svdeep.txt" | sed -E 's/depth ([0-9]+).*repeat/\1:/')
echo; echo "=== svepoch (memorare + invalidare)"
xcrun swiftc -O -target x86_64-apple-macos27.0 -o "$T/svepoch" "$I/svepoch.swift" 2>&1 | head -5; codesign -s - -f "$T/svepoch" 2>/dev/null
for v in "$M/base/build/libhao.dylib" "$W/source/build/libhao.dylib"; do echo "--- $v"; timeout -s KILL 120 "$T/svepoch" "$v" 2>&1 | cut -c1-200; done
fi
echo "sfârșit $(date +%T)"
echo GG_R29_REMOTE_END
EOF
{
echo "GG_R29 start $(date '+%F %T')"
[ "$(shasum -a 256 "$TGZ" | cut -c1-64)" = "$TGZ_SHA" ] || { echo "STOP: arhiva sursei nu are hash-ul așteptat"; exit 1; }
"${SSH[@]}" 'mkdir -p "$HOME/Developer/GG-MENUBAR-R1-in"' 2>&1
scp -q -o ControlPath="$CP" "$TGZ" "$D/GG-MENUBAR-R22/svepoch.swift" "$TARGET:Developer/GG-MENUBAR-R1-in/" 2>&1
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-MENUBAR-R1-in/r29.sh"; nohup bash "$HOME/Developer/GG-MENUBAR-R1-in/r29.sh" >/dev/null 2>&1 & echo "pornit (pid $!)"' 2>&1
echo "Așteaptă proba SwiftPM și R28, apoi compilează și testează pe MacBook (cca. 30-40 min). Rulează în fundal; nu te grăbi..."
for i in $(seq 1 900); do sleep 20; "${SSH[@]}" 'grep -q GG_R29_REMOTE_END /tmp/gg-r29/report.txt 2>/dev/null' 2>/dev/null && break; printf '.'; done; echo
"${SSH[@]}" 'cat /tmp/gg-r29/report.txt' 2>&1
for f in libhao.dylib libhao_identity.dylib libhao_swift_compat.dylib hao hao-stub front/stub.o libhao_codeid.a; do
  scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-RECON-R1/source/build/$f" "$BO/$(basename "$f")" 2>/dev/null && echo "copiat $f"; done
scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-RECON-R1/build.log" "$BO/build.log" 2>/dev/null
"${SSH[@]}" 'rm -rf /tmp/gg-r29' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R29_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
