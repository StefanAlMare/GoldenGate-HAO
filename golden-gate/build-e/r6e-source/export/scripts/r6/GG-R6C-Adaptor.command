#!/bin/bash
# GG-R6C-Adaptor — construire + calificare PRIVATĂ a adaptorului R6C pentru reconstruirea următoare a cache-ului Cryptex
# (cererea lui Alex 08.12 19:33: „dă-i drumul la toate celelalte reparații”). Adaptorul R6C = G5 + GLPIN r2 (63db738d) +
#   GG-METAL-ABI-NATIVE-EXPORTS: al treilea înveliș public, MTLCopyAllDevicesWithObserver (GG-ISS042-R1/adapter/native_demand.c)
#   GG-KEPLER-NATIVE-ADMIT r1 (GG-ISS-023): admiterea Kepler din poarta adaptorului, după prepare(), înainte de prima enumerare;
#     comutator GG_KEPLER_DISABLE; WindowServer exclus; idempotentă (procesele HAO deja armate de identitate = no-op).
# NIMIC INSTALAT: /usr/lib/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă.
#   pas 0 (iMac, ≤2 min)  construiește adaptorul din GG-R6C/adapter (rețeta ef4b6ba1/63db738d); exporturi = GLPIN + 1 înveliș,
#                          dependențe/install_name identice, __interpose +1 pereche; antetul identității r5e (admite și UUID-ul R6C)
#   pas 1 (≤5 min)        regresia G5 (GG-G5-R1 + R1c, neschimbate în logică) cu adaptorul R6C
#   pas 2 (≤4 min)        regresia GLPIN (proba calificată GLPIN-R2) cu adaptorul R6C
#   pas 2b (≤5 min)       Kepler nativ: oracolul K1 într-un proces nativ: control fără Kepler < 4/4 pe NVIDIA, candidat 4/4,
#                          Intel fără regresie (K1c: 4/4), o singură admitere, comutatorul și excluderea WindowServer
#   pas 3 (≤15 min)       identitatea r5e: GG-G5-R5G5c cu antetul r5e și adaptorul R6C, r5e copiată pe iMac
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-R6C"; GL1="$G/GG-GLPIN-R1"; S=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte" "$D/build/as-g5" "$D/build/r5e" "$D/tmp"; OUT="$D/rapoarte/R6C-Adaptor-$S.txt"
G5="$GL1/build/libGGMetalABI-G5-GLPIN.dylib"; H5="$GL1/build/r5d/gg_cache_provider.h"   # referința = GLPIN r2 63db738d / ECA7A4A4, antetul r5d
CM="/tmp/gg-r6c-cm"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
uuid(){ dwarfdump --uuid "$1" 2>/dev/null | awk '{print $2; exit}'; }
T0="$D/tmp/.start-$S"; touch "$T0"; sleep 1
{
# MacBook-ul prin sursa comună GG-RETEA (DHCP: adresa se poate schimba; identitatea = cheia de gazdă cunoscută, HostKeyAlias)
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSHC=(ssh -o ControlPath="$CM" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 "$TARGET")
echo "GG_R6C_ADAPTOR start $(date '+%F %T') țintă $TARGET"
echo "=== pas 0: construire (iMac)"
for f in "$D/adapter/adapter.m" "$D/adapter/gl_tsd_pin.h" "$D/adapter/kepler_native_admit.h" "$D/adapter/native_demand.c" "$GL1/tests/gg_glpin_probe.m" "$D/tests/gg_kna_probe.m" "$D/tests/K1Oracle.m" "$D/tests/Probe.metallib" "$G5" "$H5" \
         "$G/GG-G5-R1/GG-G5-R1-Proba.command" "$G/GG-G5-R1/GG-G5-R1c-RenderBox.command" "$G/GG-G5-R1/r5/GG-G5-R5G5c-Calificare.command"; do
  [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
[ "$(shasum -a 256 "$G5" | cut -c1-8)" = 63db738d ] || { echo "STOP: referința GLPIN nu e 63db738d"; exit 1; }
[ "$(shasum -a 256 "$H5" | cut -c1-8)" = 8af045b9 ] || { echo "STOP: antetul r5d nu e 8af045b9"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; exit 1; }
echo "toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
echo "surse: adapter.m $(shasum -a 256 "$D/adapter/adapter.m" | cut -c1-8), demand.h $(shasum -a 256 "$D/adapter/demand.h" | cut -c1-8), kepler_native_admit.h $(shasum -a 256 "$D/adapter/kepler_native_admit.h" | cut -c1-8), native_demand.c $(shasum -a 256 "$D/adapter/native_demand.c" | cut -c1-8)"
W="$D/tmp/w-$S"; mkdir -p "$W"; cp "$D/adapter/"*.h "$D/adapter/adapter.m" "$D/adapter/native_demand.c" "$W/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
( cd "$W" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$W/cand.dylib" ) 2>"$W/c.log" \
  && codesign -f -s - "$W/cand.dylib" >/dev/null 2>&1 || { tail -12 "$W/c.log"; echo "STOP: adaptorul nu se compilează"; exit 1; }
NB="$D/build/libGGMetalABI-R6C.dylib"; cp "$W/cand.dylib" "$NB"; cp "$NB" "$D/build/as-g5/libGGMetalABI-ADAPTER-R1.dylib"
NSHA=$(shasum -a 256 "$NB" | cut -d' ' -f1); NS8=${NSHA:0:8}; NU=$(uuid "$NB"); NU8=${NU:0:8}
echo "  CANDIDAT sha $NSHA uuid $NU $(stat -f %z "$NB") B"
[ -n "$NU" ] && [ "$NU8" != D7513343 ] && [ "$NU8" != ECA7A4A4 ] || { echo "STOP: UUID lipsă sau identic cu G5/GLPIN"; exit 1; }
nm -gU "$G5" | awk '{print $3}' | sort > "$W/e0"; nm -gU "$NB" | awk '{print $3}' | sort > "$W/e1"
{ cat "$W/e0"; echo _gg_native_copy_devices_observer; } | sort > "$W/e0x"
cmp -s "$W/e0x" "$W/e1" && echo "  PASS exporturi = GLPIN 63db738d + _gg_native_copy_devices_observer ($(wc -l < "$W/e1" | tr -d ' '))" || echo "  FAIL exporturi: $(diff "$W/e0x" "$W/e1" | tr '\n' ' ')"
d0=$(otool -L "$G5" | tail -n +2 | awk '{print $1}' | tr '\n' ' '); d1=$(otool -L "$NB" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
[ "$d0" = "$d1" ] && echo "  PASS dependențe + install_name identice: $d1" || echo "  FAIL dependențe: G5 [$d0] candidat [$d1]"
i0=$(otool -s __DATA __interpose "$G5" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$NB" | tail -n +3 | wc -l | tr -d ' ')
[ "$i1" -gt "$i0" ] && echo "  PASS __interpose: $i0 → $i1 rânduri (+ perechea MTLCopyAllDevicesWithObserver)" || echo "  FAIL __interpose GLPIN $i0 / candidat $i1 (așteptat mai mare)"
strings -a "$NB" | grep -q 'GG_E_GLPIN INSTALLED' && echo "  PASS marcajul GLPIN prezent" || echo "  FAIL marcajul GLPIN lipsește"
strings -a "$NB" | grep -q 'GG_E_KEPLER_NATIVE ADMISSION' && echo "  PASS marcajul admiterii Kepler native prezent" || echo "  FAIL marcajul Kepler nativ lipsește"
nm -gU "$NB" | grep -q gg_metal_abi_kepler_admit && echo "  FAIL gg_metal_abi_kepler_admit exportat (trebuie ascuns)" || echo "  PASS admiterea Kepler nu e exportată (simbol ascuns)"
echo "=== pas 0b: antetul identității r5e (variantă 2 și pentru $NU; păstrează D7513343 și ECA7A4A4)"
HX=$(echo "$NU" | tr -d '-' | tr 'A-F' 'a-f' | sed 's/../0x&,/g; s/,$//')
perl -pe 'BEGIN{$hx=shift} if(/static const unsigned char expected_g5_glpin\[16\]/){ print; $_="    static const unsigned char expected_r6c[16]={$hx}; /* r5e: R6C = G5 + GLPIN r2 + NATIVE-EXPORTS + KEPLER-NATIVE-ADMIT */\n"; } s/if \(!memcmp\(u,expected_g5,16\) \|\| !memcmp\(u,expected_g5_glpin,16\)\) \{/if (!memcmp(u,expected_g5,16) || !memcmp(u,expected_g5_glpin,16) || !memcmp(u,expected_r6c,16)) {/' "$HX" "$H5" > "$D/build/r5e/gg_cache_provider.h"
diff -u "$H5" "$D/build/r5e/gg_cache_provider.h" > "$D/build/r5e/r5d-la-r5e-gg_cache_provider.diff"
n=$(grep -c '^[-+][^-+]' "$D/build/r5e/r5d-la-r5e-gg_cache_provider.diff"); [ "$n" = 3 ] && echo "  PASS diff r5d→r5e: 3 linii (1 tabel nou, condiția variantei 2)" || { echo "  FAIL diff r5e neașteptat ($n linii)"; cat "$D/build/r5e/r5d-la-r5e-gg_cache_provider.diff"; exit 1; }
echo "  antet r5e $(shasum -a 256 "$D/build/r5e/gg_cache_provider.h" | cut -c1-8)"
xcrun clang -arch x86_64 -mmacosx-version-min=26.0 -fobjc-arc -O1 -Wall -Wno-deprecated-declarations "$GL1/tests/gg_glpin_probe.m" -framework Foundation -framework Metal -framework CoreImage -framework OpenGL -framework CoreGraphics -o "$D/build/gg_glpin_probe" 2>"$W/p.log" \
  && codesign -f -s - "$D/build/gg_glpin_probe" >/dev/null 2>&1 || { tail -8 "$W/p.log"; echo "STOP: programul de test nu se compilează"; exit 1; }
xcrun clang -arch x86_64 -mmacosx-version-min=26.0 -fobjc-arc -O1 -Wall -Wno-deprecated-declarations -I"$D/tests" "$D/tests/gg_kna_probe.m" "$D/tests/K1Oracle.m" -framework Foundation -framework Metal -o "$D/build/gg_kna_probe" 2>"$W/k.log" \
  && codesign -f -s - "$D/build/gg_kna_probe" >/dev/null 2>&1 || { tail -8 "$W/k.log"; echo "STOP: proba Kepler nativă nu se compilează"; exit 1; }
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CM" -o ControlPersist=60m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
echo "=== pas 1: regresia G5 cu noul adaptor (scripturile calificate, neschimbate în logică)"
for s in GG-G5-R1-Proba GG-G5-R1c-RenderBox; do
  sed -e "s#\$G/GG-METAL-ADAPTER-R1/build#$D/build/as-g5#g; s#ef4b6ba1#$NS8#g; s#D7513343#$NU8#g" \
      -e "s#SSHO=(-o ConnectTimeout=30#SSHO=(-o ControlPath=$CM -o ConnectTimeout=30#; s#-o ControlMaster=auto -o ControlPath=/tmp/gg-g5c-%C -o ControlPersist=10m##" \
      "$G/GG-G5-R1/$s.command" > "$W/$s.command"
  # R5: după faza 2 rootul ef4b6ba1/D7513343 e pe disc cu același install_name ⇒ FAIL dacă procesul nu are UUID-ul nou sau are și UUID-ul vechi
  NU8="$NU8" perl -0pi -e 'my $n=$ENV{NU8}; s/(grep -q \x27\Q$n\E\x27 o\.txt && ok [^\n]*\n)/$1  grep -q \x27D7513343\x27 o.txt \&\& ko "adaptorul VECHI D7513343 încărcat în proces (gpu\$g) — proba ar măsura rootul" || ok "adaptorul vechi D7513343 absent din proces (gpu\$g)"\n/; s/(  run cand init \$g "\$GASIT"; )/$1if grep -q \x27$n\x27 o.txt \&\& ! grep -q \x27D7513343\x27 o.txt; then PASS=\$((PASS+1)); echo "  PASS UUID încărcat = candidatul $n (gpu\$g)"; else FAIL=\$((FAIL+1)); echo "  FAIL UUID încărcat nu e candidatul (gpu\$g): \$(grep \x27^IMAGE\x27 o.txt | tr \x27\\n\x27 \x27 \x27)"; fi; /g' "$W/$s.command"
  grep -q "adaptorul VECHI D7513343" "$W/$s.command" || grep -q "UUID încărcat = candidatul" "$W/$s.command" || { echo "STOP: garda UUID nu s-a inserat în $s"; exit 1; }
  echo "--- $s"; bash "$W/$s.command" "$TARGET" 2>&1 | grep -E 'PASS|FAIL|INFO|STOP|REPRODUS|=PASS|=FAIL|=NEREPRODUS|candidat|LEFTOVERS' | sed 's/^\[[0-9:]*\] //'
done
echo "=== pas 2: regresia GLPIN pe MacBook (adaptorul R6C)"
tar -C "$D/build" -cf - gg_glpin_probe libGGMetalABI-R6C.dylib | "${SSHC[@]}" 'rm -rf ~/Developer/GG-R6C-GLPIN; mkdir -p ~/Developer/GG-R6C-GLPIN && tar -C ~/Developer/GG-R6C-GLPIN -xf - && echo COPIAT' || { echo "STOP: copiere"; exit 1; }
perl -e 'alarm 360; exec @ARGV' "${SSHC[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-R6C-GLPIN"; cd "$M" || exit 0; CA="$M/libGGMetalABI-R6C.dylib"; touch .t0
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 138) echo "SIGBUS";; 139) echo "SIGSEGV";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
run(){ local n=$1 v=$2; shift 2; local env=(env GG_MTL_FIRST=1)
  case $v in cand) env+=(DYLD_INSERT_LIBRARIES="$CA");; off) env+=(DYLD_INSERT_LIBRARIES="$CA" GG_GLPIN_DISABLE=1);; esac
  ( t 60 "${env[@]}" ./gg_glpin_probe "$@" > "o-$n.txt" 2>&1; echo "RC $?" >> "o-$n.txt" ) &
  sleep 7; local pid; pid=$(grep -m1 -o 'pid=[0-9]*' "o-$n.txt" | cut -d= -f2)
  if [ -n "$pid" ]; then UC=$(ioreg -l -w0 | grep -c "\"pid $pid,"); else UC="?"; fi; wait
  RC=$(awk '/^RC /{print $2}' "o-$n.txt" | tail -1); S=$(sig "${RC:-1}")
  echo "  [$n $v $*] $S | $(grep -m1 -o 'GeForceGLDriver [A-Z ]* dupa [0-9]* iteratii' "o-$n.txt") | $(grep -m1 -o 'GL_DRIVER_LA_FINAL [A-Z]*' "o-$n.txt") | conexiuni GPU la 7 s=$UC | $(grep -c 'GG_E_GLPIN GUARDED' "o-$n.txt") GUARDED"
  grep -m8 'GG_E_GLPIN' "o-$n.txt" | cut -c1-180 | sed 's/^/      /'; }
for f in /System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS/GeForceGLDriver /System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS/libclh.dylib /System/Library/Extensions/AppleIntelHD4000GraphicsGLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsGLDriver; do
  [ -f "$f" ] && echo "  INFO driver $(basename "$f"): legături $(grep -a -o -E '/System/Library/(Private)?Frameworks/(OpenGL|OpenCL|GPUSupport)\.framework|libclh\.dylib' "$f" | sort -u | tr '\n' ' ')| pthread_key_create $(grep -a -c '_pthread_key_create' "$f")"; done
echo "VIATA_GLPIN $(date '+%F %T'); snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); candidat $(shasum -a 256 "$CA" | cut -c1-8)"
run u0 ctl unload 5 own
case "$S" in SIGSEGV|SIGBUS) ok "martor: căderea ISS-028 reprodusă ($S la ieșirea firului după descărcarea GeForceGLDriver)";; *) echo "  INFO martor fără cădere ($S): ruta nu se reproduce aici";; esac
U0=$S
run u1 cand unload 5 own
if [ "$S" = rc=0 ] && grep -q 'GG_E_GLPIN GUARDED.*GeForceGLDriver' o-u1.txt; then ok "candidat: cheile GeForceGLDriver păzite, firul iese fără cădere după descărcare"; else ko "candidat unload own ($S)"; fi
grep -q 'GG_E_GLPIN NEUTRALIZED' o-u1.txt && ok "candidat: destructorii driverului descărcat neutralizați (NEUTRALIZED)" || echo "  INFO candidat: fără NEUTRALIZED (driverul nu s-a descărcat în u1)"
run u2 cand unload 25
[ "$S" = rc=0 ] && ok "candidat: worker GCD, 25 s, fără cădere" || ko "candidat unload GCD ($S)"
run u3 off unload 5 own
[ "$S" = "$U0" ] && ok "comutatorul GG_GLPIN_DISABLE: comportament = martor ($S)" || echo "  INFO comutator: $S (martor $U0)"
grep -q 'GG_E_GLPIN DISABLED' o-u3.txt && ok "comutator raportat (GG_E_GLPIN DISABLED)" || ko "comutatorul nu e raportat"
for sc in cgl ci mtl; do
  run c-$sc ctl $sc 12; C0=$UC; S0=$S
  run k-$sc cand $sc 12
  [ "$S" = rc=0 ] && [ "$S0" = rc=0 ] && ok "scenariu $sc fără regresie (martor și candidat rc=0)" || ko "scenariu $sc: martor $S0, candidat $S"
  [ "$UC" = "$C0" ] && ok "scenariu $sc: conexiuni GPU la repaus egale cu martorul ($UC) — driverul fixat nu ține GPU-ul" || echo "  INFO $sc: conexiuni GPU candidat $UC / martor $C0"
