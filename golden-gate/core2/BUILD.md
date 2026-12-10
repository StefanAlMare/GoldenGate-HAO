# Core 2 — build the Penryn profile and R6 components

[Română](BUILD.ro.md) · [Core 2 dossier](README.md) · [Getting started](../BUILD-GUIDE.md)

Q9300 has no AVX, SSE4.2 or POPCNT. Do not compile the Ivy profile or spoof CPUID. Work on a macOS host in new directories. P1–P9 are runtime checks under Tahoe, not full Golden acceptance.

## 1. Penryn P1–P7 source and compilation

From the repository root, verify the seven patches and apply the series once to the pinned upstream revision. Do not also apply the cumulative diffs.

```sh
ROOT="$(pwd -P)"
SERIES="$ROOT/golden-gate/core2/archive/source-review/R4-closure"
OUT="$HOME/GG-build-Penryn"
(
  cd "$SERIES" &&
  grep '  penryn-series/' SHA256SUMS.txt | shasum -a 256 -c -
) &&
git clone https://github.com/lythka/hao-runtime.git "$OUT" &&
(
  cd "$OUT" &&
  git checkout --detach e0422273b6c78d35b065c903c2342cb3205b5286 &&
  for p in "$SERIES"/penryn-series/000*.patch; do
    git apply --check "$p" && git apply "$p" || exit 1
  done &&
  git diff --check
)
```
```sh
ROOT="$(pwd -P)"
OUT="$HOME/GG-build-Penryn"
SHIM="$ROOT/golden-gate/core2/archive/source-review/R3/C2-01/shim/gg_c2_sdk26_shim.h"
(
  cd "$OUT" &&
  make PROFILE=penryn B=build MACOS_MIN=26.0 \
    SDKROOT="$(xcrun --sdk macosx --show-sdk-path)" \
    CC="clang -include \"$SHIM\"" all
)
```
Contract: [series and SHA-256](archive/source-review/R4-closure/README.md) · [Penryn Makefile and P7/P8/P9 witnesses](archive/source-review/R4-closure-r2/07-P2-P9/) · [SDK shim](archive/source-review/R3/C2-01/shim/gg_c2_sdk26_shim.h). Historical SDK: 26.5 for C2-L1. Outputs are in `build/`; run the Core 2 ISA scan on every x86_64 output before qualification. Do not infer compatibility from `-march` alone.

## 2. C2-L1 (R6G; historical build and reported installation)

From a clean verified Penryn tree, copy into a new directory and apply the published delta. Never use MBP L1 libhao.

```sh
ROOT="$(pwd -P)"
CAND="$ROOT/golden-gate/core2/archive/source-review/R6-R122/R6G/C2-L1-peste-9518510.diff"
test ! -e "$HOME/GG-build-C2-L1" &&
cp -R "$HOME/GG-build-Penryn" "$HOME/GG-build-C2-L1" &&
(
  cd "$HOME/GG-build-C2-L1" &&
  git apply --check "$CAND" &&
  git apply "$CAND"
)
```
Repeat the step 1 make command with `OUT="$HOME/GG-build-C2-L1"` and a new build directory if previous products exist. [R6G contract](archive/source-review/R6-R122/R6G/GG-C2-R6G-STUDIU.md) · [Build hashes](archive/source-review/R6-R122/R6G/build-c2l1.sha256). At R122 C2-L1 was uninstalled. [Recovered exact build contract](archive/source-review/R6.2-R7-recovery/GG-C2-L1-MANIFEST.txt) specifies iMac CLT 26.6.0.0.1781586589, SDK 26.5, Penryn profile and all target; [GG-C2-69](archive/source-review/R6.2-R7-recovery/r7/l1-20261210-153605.txt) documents 18/0/1. R7 reports installation under R6G and 14/0 verification. Full source replay and raw transaction receipts remain open; do not install the historical script.

## 3. Individual R6 components

```sh
(
  set -e
  ROOT="$(pwd -P)"
  KIT="$ROOT/golden-gate/core2/archive/source-review/R6-R122/C2-06/E0/kit"
  OUT="$(mktemp -d "$HOME/gg-core2-tools.XXXXXX")"
  xcrun clang -arch x86_64 -mmacosx-version-min=12.0 -O2 "$KIT/compat63/gg_macho.c" -o "$OUT/gg_macho" &&
  xcrun clang -arch x86_64 -mmacosx-version-min=12.0 -O2 "$KIT/jscavx/gg_jscavx.c" -o "$OUT/gg_jscavx" &&
  xcrun clang -arch x86_64 -mmacosx-version-min=12.0 -O2 -fobjc-arc -framework Foundation -framework Metal "$KIT/pcq/gg_pcq.m" -o "$OUT/gg_pcq" &&
  xcrun clang -arch x86_64 -mmacosx-version-min=12.0 -O2 -fobjc-arc -framework Foundation -framework Metal "$KIT/precompile/gg_xgc.m" -o "$OUT/gg_xgc" &&
  shasum -a 256 "$OUT/"*
)
```
Results: four tools in a new directory. Commands are compilation references, not permission to run them against Apple files. For `gg_pcq` and `gg_xgc` the report confirms only __text identity, not byte-identical files; exact original link flags remain missing. For Core 2 framebuffer r3, CoreWiFi, CoreSpotlight, Cryptex R6F and JSC, follow the [exact R6 build and reproducibility table](archive/source-review/R6-R122/R4-SOURCE-CLOSURE-R3/GG-C2-REPRODUCTIBILITATE-R6.md) and [claim matrix](archive/source-review/R6-R122/CLAIM-EVIDENCE.json). The shared framebuffer inputs are Kepler sources, but the Core 2 binary is not MBP K1g. Apple inputs and restricted SimpleBCM are not distributed; the original GoldenGateStart and some receipts/flags remain gaps. The commands above were not independently executed on macOS during publication.
