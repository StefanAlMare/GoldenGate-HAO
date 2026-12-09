#!/bin/bash
# GG-S2-Calificare — calificarea PRIVATĂ a etapei 2 (09.12, cererea lui Alex „dă drumul la celelalte reparații”).
# NIMIC INSTALAT: /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo,
# o singură parolă. Pe MacBook se lucrează doar în ~/Developer/GG-S2-*, șterse la final (se păstrează doar pe iMac).
#   pas 0 (iMac, ≤2 min)   adaptorul S2 = R6C + GG-LEGACY-GL-TSD-GUARD r3 (gl_tsd_pin.h); restul surselor = R6C, verificat;
#                          exporturi = R6C + cele 2 ținte ale trie-ului; antetul identității r5f (admite și UUID-ul S2)
#   pas 1 (≤6 min)         garda GL r3 pe MacBook, în condiția camerei (driverul GL încărcat FĂRĂ cerere Metal înainte):
#                          martor (cade, ca cmio) / candidat + simularea trie-ului (nu cade) / comutator / WindowServer exclus;
#                          regresia r2 (Metal întâi) și scenariile cgl / ci / mtl
#   pas 2 (≤5 min)         identitatea r5f, compilată pe MacBook cu rețeta r5e: reproducerea r5e = identitatea instalată
#   pas 3 (≤60 min)        libhao etapa 2 = R3 full + 06 + 07 + 08 (GG-CORE-CXXSTR-VEC r1, doar src/cxxstr.c ⇒ compilare
#                          incrementală): contracte, C/ObjC arm64, 07 tace dyld_stub_binder, apoi Preview cu cubul USDZ:
#                          libhao instalat (cade în hao_bridge_refused, ca la R49) față de candidat
#   pas 4 (≤2 min)         date (doar citire): Vremea de pe sistem (metallib, versiunea AIR, GeForceAIRPlugin), ISS-053
#                          (jurnalul HAO), codul AddEntitlement
# Linia finală: GG_S2_CALIFICARE_VERDICT=PASS|FAIL (+ căile și hash-urile artefactelor pentru construirea Cryptex-ului).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; GL1="$G/GG-GLPIN-R1"; R6="$G/GG-R6C"; S=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte" "$D/build/r5f" "$D/tmp"; OUT="$D/rapoarte/S2-Calificare-$S.txt"
REF="$R6/build/libGGMetalABI-R6C.dylib"; H5E="$R6/build/r5e/gg_cache_provider.h"; H5F="$D/build/r5f/gg_cache_provider.h"
NB="$D/build/libGGMetalABI-S2.dylib"; IDF="$D/build/libhao_identity-r5f.dylib"; LHB="$D/build/libhao-S2.dylib"
P6="$G/GG-AIRDROP-R1/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$G/GG-AIRDROP-R1/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"
P8="$D/libhao/08-CXXSTR-VEC-r1.patch"; P1="$G/GG-SWIFT-CC-R5/GG-MODA-R1.patch"; I5="$G/GG-G5-R1/r5/source/native_bundle_identity.gg.c"
K="$G/GG-METAL-KEPLER-R1-Candidat/source"; CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"
CP="/tmp/gg-s2q-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
uuid(){ dwarfdump --uuid "$1" 2>/dev/null | awk '{print $2; exit}'; }
T0="$D/tmp/.start-$S"; touch "$T0"; sleep 1
{
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "GG_S2_CALIFICARE start $(date '+%F %T') țintă $TARGET"
echo "=== pas 0: intrări și construire (iMac)"
for f in "$D/adapter/adapter.m" "$D/adapter/gl_tsd_pin.h" "$D/adapter/native_demand.c" "$D/tests/gg_trie_sim.c" "$GL1/tests/gg_glpin_probe.m" \
         "$REF" "$H5E" "$P1" "$P6" "$P7" "$P8" "$I5" "$K/archive_guard.h" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$REF" ea40049d; pin "$H5E" d5880bc6; pin "$D/adapter/gl_tsd_pin.h" b6c256ff; pin "$D/tests/gg_trie_sim.c" 68c917e1
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P1" cbd62708; pin "$I5" fccdf91f; pin "$GL1/tests/gg_glpin_probe.m" 800ac779
n=0; for f in "$R6/adapter/"*; do b=$(basename "$f"); [ "$b" = gl_tsd_pin.h ] && continue
  cmp -s "$f" "$D/adapter/$b" || { echo "  FAIL sursa $b diferă de R6C"; n=$((n+1)); }; done
[ "$(ls "$D/adapter" | wc -l | tr -d ' ')" = "$(ls "$R6/adapter" | wc -l | tr -d ' ')" ] || { echo "  FAIL alt număr de surse decât R6C"; n=$((n+1)); }
[ $n = 0 ] && echo "  PASS sursele adaptorului = R6C, mai puțin gl_tsd_pin.h (r2 f5fa5345 → r3 b6c256ff): domeniul schimbării = garda GL"
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; exit 1; }
echo "toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
W="$D/tmp/w-$S"; mkdir -p "$W"; cp "$D/adapter/"*.h "$D/adapter/adapter.m" "$D/adapter/native_demand.c" "$W/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
( cd "$W" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$W/cand.dylib" ) 2>"$W/c.log" \
  && codesign -f -s - "$W/cand.dylib" >/dev/null 2>&1 || { tail -12 "$W/c.log"; echo "STOP: adaptorul nu se compilează"; exit 1; }
cp "$W/cand.dylib" "$NB"; NSHA=$(shasum -a 256 "$NB" | cut -d' ' -f1); NU=$(uuid "$NB"); NU8=${NU:0:8}
echo "  CANDIDAT S2 sha $NSHA uuid $NU $(stat -f %z "$NB") B"
case "$NU8" in ""|D7513343|ECA7A4A4|41549E3B) echo "STOP: UUID lipsă sau identic cu un adaptor vechi"; exit 1;; esac
nm -gU "$REF" | awk '{print $3}' | sort > "$W/e0"; nm -gU "$NB" | awk '{print $3}' | sort > "$W/e1"
{ cat "$W/e0"; echo _gg_glpin_pthread_key_create; echo _gg_glpin_pthread_key_delete; } | sort > "$W/e0x"
cmp -s "$W/e0x" "$W/e1" && echo "  PASS exporturi = R6C ea40049d + _gg_glpin_pthread_key_create/_delete ($(wc -l < "$W/e1" | tr -d ' '))" || echo "  FAIL exporturi: $(diff "$W/e0x" "$W/e1" | tr '\n' ' ')"
d0=$(otool -L "$REF" | tail -n +2 | awk '{print $1}' | tr '\n' ' '); d1=$(otool -L "$NB" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
[ "$d0" = "$d1" ] && echo "  PASS dependențe + install_name identice cu R6C: $d1" || echo "  FAIL dependențe: R6C [$d0] S2 [$d1]"
i0=$(otool -s __DATA __interpose "$REF" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$NB" | tail -n +3 | wc -l | tr -d ' ')
[ "$i1" = "$i0" ] && echo "  PASS __interpose neschimbat ($i1 rânduri): r3 nu adaugă interpunere, intră prin trie" || echo "  FAIL __interpose R6C $i0 / S2 $i1"
strings -a "$NB" | grep -q 'GG_E_GLPIN INSTALLED r3' && echo "  PASS marcajul GLPIN r3 prezent" || echo "  FAIL marcajul GLPIN r3 lipsește"
strings -a "$NB" | grep -q 'GG_E_KEPLER_NATIVE ADMISSION' && echo "  PASS admiterea Kepler nativă prezentă (neschimbată)" || echo "  FAIL marcajul Kepler nativ lipsește"
nm -gU "$NB" | grep -q -E 'gg_metal_abi_kepler_admit|gg_glpin_key_create$' && echo "  FAIL funcție internă exportată" || echo "  PASS funcțiile interne rămân ascunse (doar cele 2 ținte noi exportate)"
echo "=== pas 0b: antetul identității r5f (admite și $NU; păstrează BAC8CC00, D7513343, ECA7A4A4, 41549E3B)"
HX=$(echo "$NU" | tr -d '-' | tr 'A-F' 'a-f' | sed 's/../0x&,/g; s/,$//')
perl -pe 'BEGIN{$hx=shift} if(/static const unsigned char expected_r6c\[16\]/){ print; $_="    static const unsigned char expected_s2[16]={$hx}; /* r5f: S2 = R6C + GLPIN r3 (GG-LEGACY-GL-TSD-GUARD r3) */\n"; } s/\|\| !memcmp\(u,expected_r6c,16\)\) \{/|| !memcmp(u,expected_r6c,16) || !memcmp(u,expected_s2,16)) {/' "$HX" "$H5E" > "$H5F"
diff -u "$H5E" "$H5F" > "$D/build/r5f/r5e-la-r5f-gg_cache_provider.diff"
n=$(grep -c '^[-+][^-+]' "$D/build/r5f/r5e-la-r5f-gg_cache_provider.diff"); [ "$n" = 3 ] && echo "  PASS diff r5e→r5f: 3 linii (1 tabel nou, condiția variantei 2)" || { echo "  FAIL diff r5f neașteptat ($n linii)"; cat "$D/build/r5f/r5e-la-r5f-gg_cache_provider.diff"; exit 1; }
echo "  antet r5f $(shasum -a 256 "$H5F" | cut -c1-8)"
xcrun clang -arch x86_64 -mmacosx-version-min=26.0 -fobjc-arc -O1 -Wall -Wno-deprecated-declarations "$GL1/tests/gg_glpin_probe.m" -framework Foundation -framework Metal -framework CoreImage -framework OpenGL -framework CoreGraphics -o "$D/build/gg_glpin_probe" 2>"$W/p.log" \
  && codesign -f -s - "$D/build/gg_glpin_probe" >/dev/null 2>&1 || { tail -8 "$W/p.log"; echo "STOP: programul de test nu se compilează"; exit 1; }
xcrun clang -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O1 -Wall -Wextra -Werror -dynamiclib "$D/tests/gg_trie_sim.c" -o "$D/build/gg_trie_sim.dylib" 2>"$W/s.log" \
  && codesign -f -s - "$D/build/gg_trie_sim.dylib" >/dev/null 2>&1 || { tail -8 "$W/s.log"; echo "STOP: simularea trie-ului nu se compilează"; exit 1; }
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$W/gg-win" 2>"$W/g.log" && codesign -f -s - "$W/gg-win" >/dev/null 2>&1 || { tail -4 "$W/g.log"; echo "STOP: gg-win"; exit 1; }
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=90m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }

echo "=== pas 1: garda GL r3 pe MacBook (candidat S2 + simularea trie-ului din etapa 2)"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-GLPIN"; mkdir -p "${HOME:?}/Developer/GG-S2-GLPIN"' && \
  tar -C "$D/build" -cf - gg_glpin_probe gg_trie_sim.dylib libGGMetalABI-S2.dylib | "${SSH[@]}" 'tar -C ~/Developer/GG-S2-GLPIN -xf - && echo COPIAT' || { echo "STOP: copiere"; exit 1; }
perl -e 'alarm 480; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S2-GLPIN"; cd "$M" || exit 0; CA="$M/libGGMetalABI-S2.dylib"; SIM="$M/gg_trie_sim.dylib"; touch .t0
cp gg_glpin_probe WindowServer
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 138) echo "SIGBUS";; 139) echo "SIGSEGV";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
# variante: ctl = fără adaptor privat (doar ce e instalat: R6E); ctlm = la fel, cu Metal întâi; sim = candidat + trie simulat;
# simm = sim cu Metal întâi; simoff = sim cu GG_GLPIN_DISABLE; simws = sim într-un proces numit WindowServer; candm = r2 singur
run(){ local n=$1 v=$2; shift 2; local env=(env) bin=./gg_glpin_probe
  case $v in ctlm) env+=(GG_MTL_FIRST=1);; sim) env+=(DYLD_INSERT_LIBRARIES="$CA:$SIM");; simm) env+=(DYLD_INSERT_LIBRARIES="$CA:$SIM" GG_MTL_FIRST=1);;
    simoff) env+=(DYLD_INSERT_LIBRARIES="$CA:$SIM" GG_GLPIN_DISABLE=1);; simws) env+=(DYLD_INSERT_LIBRARIES="$CA:$SIM"); bin=./WindowServer;;
    candm) env+=(DYLD_INSERT_LIBRARIES="$CA" GG_MTL_FIRST=1);; esac
  ( t 60 "${env[@]}" $bin "$@" > "o-$n.txt" 2>&1; echo "RC $?" >> "o-$n.txt" ) &
  sleep 7; local pid; pid=$(grep -m1 -o 'pid=[0-9]*' "o-$n.txt" | cut -d= -f2)
  if [ -n "$pid" ]; then UC=$(ioreg -l -w0 | grep -c "\"pid $pid,"); else UC="?"; fi; wait
  RC=$(awk '/^RC /{print $2}' "o-$n.txt" | tail -1); S=$(sig "${RC:-1}"); NG=$(grep -c 'GG_E_GLPIN GUARDED' "o-$n.txt"); NR=$(grep -c 'GG_TRIE_SIM route' "o-$n.txt")
  echo "  [$n $v $*] $S | $(grep -m1 -o 'GeForceGLDriver [A-Z ]* dupa [0-9]* iteratii' "o-$n.txt") | $(grep -m1 -o 'GL_DRIVER_LA_FINAL [A-Z]*' "o-$n.txt") | GPU la 7 s=$UC | $NG GUARDED | $NR rute trie"
  grep -m9 -E 'GG_E_GLPIN|GG_TRIE_SIM' "o-$n.txt" | cut -c1-170 | sed 's/^/      /'; }
