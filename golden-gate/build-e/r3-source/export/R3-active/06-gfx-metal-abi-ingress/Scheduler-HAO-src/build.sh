#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
basis="${1:-$HOME/Desktop/Golden/GoldenGate-E-Login-ABI-R4-20261203-032612-61126/private-candidate}"
sdk="$(/usr/bin/xcrun --sdk macosx --show-sdk-path)"
clang="$(/usr/bin/xcrun --find clang)"
"$clang" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib source/gate4.c source/cache_namespace.c source/trampoline.s "$basis/SkyLight.link-only.dylib" "$basis/libGGMetalABI.dylib" -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -o libGGMetalABIIngress.dylib
/usr/bin/codesign --force --sign - --timestamp=none libGGMetalABIIngress.dylib
/usr/bin/codesign --verify --strict libGGMetalABIIngress.dylib
