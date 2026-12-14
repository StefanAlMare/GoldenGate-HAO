#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · GG-C2U-05-K1V-ASTC.command R2 (mandat GG-C2-R318-UPSTREAM-R1, GG-C2-ISS-079: Vremea, VFX nativ)
# R2: clasa internă a modulului ASTC e ascunsă (R1 o exporta: _OBJC_CLASS_$_GGAstc și ivar-urile ei, verificarea 2 a picat corect).
# Rulează DOAR pe iMac. Nu atinge P5Q și nu instalează nimic.
#   1. Construiește K1v = K1u + GGLegacyAstc.m (texturi ASTC pe driverul Metal Kepler, decodate de libate la urcare).
#   2. Verifică K1v față de K1u (aaa33a6a): exporturile K1u + 2, variant=K1v, ISA Penryn, zero Intel, dependențele K1u + libate legată slab.
#   3. Probează modulul ASTC pe GPU-ul iMac-ului (nici el nu are ASTC): C, R8, B8, R4, L4, R6, V8, S8, G8, P.
# La final: rezumat PASS/FAIL. Jurnalul complet: rapoarte/c2u-05-<ora>.log
set -u
R=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1
GC=/Users/gg-user/Desktop/Golden/GG-CORE2
X=$GC/sources/GoldenGate-HAO/golden-gate/build-e
K1C=$X/r3-source/export/R3-active/04-gfx-kepler-weather/K1c-kepler-src
K1F=$X/r4-source/source/graphics/K1f-bc
KU=$R/surse/kepler-u
KV=$R/surse/kepler-v
K1U_LIB=$R/build/k1u-20261213-221909/u/libGGKeplerFramebuffer.dylib
K1U_SHA=aaa33a6a43ddd6cf76481c0acb41084e46be99dfff9fe923e4288a9177e84e1f
GLT_SHA=0fe882ba9a34b57143689974048689238a5814826f67b3869a475a265ccb5075
GLA_SHA=230787d0b20dda2c7b66cd8cfaa363fcb68dfebf50e69a974806f674103b54ff
KHV_SHA=3fc6ba0ed66759b1598d7b6aa23788c6af89e50991a8f8dc29c9959ed16c0d36
PRB_SHA=66eb5949e3265f12f6900fc944cefaa92bb05e7b3991e2c88bc48fb22b5e711a
STB_SHA=6553bc10d4e07e24406a6d1cf79aedbe6aadbe410e8ab007f5ffb60d801dd9b5
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p "$R/rapoarte" "$R/build"
LOG=$R/rapoarte/c2u-05-$TS.log
exec > >(tee "$LOG") 2>&1
REZ=""
rez() { REZ="$REZ
$1"; echo "== $1"; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
echo "GG-C2U-05 R2 · $(date) · $(sw_vers -productVersion 2>/dev/null) · $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
cc=$(xcrun --find clang)
SDK=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path)
echo "SDK=$SDK"
KF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$K1C/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$K1C")
KD=$R/build/k1v-$TS; mkdir -p "$KD/v" "$KD/test"
# rep bsf apare la dezasamblare ca tzcnt și e sigur pe Penryn: se numără separat, nu intră în lista interzisă
ISA_BAD='^(v[a-z0-9]+|popcnt[a-z]*|lzcnt[a-z]*|crc32[a-z]*|pcmpestr[a-z]*|pcmpistr[a-z]*|movbe[a-z]*|andn[lq]?|bls(i|r|msk)[a-z]*|bextr[a-z]*|bzhi[a-z]*|pdep[a-z]*|pext[lq]?|mulx[a-z]*|rorx[a-z]*|sarx[a-z]*|shlx[a-z]*|shrx[a-z]*)$'
INTEL_RE='MTLIG|IGAccel|AppleIntel|HD4000|HD 4000|Capri|IVBVA|Ivy Bridge|intel'
TO=$R/build/unelte/bin/timeout

