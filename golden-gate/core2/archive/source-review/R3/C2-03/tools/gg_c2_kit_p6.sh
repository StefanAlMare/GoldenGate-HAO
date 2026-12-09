#!/bin/bash
# CORE2 P6 kit: the Penryn runtime of BUILD_DIR, the Objective-C/Swift guests of build/lab6/g (tools/gg_c2_lab_p6.sh)
# and the expected stdout/exit status taken from the upstream Ivy runtime on the iMac (build/lab6/w/*.ref.*).
#   gg_c2_kit_p6.sh BUILD_DIR KIT_DIR
set -eu
B=$(cd "$1" && pwd); K=$2; G2=$(cd "$(dirname "$0")/.." && pwd); L=$G2/build/lab6
rm -rf "$K"; mkdir -p "$K/p6" "$K/g" "$K/exp"
cp "$B/hao" "$B/libhao.dylib" "$B/libhao_identity.dylib" "$B/libhao_swift_compat.dylib" "$K/p6/"
for f in "$K"/p6/*; do
  for r in $(otool -l "$f" | awk '/cmd LC_RPATH/{getline; getline; print $2}'); do
    case $r in @executable_path|@loader_path) ;; *) install_name_tool -delete_rpath "$r" "$f" 2>/dev/null ;; esac
  done
  case $f in *.dylib) ;; *) otool -l "$f" | grep -q "path @executable_path" || install_name_tool -add_rpath @executable_path "$f" ;; esac
  codesign -s - -f "$f" 2>/dev/null
done
cp -R "$L/g/." "$K/g/"
while IFS=$'\t' read -r nm bin env args; do
  cp "$L/w/$nm.ref.out" "$K/exp/$nm.out"; cp "$L/w/$nm.ref.rc" "$K/exp/$nm.rc"
done < "$L/g/PROGRAMS.tsv"
( cd "$K" && find . -type f ! -name MANIFEST.sha256 | sed 's|^\./||' | sort | xargs shasum -a 256 > MANIFEST.sha256 )
echo "kit $K: $(wc -l < "$K/g/PROGRAMS.tsv") programs, $(ls "$K/exp" | wc -l) expected files"