echo "VIATA_S2_GLPIN $(date '+%F %T'); snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); candidat $(shasum -a 256 "$CA" | cut -c1-8)"
run u5 ctl unload 5 own; U5=$S
case "$U5" in SIGSEGV|SIGBUS) ok "martor (R6E instalat, driverul GL fără cerere Metal înainte, ca în cmio): ISS-028 reprodus ($U5)";;
  *) echo "  INFO martorul nu cade ($U5): condiția camerei nu se reproduce aici; brațele r3 rămân informative";; esac
run u0 ctlm unload 5 own
[ "$S" = rc=0 ] && echo "  INFO R6E instalat cu Metal întâi: fără cădere (r2 din cache-ul R6E armat la timp) — limita r2 e doar ordinea" || echo "  INFO R6E instalat cu Metal întâi: $S"
run u7 sim unload 5 own
if [ "$S" = rc=0 ] && grep -q 'GG_E_GLPIN GUARDED.*GeForceGLDriver' o-u7.txt && [ "$NR" -gt 0 ]; then ok "r3: cheile GeForceGLDriver păzite prin intrarea trie-ului, fără nicio cerere Metal; firul iese fără cădere după descărcare"
else ko "r3 în condiția camerei: $S, $NG GUARDED, $NR rute"; fi
grep -q 'GG_E_GLPIN NEUTRALIZED' o-u7.txt && ok "r3: destructorii driverului descărcat neutralizați (notificarea de descărcare înregistrată leneș)" || ko "r3: lipsește NEUTRALIZED"
grep 'GG_TRIE_SIM route' o-u7.txt | grep -q -E 'GeForceGLDriver|libclh' && ok "rutele trie vin din driverele GL (din afara cache-ului)" || ko "rutele trie nu vin din driverul GL: $(grep -m2 'GG_TRIE_SIM route' o-u7.txt | tr '\n' ' ')"
run u8 sim unload 25
[ "$S" = rc=0 ] && ok "r3: worker GCD, 25 s, fără cădere" || ko "r3 unload GCD ($S)"
run u9 simm unload 5 own
[ "$S" = rc=0 ] && ok "r3 + r2 împreună (Metal întâi, ambele gărzi armate): fără cădere" || ko "r3+r2 ($S)"
grep -q 'GG_E_GLPIN INSTALLED r3' o-u9.txt && ok "codul candidatului S2 rulează (GG_E_GLPIN INSTALLED r3)" || ko "lipsește GG_E_GLPIN INSTALLED r3 în u9"
run u10 simoff unload 5 own
[ "$S" = "$U5" ] && [ "$NG" = 0 ] && ok "comutatorul GG_GLPIN_DISABLE: intrarea trie-ului e trecere directă (comportament = martor, $S)" || ko "comutator: $S, $NG GUARDED (martor $U5)"
run u11 simws unload 5 own
[ "$NG" = 0 ] && [ "$S" = "$U5" ] && ok "WindowServer: intrarea trie-ului e trecere directă (nicio cheie păzită, comportament = martor)" || ko "WindowServer: $S, $NG GUARDED (martor $U5)"
run u12 candm unload 5 own
[ "$S" = rc=0 ] && ok "regresia r2 (candidatul S2 cu Metal întâi): fără cădere" || ko "regresia r2: $S"
for sc in cgl ci mtl; do
  run c-$sc ctl $sc 12; C0=$UC; S0=$S
  run k-$sc sim $sc 12
  [ "$S" = rc=0 ] && [ "$S0" = rc=0 ] && ok "scenariu $sc fără regresie (martor și r3 rc=0)" || ko "scenariu $sc: martor $S0, r3 $S"
  [ "$UC" = "$C0" ] && ok "scenariu $sc: conexiuni GPU la repaus egale cu martorul ($UC)" || echo "  INFO $sc: conexiuni GPU r3 $UC / martor $C0"
