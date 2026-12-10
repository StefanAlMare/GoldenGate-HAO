#!/bin/bash
# GG-S3-Adaptor r2 (10.12) — adaptorul S3 r1b + identitatea r5g, calificate PRIVAT. NIMIC INSTALAT: /usr/lib/hao, /usr/libexec/hao,
# Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă. Pe MacBook se lucrează doar în
# ~/Developer/GG-S3A (șters la final; datele rămân pe iMac).
# Adaptorul S3 = adaptorul S2 (17B4A9E9, GG-ETAPA2/adapter) + DOUĂ schimbări, în GG-ETAPA2/adapter-s3:
#   GG-METAL-COMPILER-GUARD r1 (compiler_guard.h, inclus din adapter.m; GG-ISS-052 Vremea): exporturile noi
#     _gg_mtlc_build_request_32023/_32024, ținta redirecționării _MTLCodeGenServiceBuildRequest din cache-ul S3 (gg_s3r2_exports);
#   GG-METAL-ABI-DIAG-QUIET r1 (diag.h; GG-ISS-058): liniile GG_E merg în stderr doar cu GG_DIAG_STDERR=1.
#   r2 (10.12 ~10:30) + GG-LIVE-LIBSYSTEM r1 (live_libsystem.h, inclus din compiler_guard.h, gl_tsd_pin.h, demand.h, +1 linie fiecare):
#     HAO încarcă libsystem_kernel/platform/pthread de pe disc; adaptorul, atins prin trie fără să fie încărcat de dyld, folosea copiile
#     neinițializate din cache (firul de ieșire al gărzii murea „PThread Corruption”, cheile TSD veneau dintr-un al doilea alocator).
#     pthread_create/detach, pthread_key_create/delete și getpid merg acum la copia încărcată. Garda devine r1b (fir fără atribute).
#   r2c (10.12 12:10): GG-LIVE-LIBSYSTEM r2 + garda r1c: și pthread_getspecific/setspecific merg la copia încărcată (copia din cache
#     refuza cheile alocatorului încărcat: cadrul gărzii nu se salva, gate-ul Metal din demand.h sărea peste prepare).
# Pași: 0 (iMac) construire + verificări statice față de S2 · 0b antetul identității r5g · 1 (MacBook) testul gărzii (același cod,
# 6 brațe) + DIAG-QUIET pe adaptorul livrat (dlopen) · 2 (MacBook) identitatea r5g (rețeta r5f reprodusă = cea instalată a0a3a1af).
# Linia finală: GG_S3_ADAPTOR_VERDICT=PASS|FAIL adaptor_sha= adaptor_uuid= r5g_sha= (citită de GG-S3-Construire r2).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte" "$D/build/r5g" "$D/tmp"; OUT="$D/rapoarte/S3-Adaptor-$S.txt"
A2="$D/adapter"; A3="$D/adapter-s3"; REF="$D/build/libGGMetalABI-S2.dylib"; H5F="$D/build/r5f/gg_cache_provider.h"; H5G="$D/build/r5g/gg_cache_provider.h"
NB="$D/build/libGGMetalABI-S3.dylib"; IDG="$D/build/libhao_identity-r5g.dylib"; TST="$D/tests/gg_compiler_guard_test.c"
P1="$G/GG-SWIFT-CC-R5/GG-MODA-R1.patch"; I5="$G/GG-G5-R1/r5/source/native_bundle_identity.gg.c"; K="$G/GG-METAL-KEPLER-R1-Candidat/source"
CP="${GG_MB_CP:-/tmp/gg-s3a-%C}"; OWN=1   # r2b: GG-S3-Refacere poate da o conexiune comună (o singură parolă)
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
uuid(){ dwarfdump --uuid "$1" 2>/dev/null | awk '{print $2; exit}'; }
T0="$D/tmp/.start-s3a-$S"; touch "$T0"; sleep 1
{
echo "GG_S3_ADAPTOR r2 start $(date '+%F %T')"
echo "=== pas 0: intrări și construire (iMac)"
pin(){ [ "$(shasum -a 256 "$1" 2>/dev/null | cut -c1-8)" = "$2" ] || { echo "STOP: $1 lipsește sau nu are sha256 $2…"; exit 1; }; }
pin "$REF" 3ad4bd55; pin "$H5F" c6129e09; pin "$P1" cbd62708; pin "$I5" fccdf91f
pin "$A3/adapter.m" 23a8c287; pin "$A3/compiler_guard.h" 00c7457a; pin "$A3/diag.h" 508f1f46; pin "$TST" 8fd76c7c
pin "$A3/live_libsystem.h" ff858fff; pin "$A3/gl_tsd_pin.h" 4e82d23e; pin "$A3/demand.h" 6dfa35c6
for f in "$K/archive_guard.h"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
n=0; for f in "$A2/"*; do b=$(basename "$f"); case $b in adapter.m|diag.h|gl_tsd_pin.h|demand.h) continue;; esac
  cmp -s "$f" "$A3/$b" || { echo "  FAIL sursa $b diferă de S2"; n=$((n+1)); }; done
