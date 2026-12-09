#!/bin/bash
# GG-S2-Calificare r2 — recalificarea PRIVATĂ a etapei 2 după FAIL-ul din 09.12 12:49 (S2-Calificare-20261209-124925).
# NIMIC INSTALAT: /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo,
# o singură parolă. Pe MacBook se lucrează doar în ~/Developer/GG-S2-*, șterse la final (se păstrează doar pe iMac).
# Se reia doar ce a căzut sau ce s-a schimbat:
#   pas 0 (iMac, ≤2 min)  adaptorul S2 = R6C + GG-LEGACY-GL-TSD-GUARD r4 (gl_tsd_pin.h: doar trie-ul; rescrierea r2 a
#                         pointerilor altor imagini scoasă: din cache-ul R6E nu putea scrie, REBOUND failed=1/2);
#                         simularea trie-ului r2 (nu se mai reapelează singură); antetul r5f pentru noul UUID
#   pas 1 (≤2 min)        garda r4: martor / r4 în condiția camerei / r4 cu Metal întâi / comutator / WindowServer.
#                         Nu se reiau: u8 (GCD) și scenariile cgl/ci/mtl, trecute la 12:49 pe aceeași cale trie (cod identic)
#   pas 2 (≤3 min)        identitatea r5f pentru noul UUID (rețeta r5e reprodusă, ca la 12:52)
#   pas 3 (≤15 min)       libhao S2: DOAR date despre căderea Preview a candidatului (12:57, semnal 11 după 16 s):
#                         raportul .ips rămas, o rulare nouă cu stderr păstrat (raportul HAO al căderii), izolare
#                         front-end / 07 / 08 doar dacă recade; importurile USD ale Preview. Contractele libhao
#                         (C/ObjC/07) au trecut la 12:55 și nu se reiau; libhao nu intră în verdictul de construire.
# Linia finală: GG_S2_CALIFICARE_VERDICT=PASS|FAIL adaptor_sha= adaptor_uuid= r5f_sha= (citită de GG-S2-Construire).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; GL1="$G/GG-GLPIN-R1"; R6="$G/GG-R6C"; S=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte" "$D/build/r5f" "$D/tmp"; OUT="$D/rapoarte/S2-Calificare-$S.txt"; DD="$D/rapoarte/S2-date-$S"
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
echo "GG_S2_CALIFICARE r2 start $(date '+%F %T') țintă $TARGET (reia FAIL-ul din S2-Calificare-20261209-124925)"
echo "=== pas 0: intrări și construire (iMac)"
for f in "$D/adapter/adapter.m" "$D/adapter/gl_tsd_pin.h" "$D/adapter/native_demand.c" "$D/tests/gg_trie_sim.c" "$GL1/tests/gg_glpin_probe.m" \
         "$REF" "$H5E" "$P1" "$P6" "$P7" "$P8" "$I5" "$K/archive_guard.h" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$REF" ea40049d; pin "$H5E" d5880bc6; pin "$D/adapter/gl_tsd_pin.h" f3792863; pin "$D/tests/gg_trie_sim.c" 3e8fe402
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P1" cbd62708; pin "$I5" fccdf91f; pin "$GL1/tests/gg_glpin_probe.m" 800ac779
n=0; for f in "$R6/adapter/"*; do b=$(basename "$f"); [ "$b" = gl_tsd_pin.h ] && continue
  cmp -s "$f" "$D/adapter/$b" || { echo "  FAIL sursa $b diferă de R6C"; n=$((n+1)); }; done
