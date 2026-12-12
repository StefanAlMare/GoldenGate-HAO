# Core 2 R6H · compilare, verificare și revenire

[English](BUILD.md) · [Stare hardware](STATUS.ro.md) · [Cerințe Core 2](../BUILD.ro.md)

## Reproducerea arborelui sursă C2-L6 și compilare

Pe macOS, din rădăcina repository-ului, cu Git, Make, Xcode și SDK macOS 26.5. Aplică o singură dată [seria Penryn](../archive/source-review/R4-closure/penryn-series/), [seria C2-L1](../archive/source-review/R4-recovery-20261211/git/c2l1-patches/) și [delta C2-L6](src/C2-L6-over-C2-L1.patch). Compilarea folosește [shim-ul SDK](../archive/source-review/R3/C2-01/shim/gg_c2_sdk26_shim.h).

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

Toți cei trei arbori Git coincid cu originalele. Compilarea independentă și verificarea semnăturii au trecut. SHA-256 diferă față de C2-L6 instalat. Compilarea originală include informații de depanare și o mapare a prefixului sursă. Mediul exact și echivalența binară rămân deschise. Dylib-ul original conține căi locale și nu este distribuit.

Comparația statică a izolat diferențele la metadatele de depanare, UUID și semnătură. Toate secțiunile de cod și date măsurate coincid. [Comparația binară](C2-L6-BINARY-COMPARISON.json).

[Bonul de construire recuperat](../../source-closure/recovery-20261212/EVIDENCE.json) identifică SDK-ul original 26.5, editorul de legături 1267.0, compilatorul consemnat într-un obiect original și toate cele 65 de intrări de legare. Legarea izolată din acele intrări a trecut verificarea semnăturii și a reprodus secțiunile mapate și datele link-edit verificate. UUID-ul, semnătura și digestul integral diferă încă.

## Compilare și verificare K1k

Din rădăcina repository-ului, cu același SDK, Bash și Python 3:

```bash
bash golden-gate/build-e/s10-source/build-kepler.sh core2
(
    cd golden-gate/core2/r6h-source/artifacts
    shasum -a 256 -c SHA256SUMS.txt
    codesign --verify --strict libGGKeplerFramebuffer-K1k.dylib
)
```

SHA-256 coincide pentru K1h, K1i, K1j și K1k. [Intrările Core 2](KEPLER-INPUTS.json) · [Bonul compilării](KEPLER-BUILD.json) · [Biblioteca K1k](artifacts/libGGKeplerFramebuffer-K1k.dylib).

## Utilizare și revenire

Înaintea evaluării pe Q9300/GTX 780 Ti, verifică build-ul OS, snapshotul pornit, identitatea, dependențele și hash-urile încărcate față de [citirea live](READBACK.json). Fluxul HAO Install/Update/Repair cere mediu separat, preflight și o referință recuperabilă. Rămân deschise harta completă de instalare R6H și reproducerea r5h. Consultă [schema de instalare](../INSTALLATION-LAYOUT.ro.md) și [bonurile R6G](../archive/source-review/R4-recovery-20261211/README.ro.md). Înregistrează starea System/Data/Preboot, snapshotul pornit, modulele încărcate și probele funcționale afectate. Revenirea fizică R6H rămâne neconfirmată.