done
grep -h 'GG_E_GLPIN GUARDED' o-*.txt | sed 's/.*dtor=//' | sort -u | sed 's/^/  păzit: /'
grep -h 'GG_E_GLPIN GUARDED' o-*.txt | grep -q -E 'MTLDriver|AIRPlugin' && ko "o cheie a unui driver Metal/AIR a fost păzită (în afara domeniului)" || ok "nicio cheie Metal/AIR atinsă (domeniul gărzii = driverele GL/CL)"
grep -h 'GG_E_GLPIN REBOUND' o-*.txt | grep -q 'failed=[1-9]' && ko "redirecționare r2 eșuată (REBOUND failed>0)" || ok "redirecționările r2 fără eșec"
sleep 3; for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' \)); do echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -6 | cut -d'"' -f4 | tr '\n' ' ')"; done
echo "  rapoarte .ips noi ale probei: $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' \) | wc -l | tr -d ' ') (așteptat: martorul, comutatorul, WindowServer)"
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' \) -exec rm -f {} \; 2>/dev/null
echo "=== rezumat GLPIN r3: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_S2_GLPIN=PASS" || echo "GG_S2_GLPIN=FAIL"
cd ~; rm -rf "$M"; [ -e "$M" ] && echo "ATENȚIE: a rămas $M" || echo "ZERO LEFTOVERS GLPIN"
REMOTE

