#!/bin/bash
# CORE2 P8 kit: runtime revision 2 (GG-C2-PATCH-003/004) requalified on P5Q.
#   gg_c2_kit_p8.sh P7_KIT_DIR REV2_BUILD_DIR KIT_DIR
# p8/   the Penryn release build of core2/penryn-p1@3491892 (REV2_BUILD_DIR, made without TEST_SWITCHES)
# p7/   the runtime of P5-P7 (P7 kit), only to time the same guests before and after revision 2
# g/ exp/  the 42 Objective-C/Swift guest runs of P7 and their expected output (upstream Ivy runtime, iMac)
# guest/   pair16 (new), ro16 (P3), bench and a Swift workload (timings; *.exp: their stdout under the upstream Ivy runtime)
# lab/     upstream oracle/atomic16, aot/jit_vector (lab copy) and aot/helper_descriptor linked against REV2
# bin/     the census tool, now with lzcnt and tzcnt as separate columns
set -eu
G2=$(cd "$(dirname "$0")/.." && pwd); G=$(cd "$G2/.." && pwd); R=$G/C2-02/hao-runtime-penryn
P7=$(cd "$1" && pwd); B=$(cd "$2" && pwd); K=$(mkdir -p "$3" && cd "$3" && pwd); P=$G2/probe-src
export SDKROOT=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
rm -rf "${K:?}"; mkdir -p "$K/p8" "$K/guest" "$K/lab" "$K/bin"
cp -Rp "$P7/g" "$P7/exp" "$K/"; cp -Rp "$P7/p6" "$K/p7"
cp "$B/hao" "$B/libhao.dylib" "$B/libhao_identity.dylib" "$B/libhao_swift_compat.dylib" "$K/p8/"
for f in "$K"/p8/*; do
  for r in $(otool -l "$f" | awk '/cmd LC_RPATH/{getline; getline; print $2}'); do
    case $r in @executable_path|@loader_path) ;; *) install_name_tool -delete_rpath "$r" "$f" 2>/dev/null ;; esac
  done
  case $f in *.dylib) ;; *) otool -l "$f" | grep -q "path @executable_path" || install_name_tool -add_rpath @executable_path "$f" ;; esac
  codesign -s - -f "$f" 2>/dev/null
done
sign() { codesign -s - -f "$1" 2>/dev/null; }
clang -arch arm64e -mmacosx-version-min=26.0 -O2 -o "$K/guest/gg_c2_guest_pair16" "$P/gg_c2_guest_pair16.c" -lpthread && sign "$K/guest/gg_c2_guest_pair16"
cp "$P/gg_c2_guest_ro16" "$K/guest/"
clang -arch arm64e -mmacosx-version-min=26.0 -O2 -o "$K/guest/gg_c2_guest_bench" "$P/gg_c2_guest_bench.c" && sign "$K/guest/gg_c2_guest_bench"
swiftc -O -target arm64e-apple-macos26.0 -o "$K/guest/gg_c2_guest_work" "$P/gg_c2_guest_work.swift" && sign "$K/guest/gg_c2_guest_work"
( cd "$K/guest" && HAO_NO_AOT=1 "$G2/build-ref/macos-26.0/hao" ./gg_c2_guest_bench 3 >gg_c2_guest_bench.exp 2>/dev/null &&
  HAO_NO_AOT=1 "$G2/build-ref/macos-26.0/hao" ./gg_c2_guest_work >gg_c2_guest_work.exp 2>/dev/null ) && [ -s "$K/guest/gg_c2_guest_bench.exp" ]
CF=(-arch x86_64 -mmacosx-version-min=26.0 -march=penryn -include "$G/C2-01/shim/gg_c2_sdk26_shim.h" -std=gnu11 -O2
    -ffp-contract=off -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I"$R/include" -I"$R/src" -I"$R/tests" -mcx16 -DHAO_PROFILE_PENRYN)
clang "${CF[@]}" -o "$K/lab/oracle-atomic" "$R/tests/oracle/atomic16.c" "$P/gg_c2_oracle_clear.c" "$B/jit.o" "$B/stubs_oracle.o" "$B/libhaocore.a" -lpthread
clang "${CF[@]}" -o "$K/lab/gg_c2_jit_vector" "$P/gg_c2_jit_vector_lab.c" "$P/gg_c2_oracle_clear.c" "$B/jit-vector.o" "$B/stubs_oracle.o" "$B/libhaocore.a"
clang "${CF[@]}" -o "$K/lab/test_helper_descriptor" "$R/tests/aot/helper_descriptor.c" "$P/gg_c2_oracle_clear.c" "$B/jit.o" "$B/stubs_oracle.o" "$B/libhaocore.a"
for f in "$K"/lab/*; do sign "$f"; done
clang -arch x86_64 -mmacosx-version-min=26.0 -march=penryn -O2 -Wall -o "$K/bin/gg_c2_isa_boundary" "$P/gg_c2_isa_boundary.c" && sign "$K/bin/gg_c2_isa_boundary"
rm -rf "$K"/guest/*.dSYM "$K"/lab/*.dSYM "$K"/bin/*.dSYM
( cd "$K" && find . -type f ! -name MANIFEST.sha256 | sed 's|^\./||' | sort | xargs shasum -a 256 > MANIFEST.sha256 )
echo "kit $K: $(wc -l < "$K/g/PROGRAMS.tsv") programs, runtime $(shasum -a 256 "$K/p8/libhao.dylib" | cut -c1-16)"
