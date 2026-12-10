#!/bin/bash
# GG-C2 PIPELINE-TIMEOUT r1 · construire pe iMac: rețeta K1f-bc (GG-R4-K1f-bc.command), întâi baza (trebuie = 57b07924, cea din E0), apoi cu Encoder.m modificat.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"; T="$G/GG-R4/K1f-tg"; S="$G/GG-R4/K1f-bc"
H=$(cd "$(dirname "$0")" && pwd); L=$(mktemp -d /private/tmp/gg-source-review/scratchpad/pto.XXXX); trap 'rm -rf "${L:?}"' EXIT
cc=$(xcrun --find clang); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk; [ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path)
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb(){ "$cc" "$@" >> "$L/cc.log" 2>&1; }
link(){ cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$1" "$L/kh-bc.o" "$L/wr.o" "$L/astc.o" "$L/tgd.o" "$L/bcm.o" -framework Foundation -framework Metal -lobjc -o "$2" && codesign --force --sign - "$2" >/dev/null 2>&1; }
cb "${KF[@]}" -c "$S/KeplerHAO.m" -o "$L/kh-bc.o" && cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$E/WeatherRamp.m" -o "$L/wr.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$E/WeatherASTC.m" -o "$L/astc.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$T/TexGuard.m" -o "$L/tgd.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$S/bc_k1f.h" -c "$S/BufCoherence.m" -o "$L/bcm.o" || { echo "STOP obiecte comune"; tail -20 "$L/cc.log"; exit 1; }
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/enc0.o" && link "$L/enc0.o" "$L/base.dylib" || { echo "STOP baza"; tail -20 "$L/cc.log"; exit 1; }
echo "baza refăcută: $(shasum -a 256 "$L/base.dylib" | cut -c1-16) (E0 = 57b07924b3696b8d)"
cb "${KF[@]}" "${EF[@]}" -Wall -c "$H/src/Encoder.m" -o "$L/enc1.o" && link "$L/enc1.o" "$L/new.dylib" || { echo "STOP PTO"; grep -E 'error' "$L/cc.log" | head -20; exit 1; }
grep -E 'Encoder.m.*warning' "$L/cc.log" | grep -v "$C/kepler" | head -5
mkdir -p "$H/build"; cp "$L/new.dylib" "$H/build/libGGKeplerFramebuffer.dylib"; echo "PRECOMPILARE r3: $(shasum -a 256 "$H/build/libGGKeplerFramebuffer.dylib" | cut -c1-16)"