echo "=== pas 2: identitatea r5f (rețeta r5e, pe MacBook)"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-ID"; mkdir -p "${HOME:?}/Developer/GG-S2-ID/in/e" "${HOME:?}/Developer/GG-S2-ID/in/f"' && \
"${SCP[@]}" "$P1" "$TARGET:Developer/GG-S2-ID/in/a1.patch" && "${SCP[@]}" "$I5" "$TARGET:Developer/GG-S2-ID/in/r5.gg.c" && "${SCP[@]}" "$K"/*.h "$TARGET:Developer/GG-S2-ID/in/" && \
"${SCP[@]}" "$H5E" "$TARGET:Developer/GG-S2-ID/in/e/gg_cache_provider.h" && "${SCP[@]}" "$H5F" "$TARGET:Developer/GG-S2-ID/in/f/gg_cache_provider.h" || { echo "STOP: copierea intrărilor identității"; exit 1; }
perl -e 'alarm 600; exec @ARGV' "${SSH[@]}" "HX8=$(echo "$NU" | tr -d '-' | cut -c1-16 | tr 'A-F' 'a-f') bash -s" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S2-ID"; cd "$M" || exit 0
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
fin(){ cd "$M" && rm -rf a id-e id-f in e0 e1; echo "=== rezumat identitate: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_S2_ID=PASS" || echo "GG_S2_ID=FAIL"; exit 0; }
S0="$HOME/Developer/GG-RECON-R1/source"; X="$HOME/Developer/GoldenGate-XCRUN-R1"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
for f in "$S0/src/process_identity.c" "$S0/src/main.c" "$S0/src/oslog.c" "$S0/include" "$SDK" in/a1.patch in/r5.gg.c in/e/gg_cache_provider.h in/f/gg_cache_provider.h; do [ -e "$f" ] || { ko "lipsește $f"; fin; }; done
mkdir -p a/src; cp "$S0/src/main.c" "$S0/src/process_identity.c" a/src/; (cd a && patch -p1 -s < ../in/a1.patch) || { ko "patch-ul MODA-R1 nu se aplică"; fin; }
F=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$S0/include")
bid(){ local n=$1; rm -rf id-$n; mkdir -p id-$n/o; cp a/src/process_identity.c "$S0/src/oslog.c" in/*.h id-$n/; cp in/r5.gg.c id-$n/native_bundle_identity.gg.c; cp in/$n/gg_cache_provider.h id-$n/gg_cache_provider.h
  for f in process_identity oslog native_bundle_identity.gg; do t 300 $CC "${F[@]}" -I id-$n -c id-$n/$f.c -o id-$n/o/$f.o 2>id-$n/o/$f.log || { tail -8 id-$n/o/$f.log | cut -c1-200; return 1; }; done
  t 200 $CC "${F[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache id-$n/o/process_identity.o id-$n/o/oslog.o id-$n/o/native_bundle_identity.gg.o -lobjc -Wl,-U,_hao_cli_routed_start_version -o id-$n/libhao_identity.dylib 2>id-$n/o/link.log || { tail -6 id-$n/o/link.log; return 1; }
  codesign -s - -f id-$n/libhao_identity.dylib >/dev/null 2>&1; }
bid e || { ko "r5e (reproducere) nu s-a construit"; fin; }
bid f || { ko "r5f nu s-a construit"; fin; }
IS=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1); ES=$(shasum -a 256 id-e/libhao_identity.dylib | cut -d' ' -f1); FS=$(shasum -a 256 id-f/libhao_identity.dylib | cut -d' ' -f1)
echo "  instalată ${IS:0:16} | r5e reconstruită ${ES:0:16} | r5f ${FS:0:16} ($(stat -f %z id-f/libhao_identity.dylib) B)"
[ "$ES" = "$IS" ] && ok "reproducere: r5e reconstruită acum = identitatea instalată (rețeta și sursele sunt cele calificate)" || ko "r5e reconstruită ≠ instalată: rețeta s-a schimbat, r5f nu e de încredere"
nm -gU /usr/lib/hao/libhao_identity.dylib | awk '{print $3}' | sort > e0; nm -gU id-f/libhao_identity.dylib | awk '{print $3}' | sort > e1
cmp -s e0 e1 && ok "r5f: aceleași exporturi ca instalata ($(wc -l < e0 | tr -d ' '))" || ko "r5f: exporturi diferite: $(diff e0 e1 | tr '\n' ' ' | cut -c1-200)"
for u in bac8cc00a717302d d75133438ee13fab eca7a4a4cef73969 41549e3b08273def "$HX8"; do
  perl -0777 -e 'my $h=pack("H*",shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$u" < id-f/libhao_identity.dylib && ok "r5f admite UUID-ul ${u:0:8}" || ko "r5f nu conține UUID-ul ${u:0:8}"; done
grep -a -q "/usr/lib/hao/libGGMetalABI.dylib" id-f/libhao_identity.dylib && ok "r5f (producție) folosește calea /usr/lib/hao/libGGMetalABI.dylib" || ko "r5f: calea providerului lipsește"
mkdir -p keep; cp id-f/libhao_identity.dylib keep/libhao_identity-r5f.dylib
fin
REMOTE
"${SCP[@]}" "$TARGET:Developer/GG-S2-ID/keep/libhao_identity-r5f.dylib" "$IDF" 2>/dev/null && echo "  IDENTITATE r5f pe iMac: $IDF sha $(shasum -a 256 "$IDF" | cut -d' ' -f1) uuid $(uuid "$IDF")" || echo "  FAIL identitatea r5f nu a venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-ID"; [ -e "$HOME/Developer/GG-S2-ID" ] && echo "ATENȚIE: a rămas GG-S2-ID" || echo "ZERO LEFTOVERS ID"'

echo "=== pas 3: libhao etapa 2 (R3 full + 06 + 07 + 08) și Preview cu cubul USDZ"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-LH"; mkdir -p "${HOME:?}/Developer/GG-S2-LH/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$CUB" "$W/gg-win" "$TARGET:Developer/GG-S2-LH/in/" || { echo "STOP: copierea intrărilor libhao"; exit 1; }
echo "  (compilarea incrementală rulează pe MacBook; Preview se deschide de două ori pe ecranul MacBook-ului, câte ~75 s)"
perl -e 'alarm 4800; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-S2-LH"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "  PASS $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $*"; }; inf(){ INFO=$((INFO+1)); echo "  INFO $*"; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
fin(){ pkill -f "$M/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in"
  echo "=== rezumat libhao: PASS $PASS / FAIL $FAIL / INFO $INFO"; [ "$FAIL" = 0 ] && echo "GG_S2_LIBHAO=PASS" || echo "GG_S2_LIBHAO=FAIL"; exit 0; }
stop(){ ko "STOP: $1"; fin; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
L0=$(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -d' ' -f1)
echo "VIATA_S2_LIBHAO $(date '+%F %T'); libhao instalat ${L0:0:16}; identitate $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-16)"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" "$PV" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "arbore = R3 full c8fca352" || stop "digestul bazei diferă"
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch; do
  patch -p1 --dry-run < "$M/in/$p" > "$M/p-$p.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-$p.log" 2>&1 || { cat "$M/p-$p.log"; stop "$p nu se aplică"; }; done
rj=$(find . -name '*.rej' ! -path './build/*'); [ -z "$rj" ] || stop "patch a lăsat .rej: $rj"
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = 79f636f121ce67a400ecd19cf7a2f82aea9458961467abeeb7bf6288ca46e7e9 ] && ok "arbore etapa 2 = c8fca352 + 06 + 07 + 08 (digest 79f636f1; 06+07 = 82d12eb1, 08 schimbă doar src/cxxstr.c)" || stop "digestul arborelui etapei 2 diferă"
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-libhao.log" 2>&1 || { grep error "$M/make-libhao.log" | head -5; stop "libhao"; }
RC=$(grep ' -c ' "$M/make-libhao.log" | grep -o 'src/[A-Za-z0-9_/]*\.[cS]' | sort | tr '\n' ' ')
[ "$RC" = "src/cxxstr.c src/runtime.c src/swiftcc.c " ] && ok "recompilate exact fișierele schimbate: $RC" || inf "fișiere recompilate: $RC"
cp build/libhao.dylib "$PV/" && cp /usr/lib/hao/libhao_identity.dylib "$PV/" || stop "copierea în priv"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$PV/hao-r" || stop "hao-r"
N="$PV/libhao.dylib"; H="$PV/hao-r"; U=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "  CANDIDAT libhao $(stat -f %z "$N") B, sha256 $(shasum -a 256 "$N" | cut -d' ' -f1), UUID $U"
d0=$(otool -L /usr/lib/hao/libhao.dylib | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice cu libhao instalat" || ko "dependențe diferite: [$d0] / [$d1]"
ex=$(diff <(nm -gU /usr/lib/hao/libhao.dylib | awk '{print $3}' | sort) <(nm -gU "$N" | awk '{print $3}' | sort) | grep '^[<>]' | tr '\n' ' ')
[ -z "$ex" ] && ok "exporturi identice cu libhao instalat" || ko "exporturi față de instalat: $ex"
grep -a -q 'USDInitializeConfiguration21AppendUserPluginPaths' "$N" && ok "tabela 'V' conține AppendUserPluginPaths" || ko "intrarea AppendUserPluginPaths lipsește din imagine"
mkdir -p "$W/q" && cd "$W" || stop "W"; touch .start
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; printf '#import <Foundation/Foundation.h>\nint main(void){@autoreleasepool{printf("GG-OBJC %%lu\\n",(unsigned long)@[@1,@2,@3].count);}return 0;}\n' > o.m
t 200 $CC -arch arm64 -isysroot "$SDK" c.c -o c-arm < /dev/null > cc0.log 2>&1; t 200 $CC -arch arm64 -isysroot "$SDK" -fobjc-arc -framework Foundation o.m -o o-arm < /dev/null >> cc0.log 2>&1
t 200 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains c.c -o sl-arm < /dev/null > cc1.log 2>&1
codesign -s - -f c-arm o-arm sl-arm 2>/dev/null
o=$(t 30 env HAO_NO_AOT=1 "$H" -- "$W/c-arm" < /dev/null 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "C arm64 prin candidat" || ko "C prin candidat: $o"
o=$(t 30 env HAO_NO_AOT=1 "$H" -- "$W/o-arm" < /dev/null 2>&1 | tail -1); [ "$o" = "GG-OBJC 3" ] && ok "ObjC arm64 prin candidat" || ko "ObjC prin candidat: $o"
t 30 env HAO_NO_AOT=1 /usr/libexec/hao -- "$W/sl-arm" < /dev/null > sl-b.out 2> sl-b.err; t 30 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" < /dev/null > sl-c.out 2> sl-c.err
grep -q dyld_stub_binder sl-b.err && inf "instalat: „$(grep -m1 dyld_stub_binder sl-b.err | cut -c1-110)” (ISS-030, mesajul python)" || inf "instalatul nu scrie linia dyld_stub_binder pentru programul de probă"
[ "$(cat sl-c.out)" = GG-C-OK ] && ! grep -q dyld_stub_binder sl-c.err && ok "07: candidatul nu mai scrie linia dyld_stub_binder, programul rulează" || ko "07: $(head -2 sl-c.err | tr '\n' ' ' | cut -c1-160)"
echo "--- Preview cu cubul USDZ (instalat față de candidat; JIT în ambele, HAO_NO_AOT=1)"
PB=/System/Applications/Preview.app/Contents/MacOS/Preview; cp "$M/in/gg-cub.usdz" "$W/q/GG-S2-cub.usdz"; cp "$M/in/gg-win" "$W/gg-win"; chmod +x "$W/gg-win"
pv(){ local n=$1 h=$2 s T pid e=0 rc win; s=$(date +%s); T=$(date '+%F %T'); sleep 1
  env HAO_NO_AOT=1 "$h" -- "$PB" "$W/q/GG-S2-cub.usdz" < /dev/null > "$W/pv-$n.out" 2> "$W/pv-$n.err" &
  pid=$!
  while [ $e -lt 75 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
  LAST_VIU=0; kill -0 $pid 2>/dev/null && LAST_VIU=1
  win=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';'); LAST_WIN=$win
  kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
  [ $LAST_VIU = 1 ] && rc="în viață la $e s (oprit de probă)" || rc="$(sig $rc) după $e s"
  sleep 2; t 60 log show --start "$T" --style compact --predicate 'subsystem == "com.hao" AND category == "refusal"' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$W/pv-$n.ref"
  grep "\[$pid:" "$W/pv-$n.ref" > "$W/pv-$n.refp"
  echo "  [$n] pid $pid: $rc | ferestre: ${win:-niciuna} | refuzuri HAO ale procesului: $(grep -c . "$W/pv-$n.refp")"
  sed 's/^[^]]*\] *//' "$W/pv-$n.refp" | sort | uniq -c | sort -rn | head -4 | cut -c1-260 | sed 's/^/      /'
  grep -i -m3 -E 'refus|abort|USDInitializeConfiguration|cxxstr' "$W/pv-$n.err" | cut -c1-220 | sed 's/^/      stderr: /'
  LAST_REF=$(grep -h -o 'USDInitializeConfiguration[0-9A-Za-z_]*' "$W/pv-$n.refp" "$W/pv-$n.err" 2>/dev/null | sort -u | tr '\n' ' '); }
