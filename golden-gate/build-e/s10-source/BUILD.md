# MacBookPro9,1 S10 — build, verification and use

[Română](BUILD.ro.md) · [S10 status](STATUS.md) · [K1n source pins](BUILD-INPUTS.json) · [Script reproduction manifest](REPRODUCTION.json)

## Verify the published library

From the repository root, verify the archived binary before any appraisal. On macOS you can inspect its architecture, install name and signature without loading it.

```bash
cd golden-gate/build-e/s10-source/artifacts
shasum -a 256 -c SHA256SUMS.txt
file libGGKeplerFramebuffer-K1n.dylib
otool -D libGGKeplerFramebuffer-K1n.dylib
codesign --verify --strict libGGKeplerFramebuffer-K1n.dylib
```

[Binary and provenance](artifacts/INDEX.json) · [Installed S10 reference](INSTALLED-MANIFEST.json). K1n is the Kepler framebuffer library for this configuration. L6 and r5i are the matching runtime and identity. Third parties can verify the archive and review the sources without installing them. A hardware integration requires a matching MBP9,1 profile and target build, the verified L6/r5i environment, independently authorized local dependencies, scoped physical tests and a recoverable baseline.

## K1n source build contract

The historical build used the macOS 26.5 SDK, x86_64, minimum target macOS 15.0, `-O2` and blocks. It compiled `AirI16.mm` in Objective-C++17 with ARC, linked Foundation, Metal, Objective-C and C++, then ad hoc signed the dylib. [K1n hook](src/KeplerHAO.m) · [AIR-I16](src/AirI16.mm) · [MPS test source](src/gg_kepler_i16k.m). The exact pin list maps already published inputs and identifies the two unavailable S9 sources, `MenuGuard.m` and the K1m `KeplerHAO.m` used for the predecessor comparison. The archived K1n binary and build receipt establish provenance. Full identical recompilation remains pending.

From the repository root on macOS, compile the AIR-I16 translation unit in a new directory with SDK 26.5. This produces an intermediate object.

```bash
src="$PWD/golden-gate/build-e/s10-source/src"
sdk="$(xcrun --sdk macosx26.5 --show-sdk-path)"
out="$(mktemp -d)"
xcrun clang -x objective-c++ -arch x86_64 -isysroot "$sdk"   -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -std=c++17   -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations   -c "$src/AirI16.mm" -o "$out/airi16.o"
```

## Reproduce the historical scripts offline

Run with Python 3 and Bash from the repository root. This regenerates text in a new directory and checks its SHA-256 and shell syntax. Keep generated commands as archived records for the original target. The following steps execute the Python generators only.
```bash
repo="$PWD"
s8="$repo/golden-gate/build-e/s8-source/RECONSTRUIRE"
s9="$repo/golden-gate/build-e/s9-source"
s10="$repo/golden-gate/build-e/s10-source"
work="$(mktemp -d)"
mkdir -p "$work/GG-ISS070/S8" "$work/GG-S9/tranzactie" \
  "$work/GG-S10/tranzactie" "$work/generators/s9" "$work/generators/s10" "$work/s11"
cp "$s8/30-instalare-tinta/S8/GG-SNAPSHOT-S8.command" \
  "$s8/30-instalare-tinta/S8/GG-S8-Instalare.command" \
  "$s8/20-probe/S8/GG-S8-Dupa.command" "$work/GG-ISS070/S8/"
cp "$s9/generators/"*.py "$work/generators/s9/"
cp "$s10/generators/"*.py "$work/generators/s10/"
r5i=68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32
set -e
(cd "$work/GG-S9/tranzactie"
 python3 ../../generators/s9/mk9b.py "$r5i" 00000000-0000-0000-0000-000000000000
 python3 ../../generators/s9/mk_dupa9b.py "$r5i")
(cd "$work/GG-S10/tranzactie"
 python3 ../../generators/s10/mk10.py
 python3 ../../generators/s10/mk_dupa10.py)
(cd "$work/s11"
 python3 ../generators/s10/mk11.py
 python3 ../generators/s10/mk_dupa11.py)
python3 - "$work" "$s10/REPRODUCTION.json" <<'PY'
import hashlib
import json
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1])
expected = json.loads(Path(sys.argv[2]).read_text())
for name, digests in [
    ('GG-S9/tranzactie', expected['s9_inputs_regenerated']),
    ('GG-S10/tranzactie', expected['outputs_verified_against_original_members']['S10']),
    ('s11', expected['outputs_verified_against_original_members']['S11']),
]:
    for filename, digest in digests.items():
        path = root / name / filename
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise SystemExit(f'SHA-256 mismatch: {path}')
        subprocess.run(['bash', '-n', str(path)], check=True)
        print(f'PASS {path}')
PY
```

## Recovery

Record the current S10 snapshot, System/Data/Preboot state and file identities before testing. The archived rollback plan restores S9 content with K1m and keeps L6/r5i. The original K1m archive, a physical rollback receipt and an independent readback of `modelmanagerd` on Data are required to qualify the return path. Check which snapshot actually booted, loaded component hashes, the daemon state, and Finder and AirDrop before reporting recovery. [Evidence and limitations](CLAIM-EVIDENCE.json) · [Prior rollback reference](../s9-source/STATUS.md)
