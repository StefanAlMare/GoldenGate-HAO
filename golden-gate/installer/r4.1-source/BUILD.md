# Rebuild Installer R4.1 from source

[Română](BUILD.ro.md) · [Scope and qualification](STATUS.md) · [Intake](INTAKE.json)

## Reconstruct the verified tree

Use Git and Go 1.26 or later as required by HAO's `go.work`. Start in a separate source directory. Use the [cumulative source patch](sources/hao-63b057bd-installer-r4.1.patch) from this checkpoint.

```sh
set -eu
PATCH=/absolute/path/to/hao-63b057bd-installer-r4.1.patch
printf '%s  %s\n' 7005288f89b3fcd47f292231ac7ea959d37a13669b4032b5a05bd37733410827 "$PATCH" | shasum -a 256 -c -
git clone https://github.com/lythka/hao.git hao-r41
cd hao-r41
git switch --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
test "$(git rev-parse 'HEAD^{tree}')" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
git apply --check --index "$PATCH"
git apply --index "$PATCH"
test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
```

The expected result is the candidate's source tree, including 37 changed paths and its tests. The candidate commit and its private history are recorded in [INTAKE.json](INTAKE.json) for provenance. To repeat from a clean state, use a fresh checkout of the pinned HAO base. This restores only a scratch source tree. Runtime recovery is tracked separately in [STATUS.md](STATUS.md).

## Compile and check without installing

Use the module pins and sums in the reconstructed tree. To prepare offline use the same `GOMODCACHE` across preparation and verification. Fetch the pinned Go toolchain and modules before disconnecting. For Go, prepare each workspace member's module graph and repeat builds and tests with `GOPROXY=off GOTOOLCHAIN=local`.

```sh
for gg_module in . core disk plan producers screens; do
  (cd "$gg_module" && go mod download)
done
GOOS=darwin GOARCH=amd64 go build ./...
GOOS=darwin GOARCH=arm64 go build ./...
go test -cover ./plan/dest
go test ./plan/installplan
go vet ./plan/{dest,installplan,assemble,target,detect} ./disk/priv ./cmd/hao-app
```

Run the commands in Bash or Zsh. Use a macOS build host for native vet and tests. Go compilation checks the source. It does not construct an installer image or verify runtime output.

For the selector, obtain [original OCLP at the pinned revision](https://github.com/dortania/OpenCore-Legacy-Patcher/tree/410815b2efe6a3301652bc8b741b60dd5e09f387). Prepare a Python site with the OCLP dependencies needed by that tree, including PyObjC, packaging and py_sip_xnu. Before going offline, retain the pinned checkouts, module cache and Python dependencies. Exact Recovery Python environment and replay of the producer's Linux shim remain open. The selector checks its own `oclp-pin.json` before using OCLP.

```sh
git clone https://github.com/dortania/OpenCore-Legacy-Patcher.git /absolute/path/to/oclp
git -C /absolute/path/to/oclp switch --detach 410815b2efe6a3301652bc8b741b60dd5e09f387
cd release/host-tools/gg-installer
OCLP_SOURCE=/absolute/path/to/oclp OCLP_SITE=/absolute/path/to/python-site \
  python3 -I -B -m unittest discover -s tests
```

Example profiles and selection fixtures are in the patch. [EXAMPLES.json](EXAMPLES.json) records the two rejected or pending plan outcomes. Actual Recovery media and Apple payloads require authorized original inputs. The archived planning case uses donor build `25G342` and Golden build `26B131`. No Apple or PSP payload was needed for the source checks. PSP would be an external input for later patchset application; it was unused in R4.1.

## License and credit

HAO is by lythka under MIT. Installer changes and tests in the public patch are Golden Gate work over that source. OCLP is by Dortania under BSD-4-Clause and is used by reference. Anathema PR #122 (`5f1b4604`) informed Preboot semantics. Its APFS builder was not imported. [HAO license](../../../LICENSE) · [Pinned HAO notices](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/NOTICE.md) · [Pinned OCLP license](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/410815b2efe6a3301652bc8b741b60dd5e09f387/LICENSE.txt).

The original cumulative patch preserves a historical BSD-3-Clause label. The pinned OCLP LICENSE.txt is authoritative and contains four conditions (BSD-4-Clause). The patch is preserved byte for byte. Its source documentation will be corrected in the next Claude delta.