pv baza /usr/libexec/hao; VB=$LAST_VIU; RB=$LAST_REF
pv cand "$H"; VC=$LAST_VIU; WC=$LAST_WIN; RCD=$LAST_REF
if [ "$VB" = 0 ] && [ "$VC" = 1 ]; then ok "Preview cu USDZ: instalatul cade (ISS-032 reprodus), candidatul rămâne în viață${WC:+ cu fereastră}"
elif [ "$VB" = 1 ] && [ "$VC" = 1 ]; then inf "Preview cu USDZ: ambele în viață; instalatul nu a căzut în această rulare (drumul USD neexersat sau ISS-032 nereprodus aici)"
else ko "Preview cu USDZ: candidatul nu a rămas în viață"; fi
case "$RCD" in *AppendUserPluginPaths*) ko "candidatul încă refuză AppendUserPluginPaths";;
  *) case "$RB$VB" in *AppendUserPluginPaths*|*0) ok "candidatul nu mai refuză AppendUserPluginPaths (instalatul: ${RB:-cădere})";; *) inf "AppendUserPluginPaths neexersat în această rulare";; esac;; esac
[ -n "$(echo "$RCD" | tr -d ' ')" ] && inf "refuz USD la candidat (următorul de tratat): $RCD"
for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer "$W/.start" \( -name 'Preview*' -o -name 'hao*' \) 2>/dev/null); do
  echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -8 | cut -d'"' -f4 | tr '\n' ' ' | cut -c1-200)"; rm -f "$f"; done
