# Golden Gate patch registry

[Română](PATCHES.ro.md) · [JSON inventory](PATCHES.json) · [Issues](../governance/ISSUES.md)

**8 December 2026 — R4.** 33 logical families; the local executor reports 19 active interventions. Not a deployment manifest or a count of project-owned patches.

R3 sources are retained and the R4 delta is published separately. Third-party dependencies remain distinct from project code. Private candidates are not installed.

[Physical checkpoint](../build-e/CHECKPOINT-20261208-R4.md) · [R4 sources](../build-e/r4-source/README.md) · [R3 sources](../build-e/r3-source/README.md)

| Family | Status | Related issues | Source / evidence |
|---|---|---|---|
| Typed xcrun entry (`GG-PATCH-CORE-XCRUN-001`) | Reported active | GG-ISSUE-35, GG-ISSUE-36, GG-ISSUE-35A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| Typed dyld version provider (`GG-PATCH-CORE-DYLD-001`) | Reported active | GG-ISSUE-35, GG-ISSUE-20 | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| Metal descriptor ABI and demand activation (`GG-PATCH-GFX-ABI-001`) | Reported active | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16, GG-ISSUE-16B | [Material](../build-e/r4-source/README.md) |
| Narrow IconServices Boolean ABI (`GG-PATCH-UI-BOOL-001`) | Reconciliation required | GG-ISSUE-07A | [Register](../governance/ISSUES.md) |
| Legacy Binary Archive guard g2 (`GG-PATCH-GFX-ARCHIVE-001`) | Reported active | GG-ISSUE-16A, GG-ISSUE-16, GG-ISSUE-12, GG-ISSUE-16B, GG-ISSUE-44 | [Material](../build-e/r3-source/export/R3-active/01-libhao_identity/archive-guard-r3/) |
| Ivy Bridge framebuffer lowering (`GG-PATCH-GPU-IVY-FB-001`) | Reported active | GG-ISSUE-14, GG-ISSUE-16B, GG-ISSUE-07 | [Material](../build-e/r3-source/export/R3-active/05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/) |
| Kepler framebuffer and Intel/Kepler initialization order (`GG-PATCH-GPU-KEPLER-FB-001`) | Reported active | GG-ISSUE-14A, GG-ISSUE-07, GG-ISSUE-23A, GG-ISSUE-33A, GG-ISSUE-16B, GG-ISSUE-17, GG-ISSUE-18, GG-ISSUE-27A | [Material](../build-e/r4-source/README.md) |
| Linker self-exec compatibility (`GG-PATCH-CORE-REEXEC-001`) | Reported active | GG-ISSUE-35, GG-ISSUE-35A, GG-ISSUE-36, GG-ISSUE-43, GG-ISSUE-43A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch) |
| SwiftUI interface/thunk coherence (`GG-PATCH-SWIFT-INTERFACE-001`) | Reported active | GG-ISSUE-20, GG-ISSUE-25, GG-ISSUE-24 | [Material](../build-e/r3-source/export/R3-active/02-swift-if/units/) |
| WeatherKit stackpack contract (`GG-PATCH-SWIFT-STACKPACK-001`) | Reported active | GG-ISSUE-20, GG-ISSUE-22, GG-ISSUE-22A, GG-ISSUE-26 | [Material](../build-e/r3-source/export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) |
| Foundation Calendar/DateComponents ABI (`GG-PATCH-SWIFT-CALENDAR-001`) | Reconciliation required | GG-ISSUE-29, GG-ISSUE-30 | [Material](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| SkyLight button ABI (`GG-PATCH-UI-INPUT-001`) | Reconciliation required | GG-ISSUE-09, GG-ISSUE-10 | [Material](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| SkyLight modifier ABI (`GG-PATCH-UI-INPUT-002`) | Reconciliation required | GG-ISSUE-13 | [Material](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| CoreWiFi compatibility candidate (`GG-PATCH-NET-COREWIFI-001`) | Reconciliation required | GG-ISSUE-31, GG-ISSUE-32 | [Register](../governance/ISSUES.md) |
| Legacy ColorRamps texture adaptation (`GG-PATCH-GFX-COLORRAMPS-001`) | Reported active | GG-ISSUE-27, GG-ISSUE-27A | [Material](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| AIR / mini-map shader experiment (`GG-PATCH-GFX-AIR-MINIMAP-001`) | Historical reference | GG-ISSUE-15, GG-ISSUE-28 | [Register](../governance/ISSUES.md) |
| Legacy ASTC texture adaptation (`GG-PATCH-GFX-ASTC-001`) | Reported active | GG-ISSUE-28, GG-ISSUE-27, GG-ISSUE-27A | [Material](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| MenuBarAgent FN overlay interface contracts (`GG-PATCH-SWIFT-OSD-001`) | Private candidate | GG-ISSUE-25A | [Register](../governance/ISSUES.md) |
| Xcode interface coverage candidate (`GG-PATCH-SWIFT-XCODE-001`) | Private candidate | GG-ISSUE-36A, GG-ISSUE-20 | [Register](../governance/ISSUES.md) |
| Routed executable identity research (`GG-PATCH-CORE-EXECIDENT-001`) | Research | GG-ISSUE-36B, GG-ISSUE-36A | [Register](../governance/ISSUES.md) |
| Dock process-equality Boolean ABI (`GG-PATCH-UI-CPS-001`) | Reported active | GG-ISSUE-11, GG-ISSUE-20 | [Material](../build-e/r4-source/README.md) |
| Generated native signature ordering (`GG-PATCH-CORE-AGGSPI-001`) | Reported active | GG-ISSUE-46, GG-ISSUE-20, GG-ISSUE-43, GG-ISSUE-46A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) |
| Compositor display-contract research (`GG-PATCH-GFX-WSG-001`) | Reported active | GG-ISSUE-45, GG-ISSUE-03, GG-ISSUE-16B, GG-ISSUE-45A, GG-ISSUE-45B | [Material](../build-e/r4-source/README.md) |
| Consistent optional data-import resolution (`GG-PATCH-CORE-UNRESOLVED-DATA-001`) | Reported active | GG-ISSUE-22B, GG-ISSUE-47 | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/04-UNRESOLVED-DATA-r1.patch) |
| CLT Python architecture preference compatibility (`GG-PATCH-CORE-SPAWN-ARMPREF-001`) | Reported active | GG-ISSUE-35B, GG-ISSUE-35C, GG-ISSUE-43A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/05-SPAWN-ARMPREF-r1.patch) |
| FAT/exFAT kernel-driver route candidate (`GG-PATCH-FS-FAT-001`) | Reported active | GG-ISSUE-34, GG-ISSUE-34A | [Material](../build-e/r4-source/README.md) |
| NTFS / FSKit compatibility research (`GG-PATCH-FS-NTFS-001`) | Research | GG-ISSUE-34, GG-ISSUE-39A | [Register](../governance/ISSUES.md) |
| GPU buffer coherence (`GG-PATCH-GFX-BUFCOH-001`) | Reported active | GG-ISSUE-17, GG-ISSUE-16B, GG-ISSUE-18 | [Material](../build-e/r4-source/README.md) |
| Texture descriptor compatibility (`GG-PATCH-GFX-TEXGUARD-001`) | Reported active | GG-ISSUE-27A, GG-ISSUE-16C | [Material](../build-e/r4-source/README.md) |
| Control and icon orientation (`GG-PATCH-UI-RTL-001`) | Reported active | GG-ISSUE-24, GG-ISSUE-25A | [Material](../build-e/r4-source/README.md) |
| NTFS boot-time integration (`GG-PATCH-FS-NTFS-FUSE-001`) | Reported active | GG-ISSUE-34B, GG-ISSUE-34C | [Material](../build-e/r4-source/README.md) |
| Depth/stencil compatibility (`GG-PATCH-GFX-DSGUARD-001`) | Private candidate | GG-ISSUE-27A | [Material](../build-e/r4-source/README.md) |
| Generic Swift native-result ABI (`GG-PATCH-SWIFT-GENRES-001`) | Research | GG-ISSUE-46A, GG-ISSUE-46B | [Material](../build-e/r4-source/README.md) |

Exact revisions, original observations and provenance are in the JSON inventory. Historical documents remain available at the previous revision.

[R3 registry](https://github.com/StefanAlMare/GoldenGate-HAO/blob/e892480b2c7082703c5f6a2b5aaf7ffa05d18880/golden-gate/patch-registry/PATCHES.md)
