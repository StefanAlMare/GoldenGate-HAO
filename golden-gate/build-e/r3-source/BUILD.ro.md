# R3 — construirea runtime-ului HAO

[English](BUILD.md) · [Surse R3](README.ro.md) · [Pregătire](../../BUILD-GUIDE.ro.md)

Din rădăcina repository-ului, verifică exportul, apoi reconstituie sursa în director nou. Utilitarul verifică arborele sursă upstream pregătit, ordinea celor cinci patch-uri și digestul arborelui. Dacă directorul de ieșire există deja, alege un alt nume; nu-l șterge automat.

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
Ieșire: `$HOME/GG-build-R3/build/libhao.dylib`. Arbore sursă așteptat: `c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f`. Contractul istoric și bonurile clang/make sunt în [build/](export/R3-active/00-hao-core/build/); secvența verificată în [RUNTIME-REPLAY.json](../reproduction/RUNTIME-REPLAY.json). Compilarea locală de mai sus nu a fost executată în timpul publicării; SDK-ul istoric diferit poate schimba rezultatul. Pentru celelalte intervenții R3 folosește matricea de surse și bonuri din README, apoi [ghidul R4](../r4-source/BUILD.ro.md). Lowerer-ul exact și toolchain-ul Swift rămân lacune declarate. Nicio instalare.