[ "$(ls "$D/adapter" | wc -l | tr -d ' ')" = "$(ls "$R6/adapter" | wc -l | tr -d ' ')" ] || { echo "  FAIL alt număr de surse decât R6C"; n=$((n+1)); }
[ $n = 0 ] && echo "  PASS sursele adaptorului = R6C, mai puțin gl_tsd_pin.h (r2 f5fa5345 → r4 f3792863): domeniul schimbării = garda GL"
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; exit 1; }
echo "toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
W="$D/tmp/w-$S"; mkdir -p "$W"; cp "$D/adapter/"*.h "$D/adapter/adapter.m" "$D/adapter/native_demand.c" "$W/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
( cd "$W" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$W/cand.dylib" ) 2>"$W/c.log" \
  && codesign -f -s - "$W/cand.dylib" >/dev/null 2>&1 || { tail -12 "$W/c.log"; echo "STOP: adaptorul nu se compilează"; exit 1; }
cp "$W/cand.dylib" "$NB"; NSHA=$(shasum -a 256 "$NB" | cut -d' ' -f1); NU=$(uuid "$NB"); NU8=${NU:0:8}
echo "  CANDIDAT S2 sha $NSHA uuid $NU $(stat -f %z "$NB") B"
case "$NU8" in ""|D7513343|ECA7A4A4|41549E3B|988A1EED) echo "STOP: UUID lipsă sau identic cu un adaptor vechi (988A1EED = S2 r3 necalificat)"; exit 1;; esac
nm -gU "$REF" | awk '{print $3}' | sort > "$W/e0"; nm -gU "$NB" | awk '{print $3}' | sort > "$W/e1"
{ cat "$W/e0"; echo _gg_glpin_pthread_key_create; echo _gg_glpin_pthread_key_delete; } | sort > "$W/e0x"
cmp -s "$W/e0x" "$W/e1" && echo "  PASS exporturi = R6C ea40049d + _gg_glpin_pthread_key_create/_delete ($(wc -l < "$W/e1" | tr -d ' '))" || echo "  FAIL exporturi: $(diff "$W/e0x" "$W/e1" | tr '\n' ' ')"
d0=$(otool -L "$REF" | tail -n +2 | awk '{print $1}' | tr '\n' ' '); d1=$(otool -L "$NB" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
[ "$d0" = "$d1" ] && echo "  PASS dependențe + install_name identice cu R6C: $d1" || echo "  FAIL dependențe: R6C [$d0] S2 [$d1]"
i0=$(otool -s __DATA __interpose "$REF" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$NB" | tail -n +3 | wc -l | tr -d ' ')
[ "$i1" = "$i0" ] && echo "  PASS __interpose neschimbat ($i1 rânduri): r4 nu adaugă interpunere, intră prin trie" || echo "  FAIL __interpose R6C $i0 / S2 $i1"
strings -a "$NB" | grep -q 'GG_E_GLPIN INSTALLED r4 trie' && echo "  PASS marcajul GLPIN r4 prezent" || echo "  FAIL marcajul GLPIN r4 lipsește"
if strings -a "$REF" | grep -q 'GG_E_GLPIN REBOUND' && ! strings -a "$NB" | grep -q 'GG_E_GLPIN REBOUND'; then echo "  PASS r4: rescrierea pointerilor altor imagini (REBOUND) nu mai există în adaptor (în R6C exista)"
else echo "  FAIL r4: codul REBOUND încă prezent sau R6C de referință neașteptat"; fi
echo "  INFO importuri R6C→S2 (- scos, + nou): $(comm -3 <(nm -u "$REF" | sort -u) <(nm -u "$NB" | sort -u) | awk '{ if ($0 ~ /^\t/) { sub(/^\t/, ""); printf "+%s ", $0 } else printf "-%s ", $0 }')"
strings -a "$NB" | grep -q 'GG_E_KEPLER_NATIVE ADMISSION' && echo "  PASS admiterea Kepler nativă prezentă (neschimbată)" || echo "  FAIL marcajul Kepler nativ lipsește"
nm -gU "$NB" | grep -q -E 'gg_metal_abi_kepler_admit|gg_glpin_key_create$' && echo "  FAIL funcție internă exportată" || echo "  PASS funcțiile interne rămân ascunse (doar cele 2 ținte noi exportate)"
echo "=== pas 0b: antetul identității r5f (admite și $NU; păstrează BAC8CC00, D7513343, ECA7A4A4, 41549E3B)"
HX=$(echo "$NU" | tr -d '-' | tr 'A-F' 'a-f' | sed 's/../0x&,/g; s/,$//')
perl -pe 'BEGIN{$hx=shift} if(/static const unsigned char expected_r6c\[16\]/){ print; $_="    static const unsigned char expected_s2[16]={$hx}; /* r5f: S2 = R6C + GLPIN r4 (GG-LEGACY-GL-TSD-GUARD r4, doar trie) */\n"; } s/\|\| !memcmp\(u,expected_r6c,16\)\) \{/|| !memcmp(u,expected_r6c,16) || !memcmp(u,expected_s2,16)) {/' "$HX" "$H5E" > "$H5F"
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

echo "=== pas 1: garda GL r4 pe MacBook (candidat S2 + simularea trie-ului r2)"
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
cls(){ case $1 in SIGSEGV|SIGBUS) echo cădere;; *) echo "$1";; esac; }
run u5 ctl unload 5 own; U5=$S
case "$U5" in SIGSEGV|SIGBUS) ok "martor (R6E instalat, driverul GL fără cerere Metal înainte, ca în cmio): ISS-028 reprodus ($U5)";;
  *) echo "  INFO martorul nu cade ($U5): condiția camerei nu se reproduce aici; brațele r4 rămân informative";; esac
