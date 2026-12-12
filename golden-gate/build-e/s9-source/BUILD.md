# MacBookPro9,1 S9 script reproduction

[Română](BUILD.ro.md) · [S9 evidence](STATUS.md) · [S8 build and artifact verification](../s8-source/STATUS.md#files-and-verification)

Run from the root of a Git checkout with Python 3 and Bash. The commands generate three script files in a temporary directory, parse their shell syntax and print their SHA-256. The UUID argument satisfies the historical parser and is unused. Compare the output with [REPRODUCTION.json](REPRODUCTION.json). This verifies generated text. The generated scripts are archived transaction references for the recorded target and require separate authorization before any execution on hardware.

```bash
repo="$PWD"
s8="$repo/golden-gate/build-e/s8-source/RECONSTRUIRE"
s9="$repo/golden-gate/build-e/s9-source"
work="$(mktemp -d)"
mkdir -p "$work/GG-ISS070/S8" "$work/source/generators" "$work/out"
cp "$s8/30-instalare-tinta/S8/GG-SNAPSHOT-S8.command" \
   "$s8/30-instalare-tinta/S8/GG-S8-Instalare.command" \
   "$s8/20-probe/S8/GG-S8-Dupa.command" "$work/GG-ISS070/S8/"
cp "$s9/generators/mk9b.py" "$s9/generators/mk_dupa9b.py" "$work/source/generators/"
cd "$work/out"
r5i=68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32
python3 ../source/generators/mk9b.py "$r5i" 00000000-0000-0000-0000-000000000000
python3 ../source/generators/mk_dupa9b.py "$r5i"
for script in ./*.command; do bash -n "$script" || exit; done
shasum -a 256 ./*.command
```

K1m rebuilds byte for byte with the [shared tutorial](../s10-source/BUILD.md). Historical MenuGuard isolation passed 5/5 with 3/3 expected hangs in the control. Missing original test inputs, r5i provenance and physical rollback are tracked in the [S9 status](STATUS.md).

[K1m/r5i artifacts](artifacts/SHA256SUMS.txt) · [r5i source](src/native_bundle_identity-r5i.gg.c) · [MenuGuard witness](src/menutest.m) · [Info.plist](src/Info.plist).

## Build the recovered r5h and r5i identity producers

From the repository root, first prepare `python3 tools/upstream/prepare.py identity-base`, then run `bash golden-gate/build-e/s9-source/build-identity.sh` with Xcode/Command Line Tools, macOS SDK, Git, Python 3 and Bash. The tool checks all source hashes, applies the original MODA patch to the selected base, compiles for x86_64, ad hoc signs and verifies both libraries in a new temporary directory. Set `SDKROOT` and `IDENTITY_CLANG` to an authorized original toolchain when available. Compare the output hashes with the [receipt](evidence/IDENTITY-BUILD.json).

The source delta independently regenerated the exact r5i translation unit. The original S9 receipt reports reproducing r5h and producing the installed r5i. The comparative SDK 26.5 build signed and verified both libraries with different SHA-256 values. The installed artifacts record SDK 27.2 and linker 27106.1. The [Apple distribution and build evidence](../../../tools/upstream/README.md#apple-sdk-272-and-identity) document the official toolchain and the remaining project-owned wrapper question.

The [recovered original invocation](../../source-closure/recovery-20261212/EVIDENCE.json) records the compile flags, link order, ad hoc signing step and two compiler selection branches. The original PASS receipt leaves the actual compiler branch and wrapper fingerprint unresolved.
