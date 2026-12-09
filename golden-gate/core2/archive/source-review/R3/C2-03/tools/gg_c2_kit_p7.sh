#!/bin/bash
# CORE2 P7 kit: the P6 kit (same runtime, guests, expected outputs) plus blocks2 section 5 (back after
# GG-C2-ISS-026; expected output from the reference runtime C2-03/build-ref) and the x86 census tool
# gg_c2_isa_boundary built for Penryn.   gg_c2_kit_p7.sh P6_KIT_DIR KIT_DIR
set -eu
G2=$(cd "$(dirname "$0")/.." && pwd); P6=$(cd "$1" && pwd); K=$(mkdir -p "$2" && cd "$2" && pwd)
export SDKROOT=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
rm -rf "$K"; mkdir -p "$K/bin"
cp -Rp "$P6/p6" "$P6/g" "$P6/exp" "$K/"
printf 'blocks2-t5\tblocks2\tHAO_NATIVE_APP_LIBS=1\t5\n' >> "$K/g/PROGRAMS.tsv"
( cd "$G2/build/lab6/g" && HAO_NATIVE_APP_LIBS=1 HAO_NO_AOT=1 "$G2/build-ref/macos-26.0/hao" ./blocks2 5 2>/dev/null \
    | sed -E 's/0x[0-9a-f]{8,}/0xADDR/g' > "$K/exp/blocks2-t5.out"; echo $? > "$K/exp/blocks2-t5.rc" )
[ "$(cat "$K/exp/blocks2-t5.rc")" = 0 ] && [ -s "$K/exp/blocks2-t5.out" ]
clang -arch x86_64 -mmacosx-version-min=26.0 -march=penryn -O2 -Wall -o "$K/bin/gg_c2_isa_boundary" "$G2/probe-src/gg_c2_isa_boundary.c"
codesign -s - -f "$K/bin/gg_c2_isa_boundary" 2>/dev/null
( cd "$K" && find . -type f ! -name MANIFEST.sha256 | sed 's|^\./||' | sort | xargs shasum -a 256 > MANIFEST.sha256 )
echo "kit $K: $(wc -l < "$K/g/PROGRAMS.tsv") programs, census tool $(shasum -a 256 "$K/bin/gg_c2_isa_boundary" | cut -c1-16)"