run u7 sim unload 5 own
if [ "$S" = rc=0 ] && grep -q 'GG_E_GLPIN GUARDED.*GeForceGLDriver' o-u7.txt && [ "$NR" -gt 0 ]; then ok "r4: cheile GeForceGLDriver păzite prin intrarea trie-ului, fără nicio cerere Metal; firul iese fără cădere după descărcare"
else ko "r4 în condiția camerei: $S, $NG GUARDED, $NR rute"; fi
grep -q 'GG_E_GLPIN NEUTRALIZED' o-u7.txt && ok "r4: destructorii driverului descărcat neutralizați" || ko "r4: lipsește NEUTRALIZED"
grep 'GG_TRIE_SIM route' o-u7.txt | grep -q -E 'GeForceGLDriver|libclh' && ok "rutele trie vin din driverele GL (din afara cache-ului)" || ko "rutele trie nu vin din driverul GL: $(grep -m2 'GG_TRIE_SIM route' o-u7.txt | tr '\n' ' ')"
run u9 simm unload 5 own
if [ "$S" = rc=0 ] && [ "$NG" -gt 0 ] && [ "$NR" -gt 0 ]; then ok "r4 cu Metal întâi: cheile păzite tot prin trie (nicio rescriere), fără cădere"; else ko "r4 cu Metal întâi: $S, $NG GUARDED, $NR rute"; fi
grep -q 'GG_E_GLPIN INSTALLED r4 trie' o-u9.txt && ok "codul candidatului S2 r4 rulează și pe calea Metal (INSTALLED r4 trie)" || ko "lipsește GG_E_GLPIN INSTALLED r4 trie în u9"
grep -h 'GG_E_GLPIN REBOUND' o-u9.txt | grep -q 'pointers=[1-9]' && ko "o rescriere de pointeri a reușit în u9 (r4 nu scrie; R6E nu poate)" || ok "nicio rescriere de pointeri în procesul cu Metal întâi"
run u10 simoff unload 5 own
RE=$(grep -c 'caller=.*gg_trie_sim' o-u10.txt)
if [ "$(cls "$S")" = "$(cls "$U5")" ] && [ "$NG" = 0 ] && [ "$RE" = 0 ]; then ok "comutatorul GG_GLPIN_DISABLE: trecere directă, comportament = martor ($S; martor $U5), simularea nu se mai reapelează"
else ko "comutator: $S, $NG GUARDED, $RE reapelări ale simulării (martor $U5)"; fi
run u11 simws unload 5 own
RE=$(grep -c 'caller=.*gg_trie_sim' o-u11.txt)
if [ "$(cls "$S")" = "$(cls "$U5")" ] && [ "$NG" = 0 ] && [ "$RE" = 0 ]; then ok "WindowServer: trecere directă (nicio cheie păzită), comportament = martor ($S; martor $U5)"
else ko "WindowServer: $S, $NG GUARDED, $RE reapelări ale simulării (martor $U5)"; fi
grep -h 'GG_E_GLPIN GUARDED' o-*.txt | sed 's/.*dtor=//' | sort -u | sed 's/^/  păzit: /'
grep -h 'GG_E_GLPIN GUARDED' o-*.txt | grep -q -E 'MTLDriver|AIRPlugin' && ko "o cheie a unui driver Metal/AIR a fost păzită (în afara domeniului)" || ok "nicio cheie Metal/AIR atinsă (domeniul gărzii = driverele GL/CL)"
grep -h 'GG_E_GLPIN REBOUND' o-*.txt | sed 's/mh=0x[0-9a-f]* //' | sort | uniq -c | sed 's/^ */  INFO R6E instalat (r2 din cache, nu candidatul): /'
sleep 3; for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' \)); do echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -6 | cut -d'"' -f4 | tr '\n' ' ')"; done
echo "  rapoarte .ips noi ale probei: $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' \) | wc -l | tr -d ' ') (așteptat 3: martorul, comutatorul, WindowServer)"
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' \) -exec rm -f {} \; 2>/dev/null
echo "=== rezumat GLPIN r4: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_S2_GLPIN=PASS" || echo "GG_S2_GLPIN=FAIL"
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