[ "$(ls "$A3" | wc -l | tr -d ' ')" = $(( $(ls "$A2" | wc -l | tr -d ' ') + 2 )) ] || { echo "  FAIL alt număr de surse decât S2 + compiler_guard.h + live_libsystem.h"; n=$((n+1)); }
for b in gl_tsd_pin.h demand.h; do dl=$(diff "$A2/$b" "$A3/$b" | grep -c '^[<>]')
  [ "$dl" = 1 ] && diff "$A2/$b" "$A3/$b" | grep -q '^> #include "live_libsystem.h"' || { echo "  FAIL $b: altă schimbare decât includerea GG-LIVE-LIBSYSTEM ($dl linii)"; n=$((n+1)); }; done
da=$(diff "$A2/adapter.m" "$A3/adapter.m" | grep -c '^[<>]'); dd=$(diff "$A2/diag.h" "$A3/diag.h" | grep -c '^[<>]')
[ "$da" = 1 ] && diff "$A2/adapter.m" "$A3/adapter.m" | grep -q '^> #include "compiler_guard.h"' || { echo "  FAIL adapter.m: altă schimbare decât includerea gărzii ($da linii)"; n=$((n+1)); }
[ "$dd" = 6 ] || { echo "  FAIL diag.h: $dd linii schimbate (așteptat 6: +1 include, +2 comentariu, +1 funcție, fprintf înlocuit = 1 − 1 +)"; n=$((n+1)); }
[ $n = 0 ] && echo "  PASS sursele = S2, plus compiler_guard.h r1b și live_libsystem.h noi, adapter.m/gl_tsd_pin.h/demand.h +1 linie (includerea), diag.h DIAG-QUIET" || { echo "STOP: sursele adaptorului S3"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; exit 1; }
echo "  toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
W="$D/tmp/s3a-$S"; mkdir -p "$W/src"; cp "$A3/"* "$W/src/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
( cd "$W/src" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$W/cand.dylib" ) 2>"$W/c.log" \
  && codesign -f -s - "$W/cand.dylib" >/dev/null 2>&1 || { tail -12 "$W/c.log"; echo "STOP: adaptorul S3 nu se compilează"; exit 1; }
cp "$W/cand.dylib" "$NB.nou" && mv -f "$NB.nou" "$NB" || { echo "STOP: copierea adaptorului"; exit 1; }
NSHA=$(shasum -a 256 "$NB" | cut -d' ' -f1); NU=$(uuid "$NB"); NU8=${NU:0:8}
echo "  CANDIDAT S3 sha $NSHA uuid $NU $(stat -f %z "$NB") B (S2: $(stat -f %z "$REF") B)"
case "$NU8" in ""|D7513343|ECA7A4A4|41549E3B|988A1EED|17B4A9E9|53D3BDB7|B880F182) echo "STOP: UUID lipsă sau identic cu un adaptor vechi"; exit 1;; esac
nm -gU "$REF" | awk '{print $3}' | sort > "$W/e0"; nm -gU "$NB" | awk '{print $3}' | sort > "$W/e1"
{ cat "$W/e0"; echo _gg_mtlc_build_request_32023; echo _gg_mtlc_build_request_32024; } | sort > "$W/e0x"
cmp -s "$W/e0x" "$W/e1" && echo "  PASS exporturi = S2 + _gg_mtlc_build_request_32023/_32024 ($(wc -l < "$W/e1" | tr -d ' '))" || echo "  FAIL exporturi: $(diff "$W/e0x" "$W/e1" | tr '\n' ' ')"
d0=$(otool -L "$REF" | tail -n +2 | awk '{print $1}' | tr '\n' ' '); d1=$(otool -L "$NB" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
[ "$d0" = "$d1" ] && echo "  PASS dependențe + install_name identice cu S2: $d1" || echo "  FAIL dependențe: S2 [$d0] S3 [$d1]"
i0=$(otool -s __DATA __interpose "$REF" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$NB" | tail -n +3 | wc -l | tr -d ' ')
[ "$i1" = "$i0" ] && echo "  PASS __interpose neschimbat ($i1 rânduri): garda intră doar prin trie" || echo "  FAIL __interpose S2 $i0 / S3 $i1"
sect(){ otool -l "$1" | awk -v s="$2" '$1=="sectname" && $2==s {getline; getline; getline; print $2; exit}'; }
for s in __thread_vars __thread_data __thread_bss __mod_init_func __init_offsets; do a=$(sect "$REF" $s); b=$(sect "$NB" $s)
  [ "${a:-0}" = "${b:-0}" ] && echo "  PASS $s neschimbat (${b:-absent}): fără TLV și fără inițializatori noi (GG-ISS-051)" || echo "  FAIL $s: S2 ${a:-absent} / S3 ${b:-absent}"; done
for m in 'GG_E_COMPILER_GUARD ARMED r1c' 'live=create:' 'GG_E_COMPILER_GUARD CONTAINED' 'GG_E_GLPIN INSTALLED r4 trie' 'GG_E_KEPLER_NATIVE ADMISSION' 'GG_DIAG_STDERR' 'gg_mtlc_build_request_orig'; do
  strings -a "$NB" | grep -q -F "$m" && echo "  PASS marcajul prezent: $m" || echo "  FAIL marcajul lipsește: $m"; done
nm -gU "$NB" | grep -q -E 'gg_cg_|gg_metal_abi_kepler_admit|gg_glpin_key_create$' && echo "  FAIL funcție internă exportată" || echo "  PASS funcțiile interne rămân ascunse (gg_cg_* nu sunt exportate)"
echo "  INFO importuri S2→S3 (- scos, + nou): $(comm -3 <(nm -u "$REF" | sort -u) <(nm -u "$NB" | sort -u) | awk '{ if ($0 ~ /^\t/) { sub(/^\t/, ""); printf "+%s ", $0 } else printf "-%s ", $0 }')"
echo "=== pas 0b: antetul identității r5g (admite și $NU; păstrează BAC8CC00, D7513343, ECA7A4A4, 41549E3B, 17B4A9E9)"
HX=$(echo "$NU" | tr -d '-' | tr 'A-F' 'a-f' | sed 's/../0x&,/g; s/,$//')
perl -pe 'BEGIN{$hx=shift} if(/static const unsigned char expected_s2\[16\]/){ print; $_="    static const unsigned char expected_s3[16]={$hx}; /* r5g: S3 = S2 + GG-METAL-COMPILER-GUARD r1 + GG-METAL-ABI-DIAG-QUIET r1 */\n"; } s/\|\| !memcmp\(u,expected_s2,16\)\) \{/|| !memcmp(u,expected_s2,16) || !memcmp(u,expected_s3,16)) {/' "$HX" "$H5F" > "$H5G"
diff -u "$H5F" "$H5G" > "$D/build/r5g/r5f-la-r5g-gg_cache_provider.diff"
n=$(grep -c '^[-+][^-+]' "$D/build/r5g/r5f-la-r5g-gg_cache_provider.diff"); [ "$n" = 3 ] && echo "  PASS diff r5f→r5g: 3 linii (1 tabel nou, condiția variantei 2)" || { echo "  FAIL diff r5g neașteptat ($n linii)"; cat "$D/build/r5g/r5f-la-r5g-gg_cache_provider.diff"; exit 1; }
echo "  antet r5g $(shasum -a 256 "$H5G" | cut -c1-8)"
xcrun clang "${CF[@]}" -I "$W/src" "$TST" -o "$W/gg_compiler_guard_test" 2>"$W/t.log" && codesign -f -s - "$W/gg_compiler_guard_test" >/dev/null 2>&1 || { tail -8 "$W/t.log"; echo "STOP: testul gărzii nu se compilează"; exit 1; }
echo "  testul gărzii compilat din aceeași sursă (adapter-s3/compiler_guard.h + diag.h)"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
if [ -n "${GG_MB_CP:-}" ] && ssh -O check -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; then OWN=0; echo "  conexiunea comună a GG-S3-Refacere (fără parolă nouă)"
else OWN=1; ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=60m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }; fi
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; [ "$OWN" = 1 ] && ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3A"; mkdir -p "${HOME:?}/Developer/GG-S3A/in/f" "${HOME:?}/Developer/GG-S3A/in/g"' && \
"${SCP[@]}" "$W/gg_compiler_guard_test" "$NB" "$TARGET:Developer/GG-S3A/in/" && \
"${SCP[@]}" "$P1" "$TARGET:Developer/GG-S3A/in/a1.patch" && "${SCP[@]}" "$I5" "$TARGET:Developer/GG-S3A/in/r5.gg.c" && "${SCP[@]}" "$K"/*.h "$TARGET:Developer/GG-S3A/in/" && \
"${SCP[@]}" "$H5F" "$TARGET:Developer/GG-S3A/in/f/gg_cache_provider.h" && "${SCP[@]}" "$H5G" "$TARGET:Developer/GG-S3A/in/g/gg_cache_provider.h" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 1200; exec @ARGV' "${SSH[@]}" "HX8=$(echo "$NU" | tr -d '-' | cut -c1-16 | tr 'A-F' 'a-f') bash -s" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S3A"; cd "$M" || exit 0; DR="$HOME/Library/Logs/DiagnosticReports"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 138) echo "SIGBUS";; 139) echo "SIGSEGV";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
echo "=== pas 1: garda compilatorului (testul sintetic, nativ x86_64 pe MacBook) și DIAG-QUIET"
mkdir -p g && cp in/gg_compiler_guard_test g/ && cd g || exit 0; touch .t0; sleep 1
arm(){ local a=$1 s e; s=$(perl -MTime::HiRes=time -e 'printf "%.3f", time'); t 30 env GG_DIAG_STDERR=1 ./gg_compiler_guard_test $a > o-$a.txt 2> e-$a.txt; RC=$?
  e=$(perl -MTime::HiRes=time -e 'printf "%.3f", time'); EL=$(perl -e "printf '%.2f', $e - $s"); echo "  [$a] $(sig $RC) în $EL s | $(grep -c '^T ' o-$a.txt) linii T"; grep -E '^T ' o-$a.txt | head -5 | cut -c1-170 | sed 's/^/      /'; }
