#!/bin/bash
# Isolated K1f-ds4/K1g source build from the published original flag contract.
# No SSH, sudo, install or EFI modification. macOS compiler execution pending.
set -euo pipefail
[[ $(uname -s) == Darwin ]] || { echo "macOS build host required." >&2; exit 2; }
[[ $# == 2 ]] || { echo "Usage: bash build_kepler_reference.sh K1f-ds4|K1g NEW_OUTPUT_DIRECTORY" >&2; exit 2; }
case "$1" in K1f-ds4|K1g) ;; *) exit 2;; esac
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
r3="$root/golden-gate/build-e/r3-source/export/R3-active/04-gfx-kepler-weather"
r4="$root/golden-gate/build-e/r4-source/source/graphics"
s3="$root/golden-gate/build-e/s3-k1g-source/sources"
C="$r3/K1c-kepler-src"; E="$r3/K1e-active-src"
T="$r4/K1f-tg"; S="$r4/K1f-bc"
D="$s3/vreme-r3-cpuguard/CPUGUARD/K1f-ds4"
K="$D"; W="$E"
if [[ "$1" == K1g ]]; then K="$s3/vreme-r4-k1g/K1g"; W="$K"; fi
[[ ! -e "$2" ]] || { echo "Choose a new output directory." >&2; exit 2; }
python3 "$here/verify_public_intake.py"
python3 "$root/golden-gate/build-e/r3-source/verify-export.py"
python3 "$root/golden-gate/build-e/r4-source/verify-export.py"
mkdir "$2"; out=$(cd "$2" && pwd -P)
case "$out" in /System/*|/Library/*|/usr/*|/private/var/*|/Volumes/*) rmdir "$out"; echo "Use a development workspace." >&2; exit 2;; esac
cc=$(xcrun --find clang)
sdk=$(xcrun --sdk macosx --show-sdk-path)
if [[ -n "${GG_KEPLER_SDK:-}" ]]; then sdk="$GG_KEPLER_SDK"; fi
[[ -d "$sdk" ]] || exit 2
"$cc" --version | tee "$out/toolchain.txt"
printf 'SDK: %s\n' "$sdk" | tee -a "$out/toolchain.txt"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C")
"$cc" "${KF[@]}" "${EF[@]}" -c "$C/Encoder.m" -o "$out/encoder.o"
"$cc" "${KF[@]}" -c "$K/KeplerHAO.m" -o "$out/kh.o"
"$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$W/WeatherRamp.m" -o "$out/wr.o"
"$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$W/WeatherASTC.m" -o "$out/astc.o"
"$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$T/TexGuard.m" -o "$out/tgd.o"
"$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$S/bc_k1f.h" -c "$S/BufCoherence.m" -o "$out/bcm.o"
"$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$D/DSGuard.m" -o "$out/dsg.o"
"$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$D/CpuGuard.m" -o "$out/cpg.o"
bin="$out/libGGKeplerFramebuffer.dylib"
"$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$out/encoder.o" "$out/kh.o" "$out/wr.o" "$out/astc.o" "$out/tgd.o" "$out/bcm.o" "$out/dsg.o" "$out/cpg.o" -framework Foundation -framework Metal -lobjc -o "$bin"
codesign --force --sign - "$bin"
codesign --verify --strict "$bin"
shasum -a 256 "$bin" | tee "$out/SHA256SUMS.txt"
echo "Isolated build only; no installation or physical acceptance."
