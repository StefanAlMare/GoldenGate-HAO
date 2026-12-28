# Rebuild the sources

[Română](BUILD.ro.md) · [Repairs](REPAIRS.md) · [EFI](EFI/README.md) · [Rights](RIGHTS.md)

**This guide builds the repair components.** Assembling a system also needs Golden Gate 27.3 and Tahoe 26.7.5 from Apple, a Kernel Debug Kit, OpenCore Legacy Patcher, and the installer, which is not published. For the general route, start from [HAO](https://github.com/lythka/hao).

| Patch | Starts from | Contents |
|---|---|---|
| `01-kernel-foundation-haoexec.patch` | hao `63b057bd` | IntelCommpage 0.2.1, HaoExec 0.4.0, generator of the five OpenCore patches |
| `02-metal-framebuffer.patch` | hao `63b057bd` | Metal library for older AMD drivers |
| `03-cryptex-cachefix-lifs.patch` | hao `63b057bd` | Edits of the shared cache, mounting adapter |
| `04-hao-runtime.patch` | hao-runtime `d25585f7` | The runtime of this computer, with our earlier repairs |

## 1. Source

Start at the root of this repository.

```sh
set -eu
HERE="$PWD/golden-gate/ivy-bridge-rx580"
(cd "$HERE" && shasum -a 256 -c SHA256SUMS)
LAB=$(mktemp -d "${TMPDIR:-/tmp}/gg-ivy.XXXXXXXX")
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git checkout -q --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
for p in 01-kernel-foundation-haoexec 02-metal-framebuffer 03-cryptex-cachefix-lifs; do
  git apply --index "$HERE/sources/$p.patch"
done
test "$(git write-tree)" = 119c4feda55f6b6f7ae4df2d94c0697880c7f677
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git checkout -q --detach d25585f7d4ad1215953fc0ee2fe9876c339e5944
git apply --index "$HERE/sources/04-hao-runtime.patch"
test "$(git write-tree)" = 8727e68179ffb261eca3772751b48c4d4870f2e2
```

## 2. Tests that need no Mac

Use Python 3.13 or newer and Go 1.27.

```sh
cd "$LAB/hao"
python3 -B intel/kernel/foundation/tests/test_general.py
python3 -B intel/kernel/kc-binder/tests/test_facts.py
python3 -B intel/kernel/kc-binder/tests/test_kcbind.py
go vet ./producers/cryptex/seal/cachefix
go test -count=1 -v ./producers/cryptex/seal/cachefix
GOOS=darwin GOARCH=amd64 go build -mod=readonly -trimpath -buildvcs=false ./producers/cryptex/seal/cachefix
```

These passed on Linux on the exact trees above. Tests that need Apple's files skip themselves. The Go program also compiles for macOS on Intel.

## 3. Rebuild on an Intel Mac

**6/6 executable hashes matched.** The 28 December audit used Xcode 26.6 (17F113), Python 3.14.11 and Go 1.27.4. The Python suites passed 28 tests and skipped 6. The Go package passed 15 top-level tests and skipped 4. Go vet and the darwin/amd64 build passed. [Recorded identities and limits](VERIFICATION.json)

Keep the same shell and the fresh `$LAB` from step 1. Use the dependency commits pinned in HAO. The local rebuild used the corresponding header subsets, including `Headers/mach-o/nlist.h` in MacKernelSDK. The full submodule checkouts below provide the source files. The mounting adapter is reproduced for historical comparison only. **Keep it out of deployed systems.**

```bash
cd "$LAB/hao-runtime"
make -j4 all
cd "$LAB/hao"
git submodule update --init -- third_party/xnu third_party/Lilu third_party/MacKernelSDK
sh intel/shims/lifs-compat/build "$LAB/liblifs_compat.dylib"
/bin/bash runtime/kext/build.sh "$LAB/kext"
python3.14 intel/kernel/foundation/commpage_build.py \
  --donor-source "$PWD/third_party/xnu" --lilu "$PWD/third_party/Lilu" \
  --sdk "$PWD/third_party/MacKernelSDK" --out "$LAB/commpage"
```

### Build the system library separately

The full framebuffer probe stopped because this Mac lacked the optional Metal Toolchain. These commands reproduce the system library part of `metal/shims/metal-framebuffer/metal-framebuffer` with the same compiler flags and link order. They do not compile the test shaders or run a GPU test.

```bash
cd "$LAB/hao"
/bin/bash -s -- "$LAB/fb" <<'SYSTEM_LIBRARY'
#!/bin/bash
set -eu
src="$PWD/metal/shims/metal-framebuffer/src"
outdir="${1:?new output directory required}"
mkdir "$outdir"
flags=(-arch x86_64 -mmacosx-version-min=26.0 -O2)
warn=(-Wall -Wextra -Werror -Wno-deprecated-declarations)
system=("${flags[@]}" -fobjc-arc "${warn[@]}" -DFB_SYSTEM=1)
objs=()
for name in encoder gate coherence legacy; do
    obj="$outdir/$name.o"
    if [ "$name" = encoder ]; then obj="$outdir/system.o"; fi
    xcrun clang "${system[@]}" -c "$src/$name.m" -o "$obj"
    objs+=("$obj")
done
for name in WeatherASTC TexGuard DSGuard CpuGuard; do
    xcrun clang "${flags[@]}" -fno-objc-arc "${warn[@]}" -Wno-unused-parameter \
      -Wno-unguarded-availability-new -I "$src/legacy" \
      -c "$src/legacy/$name.m" -o "$outdir/$name.o"
    objs+=("$outdir/$name.o")
done
xcrun clang++ -std=c++17 "${system[@]}" -dynamiclib -framework Foundation \
    -framework Metal -install_name /usr/lib/hao/libmetal-framebuffer.dylib \
    "${objs[@]}" "$src/frontend.mm" "$src/lower.cpp" -o "$outdir/libmetal-framebuffer.dylib"
codesign -s - "$outdir/libmetal-framebuffer.dylib"
shasum -a 256 "$outdir/libmetal-framebuffer.dylib"
SYSTEM_LIBRARY
```

### Compare with the recorded ASUS files

Use the original toolchain for byte comparison. A difference requires investigation before claiming a matching build. This covers the two kext executables and four libraries. It excludes bundle metadata, the rest of the cache and any full operating system image.

```sh
(cd "$LAB" && shasum -a 256 -c - <<'MATCH'
199941e6a6fae719e4c5818b1cabe9a66c4d1a34303649107443c70a0d15263e  kext/HaoExec.kext/Contents/MacOS/HaoExec
0fd5f4aad7c7b1b3787daf024ce915a279cdc2ec5d72036cb7f0d59e550b94fd  commpage/IntelCommpage.kext/Contents/MacOS/IntelCommpage
6955721391bf94a630e6717857419194fb519419b9d2aa86fed505a741533a3e  fb/libmetal-framebuffer.dylib
0ea5e248694ca79bdc1cacbaf61eacb895713f450cb2dcd5f19d2fa06dafb201  hao-runtime/build/libhao.dylib
63d9a4e5c738f3b83223d15d58427151f922d1a72c296413fc8af452e865cba9  hao-runtime/build/libhao_identity.dylib
98020db87f61bf82226db980222c5ae906064a9bdcf2171541b17358803533f0  liblifs_compat.dylib
MATCH
)
```

### Optional full shader build with the Metal Toolchain

```sh
cd "$LAB/hao"
python3.14 -I metal/shims/metal-framebuffer/metal-framebuffer build "$LAB/metal-framebuffer"
```

## 4. Limits

- The kernel extensions and patches 1–5 hold no value tied to one kernel. The generated runtime tables name the libraries of macOS 27.3 by UUID and must be made again for another version.
- `sources/01` leaves out the older recipe tied to 27.3. The README of `kc-binder` still mentions it.
- The physical result applies only to this ASUS on 26C62. The separate Mac rebuild involved no installation.
- Recovery is unqualified. Keep an independent boot path and a full backup. Restoring the previous EFI alone cannot restore the runtime or Cryptex.