arm pass;    [ "$RC" = 0 ] && grep -q '^T pass calls=1 same=1 replies=0 poisoned=0' o-pass.txt && ok "trecere: originalul o dată, cu argumentele exacte; garda nu răspunde" || ko "trecere: $(sig $RC) $(grep '^T pass' o-pass.txt)"
arm legacy;  [ "$RC" = 0 ] && grep -q '^T legacy copy=1 other=1 norestore=1 replies=0' o-legacy.txt && ok "copia buildLegacyAIR (libMTLRestore) reprodusă: 0x34=0 pe copie, cererea apelantului neatinsă; restul neschimbat" || ko "legacy: $(sig $RC) $(grep '^T legacy' o-legacy.txt)"
arm contain
CT=$(grep -c '^T reply status=1 .*GG_E_COMPILER_GUARD' o-contain.txt); CS=$(grep -c '^T second-called' o-contain.txt); CN=$(grep -c 'NOT-REACHED' o-contain.txt)
CL=$(grep -m1 'GG_E_COMPILER_GUARD CONTAINED' e-contain.txt | cut -c1-200)
if [ "$RC" = 0 ] && [ "$CT" = 1 ] && [ "$CS" = 0 ] && [ "$CN" = 0 ] && grep -q '^T gate-returned replies=1 poisoned=1' o-contain.txt && perl -e "exit !($EL >= 0.9 && $EL <= 4)"; then
  ok "căderea pe stiva separată (GPF non-canonic, ca parseBitcodeFile+0x5a) e izolată: 1 răspuns de eroare (status 1), a doua cerere nu rulează și nu primește răspuns, procesul iese cu 0 după $EL s"
