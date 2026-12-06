# HAO patch registry — public R0 index

[Română](PATCHES.ro.md) · [JSON](PATCHES.json) · [Hardware profiles](../hardware-profiles/README.md) · [Issues](../governance/ISSUES.json)

**2026-12-06 — working inventory, not an executable manifest.** 16 preliminary recipe families, 31 related issue IDs; 7 reported active/active lineage, 3 candidates, 4 to reconcile, 2 historical. This is not 31 resolved issues. No new physical status is certified.

| ID | Family and purpose | Status | Related issues |
|---|---|---|---|
| `GG-PATCH-CORE-XCRUN-001` | core.toolchain — Typed xcrun entry | `REPORTED_ACTIVE` | 35, 36 |
| `GG-PATCH-CORE-DYLD-001` | core.runtime — Typed dyld version provider | `REPORTED_ACTIVE` | 35, 20 |
| `GG-PATCH-GFX-ABI-001` | graphics.common — Metal descriptor ABI and demand activation | `REPORTED_ACTIVE` | 01, 14, 16, 16B |
| `GG-PATCH-UI-BOOL-001` | core.services — Narrow IconServices Boolean ABI | `REPORTED_ACTIVE` | 07A |
| `GG-PATCH-GFX-ARCHIVE-001` | graphics.common — Legacy Binary Archive guard g2 | `REPORTED_ACTIVE` | 16A, 16, 12 |
| `GG-PATCH-GPU-IVY-FB-001` | graphics.intel.ivy_bridge — Ivy Bridge framebuffer lowering | `REPORTED_ACTIVE` | 14, 16B, 07 |
| `GG-PATCH-GPU-KEPLER-FB-001` | graphics.nvidia.kepler — Kepler framebuffer and Intel/Kepler initialization order | `REPORTED_ACTIVE` | 14A, 07, 23A, 33A, 16B, 17, 18 |
| `GG-PATCH-CORE-REEXEC-001` | core.toolchain — Linker self-exec compatibility | `CANDIDATE_UNVALIDATED_COMBINED` | 35, 36, 43 |
| `GG-PATCH-SWIFT-INTERFACE-001` | core.swift_abi — SwiftUI interface/thunk coherence | `CANDIDATE_UNVALIDATED_COMBINED` | 20, 25, 24 |
| `GG-PATCH-SWIFT-STACKPACK-001` | core.swift_abi — WeatherKit stackpack contract | `CANDIDATE_UNVALIDATED_COMBINED` | 20, 22, 26, 27, 28 |
| `GG-PATCH-SWIFT-CALENDAR-001` | core.swift_abi — Foundation Calendar/DateComponents ABI | `RECONCILE_REQUIRED` | 29, 30 |
| `GG-PATCH-UI-INPUT-001` | core.services — SkyLight button ABI | `RECONCILE_REQUIRED` | 09, 10 |
| `GG-PATCH-UI-INPUT-002` | core.services — SkyLight modifier ABI | `RECONCILE_REQUIRED` | 13 |
| `GG-PATCH-NET-COREWIFI-001` | wifi.broadcom — CoreWiFi compatibility candidate | `RECONCILE_REQUIRED` | 31, 32 |
| `GG-PATCH-GFX-COLORRAMPS-001` | graphics.common — Legacy ColorRamps texture adaptation | `HISTORICAL_REFERENCE` | 27 |
| `GG-PATCH-GFX-AIR-MINIMAP-001` | graphics.common — AIR / mini-map shader experiment | `HISTORICAL_REFERENCE` | 15, 28 |

BE08ECE5 is the latest recovered reported baseline; A+B+C remain candidates. Reconcile the initial 31-recipe inventory against physical state. The list excludes original dependencies, generated artifacts, superseded variants and the canceled Wi-Fi icon intervention. Each recipe requires exact source, hash, preconditions, dependencies, conflicts, license, evidence and rollback. One patch may map to multiple problems; do not equate a file with a repair.
