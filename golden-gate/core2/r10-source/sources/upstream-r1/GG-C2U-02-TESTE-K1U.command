#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · GG-C2U-02-TESTE-K1U.command R1 (mandat GG-C2-R318-UPSTREAM-R1, etapa C + ISS-079 + ISS-086)
#
# Rulează pe iMac, fără sudo. Scrie doar în GG-CORE2/UPSTREAM-R1/ (src, build, rapoarte). Pe P5Q doar citește (pasul 4).
# Nu atinge EFI, OCLP, PSP sau vreun fișier existent din afara UPSTREAM-R1. Nu reface ce a trecut în GG-C2U-01.
#
# Concluziile GG-C2U-01 (analizate în cloud, nu se mai rulează):
#   - ISA Penryn: setul de instrucțiuni = cel al libhao P5 calificat și instalat (C2-03/isa-scan-p5.tsv), funcție cu funcție;
#     „interzisele” din c2u-01 erau false pozitive ale filtrului (pextrb/pextrd/pextrq = SSE4.1, andnps = SSE, tzcnt = „rep bsf”
#     emis de clang) plus locurile VEX/EVEX gardate la rulare (hao_sig_resume_ctx după uc_mcsize, vzeroupper după CPUID).
#   - Ivy: profilul Penryn e neutru; diferențele sunt doar seria Golden și varsniff VEX (intenționate, pentru orice CPU).
#   - Testele: au căzut pentru că macOS 26 nu are `timeout`.
#
#   1. Poarta Ivy corectă: buildul implicit CORE2 = buildul implicit al referinței (upstream + varsniff VEX + seria Golden,
#      fără profilul Penryn), octet cu octet. Referința: surse/hao-63b057bd-c2u-ref.bundle.
#   2. Testele care au picat în c2u-01, cu un `timeout` local (unelte/gg_timeout.c), profil Penryn, HAO_CPU_FEATURES=0.
#      Nu se pot rula pe un iMac Intel (cer arm64 nativ sau cache-ul Rosetta): oracle-native, legacy-dyld, indexed-mulhigh,
#      spawn-pref. fork_locks a trecut deja în cloud (57 mutexuri, 0 probleme).
#   3. Kepler K1u (GG-C2-ISS-079): K1nb refăcut bit cu bit (poarta toolchain-ului, 6f73106e) + K1u = K1nb + GGLegacyTexture.
#      Doar construcție și verificări; nu se instalează nimic.
#   4. ISS-086, doar citire pe P5Q: dyld, libWrapGL, GeForceGLDriver și cine importă dlclose în lanțul OpenGL.
# La final: rezumat PASS/FAIL pe etape. Jurnalul complet: rapoarte/c2u-02-<ora>.log
set -u
R=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1
GC=/Users/gg-user/Desktop/Golden/GG-CORE2
SHIM=$GC/C2-01/shim/gg_c2_sdk26_shim.h
X=$GC/sources/GoldenGate-HAO/golden-gate/build-e
K1C=$X/r3-source/export/R3-active/04-gfx-kepler-weather/K1c-kepler-src
K1F=$X/r4-source/source/graphics/K1f-bc
KNB=$GC/C2N/C/src/kepler-nb/KeplerHAO-nb.m
KU=$R/surse/kepler-u
P5Q=gg-user@192.0.2.10
C2U=aae5c19d2109e606311991bfcd621abcdf1a119d
REF=74f91ea9323b7114eaec872ad1d1cae3f93d8141
REF_BUNDLE_SHA=af467806b005bc0f3baac262700cb189d15b4f4e3feb0d2bff5b69a65ba93ee1
TIMEOUT_SHA=0cc8526f1f544daf827ea399f0e85ebb261cad158b730e9fc146d281a89e9eeb
KNB_SHA=d80f3fad1f2e88f82d90df8736b1dab6196554e29b4889b806e031873acd535d
K1NB=6f73106e0be4ad2b0f2ce2935dcae57587122af6d373919b01577ad01b09c186
GLT_SHA=0fe882ba9a34b57143689974048689238a5814826f67b3869a475a265ccb5075
KHU_SHA=1bc5b65b048ac012abca94d0f9cc392a0b7f52358f472cfe78468519ae528c3b
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p "$R/rapoarte" "$R/build"
LOG=$R/rapoarte/c2u-02-$TS.log
exec > >(tee "$LOG") 2>&1
REZ=""
rez() { REZ="$REZ
$1"; echo "== $1"; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
echo "GG-C2U-02 R1 · $(date) · $(sw_vers -productVersion 2>/dev/null) · $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
export SDKROOT=$(xcrun --sdk macosx26.5 --show-sdk-path 2>/dev/null || xcrun --sdk macosx --show-sdk-path)
echo "SDKROOT=$SDKROOT"
NCPU=$(sysctl -n hw.ncpu)
MK="make -j$NCPU MACOS_MIN=26.0"
CCX="clang -include $SHIM"
G=$R/src/hao
P=$R/src/wt-c2u/runtime
[ "$(git -C "$R/src/wt-c2u" rev-parse HEAD 2>/dev/null)" = "$C2U" ] || { echo "wt-c2u nu e la $C2U (GG-C2U-01 trebuie să fi rulat)"; exit 1; }

# ---- 1. poarta Ivy față de referință ---------------------------------------------------------------------------
if [ "$(sha "$R/surse/hao-63b057bd-c2u-ref.bundle")" != "$REF_BUNDLE_SHA" ]; then
    rez "1 IVY FAIL: SHA bundle referință"
else
    git -C "$G" fetch -q "$R/surse/hao-63b057bd-c2u-ref.bundle" "+c2u/ref-golden-varsniff:refs/heads/c2u/ref-golden-varsniff"
    if [ ! -d "$R/src/wt-ref" ]; then
        git -C "$G" worktree add -q --detach --no-checkout "$R/src/wt-ref" "$REF"
        git -C "$R/src/wt-ref" sparse-checkout set runtime cryptex/swift
        git -C "$R/src/wt-ref" reset -q --hard "$REF"
    fi
    if [ "$(git -C "$R/src/wt-ref" rev-parse HEAD)" != "$REF" ]; then
        rez "1 IVY FAIL: worktree referință"
    elif ( cd "$R/src/wt-ref/runtime" && $MK B=build-ivy CC="$CCX" all ) > "$R/rapoarte/c2u-02-$TS-ivy-ref.log" 2>&1; then
        d=0
        for f in libhao.dylib hao hao-stub libhao_swift_compat.dylib libhaocore.a libhao_codeid.a front/stub.o; do
            a=$(sha "$R/src/wt-ref/runtime/build-ivy/$f"); b=$(sha "$P/build-ivy/$f")
            [ "$a" = "$b" ] && echo "  identic  $f $a" || { echo "  DIFERIT  $f $a $b"; d=$((d+1)); }
        done
        [ $d = 0 ] && rez "1 IVY PASS: buildul implicit CORE2 = referința upstream+Golden+varsniff (7 artefacte identice)" \
                   || rez "1 IVY FAIL: $d artefacte diferite față de referință"
    else
        tail -20 "$R/rapoarte/c2u-02-$TS-ivy-ref.log"; rez "1 IVY FAIL: build referință (rapoarte/c2u-02-$TS-ivy-ref.log)"
    fi
fi

# ---- 2. testele care au picat, cu timeout local ----------------------------------------------------------------
TB=$R/build/unelte/bin
mkdir -p "$TB"
if [ "$(sha "$R/unelte/gg_timeout.c")" != "$TIMEOUT_SHA" ]; then
    rez "2 TESTE FAIL: SHA gg_timeout.c"
elif ! { clang -O2 -Wall -Wextra -o "$TB/timeout" "$R/unelte/gg_timeout.c" && codesign -s - -f "$TB/timeout" >/dev/null 2>&1; }; then
    rez "2 TESTE FAIL: gg_timeout nu s-a compilat"
else
    "$TB/timeout" 1 sleep 3; t1=$?; "$TB/timeout" 5 sh -c 'exit 7'; t2=$?
    [ $t1 = 124 ] && [ $t2 = 7 ] && echo "  timeout local: 124 la expirare, codul comenzii altfel ✓" || echo "  timeout local: rezultate neașteptate $t1 $t2"
    export PATH="$TB:$PATH" HAO_CPU_FEATURES=0
    pass=""; fail=""
    for t in unit aot bridgetest forktest jitlocktest ioregtest jit-arena-test wx-cow-test stub-follow-test; do
        ( cd "$P" && $MK -k PROFILE=penryn TEST_SWITCHES=1 B=build-penryn-ts CC="$CCX" $t ) > "$R/rapoarte/c2u-02-$TS-t-$t.log" 2>&1
        rc=$?; [ $rc = 0 ] && pass="$pass $t" || { fail="$fail $t(rc=$rc)"; echo "  --- $t rc=$rc, ultimele rânduri:"; tail -15 "$R/rapoarte/c2u-02-$TS-t-$t.log"; }
        echo "  $t rc=$rc"
    done
    ( cd "$P" && $MK PROFILE=penryn TEST_SWITCHES=1 B=build-penryn-ts CC="$CCX" build-penryn-ts/oracle-atomic && timeout -s KILL 300 build-penryn-ts/oracle-atomic ) > "$R/rapoarte/c2u-02-$TS-t-oracle-atomic.log" 2>&1
    rc=$?; [ $rc = 0 ] && pass="$pass oracle-atomic" || { fail="$fail oracle-atomic(rc=$rc)"; tail -15 "$R/rapoarte/c2u-02-$TS-t-oracle-atomic.log"; }
    ( cd "$P" && tools/check_x86.sh build-penryn-ts/x86check ) > "$R/rapoarte/c2u-02-$TS-t-check_x86.log" 2>&1
    rc=$?; [ $rc = 0 ] && pass="$pass check_x86" || { fail="$fail check_x86(rc=$rc)"; tail -15 "$R/rapoarte/c2u-02-$TS-t-check_x86.log"; }
    [ -z "$fail" ] && rez "2 TESTE PASS:$pass (Intel: oracle-native, legacy-dyld, indexed-mulhigh, spawn-pref nu se pot rula)" \
                   || rez "2 TESTE: PASS$pass · FAIL$fail (rapoarte/c2u-02-$TS-t-*.log)"
fi

# ---- 3. Kepler K1nb (poarta) și K1u ----------------------------------------------------------------------------
cc=$(xcrun --find clang)
SDK=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$SDK" ] || SDK=$SDKROOT
KF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$K1C/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$K1C")
KD=$R/build/k1u-$TS; mkdir -p "$KD/nb" "$KD/u"
ISA_BAD='^(v[a-z0-9]+|popcnt[a-z]*|lzcnt[a-z]*|tzcnt[a-z]*|crc32[a-z]*|pcmpestr[a-z]*|pcmpistr[a-z]*|movbe[a-z]*|andn[lq]?|bls(i|r|msk)[a-z]*|bextr[a-z]*|bzhi[a-z]*|pdep[a-z]*|pext[lq]?|mulx[a-z]*|rorx[a-z]*|sarx[a-z]*|shlx[a-z]*|shrx[a-z]*)$'
INTEL_RE='MTLIG|IGAccel|AppleIntel|HD4000|HD 4000|Capri|IVBVA|Ivy Bridge|intel'
k_ok=1
[ "$(sha "$KNB")" = "$KNB_SHA" ] && [ "$(sha "$KU/GGLegacyTexture.m")" = "$GLT_SHA" ] && [ "$(sha "$KU/KeplerHAO-u.m")" = "$KHU_SHA" ] || { k_ok=0; rez "3 K1u FAIL: SHA surse"; }
if [ $k_ok = 1 ]; then
    {
      "$cc" "${KF[@]}" "${EF[@]}" -c "$K1C/Encoder.m" -o "$KD/encoder.o" &&
      "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$K1F/bc_k1f.h" -c "$K1F/BufCoherence.m" -o "$KD/bcm.o" &&
      "$cc" "${KF[@]}" -c "$KNB" -o "$KD/kh-nb.o" &&
      "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-nb.o" "$KD/bcm.o" \
          -framework Foundation -framework Metal -lobjc -o "$KD/nb/libGGKeplerFramebuffer.dylib" &&
      codesign --force --sign - "$KD/nb/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
    } > "$R/rapoarte/c2u-02-$TS-k1.log" 2>&1 || { k_ok=0; tail -20 "$R/rapoarte/c2u-02-$TS-k1.log"; rez "3 K1u FAIL: K1nb nu s-a construit"; }
fi
if [ $k_ok = 1 ]; then
    h=$(sha "$KD/nb/libGGKeplerFramebuffer.dylib")
    [ "$h" = "$K1NB" ] && echo "  K1nb refăcut = 6f73106e bit cu bit ✓ (toolchain și SDK neschimbate)" || { k_ok=0; rez "3 K1u FAIL: K1nb refăcut = ${h:0:16}, nu 6f73106e (toolchain sau SDK schimbat)"; }
fi
if [ $k_ok = 1 ]; then
    {
      "$cc" "${KF[@]}" -c "$KU/KeplerHAO-u.m" -o "$KD/kh-u.o" &&
      "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$KU/GGLegacyTexture.m" -o "$KD/glt.o" &&
      "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-u.o" "$KD/bcm.o" "$KD/glt.o" \
          -framework Foundation -framework Metal -lobjc -o "$KD/u/libGGKeplerFramebuffer.dylib" &&
      codesign --force --sign - "$KD/u/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
    } >> "$R/rapoarte/c2u-02-$TS-k1.log" 2>&1 || { k_ok=0; tail -20 "$R/rapoarte/c2u-02-$TS-k1.log"; rez "3 K1u FAIL: K1u nu s-a construit"; }
    grep -i 'warning' "$R/rapoarte/c2u-02-$TS-k1.log" | head -10
fi
if [ $k_ok = 1 ]; then
    U=$KD/u/libGGKeplerFramebuffer.dylib; NB=$KD/nb/libGGKeplerFramebuffer.dylib; e=""
    lipsa=$(comm -23 <(nm -gU "$NB" | awk '{print $3}' | sort) <(nm -gU "$U" | awk '{print $3}' | sort) | tr '\n' ' ')
    [ -z "$lipsa" ] || e="$e exporturi K1nb lipsă: $lipsa;"
    noi=$(comm -13 <(nm -gU "$NB" | awk '{print $3}' | sort) <(nm -gU "$U" | awk '{print $3}' | sort) | tr '\n' ' ')
    [ "$noi" = "_gg_legacy_texture_install _gg_legacy_texture_stats " ] || e="$e exporturi noi neașteptate: $noi;"
    strings -a "$U" | grep -q 'variant=K1u' || e="$e fără eticheta variant=K1u;"
    nm "$U" | grep -q -i -E 'weather|texguard' && e="$e conține module din afara minimului;"
    n=$(otool -tV "$U" | awk -F'\t' 'NF>=2{print $2}' | grep -c -E "$ISA_BAD"); [ "$n" = 0 ] || e="$e $n instrucțiuni în afara ISA Penryn;"
    n=$(strings -a "$U" | grep -c -i -E "$INTEL_RE"); [ "$n" = 0 ] || e="$e $n șiruri Intel grafic;"
    codesign --verify --strict "$U" 2>/dev/null || e="$e semnătura;"
    diff <(otool -L "$NB" | tail -n +2 | awk '{print $1}') <(otool -L "$U" | tail -n +2 | awk '{print $1}') >/dev/null || e="$e dependențe diferite de K1nb;"
    [ -z "$e" ] && rez "3 K1u PASS: K1nb = 6f73106e bit cu bit; K1u $(sha "$U" | cut -c1-16) ($(stat -f %z "$U") B): exporturile K1nb + 2, variant=K1u, ISA Penryn, zero Intel, aceleași dependențe" \
                || rez "3 K1u FAIL:$e"
    echo "  K1u: $U $(sha "$U")"
fi

# ---- 4. ISS-086, doar citire pe P5Q ----------------------------------------------------------------------------
O=$R/rapoarte/c2u-02-$TS-iss086; mkdir -p "$O"
WGL=/System/Library/Frameworks/CoreImage.framework/Versions/A/Frameworks/libWrapGL.dylib
GLD=/System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS/GeForceGLDriver
if ssh -o BatchMode=yes -o ConnectTimeout=8 "$P5Q" true 2>/dev/null; then
    ssh -o BatchMode=yes "$P5Q" "WGL='$WGL' GLD='$GLD' /bin/bash -s" > "$O/p5q.txt" 2>&1 <<'EOS'
sw_vers; uname -v
for f in /usr/lib/dyld "$WGL" "$GLD"; do echo "== $f"; ls -leO "$f"; shasum -a 256 "$f"; done
what /usr/lib/dyld 2>/dev/null | head -3
echo "== otool -L libWrapGL"; otool -L "$WGL"
echo "== nedefinite libWrapGL"; nm -um "$WGL" 2>/dev/null | head -80
echo "== GeForceGLDriver: tip și pthread_key_create"; otool -hv "$GLD" | tail -1; nm -um "$GLD" 2>/dev/null | grep -E 'pthread_key|dlclose|atexit'
OGL=/System/Library/Frameworks/OpenGL.framework/Versions/A
for img in "$OGL/OpenGL" "$OGL/Libraries/libGL.dylib" "$OGL/Libraries/libGLImage.dylib" "$OGL/Resources/GLEngine.bundle/GLEngine" \
           /System/Library/Frameworks/CoreImage.framework/Versions/A/CoreImage "$WGL"; do
  echo "== dyld_info -imports $img (dlopen/dlclose/CFBundle)"
  dyld_info -imports "$img" 2>&1 | grep -E 'dlopen|dlclose|CFBundleUnload|CFBundleLoadExecutable|_CFBundleCreate|error' | head -20
done
echo "== loc libWrapGL"; ls -leO /System/Library/Frameworks/CoreImage.framework/Versions/A/Frameworks/ 2>&1 | head
EOS
    scp -q -o BatchMode=yes "$P5Q:/usr/lib/dyld" "$O/dyld" 2>/dev/null
    scp -q -o BatchMode=yes "$P5Q:$WGL" "$O/libWrapGL.dylib" 2>/dev/null
    n=$(ls "$O" | wc -l | tr -d ' ')
    rez "4 ISS-086 CITIRE: $n fișiere în rapoarte/c2u-02-$TS-iss086 (P5Q neschimbat)"
else
    rez "4 ISS-086 CITIRE: P5Q nu răspunde la ssh (nimic citit; restul etapelor nu depinde de el)"
fi

echo
echo "================ GG-C2U-02 REZUMAT ================$REZ"
echo "Jurnal: $LOG"
