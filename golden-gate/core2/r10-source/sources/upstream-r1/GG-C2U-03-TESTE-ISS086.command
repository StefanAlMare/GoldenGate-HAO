#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · GG-C2U-03-TESTE-ISS086.command R2 (R1 chema otool/nm pe P5Q: cerea instalarea CLT) (mandat GG-C2-R318-UPSTREAM-R1, etapa C + ISS-086)
#
# Rulează pe iMac, fără sudo. Scrie doar în GG-CORE2/UPSTREAM-R1/. Pe P5Q doar citește (pasul 1).
# P5Q trebuie să fie pornit în Golden; ssh poate cere parola P5Q o singură dată, la început. După asta rulează singur.
#
# Ce s-a aflat din GG-C2U-02 (analizat în cloud):
#   - Ivy: libhao, hao, hao-stub, swift_compat, codeid, stub.o identice cu referința; libhaocore.a diferă doar în
#     informația de depanare (numerele de linie din 8 obiecte, mutate de comentarii); codul și datele sunt identice. ÎNCHIS.
#   - Teste picate din cauza hamului, nu a runtime-ului:
#       bridgetest/nilring și F policy: testele erau compilate FĂRĂ -DHAO_PROFILE_PENRYN, deci citeau structurile
#       libhao (hao_cpu → hao_thread) la deplasamentele profilului implicit; policy.c avea așteptările profilului Ivy;
#       J2: regula „getenv” nu știa de citirile de test (upstream Enum.c/Recipe.c pică și pe upstream) și de cele două
#       predări Golden; M: python cheamă `timeout` cu PATH=/usr/bin:/bin.
#       C15b și K1 presupun un profil CPU ≠ 0, deci nu se rulează cu HAO_CPU_FEATURES=0 (P1–P4 acoperă profilul 0).
#   - Nu se pot rula pe un iMac Intel (cer arm64 nativ sau cache-ul dyld_shared_cache_x86_64, iMac-ul are doar x86_64h):
#     oracle-native, legacy-dyld, indexed-mulhigh, spawn-pref, ioregtest (test_ioreg_guest), jit-arena async-*,
#     test_swmd_class arm64, swmd_real/swmd_packs arm64, aot E3e (hao-embed --host-test).
#   Reparația hamului (o singură schimbare, sistemică): commitul 571dd198 „test harness for the Penryn profile”:
#     Makefile PROFILE=penryn ⇒ orice clang pornit de make, direct sau prin scripturi, primește -DHAO_PROFILE_PENRYN;
#     policy.c cu așteptările Penryn (C2-04); run.sh J2 + M. Runtime-ul (libhao) nu se schimbă.
#
#   1. ISS-086, doar citire pe P5Q, doar cu unelte de bază: SHA-uri + copii ale lui dyld și libWrapGL în rapoarte
#      (analiza Mach-O se face pe iMac sau în cloud, niciodată pe P5Q).
#   2. Sursele: commitul 571dd198 din surse/hao-c2u-penryn-r3.bundle; wt-c2u trece pe el.
#   3. Build Penryn TEST_SWITCHES nou (build-penryn-t3, cu define-ul peste tot) + codul libhao = cel din build-penryn-ts.
#   4. Reluare doar a ce a picat din cauza hamului: bridgetest, unit (partea x86_64), aot (cu profilul gazdei).
# La final: rezumat. Jurnal: rapoarte/c2u-03-<ora>.log
set -u
R=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1
SHIM=/Users/gg-user/Desktop/Golden/GG-CORE2/C2-01/shim/gg_c2_sdk26_shim.h
T=gg-user@192.0.2.10
C2U=aae5c19d2109e606311991bfcd621abcdf1a119d
C3=571dd198236b26c94ad58ace5cb4309ac8ebac70
B3_SHA=d96106dc3fedbee31a36c1923dbee96893b85539b55de3be30b5e9f07a83d319
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p "$R/rapoarte"
LOG=$R/rapoarte/c2u-03-$TS.log
exec > >(tee "$LOG") 2>&1
REZ=""
rez() { REZ="$REZ
$1"; echo "== $1"; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
echo "GG-C2U-03 R1 · $(date) · $(sw_vers -productVersion 2>/dev/null)"

# ---- 1. ISS-086: citire pe P5Q (la început, ca parola să se ceară cât ești la terminal) ----------------------
O=$R/rapoarte/c2u-03-$TS-iss086; mkdir -p "$O"
CP=$(mktemp -u /tmp/gg-c2u03-ssh.XXXXXX)
SO=(-o ConnectTimeout=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30)
WGL=/System/Library/Frameworks/CoreImage.framework/Versions/A/Frameworks/libWrapGL.dylib
GLD=/System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS/GeForceGLDriver
if ssh "${SO[@]}" "$T" true; then
    ssh "${SO[@]}" "$T" "WGL='$WGL' GLD='$GLD' /bin/bash -s" > "$O/p5q.txt" 2>&1 <<'EOS'
sw_vers; uname -v
# R2: pe P5Q doar unelte de bază (fără otool/nm/what/dyld_info: sunt ale Command Line Tools și cer instalarea lor)
for f in /usr/lib/dyld "$WGL" "$GLD"; do echo "== $f"; ls -leO "$f"; shasum -a 256 "$f"; done
echo "== CoreImage/Frameworks"; ls -leO /System/Library/Frameworks/CoreImage.framework/Versions/A/Frameworks/ 2>&1 | head
echo "== rapoarte registerassistantservice"; ls -l /Library/Logs/DiagnosticReports/ 2>/dev/null | grep -i registerassistant | tail -5
EOS
    scp -q "${SO[@]}" "$T:/usr/lib/dyld" "$O/dyld"
    scp -q "${SO[@]}" "$T:$WGL" "$O/libWrapGL.dylib"
    ssh "${SO[@]}" -O exit "$T" >/dev/null 2>&1
    rez "1 ISS-086 CITIRE: $(ls "$O" | wc -l | tr -d ' ') fișiere în rapoarte/c2u-03-$TS-iss086 (P5Q neschimbat)"
else
    rez "1 ISS-086 CITIRE: nu mă pot conecta la P5Q (pornit în Golden? Remote Login?); restul etapelor continuă"
fi
rm -f "$CP"

# ---- 2. sursele ------------------------------------------------------------------------------------------------
G=$R/src/hao; W=$R/src/wt-c2u; P=$W/runtime
[ "$(sha "$R/surse/hao-c2u-penryn-r3.bundle")" = "$B3_SHA" ] || { rez "2 SURSE FAIL: SHA bundle"; echo "$REZ"; exit 1; }
git -C "$G" fetch -q "$R/surse/hao-c2u-penryn-r3.bundle" "+c2u/penryn-runtime:refs/heads/c2u/penryn-runtime"
[ "$(git -C "$G" rev-parse c2u/penryn-runtime)" = "$C3" ] && [ "$(git -C "$G" rev-parse c2u/penryn-runtime~1)" = "$C2U" ] \
    || { rez "2 SURSE FAIL: ramura nu e $C3 peste $C2U"; echo "$REZ"; exit 1; }
git -C "$W" checkout -q --detach "$C3" || { rez "2 SURSE FAIL: checkout"; echo "$REZ"; exit 1; }
n=$(git -C "$W" diff --name-only "$C2U" "$C3" | tr '\n' ' ')
rez "2 SURSE PASS: wt-c2u = $C3 (față de $C2U doar: $n)"

# ---- 3. build Penryn TEST_SWITCHES nou --------------------------------------------------------------------------
export SDKROOT=$(xcrun --sdk macosx26.5 --show-sdk-path 2>/dev/null || xcrun --sdk macosx --show-sdk-path)
NCPU=$(sysctl -n hw.ncpu)
MK="make -j$NCPU MACOS_MIN=26.0 PROFILE=penryn TEST_SWITCHES=1 B=build-penryn-t3"
CCX="clang -include $SHIM"
printf '#ifndef HAO_PROFILE_PENRYN\n#error no profile\n#endif\nint x;\n' > "$R/build/gg-ccc-probe.c"
if ! CCC_OVERRIDE_OPTIONS='# +-DHAO_PROFILE_PENRYN' clang -fsyntax-only "$R/build/gg-ccc-probe.c" 2>"$R/rapoarte/c2u-03-$TS-ccc.txt"; then
    cat "$R/rapoarte/c2u-03-$TS-ccc.txt"; rez "3 BUILD FAIL: clang-ul Xcode nu aplică CCC_OVERRIDE_OPTIONS"; echo "$REZ"; exit 1
fi
if ( cd "$P" && $MK CC="$CCX" all ) > "$R/rapoarte/c2u-03-$TS-build.log" 2>&1; then
    a=$(otool -tV "$P/build-penryn-ts/libhao.dylib" | tail -n +2 | shasum -a 256 | cut -c1-16)
    b=$(otool -tV "$P/build-penryn-t3/libhao.dylib" | tail -n +2 | shasum -a 256 | cut -c1-16)
    [ "$a" = "$b" ] && rez "3 BUILD PASS: build-penryn-t3; codul libhao = cel din build-penryn-ts ($a), define-ul nu schimbă runtime-ul" \
                    || rez "3 BUILD: codul libhao diferă ($a față de $b), de citit înainte de teste"
else
    tail -25 "$R/rapoarte/c2u-03-$TS-build.log"; rez "3 BUILD FAIL (rapoarte/c2u-03-$TS-build.log)"; echo "$REZ"; exit 1
fi

# ---- 4. testele picate din cauza hamului --------------------------------------------------------------------------
export PATH="$R/build/unelte/bin:$PATH"
[ -x "$R/build/unelte/bin/timeout" ] || { rez "4 TESTE FAIL: lipsește timeout-ul local din GG-C2U-02"; echo "$REZ"; exit 1; }
pass=""; fail=""
run_t() { # NUME COMANDA... (în $P)
    local n=$1; shift
    ( cd "$P" && "$@" ) > "$R/rapoarte/c2u-03-$TS-t-$n.log" 2>&1; local rc=$?
    if [ $rc = 0 ]; then pass="$pass $n"; else fail="$fail $n(rc=$rc)"; echo "  --- $n rc=$rc:"; grep -E 'FAIL|Error|error:' "$R/rapoarte/c2u-03-$TS-t-$n.log" | head -12; fi
    echo "  $n rc=$rc"
}
run_t bridgetest env HAO_CPU_FEATURES=0 $MK CC="$CCX" bridgetest
# unit: prerechizitele, apoi rețeta fără rândurile arm64 (arm64 nu rulează nativ pe iMac Intel)
( cd "$P" && HAO_CPU_FEATURES=0 $MK -k CC="$CCX" unit ) > "$R/rapoarte/c2u-03-$TS-t-unit-build.log" 2>&1
( cd "$P" && $MK -n CC="$CCX" unit ) 2>/dev/null | grep -E '^(timeout |build-penryn-t3/|mkdir )' | grep -v '/arm64' > "$R/rapoarte/c2u-03-$TS-unit-x86.txt"
echo "  unit x86_64: $(grep -c . "$R/rapoarte/c2u-03-$TS-unit-x86.txt") comenzi (rapoarte/c2u-03-$TS-unit-x86.txt)"
uf=0; un=0
while IFS= read -r line; do
    un=$((un+1))
    ( cd "$P" && HAO_CPU_FEATURES=0 sh -c "$line" ) >> "$R/rapoarte/c2u-03-$TS-t-unit.log" 2>&1 || { uf=$((uf+1)); echo "  unit FAIL: $line"; }
done < "$R/rapoarte/c2u-03-$TS-unit-x86.txt"
[ $un -gt 0 ] && [ $uf = 0 ] && pass="$pass unit-x86_64($un)" || fail="$fail unit-x86_64($uf din $un)"
run_t aot $MK CC="$CCX" aot
grep -E '^FAIL' "$R/rapoarte/c2u-03-$TS-t-aot.log" | head -20
[ -z "$fail" ] && rez "4 TESTE PASS:$pass" || rez "4 TESTE: PASS$pass · FAIL$fail (rapoarte/c2u-03-$TS-t-*.log)"

echo
echo "================ GG-C2U-03 REZUMAT ================$REZ"
echo "Jurnal: $LOG"
