# S4 — build candidates, not an installation

[Română](BUILD.ro.md) · [S4 dossier](README.md) · [Getting started](../../BUILD-GUIDE.md)

S4 is not installed at the R2 checkpoint. AIR 19/19 is a synthetic test, not physical acceptance. From the repository root:

## 1. L2 runtime

```sh
ROOT="$(pwd -P)"
OUT="$HOME/GG-build-L2"
python3 "$ROOT/golden-gate/build-e/reproduction/replay_runtime.py" L2 "$OUT" &&
(
  cd "$OUT" &&
  make CC="$(xcrun --find clang)" SDKROOT="$(xcrun --sdk macosx --show-sdk-path)" B=build HAO_LIBDIR="$OUT/build" build/libhao.dylib &&
  file build/libhao.dylib &&
  shasum -a 256 build/libhao.dylib
)
```
Result `libhao.dylib`, reported reference `86be8804af2bc151658ebcb2e12f53784c92acbcf5fdb576ef7052dad678fe75`. [Patch 22](patches/etapa2/libhao/22-HAO-PLANWORD-GUARD-r1.patch) · [Original L2 contract](build-contracts/etapa2/l2/GG-L2-Construire.command). Do not use the binary on Core 2.

## 2. S4 AIR adapter

Copy the shared S3 sources and overlay only [the three S4 files](sources/etapa2/adapter-s4/); the [GG-S4-Privat contract](sources/etapa2/GG-S4-Privat.command) verifies these differences.

```sh
(
  set -e
  ROOT="$(pwd -P)"
  OUT="$(mktemp -d "$HOME/gg-S4-adapter.XXXXXX")"
  S3="$ROOT/golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3"
  S2="$ROOT/golden-gate/build-e/r6e-source/export/adapter/S2-calificat"
  SDK="$(xcrun --sdk macosx --show-sdk-path)"
  cp "$S3/"* "$OUT/"
  cp "$S2/native_demand.c" "$OUT/"
  cp "$ROOT/golden-gate/build-e/s4-source/sources/etapa2/adapter-s4/"* "$OUT/"
  (
    cd "$OUT" &&
    xcrun clang -arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0 \
      -O2 -Wall -Wextra -Werror -DGG_ARCHIVE_GATE_NONEMPTY=1 \
      -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib \
      adapter.m native_demand.c -lobjc -framework Metal \
      -Wl,-not_for_dyld_shared_cache -o libGGMetalABI.dylib &&
    codesign -f -s - libGGMetalABI.dylib &&
    codesign --verify --strict libGGMetalABI.dylib &&
    shasum -a 256 libGGMetalABI.dylib
  )
  printf 'Output: %s\n' "$OUT"
)
```
Result: candidate adapter. Compare `nm -gU`, `otool -L`, signature and hash with the S3 reference and private S4 receipt. Compilation is not AIR qualification.

## 3. OBJC-GAP (separate library)

```sh
(
  set -e
  ROOT="$(pwd -P)"
  OUT="$(mktemp -d "$HOME/gg-objc-gap.XXXXXX")"
  xcrun clang -arch x86_64 -isysroot "$(xcrun --sdk macosx --show-sdk-path)" \
    -mmacosx-version-min=13.0 -O2 -Wall -Werror -dynamiclib \
    -install_name /usr/lib/hao/libGGX86ObjCGap.dylib \
    -framework CoreSpotlight -lobjc \
    "$ROOT/golden-gate/build-e/s4-source/sources/etapa2/objcgap-r1/gg_x86_objc_gap.c" \
    -o "$OUT/libGGX86ObjCGap.dylib" &&
  codesign -f -s - "$OUT/libGGX86ObjCGap.dylib" &&
  shasum -a 256 "$OUT/libGGX86ObjCGap.dylib"
)
```
## 4. Identity and integration

r5h needs the identity base and [r5g→r5h delta](patches/etapa2/build/r5h/), plus the [GG-S4-Identitate contract](sources/etapa2/GG-S4-Identitate.command). This is a historical script with local paths and SSH, not a portable command. The [S4 candidate constructor](build-contracts/etapa2/GG-S4-Construire.command) remains separate; executed r2 constructor, transaction receipts, acceptance and full rollback are unconfirmed. For aliases use the [R2 inventory](../reproduction/R2-ALIASES.json). [Claims and evidence](CLAIM-EVIDENCE.json) · [Gaps](MISSING.md). The isolated commands were not recompiled on macOS by the publication agent. They do not authorize installation.

## Historical MBP91 Swift Build contract (SRC-04)

[Recovered receipt and dependency audit](../../source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json). Historical native host build used Swift.org Swift 6.4.2 x86_64 with CLT MacOSX.sdk after an Xcode SDK attempt failed. It reports an x86_64 Hello and SWBBuildServiceBundle debug output. The pinned source is [2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09); seven resolved dependencies are listed in the audit. For tracked source acquisition use the [Core2 source-only instructions](../../core2/BUILD.md) at the same commit, not its platform lock or binary. Exact current installed MBP lineage, original Package.resolved bytes, successful service build/link command and output digest remain open. No full build or SwiftPM xcodebuild acceptance is claimed.
