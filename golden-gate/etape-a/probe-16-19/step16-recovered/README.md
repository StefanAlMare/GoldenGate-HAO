# Historical MBP9,1 step 16 observer source

[Română](README.ro.md) · [Intake and digests](../../../source-closure/recovery-20261211-tahoe-files/INTAKE.json)

Recovered from the owner's historical Tahoe archive. Eight original text/source members were read in full, checked against ZIP CRC and SHA-256, then represented here. The C observer and unmodified text are exact; target UUIDs and the personal launchd namespace in historical scripts are anonymized. Those scripts are stored as non-executable `.txt` source records. Step 16 included a historical EFI boot-argument change and a rollback; **do not run or reactivate those scripts**. No EFI write, current recipe or new physical qualification is authorized.

## Build the standalone observer in scratch (proposed source build)

On a Mac with a compatible macOS SDK, Git checkout and Xcode or Command Line Tools installed, from the repository root:

```sh
set -e
scratch="$(mktemp -d)"
xcrun --sdk macosx clang -arch x86_64 -O2 -Wall -Wextra \
  golden-gate/etape-a/probe-16-19/step16-recovered/src/hao-observer.c \
  -o "$scratch/hao-observer"
file "$scratch/hao-observer"
shasum -a 256 "$scratch/hao-observer"
```

This is a candidate compile command, not the recovered original invocation. The expected historical binary SHA-256 is `514c61c77d7dc1c57331f62d020b963ed4d0f71044f86b09118fa96aafb9155c`. Do not claim a bit-identical rebuild unless it matches. The old installer explicitly required that digest; a different local binary is not accepted. No original binary or Apple tools are redistributed. Do not copy the candidate onto a target or invoke the historical installer. Current deployment remains governed by GG-ARCH-2.3.
