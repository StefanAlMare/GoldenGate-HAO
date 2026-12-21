# Golden Gate patch registry

[Installer E2 · Virtual USB to desktop](../installer/e2-source/STATUS.md) · [Build, test and recover](../installer/e2-source/BUILD.md) · [Timeline](../installer/CHRONOLOGY.md) · [Evidence](../installer/e2-source/EVIDENCE.json)

Apply the incremental E2 patch once on the verified R4.1 tree. The 168 private commits are provenance only. No active platform patch was added.

[MacBookPro9,1 · S26 · investigation complete](../build-e/s26-source/README.md) · [Full history](../build-e/s26-source/HISTORY.md) · [69 patches](../build-e/s26-source/PATCHES.md) · [Build and verify](../build-e/s26-source/BUILD.md) · [Evidence](../build-e/s26-source/EVIDENCE.json)

S26 has 55 HAO interventions, 11 in Cryptex and 3 on Data. Metal guards G5 and G6 serve different consumers.

**History through S24**

[MBP9,1 S24 · internal SATA](../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../build-e/s23-source/BUILD.md)

[S24 registry](../build-e/s23-source/REGISTRY.json) maps 69 records to 68 distinct paths. G5 and G6 serve separate roles. Both candidates remain inactive.

[S19 · history](../build-e/s19-source/STATUS.md) · [Core2 R11](../core2/r11-source/STATUS.md) · [Installer R4.1-D/R3](../installer/r4.1-d-vm/STATUS.md)

[Română](PATCHES.ro.md) · [JSON](PATCHES.json) · [Issues](../governance/ISSUES.md)

**9 December 2026 — R6E.** 47 MBP9,1/common logical families; local inventory reports 24 counted interventions. Not a deployment manifest.

[R6E checkpoint](../build-e/CHECKPOINT-20261209-R6E.md) · [R6E sources](../build-e/r6e-source/README.md) · [Separate Core 2 source register](../core2/SOURCE-STATUS.md)

