# Core 2 — cum construiești profilul Penryn și componentele R6

Acest contract păstrează checkpointul R6. [Contractul curent R348 de compilare și revenire](r10-source/BUILD.ro.md).

[English](BUILD.md) · [Dosar Core 2](README.ro.md) · [Pregătire](../BUILD-GUIDE.ro.md)

Q9300 nu are AVX, SSE4.2 sau POPCNT. Nu compila cu profilul Ivy și nu falsifica CPUID. Lucrează pe o gazdă macOS, în directoare noi. P1–P9 sunt probe runtime sub Tahoe, nu acceptanță completă Golden.

## 1. Sursa Penryn P1–P7 și compilare

Din rădăcina repository-ului, verifică cele șapte patch-uri și aplică seria o singură dată pe revizia upstream fixată. Nu aplica și diff-urile cumulative.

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
Contract: [seria și SHA-256](archive/source-review/R4-closure/README.ro.md) · [Makefile Penryn și martori P7/P8/P9](archive/source-review/R4-closure-r2/07-P2-P9/) · [shim SDK](archive/source-review/R3/C2-01/shim/gg_c2_sdk26_shim.h). SDK istoric: 26.5 pentru C2-L1. Rezultatele se păstrează în `build/`; verifică toate binarele x86_64 cu scanarea ISA din dosarul Core 2 înainte de orice calificare. Nu declara compatibilitate numai din `-march`.

## 2. C2-L1 (R6G; build istoric și instalare raportată)

Pe un arbore Penryn curat și verificat, copiază într-un director nou și aplică delta publicată. Nu folosi libhao L1 de pe MBP.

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
Repetă comanda make din pasul 1 cu `OUT="$HOME/GG-build-C2-L1"` și un nume de build nou dacă există produse anterioare. [Contractul R6G](archive/source-review/R6-R122/R6G/GG-C2-R6G-STUDIU.md) · [Hash-uri construite](archive/source-review/R6-R122/R6G/build-c2l1.sha256). La R122 C2-L1 era neinstalat. [Contractul exact recuperat](archive/source-review/R6.2-R7-recovery/GG-C2-L1-MANIFEST.txt) precizează iMac CLT 26.6.0.0.1781586589, SDK 26.5, profil Penryn și ținta all; [GG-C2-69](archive/source-review/R6.2-R7-recovery/r7/l1-20261210-153605.txt) documentează 18/0/1. R7 raportează instalarea R6G și verificarea 14/0. Bonurile originale aplicare/verificare au fost recuperate la 11 decembrie; reproducerea integrală independentă și rollback-ul fizic rămân deschise. Nu instala scriptul istoric.

## 3. Componente individuale R6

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
Rezultate: patru unelte în director nou. Comenzile sunt referințe de compilare, nu permisiune de executare pe fișiere Apple. Flag-urile PCQ/Xgc originale sunt recuperate în [proiecția transcriptului R4](archive/source-review/R4-recovery-20261211/gg_pcq_xgc/GG-PCQ-XGC-FLAGS.txt). SHA-256 binare originale verificate; rebuild bit-identic raportat de expeditor, neexecutat independent aici. Pentru framebuffer Core 2 r3, CoreWiFi, CoreSpotlight, Cryptex R6F și JSC, urmează [tabelul exact de construcție și reproducere R6](archive/source-review/R6-R122/R4-SOURCE-CLOSURE-R3/GG-C2-REPRODUCTIBILITATE-R6.md) și [matricea afirmațiilor](archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Constructorul framebuffer comun folosește intrări Kepler, dar nu confundă binarul Core 2 cu K1g MBP. Datele Apple și SimpleBCM restricționat nu sunt distribuite; GoldenGateStart original și unele bonuri/flag-uri rămân lacune. Comenzile de mai sus nu au fost executate independent pe macOS în timpul publicării.

## Swift Build — obținerea exactă a sursei upstream (SRC-04)

Manifestul sursă local Core 2 concordă cu commitul oficial și toate cele 1.310 intrări urmărite. Din rădăcina checkout-ului Golden Gate, obține sursa într-un director nou și compară arborele Git:

```sh
ROOT="$(pwd -P)"
OUT="$(mktemp -d "$HOME/gg-swiftbuild-source.XXXXXX")"
git clone --no-checkout https://github.com/swiftlang/swift-build.git "$OUT" &&
git -C "$OUT" checkout --detach 2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09 &&
test "$(git -C "$OUT" rev-parse 'HEAD^{tree}')" = 'bb993399bfcc4034a8e12d397c883143df244fa2' &&
git -C "$OUT" ls-tree -r HEAD > "$OUT/../$(basename "$OUT")-TRACKED-TREE.txt" &&
diff -u "$ROOT/golden-gate/core2/archive/source-review/R6.2-R7-recovery/git/Core2-SwiftBuild/TRACKED-TREE.txt" "$OUT/../$(basename "$OUT")-TRACKED-TREE.txt"
```

[Auditul](../source-closure/recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json) verifică obiectele upstream; comanda de obținere nu a fost executată pe gazda macOS. Este un pas exclusiv de sursă, nu contractul istoric de compilare: lock-ul original și logul build reușit sunt în [predarea R4](archive/source-review/R4-recovery-20261211/README.ro.md); comanda originală integrală și intrările locale/generate trebuie confirmate înainte de a declara reproducerea binară. GG-C2-68 oprit fără rezultate. Păstrează licența upstream cu Runtime Library Exception. Nu copia buildul MBP și nu instala pe Core 2 pe baza acestei verificări.

## 11 decembrie — contracte istorice de construire recuperate

[Inventarul R4](archive/source-review/R4-recovery-20261211/INTAKE.json) identifică cele 14 patch-uri ordonate (nu aplica și delta cumulativă), [log C2-L1](archive/source-review/R4-recovery-20261211/c2l1-r6g/build-c2l1.log) și [lock Swift Build Core2 original](archive/source-review/R4-recovery-20261211/matrice-xcode/swb/Package.resolved). Capetele index concordă cu cele două manifeste sursă. Replay integral și build macOS independent neexecutate. Bonuri aplicare/verificare R6G recuperate; rollback neexecutat. SDK/donori Apple rămân locali.

[Fișa R6H și sursele C2-L6/K1k](r6h-source/BUILD.ro.md)