echo "=== pas 3: libhao S2 — DATE despre căderea Preview a candidatului (fără verdict; contractele au trecut la 12:55)"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-LH"; mkdir -p "${HOME:?}/Developer/GG-S2-LH/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$CUB" "$W/gg-win" "$TARGET:Developer/GG-S2-LH/in/" && LHIN=1 || { LHIN=0; echo "  INFO copierea intrărilor libhao a eșuat: pasul de date sărit"; }
[ "$LHIN" = 1 ] && echo "  (Preview se deschide pe ecranul MacBook-ului de 1 până la 3 ori, câte cel mult ~75 s)"
[ "$LHIN" = 1 ] && perl -e 'alarm 2400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-S2-LH"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
PY=/opt/local/bin/python3.14; DR="$HOME/Library/Logs/DiagnosticReports"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
fin(){ pkill -f "$M/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in" "${M:?}/priv"; echo "GG_S2_LIBHAO_DATE_END"; exit 0; }
stop(){ echo "  OPRIT-DATE (doar pasul de date): $1"; fin; }
# rezumatul unui raport .ips: excepția, adnotările (asi), firul care a căzut cu imaginile și registrele
ipsum(){ "$PY" -I - "$1" <<'PYX' 2>&1 | cut -c1-240
import json, sys
p = sys.argv[1]
raw = open(p, encoding='utf-8', errors='replace').read()
nl = raw.find('\n')
try:
    hdr = json.loads(raw[:nl]); b = json.loads(raw[nl + 1:])
except Exception as e:
    print('    (raport ilizibil:', e, ')'); sys.exit(0)
print('    proces', b.get('procName'), 'pid', b.get('pid'), '|', b.get('procPath'), '| lansat', b.get('procLaunch'), '| cădere', b.get('captureTime'))
ex = b.get('exception', {}); print('    excepție', ex.get('type'), ex.get('signal'), ex.get('subtype'), ex.get('codes'))
te = b.get('termination', {}); print('    terminare', te.get('indicator'), te.get('byProc'), te.get('reasons'))
if b.get('vmRegionInfo'): print('    regiune', ' / '.join(str(b['vmRegionInfo']).split('\n')[:4]))
for img, lines in (b.get('asi') or {}).items():
    for l in (lines if isinstance(lines, list) else [lines])[:40]:
        for x in str(l).split('\n')[:40]: print('    asi', img, '|', x)
imgs = b.get('usedImages', [])
th = b.get('threads', [])
ft = b.get('faultingThread', 0)
def frames(t, n):
    for fr in t.get('frames', [])[:n]:
        ii = fr.get('imageIndex'); im = imgs[ii] if isinstance(ii, int) and ii < len(imgs) else {}
        nm = im.get('name') or str(im.get('path', '?')).split('/')[-1]
        loc = ('+%d' % fr['symbolLocation']) if 'symbolLocation' in fr else ''
        print('      %s +0x%x %s%s' % (nm, fr.get('imageOffset', 0), fr.get('symbol', ''), loc))
if ft < len(th):
    t = th[ft]; print('    firul', ft, t.get('name') or '', t.get('queue') or '')
    frames(t, 30)
    st = t.get('threadState', {})
    print('    registre', ' '.join('%s=%s' % (r, hex(st[r]['value'])) for r in ('rip', 'rsp', 'rbp', 'rdi', 'rsi', 'rdx', 'rcx', 'rax', 'rbx', 'r8', 'r12', 'r13', 'r14', 'r15', 'cr2') if isinstance(st.get(r), dict) and 'value' in st[r]))
if b.get('lastExceptionBacktrace'):
    print('    lastExceptionBacktrace'); frames({'frames': b['lastExceptionBacktrace']}, 20)
print('    imagini', len(imgs), '| HAO/USD:', ' '.join(sorted({str(i.get('name')) for i in imgs if any(k in str(i.get('path', '')) for k in ('/hao', 'usd', 'USD', 'Preview', 'priv/'))}))[:200])
PYX
}
mkdir -p "$KP" "$W/q" "$PV"
echo "--- 3a: căderea de la 12:57:07 (pid 13618, hao-r + libhao S2), din ce a rămas pe MacBook (doar citire)"
n=0
for f in $(find "$DR" -maxdepth 1 -name '*.ips' -newermt '2026-12-09 12:56:40' ! -newermt '2026-12-09 13:20:00' 2>/dev/null); do
  case $(basename "$f") in gg_glpin_probe*|WindowServer-*) continue;; esac
  if grep -q -E '"pid" *: *13618[^0-9]' "$f"; then n=$((n+1)); echo "  .ips $(basename "$f")"; ipsum "$f"; cp "$f" "$KP/"; else echo "  (alt raport în fereastră: $(basename "$f"))"; fi
