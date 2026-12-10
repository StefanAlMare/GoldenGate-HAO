# S3 / K1g — build the components

[Română](BUILD.ro.md) · [Sources and evidence](README.md) · [Getting started](../../BUILD-GUIDE.md)

S3 has scoped acceptance of 23 PASS / 0 FAIL / 2 NOT_VERIFIED. K1g is installed but **not accepted**. Choose a component, not a historical installation script.

## 1. L1 runtime (Ivy Bridge / AVX)

```sh
ROOT="$(pwd -P)"
OUT="$HOME/GG-build-L1"
python3 "$ROOT/golden-gate/build-e/reproduction/replay_runtime.py" L1 "$OUT" &&
(
  cd "$OUT" &&
  make CC="$(xcrun --find clang)" SDKROOT="$(xcrun --sdk macosx --show-sdk-path)" B=build HAO_LIBDIR="$OUT/build" build/libhao.dylib &&
  file build/libhao.dylib &&
  shasum -a 256 build/libhao.dylib
)
```
Output: `build/libhao.dylib`; reported reference `fbafeff519f3d2ef6b3f75645bdc040cfd09e90d48cfe76d37760953f739d603`. [L1 contract and patch order](build-contracts/L1-LIBHAO-BUILD.md). Do not use the Ivy binary on Penryn.

## 2. S3 Metal adapter

S3 retains `native_demand.c` from S2. Use [S3](sources/etapa2/adapter-s3/) and [S2](../r6e-source/export/adapter/S2-calificat/), with the [GG-S3-Adaptor contract](sources/etapa2/GG-S3-Adaptor.command). The reference commands below compile in a new folder, without SSH, sudo or installation.

```sh
(
  set -e
  ROOT="$(pwd -P)"
  OUT="$(mktemp -d "$HOME/gg-S3-adapter.XXXXXX")"
  S3="$ROOT/golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3"
  S2="$ROOT/golden-gate/build-e/r6e-source/export/adapter/S2-calificat"
  SDK="$(xcrun --sdk macosx --show-sdk-path)"
  cp "$S3/"* "$OUT/"
  cp "$S2/native_demand.c" "$OUT/"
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
Result: `libGGMetalABI.dylib`; reported installed S3 adapter prefix is `d76e4be4` (reconcile SDK and signing). Do not load it into the cache after compilation.

## 3. K1f-ds4 and K1g framebuffer

```sh
bash golden-gate/build-e/reproduction/build_kepler_reference.sh K1f-ds4 "$HOME/GG-build-K1f-ds4"
bash golden-gate/build-e/reproduction/build_kepler_reference.sh K1g "$HOME/GG-build-K1g"
```
Result: `libGGKeplerFramebuffer.dylib` and SHA-256 in each directory. Reported references: `a2a23150` and `275d24e9`. [Exact input and flag contract](build-contracts/K1F-DS4-K1G-KEPLER-BUILD.md); [K1g sources](sources/vreme-r4-k1g/K1g/). The isolated builder transcribes the commands; it has not been independently compiled on macOS during publication.

## 4. Cryptex and snapshot

See the [S2/S3 contracts](build-contracts/etapa2/), [historical recipes](install-recipes/) and [shared R7R4/R7R5 producer](../../core2/archive/source-review/R4-closure-r2/06-Cryptex/). Cache construction requires exact local Apple inputs, toolchain, HAO identity and recovery contracts. It is not a standalone kit. [Claim/evidence matrix](CLAIM-EVIDENCE.json) · [Complete R1 inventory](R1-ARCHIVE-RECONCILIATION.tsv). No macOS image is distributed; do not automatically execute transaction scripts.

## ORIENT / RTL definitions (SRC-02)

Independent historical min/fam data replay is now verified. Run from repository root:

```sh
python3 golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py
```

[Audit and exact inputs](../../source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json). This replays historical data in scratch space, not current installed runtime or Apple ABI selection; do not execute the archived SSH wrapper for reproduction.