mkdir -p "$M/keep" && cp "$N" "$M/keep/libhao-S2.dylib" && shasum -a 256 "$M/keep/libhao-S2.dylib" > "$M/keep/sha.txt"
fin
REMOTE
"${SCP[@]}" "$TARGET:Developer/GG-S2-LH/keep/libhao-S2.dylib" "$LHB" 2>/dev/null && echo "  LIBHAO S2 pe iMac: $LHB sha $(shasum -a 256 "$LHB" | cut -d' ' -f1) uuid $(uuid "$LHB")" || echo "  FAIL libhao S2 nu a venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-LH"; [ -e "$HOME/Developer/GG-S2-LH" ] && echo "ATENȚIE: a rămas GG-S2-LH" || echo "ZERO LEFTOVERS LIBHAO"'

echo "=== pas 4: date (doar citire) — Vremea (ISS-052), jurnalul HAO (ISS-053), AddEntitlement (USD)"
perl -e 'alarm 180; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
WA=/System/Applications/Weather.app; echo "  Vremea: $(defaults read "$WA/Contents/Info" CFBundleShortVersionString 2>/dev/null) arhitecturi $(lipo -archs "$WA/Contents/MacOS/Weather" 2>&1)"
find "$WA" -name '*.metallib' 2>/dev/null | head -6 | while IFS= read -r f; do
  echo "    $(echo "$f" | sed "s#$WA/##") $(stat -f %z "$f") B antet $(head -c 24 "$f" | xxd -p | tr -d '\n') | $(strings -a "$f" | grep -m1 -E 'metalfe|Apple metal version|LLVM' | cut -c1-90)"; done
