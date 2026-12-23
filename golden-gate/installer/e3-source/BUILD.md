# Installer E3 — reproduce the source selection

[Română](BUILD.ro.md) · [Status and limits](STATUS.md) · [Evidence](EVIDENCE.json)

**Source lab only.** Do not start the compiled program, attach devices, or run image, installer, VM or release scripts. You need Git, Go 1.27.4 / 1.27.5 and network access for modules.

## 1. Installer source

Run from the root of this repository. Stop on any error or unexpected tree ID.

```sh
set -eu
test "$(id -u)" -ne 0
ROOT="$PWD/golden-gate/installer"; E3="$ROOT/e3-source/sources"
printf '%s  %s\n' 7005288f89b3fcd47f292231ac7ea959d37a13669b4032b5a05bd37733410827 "$ROOT/r4.1-source/sources/hao-63b057bd-installer-r4.1.patch" 63f7299b6df5b1ffa43c5033dd9f5d026b5128675828c7a8470f48366f7a27d8 "$ROOT/e2-source/sources/r41-to-e2.patch" | shasum -a 256 -c -
LAB=$(mktemp -d "${TMPDIR:-/tmp}/gg-e3.XXXXXXXX")
printf '%s  %s\n' 37840e65064652e9ceb4ef1332017b8280f22d4451d2cb06e5693e27b7a33026 "$E3/e2-to-e3.patch" \
  c38931a3148843cd13932a7db82cb608b0795e5dd35c4e6c69562bb6986b0118 "$E3/hao-runtime-d25585f7-to-e3.patch" | shasum -a 256 -c -
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git read-tree 63b057bdd84307c0dba9582d0945977cafe4d1f2
test "$(git write-tree)" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
git apply --cached "$ROOT/r4.1-source/sources/hao-63b057bd-installer-r4.1.patch"
test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
git apply --cached "$ROOT/e2-source/sources/r41-to-e2.patch"
test "$(git write-tree)" = ea43e597eaa0cc6b300e3aac1e413889e11f2b60
git apply --cached "$E3/e2-to-e3.patch"
test "$(git write-tree)" = b69da00ba95f6f31829c5459521cfaba2d700138
git checkout-index -a
for arch in amd64 arm64; do
  GOTOOLCHAIN=local GOOS=darwin GOARCH=$arch go build -mod=readonly -trimpath -buildvcs=false \
    -o "$LAB/hao-app-$arch" ./cmd/hao-app
done
for arch in amd64 arm64; do
  GOTOOLCHAIN=local GOOS=darwin GOARCH=$arch go vet ./...
done
```

## 2. Runtime source

Continue in the same shell. This step checks the source tree only. The runtime needs macOS and Xcode to compile.

```sh
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git read-tree d25585f7d4ad1215953fc0ee2fe9876c339e5944
test "$(git write-tree)" = a40ebd766f2f911e7d2b12943a178903aaa25b57
git apply --cached "$E3/hao-runtime-d25585f7-to-e3.patch"
test "$(git write-tree)" = 25e41d660204b2d4871add43a696e6f29a183f0a
git checkout-index -a
```

## 3. Independent checks

Use a fresh directory, an unprivileged account and space for both clones, modules and caches. Allow roughly 5 GiB plus Git history and tools for this lab. On macOS, install Xcode command line tools first. For offline use, substitute verified mirrors and a populated module cache.

[Order](ORDER.json) maps private history. The cumulative source selection accounts for 104 HAO positions and six runtime positions subject to the [exclusions](EVIDENCE.json). Runtime positions 4–6 include trial changes. The three HAO WIP rows are informative. SRC-129 carries WIP 2 into position 95. Never reapply these series, WIP or L18.

On Intel macOS with Go 1.27.4 two builds per architecture produced matching bytes per architecture with a shared cache. Root-module `go vet` passed on both targets. The producer's Linux run used Go 1.27.5 separately. Runtime verification stopped at the source tree.

Fifteen selected plan tests, two simulated scratch ownership cases, 13 fake image ownership cases and four license tests passed. For a limited macOS recheck in the same shell, run only the tests below. The last reproduces the known migration failure with 124 rows instead of 122. Stop there.

```sh
cd "$LAB/hao"
export GOTOOLCHAIN=local
go test -count=1 -run '^TestCloseRequiresLiveOwnership$' ./disk/scratch
go test -count=1 -run '^TestMigrateLegacyInputsAndPlan4Bundles$' ./plan/release
```

## 4. Limits and recovery

[Tools](tools/) are research sources. All 32 Python files passed syntax checks. In a separate copy resolve the `/path/to/` examples, imports from `hao-runtime/tools` and `hao/release`, MacPorts tools and relative paths. Do not run these scripts as a batch. Some write files, call producers or handle images.

[resultproof_run.py](tools/resultproof_run.py) expects Python 3.14, `hao_ifunit`, `hao_macho`, LLVM MC 22, matching x86_64 and arm64e caches and export indexes, `units-26C62-report.json` and, for `validate`, the old 26B131 units. Specify only `validate` or `redo`. Other arguments fall through to `redo`. Both branches ran with mocked inputs plus four synthetic checks of the proof logic. Real cache data and ISS-159 remain unverified.

Local VM rows and profile, 26C62 input rows, release waivers, local build hashes and Apple materials are absent. This selection cannot produce installation media on its own. Do not integrate the executables into a system. Leave the lab and retain required sources and reports. Physical rollback has not been tested.

Retain the license texts and attribution. [HAO MIT](../../../LICENSE) · [Notices](../../../NOTICE.md) · [Runtime MIT](https://github.com/lythka/hao-runtime/blob/d25585f7d4ad1215953fc0ee2fe9876c339e5944/LICENSE) · [OCLP BSD-4-Clause](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/feef30bf3738f018cdb28cd1cb1188e6ea9910a4/LICENSE.txt) · [PSP 2.0.11](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.11)

This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.
