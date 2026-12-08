# Registrul patch-urilor Golden Gate

[English](PATCHES.md) · [Inventar JSON](PATCHES.json) · [Probleme](../governance/ISSUES.ro.md)

**8 decembrie 2026 — R4.** 33 familii logice; inventarul local raportează 19 intervenții active. Nu reprezintă un manifest instalabil sau un număr de patch-uri proprii.

Sursele R3 sunt păstrate, iar diferența R4 este publicată separat. Dependențele terțe rămân distincte de codul nostru. Candidații privați nu sunt instalați.

[Checkpoint fizic](../build-e/CHECKPOINT-20261208-R4.ro.md) · [Surse R4](../build-e/r4-source/README.ro.md) · [Surse R3](../build-e/r3-source/README.ro.md)

| Familie | Stare | Probleme asociate | Sursă / dovadă |
|---|---|---|---|
| Intrare tipizată xcrun (`GG-PATCH-CORE-XCRUN-001`) | Activ raportat | GG-ISSUE-35, GG-ISSUE-36, GG-ISSUE-35A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| Provider tipizat versiuni dyld (`GG-PATCH-CORE-DYLD-001`) | Activ raportat | GG-ISSUE-35, GG-ISSUE-20 | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| ABI descriptori Metal și activare la cerere (`GG-PATCH-GFX-ABI-001`) | Activ raportat | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16, GG-ISSUE-16B | [Material](../build-e/r4-source/README.ro.md) |
| ABI Boolean îngust IconServices (`GG-PATCH-UI-BOOL-001`) | Reconciliere necesară | GG-ISSUE-07A | [Registru](../governance/ISSUES.ro.md) |
| Protecție Binary Archive legacy g2 (`GG-PATCH-GFX-ARCHIVE-001`) | Activ raportat | GG-ISSUE-16A, GG-ISSUE-16, GG-ISSUE-12, GG-ISSUE-16B, GG-ISSUE-44 | [Material](../build-e/r3-source/export/R3-active/01-libhao_identity/archive-guard-r3/) |
| Lowering framebuffer Intel Ivy Bridge (`GG-PATCH-GPU-IVY-FB-001`) | Activ raportat | GG-ISSUE-14, GG-ISSUE-16B, GG-ISSUE-07 | [Material](../build-e/r3-source/export/R3-active/05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/) |
| Framebuffer Kepler și ordinea Intel/Kepler (`GG-PATCH-GPU-KEPLER-FB-001`) | Activ raportat | GG-ISSUE-14A, GG-ISSUE-07, GG-ISSUE-23A, GG-ISSUE-33A, GG-ISSUE-16B, GG-ISSUE-17, GG-ISSUE-18, GG-ISSUE-27A | [Material](../build-e/r4-source/README.ro.md) |
| Compatibilitate self-exec a linkerului (`GG-PATCH-CORE-REEXEC-001`) | Activ raportat | GG-ISSUE-35, GG-ISSUE-35A, GG-ISSUE-36, GG-ISSUE-43, GG-ISSUE-43A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch) |
| Coerența interfețelor și thunk-urilor SwiftUI (`GG-PATCH-SWIFT-INTERFACE-001`) | Activ raportat | GG-ISSUE-20, GG-ISSUE-25, GG-ISSUE-24 | [Material](../build-e/r3-source/export/R3-active/02-swift-if/units/) |
| Contract stackpack WeatherKit (`GG-PATCH-SWIFT-STACKPACK-001`) | Activ raportat | GG-ISSUE-20, GG-ISSUE-22, GG-ISSUE-22A, GG-ISSUE-26 | [Material](../build-e/r3-source/export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) |
| ABI Foundation Calendar/DateComponents (`GG-PATCH-SWIFT-CALENDAR-001`) | Reconciliere necesară | GG-ISSUE-29, GG-ISSUE-30 | [Material](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| ABI SkyLight butoane (`GG-PATCH-UI-INPUT-001`) | Reconciliere necesară | GG-ISSUE-09, GG-ISSUE-10 | [Material](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| ABI SkyLight modificatori (`GG-PATCH-UI-INPUT-002`) | Reconciliere necesară | GG-ISSUE-13 | [Material](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| Candidat compatibilitate CoreWiFi (`GG-PATCH-NET-COREWIFI-001`) | Reconciliere necesară | GG-ISSUE-31, GG-ISSUE-32 | [Registru](../governance/ISSUES.ro.md) |
| Adaptare textură ColorRamps legacy (`GG-PATCH-GFX-COLORRAMPS-001`) | Activ raportat | GG-ISSUE-27, GG-ISSUE-27A | [Material](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| Experiment shadere AIR / mini-hartă (`GG-PATCH-GFX-AIR-MINIMAP-001`) | Referință istorică | GG-ISSUE-15, GG-ISSUE-28 | [Registru](../governance/ISSUES.ro.md) |
| Adaptare texturi ASTC legacy (`GG-PATCH-GFX-ASTC-001`) | Activ raportat | GG-ISSUE-28, GG-ISSUE-27, GG-ISSUE-27A | [Material](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| Contracte interfață overlay FN MenuBarAgent (`GG-PATCH-SWIFT-OSD-001`) | Candidat privat | GG-ISSUE-25A | [Registru](../governance/ISSUES.ro.md) |
| Candidat acoperire interfețe Xcode (`GG-PATCH-SWIFT-XCODE-001`) | Candidat privat | GG-ISSUE-36A, GG-ISSUE-20 | [Registru](../governance/ISSUES.ro.md) |
| Cercetare identitate executabil rutat (`GG-PATCH-CORE-EXECIDENT-001`) | Cercetare | GG-ISSUE-36B, GG-ISSUE-36A | [Registru](../governance/ISSUES.ro.md) |
| ABI Boolean egalitate procese Dock (`GG-PATCH-UI-CPS-001`) | Activ raportat | GG-ISSUE-11, GG-ISSUE-20 | [Material](../build-e/r4-source/README.ro.md) |
| Ordinea semnăturilor native generate (`GG-PATCH-CORE-AGGSPI-001`) | Activ raportat | GG-ISSUE-46, GG-ISSUE-20, GG-ISSUE-43, GG-ISSUE-46A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) |
| Cercetare contract display compositor (`GG-PATCH-GFX-WSG-001`) | Activ raportat | GG-ISSUE-45, GG-ISSUE-03, GG-ISSUE-16B, GG-ISSUE-45A, GG-ISSUE-45B | [Material](../build-e/r4-source/README.ro.md) |
| Rezolvare coerentă importuri opționale de date (`GG-PATCH-CORE-UNRESOLVED-DATA-001`) | Activ raportat | GG-ISSUE-22B, GG-ISSUE-47 | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/04-UNRESOLVED-DATA-r1.patch) |
| Compatibilitate preferință arhitectură Python CLT (`GG-PATCH-CORE-SPAWN-ARMPREF-001`) | Activ raportat | GG-ISSUE-35B, GG-ISSUE-35C, GG-ISSUE-43A | [Material](../build-e/r3-source/export/R3-active/00-hao-core/series/05-SPAWN-ARMPREF-r1.patch) |
| Candidat rută drivere kernel FAT/exFAT (`GG-PATCH-FS-FAT-001`) | Activ raportat | GG-ISSUE-34, GG-ISSUE-34A | [Material](../build-e/r4-source/README.ro.md) |
| Cercetare compatibilitate NTFS / FSKit (`GG-PATCH-FS-NTFS-001`) | Cercetare | GG-ISSUE-34, GG-ISSUE-39A | [Registru](../governance/ISSUES.ro.md) |
| Coerența bufferelor GPU (`GG-PATCH-GFX-BUFCOH-001`) | Activ raportat | GG-ISSUE-17, GG-ISSUE-16B, GG-ISSUE-18 | [Material](../build-e/r4-source/README.ro.md) |
| Compatibilitatea descriptorilor de textură (`GG-PATCH-GFX-TEXGUARD-001`) | Activ raportat | GG-ISSUE-27A, GG-ISSUE-16C | [Material](../build-e/r4-source/README.ro.md) |
| Orientarea comenzilor și pictogramelor (`GG-PATCH-UI-RTL-001`) | Activ raportat | GG-ISSUE-24, GG-ISSUE-25A | [Material](../build-e/r4-source/README.ro.md) |
| Integrarea NTFS la pornire (`GG-PATCH-FS-NTFS-FUSE-001`) | Activ raportat | GG-ISSUE-34B, GG-ISSUE-34C | [Material](../build-e/r4-source/README.ro.md) |
| Compatibilitate depth/stencil (`GG-PATCH-GFX-DSGUARD-001`) | Candidat privat | GG-ISSUE-27A | [Material](../build-e/r4-source/README.ro.md) |
| ABI rezultate generice Swift native (`GG-PATCH-SWIFT-GENRES-001`) | Cercetare | GG-ISSUE-46A, GG-ISSUE-46B | [Material](../build-e/r4-source/README.ro.md) |

Versiunile exacte, observațiile originale și proveniența sunt în inventarul JSON. Documentele istorice rămân la revizia anterioară.

[Registrul R3](https://github.com/StefanAlMare/GoldenGate-HAO/blob/e892480b2c7082703c5f6a2b5aaf7ffa05d18880/golden-gate/patch-registry/PATCHES.ro.md)
