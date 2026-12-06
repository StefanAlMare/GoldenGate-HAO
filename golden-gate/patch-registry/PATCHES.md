# HAO patch registry — public R1 index

[Română](PATCHES.ro.md) · [JSON](PATCHES.json) · [Hardware profiles](../hardware-profiles/README.md) · [Issues](../governance/ISSUES.md)

**2026-12-07 · 00:14 EET · 90FEAB55 — working inventory, NOT an installable manifest**

23 logical HAO families (including research and historical entries), 42 associated canonical IDs, not resolved problems. The 12 reported active interventions in the local handover (10 System HAO + 1 unverified Data definition + 1 Data toolchain adaptation) are not equivalent to this logical-family count. The complete private R1 inventory was unavailable; do not invent mappings or hashes.

| ID | Family and purpose | Status | Related issues |
|---|---|---|---|
| `GG-PATCH-CORE-XCRUN-001` | core.toolchain — Typed xcrun entry | `REPORTED_ACTIVE` | 35, 36 |
| `GG-PATCH-CORE-DYLD-001` | core.runtime — Typed dyld version provider | `REPORTED_ACTIVE` | 35, 20 |
| `GG-PATCH-GFX-ABI-001` | graphics.common — Metal descriptor ABI and demand activation | `REPORTED_ACTIVE` | 01, 14, 16, 16B |
| `GG-PATCH-UI-BOOL-001` | core.services — Narrow IconServices Boolean ABI | `RECONCILE_REQUIRED` | 07A |
| `GG-PATCH-GFX-ARCHIVE-001` | graphics.common — Legacy Binary Archive guard g2 | `REPORTED_ACTIVE` | 16A, 16, 12, 16B, 44 |
| `GG-PATCH-GPU-IVY-FB-001` | graphics.intel.ivy_bridge — Ivy Bridge framebuffer lowering | `REPORTED_ACTIVE` | 14, 16B, 07 |
| `GG-PATCH-GPU-KEPLER-FB-001` | graphics.nvidia.kepler — Kepler framebuffer and Intel/Kepler initialization order | `REPORTED_ACTIVE` | 14A, 07, 23A, 33A, 16B, 17, 18 |
| `GG-PATCH-CORE-REEXEC-001` | core.toolchain — Linker self-exec compatibility | `REPORTED_ACTIVE_SECURITY_HOLD` | 35, 35A, 36, 43, 43A |
| `GG-PATCH-SWIFT-INTERFACE-001` | core.swift_abi — SwiftUI interface/thunk coherence | `REPORTED_ACTIVE` | 20, 25, 24 |
| `GG-PATCH-SWIFT-STACKPACK-001` | core.swift_abi — WeatherKit stackpack contract | `REPORTED_ACTIVE` | 20, 22, 22A, 26 |
| `GG-PATCH-SWIFT-CALENDAR-001` | core.swift_abi — Foundation Calendar/DateComponents ABI | `RECONCILE_REQUIRED` | 29, 30 |
| `GG-PATCH-UI-INPUT-001` | core.services — SkyLight button ABI | `RECONCILE_REQUIRED` | 09, 10 |
| `GG-PATCH-UI-INPUT-002` | core.services — SkyLight modifier ABI | `RECONCILE_REQUIRED` | 13 |
| `GG-PATCH-NET-COREWIFI-001` | wifi.broadcom — CoreWiFi compatibility candidate | `RECONCILE_REQUIRED` | 31, 32 |
| `GG-PATCH-GFX-COLORRAMPS-001` | graphics.common — Legacy ColorRamps texture adaptation | `PRIVATE_PASS_CANDIDATE` | 27 |
| `GG-PATCH-GFX-AIR-MINIMAP-001` | graphics.common — AIR / mini-map shader experiment | `HISTORICAL_REFERENCE` | 15, 28 |
| `GG-PATCH-GFX-ASTC-001` | graphics.common — Legacy ASTC texture adaptation | `PRIVATE_PASS_CANDIDATE` | 28, 27 |
| `GG-PATCH-SWIFT-OSD-001` | core.swift_abi — MenuBarAgent FN overlay interface contracts | `PRIVATE_PASS_CANDIDATE` | 25A |
| `GG-PATCH-SWIFT-XCODE-001` | core.swift_abi — Xcode interface coverage candidate | `PRIVATE_PASS_CANDIDATE` | 36A, 20 |
| `GG-PATCH-CORE-EXECIDENT-001` | core.runtime — Routed executable identity research | `STUDY` | 36B, 36A |
| `GG-PATCH-UI-CPS-001` | core.services — Dock process-equality ABI research | `STUDY` | 11, 20 |
| `GG-PATCH-CORE-AGGSPI-001` | core.swift_abi — Generated native signature ordering research | `STUDY` | 46, 20, 43 |
| `GG-PATCH-GFX-WSG-001` | graphics.common — Compositor display-contract research | `STUDY` | 45, 03, 16B |

Reported state: runtime dc4bd934 and identity 0c8c395f; B/C active, A installed but genuine LTO acceptance pending and security qualification gap open. MODA-R2, U, K1e, X97, G4/G5 remain candidates. R3 has not been built. Do not count diagnostics, markers, generated caches, Apple/OCLP/PSP originals or retired variants as active patches. Each executable recipe requires exact input, license, dependency, side-effect and rollback verification.

Evidence and limitations: [2026-12-07](../build-e/CHECKPOINT-20261207.md). Previous index: [R0](https://github.com/StefanAlMare/GoldenGate-HAO/blob/60c8af2d953deb376858c5b68e74a0baa8e305f4/golden-gate/patch-registry/PATCHES.md).