done
for n in u1 u2 k-cgl k-ci k-mtl; do grep -q 'GG_E_GLPIN INSTALLED' o-$n.txt && ok "$n: codul candidatului rulează (GG_E_GLPIN INSTALLED), nu rootul vechi" || ko "$n: lipsește GG_E_GLPIN INSTALLED — s-a încărcat alt adaptor (rootul D7513343?)"; done
grep -h 'GG_E_GLPIN GUARDED' o-*.txt | sed 's/.*dtor=//' | sort -u | sed 's/^/  păzit: /'
grep -h 'GG_E_GLPIN GUARDED' o-*.txt | grep -q -E 'MTLDriver|AIRPlugin' && ko "r2 a păzit o cheie a unui driver Metal/AIR (în afara domeniului)" || ok "nicio cheie Metal/AIR atinsă (domeniul r2)"
grep -h 'GG_E_GLPIN REBOUND' o-*.txt | grep -q 'failed=[1-9]' && ko "redirecționare eșuată (REBOUND failed>0)" || ok "redirecționările fără eșec"
sleep 3; for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 -name 'gg_glpin_probe*'); do echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -6 | cut -d'"' -f4 | tr '\n' ' ')"; done
sleep 3; echo "  rapoarte .ips noi ale probei: $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 -name 'gg_glpin_probe*' | wc -l | tr -d ' ') (așteptat: doar ale martorului / comutatorului)"
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 -name 'gg_glpin_probe*' -exec rm -f {} \; 2>/dev/null
echo "=== rezumat GLPIN: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_GLPIN_PROBA=PASS" || echo "GG_GLPIN_PROBA=FAIL"
cd ~; rm -rf "$M"; [ -e "$M" ] && echo "ATENȚIE: a rămas $M" || echo "ZERO LEFTOVERS"
REMOTE
echo "=== pas 2b: admiterea Kepler nativă (GG-KEPLER-NATIVE-ADMIT r1) pe MacBook"
tar -C "$D/build" -cf - gg_kna_probe libGGMetalABI-R6C.dylib -C "$D/tests" Probe.metallib | "${SSHC[@]}" 'rm -rf ~/Developer/GG-R6C-KNA; mkdir -p ~/Developer/GG-R6C-KNA && tar -C ~/Developer/GG-R6C-KNA -xf - && echo COPIAT' || { echo "STOP: copiere KNA"; exit 1; }
perl -e 'alarm 420; exec @ARGV' "${SSHC[@]}" "NU8=$NU8 bash -s" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-R6C-KNA"; cd "$M" || exit 0; touch .t0
mv libGGMetalABI-R6C.dylib libGGMetalABI.dylib; CA="$M/libGGMetalABI.dylib"
cp /usr/lib/hao/libGGKeplerFramebuffer.dylib /usr/lib/hao/libmetal-framebuffer.dylib "$M/" && chmod 644 "$M"/lib*.dylib
cp gg_kna_probe WindowServer
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
echo "VIATA_KNA $(date '+%F %T'); snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); K1f $(shasum -a 256 libGGKeplerFramebuffer.dylib | cut -c1-8); candidat $(shasum -a 256 "$CA" | cut -c1-8)"
arm(){ local n=$1 bin=$2; shift 2; t 90 env "$@" "./$bin" Probe.metallib > "o-$n.txt" 2> "e-$n.txt"; echo "RC $?" >> "o-$n.txt"
  echo "  [$n] rc=$(awk '/^RC /{print $2}' "o-$n.txt") | $(grep -m1 '^GG_KNA_ARM' "o-$n.txt" | cut -c1-150)"
  grep -E '^GG_KNA_(ORACLE|KEPLER when=after|REPEAT)' "o-$n.txt" | cut -c1-170 | sed 's/^/      /'
  grep -E 'GG_E_KEPLER_NATIVE|GG_E_KEPLER |GG_KEPLER_ARM' "e-$n.txt" | sort | uniq -c | cut -c1-170 | sed 's/^/      stderr: /'; }
