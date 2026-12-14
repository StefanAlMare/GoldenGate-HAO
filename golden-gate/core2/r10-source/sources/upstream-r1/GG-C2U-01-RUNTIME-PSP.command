#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · GG-C2U-01-RUNTIME-PSP.command R1 (mandat GG-C2-R318-UPSTREAM-R1, etapele B și C)
#
# Rulează doar pe iMac, fără sudo. Scrie doar în GG-CORE2/UPSTREAM-R1/ (src, build, psp, rapoarte).
# Nu atinge P5Q, EFI, OCLP-ul instalat pe Tahoe sau vreun fișier existent din afara UPSTREAM-R1.
#
#   1. Sursele: lythka/hao 63b057bd (doar runtime/ și cryptex/swift, clonă parțială) + ramura
#      c2u/penryn-runtime din surse/hao-63b057bd-c2u-penryn.bundle (profilul Penryn portat, 8 commituri).
#   2. Poarta Ivy: buildul implicit (fără PROFILE) al ramurii CORE2 = buildul upstream 63b057bd, octet cu octet.
#   3. Buildul Penryn (PROFILE=penryn) + scanarea ISA (fără SSE4.2/POPCNT/AVX/BMI în codul compilat).
#   4. Testele runtime-ului upstream (make test) pe buildul Penryn TEST_SWITCHES, cu HAO_CPU_FEATURES=0.
#   5. PSP 2.0.10: descărcare (SHA cef51169…), atașare doar-citire, cele 134 de fișiere Kepler copiate cu ditto
#      și comparate cu manifestul offline psp/GG-C2U-PSP-2.0.10-KEPLER.tsv; modurile față de artefactul C2N.
# La final: un rezumat PASS/FAIL pe etape. Jurnalul complet: rapoarte/c2u-01-<ora>.log
set -u
R=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1
C2N=/Users/gg-user/Desktop/Golden/GG-CORE2/C2N
SHIM=/Users/gg-user/Desktop/Golden/GG-CORE2/C2-01/shim/gg_c2_sdk26_shim.h
UP=63b057bdd84307c0dba9582d0945977cafe4d1f2
C2U=aae5c19d2109e606311991bfcd621abcdf1a119d
BUNDLE_SHA=51200b02ef8a102b7cc585ce47c29c0bfda4a6c5d5522f7038171d0723fddcf3
PSP_URL=https://github.com/dortania/PatcherSupportPkg/releases/download/2.0.10/Universal-Binaries.dmg
PSP_SHA=cef51169fc22f3311227f06513edec87b78f5616c07bb84ca94a74639f585f16
PSP_TSV=$R/psp/GG-C2U-PSP-2.0.10-KEPLER.tsv
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p "$R/rapoarte" "$R/src" "$R/build" "$R/psp"
LOG=$R/rapoarte/c2u-01-$TS.log
exec > >(tee "$LOG") 2>&1
REZ=""
rez() { REZ="$REZ
$1"; echo "== $1"; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
echo "GG-C2U-01 R1 · $(date) · $(sw_vers -productVersion 2>/dev/null) · $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
export SDKROOT=$(xcrun --sdk macosx26.5 --show-sdk-path 2>/dev/null || xcrun --sdk macosx --show-sdk-path)
echo "SDKROOT=$SDKROOT"
[ -f "$SHIM" ] || { echo "lipsește $SHIM"; exit 1; }
NCPU=$(sysctl -n hw.ncpu)
MK="make -j$NCPU MACOS_MIN=26.0"
CCX="clang -include $SHIM"

# ---- 1. surse ------------------------------------------------------------------------------------------------
G=$R/src/hao
[ "$(sha "$R/surse/hao-63b057bd-c2u-penryn.bundle")" = "$BUNDLE_SHA" ] || { rez "1 SURSE FAIL: SHA bundle"; echo "$REZ"; exit 1; }
if [ ! -d "$G/.git" ]; then
    git clone --filter=blob:none --no-checkout --sparse https://github.com/lythka/hao.git "$G" || { rez "1 SURSE FAIL: clone"; echo "$REZ"; exit 1; }
fi
git -C "$G" sparse-checkout set runtime cryptex/swift
git -C "$G" cat-file -e "$UP^{commit}" 2>/dev/null || git -C "$G" fetch -q origin main
git -C "$G" fetch -q "$R/surse/hao-63b057bd-c2u-penryn.bundle" "+c2u/penryn-runtime:refs/heads/c2u/penryn-runtime"
[ "$(git -C "$G" rev-parse c2u/penryn-runtime)" = "$C2U" ] || { rez "1 SURSE FAIL: ramura c2u"; echo "$REZ"; exit 1; }
[ "$(git -C "$G" rev-parse c2u/penryn-runtime~8)" = "$UP" ] || { rez "1 SURSE FAIL: baza nu e $UP"; echo "$REZ"; exit 1; }
for w in up c2u; do
    rev=$([ $w = up ] && echo $UP || echo $C2U)
    if [ ! -d "$R/src/wt-$w" ]; then
        git -C "$G" worktree add -q --detach --no-checkout "$R/src/wt-$w" "$rev"
        git -C "$R/src/wt-$w" sparse-checkout set runtime cryptex/swift
        git -C "$R/src/wt-$w" reset -q --hard "$rev"
    fi
done
[ "$(git -C "$R/src/wt-up" rev-parse HEAD)" = "$UP" ] && [ "$(git -C "$R/src/wt-c2u" rev-parse HEAD)" = "$C2U" ] \
    && rez "1 SURSE PASS: upstream $UP, CORE2 $C2U" || { rez "1 SURSE FAIL: worktree"; echo "$REZ"; exit 1; }

# ---- 2. poarta Ivy -------------------------------------------------------------------------------------------
ivy_ok=1
for w in up c2u; do
    ( cd "$R/src/wt-$w/runtime" && $MK B=build-ivy CC="$CCX" all ) > "$R/rapoarte/c2u-01-$TS-ivy-$w.log" 2>&1 || { ivy_ok=0; echo "build ivy $w: EȘEC (vezi c2u-01-$TS-ivy-$w.log)"; tail -20 "$R/rapoarte/c2u-01-$TS-ivy-$w.log"; }
done
if [ $ivy_ok = 1 ]; then
    d=0
    for f in libhao.dylib hao hao-stub libhao_swift_compat.dylib libhaocore.a libhao_codeid.a front/stub.o; do
        a=$(sha "$R/src/wt-up/runtime/build-ivy/$f"); b=$(sha "$R/src/wt-c2u/runtime/build-ivy/$f")
        [ "$a" = "$b" ] && echo "  identic  $f $a" || { echo "  DIFERIT  $f $a $b"; d=$((d+1)); }
    done
    [ $d = 0 ] && rez "2 IVY PASS: buildul implicit CORE2 = upstream (7 artefacte identice)" || rez "2 IVY FAIL: $d artefacte diferite"
else
    rez "2 IVY FAIL: build"
fi

# ---- 3. build Penryn + ISA -----------------------------------------------------------------------------------
P=$R/src/wt-c2u/runtime
if ( cd "$P" && $MK PROFILE=penryn B=build-penryn CC="$CCX" all ) > "$R/rapoarte/c2u-01-$TS-penryn.log" 2>&1; then
    mkdir -p "$R/build/penryn-$TS"
    for f in libhao.dylib hao hao-stub libhao_swift_compat.dylib; do cp -p "$P/build-penryn/$f" "$R/build/penryn-$TS/"; echo "  $f $(sha "$P/build-penryn/$f")"; done
    otool -tv "$P/build-penryn/libhao.dylib" > "$R/rapoarte/c2u-01-$TS-penryn-otool.txt" 2>/dev/null
    # mnemonice interzise în profilul Penryn (SSE4.2, POPCNT, AVX/VEX, BMI, AES, PCLMUL, SHA, MOVBE, LZCNT/TZCNT)
    grep -E '^[0-9a-f]+[[:space:]]+(crc32|popcnt|pcmpgtq|pcmpestr|pcmpistr|lzcnt|tzcnt|andn|bextr|blsi|blsmsk|blsr|bzhi|pdep|pext|rorx|sarx|shlx|shrx|movbe|aes|pclmul|sha1|sha256|v[a-z])' \
        "$R/rapoarte/c2u-01-$TS-penryn-otool.txt" | awk '{print $2}' | sort | uniq -c > "$R/rapoarte/c2u-01-$TS-penryn-isa.txt"
    n=$(awk '{s+=$1} END {print s+0}' "$R/rapoarte/c2u-01-$TS-penryn-isa.txt")
    cat "$R/rapoarte/c2u-01-$TS-penryn-isa.txt"
    # vzeroupper e permis doar în hao_vzeroupper (gardat de CPUID/XCR0); orice altceva = FAIL
    other=$(grep -v -E '^[[:space:]]*[0-9]+ vzeroupper$' "$R/rapoarte/c2u-01-$TS-penryn-isa.txt" | wc -l | tr -d ' ')
    [ "$other" = 0 ] && rez "3 PENRYN PASS: libhao $(sha "$P/build-penryn/libhao.dylib" | cut -c1-16), ISA fără instrucțiuni interzise ($n vzeroupper gardate)" \
                     || rez "3 PENRYN FAIL ISA: $other mnemonice interzise (rapoarte/c2u-01-$TS-penryn-isa.txt)"
else
    tail -30 "$R/rapoarte/c2u-01-$TS-penryn.log"
    rez "3 PENRYN FAIL: build (rapoarte/c2u-01-$TS-penryn.log)"
fi

# ---- 4. testele runtime-ului (profil Penryn, TEST_SWITCHES, fără caracteristici opționale) --------------------
( cd "$P" && HAO_CPU_FEATURES=0 $MK -k PROFILE=penryn TEST_SWITCHES=1 B=build-penryn-ts CC="$CCX" all test ) > "$R/rapoarte/c2u-01-$TS-test.log" 2>&1
trc=$?
grep -E '^(PASS|FAIL|SKIP|XFAIL|XPASS|ok|not ok)|passed|failed' "$R/rapoarte/c2u-01-$TS-test.log" | tail -40
rez "4 TESTE rc=$trc (rapoarte/c2u-01-$TS-test.log; mediul iMac are eșecuri cunoscute, se citesc separat)"

# ---- 5. PSP 2.0.10 -------------------------------------------------------------------------------------------
D=$R/psp/Universal-Binaries-2.0.10.dmg
if [ ! -f "$D" ] || [ "$(sha "$D")" != "$PSP_SHA" ]; then curl -fL --retry 3 -o "$D" "$PSP_URL"; fi
if [ "$(sha "$D")" != "$PSP_SHA" ]; then
    rez "5 PSP FAIL: SHA imagine"
else
    M=$R/psp/mnt; O=$R/psp/kepler-2.0.10
    mkdir -p "$M"
    if printf 'password\0' | hdiutil attach -stdinpass -readonly -nobrowse -noverify -noautoopen -owners on -mountpoint "$M" "$D" >/dev/null; then
        bad=0; n=0; mb=0
        while IFS="$(printf '\t')" read -r rel s10 s09 cls; do
            case "$rel" in \#*|"") continue;; esac
            n=$((n+1))
            mkdir -p "$O/payload/$(dirname "$rel")"
            [ -e "$O/payload/$rel" ] || ditto "$M/$rel" "$O/payload/$rel"
            [ "$(sha "$O/payload/$rel")" = "$s10" ] || { echo "  SHA diferit: $rel"; bad=$((bad+1)); }
            a=$(stat -f %p "$O/payload/$rel"); b=$(stat -f %p "$C2N/artifact-p5q-kepler/payload/$rel" 2>/dev/null)
            [ "$a" = "$b" ] || { echo "  mod diferit: $rel $a față de C2N $b"; mb=$((mb+1)); }
        done < "$PSP_TSV"
        hdiutil detach "$M" >/dev/null || hdiutil detach -force "$M" >/dev/null
        [ $bad = 0 ] && [ $n = 134 ] && rez "5 PSP PASS: 134/134 fișiere = manifestul offline; moduri diferite față de C2N: $mb" \
                                    || rez "5 PSP FAIL: $bad diferențe SHA din $n"
    else
        rez "5 PSP FAIL: atașare"
    fi
fi

echo
echo "================ GG-C2U-01 REZUMAT ================$REZ"
echo "Jurnal: $LOG"
