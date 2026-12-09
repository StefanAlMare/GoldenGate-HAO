#!/bin/bash
# CORE2 P9 kit (C2-05): the P8 kit with the Golden libhao on the Penryn profile (core2/golden-penryn-r1 @ 9518510:
# revision 2 + the Build E series R3 01-05, 06 GENRES-BARE, 07 STUB-BINDER-QUIET) plus the Golden fixtures in fx/:
# the GENRES client (c-x86_64 = native oracle, c-arm64 under HAO, lib/libGGGen.dylib native x86_64) and the
# stub-binder programs sl-arm / sb-arm.     gg_c2_kit_p9.sh P7_KIT_DIR GOLDEN_BUILD_DIR FX_DIR KIT_DIR
set -eu
here=$(cd "$(dirname "$0")" && pwd)
"$here/gg_c2_kit_p8.sh" "$1" "$2" "$4"
K=$(cd "$4" && pwd); F=$(cd "$3" && pwd)
mkdir -p "$K/fx/lib"
cp "$F/c-x86_64" "$F/c-arm64" "$F/sl-arm" "$F/sb-arm" "$K/fx/"; cp "$F/lib/libGGGen.dylib" "$K/fx/lib/"
for f in "$K"/fx/c-* "$K"/fx/s?-arm "$K/fx/lib/libGGGen.dylib"; do codesign -s - -f "$f" 2>/dev/null; done
( cd "$K" && find . -type f ! -name MANIFEST.sha256 | sed 's|^\./||' | sort | xargs shasum -a 256 > MANIFEST.sha256 )
echo "kit P9 $K: fx $(ls "$K/fx" | tr '\n' ' ')"