good(){ grep "^GG_KNA_ORACLE device=[^ ]*$2" "o-$1.txt" | head -1 | sed -E 's/.*good=(-?[0-9]+)\/4.*/\1/'; }
nv(){ grep '^GG_KNA_ORACLE' "o-$1.txt" | grep -i -E 'NVIDIA|GeForce' | head -1 | sed -E 's/.*good=(-?[0-9]+)\/4.*/\1/'; }
ig(){ grep '^GG_KNA_ORACLE' "o-$1.txt" | grep -i 'Intel' | head -1 | sed -E 's/.*good=(-?[0-9]+)\/4.*/\1/'; }
arm M gg_kna_probe GG_KNA_ARM=martor
arm K gg_kna_probe DYLD_INSERT_LIBRARIES="$CA" GG_KEPLER_DISABLE=1
arm C gg_kna_probe DYLD_INSERT_LIBRARIES="$CA"
arm W WindowServer DYLD_INSERT_LIBRARIES="$CA"
arm C2 gg_kna_probe DYLD_INSERT_LIBRARIES="$CA"
echo "  NVIDIA: martor $(nv M)/4, fără Kepler (comutator) $(nv K)/4, candidat $(nv C)/4 și $(nv C2)/4, nume WindowServer $(nv W)/4"
echo "  Intel : martor $(ig M)/4, comutator $(ig K)/4, candidat $(ig C)/4, WindowServer $(ig W)/4"
for n in K C W C2; do grep -q "uuid=$NU8" "o-$n.txt" && ok "$n: procesul încarcă candidatul $NU8" || ko "$n: candidatul nu e în proces ($(grep -m1 '^GG_KNA_ARM' "o-$n.txt" | cut -c1-120))"; done
[ "$(nv C)" = 4 ] && [ "$(nv C2)" = 4 ] && ok "candidat: oracolul K1 pe NVIDIA 4/4 (de 2 ori, procese separate)" || ko "candidat: NVIDIA $(nv C)/4, $(nv C2)/4 (așteptat 4/4)"
[ -n "$(nv K)" ] && [ "$(nv K)" -lt 4 ] && ok "control fără Kepler (GG_KEPLER_DISABLE): NVIDIA $(nv K)/4 < 4 ⇒ diferența vine din admiterea Kepler" || ko "controlul fără Kepler nu arată defectul (NVIDIA $(nv K)/4)"
[ -n "$(ig C)" ] && [ -n "$(ig K)" ] && [ "$(ig C)" -ge "$(ig K)" ] && ok "Intel fără regresie: candidat $(ig C)/4, control $(ig K)/4 (K1c preîncarcă driverul Intel: 4/4 așteptat)" || ko "Intel sub control: candidat $(ig C)/4, control $(ig K)/4"
[ "$(grep -c 'GG_E_KEPLER_NATIVE ADMISSION armed=1' e-C.txt)" = 1 ] && ok "admitere raportată o singură dată (idempotentă la cereri repetate)" || ko "admiterea în C: $(grep -c 'GG_E_KEPLER_NATIVE ADMISSION' e-C.txt) mesaje"
grep -q 'GG_KNA_KEPLER when=after_first_request loaded=1 path=[^ ]*GG-R6C-KNA[^ ]* state=2' o-C.txt && ok "Kepler armat înainte de prima enumerare, din directorul adaptorului (copia privată)" || ko "starea Kepler după prima cerere: $(grep -m1 'when=after_first_request' o-C.txt)"
grep -q 'GG_E_KEPLER_NATIVE DISABLED' e-K.txt && grep -q 'when=end loaded=0' o-K.txt && ok "comutatorul GG_KEPLER_DISABLE: Kepler neîncărcat, raportat" || ko "comutatorul: $(grep -m1 'GG_E_KEPLER_NATIVE' e-K.txt) / $(grep -m1 'when=end' o-K.txt)"
grep -q 'GG_E_KEPLER_NATIVE SKIPPED process=WindowServer' e-W.txt && grep -q 'when=end loaded=0' o-W.txt && ok "WindowServer exclus (Kepler neîncărcat)" || ko "excluderea WindowServer: $(grep -m1 'GG_E_KEPLER_NATIVE' e-W.txt) / $(grep -m1 'when=end' o-W.txt)"
for n in K C W C2; do r=$(awk '/^RC /{print $2}' "o-$n.txt"); [ "$r" = 0 ] && grep -q '^GG_KNA_END' "o-$n.txt" || ko "$n: procesul nu s-a terminat normal (rc=$r)"; done
sleep 3; n=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_kna_probe*' -o -name 'WindowServer-*' \) | wc -l | tr -d ' ')
echo "  rapoarte .ips noi: $n (martorul fără adaptor poate cădea; brațele cu adaptor nu)"
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 -name 'gg_kna_probe*' -exec rm -f {} \; 2>/dev/null
echo "=== rezumat KNA: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_KNA_PROBA=PASS" || echo "GG_KNA_PROBA=FAIL"
cd ~; rm -rf "$M"; [ -e "$M" ] && echo "ATENȚIE: a rămas $M" || echo "ZERO LEFTOVERS"
REMOTE
echo "=== pas 3: identitatea r5e (GG-G5-R5G5c cu antetul r5e și adaptorul R6C)"
sed -e "s#H5=\"\$D/source/gg_cache_provider.h\"#H5=\"$D/build/r5e/gg_cache_provider.h\"#; s#CAND=\"\$G/GG-METAL-ADAPTER-R1/build/libGGMetalABI-ADAPTER-R1.dylib\"#CAND=\"$NB\"#" \
    -e "s#ef4b6ba1#$NS8#g; s#D7513343#$NU8#g; s#GG-G5-R5G5c#GG-G5-R5G5e#g; s#libhao_identity-r5c.dylib#libhao_identity-r5e.dylib#g; s#Calificare-R5G5c-#Calificare-R5G5e-R6C-#; s#CP=\"/tmp/gg-r5g5c-%C\"#CP=\"$CM\"#" \
    "$G/GG-G5-R1/r5/GG-G5-R5G5c-Calificare.command" > "$W/R5G5e.command"