done
[ $n = 0 ] && echo "  INFO nu a rămas niciun raport .ips al pid 13618"
t 90 log show --start '2026-12-09 12:56:30' --end '2026-12-09 12:57:20' --style compact --predicate 'processID == 13618' < /dev/null 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$KP/jurnal-13618.txt"
echo "  jurnal unificat pid 13618: $(grep -c . "$KP/jurnal-13618.txt") linii; ultimele 20:"; tail -20 "$KP/jurnal-13618.txt" | cut -c1-230 | sed 's/^/    /'
echo "--- 3b: importurile USD (pxr) ale feliei arm64e din Preview.app (doar citire)"
{ echo "$PB"; find /System/Applications/Preview.app/Contents -type f -perm -u+x ! -path '*/MacOS/Preview' 2>/dev/null | head -60; } | while IFS= read -r f; do
  lipo -archs "$f" 2>/dev/null | grep -q arm64e || continue
  c=$(nm -u -arch arm64e "$f" 2>/dev/null | grep -c pxrInternal); [ "$c" -gt 0 ] || continue
  echo "  $(echo "$f" | sed 's#/System/Applications/##'): $c simboluri pxr importate"
  nm -u -arch arm64e "$f" 2>/dev/null | grep pxrInternal | sort -u | head -40 | sed 's/^/    /'