# ---- 1. construcția K1v -----------------------------------------------------------------------------------------
ok=1
[ "$(sha "$KU/GGLegacyTexture.m")" = "$GLT_SHA" ] && [ "$(sha "$KV/GGLegacyAstc.m")" = "$GLA_SHA" ] && [ "$(sha "$KV/KeplerHAO-v.m")" = "$KHV_SHA" ] \
  && [ "$(sha "$KV/test/gg_c2u_astc_probe.m")" = "$PRB_SHA" ] && [ "$(sha "$KV/test/gg_c2u_astc_stub.c")" = "$STB_SHA" ] \
  && [ "$(sha "$K1U_LIB")" = "$K1U_SHA" ] || { ok=0; rez "1 K1v FAIL: SHA surse sau K1u de referință"; }
if [ $ok = 1 ]; then
    {
      "$cc" "${KF[@]}" "${EF[@]}" -c "$K1C/Encoder.m" -o "$KD/encoder.o" &&
      "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$K1F/bc_k1f.h" -c "$K1F/BufCoherence.m" -o "$KD/bcm.o" &&
      "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$KU/GGLegacyTexture.m" -o "$KD/glt.o" &&
      "$cc" "${KF[@]}" -Wall -Wextra -c "$KV/GGLegacyAstc.m" -o "$KD/gla.o" &&
      "$cc" "${KF[@]}" -c "$KV/KeplerHAO-v.m" -o "$KD/kh-v.o" &&
      "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-v.o" "$KD/bcm.o" "$KD/glt.o" "$KD/gla.o" \
          -framework Foundation -framework Metal -lobjc -weak-late -o "$KD/v/libGGKeplerFramebuffer.dylib" &&
      codesign --force --sign - "$KD/v/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
    } > "$R/rapoarte/c2u-05-$TS-k1v.log" 2>&1 || { ok=0; tail -25 "$R/rapoarte/c2u-05-$TS-k1v.log"; rez "1 K1v FAIL: nu s-a construit"; }
    grep -i 'warning' "$R/rapoarte/c2u-05-$TS-k1v.log" | grep -v 'Encoder.m\|BufCoherence.m' | head -10
fi
[ $ok = 1 ] && rez "1 K1v PASS: construit"

# ---- 2. verificări față de K1u ----------------------------------------------------------------------------------
if [ $ok = 1 ]; then
    V=$KD/v/libGGKeplerFramebuffer.dylib; e=""
    lipsa=$(comm -23 <(nm -gU "$K1U_LIB" | awk '{print $3}' | sort) <(nm -gU "$V" | awk '{print $3}' | sort) | tr '\n' ' ')
    [ -z "$lipsa" ] || e="$e exporturi K1u lipsă: $lipsa;"
    noi=$(comm -13 <(nm -gU "$K1U_LIB" | awk '{print $3}' | sort) <(nm -gU "$V" | awk '{print $3}' | sort) | tr '\n' ' ')
    [ "$noi" = "_gg_legacy_astc_install _gg_legacy_astc_stats " ] || e="$e exporturi noi neașteptate: $noi;"
    strings -a "$V" | grep -q 'variant=K1v' || e="$e fără eticheta variant=K1v;"
    nm "$V" | grep -q -i -E 'weather|texguard' && e="$e conține module din afara minimului;"
    nm "$V" | grep -q 'gg_legacy_astc_install_image\|gg_legacy_astc_hook_class' && e="$e conține intrările de probă;"
    n=$(otool -tV "$V" | awk -F'\t' 'NF>=2{print $2}' | grep -c -E "$ISA_BAD"); [ "$n" = 0 ] || e="$e $n instrucțiuni în afara ISA Penryn;"
    tz=$(otool -tV "$V" | awk -F'\t' 'NF>=2{print $2}' | grep -c '^tzcnt')
    n=$(strings -a "$V" | grep -c -i -E "$INTEL_RE"); [ "$n" = 0 ] || e="$e $n șiruri Intel grafic;"
    codesign --verify --strict "$V" 2>/dev/null || e="$e semnătura;"
    dep=$(comm -3 <(otool -L "$K1U_LIB" | tail -n +2 | awk '{print $1}' | sort) <(otool -L "$V" | tail -n +2 | awk '{print $1}' | sort) | tr -d '\t' | tr '\n' ' ')
    [ "$dep" = "/usr/lib/libate.dylib " ] || e="$e dependențe față de K1u: $dep;"
    otool -l "$V" | grep -A2 LC_LOAD_WEAK_DYLIB | grep -q libate || e="$e libate nu e legată slab;"
    [ -z "$e" ] && rez "2 K1v PASS: $(sha "$V" | cut -c1-16) ($(stat -f %z "$V") B): exporturile K1u + 2, variant=K1v, ISA Penryn (rep bsf: $tz), zero Intel, dependențele K1u + libate slab" \
                || { ok=0; rez "2 K1v FAIL:$e"; }
    echo "  K1v: $V $(sha "$V")"
