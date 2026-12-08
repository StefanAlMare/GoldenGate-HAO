#!/bin/bash
# Isolated source build reference derived from the recorded R4 builder.
# No SSH, sudo, system-volume writes, installation or deployment. Syntax checked;
# macOS build not independently repeated during publication.
set -euo pipefail
[[ $(uname -s) == Darwin ]] || { echo 'A macOS development host is required.' >&2; exit 2; }
[[ $# == 2 ]] || { echo 'Usage: bash build-graphics-reference.sh framebuffer|ingress NEW_OUTPUT_DIRECTORY' >&2; exit 2; }
mode=$1
case "$mode" in framebuffer|ingress) ;; *) exit 2;; esac
here=$(cd "$(dirname "$0")" && pwd -P)
r3="$here/../r3-source/export/R3-active"
c="$r3/04-gfx-kepler-weather/K1c-kepler-src"
e="$r3/04-gfx-kepler-weather/K1e-active-src"
s="$here/source/graphics/K1f-bc"
t="$here/source/graphics/K1f-tg"
w="$r3/06-gfx-metal-abi-ingress/WSG-r2/build-r2-exact-tree/source"
[[ ! -e "$2" ]] || { echo 'Output directory must not already exist.' >&2; exit 2; }
cc=$(xcrun --find clang); sdki=$(xcrun --sdk macosx --show-sdk-path)
sdk=${GG_KEPLER_SDK:-/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk}
[[ -d "$sdk" ]] || sdk=$sdki
if [[ "$mode" == ingress ]]; then
    : "${GG_SKYLIGHT_LINK_ONLY:?Provide your authorized local link-only artifact}"
    : "${GG_METAL_ABI_PROVIDER:?Provide the matching local project provider}"
    [[ -f "$GG_SKYLIGHT_LINK_ONLY" && -f "$GG_METAL_ABI_PROVIDER" ]] || exit 2
fi
mkdir "$2"; out=$(cd "$2" && pwd -P)
case "$out" in /System/*|/Library/*|/usr/*|/private/var/*|/Volumes/*) echo 'Use a normal development workspace, not a mounted system volume.' >&2; rmdir "$out"; exit 2;; esac
if [[ "$mode" == framebuffer ]]; then
    KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
    MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
    EF=(-include "$c/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$c")
    "$cc" "${KF[@]}" "${EF[@]}" -c "$c/Encoder.m" -o "$out/encoder.o"
    "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$e/WeatherRamp.m" -o "$out/wr.o"
    "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$e" -c "$e/WeatherASTC.m" -o "$out/astc.o"
    "$cc" "${KF[@]}" -c "$s/KeplerHAO.m" -o "$out/kh-bc.o"
    "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$t/TexGuard.m" -o "$out/tgd.o"
    "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$s/bc_k1f.h" -c "$s/BufCoherence.m" -o "$out/bcm.o"
    bin="$out/libGGKeplerFramebuffer.dylib"
    "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$out/encoder.o" "$out/kh-bc.o" "$out/wr.o" "$out/astc.o" "$out/tgd.o" "$out/bcm.o" -framework Foundation -framework Metal -lobjc -o "$bin"
else
    CFI=(-arch x86_64 -isysroot "$sdki" -mmacosx-version-min=13.0)
    "$cc" "${CFI[@]}" -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations -Wall -Wextra -Wno-unused-parameter -include "$s/ingress/bc_ingress.h" -c "$s/BufCoherence.m" -o "$out/bc.o"
    bin="$out/libGGMetalABIIngress.dylib"
    "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib -I "$w" "$w/gate4.c" "$w/cache_namespace.c" "$w/ws_display_guard.c" "$s/ingress/ws_bufcoh.c" "$out/bc.o" "$w/trampoline.s" "$GG_SKYLIGHT_LINK_ONLY" "$GG_METAL_ABI_PROVIDER" -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -lobjc -o "$bin"
fi
codesign --force --sign - --timestamp=none "$bin"
codesign --verify --strict "$bin"
shasum -a 256 "$bin" | tee "$out/SHA256SUMS.txt"
echo 'Isolated build only. No installation or hardware acceptance.'
