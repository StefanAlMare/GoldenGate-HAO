# Registrul patch-urilor HAO — index public R3

[English](PATCHES.md) · [JSON](PATCHES.json) · [Catalog hardware](../hardware-profiles/README.ro.md) · [Probleme](../governance/ISSUES.ro.md)

**07.12.2026 · 16:35 EET · 3E52E2F0 — inventar, NU manifest instalabil.**

27 familii logice (inclusiv cercetări și istoric), 53 ID-uri canonice asociate. Nu sunt 27 patch-uri active: inventarul local raportează 16 intervenții active și 3 candidați. Familiile publice pot grupa sau despărți rețete locale. 

| ID | Familie și scop | Stare | Probleme |
|---|---|---|---|
| `GG-PATCH-CORE-XCRUN-001` | core.toolchain — Intrare tipizată xcrun | `REPORTED_ACTIVE` | 35, 36, 35A |
| `GG-PATCH-CORE-DYLD-001` | core.runtime — Provider tipizat versiuni dyld | `REPORTED_ACTIVE` | 35, 20 |
| `GG-PATCH-GFX-ABI-001` | graphics.common — ABI descriptori Metal și activare la cerere | `REPORTED_ACTIVE` | 01, 14, 16, 16B |
| `GG-PATCH-UI-BOOL-001` | core.services — ABI Boolean îngust IconServices | `RECONCILE_REQUIRED` | 07A |
| `GG-PATCH-GFX-ARCHIVE-001` | graphics.common — Protecție Binary Archive legacy g2 | `REPORTED_ACTIVE` | 16A, 16, 12, 16B, 44 |
| `GG-PATCH-GPU-IVY-FB-001` | graphics.intel.ivy_bridge — Lowering framebuffer Intel Ivy Bridge | `REPORTED_ACTIVE` | 14, 16B, 07 |
| `GG-PATCH-GPU-KEPLER-FB-001` | graphics.nvidia.kepler — Framebuffer Kepler și ordinea Intel/Kepler | `REPORTED_ACTIVE` | 14A, 07, 23A, 33A, 16B, 17, 18, 27A |
| `GG-PATCH-CORE-REEXEC-001` | core.toolchain — Compatibilitate self-exec a linkerului | `REPORTED_ACTIVE` | 35, 35A, 36, 43, 43A |
| `GG-PATCH-SWIFT-INTERFACE-001` | core.swift_abi — Coerența interfețelor și thunk-urilor SwiftUI | `REPORTED_ACTIVE` | 20, 25, 24 |
| `GG-PATCH-SWIFT-STACKPACK-001` | core.swift_abi — Contract stackpack WeatherKit | `REPORTED_ACTIVE` | 20, 22, 22A, 26 |
| `GG-PATCH-SWIFT-CALENDAR-001` | core.swift_abi — ABI Foundation Calendar/DateComponents | `RECONCILE_REQUIRED` | 29, 30 |
| `GG-PATCH-UI-INPUT-001` | core.services — ABI SkyLight butoane | `RECONCILE_REQUIRED` | 09, 10 |
| `GG-PATCH-UI-INPUT-002` | core.services — ABI SkyLight modificatori | `RECONCILE_REQUIRED` | 13 |
| `GG-PATCH-NET-COREWIFI-001` | wifi.broadcom — Candidat compatibilitate CoreWiFi | `RECONCILE_REQUIRED` | 31, 32 |
| `GG-PATCH-GFX-COLORRAMPS-001` | graphics.common — Adaptare textură ColorRamps legacy | `REPORTED_ACTIVE` | 27, 27A |
| `GG-PATCH-GFX-AIR-MINIMAP-001` | graphics.common — Experiment shadere AIR / mini-hartă | `HISTORICAL_REFERENCE` | 15, 28 |
| `GG-PATCH-GFX-ASTC-001` | graphics.common — Adaptare texturi ASTC legacy | `REPORTED_ACTIVE` | 28, 27, 27A |
| `GG-PATCH-SWIFT-OSD-001` | core.swift_abi — Contracte interfață overlay FN MenuBarAgent | `PRIVATE_PASS_CANDIDATE` | 25A |
| `GG-PATCH-SWIFT-XCODE-001` | core.swift_abi — Candidat acoperire interfețe Xcode | `PRIVATE_PASS_CANDIDATE` | 36A, 20 |
| `GG-PATCH-CORE-EXECIDENT-001` | core.runtime — Cercetare identitate executabil rutat | `STUDY` | 36B, 36A |
| `GG-PATCH-UI-CPS-001` | core.services — ABI Boolean egalitate procese Dock | `REPORTED_ACTIVE` | 11, 20 |
| `GG-PATCH-CORE-AGGSPI-001` | core.swift_abi — Ordinea semnăturilor native generate | `REPORTED_ACTIVE` | 46, 20, 43, 46A |
| `GG-PATCH-GFX-WSG-001` | graphics.common — Cercetare contract display compositor | `REPORTED_ACTIVE` | 45, 03, 16B, 45A, 45B |
| `GG-PATCH-CORE-UNRESOLVED-DATA-001` | core.runtime — Rezolvare coerentă importuri opționale de date | `REPORTED_ACTIVE` | 22B, 47 |
| `GG-PATCH-CORE-SPAWN-ARMPREF-001` | core.runtime — Compatibilitate preferință arhitectură Python CLT | `REPORTED_ACTIVE` | 35B, 35C, 43A |
| `GG-PATCH-FS-FAT-001` | storage.filesystem — Candidat rută drivere kernel FAT/exFAT | `STUDY` | 34, 34A |
| `GG-PATCH-FS-NTFS-001` | storage.filesystem — Cercetare compatibilitate NTFS / FSKit | `STUDY` | 34, 39A |

[Checkpoint R3](../build-e/CHECKPOINT-20261207-R3.ro.md) · [Surse R3 și dovezi publicate](../build-e/r3-source/README.ro.md). Nu activa automat. Fără distribuție binare Apple sau payload-uri private. G5 necesită aprobare Cryptex distinctă. Istoric R1: [index anterior](https://github.com/StefanAlMare/GoldenGate-HAO/blob/f8f10ab640b20120825ba9dcad5addd2b947cc1f/golden-gate/patch-registry/PATCHES.ro.md).

## Publicarea surselor — 7 decembrie 2026

[Exportul verificat R3](../build-e/r3-source/README.ro.md) este legat de toate cele 16 intervenții active raportate. Seria originală de cinci patch-uri, AGGSPI, modulele, bonurile build și testele anonimizate sunt publicate. Vezi [manifestul surselor](../build-e/r3-source/export/SOURCE-MANIFEST.json) și [limitele](../build-e/r3-source/export/MISSING.md). Registrul executorului de la 18:45 include doi candidați R4 neinstalați suplimentari (RTL și K1f-tg); numărătorile și stările fizice R3 rămân neschimbate. Fără activare automată.
