# S3 / K1g — construirea componentelor

[English](BUILD.md) · [Surse și dovezi](README.ro.md) · [Pregătire](../../BUILD-GUIDE.ro.md)

S3 este acceptat în domeniul 23 PASS / 0 FAIL / 2 NOT_VERIFIED. K1g este instalat, dar **neacceptat**. Alege componenta, nu un script istoric de instalare.

## 1. Runtime L1 (Ivy Bridge / AVX)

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
Ieșire: `build/libhao.dylib`; referință raportată `fbafeff519f3d2ef6b3f75645bdc040cfd09e90d48cfe76d37760953f739d603`. [Contract L1 și ordinea patch-urilor](build-contracts/L1-LIBHAO-BUILD.md). Nu folosi binarul Ivy pe Penryn.

## 2. Adaptor Metal S3

Sursa S3 păstrează `native_demand.c` din S2. Folosește [S3](sources/etapa2/adapter-s3/) și [S2](../r6e-source/export/adapter/S2-calificat/), cu contractul [GG-S3-Adaptor](sources/etapa2/GG-S3-Adaptor.command). Comenzile de referință de mai jos compilează într-un folder nou, fără SSH, sudo sau instalare.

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
Rezultat: `libGGMetalABI.dylib`; prefixul raportat pentru adaptorul S3 instalat este `d76e4be4` (SDK-ul și semnarea trebuie reconciliate). Nu îl încărca în cache după compilare.

## 3. K1f-ds4 și K1g: framebuffer

```sh
bash golden-gate/build-e/reproduction/build_kepler_reference.sh K1f-ds4 "$HOME/GG-build-K1f-ds4"
bash golden-gate/build-e/reproduction/build_kepler_reference.sh K1g "$HOME/GG-build-K1g"
```
Rezultat: `libGGKeplerFramebuffer.dylib` și SHA-256 în fiecare director. Referințe raportate: `a2a23150` și `275d24e9`. [Contractul exact al intrărilor și al steagurilor](build-contracts/K1F-DS4-K1G-KEPLER-BUILD.md); [surse K1g](sources/vreme-r4-k1g/K1g/). Constructorul izolat este o transcriere a comenzilor, nu o recompilare independentă validată pe macOS.

## 4. Cryptex și snapshot

Vezi [contractele S2/S3](build-contracts/etapa2/), [rețetele istorice](install-recipes/) și [producătorul comun R7R4/R7R5](../../core2/archive/source-review/R4-closure-r2/06-Cryptex/). Construirea unui cache necesită intrări Apple locale exacte, toolchain, identitatea HAO și contractele de rollback. Nu este un kit autonom. [Matrice afirmații/dovezi](CLAIM-EVIDENCE.json) · [Inventar complet R1](R1-ARCHIVE-RECONCILIATION.tsv). Nicio imagine macOS nu este distribuită; nu se rulează automat scripturile tranzacționale.

## Definiții ORIENT / RTL (SRC-02)

Reproducerea independentă a datelor istorice min/fam este verificată. Din rădăcina repository-ului:

```sh
python3 golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py
```

[Audit și intrări exacte](../../source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json). Reproduce datele istorice în spațiu temporar, nu runtime-ul instalat sau selecția ABI Apple; nu executa wrapper-ul SSH arhivat pentru reproducere.
