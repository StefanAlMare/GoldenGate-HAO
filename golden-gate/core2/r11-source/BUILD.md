# Core2 R11 — build, verification and recovery

[Română](BUILD.ro.md) · [Status](STATUS.md) · [Sources and digests](INTAKE.json) · [Evidence](EVIDENCE.json)

1. Start with the [R348 Penryn foundation and bundle contract](../r10-source/BUILD.md). Build in a scratch directory with the Penryn ISA. Retain the HAO MIT license and upstream notices. The R8 delta is PATCH-064 over source identity `aae5c19d`, with expected libhao prefix `e52e2f03`. R9 adds PATCH-066, 067, 068 and 069 in that order. Its installed prefix is `3e577cbd`. The complete public base-to-binary replay and candidate acceptance are open.
2. The K1za source preserves the [texture synchronization change](sources/src/CpuGuard-z.m) and [K1za loader](sources/src/KeplerHAO-za.m) from the R8 kit. The expected K1za output prefix is `c5df4ad6`. The acceptance witness is the dynamic Weather map on GTX 780 Ti. A complete independently replayed K1za build remains open.
3. Build [gg-ntfsd r5](sources/ntfs/gg-ntfsd.c) with the pinned recipe in [CONSTRUIRE.txt](sources/ntfs/CONSTRUIRE.txt). That receipt uses clang and ld64.lld 18, macOS SDK 15.4 and an x86_64 target at macOS 12.0. The expected 30,944-byte output begins with digest `69a25830`. The original macFUSE and ntfs-3g remain external. Use the existing [R10 dependency and recovery contract](../r10-source/BUILD.md). Preserve volume consistency checks. Verify read/write separately from safe unmount at shutdown.
4. For recovery, use the authorized R8 identity and verified rollback originals. R8 with the previous USB map is the booted reference. R9 has a reported reinstall receipt and remains pending post-boot readback. Independent R2 recovery, complete R8/R9 rebuild, and portable Install/Update/Repair qualification are open. Keep the candidate build and payload digests separate from the reference.

MacPorts, Apple tools, OCLP, PSP and firmware are obtained through their upstream or authorized local inputs under the R10 contract. Golden Gate sources in this increment supplement that foundation.

The [ordered PATCH-064/066–069 source files](sources/hao) retain their code. Their intake records the original archive hashes and the published hashes after removal of private session references.

## Verified replay of the source tree

The public procedure below starts from pinned HAO and the R10 bundle. For an independent check with an authorized `hao-aae5c19d-runtime-swift.tar`, verify the archive digest in the evidence, stage its extracted tree in a separate Git directory and apply the series with `git apply --cached`. After the first patch, `git write-tree` should match R8. After all five it should match R9. The producer uses the Penryn profile and SDK 26.5 with ISA checks. For K1za verify the Managed-texture synchronization and the Weather-map witness. Qualify integration and independent rollback in an authorized copy, with target and digest confirmation, before promoting a candidate. [Evidence](EVIDENCE.json) · [R434 issue cards](R434-ISSUE-CARDS.json).

### Public inputs for R8 and R9

The [R10 Penryn bundle](../r10-source/sources/upstream-r1/surse/hao-63b057bd-c2u-penryn.bundle) contains commit `aae5c19d`. Its prerequisite is [HAO 63b057bd](https://github.com/lythka/hao/tree/63b057bdd84307c0dba9582d0945977cafe4d1f2). Use only the first entry in [BUNDLES.json](../r10-source/BUNDLES.json). The kit takes only `runtime` and `cryptex/swift` from that commit. Using the full repository changes the tree identity.

Run from `golden-gate/core2/r11-source` in Bash with Git, Python 3 and shasum. Set `GG_WORK` to an absolute path on approved scratch storage. The commands create an isolated HAO object database and index there. They fetch upstream during preparation and leave the working installation untouched. Existing authorized archives remain a separate recovery route.

```bash
(
  set -euo pipefail
  : "${GG_WORK:?Set GG_WORK to an authorized absolute scratch directory}"
  [[ "$GG_WORK" = /* && -d "$GG_WORK" ]]
  export TMPDIR="$GG_WORK"
  src="$PWD"
  bundle="$src/../r10-source/sources/upstream-r1/surse/hao-63b057bd-c2u-penryn.bundle"
  printf '%s  %s\n' 51200b02ef8a102b7cc585ce47c29c0bfda4a6c5d5522f7038171d0723fddcf3 "$bundle" | shasum -a 256 -c -
  python3 -B - <<'PY'
import hashlib, json, pathlib
entries = json.loads(pathlib.Path("INTAKE.json").read_text(encoding="utf-8"))["sources"]
files = {e["path"]: e["public_sha256"] for e in entries if e["path"].startswith("sources/hao/")}
paths = sorted(pathlib.Path("sources/hao").glob("*.patch"))
if len(paths) != 5 or set(map(str, paths)) != set(files):
    raise SystemExit("Unexpected patch set")
for path in paths:
    if hashlib.sha256(path.read_bytes()).hexdigest() != files[str(path)]:
        raise SystemExit(str(path))
PY
  repo=$(mktemp -d "$GG_WORK/penryn.XXXXXXXX")
  printf '%s\n' "$repo"
  git init --bare --object-format=sha1 "$repo"
  cd "$repo"
  upstream=63b057bdd84307c0dba9582d0945977cafe4d1f2
  tip=aae5c19d2109e606311991bfcd621abcdf1a119d
  git fetch --no-tags https://github.com/lythka/hao.git "$upstream:refs/heads/input"
  git bundle verify "$bundle"
  git bundle unbundle "$bundle"
  test "$(git rev-parse "$tip^{tree}")" = 6ada63a55f5d0c4b4e0a27f5fa09958133ae838c
  git ls-tree -r -z "$tip" -- runtime cryptex/swift | git update-index -z --index-info
  test "$(git write-tree)" = ac10c2946944704ae8a85b6d9147800533523fac
  set -- "$src"/sources/hao/*.patch
  test "$#" -eq 5
  git apply --cached "$1"
  test "$(git write-tree)" = 1a8149c3794f5d2a4370df0ad0bc7c4c5b338dc0
  shift
  for patch in "$@"
  do
    git apply --cached "$patch"
  done
  test "$(git write-tree)" = 0594f57cac35e6a1eb06d8fdab6896bf53c703df
  printf '%s\n' 'R8 + R9 source trees PASS'
)
```

The [source evidence](EVIDENCE.json) records the intermediate tree after each patch. Independent reconstruction in memory matched the earlier archive-based R8 and R9 trees, including executable modes. The shell sequence above describes the equivalent Git procedure. If a check fails, keep the scratch path for diagnosis and stop before building. Binary reproduction, K1za qualification, R9 post-boot acceptance and independent rollback remain open.