done
otool -L -arch arm64e "$PB" 2>/dev/null | grep -i -E 'usd|ModelIO|RealityKit|SceneKit|QuickLook' | sed 's/^/  leagă: /'
echo "--- 3c: candidatul refăcut (R3 full + 06 + 07 + 08, ca la 12:54) și o rulare Preview cu stderr păstrat"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei diferă"
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch; do
  patch -p1 --dry-run < "$M/in/$p" > "$M/p-$p.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-$p.log" 2>&1 || { cat "$M/p-$p.log"; stop "$p nu se aplică"; }; done
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = 79f636f121ce67a400ecd19cf7a2f82aea9458961467abeeb7bf6288ca46e7e9 ] || stop "digestul arborelui etapei 2 diferă"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-libhao.log" 2>&1 || { grep error "$M/make-libhao.log" | head -5; stop "libhao"; }
cp build/libhao.dylib "$PV/" && cp /usr/lib/hao/libhao_identity.dylib "$PV/" || stop "copierea în priv"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$PV/hao-r" || stop "hao-r"
N="$PV/libhao.dylib"; H="$PV/hao-r"; NS=$(shasum -a 256 "$N" | cut -d' ' -f1); cp "$N" "$M/libhao-S2.dylib"
[ "$NS" = a5198e0addd34bc73f148c5316cc17729d7324feeeeb987b46294bc27667aa64 ] && echo "  PASS libhao refăcut = libhao S2 de la 12:54 (a5198e0a, reproductibil)" || echo "  INFO libhao refăcut are alt sha: $NS"
cp "$M/in/gg-cub.usdz" "$W/q/GG-S2-cub.usdz"; cp "$M/in/gg-win" "$W/gg-win"; chmod +x "$W/gg-win"
# o rulare Preview: stderr întreg păstrat (raportul HAO al căderii e acolo), jurnalul unificat al pid-ului, .ips-ul așteptat ≤60 s
pvd(){ local n=$1 h=$2 s T pid e=0 rc win; s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-$n"; sleep 1
  env HAO_NO_AOT=1 "$h" -- "$PB" "$W/q/GG-S2-cub.usdz" < /dev/null > "$KP/pv-$n.out" 2> "$KP/pv-$n.err" &
  pid=$!
  while [ $e -lt 75 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
  LAST_VIU=0; kill -0 $pid 2>/dev/null && LAST_VIU=1
  win=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';')
  kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
  [ $LAST_VIU = 1 ] && rc="în viață la $e s (oprit de probă)" || rc="$(sig $rc) după $e s"
  echo "  [$n] pid $pid: $rc | ferestre: ${win:-niciuna} | stderr $(wc -l < "$KP/pv-$n.err" | tr -d ' ') linii"
  grep -v '^[[:space:]]*$' "$KP/pv-$n.err" | tail -30 | cut -c1-230 | sed 's/^/      stderr: /'
  t 60 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$KP/jurnal-$n.txt"
  echo "      jurnal unificat: $(grep -c . "$KP/jurnal-$n.txt") linii, refuzuri HAO: $(grep -c -i -E 'com\.hao.*refusal|refus' "$KP/jurnal-$n.txt")"
  grep -i -E 'com\.hao|refus|fault|crash' "$KP/jurnal-$n.txt" | tail -8 | cut -c1-230 | sed 's/^/      jurnal: /'
  if [ $LAST_VIU = 0 ]; then local w=0 f=""
    while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-$n" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
    if [ -n "$f" ]; then echo "      .ips $(basename "$f") (după $w s)"; ipsum "$f"; cp "$f" "$KP/"; else echo "      .ips: niciunul în 60 s"; fi
  fi; }