else ko "izolare: $(sig $RC) în $EL s, răspunsuri $CT, a doua rulată $CS, NOT-REACHED $CN"; fi
echo "$CL" | grep -q -E 'CONTAINED v=32023 sig=(10|11) pc=gg_compiler_guard_test\+0x[0-9a-f]+ addr=0x[0-9a-f]+ type=1 size=0x100 copy=0 ' && ok "captura: $CL" || ko "linia CONTAINED lipsește sau e greșită: ${CL:-niciuna}"
arm chain;   [ "$RC" = 0 ] && grep -q '^T previous-handler sig=1[01]' o-chain.txt && grep -q '^T chain survived poisoned=0 replies=0' o-chain.txt && ok "o cădere în afara gărzii merge la handlerul anterior (procesul trăiește, garda nu intervine)" || ko "lanț: $(sig $RC) $(grep '^T' o-chain.txt | tail -2 | tr '\n' ' ')"
arm unarmed; case "$RC" in 138|139) ok "o cădere în afara gărzii fără handler anterior termină procesul prin semnal ($(sig $RC)), ca fără gardă";; *) ko "neînarmat: $(sig $RC), trebuia SIGSEGV/SIGBUS";; esac
arm missing; [ "$RC" = 0 ] && grep -q 'T reply status=1 .*original not found' o-missing.txt && grep -q '^T missing replies=1' o-missing.txt && grep -q 'GG_E_COMPILER_GUARD ORIG_MISSING v=32024' e-missing.txt && ok "fără original: un răspuns de eroare, ORIG_MISSING" || ko "missing: $(sig $RC)"
w=0; NI=0; while [ $w -lt 40 ] && [ "$NI" -lt 1 ]; do sleep 5; w=$((w+5)); NI=$(find "$DR" -maxdepth 1 -name 'gg_compiler_guard_test*' -newer .t0 2>/dev/null | wc -l | tr -d ' '); done; sleep 5
NI=$(find "$DR" -maxdepth 1 -name 'gg_compiler_guard_test*' -newer .t0 2>/dev/null | wc -l | tr -d ' ')
[ "$NI" = 1 ] && ok "rapoarte de cădere: exact 1 (brațul unarmed, așteptat); 0 de la izolare" || ko "rapoarte de cădere ale testului: $NI (așteptat 1, de la unarmed)"
cp "$M/in/libGGMetalABI-S3.dylib" ./ || exit 0
t 30 ./gg_compiler_guard_test quiet "$M/g/libGGMetalABI-S3.dylib" > q0.txt 2> q0e.txt; R0=$?
t 30 env GG_DIAG_STDERR=1 ./gg_compiler_guard_test quiet "$M/g/libGGMetalABI-S3.dylib" > q1.txt 2> q1e.txt; R1=$?
N0=$(grep -c 'GG_E_' q0e.txt); N1=$(grep -c 'GG_E_COMPILER_GUARD' q1e.txt)
echo "  [DIAG-QUIET pe adaptorul livrat] fără variabilă: $(sig $R0), $N0 linii GG_E în stderr | cu GG_DIAG_STDERR=1: $(sig $R1), $N1 linii; $(grep -m1 '^T quiet gate=' q1.txt | cut -c1-120)"
grep -E 'GG_E_COMPILER_GUARD' q1e.txt | head -2 | cut -c1-170 | sed 's/^/      /'
[ "$R0" = 0 ] && [ "$R1" = 0 ] && [ "$N0" = 0 ] && [ "$N1" -ge 2 ] && grep -q '^T quiet gate=.*/libGGMetalABI-S3.dylib' q1.txt && ok "DIAG-QUIET: adaptorul S3 tace în stderr; liniile (ARMED, ORIG_MISSING) apar doar cu GG_DIAG_STDERR=1" || ko "DIAG-QUIET: rc $R0/$R1, linii $N0/$N1"
grep -q 'ARMED r1c v=32023 process=gg_compiler_guard_test guard=off' q1e.txt && ok "în afara MTLCompilerService garda nu instalează handlere (guard=off); fără original: eroare, nu cădere" || ko "linia ARMED din afara serviciului: $(grep -m1 ARMED q1e.txt | cut -c1-140)"
cd "$M"
echo "=== pas 2: identitatea r5g (rețeta r5f, pe MacBook)"
S0="$HOME/Developer/GG-RECON-R1/source"; X="$HOME/Developer/GoldenGate-XCRUN-R1"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
idfin(){ cd "$M" && rm -rf a id-f id-g g in; echo "=== rezumat: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_S3A_MB=PASS" || echo "GG_S3A_MB=FAIL"; exit 0; }
for f in "$S0/src/process_identity.c" "$S0/src/main.c" "$S0/src/oslog.c" "$S0/include" "$SDK" in/a1.patch in/r5.gg.c in/f/gg_cache_provider.h in/g/gg_cache_provider.h; do [ -e "$f" ] || { ko "lipsește $f"; idfin; }; done
mkdir -p a/src; cp "$S0/src/main.c" "$S0/src/process_identity.c" a/src/; (cd a && patch -p1 -s < ../in/a1.patch) || { ko "patch-ul MODA-R1 nu se aplică"; idfin; }
F=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$S0/include")
bid(){ local n=$1; rm -rf id-$n; mkdir -p id-$n/o; cp a/src/process_identity.c "$S0/src/oslog.c" in/*.h id-$n/; cp in/r5.gg.c id-$n/native_bundle_identity.gg.c; cp in/$n/gg_cache_provider.h id-$n/gg_cache_provider.h
  for f in process_identity oslog native_bundle_identity.gg; do t 300 $CC "${F[@]}" -I id-$n -c id-$n/$f.c -o id-$n/o/$f.o 2>id-$n/o/$f.log || { tail -8 id-$n/o/$f.log | cut -c1-200; return 1; }; done
  t 200 $CC "${F[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache id-$n/o/process_identity.o id-$n/o/oslog.o id-$n/o/native_bundle_identity.gg.o -lobjc -Wl,-U,_hao_cli_routed_start_version -o id-$n/libhao_identity.dylib 2>id-$n/o/link.log || { tail -6 id-$n/o/link.log; return 1; }
  codesign -s - -f id-$n/libhao_identity.dylib >/dev/null 2>&1; }
bid f || { ko "r5f (reproducere) nu s-a construit"; idfin; }
bid g || { ko "r5g nu s-a construit"; idfin; }
IS=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1); FS=$(shasum -a 256 id-f/libhao_identity.dylib | cut -d' ' -f1); GS=$(shasum -a 256 id-g/libhao_identity.dylib | cut -d' ' -f1)
echo "  instalată ${IS:0:16} | r5f reconstruită ${FS:0:16} | r5g ${GS:0:16} ($(stat -f %z id-g/libhao_identity.dylib) B)"
[ "${IS:0:8}" = a0a3a1af ] && ok "identitatea instalată = r5f a0a3a1af" || ko "identitatea instalată nu e r5f a0a3a1af (${IS:0:8})"
[ "$FS" = "$IS" ] && ok "reproducere: r5f reconstruită acum = identitatea instalată (rețeta și sursele sunt cele calificate)" || ko "r5f reconstruită ≠ instalată: rețeta s-a schimbat, r5g nu e de încredere"
nm -gU /usr/lib/hao/libhao_identity.dylib | awk '{print $3}' | sort > e0; nm -gU id-g/libhao_identity.dylib | awk '{print $3}' | sort > e1
cmp -s e0 e1 && ok "r5g: aceleași exporturi ca instalata ($(wc -l < e0 | tr -d ' '))" || ko "r5g: exporturi diferite: $(diff e0 e1 | tr '\n' ' ' | cut -c1-200)"
for u in bac8cc00a717302d d75133438ee13fab eca7a4a4cef73969 41549e3b08273def 17b4a9e9cf233f07 "$HX8"; do
  perl -0777 -e 'my $h=pack("H*",shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$u" < id-g/libhao_identity.dylib && ok "r5g admite UUID-ul ${u:0:8}" || ko "r5g nu conține UUID-ul ${u:0:8}"; done
grep -a -q "/usr/lib/hao/libGGMetalABI.dylib" id-g/libhao_identity.dylib && ok "r5g (producție) folosește calea /usr/lib/hao/libGGMetalABI.dylib" || ko "r5g: calea providerului lipsește"
mkdir -p keep; cp id-g/libhao_identity.dylib keep/libhao_identity-r5g.dylib; cp g/o-*.txt g/e-*.txt g/q*.txt keep/ 2>/dev/null
idfin
REMOTE
"${SCP[@]}" "$TARGET:Developer/GG-S3A/keep/libhao_identity-r5g.dylib" "$IDG.nou" 2>/dev/null && mv -f "$IDG.nou" "$IDG" && echo "  IDENTITATE r5g pe iMac: $IDG sha $(shasum -a 256 "$IDG" | cut -d' ' -f1) uuid $(uuid "$IDG")" || echo "  FAIL identitatea r5g nu a venit pe iMac"
DD="$D/rapoarte/S3-Adaptor-$S-date"; mkdir -p "$DD" && "${SCP[@]}" "$TARGET:Developer/GG-S3A/keep/*.txt" "$DD/" 2>/dev/null && echo "  ieșirile testelor pe iMac: $DD"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3A"; [ -e "$HOME/Developer/GG-S3A" ] && echo "ATENȚIE: a rămas GG-S3A" || echo "ZERO LEFTOVERS S3A"'
[ "$OWN" = 1 ] && ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
rm -rf "$W"
echo "=== REZULTAT"
echo "  adaptor S3: $NB sha $NSHA uuid $NU"
echo "  antet identitate r5g: $H5G $(shasum -a 256 "$H5G" | cut -c1-16) (+ r5f-la-r5g-gg_cache_provider.diff)"
[ -f "$IDG" ] && echo "  identitate r5g: $IDG sha $(shasum -a 256 "$IDG" | cut -d' ' -f1) uuid $(uuid "$IDG")"
echo "GG_S3_ADAPTOR_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
mot=""
grep -q 'GG_S3_ADAPTOR_END' "$OUT" || mot="rulare întreruptă: $(grep -E 'STOP' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && { l=$(grep -E '^\[[0-9:]+\] *(FAIL|STOP|ATENȚIE)|=FAIL' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//'); [ -n "$l" ] && mot="$l"; }
for v in GG_S3A_MB=PASS 'ZERO LEFTOVERS S3A'; do [ -z "$mot" ] && ! grep -q "$v" "$OUT" && mot="lipsește $v"; done
for f in "$NB" "$IDG"; do [ -z "$mot" ] && ! [ -f "$f" -a "$f" -nt "$T0" ] && mot="fișier lipsă sau din altă rulare: $f"; done
if [ -z "$mot" ]; then
  V="GG_S3_ADAPTOR_VERDICT=PASS adaptor_sha=$(shasum -a 256 "$NB" | cut -d' ' -f1) adaptor_uuid=$(uuid "$NB") r5g_sha=$(shasum -a 256 "$IDG" | cut -d' ' -f1) garda=r1c live=r2 diag=quiet-r1"
else V="GG_S3_ADAPTOR_VERDICT=FAIL motiv=$(printf '%s' "$mot" | tr '\n' ' ')"; fi
rm -f "$T0"; echo "$V" >> "$OUT"
echo; echo "Raport: $OUT"; echo "$V"
