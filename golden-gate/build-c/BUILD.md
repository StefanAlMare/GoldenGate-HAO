# Build C — reproducible scope

[Română](BUILD.ro.md) · [Build C results](README.md) · [Getting started](../BUILD-GUIDE.md)

Build C is a historical reference, not a complete public build kit. The [livepatch/compression patch](patches/hao-livepatch-compression.patch) changes Python and does not produce a dylib. In a **separate checkout of the matching Build C HAO revision**, check applicability first. The exact revision and complete C image remain to recover; do not blindly apply to upstream HEAD.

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
Result: the patched Python file passes syntax checking. This is not a hardlink/compression test or authorization for System writes. For the toolchain, use [CLT evidence](TOOLCHAIN-EVIDENCE.md), [Xcode](XCODE.md) and [MacPorts](MACPORTS.md); run examples only in test projects. For current HAO source replay use [R3](../build-e/r3-source/BUILD.md); do not mix C/D interventions into E.