pvd cand "$H"; DC=$LAST_VIU
if [ "$DC" = 1 ]; then echo "  INFO candidatul nu a mai căzut în 75 s (căderea de la 12:57 nu s-a reprodus)"
else
  echo "--- 3d: izolare: hao-r + libhao INSTALAT (06, 17cf46cb) — front-end-ul nou fără 07/08"
  cp /usr/lib/hao/libhao.dylib "$PV/libhao.dylib" || stop "copierea libhao instalat"
  pvd hr-inst "$H"; DI=$LAST_VIU
  if [ "$DI" = 0 ]; then echo "  CONCLUZIE-DATE: cade și cu libhao instalat sub hao-r ⇒ cauza e în front-end-ul hao-r / modul de lansare, nu în 07 sau 08"
  else
    echo "--- 3e: izolare: libhao 06+07 (fără 08) sub hao-r"
    cd "$A" && patch -R -p1 --no-backup-if-mismatch < "$M/in/08-CXXSTR-VEC-r1.patch" > "$M/p-08R.log" 2>&1 || stop "08 nu se scoate"
    lung 1200 "compilare libhao 06+07" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-0607.log" 2>&1 || stop "libhao 06+07"
    cp build/libhao.dylib "$PV/libhao.dylib"; pvd c0607 "$H"; D67=$LAST_VIU
    [ "$D67" = 0 ] && echo "  CONCLUZIE-DATE: cade și fără 08 ⇒ cauza e în 07 (STUB-BINDER-QUIET)" || echo "  CONCLUZIE-DATE: fără 08 nu cade ⇒ cauza e în 08 (CXXSTR-VEC)"
  fi
fi
fin
REMOTE
mkdir -p "$DD" && "${SCP[@]}" -r "$TARGET:Developer/GG-S2-LH/keep" "$DD/" 2>/dev/null && echo "  DATE libhao pe iMac: $DD/keep ($(ls "$DD/keep" 2>/dev/null | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele libhao nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-LH"; [ -e "$HOME/Developer/GG-S2-LH" ] && echo "ATENȚIE: a rămas GG-S2-LH" || echo "ZERO LEFTOVERS LIBHAO"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
rm -rf "$W"
echo "=== REZULTAT"
echo "  adaptor S2 (GLPIN r4): $NB sha $NSHA uuid $NU"
echo "  antet identitate r5f: $H5F $(shasum -a 256 "$H5F" | cut -c1-16) (+ r5e-la-r5f-gg_cache_provider.diff)"
[ -f "$IDF" ] && echo "  identitate r5f: $IDF sha $(shasum -a 256 "$IDF" | cut -d' ' -f1) uuid $(uuid "$IDF")"
echo "  libhao S2: în lucru (date în $DD); intră în tranzacție după calificarea lui separată"
echo "GG_S2_CALIFICARE_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
# verdict automat (ultima linie a raportului), citit de GG-S2-Construire: adaptorul S2 + identitatea r5f
NB="$D/build/libGGMetalABI-S2.dylib"; IDF="$D/build/libhao_identity-r5f.dylib"; mot=""
grep -q 'GG_S2_CALIFICARE_END' "$OUT" || mot="rulare întreruptă: $(grep -E 'STOP' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && { l=$(grep -E '^\[[0-9:]+\] *(FAIL|STOP|ATENȚIE)|=FAIL' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//'); [ -n "$l" ] && mot="$l"; }
for v in GG_S2_GLPIN=PASS GG_S2_ID=PASS 'ZERO LEFTOVERS GLPIN' 'ZERO LEFTOVERS ID' 'ZERO LEFTOVERS LIBHAO'; do [ -z "$mot" ] && ! grep -q "$v" "$OUT" && mot="lipsește $v"; done
for f in "$NB" "$IDF"; do [ -z "$mot" ] && ! [ -f "$f" -a "$f" -nt "$T0" ] && mot="fișier lipsă sau din altă rulare: $f"; done
if [ -z "$mot" ]; then
  V="GG_S2_CALIFICARE_VERDICT=PASS adaptor_sha=$(shasum -a 256 "$NB" | cut -d' ' -f1) adaptor_uuid=$(uuid "$NB") r5f_sha=$(shasum -a 256 "$IDF" | cut -d' ' -f1) glpin=r4"
else V="GG_S2_CALIFICARE_VERDICT=FAIL motiv=$(printf '%s' "$mot" | tr '\n' ' ')"; fi
rm -f "$T0"; echo "$V" >> "$OUT"
echo; echo "Raport: $OUT"; echo "$V"