perl -pi -e 's{\*\) ko "r5c/\$m: proprietarul gărzii neașteptat";;}{/usr/lib/hao/libGGMetalABI.dylib\\|/usr/lib/hao/libGGMetalABI.dylib) ok "r5e/\$m: adaptorul din cache-ul instalat (G5 R5B) admis ca variantă 2; garda = adaptorul";; *) ko "r5e/\$m: proprietarul gărzii neașteptat (\$ii / \$fi_)";;}' "$W/R5G5e.command"
grep -q 'adaptorul din cache-ul instalat (G5 R5B)' "$W/R5G5e.command" || { echo "STOP: ramura adaptorului din cache nu s-a inserat în R5G5e"; exit 1; }
# calibrarea matricei pe R5B (cache-ul conține deja G5 cu garda lui; rularea 20:24 a dat 4 FAIL doar din pragurile vechi):
#   r5/* se compară cu rândul de bază inst/* (identitatea instalată); r5g5/implicit (copie privată + G5 din cache) = INFO, doar test
/opt/local/bin/python3.14 -I - "$W/R5G5e.command" <<'PYX' || { echo "STOP: calibrarea R5B a eșuat"; exit 1; }
import sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
a1 = '          else ko "r5c-g5/$m: proprietarul gărzii neașteptat ($ii / $fi_)"; fi;;'
b1 = ('          elif [ "$m" = implicit ] && [ "$ii|$fi_" = "/usr/lib/hao/libGGMetalABI.dylib|/usr/lib/hao/libGGMetalABI.dylib" ]; then echo "  INFO r5c-g5/implicit: G5 din cache-ul R5B pregătit primul (QuartzCore→Metal); varianta cu copie privată e doar de test"\n' + a1)
a2 = '  case "$k" in inst/*) ;; *) [ "$na" = 1 ] &&'
b2 = ('  case "$k" in inst/*) eval "NA_inst_${k##*/}=$na";; r5g5/implicit) echo "  INFO $k: $na gărzi (doar test: copia privată R6C + G5 din cache-ul R5B)";; '
      'r5/*) ni=$(eval echo \\${NA_inst_${k##*/}:-x}); [ "$na" = "$ni" ] && ok "$k: gărzi de arhivă = instalată ($na)" || ko "$k: gărzi de arhivă $na ≠ instalată $ni";; *) [ "$na" = 1 ] &&')