| Family | Status | Related issues | Material |
|---|---|---|---|
| Typed xcrun entry (`GG-PATCH-CORE-XCRUN-001`) | Reported active | GG-ISSUE-35, GG-ISSUE-36, GG-ISSUE-35A | [Source](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| Typed dyld version provider (`GG-PATCH-CORE-DYLD-001`) | Reported active | GG-ISSUE-35, GG-ISSUE-20 | [Source](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| Metal descriptor ABI and demand activation (`GG-PATCH-GFX-ABI-001`) | Reported active | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16, GG-ISSUE-16B | [Source](../build-e/r6e-source/README.md) |
| Narrow IconServices Boolean ABI (`GG-PATCH-UI-BOOL-001`) | Reconciliation required | GG-ISSUE-07A | [Register](../governance/ISSUES.md) |
| Metal Binary Archive compatibility (`GG-PATCH-GFX-ARCHIVE-001`) | Reported active | GG-ISSUE-16A, GG-ISSUE-16, GG-ISSUE-12, GG-ISSUE-16B, GG-ISSUE-44 | [Source](../build-e/r6e-source/README.md) |
| Ivy Bridge framebuffer lowering (`GG-PATCH-GPU-IVY-FB-001`) | Reported active | GG-ISSUE-14, GG-ISSUE-16B, GG-ISSUE-07 | [Source](../build-e/r3-source/export/R3-active/05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/) |
| Kepler framebuffer and Intel/Kepler initialization order (`GG-PATCH-GPU-KEPLER-FB-001`) | Reported active | GG-ISSUE-14A, GG-ISSUE-07, GG-ISSUE-23A, GG-ISSUE-33A, GG-ISSUE-16B, GG-ISSUE-17, GG-ISSUE-18, GG-ISSUE-27A | [Source](../build-e/r6e-source/README.md) |
| Linker self-exec compatibility (`GG-PATCH-CORE-REEXEC-001`) | Reported active | GG-ISSUE-35, GG-ISSUE-35A, GG-ISSUE-36, GG-ISSUE-43, GG-ISSUE-43A | [Source](../build-e/r3-source/export/R3-active/00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch) |
| SwiftUI interface/thunk coherence (`GG-PATCH-SWIFT-INTERFACE-001`) | Reported active | GG-ISSUE-20, GG-ISSUE-25, GG-ISSUE-24 | [Source](../build-e/r3-source/export/R3-active/02-swift-if/units/) |
| WeatherKit stackpack contract (`GG-PATCH-SWIFT-STACKPACK-001`) | Reported active | GG-ISSUE-20, GG-ISSUE-22, GG-ISSUE-22A, GG-ISSUE-26 | [Source](../build-e/r3-source/export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) |
| Foundation Calendar/DateComponents ABI (`GG-PATCH-SWIFT-CALENDAR-001`) | Reconciliation required | GG-ISSUE-29, GG-ISSUE-30 | [Source](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| SkyLight button ABI (`GG-PATCH-UI-INPUT-001`) | Reconciliation required | GG-ISSUE-09, GG-ISSUE-10 | [Source](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| SkyLight modifier ABI (`GG-PATCH-UI-INPUT-002`) | Reconciliation required | GG-ISSUE-13 | [Source](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| CoreWiFi compatibility candidate (`GG-PATCH-NET-COREWIFI-001`) | Reconciliation required | GG-ISSUE-31, GG-ISSUE-32 | [Register](../governance/ISSUES.md) |
| Legacy ColorRamps texture adaptation (`GG-PATCH-GFX-COLORRAMPS-001`) | Reported active | GG-ISSUE-27, GG-ISSUE-27A | [Source](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| AIR / mini-map shader experiment (`GG-PATCH-GFX-AIR-MINIMAP-001`) | Historical reference | GG-ISSUE-15, GG-ISSUE-28 | [Register](../governance/ISSUES.md) |
| Legacy ASTC texture adaptation (`GG-PATCH-GFX-ASTC-001`) | Reported active | GG-ISSUE-28, GG-ISSUE-27, GG-ISSUE-27A | [Source](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| MenuBarAgent FN overlay interface contracts (`GG-PATCH-SWIFT-OSD-001`) | Private candidate | GG-ISSUE-25A | [Register](../governance/ISSUES.md) |
| Xcode interface coverage candidate (`GG-PATCH-SWIFT-XCODE-001`) | Private candidate | GG-ISSUE-36A, GG-ISSUE-20 | [Register](../governance/ISSUES.md) |
| Routed executable identity research (`GG-PATCH-CORE-EXECIDENT-001`) | Research | GG-ISSUE-36B, GG-ISSUE-36A | [Register](../governance/ISSUES.md) |
| Dock process-equality Boolean ABI (`GG-PATCH-UI-CPS-001`) | Reported active | GG-ISSUE-11, GG-ISSUE-20 | [Source](../build-e/r4-source/README.md) |
| Generated native signature ordering (`GG-PATCH-CORE-AGGSPI-001`) | Reported active | GG-ISSUE-46, GG-ISSUE-20, GG-ISSUE-43, GG-ISSUE-46A | [Source](../build-e/r3-source/export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) |
| Compositor display-contract research (`GG-PATCH-GFX-WSG-001`) | Reported active | GG-ISSUE-45, GG-ISSUE-03, GG-ISSUE-16B, GG-ISSUE-45A, GG-ISSUE-45B | [Source](../build-e/r4-source/README.md) |
| Consistent optional data-import resolution (`GG-PATCH-CORE-UNRESOLVED-DATA-001`) | Reported active | GG-ISSUE-22B, GG-ISSUE-47 | [Source](../build-e/r3-source/export/R3-active/00-hao-core/series/04-UNRESOLVED-DATA-r1.patch) |
| CLT Python architecture preference compatibility (`GG-PATCH-CORE-SPAWN-ARMPREF-001`) | Reported active | GG-ISSUE-35B, GG-ISSUE-35C, GG-ISSUE-43A | [Source](../build-e/r3-source/export/R3-active/00-hao-core/series/05-SPAWN-ARMPREF-r1.patch) |
| FAT/exFAT kernel-driver route candidate (`GG-PATCH-FS-FAT-001`) | Reported active | GG-ISSUE-34, GG-ISSUE-34A | [Source](../build-e/r4-source/README.md) |
| NTFS / FSKit compatibility research (`GG-PATCH-FS-NTFS-001`) | Research | GG-ISSUE-34, GG-ISSUE-39A | [Register](../governance/ISSUES.md) |
| GPU buffer coherence (`GG-PATCH-GFX-BUFCOH-001`) | Reported active | GG-ISSUE-17, GG-ISSUE-16B, GG-ISSUE-18 | [Source](../build-e/r4-source/README.md) |
| Texture descriptor compatibility (`GG-PATCH-GFX-TEXGUARD-001`) | Reported active | GG-ISSUE-27A, GG-ISSUE-16C | [Source](../build-e/r4-source/README.md) |
| Control and icon orientation (`GG-PATCH-UI-RTL-001`) | Reported active | GG-ISSUE-24, GG-ISSUE-25A | [Source](../build-e/r4-source/README.md) |
| NTFS boot-time integration (`GG-PATCH-FS-NTFS-FUSE-001`) | Reported active | GG-ISSUE-34B, GG-ISSUE-34C | [Source](../build-e/r6e-source/README.md) |
| Depth/stencil compatibility (`GG-PATCH-GFX-DSGUARD-001`) | Reported active | GG-ISSUE-27A | [Source](../build-e/r6e-source/README.md) |
| Generic Swift native-result ABI (`GG-PATCH-SWIFT-GENRES-001`) | Reported active | GG-ISSUE-46A, GG-ISSUE-46B | [Source](../build-e/r6e-source/README.md) |
| CPU/graphics guard (`GG-PATCH-GFX-CPUGUARD-001`) | Reported active | GG-ISSUE-27A, GG-ISSUE-16 | [Source](../build-e/r6e-source/README.md) |
| OpenGL lifecycle guard (`GG-PATCH-GFX-GLPIN-001`) | Reported active | GG-ISSUE-45A, GG-ISSUE-45C | [Source](../build-e/r6e-source/README.md) |
| Native Metal admission and exports (`GG-PATCH-GFX-NATIVEADMIT-001`) | Reported active | GG-ISSUE-02A, GG-ISSUE-16C, GG-ISSUE-45E | [Source](../build-e/r6e-source/README.md) |
| Native Objective-C compatibility gap (`GG-PATCH-CORE-OBJC-GAP-001`) | Reported active | GG-ISSUE-48 | [Source](../build-e/r6e-source/README.md) |
| Application launch slice and icon projection (`GG-PATCH-UI-LSSLICE-001`) | Reported active | GG-ISSUE-36C, GG-ISSUE-36 | [Source](../build-e/r6e-source/README.md) |
| Nested Swift error result ABI (`GG-PATCH-SWIFT-ERRBOX-001`) | Research | GG-ISSUE-46A, GG-ISSUE-46B | [Source](../build-e/r6e-source/README.md) |
| Classic lazy binder diagnostic (`GG-PATCH-CORE-STUB-BINDER-001`) | Research | GG-ISSUE-35C | [Source](../build-e/r6e-source/README.md) |
| C++ vector/string ABI (`GG-PATCH-USD-CXXSTR-VEC-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |
| C++ RTTI compatibility (`GG-PATCH-USD-CXX-TYPEINFO-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |
| OpenUSD coherent guest domain (`GG-PATCH-USD-USD-GUEST-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |
| Swift metadata initialization state (`GG-PATCH-USD-SWIFT-LAYOUT-STATE-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |
| Objective-C class data mask (`GG-PATCH-USD-OBJC-DATA-MASK-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |
| Guest image notification (`GG-PATCH-USD-DYLD-IMAGE-NOTIFY-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |
| Objective-C batch preparation (`GG-PATCH-USD-OBJC-BATCH-PREPARE-001`) | Research | GG-ISSUE-47 | [Source](../build-e/r6e-source/README.md) |

Revision details, limits and evidence remain in JSON. USDZ/AirDrop/S2 candidates are not physically accepted repairs. Core 2 has its own register and scoped recipe applicability.

## 10 December — reported S3/K1g delta

Local register 62 recipes / 48 counted active; L1 06–21 and K1g installed as reported. Canonical family table above remains R6E until exact source/inventory reconciliation; no automatic activation. [Checkpoint](../build-e/CHECKPOINT-20261210-S3-K1g.md).

**A1 17:55 EET:** K1g installed, not accepted; TEXVIEW 6/0 and ramp OK reported, dynamic Weather background missing. `GG-LEGACY-METAL-AIR-AMPLIFICATION` is a compiler-path candidate, not built or admitted. S3 acceptance unchanged. Seven manifests verified; R1 source lineage intake still open. [Checkpoint](../build-e/CHECKPOINT-20261210-S3-K1g.md).

## Later R2 inventory — 10 December 20:45 (reconciled 11 December)

65 reported local issues, 64 recipe records, 49 counted active records; earlier 62/62/48 is the dated 17:55 inventory. The later R2 [registry](../build-e/s4-source/evidence/registry/GG-PATCH-REGISTRY-R1.json) and [active baseline index](../source-closure/ACTIVE-BASELINES.md) carry the inventory, not 49 independently qualified patches. The owner later confirmed Weather and outgoing AirDrop; receiving and exact installed source delta remain open. No automatic activation.

[R6H status and C2-L6/K1k sources](../core2/r6h-source/BUILD.md)
