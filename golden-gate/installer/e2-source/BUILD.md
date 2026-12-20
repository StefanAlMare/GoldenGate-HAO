# Installer E2 — reproduce the source selection

[Română](BUILD.ro.md) · [Trial and safety limits](STATUS.md) · [Evidence](EVIDENCE.json) · [Patch](sources/r41-to-e2.patch)

**Source lab only.** Use an unprivileged shell on macOS, Git, Xcode command line tools, Go 1.27.4 and Python 3.14. Allow 5 GiB as a planning estimate, plus toolchains and Git history. Do not start the compiled program, attach devices or run image, installer, VM or release scripts.

## 1. Prepare a clean tree

Start in the root of a checkout of this Golden Gate revision. Keep the same shell through step 4. Offline, substitute a verified local mirror for the HAO URL. Apply public R4.1 once and then the E2 increment once. Never combine this route with the private bundle or private patch series. Stop on any error or unexpected ID.

```sh
set -eu
test "$(id -u)" -ne 0
E2="$PWD/golden-gate/installer/e2-source"
R41="$E2/../r4.1-source/sources/hao-63b057bd-installer-r4.1.patch"
DELTA="$E2/sources/r41-to-e2.patch"
printf '%s  %s\n' 7005288f89b3fcd47f292231ac7ea959d37a13669b4032b5a05bd37733410827 "$R41" \
  63f7299b6df5b1ffa43c5033dd9f5d026b5128675828c7a8470f48366f7a27d8 "$DELTA" | shasum -a 256 -c -
LAB=$(mktemp -d "$TMPDIR/gg-e2.XXXXXXXX")
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
HAO=63b057bdd84307c0dba9582d0945977cafe4d1f2
test "$(git rev-parse "$HAO^{tree}")" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
git read-tree "$HAO"
git apply --cached --check "$R41"
git apply --cached "$R41"
test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
git apply --cached --check "$DELTA"
git apply --cached "$DELTA"
test "$(git write-tree)" = ea43e597eaa0cc6b300e3aac1e413889e11f2b60
git checkout-index -a
git diff --exit-code
```

E2 changes 242 paths with rename detection. Eight retired recipe files leave only the scratch index before checkout. The public tree differs from the private export. [Order and identities](ORDER.json).

## 2. Compile without launching

Use `go.work` and each module's `go.mod` and `go.sum`. To prepare an empty cache on a connected build host, run `go mod download` in each of `.`, `core`, `disk`, `plan`, `producers` and `screens` with checksum verification enabled. Retain the verified cache. Missing modules or inconsistent checksums stop the build. No Apple inputs are required for these checks.

```sh
export GOPROXY=off GOTOOLCHAIN=local GOWORK=auto
export GOCACHE="$LAB/go-cache" TMPDIR="$LAB"
go version
go run ./internal/genstamp -out "$LAB/stamps.go"
cmp internal/register/stamps_gen.go "$LAB/stamps.go"
for arch in amd64 arm64; do
  GOOS=darwin GOARCH=$arch go build -mod=readonly -trimpath -buildvcs=false \
    -o "$LAB/hao-app-$arch" ./cmd/hao-app
  file "$LAB/hao-app-$arch"
  shasum -a 256 "$LAB/hao-app-$arch"
done
```

Expect x86_64 and arm64 Mach-O files. Compare `tests.local_hao_app_sha256.projection` in the evidence under identical tooling. Investigate differences in Go, SDK and modules. Local hashes do not authenticate the packaged .914 app.

## 3. Run only the isolated checks

Each of the export and projection passed 57 top-level Go tests, vet on nine packages, four license and 15 comparison tests. Native release-test passed three cases and encountered seven socket bind errors. The last command drives the original HTTP handler in memory. All ten cases passed there. Real networking remains untested.

