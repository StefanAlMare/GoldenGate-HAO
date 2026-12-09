#!/bin/bash
# GG-GLPIN-R2-Calificare — construire + calificare PRIVATĂ a adaptorului G5+GLPIN r2 (garda destructorilor TSD) și a identității r5d (cererea firului R5, 08.12).
# Ținta: găsită prin GG-RETEA/gg-macbook.sh; toate conexiunile (inclusiv scripturile G5 rulate) trec prin conexiunea comună $CM, deschisă cu HostKeyAlias.
# NIMIC INSTALAT: /usr/lib/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă (conexiune comună).
#   pas 0 (iMac, ≤2 min)  construiește adaptorul din GG-GLPIN-R1/source (aceeași rețetă ca ef4b6ba1) → sha, UUID; exporturi/dependențe/install_name/__interpose = ef4b6ba1;
#                          generează antetul identității r5d (admite și noul UUID ca variantă 2) + diff față de r5c
#   pas 1 (≤5 min)        regresia G5: GG-G5-R1 (matricea pe ambele GPU) și GG-G5-R1c (arhiva RenderBox reală), rulate neschimbate cu noul adaptor
#   pas 2 (≤4 min)        GLPIN: martor reproduce căderea ISS-028 (dlclose forțat GeForceGLDriver + ieșirea firului); candidatul: driver fixat, fără cădere;
#                          (r2: cheile driverului păzite, destructorii neutralizați la descărcare; driverul se poate descărca)
#                          comutatorul GG_GLPIN_DISABLE; scenariile normale cgl/ci/mtl fără regresie; conexiunile GPU ținute la repaus = ca la martor
#   R5 (14:10): după faza 2 rootul ef4b6ba1/D7513343 are același install_name ⇒ FAIL dacă procesul nu încarcă UUID-ul nou (IMAGE) sau încarcă și D7513343.
#   pas 3 (≤15 min)       identitatea r5d: GG-G5-R5G5c rulată neschimbată cu antetul r5d și noul adaptor (36 de verificări), r5d copiată pe iMac
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-GLPIN-R1"; S=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte" "$D/build/as-g5" "$D/build/r5d" "$D/tmp"; OUT="$D/rapoarte/GLPIN-R2-$S.txt"
G5="$G/GG-METAL-ADAPTER-R1/build/libGGMetalABI-ADAPTER-R1.dylib"; H5="$G/GG-G5-R1/r5/source/gg_cache_provider.h"
CM="/tmp/gg-glpin-cm"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
uuid(){ dwarfdump --uuid "$1" 2>/dev/null | awk '{print $2; exit}'; }
T0="$D/tmp/.start-$S"; touch "$T0"; sleep 1
{
# MacBook-ul prin sursa comună GG-RETEA (DHCP: adresa se poate schimba; identitatea = cheia de gazdă cunoscută, HostKeyAlias)
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSHC=(ssh -o ControlPath="$CM" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 "$TARGET")
echo "GG_GLPIN_R2 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 0: construire (iMac)"
for f in "$D/source/adapter.m" "$D/source/gl_tsd_pin.h" "$D/source/native_demand.c" "$D/tests/gg_glpin_probe.m" "$G5" "$H5" \
         "$G/GG-G5-R1/GG-G5-R1-Proba.command" "$G/GG-G5-R1/GG-G5-R1c-RenderBox.command" "$G/GG-G5-R1/r5/GG-G5-R5G5c-Calificare.command"; do
  [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
[ "$(shasum -a 256 "$G5" | cut -c1-8)" = ef4b6ba1 ] || { echo "STOP: referința G5 nu e ef4b6ba1"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; exit 1; }
echo "toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
echo "surse: adapter.m $(shasum -a 256 "$D/source/adapter.m" | cut -c1-8), gl_tsd_pin.h $(shasum -a 256 "$D/source/gl_tsd_pin.h" | cut -c1-8)"
W="$D/tmp/w-$S"; mkdir -p "$W"; cp "$D/source/"*.h "$D/source/adapter.m" "$D/source/native_demand.c" "$W/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
( cd "$W" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$W/cand.dylib" ) 2>"$W/c.log" \
  && codesign -f -s - "$W/cand.dylib" >/dev/null 2>&1 || { tail -12 "$W/c.log"; echo "STOP: adaptorul nu se compilează"; exit 1; }
NB="$D/build/libGGMetalABI-G5-GLPIN.dylib"; cp "$W/cand.dylib" "$NB"; cp "$NB" "$D/build/as-g5/libGGMetalABI-ADAPTER-R1.dylib"
NSHA=$(shasum -a 256 "$NB" | cut -d' ' -f1); NS8=${NSHA:0:8}; NU=$(uuid "$NB"); NU8=${NU:0:8}
echo "  CANDIDAT sha $NSHA uuid $NU $(stat -f %z "$NB") B"
[ -n "$NU" ] && [ "$NU8" != D7513343 ] || { echo "STOP: UUID lipsă sau identic cu G5"; exit 1; }
nm -gU "$G5" | awk '{print $3}' | sort > "$W/e0"; nm -gU "$NB" | awk '{print $3}' | sort > "$W/e1"
cmp -s "$W/e0" "$W/e1" && echo "  PASS exporturi identice cu ef4b6ba1 ($(wc -l < "$W/e0" | tr -d ' '); ef4b6ba1 ⊇ BAC8CC00 calificat)" || echo "  FAIL exporturi: $(diff "$W/e0" "$W/e1" | tr '\n' ' ')"
d0=$(otool -L "$G5" | tail -n +2 | awk '{print $1}' | tr '\n' ' '); d1=$(otool -L "$NB" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
[ "$d0" = "$d1" ] && echo "  PASS dependențe + install_name identice: $d1" || echo "  FAIL dependențe: G5 [$d0] candidat [$d1]"
i0=$(otool -s __DATA __interpose "$G5" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$NB" | tail -n +3 | wc -l | tr -d ' ')
[ "$i0" = "$i1" ] && [ "$i1" != 0 ] && echo "  PASS __interpose aceeași dimensiune ($i1 rânduri)" || echo "  FAIL __interpose G5 $i0 / candidat $i1"
strings -a "$NB" | grep -q 'GG_E_GLPIN INSTALLED' && echo "  PASS marcajul GLPIN prezent" || echo "  FAIL marcajul GLPIN lipsește"
echo "=== pas 0b: antetul identității r5d (variantă 2 și pentru $NU)"
HX=$(echo "$NU" | tr -d '-' | tr 'A-F' 'a-f' | sed 's/../0x&,/g; s/,$//')
perl -pe 'BEGIN{$hx=shift} if(/static const unsigned char expected_g5\[16\]/){ print; $_="    static const unsigned char expected_g5_glpin[16]={$hx}; /* r5d: G5 + GLPIN r2, aceeași gardă de arhivă */\n"; } s/if \(!memcmp\(u,expected_g5,16\)\) \{atomic_store\(&gg_cache_variant,2\);return true;\}/if (!memcmp(u,expected_g5,16) || !memcmp(u,expected_g5_glpin,16)) {atomic_store(&gg_cache_variant,2);return true;}/' "$HX" "$H5" > "$D/build/r5d/gg_cache_provider.h"
diff -u "$H5" "$D/build/r5d/gg_cache_provider.h" > "$D/build/r5d/r5c-la-r5d-gg_cache_provider.diff"
n=$(grep -c '^[-+][^-+]' "$D/build/r5d/r5c-la-r5d-gg_cache_provider.diff"); [ "$n" = 3 ] && echo "  PASS diff r5c→r5d: 3 linii (1 tabel nou, condiția variantei 2)" || { echo "  FAIL diff r5d neașteptat ($n linii)"; cat "$D/build/r5d/r5c-la-r5d-gg_cache_provider.diff"; exit 1; }
echo "  antet r5d $(shasum -a 256 "$D/build/r5d/gg_cache_provider.h" | cut -c1-8)"
xcrun clang -arch x86_64 -mmacosx-version-min=26.0 -fobjc-arc -O1 -Wall -Wno-deprecated-declarations "$D/tests/gg_glpin_probe.m" -framework Foundation -framework Metal -framework CoreImage -framework OpenGL -framework CoreGraphics -o "$D/build/gg_glpin_probe" 2>"$W/p.log" \
  && codesign -f -s - "$D/build/gg_glpin_probe" >/dev/null 2>&1 || { tail -8 "$W/p.log"; echo "STOP: programul de test nu se compilează"; exit 1; }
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
echo "=== pas 2: GLPIN pe MacBook"
tar -C "$D/build" -cf - gg_glpin_probe libGGMetalABI-G5-GLPIN.dylib | "${SSHC[@]}" 'rm -rf ~/Developer/GG-GLPIN-R2; mkdir -p ~/Developer/GG-GLPIN-R2 && tar -C ~/Developer/GG-GLPIN-R2 -xf - && echo COPIAT' || { echo "STOP: copiere"; exit 1; }
perl -e 'alarm 360; exec @ARGV' "${SSHC[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-GLPIN-R2"; cd "$M" || exit 0; CA="$M/libGGMetalABI-G5-GLPIN.dylib"; touch .t0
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
echo "=== pas 3: identitatea r5d (GG-G5-R5G5c cu antetul r5d și noul adaptor)"
sed -e "s#H5=\"\$D/source/gg_cache_provider.h\"#H5=\"$D/build/r5d/gg_cache_provider.h\"#; s#CAND=\"\$G/GG-METAL-ADAPTER-R1/build/libGGMetalABI-ADAPTER-R1.dylib\"#CAND=\"$NB\"#" \
    -e "s#ef4b6ba1#$NS8#g; s#D7513343#$NU8#g; s#GG-G5-R5G5c#GG-G5-R5G5d#g; s#libhao_identity-r5c.dylib#libhao_identity-r5d.dylib#g; s#Calificare-R5G5c-#Calificare-R5G5d-GLPIN-#; s#CP=\"/tmp/gg-r5g5c-%C\"#CP=\"$CM\"#" \
    "$G/GG-G5-R1/r5/GG-G5-R5G5c-Calificare.command" > "$W/R5G5d.command"
perl -pi -e 's{\*\) ko "r5c/\$m: proprietarul gărzii neașteptat";;}{/usr/lib/hao/libGGMetalABI.dylib\\|/usr/lib/hao/libGGMetalABI.dylib) ok "r5d/\$m: rootul G5 de pe disc (după faza 2) admis ca variantă 2; garda = adaptorul";; *) ko "r5d/\$m: proprietarul gărzii neașteptat (\$ii / \$fi_)";;}' "$W/R5G5d.command"
grep -q 'rootul G5 de pe disc (după faza 2)' "$W/R5G5d.command" || { echo "STOP: ramura post-faza-2 nu s-a inserat în R5G5d"; exit 1; }
grep -q "$D/build/r5d/gg_cache_provider.h" "$W/R5G5d.command" && grep -q "CAND=\"$NB\"" "$W/R5G5d.command" || { echo "STOP: transformarea R5G5c a eșuat"; exit 1; }
bash "$W/R5G5d.command" "$TARGET" 2>&1 | grep -E 'PASS|FAIL|STOP|NOT_TESTED|rezumat|copiat pe iMac|rămâne doar' | sed 's/^\[[0-9:]*\] //'
R5D="$G/GG-G5-R1/r5/build/libhao_identity-r5d.dylib"
[ -f "$R5D" ] && echo "  IDENTITATE r5d: $R5D sha $(shasum -a 256 "$R5D" | cut -d' ' -f1) uuid $(uuid "$R5D")" || echo "  FAIL identitatea r5d nu a venit pe iMac"
ssh -O exit -o ControlPath="$CM" "$TARGET" >/dev/null 2>&1
rm -rf "$W"
echo "=== REZULTAT"
echo "  adaptor G5+GLPIN: $NB sha $NSHA uuid $NU"
echo "  antet identitate r5d: $D/build/r5d/gg_cache_provider.h $(shasum -a 256 "$D/build/r5d/gg_cache_provider.h" | cut -c1-16) (+ r5c-la-r5d-gg_cache_provider.diff)"
[ -f "$R5D" ] && echo "  identitate r5d: $R5D sha $(shasum -a 256 "$R5D" | cut -d' ' -f1) uuid $(uuid "$R5D")"
echo "GG_GLPIN_R2_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
# verdict automat, citit de GG-R5-Dupa-Faza2 (ultima linie a ieșirii și a raportului)
NB="$D/build/libGGMetalABI-G5-GLPIN.dylib"; R5D="$G/GG-G5-R1/r5/build/libhao_identity-r5d.dylib"; mot=""
grep -q 'GG_GLPIN_R2_END' "$OUT" || mot="rulare întreruptă: $(grep -E 'STOP' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && { l=$(grep -E '^\[[0-9:]+\] *(FAIL|STOP|ATENȚIE)|=FAIL' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//'); [ -n "$l" ] && mot="$l"; }
for v in GG_G5_R1=PASS GG_G5_R1c=PASS GG_GLPIN_PROBA=PASS 'ZERO LEFTOVERS'; do [ -z "$mot" ] && ! grep -q "$v" "$OUT" && mot="lipsește $v"; done
[ -z "$mot" ] && ! grep -qE 'rezumat: PASS=[1-9][0-9]* FAIL=0' "$OUT" && mot="rezumatul r5d lipsă sau cu FAIL"
for f in "$NB" "$R5D"; do [ -z "$mot" ] && ! [ -f "$f" -a "$f" -nt "$T0" ] && mot="fișier lipsă sau din altă rulare: $f"; done
if [ -z "$mot" ]; then au=$(uuid "$NB"); ru=$(uuid "$R5D")
  { [ -n "$au" ] && [ "${au:0:8}" != D7513343 ] && [ -n "$ru" ]; } || mot="UUID lipsă (adaptor [$au] r5d [$ru])"; fi
if [ -z "$mot" ]; then
  V="GG_GLPIN_R2_VERDICT=PASS adaptor_sha=$(shasum -a 256 "$NB" | cut -d' ' -f1) adaptor_uuid=$au adaptor_path=$NB r5d_sha=$(shasum -a 256 "$R5D" | cut -d' ' -f1) r5d_uuid=$ru r5d_path=$R5D"
else V="GG_GLPIN_R2_VERDICT=FAIL motiv=$(printf '%s' "$mot" | tr '\n' ' ')"; fi
rm -f "$T0"; echo "$V" >> "$OUT"
echo; echo "Raport: $OUT"; echo "$V"
