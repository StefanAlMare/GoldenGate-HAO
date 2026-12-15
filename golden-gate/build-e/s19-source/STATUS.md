# MBP9,1 — S19

[Română](STATUS.ro.md) · [Build, verification and recovery](BUILD.md) · [Register and evidence](EVIDENCE.json) · [Source and digest index](INTAKE.json)

**Golden 26B131 · S19 installed and accepted within the 52/0/0 matrix.** Xcode normalization was a later operation on Data. Its two receipts have their own scope.

| Checkpoint | Qualified delta | PASS / FAIL / unverified |
|---|---|---|
| S17 | L12 (PATCH-33), 958 regenerated AOT caches | 38 / 0 / 0 |
| S18 | L13 (PATCH-34–37), K1q / MenuGuard r3, 959 AOT v11 caches | 44 / 0 / 0 |
| S19 | r5k / CF-IDENTITY r3; L13, K1q and AOT unchanged from S18 | 52 / 0 / 0 |
| Xcode on Data | Original Xcode application and its own Swift Build service restored to the normal path; command-line selection verified separately | NORMAL 18 / 0, Locations 22 / 0 |

CLI `swiftc` found its Xcode libraries, x86_64 linking completed, `xcodebuild -resolvePackageDependencies` returned 0, and SwiftPM's `swift build --arch x86_64` produced a runnable program. The old launcher and Intel service were archived. The Settings app's selector still fails the signature check (ISS-083); the recorded 22/0 covers command-line selection and tools.

**Open issues.** ISS-053 (Find My) remained active: S17 recorded 11 terminations at mean 20.1 MB, S18 recorded 31 at 15.6 MB, S19 recorded seven at 15.6 MB. The windows differ; those counts do not measure a rate improvement. ISS-070 remains under observation despite no menu-guard interventions in the S19 window. ISS-072 concerns coupling between the existing boot environment and kernel collection. ISS-076/077 concern delayed calls. ISS-078 has no confirmation of the iCloud Messages queue. ISS-083 is an open client-signature compatibility issue. USDZ placement (ISS-055) remains deferred. No promotion of PATCH-30 or unresolved candidates follows from the matrix.

The producer's current register reports 60 active entries, four candidates and 84 issues. Two Xcode workarounds were superseded; normalization and global tool selection are configuration operations outside that active count. The public projection records the observed delta only. The older manifest and Installer contract v0.4 are historical inputs; the S19 contract update remains open.
