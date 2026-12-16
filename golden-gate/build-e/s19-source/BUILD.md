# MBP9,1 S19 — build, verification and recovery

[Română](BUILD.ro.md) · [Status](STATUS.md) · [Sources by file and digest](INTAKE.json) · [Physical receipt extracts](EVIDENCE.json)

1. **L12 and L13.** Prepare the authorized L11 tree and match the S16 inputs before applying PATCH-33 to build L12. Starting at the qualified L12 tree, use PATCH-34 → 35 → 36 → 37 for L13. The [L12 producer](sources/01-libhao-L12-patch33/L12/GG-L12-Construire.command), [L13 producer](sources/02-libhao-L13-patch34-37/L13/GG-L13-Construire.command) and generators in the same directories expose the build and verification sequence. L13 passed ACFUNCS, W^X, MEMLAZY, names and code budget. The legacy DSC criterion failed. The revised [DSC2 witness](sources/02-libhao-L13-patch34-37/L13/GG-L13-DSC2.command) passed separately. PATCH-31, PATCH-32 and the L11 generator are recovered. Complete S15–S16 provenance remains open.
2. **K1q.** [MenuGuard r3, test and build](sources/03-K1q-garda-meniuri-r3/GG-K1q-Construire.command) use the previous K1o inputs and the compiler/SDK identified in the producer. Cross-check output prefix `288fa158`. The standalone K1q receipt is recovered and the K1o sources are indexed. Independent K1o binary reproduction remains open.
3. **r5k and Xcode.** The [identity build producer](sources/04-identitate-r5k-CF-IDENTITY-r3/GG-CFID-r5k-Construire.command) documents the r5j base and tests for CLI startup and late CoreFoundation load. Match `08257ea8` before using the binary. The [Xcode normalization probe](sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command) and [Locations probe](sources/07-xcode-normal/locations/GG-XCODE-Locations-Proba.command) describe separate observations. Verify native tools, an x86_64 compile/run, dependency resolution and SwiftPM output. The archived Data changes have separate revert records. The project still needs the complete r5j history and a local reproduction without the original host orchestration.
4. **AOT and integration.** Rebuild the v11 caches on the target using matched L13 and authorized build 26B131 inputs. Keep HAO authenticity and target checks enabled. The physical receipt enumerates 959 files and 963 valid program checks. Only the [classification tool](sources/06-unelte-AOT/gg-aot-clasificare.pl) and synthetic test are published. Use [original HAO](https://github.com/lythka/hao), [Apple developer downloads](https://developer.apple.com/download/all/) and the prior [S14 build contract](../s14-source/BUILD.md) for historical dependencies. The S19 composition belongs in the next Installer contract. Install, HAO Update, manual macOS Upgrade, native OTA and Repair still need their own qualification.
5. **Recovery.** The reported targets are S19 → S18 → S17 → S16. Match the destination and actual locally generated rollback receipt before executing any authorized recovery. Snapshot lineage alone does not restore Xcode changes on Data. The operational exports bind machine snapshots, local reports and approval values. They are held pending a public generator contract with valid local inputs, and no new physical rollback was executed here.

The source extracts preserve the checks and expected digests. The public copies may reference synthetic host paths and require matching local inputs. Do not substitute redacted reports for original input hashes. HAO W^X/AOT and identity foundations are credited to lythka / HAO and KGP / HAO-X299. The patches, witnesses and transactional work are Golden Gate contributions.

The [S19 acceptance generator](sources/05-tranzactii-S17-S18-S19/S19/dupa/mkdupa19.py) reproduced the original script byte for byte from the verified S18 input. The output passed shell syntax checking. The S17 and S18 acceptance generators are also included. Their full replay requires the matching S16 inputs and local build reports.

## Replay the audit

From the S19 dossier, run `bash sources/06-unelte-AOT/check-exit-status.sh`. It applies the [exit-status patch](sources/06-unelte-AOT/test-r3-exit-status.patch) in a temporary directory, changes the ORFAN label in a copy and checks all four exit codes. Compile each `sim-cfid-r3-*.c` witness separately with `cc` into a temporary directory. Run the dlopen witness once and the startup witness both without arguments and with `exports`.

For r5j, run from `sources/04-identitate-r5k-CF-IDENTITY-r3/src`:
```sh
work=$(mktemp -d)
patch -s -R -o "$work/r5j.c" native_bundle_identity-r5k.gg.c < r5j-la-r5k.diff
printf '%s  %s\n' fbf5cf87e33f3d54121ccedee3d99b1552ae377ee4d2b5dbeae5dba0d21f9ae6 "$work/r5j.c" | shasum -a 256 -c -
patch -s -o "$work/r5k.c" "$work/r5j.c" < r5j-la-r5k.diff
cmp native_bundle_identity-r5k.gg.c "$work/r5k.c"
```

The 15,257-byte r5j source is reproducible. Its history and binary replay remain open. For L11 apply 31 → 32 over L10 `c29c81e2`. For L12, `mk-L12.py` reproduced the original producer byte for byte from the verified local `GG-L11-AOT.command` and `burst.pl` inputs. [S16 sources](sources/continuity-s16) · [Digests and K1q receipt](EVIDENCE.json).

## Which inputs can regenerate the scripts?

The [S14 intake](../s14-source/INTAKE.json) records three identities for the L10 producer. The [L11 generator](sources/continuity-s16/libhao/L11/mk-L11.py) expects the original `793c1381…` as `L10.command`. The public redacted copy starts with `efe53c7b…` and fails the input check. Keep that check intact.

With authorized access to the original, verify its full SHA-256 against the intake. In an isolated working copy of the L11 directory, place the verified input beside `mo.pl`, `mem.swift`, `burst.pl` and `steps_new.sh`. Run `python3 -B mk-L11.py .` to generate the script only. The in-memory replay produced 74,013 bytes with SHA-256 `d7e147f5cac522859abb2ac11b7d497f2ca9922a96075b1b1b5708006e29ab70`. Comparison with the historical output remains open. The script was never run in this check.

The next input for `mk-L12.py` is the separate `GG-L11-AOT.command` (`19c5b16b…`). The L13 and DSC2 generators require original L12 (`f1facb68…`) and L13 (`3f08642f…`) respectively. Check the original and public digests separately in [INTAKE.json](INTAKE.json). The [earlier replay](EVIDENCE.json) used restricted inputs. Public reproduction of the complete chain remains open.