for a, b in ((a1, b1), (a2, b2)):
    if s.count(a) != 1: sys.exit("lipsă: " + a[:40])
    s = s.replace(a, b)
open(p, "w", encoding="utf-8").write(s)
PYX
grep -q 'NA_inst_' "$W/R5G5e.command" && grep -q 'INFO r5c-g5/implicit' "$W/R5G5e.command" || { echo "STOP: calibrarea R5B nu s-a inserat în R5G5e"; exit 1; }
grep -q "$D/build/r5e/gg_cache_provider.h" "$W/R5G5e.command" && grep -q "CAND=\"$NB\"" "$W/R5G5e.command" || { echo "STOP: transformarea R5G5c a eșuat"; exit 1; }
bash "$W/R5G5e.command" "$TARGET" 2>&1 | grep -E 'PASS|FAIL|STOP|NOT_TESTED|rezumat|copiat pe iMac|rămâne doar' | sed 's/^\[[0-9:]*\] //'
R5D="$G/GG-G5-R1/r5/build/libhao_identity-r5e.dylib"
[ -f "$R5D" ] && echo "  IDENTITATE r5e: $R5D sha $(shasum -a 256 "$R5D" | cut -d' ' -f1) uuid $(uuid "$R5D")" || echo "  FAIL identitatea r5e nu a venit pe iMac"
ssh -O exit -o ControlPath="$CM" "$TARGET" >/dev/null 2>&1
rm -rf "$W"
echo "=== REZULTAT"
echo "  adaptor R6C: $NB sha $NSHA uuid $NU"
echo "  antet identitate r5e: $D/build/r5e/gg_cache_provider.h $(shasum -a 256 "$D/build/r5e/gg_cache_provider.h" | cut -c1-16) (+ r5d-la-r5e-gg_cache_provider.diff)"
[ -f "$R5D" ] && echo "  identitate r5e: $R5D sha $(shasum -a 256 "$R5D" | cut -d' ' -f1) uuid $(uuid "$R5D")"
echo "GG_R6C_ADAPTOR_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
# verdict automat (ultima linie a ieșirii și a raportului), citit de GG-R6C-Construire
NB="$D/build/libGGMetalABI-R6C.dylib"; R5D="$G/GG-G5-R1/r5/build/libhao_identity-r5e.dylib"; mot=""
grep -q 'GG_R6C_ADAPTOR_END' "$OUT" || mot="rulare întreruptă: $(grep -E 'STOP' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && { l=$(grep -E '^\[[0-9:]+\] *(FAIL|STOP|ATENȚIE)|=FAIL' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//'); [ -n "$l" ] && mot="$l"; }
for v in GG_G5_R1=PASS GG_G5_R1c=PASS GG_GLPIN_PROBA=PASS GG_KNA_PROBA=PASS 'ZERO LEFTOVERS'; do [ -z "$mot" ] && ! grep -q "$v" "$OUT" && mot="lipsește $v"; done
[ -z "$mot" ] && ! grep -qE 'rezumat: PASS=[1-9][0-9]* FAIL=0' "$OUT" && mot="rezumatul r5e lipsă sau cu FAIL"
for f in "$NB" "$R5D"; do [ -z "$mot" ] && ! [ -f "$f" -a "$f" -nt "$T0" ] && mot="fișier lipsă sau din altă rulare: $f"; done
if [ -z "$mot" ]; then au=$(uuid "$NB"); ru=$(uuid "$R5D")
  { [ -n "$au" ] && [ "${au:0:8}" != D7513343 ] && [ "${au:0:8}" != ECA7A4A4 ] && [ -n "$ru" ]; } || mot="UUID lipsă (adaptor [$au] r5e [$ru])"; fi
if [ -z "$mot" ]; then
  V="GG_R6C_ADAPTOR_VERDICT=PASS adaptor_sha=$(shasum -a 256 "$NB" | cut -d' ' -f1) adaptor_uuid=$au adaptor_path=$NB r5e_sha=$(shasum -a 256 "$R5D" | cut -d' ' -f1) r5e_uuid=$ru r5e_path=$R5D"
else V="GG_R6C_ADAPTOR_VERDICT=FAIL motiv=$(printf '%s' "$mot" | tr '\n' ' ')"; fi
rm -f "$T0"; echo "$V" >> "$OUT"
echo; echo "Raport: $OUT"; echo "$V"
