# R3 — build the HAO runtime

[Română](BUILD.ro.md) · [R3 sources](README.md) · [Getting started](../../BUILD-GUIDE.md)

From the repository root, verify the export and reconstruct the source in a new directory. The helper checks the prepared upstream source tree, the ordered five-patch series and the source tree digest. If the output directory exists, choose another name; do not remove it automatically.

```sh
python3 golden-gate/build-e/r3-source/verify-export.py
```
```sh
ROOT="$(pwd -P)"
python3 "$ROOT/tools/upstream/prepare.py" hao-runtime-e0422273
OUT="$HOME/GG-build-R3"
python3 "$ROOT/golden-gate/build-e/reproduction/replay_runtime.py" R3 "$OUT" &&
(
  cd "$OUT" &&
  make CC="$(xcrun --find clang)" SDKROOT="$(xcrun --sdk macosx --show-sdk-path)" B=build HAO_LIBDIR="$OUT/build" build/libhao.dylib &&
  file build/libhao.dylib &&
  shasum -a 256 build/libhao.dylib
)
```
Output: `$HOME/GG-build-R3/build/libhao.dylib`. Expected source tree: `c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f`. Historical contract and clang/make receipts are in [build/](export/R3-active/00-hao-core/build/); see the verified sequence in [RUNTIME-REPLAY.json](../reproduction/RUNTIME-REPLAY.json). The local compile above was not executed during publication; the different historical SDK can change output. For other R3 interventions use the README source/receipt matrix and the [R4 guide](../r4-source/BUILD.md). Exact lowerer and Swift toolchain closure remain open. No installation.
