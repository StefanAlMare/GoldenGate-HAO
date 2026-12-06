# Registrul patch-urilor HAO — index public R0

[English](PATCHES.md) · [JSON](PATCHES.json) · [Profiluri hardware](../hardware-profiles/README.ro.md) · [Probleme](../governance/ISSUES.json)

**2026-12-06 — inventar de lucru, nu manifest executabil.** 16 familii de rețete identificate preliminar, 31 ID-uri de probleme asociate; 7 raportate active/filiație activă, 3 candidate, 4 de reconciliat, 2 istorice. Nu sunt 31 de probleme rezolvate. Niciun status fizic nou nu este certificat.

| ID | Familie și funcție | Stare | Probleme asociate |
|---|---|---|---|
| `GG-PATCH-CORE-XCRUN-001` | core.toolchain — Intrare tipizată xcrun | `REPORTED_ACTIVE` | 35, 36 |
| `GG-PATCH-CORE-DYLD-001` | core.runtime — Provider tipizat versiuni dyld | `REPORTED_ACTIVE` | 35, 20 |
| `GG-PATCH-GFX-ABI-001` | graphics.common — ABI descriptori Metal și activare la cerere | `REPORTED_ACTIVE` | 01, 14, 16, 16B |
| `GG-PATCH-UI-BOOL-001` | core.services — ABI Boolean îngust IconServices | `REPORTED_ACTIVE` | 07A |
| `GG-PATCH-GFX-ARCHIVE-001` | graphics.common — Protecție Binary Archive legacy g2 | `REPORTED_ACTIVE` | 16A, 16, 12 |
| `GG-PATCH-GPU-IVY-FB-001` | graphics.intel.ivy_bridge — Lowering framebuffer Intel Ivy Bridge | `REPORTED_ACTIVE` | 14, 16B, 07 |
| `GG-PATCH-GPU-KEPLER-FB-001` | graphics.nvidia.kepler — Framebuffer Kepler și ordinea Intel/Kepler | `REPORTED_ACTIVE` | 14A, 07, 23A, 33A, 16B, 17, 18 |
| `GG-PATCH-CORE-REEXEC-001` | core.toolchain — Compatibilitate self-exec a linkerului | `CANDIDATE_UNVALIDATED_COMBINED` | 35, 36, 43 |
| `GG-PATCH-SWIFT-INTERFACE-001` | core.swift_abi — Coerența interfețelor și thunk-urilor SwiftUI | `CANDIDATE_UNVALIDATED_COMBINED` | 20, 25, 24 |
| `GG-PATCH-SWIFT-STACKPACK-001` | core.swift_abi — Contract stackpack WeatherKit | `CANDIDATE_UNVALIDATED_COMBINED` | 20, 22, 26, 27, 28 |
| `GG-PATCH-SWIFT-CALENDAR-001` | core.swift_abi — ABI Foundation Calendar/DateComponents | `RECONCILE_REQUIRED` | 29, 30 |
| `GG-PATCH-UI-INPUT-001` | core.services — ABI SkyLight butoane | `RECONCILE_REQUIRED` | 09, 10 |
| `GG-PATCH-UI-INPUT-002` | core.services — ABI SkyLight modificatori | `RECONCILE_REQUIRED` | 13 |
| `GG-PATCH-NET-COREWIFI-001` | wifi.broadcom — Candidat compatibilitate CoreWiFi | `RECONCILE_REQUIRED` | 31, 32 |
| `GG-PATCH-GFX-COLORRAMPS-001` | graphics.common — Adaptare textură ColorRamps legacy | `HISTORICAL_REFERENCE` | 27 |
| `GG-PATCH-GFX-AIR-MINIMAP-001` | graphics.common — Experiment shadere AIR / mini-hartă | `HISTORICAL_REFERENCE` | 15, 28 |

Snapshot BE08ECE5 este ultima referință raportată recuperată; A+B+C rămân candidate. Inventarul celor 31 de rețete inițiale trebuie reconciliat cu starea fizică. Lista nu include dependențe originale, artefacte generate, variante retrase sau intervenția anulată pentru simbolul Wi-Fi. Fiecare rețetă va primi sursa exactă, hash, precondiții, dependențe, conflicte, licență, dovezi și rollback. Un patch se poate asocia mai multor probleme; nu echivala fișierul cu reparația.
