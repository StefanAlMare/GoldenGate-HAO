#!/bin/bash
# MBP91 - construieste libGGCWFGap.dylib in folderul dat ca argument (doar pe Mac Pro)
set -eu
SRC="$(cd "$(dirname "$0")" && pwd)"; mkdir -p "$1"; cd "$1"; cp "$SRC/gg_cwf_gap.c" .
xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -Os -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib \
  -install_name /usr/lib/hao/libGGCWFGap.dylib -Wl,-reproducible -Wl,-headerpad,0x100 -o libGGCWFGap.dylib gg_cwf_gap.c -lobjc
/usr/bin/codesign -f -s - -i ro.goldengate.cwfgap --timestamp=none libGGCWFGap.dylib
/usr/bin/codesign --verify --strict libGGCWFGap.dylib
