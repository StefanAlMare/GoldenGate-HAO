#!/usr/bin/env bash
# Repository-only build of the three Kepler revisions. No hardware access.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd -P)"
repo="$(cd "$here/../../.." && pwd -P)"
mode="${1:-mbp91}"
case "$mode" in
    mbp91|core2) ;;
    *) echo 'Usage: build-kepler.sh [mbp91|core2]' >&2; exit 1 ;;
esac
sdk="$(xcrun --sdk macosx --show-sdk-path)"
cc="$(xcrun --find clang)"
if [[ "$(xcrun --sdk macosx --show-sdk-version)" != 26.5 ]]; then
    echo 'The selected Xcode must provide macOS SDK 26.5.' >&2
    exit 1
fi

work="$(mktemp -d "${TMPDIR:-/tmp}/gg-kepler.XXXXXXXX")"
printf 'Build directory %s\n' "$work"
python3 - "$repo" "$here/BUILD-INPUTS.json" "$work" "$mode" <<'PY'
import hashlib
import json
from pathlib import Path
import sys

repo, manifest, work = map(Path, sys.argv[1:4])
pins = json.loads(manifest.read_text())["source_pins"]
if sys.argv[4] == "core2":
    pins += json.loads((repo / "golden-gate/core2/r6h-source/KEPLER-INPUTS.json")
                       .read_text())["source_pins"]
for item in pins:
    path = repo / item["repository_path"]
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != item["sha256"]:
        raise SystemExit(f"SHA-256 mismatch: {path}")
    target = work / item["original_input"].replace("$", "")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)
PY
cd "$work"
mkdir products
common=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fblocks -Wno-deprecated-declarations)
arc=("${common[@]}" -fobjc-arc)
manual=("${common[@]}" -fno-objc-arc -Wall -Wextra -Wno-unused-parameter)

"$cc" "${arc[@]}" -include C/kepler/kepler_log.h -DFBState=GGK1FBState \
    -DFBFramebufferFunction=GGFramebufferFunction \
    -DFBFramebufferVertexFunction=GGFramebufferVertexFunction \
    -I C/kepler -c C/kepler/Encoder.m -o encoder.o
"$cc" "${arc[@]}" -c K4/KeplerHAO.m -o kh-k1g.o
"$cc" "${manual[@]}" -c K4/WeatherRamp.m -o wr-k1g.o
"$cc" "${manual[@]}" -c T/TexGuard.m -o tgd.o
"$cc" "${manual[@]}" -include S/bc_k1f.h -c S/BufCoherence.m -o bcm.o
"$cc" "${manual[@]}" -c CG/K1f-ds4/DSGuard.m -o dsg.o
"$cc" "${manual[@]}" -Wno-unguarded-availability-new -I E -c K5/WeatherASTC.m -o astc-k1h.o
"$cc" "${manual[@]}" -c K5/CpuGuard.m -o cpg-k1h.o
"$cc" -x objective-c++ "${arc[@]}" -std=c++17 -Wall -Wextra -Wno-unused-parameter \
    -c N/src/AirI16.mm -o airi16.o

link_library() {
    local revision="$1" hook="$2" encoder="$3" depth="$4" cpu="$5" output
    local frameworks=(-framework Foundation -framework Metal -lobjc)
    shift 5
    mkdir "products/$revision"
    output="products/$revision/libGGKeplerFramebuffer.dylib"
    if [[ "$mode" == core2 ]]; then
        set -- "$@" "${frameworks[@]}"
        if [[ "$revision" == K1j || "$revision" == K1k ]]; then
            set -- "$@" -lc++
        fi
    else
        set -- "$@" "${frameworks[@]}"
    fi
    "$cc" "${arc[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib \
        "$encoder" "$hook" wr-k1g.o astc-k1h.o tgd.o bcm.o "$depth" "$cpu" "$@" \
        -o "$output"
    codesign --force --sign - "$output"
    codesign --verify --strict "$output"
    shasum -a 256 "$output"
}

link_library K1h kh-k1g.o encoder.o dsg.o cpg-k1h.o
if [[ "$mode" == mbp91 ]]; then
    "$cc" "${arc[@]}" -c M/KeplerHAO.m -o kh-k1m.o
    "$cc" "${manual[@]}" -c M/MenuGuard.m -o mg.o
    "$cc" "${arc[@]}" -c N/src/KeplerHAO.m -o kh-k1n.o
    link_library K1m kh-k1m.o encoder.o dsg.o cpg-k1h.o mg.o
    link_library K1n kh-k1n.o encoder.o dsg.o cpg-k1h.o mg.o airi16.o -lc++
    candidate=K1n
else
    "$cc" "${arc[@]}" -include C/kepler/kepler_log.h -DFBState=GGK1FBState \
        -DFBFramebufferFunction=GGFramebufferFunction \
        -DFBFramebufferVertexFunction=GGFramebufferVertexFunction \
        -I C/kepler -Wall -c PCQ/Encoder.m -o pcq.o
    "$cc" "${manual[@]}" -c K1I/CpuGuard.m -o cpg-k1i.o
    "$cc" "${manual[@]}" -c K1I/DSGuard.m -o dsg-k1i.o
    "$cc" "${arc[@]}" -c K1J/KeplerHAO.m -o kh-k1j.o
    "$cc" "${manual[@]}" -c K1K/CpuGuard.m -o cpg-k1k.o
    link_library K1i kh-k1g.o pcq.o dsg-k1i.o cpg-k1i.o
    link_library K1j kh-k1j.o pcq.o dsg-k1i.o cpg-k1i.o airi16.o
    link_library K1k kh-k1j.o pcq.o dsg-k1i.o cpg-k1k.o airi16.o
    candidate=K1k
fi
nm -gU "products/$candidate/libGGKeplerFramebuffer.dylib" | awk '
    $NF == "_gg_hao_air_i16_install" { found = 1 }
    END { exit !found }
'
