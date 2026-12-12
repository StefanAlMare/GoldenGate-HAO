# MacBookPro9,1 S8 technical checkpoint

[Română](STATUS.ro.md) · [Active baselines](../../source-closure/ACTIVE-BASELINES.md) · [Hardware profile](MBP91/registry-current/GG-HW-PROFILE-APPLE-MacBookPro9%2C1-R1.md) · [Source contracts](RECONSTRUIRE/CONTRACTE.md)

The R8 readback records Apple MacBookPro9,1 (Ivy Bridge x86_64, Intel HD Graphics 4000 and GeForce GT 650M), snapshot `77A5E856`, macOS Golden 27.2.1 / 26B131, HAO runtime base `e0422273`, hao-patcher `eb2beab7`, OCLP `b36abba` and PSP 2.0.9. The source contracts also identify the required Intel donor, toolchain and local inputs.

The physical S8 r3 receipt on 11 December 2026 records **43 PASS / 1 FAIL / 0 NOT_VERIFIED**. The one logged failure is Finder menu issue GG-ISS-070. Weather passed for maps, precipitation and animated backgrounds. AirDrop receive on the MacBook passed with equal file SHA-256. AirDrop send was last physically confirmed in S6 and is open for repeat testing on S8 or a successor. Jetsam involving Find My and `modelmanagerd` remains under investigation.

The R8 registry records 72 issues, 68 historical recipe records and 51 counted recipe records. FAT-KEXT-MOUNT r1 and NTFS-DA-GUARD r3 are two distinct installed interventions in the same filesystem family. The total stays 51 in this published intake pending the reconciled registry.

## Files and verification

- [Scope and checksums for the S8 binaries](artifacts/INDEX.json) and [build provenance](artifacts/MANIFEST-BINARE.md). From `golden-gate/build-e/s8-source/artifacts`, run `shasum -a 256 -c SHA256SUMS.txt` to verify the seven files.
- [Recipe registry](MBP91/registry-current/GG-PATCH-REGISTRY-R1.json), [installed manifest](MBP91/registry-current/GG-MANIFEST-MBP91-R1.json) and [measured inventory](MBP91/evidence/GG-SNAPSHOT-S8/GG-S8-inventar-activ-masurat.txt).
- To reconstruct the L6 **source tree**, prepare the pinned source with `python3 tools/upstream/prepare.py hao-runtime-e0422273`, then run `bash golden-gate/build-e/s8-source/reface-arbore-L6-github.sh /tmp/gg-l6-source` from the repository root with a new destination. The replay verifies inputs and the expected source-tree digest. The archived [L6 binary build contract](RECONSTRUIRE/10-construire/libhao-L6/GG-L6-Construire.command) records the macOS build inputs and toolchain. Other archived commands may include probes or write operations. Review the [contracts](RECONSTRUIRE/CONTRACTE.md) and [rollback](RECONSTRUIRE/35-rollback/ROLLBACK.md) before any use on hardware.
- [Canonical aliases](SOURCE-ALIASES.json) point to byte-identical material already present in Git. [Intake record](PUBLICATION-INTAKE.json) identifies verified additions and privacy redactions. [Source closure](../../source-closure/README.md) tracks remaining prerequisites.

The seven archived binaries match the supplied checksums. Physical qualification applies to the recorded hardware and test scope. Apple payloads, the modified `symptomsd`, restricted SimpleBCM, personal EFI and raw diagnostics are withheld. End-to-end reproduction and S9 results remain open.
