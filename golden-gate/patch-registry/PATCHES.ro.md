# Registrul patch-urilor HAO — index public R1

[English](PATCHES.md) · [JSON](PATCHES.json) · [Profiluri hardware](../hardware-profiles/README.ro.md) · [Probleme](../governance/ISSUES.ro.md)

**2026-12-07 · 00:14 EET · 90FEAB55 — inventar de lucru, NU manifest instalabil**

23 familii logice HAO (inclusiv cercetări și variante istorice), 42 ID-uri canonice asociate, nu probleme rezolvate. Cele 12 intervenții active raportate în handoverul local (10 System HAO + 1 definiție Data neverificată + 1 adaptare Toolchain Data) nu sunt echivalente cu numărul de familii din acest index. Inventarul privat integral R1 nu a fost accesibil; nu inventăm corespondențe sau hash-uri.

| ID | Familie și funcție | Stare | Probleme asociate |
|---|---|---|---|
| `GG-PATCH-CORE-XCRUN-001` | core.toolchain — Intrare tipizată xcrun | `REPORTED_ACTIVE` | 35, 36 |
| `GG-PATCH-CORE-DYLD-001` | core.runtime — Provider tipizat versiuni dyld | `REPORTED_ACTIVE` | 35, 20 |
| `GG-PATCH-GFX-ABI-001` | graphics.common — ABI descriptori Metal și activare la cerere | `REPORTED_ACTIVE` | 01, 14, 16, 16B |
| `GG-PATCH-UI-BOOL-001` | core.services — ABI Boolean îngust IconServices | `RECONCILE_REQUIRED` | 07A |
| `GG-PATCH-GFX-ARCHIVE-001` | graphics.common — Protecție Binary Archive legacy g2 | `REPORTED_ACTIVE` | 16A, 16, 12, 16B, 44 |
| `GG-PATCH-GPU-IVY-FB-001` | graphics.intel.ivy_bridge — Lowering framebuffer Intel Ivy Bridge | `REPORTED_ACTIVE` | 14, 16B, 07 |
| `GG-PATCH-GPU-KEPLER-FB-001` | graphics.nvidia.kepler — Framebuffer Kepler și ordinea Intel/Kepler | `REPORTED_ACTIVE` | 14A, 07, 23A, 33A, 16B, 17, 18 |
| `GG-PATCH-CORE-REEXEC-001` | core.toolchain — Compatibilitate self-exec a linkerului | `REPORTED_ACTIVE_SECURITY_HOLD` | 35, 35A, 36, 43, 43A |
| `GG-PATCH-SWIFT-INTERFACE-001` | core.swift_abi — Coerența interfețelor și thunk-urilor SwiftUI | `REPORTED_ACTIVE` | 20, 25, 24 |
| `GG-PATCH-SWIFT-STACKPACK-001` | core.swift_abi — Contract stackpack WeatherKit | `REPORTED_ACTIVE` | 20, 22, 22A, 26 |
| `GG-PATCH-SWIFT-CALENDAR-001` | core.swift_abi — ABI Foundation Calendar/DateComponents | `RECONCILE_REQUIRED` | 29, 30 |
| `GG-PATCH-UI-INPUT-001` | core.services — ABI SkyLight butoane | `RECONCILE_REQUIRED` | 09, 10 |
| `GG-PATCH-UI-INPUT-002` | core.services — ABI SkyLight modificatori | `RECONCILE_REQUIRED` | 13 |
| `GG-PATCH-NET-COREWIFI-001` | wifi.broadcom — Candidat compatibilitate CoreWiFi | `RECONCILE_REQUIRED` | 31, 32 |
| `GG-PATCH-GFX-COLORRAMPS-001` | graphics.common — Adaptare textură ColorRamps legacy | `PRIVATE_PASS_CANDIDATE` | 27 |
| `GG-PATCH-GFX-AIR-MINIMAP-001` | graphics.common — Experiment shadere AIR / mini-hartă | `HISTORICAL_REFERENCE` | 15, 28 |
| `GG-PATCH-GFX-ASTC-001` | graphics.common — Adaptare texturi ASTC legacy | `PRIVATE_PASS_CANDIDATE` | 28, 27 |
| `GG-PATCH-SWIFT-OSD-001` | core.swift_abi — Contracte interfață overlay FN MenuBarAgent | `PRIVATE_PASS_CANDIDATE` | 25A |
| `GG-PATCH-SWIFT-XCODE-001` | core.swift_abi — Candidat acoperire interfețe Xcode | `PRIVATE_PASS_CANDIDATE` | 36A, 20 |
| `GG-PATCH-CORE-EXECIDENT-001` | core.runtime — Cercetare identitate executabil rutat | `STUDY` | 36B, 36A |
| `GG-PATCH-UI-CPS-001` | core.services — Cercetare ABI egalitate procese Dock | `STUDY` | 11, 20 |
| `GG-PATCH-CORE-AGGSPI-001` | core.swift_abi — Cercetare ordine semnături native generate | `STUDY` | 46, 20, 43 |
| `GG-PATCH-GFX-WSG-001` | graphics.common — Cercetare contract display compositor | `STUDY` | 45, 03, 16B |

Stare raportată: runtime dc4bd934 și identitate 0c8c395f; B/C active, A instalat dar acceptanța LTO restantă și neconformitatea de securitate deschisă. MODA-R2, U, K1e, X97, G4/G5 rămân candidate. R3 nu este construit. Nu include testele, markerii, cache-urile generate, fișierele Apple/OCLP/PSP sau variantele retrase în numărul patch-urilor active. Fiecare rețetă executabilă necesită verificarea exactă a intrărilor, licenței, dependențelor, efectelor și rollbackului.

Dovezi și limite: [2026-12-07](../build-e/CHECKPOINT-20261207.ro.md). Indexul anterior: [R0](https://github.com/StefanAlMare/GoldenGate-HAO/blob/60c8af2d953deb376858c5b68e74a0baa8e305f4/golden-gate/patch-registry/PATCHES.ro.md).