```sh
go vet ./plan/dest ./plan/installplan ./disk/scratch ./disk/usb ./plan/assemble ./plan/target ./producers/cryptex/seal ./cmd/hao-app ./plan/sys
go test -count=1 ./plan/dest ./plan/installplan ./disk/scratch
go test -count=1 -run '^Test(ABigFileIsReadAgainOnlyWhenItChanged|ACrashedDittoCopiesAgainFromNothing|TheStickAndTheInstallNameThePrebuiltCryptexesAlike|TheInstallNamesTheKitsPrebuiltCryptexes|TheInstallCopiesThePrebuiltCryptexes|PrebuiltCryptexesThatDoNotMatchAreBuiltAgain|PrebuildRefusals|TechnicalDigestIsTheInputsOnly|PreWriteNeedsConsentToThisTransaction|ADryRunShowsThePlanAndTWithoutConsent|TheConsentScreenTakesTheOwnersNameForThisT|CheckStick.*)$' ./disk/usb ./plan/assemble ./plan/target ./producers/cryptex/seal
go test -count=1 -run '^Test(TheInstallationPlanIsMadeAndReconfirmed|TheConsentScreenShowsTheTransactionAndReadsTheName|TemporaryFilesGoInTheHaoFolder)$' ./cmd/hao-app
go test -count=1 -run '^Test(PlanSpace|OnDriveCountsThePrebuiltCryptexes)$' ./plan/sys
python3.14 -I -B -m unittest discover -s ci/tests -p test_licenses.py
python3.14 -I -B -m unittest discover -s release/tests -p test_installer_compare.py
python3.14 -I -B "$E2/tests/offline_http.py"
```

## 4. Verify rollback in a separate index

Reverse E2 first. Reversing the four-message R4.1 file in one operation leaves six source paths. Reverse each message from newest to oldest. This changes only a separate Git index.

```sh
(
  set -eu
  export GIT_INDEX_FILE="$LAB/rollback-index"
  git read-tree ea43e597eaa0cc6b300e3aac1e413889e11f2b60
  git apply --cached -R "$DELTA"
  test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
  mkdir "$LAB/messages"
  git mailsplit --keep-cr -o"$LAB/messages" "$R41"
  for n in 4 3 2 1; do git apply --cached -R "$LAB/messages/000$n"; done
  test "$(git write-tree)" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
)
```

On any mismatch keep evidence and restart from a fresh clone. Never use these steps for disk recovery. Preserve the existing boot path, independent backups and recovery media. Stock disk Recovery reinstalls Tahoe.

## 5. Verify the safety blocker separately

Run this in a subshell. It uses only an injected fake device runner. **Both cases currently fail.** Stop at source testing. Require zero unmount or detach requests after substitution or failed ownership checks and successful cleanup of an unchanged owned image.

```sh
(
python3.14 -I -B - "$E2" "$LAB/overlay.json" <<'PY'
from pathlib import Path
import json,sys
p = Path.cwd() / 'disk/scratch/ownership_test.go'
assert not p.exists()
src = Path(sys.argv[1]) / 'tests/ownership_test.go'
Path(sys.argv[2]).write_text(json.dumps({'Replace': {str(p): str(src)}}))
PY
go test -count=1 -overlay "$LAB/overlay.json" -run '^TestCloseRequiresLiveOwnership$' ./disk/scratch
)
```

## Historical failures

Run individually in the lab. Use a fresh kit output path each time.

```sh
go test -count=1 -v -run '^TestSignAsPythonDoes$' ./plan/make
HAO_KIT_PROOF="$LAB/kit-proof" go test -count=1 -v -run '^TestRealKitRecords$' ./plan/kit
python3.14 -I -B -m unittest discover -s release/tests -p test_release_cut.py -k region_ships_for_the_9_2 -v
```

On original HAO, export and projection the signature test reported 0 instead of 18,000 extra reserved bytes and a strict trust error. All three kit cases referenced the missing `release/kit.py`. The region test skips without a store. An empty synthetic `store/artifacts` reproduced an absent harvested file on all three trees. The historical populated store and matching catalog remain unverified.

## Space and inputs for a future image

The space fixture models a 75.21 GB host peak plus 3 GB margin and about 45 GB on media. The separate build-drive estimator uses image bytes plus 60 GB and another 55 GB for a cache rebuild. Measure actual inputs and reserve space for recovery copies. Run-13 used a 64 GB image and a 128 GiB virtual target. The reported 110 GB whole-disk floor is no guarantee for a new build.

Keep [HAO's MIT license](../../../LICENSE) and [third-party notices](../../../NOTICE.md). Obtain original OCLP under [BSD-4-Clause](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/410815b2efe6a3301652bc8b741b60dd5e09f387/LICENSE.txt) and matching PSP from the [pinned sources](STATUS.md). Check the release digests in the evidence. A bootable image still requires authorized originals, an audited runtime and input set, hardware plan enforcement, dynamic KC and shared-cache producers, cleanup fixes and independent recovery proof. No install or media writes are authorized here.
