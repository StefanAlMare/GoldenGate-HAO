# Build C — ce poate fi reprodus

[English](BUILD.md) · [Rezultate Build C](README.ro.md) · [Ghid de intrare](../BUILD-GUIDE.ro.md)

Build C este o referință istorică, nu un kit public complet. Patch-ul [livepatch/compression](patches/hao-livepatch-compression.patch) este Python, deci nu produce un dylib. Într-un checkout **separat al reviziei HAO corespunzătoare Build C**, verifică mai întâi aplicarea. Revizia exactă și imaginea C completă trebuie recuperate; nu aplica orbește pe HEAD upstream.

```sh
ROOT="$(pwd -P)"
PATCH="$ROOT/golden-gate/build-c/patches/hao-livepatch-compression.patch"
# Set this to your separate, matching HAO source checkout:
HAO_SRC="$HOME/hao-build-c-source"
(
  cd "$HAO_SRC" &&
  git apply --check "$PATCH" &&
  git apply "$PATCH" &&
  python3 -m py_compile tools/hao/src/livepatch.py
)
```
Rezultat: fișierul Python patch-uit trece verificarea sintactică. Nu este test de hardlink/compresie sau autorizare de scriere System. Pentru toolchain, urmează [dovezile CLT](TOOLCHAIN-EVIDENCE.ro.md), [Xcode](XCODE.ro.md) și [MacPorts](MACPORTS.ro.md); execută exemplele doar în proiecte de probă. Pentru reproducerea HAO curentă folosește [R3](../build-e/r3-source/BUILD.ro.md), nu amesteca intervenții C/D în E.
