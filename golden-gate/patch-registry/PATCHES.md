# HAO patch registry — public R3 index

[Română](PATCHES.ro.md) · [JSON](PATCHES.json) · [Hardware profiles](../hardware-profiles/README.md) · [Issues](../governance/ISSUES.md)

**2026-12-07 · 16:35 EET · 3E52E2F0 — inventory, NOT a deployment manifest.**

27 logical families (including research and historical entries), 53 associated canonical IDs. Not 27 active patches: the local inventory reports 16 active interventions and 3 candidates. Public families may group or split local recipes.

| ID | Family and purpose | Status | Related issues |
|---|---|---|---|
| `GG-PATCH-CORE-XCRUN-001` | core.toolchain — Typed xcrun entry | `REPORTED_ACTIVE` | 35, 36, 35A |
| `GG-PATCH-CORE-DYLD-001` | core.runtime — Typed dyld version provider | `REPORTED_ACTIVE` | 35, 20 |
| `GG-PATCH-GFX-ABI-001` | graphics.common — Metal descriptor ABI and demand activation | `REPORTED_ACTIVE` | 01, 14, 16, 16B |
| `GG-PATCH-UI-BOOL-001` | core.services — Narrow IconServices Boolean ABI | `RECONCILE_REQUIRED` | 07A |
| `GG-PATCH-GFX-ARCHIVE-001` | graphics.common — Legacy Binary Archive guard g2 | `REPORTED_ACTIVE` | 16A, 16, 12, 16B, 44 |
| `GG-PATCH-GPU-IVY-FB-001` | graphics.intel.ivy_bridge — Ivy Bridge framebuffer lowering | `REPORTED_ACTIVE` | 14, 16B, 07 |
| `GG-PATCH-GPU-KEPLER-FB-001` | graphics.nvidia.kepler — Kepler framebuffer and Intel/Kepler initialization order | `REPORTED_ACTIVE` | 14A, 07, 23A, 33A, 16B, 17, 18, 27A |
| `GG-PATCH-CORE-REEXEC-001` | core.toolchain — Linker self-exec compatibility | `REPORTED_ACTIVE` | 35, 35A, 36, 43, 43A |
| `GG-PATCH-SWIFT-INTERFACE-001` | core.swift_abi — SwiftUI interface/thunk coherence | `REPORTED_ACTIVE` | 20, 25, 24 |
| `GG-PATCH-SWIFT-STACKPACK-001` | core.swift_abi — WeatherKit stackpack contract | `REPORTED_ACTIVE` | 20, 22, 22A, 26 |
| `GG-PATCH-SWIFT-CALENDAR-001` | core.swift_abi — Foundation Calendar/DateComponents ABI | `RECONCILE_REQUIRED` | 29, 30 |
| `GG-PATCH-UI-INPUT-001` | core.services — SkyLight button ABI | `RECONCILE_REQUIRED` | 09, 10 |
| `GG-PATCH-UI-INPUT-002` | core.services — SkyLight modifier ABI | `RECONCILE_REQUIRED` | 13 |
| `GG-PATCH-NET-COREWIFI-001` | wifi.broadcom — CoreWiFi compatibility candidate | `RECONCILE_REQUIRED` | 31, 32 |
| `GG-PATCH-GFX-COLORRAMPS-001` | graphics.common — Legacy ColorRamps texture adaptation | `REPORTED_ACTIVE` | 27, 27A |
| `GG-PATCH-GFX-AIR-MINIMAP-001` | graphics.common — AIR / mini-map shader experiment | `HISTORICAL_REFERENCE` | 15, 28 |
| `GG-PATCH-GFX-ASTC-001` | graphics.common — Legacy ASTC texture adaptation | `REPORTED_ACTIVE` | 28, 27, 27A |
| `GG-PATCH-SWIFT-OSD-001` | core.swift_abi — MenuBarAgent FN overlay interface contracts | `PRIVATE_PASS_CANDIDATE` | 25A |
| `GG-PATCH-SWIFT-XCODE-001` | core.swift_abi — Xcode interface coverage candidate | `PRIVATE_PASS_CANDIDATE` | 36A, 20 |
| `GG-PATCH-CORE-EXECIDENT-001` | core.runtime — Routed executable identity research | `STUDY` | 36B, 36A |
| `GG-PATCH-UI-CPS-001` | core.services — Dock process-equality Boolean ABI | `REPORTED_ACTIVE` | 11, 20 |
| `GG-PATCH-CORE-AGGSPI-001` | core.swift_abi — Generated native signature ordering | `REPORTED_ACTIVE` | 46, 20, 43, 46A |
| `GG-PATCH-GFX-WSG-001` | graphics.common — Compositor display-contract research | `REPORTED_ACTIVE` | 45, 03, 16B, 45A, 45B |
| `GG-PATCH-CORE-UNRESOLVED-DATA-001` | core.runtime — Consistent optional data-import resolution | `REPORTED_ACTIVE` | 22B, 47 |
| `GG-PATCH-CORE-SPAWN-ARMPREF-001` | core.runtime — CLT Python architecture preference compatibility | `REPORTED_ACTIVE` | 35B, 35C, 43A |
| `GG-PATCH-FS-FAT-001` | storage.filesystem — FAT/exFAT kernel-driver route candidate | `STUDY` | 34, 34A |
| `GG-PATCH-FS-NTFS-001` | storage.filesystem — NTFS / FSKit compatibility research | `STUDY` | 34, 39A |

[R3 checkpoint](../build-e/CHECKPOINT-20261207-R3.md) · [Published R3 sources and evidence](../build-e/r3-source/README.md). No automatic activation. No redistribution of Apple binaries or private payloads. G5 requires separate Cryptex approval. Historical R1: [previous index](https://github.com/StefanAlMare/GoldenGate-HAO/blob/f8f10ab640b20120825ba9dcad5addd2b947cc1f/golden-gate/patch-registry/PATCHES.md).

## Source publication — 7 December 2026

The [reviewed R3 source export](../build-e/r3-source/README.md) is linked to all 16 reported active interventions. Original five-patch series, AGGSPI, modules, build records and sanitized test receipts are published. See [source manifest](../build-e/r3-source/export/SOURCE-MANIFEST.json) and [limitations](../build-e/r3-source/export/MISSING.md). The 18:45 executor registry includes two additional uninstalled R4 candidates (RTL and K1f-tg); physical R3 counts and statuses are unchanged. No automatic activation.
