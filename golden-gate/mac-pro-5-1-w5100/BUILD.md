# Rebuild the sources

[Română](BUILD.ro.md) · [Repairs](REPAIRS.md) · [EFI](EFI/README.md) · [Rights](RIGHTS.md)

**This gives you the source and its components, not a bootable system.** Assembling a system also needs Golden Gate 27.3 and Tahoe 26.7.5 from Apple, a Kernel Debug Kit, OpenCore Legacy Patcher, and the installer, which is not published. For the general route, start from [HAO](https://github.com/lythka/hao).

| Patch | Starts from | Contents |
|---|---|---|
| `01-kernel-foundation-sandbox.patch` | hao `63b057bd` | Sandbox profile adapter of IntelCommpage |
| `02-metal-framebuffer.patch` | hao `63b057bd` | Metal library for older AMD drivers, with the build script of the installed file |
| `03-cryptex-cachefix-lifs.patch` | hao `63b057bd` | Edits of the shared cache, mounting adapter |
| `04-hao-runtime.patch` | hao-runtime `d25585f7` | The runtime, with our earlier repairs |
| `05-routed-dyld-r3.patch` | after 04 | Library search with `DYLD_*`, for `swift test` |
| `06-plugin-host-arm-r1.patch` | after 05 | ARM-only test bundles, for `swift test` |

Apply each series once to its original base. Do not stack ASUS or E3 patches. Public patch 04 removes internal references from two comments only. [Evidence](EVIDENCE.json) distinguishes incoming and published trees. Use a fresh directory without privileges. Stop on any error.

## 1. Source

From the root of this repository:

```sh
set -eu
HERE="$PWD/golden-gate/mac-pro-5-1-w5100"
(cd "$HERE" && shasum -a 256 -c SHA256SUMS)
LAB=$(mktemp -d /tmp/gg-mp51.XXXXXXXX) || exit 1
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git checkout -q --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
for p in 01-kernel-foundation-sandbox 02-metal-framebuffer 03-cryptex-cachefix-lifs; do
  git apply --index "$HERE/sources/$p.patch"
done
test "$(git write-tree)" = 0e862d1c1af84e696a6f3f1c21237f137d74cf24
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git checkout -q --detach d25585f7d4ad1215953fc0ee2fe9876c339e5944
git apply --index "$HERE/sources/04-hao-runtime.patch"
test "$(git write-tree)" = c2da1b5a5f23a2a82ae748f0e825df0444455946
git apply --index "$HERE/sources/05-routed-dyld-r3.patch"
test "$(git write-tree)" = 36823c762b047d7ed51534fe284f154637caa1d9
git apply --index "$HERE/sources/06-plugin-host-arm-r1.patch"
test "$(git write-tree)" = 34c23f5b633ddc6cb07e53947a180619c9fd25f6
```

## 2. Tests that need no Mac

On Linux, with Python 3.13 or newer, Go 1.27 and a C compiler:

```sh
cd "$LAB/hao"
export GOWORK="$PWD/go.work"
go vet ./producers/cryptex/seal/cachefix
go test ./producers/cryptex/seal/cachefix
python3 -B metal/shims/metal-framebuffer/tests/test_olderdriver.py
cd "$LAB/hao-runtime"
cc -std=gnu11 -Isrc -o "$LAB/dyld_search" tests/host/dyld_search.c && "$LAB/dyld_search"
cc -std=gnu11 -Isrc -o "$LAB/plugin_host" tests/host/plugin_host.c && "$LAB/plugin_host"
```

**Producer report on Linux before redaction.** Go tests passed, `test_olderdriver` 3/3, `dyld_search` 20/20 and `plugin_host` 21/21. The Sandbox report lists 28 tests including five skips with a stand-in for `xcrun`.

**Independent checks on Intel macOS.** Passed `go vet`, 57 cachefix tests (four skipped without real caches), three driver checks, 20 library search checks and 23 Sandbox profile tests (one class skipped). With a compatibility header for Linux `endian.h`, `plugin_host` passed 20 of 21. The final assertion failed. Its fixture lacked the requested `setuid` bit, so this case remains unverified. The [reported MP-9 result](EVIDENCE.json) comes from a separate `swift test` run on the installed Mac after restart. Both XCTest and Swift Testing passed there.

## 3. The Metal library, byte for byte

The installed library was built on Linux with clang 20 and lld 20, against Apple's macOS 27.2 SDK from Xcode:

```sh
cd "$LAB/hao"
bash metal/shims/metal-framebuffer/build-mac-pro-5-1.sh /path/to/MacOSX27.2.sdk "$LAB/metal"
```

The result is the installed file: SHA-256 `e4029058eebcf353d948740dd7ca213a5b4985964b0c28e58d44c10cb73efcdf`. The script explains the one change the copy of the SDK needs. Apple's SDK is not included.

## 4. The runtime, on a Mac with Xcode 27.2

```sh
cd "$LAB/hao-runtime"
make build/libhao.dylib build/libhao_identity.dylib
```

**The full runtime was not rebuilt on a Mac from this export.** The reported rebuild on the Mac covered the previous libraries before installation. [Evidence](EVIDENCE.json) lists installed hashes. Reconstructing the public source trees does not establish binary identity.

`libhao.dylib` contains patches 04 and 05; `libhao_identity.dylib` contains patches 04 and 06. After changing `libhao.dylib`, make the translation caches again.

## 5. Limits

- The runtime's generated tables name the libraries of macOS 27.3 by UUID. They must be made again for another version.
- The first five entries in the seven-patch list, IntelCommpage and HaoExec are build-specific on 26C62. Other mechanisms need validation for each configuration and build. No 27.3.1 qualification.
- Patch 01 is source only. The installed kext, 0.1.0, was built and bound to the kernel by the installer.
- To go back, keep your previous `config.plist`, files and snapshots, and another system to start from.
