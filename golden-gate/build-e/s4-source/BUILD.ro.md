# S4 — construirea candidaților, nu instalarea

[English](BUILD.md) · [Dosar S4](README.ro.md) · [Pregătire](../../BUILD-GUIDE.ro.md)

S4 nu este instalat la checkpointul R2. AIR 19/19 este probă sintetică, nu acceptanță fizică. Din rădăcina repository-ului:

## 1. Runtime L2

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
Rezultat `libhao.dylib`, referință raportată `86be8804af2bc151658ebcb2e12f53784c92acbcf5fdb576ef7052dad678fe75`. [Patch 22](patches/etapa2/libhao/22-HAO-PLANWORD-GUARD-r1.patch) · [Contractul original L2](build-contracts/etapa2/l2/GG-L2-Construire.command). Nu folosi binarul pe Core 2.

## 2. Adaptor AIR S4

Copiem fișierele comune S3 și suprapunem numai [cele trei surse S4](sources/etapa2/adapter-s4/); contractul [GG-S4-Privat](sources/etapa2/GG-S4-Privat.command) verifică aceste diferențe. 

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
Rezultat: adaptor candidat. Compară `nm -gU`, `otool -L`, semnătura și hash-ul cu referința S3 și bonul privat S4. Nu confunda compilarea cu calificarea AIR.

## 3. OBJC-GAP (bibliotecă separată)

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
## 4. Identitate și integrare

r5h necesită baza identității și [delta r5g→r5h](patches/etapa2/build/r5h/), plus contractul [GG-S4-Identitate](sources/etapa2/GG-S4-Identitate.command). Acesta este un script istoric cu căi locale și SSH, nu o comandă portabilă. [Constructorul candidat S4](build-contracts/etapa2/GG-S4-Construire.command) rămâne separat; constructorul r2 executat, bonurile tranzacției, acceptanța și rollback complet sunt încă neconfirmate. Pentru aliasuri, folosește [inventarul R2](../reproduction/R2-ALIASES.json). [Afirmații și dovezi](CLAIM-EVIDENCE.json) · [Lacune](MISSING.md). Comenzile izolate nu au fost recompilate pe macOS de agentul de publicare. Nu autorizează instalare.

## Contract istoric Swift Build MBP91 (SRC-04)

[Bon recuperat și audit dependențe](../../source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json). Compilarea istorică nativă a folosit Swift.org Swift 6.4.2 x86_64 cu CLT MacOSX.sdk după o tentativă eșuată cu SDK Xcode. Raportează Hello x86_64 și rezultat SWBBuildServiceBundle debug. Sursa fixată este [2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09); șapte dependențe rezolvate în audit. Pentru sursa urmărită folosește [instrucțiunile exclusiv sursă Core2](../../core2/BUILD.ro.md) la același commit, nu lock-ul sau binarul platformei. Proveniența instalată curentă MBP, octeții originali Package.resolved, comanda reușită compilare/linkare și digestul rezultatului rămân deschise. Fără afirmație de build integral sau acceptanță SwiftPM xcodebuild.