for d in /System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS /System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS; do
  [ -d "$d" ] && for f in "$d"/*AIR*; do [ -f "$f" ] && echo "    $(basename "$f") $(stat -f %z "$f") B | $(strings -a "$f" | grep -m2 -E 'metalfe|Apple metal|AIR [0-9]|air64' | tr '\n' ' ' | cut -c1-140)"; done; done
echo "    MTLCompilerService .ips: $(ls "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -c '^MTLCompilerService') total, ultimul $(ls -t "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -m1 '^MTLCompilerService')"
echo "  ISS-053: $(ls "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports 2>/dev/null | grep -c -E '^(WallpaperAgent|findmylocateagent)') rapoarte WallpaperAgent/findmylocateagent; ultimul $(ls -t "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -m1 -E '^(WallpaperAgent|findmylocateagent)')"
ls -ld /private/var/log/hao /private/var/log/hao/user /private/var/log/hao/user/$(id -u) 2>&1 | sed 's/^/    /'
ls -l /private/var/log/hao 2>&1 | head -6 | sed 's/^/    /'
/opt/local/bin/python3.14 -I - <<'PY' 2>&1 | sed 's/^/  /'
import ctypes
lib = ctypes.CDLL('/usr/lib/usd/libusd_ms.dylib', mode=ctypes.RTLD_LOCAL)
for nm in ('_ZN32pxrInternal__aapl__pxrReserved__26USDInitializeConfiguration14AddEntitlementERKNSt3__112basic_stringIcNS1_11char_traitsIcEENS1_9allocatorIcEEEE',
           '_ZN32pxrInternal__aapl__pxrReserved__14usd_initializeERKNS_26USDInitializeConfigurationE'):
    try: a = ctypes.cast(getattr(lib, nm), ctypes.c_void_p).value
    except AttributeError: print('LIPSA', nm[:90]); continue
    print('SYM', nm[40:110], 'ADDR', hex(a), 'BYTES', ctypes.string_at(a, 48).hex())
PY
echo GG_S2_DATE_END
REMOTE
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
rm -rf "$W"
echo "=== REZULTAT"
echo "  adaptor S2: $NB sha $NSHA uuid $NU"
echo "  antet identitate r5f: $H5F $(shasum -a 256 "$H5F" | cut -c1-16) (+ r5e-la-r5f-gg_cache_provider.diff)"
[ -f "$IDF" ] && echo "  identitate r5f: $IDF sha $(shasum -a 256 "$IDF" | cut -d' ' -f1) uuid $(uuid "$IDF")"
[ -f "$LHB" ] && echo "  libhao S2: $LHB sha $(shasum -a 256 "$LHB" | cut -d' ' -f1) uuid $(uuid "$LHB")"
echo "GG_S2_CALIFICARE_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
# verdict automat (ultima linie a ieșirii și a raportului), citit de construirea Cryptex-ului etapei 2
NB="$D/build/libGGMetalABI-S2.dylib"; IDF="$D/build/libhao_identity-r5f.dylib"; LHB="$D/build/libhao-S2.dylib"; mot=""
grep -q 'GG_S2_CALIFICARE_END' "$OUT" || mot="rulare întreruptă: $(grep -E 'STOP' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && { l=$(grep -E '^\[[0-9:]+\] *(FAIL|STOP|ATENȚIE)|=FAIL' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//'); [ -n "$l" ] && mot="$l"; }
for v in GG_S2_GLPIN=PASS GG_S2_ID=PASS GG_S2_LIBHAO=PASS 'ZERO LEFTOVERS GLPIN' 'ZERO LEFTOVERS ID' 'ZERO LEFTOVERS LIBHAO' GG_S2_DATE_END; do [ -z "$mot" ] && ! grep -q "$v" "$OUT" && mot="lipsește $v"; done
for f in "$NB" "$IDF" "$LHB"; do [ -z "$mot" ] && ! [ -f "$f" -a "$f" -nt "$T0" ] && mot="fișier lipsă sau din altă rulare: $f"; done
if [ -z "$mot" ]; then
  V="GG_S2_CALIFICARE_VERDICT=PASS adaptor_sha=$(shasum -a 256 "$NB" | cut -d' ' -f1) adaptor_uuid=$(uuid "$NB") r5f_sha=$(shasum -a 256 "$IDF" | cut -d' ' -f1) libhao_sha=$(shasum -a 256 "$LHB" | cut -d' ' -f1)"
else V="GG_S2_CALIFICARE_VERDICT=FAIL motiv=$(printf '%s' "$mot" | tr '\n' ' ')"; fi
rm -f "$T0"; echo "$V" >> "$OUT"
echo; echo "Raport: $OUT"; echo "$V"
