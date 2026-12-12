#!/usr/bin/env bash
# Recreate the identity libraries in a temporary directory.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd -P)"
repo="$(cd "$here/../../.." && pwd -P)"
sdk="${SDKROOT:-$(xcrun --sdk macosx --show-sdk-path)}"
compiler="${IDENTITY_CLANG:-$(xcrun --sdk macosx --find clang)}"
work="$(mktemp -d)"
printf 'Build output %s\n' "$work"
python3 - "$repo" "$here" <<'PY'
import hashlib
import json
from pathlib import Path
import sys

repo, here = map(Path, sys.argv[1:])
manifest = json.loads((here / "evidence/IDENTITY-BUILD.json").read_text())
for pin in manifest["inputs"]:
    path = (repo if pin.get("root") == "REPOSITORY" else here) / pin["path"]
    if hashlib.sha256(path.read_bytes()).hexdigest() != pin["sha256"]:
        raise SystemExit(f"SHA-256 mismatch: {path}")
PY

base="$work/base"
cp -R "$here/identity-source/base" "$base"
patch_file="$repo/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/original-patches/GG-MODA-R1.patch"
(cd "$base"; git apply --check "$patch_file"; git apply "$patch_file")
headers="$repo/golden-gate/build-e/s4-source/sources/etapa2/build/r5h/gg_cache_provider.h"
common=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2
        -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$base/include")
for revision in r5h r5i; do
    out="$work/$revision"
    mkdir "$out"
    cp "$base/src/process_identity.c" "$base/src/oslog.c" "$here/identity-source/"*.h "$headers" "$out/"
    source="$here/identity-source/native_bundle_identity-r5h.gg.c"
    if [[ "$revision" == r5i ]]; then
        source="$here/src/native_bundle_identity-r5i.gg.c"
    fi
    cp "$source" "$out/native_bundle_identity.gg.c"
    for unit in process_identity oslog native_bundle_identity.gg; do
        "$compiler" "${common[@]}" -I "$out" -c "$out/$unit.c" -o "$out/$unit.o"
    done
    "$compiler" "${common[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib \
        -Wl,-not_for_dyld_shared_cache "$out/process_identity.o" "$out/oslog.o" \
        "$out/native_bundle_identity.gg.o" -lobjc -Wl,-U,_hao_cli_routed_start_version \
        -o "$out/libhao_identity.dylib"
    codesign -s - -f "$out/libhao_identity.dylib"
    codesign --verify --strict "$out/libhao_identity.dylib"
    (cd "$work"; shasum -a 256 "$revision/libhao_identity.dylib")
done
