# Core 2 R6H build, verification and recovery

[Română](BUILD.ro.md) · [Hardware status](STATUS.md) · [Core 2 prerequisites](../BUILD.md)

## Reproduce the C2-L6 source tree and compile

On macOS, with a clean checkout of this repository, Git, Make, Xcode and macOS SDK 26.5, run from the repository root. Start from the accessible HAO runtime commit and apply the ordered series once. Use the published [source delta](src/C2-L6-over-C2-L1.patch), [Penryn series](../archive/source-review/R4-closure/penryn-series/), [C2-L1 series](../archive/source-review/R4-recovery-20261211/git/c2l1-patches/) and [SDK shim](../archive/source-review/R3/C2-01/shim/gg_c2_sdk26_shim.h).

```bash
set -e
repo="$(pwd -P)"
core="$repo/golden-gate/core2"
work="$(mktemp -d)"
git clone https://github.com/lythka/hao-runtime.git "$work/runtime"
cd "$work/runtime"
git checkout --detach e0422273b6c78d35b065c903c2342cb3205b5286
for p in "$core"/archive/source-review/R4-closure/penryn-series/*.patch; do
    git apply --index "$p"
done
test "$(git write-tree)" = 40c8e065d68b12b631fe29649a407b16ee1d4b12
for p in "$core"/archive/source-review/R4-recovery-20261211/git/c2l1-patches/*.patch; do
    git apply --index "$p"
done
test "$(git write-tree)" = 2acbd145273ecb610e0699c579e9a31b4de5c68b
git apply --index "$core/r6h-source/src/C2-L6-over-C2-L1.patch"
test "$(git write-tree)" = 7c4feaf0db761e2a6b25fefe6149b5fc2847857a
test "$(xcrun --sdk macosx --show-sdk-version)" = 26.5
cp "$core/archive/source-review/R3/C2-01/shim/gg_c2_sdk26_shim.h" gg_c2_sdk26_shim.h
mkdir swift-cache
CLANG_MODULE_CACHE_PATH="$PWD/swift-cache" SWIFT_MODULECACHE_PATH="$PWD/swift-cache" \
    make PROFILE=penryn B=build MACOS_MIN=26.0 SDKROOT="$(xcrun --sdk macosx --show-sdk-path)" \
    CC='clang -include gg_c2_sdk26_shim.h' all
codesign --verify --strict build/libhao.dylib
shasum -a 256 build/libhao.dylib
```

All three trees matched. The independent build completed and passed signature verification. Its dylib hash differs from the original installed C2-L6. The original build used debug information and a source-prefix map. The exact build environment and byte equivalence remain open. The original dylib embeds local paths and is withheld. The rebuild is a source/compile witness for this pin.

Static comparison isolated differences to debug-object metadata, UUID and signature. All measured code and data sections match. [Binary comparison](C2-L6-BINARY-COMPARISON.json).

## Verify the relink from original objects

Use the original `build-c2l6` directory from the authorized R8 archive and the documented macOS toolchain with SDK 26.5 and linker 1267.0. The verifier requires Python 3.11 or later.

```bash
python3 golden-gate/core2/r6h-source/verify-original-relink.py /path/to/build-c2l6
```

The verifier checks 65 input hashes, normalizes debug timestamps, relinks and checks the signature in a temporary directory. The resulting digest matches installed C2-L6. The full source-to-binary build remains a separate open check. [R8](R8-COORDINATION.json).

## Build and verify K1k

From the repository root, with the same SDK, Bash and Python 3:

```bash
bash golden-gate/build-e/s10-source/build-kepler.sh core2
(
    cd golden-gate/core2/r6h-source/artifacts
    shasum -a 256 -c SHA256SUMS.txt
    codesign --verify --strict libGGKeplerFramebuffer-K1k.dylib
)
```

The K1h, K1i, K1j and K1k SHA-256 values match. [Core 2 source pins](KEPLER-INPUTS.json) · [Build receipt](KEPLER-BUILD.json) · [K1k library](artifacts/libGGKeplerFramebuffer-K1k.dylib).

## Use and recovery

Before evaluating on the Q9300/GTX 780 Ti, verify the OS build, booted snapshot, dependency/identity carrier and loaded hashes against the [live readback](READBACK.json). Apply only through the authorized HAO Install/Update/Repair flow on independently staged media after a preflight and with a known-good reference. The full R6H carrier map and r5h producer closure remain open. For recovery, use the [Core 2 layout](../INSTALLATION-LAYOUT.md) and [original R6G evidence](../archive/source-review/R4-recovery-20261211/README.md). Independently record System/Data/Preboot state, the snapshot booted, loaded components and affected app checks. Physical R6H rollback remains unverified.