fi

# ---- 3. proba modulului ASTC pe GPU-ul iMac-ului -----------------------------------------------------------------
if [ $ok = 1 ]; then
    T=$KD/test
    {
      "$cc" "${KF[@]}" -Wall -Wextra -DGG_ASTC_TEST -dynamiclib -install_name @rpath/libggastc-test.dylib "$KV/GGLegacyAstc.m" "$KV/test/gg_c2u_astc_stub.c" \
          -framework Foundation -framework Metal -lobjc -late -o "$T/libggastc-test.dylib" &&
      "$cc" "${KF[@]}" -Wall -Wextra "$KV/test/gg_c2u_astc_probe.m" "$T/libggastc-test.dylib" -Wl,-rpath,"$T" \
          -framework Foundation -framework Metal -late -o "$T/gg_c2u_astc_probe" &&
      codesign --force --sign - "$T/libggastc-test.dylib" >/dev/null 2>&1 && codesign --force --sign - "$T/gg_c2u_astc_probe" >/dev/null 2>&1
    } > "$R/rapoarte/c2u-05-$TS-proba-build.log" 2>&1 || { tail -25 "$R/rapoarte/c2u-05-$TS-proba-build.log"; rez "3 PROBA FAIL: nu s-a construit"; ok=0; }
fi
if [ $ok = 1 ]; then
    if [ -x "$TO" ]; then "$TO" -s KILL 180 "$T/gg_c2u_astc_probe" > "$R/rapoarte/c2u-05-$TS-proba.txt" 2>&1; rc=$?
    else "$T/gg_c2u_astc_probe" > "$R/rapoarte/c2u-05-$TS-proba.txt" 2>&1; rc=$?; fi
    grep '^GG_C2U_05_PROBA' "$R/rapoarte/c2u-05-$TS-proba.txt"
    grep '^GG_C2_ASTC' "$R/rapoarte/c2u-05-$TS-proba.txt" | head -8
    tot=$(grep '^GG_C2U_05_PROBA_TOTAL' "$R/rapoarte/c2u-05-$TS-proba.txt")
    picate=$(grep '^GG_C2U_05_PROBA [A-Z0-9]* FAIL' "$R/rapoarte/c2u-05-$TS-proba.txt" | awk '{print $2}' | tr '\n' ' ')
    if [ $rc = 0 ] && echo "$tot" | grep -q 'fail=0'; then rez "3 PROBA PASS: ${tot#GG_C2U_05_PROBA_TOTAL } (C R8 B8 R4 L4 R6 V8 S8 G8 P)"
    else rez "3 PROBA FAIL: rc=$rc ${tot#GG_C2U_05_PROBA_TOTAL } · picate: $picate"; fi
fi

echo
echo "================ GG-C2U-05 · rezumat ================$REZ"
echo "Jurnal: $LOG"
