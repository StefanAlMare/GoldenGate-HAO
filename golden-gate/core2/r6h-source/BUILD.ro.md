# Core 2 R6H · compilare, verificare și revenire

Acest contract păstrează checkpointul R6H. [Contractul curent R348 de compilare și revenire](../r10-source/BUILD.ro.md).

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

## Compilare nativă, Xcode 27.2 și Swift Build

Folosește CLT 26.6 izolat, obținut de la Apple, și căile explicite către compilator și SDK. Exemplele C, C++ și Objective-C folosesc [intrările originale](../archive/source-review/R4-recovery-20261211/matrice-xcode/matrice/src). Comenzile de mai jos produc executabile într-un director temporar.

```bash
CLT=/path/to/isolated/CommandLineTools
SDK="$CLT/SDKs/MacOSX.sdk"
FIX=golden-gate/core2/archive/source-review/R4-recovery-20261211/matrice-xcode/matrice/src
OUT="$(mktemp -d)"
"$CLT/usr/bin/clang" -arch x86_64 -march=penryn -isysroot "$SDK" "$FIX/hello.c" -o "$OUT/hello-c" &&
"$CLT/usr/bin/clang++" -arch x86_64 -march=penryn -isysroot "$SDK" "$FIX/hello.cpp" -o "$OUT/hello-cxx" &&
"$CLT/usr/bin/clang" -arch x86_64 -march=penryn -isysroot "$SDK" -framework Foundation "$FIX/hello.m" -o "$OUT/hello-objc" &&
file "$OUT/"*
```

În Xcode 27.2 (27B52), folosește un proiect local și configurația izolată din [fișa GG-C2-83](../archive/source-review/R4-recovery-20261211/matrice-xcode/rapoarte/cmdb83-20261210-214816.txt). Pentru matricea AppKit, folosește [proiectul GGXApp](../archive/source-review/R4-recovery-20261211/matrice-xcode/matrice/src/xproj/GGXApp.xcodeproj/project.pbxproj) cu [fișierul Swift recuperat](../archive/source-review/R4-recovery-20261211/matrice-xcode/matrice/src/xproj/GGXApp/main.swift) și serviciul Swift Build nativ Intel conform [rețetei GG-C2-81](../archive/source-review/R4-recovery-20261211/matrice-xcode/matrice/matrice-81.sh.txt). Calificarea urmărește Debug x86_64, Release universal și deschiderea aplicației. [Sursa Swift Build fixată](../BUILD.ro.md) · [Blocarea dependențelor](../archive/source-review/R4-recovery-20261211/matrice-xcode/swb/Package.resolved) · [Bonul 3/3](../archive/source-review/R4-recovery-20261211/matrice-xcode/rapoarte/xcodebuild81-20261210-211204.txt).


Cu arborele Swift Build fixat, lock-ul Core 2 și Xcode 26.6 (17F113, Apple Swift 6.3.3), reproducerea istorică pornește din directorul sursă Swift Build. [Proveniența producătorului](SWIFTBUILD-PROVENANCE.json) fixează digesturile intrărilor generate și ale binarului. Compilarea independentă cu digest identic rămâne deschisă.

```bash
swift build -c release --arch x86_64 --product SWBBuildServiceBundle --scratch-path ../build > ../build.log 2>&1
```

## AWDL după reinițializarea Wi-Fi

Garda r1 este un LaunchDaemon pentru configurația P5Q/26B131. Într-un mediu de test autorizat, folosește împreună [scriptul](awdl/gg-awdl-guard.sh) și [plist-ul](awdl/com.goldengate.awdlguard.plist). Plist-ul declară lansarea la 30 s. Verifică ieșirea `ifconfig awdl0` și cronometrează revenirea după un ciclu Wi-Fi; compară cu [bonul GG-C2-117](R255-PUBLIC-STATE.json). Pentru revenire, descarcă jobul din domeniul system și înlătură fișierele instalate de acel job, inclusiv fișierul său de stare. Bonul complet [DYN → E0](R255-PUBLIC-STATE.json) confirmă revenirea System și Preboot. Revenirea integrală R6H → R6G necesită bon separat.

## Verificarea legării din obiectele originale

Pentru arhiva autorizată R8, indică directorul original `build-c2l6` și folosește toolchain-ul macOS documentat, cu SDK 26.5 și linker 1267.0. Verificatorul cere Python 3.11 sau ulterior.

```bash
python3 golden-gate/core2/r6h-source/verify-original-relink.py /path/to/build-c2l6
```

Verificatorul controlează 65 de intrări după SHA-256, normalizează marcajele de timp de depanare, leagă și verifică semnătura într-un director temporar. Digestul rezultat coincide cu cel al C2-L6 instalat. Proba de compilare integrală din surse rămâne separată. [R8](R8-COORDINATION.json).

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
