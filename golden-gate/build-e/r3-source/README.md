# R3 — published source, provenance and evidence

[Step-by-step build](BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](README.ro.md) · [JSON inventory](SOURCE-INVENTORY.json) · [Physical checkpoint](../CHECKPOINT-20261207-R3.md)

**Published reviewed source export — not a ready-to-install package.** R3 (snapshot prefix `3E52E2F0`, macOS 27.2.1 / 26B131, MacBookPro9,1). The source export delivered by Claude at 18:45 EET on 7 December 2026 covers all 16 reported active interventions. The original archive SHA-256 is `2671a66f2a25b687fba0f0a3e816c6dde442228c83e4678a3d25ef08f3106c87`; all 300 original manifest entries were verified. The exact five-patch HAO series was applied offline without fuzz, reproducing the recorded base/core/full tree digests. No macOS rebuild or hardware retest is claimed by this publication.

| Evidence | Location |
|---|---|
| Original R3 series and build receipts | [Series](export/R3-active/00-hao-core/series/SERIES) · [Core build](export/R3-active/00-hao-core/build/) |
| Original AGGSPI patch (replaces previous reconstructed reference) | [03-AGGSPI-ORDER-r1.patch](export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) |
| Full source-to-repair-to-proof mapping | [Executor source manifest](export/SOURCE-MANIFEST.json) · [Public inventory](SOURCE-INVENTORY.json) |
| Physical acceptance receipt | [Dupa-R3-complet](export/R3-active/08-integration-GG-I07-R3/Dupa-R3-complet-20261207-160907.txt) |
| Publication and privacy record | [Publication](export/PUBLICATION.md) · [Redactions](export/REDACTIONS.json) |
| Exact limitations and missing material | [MISSING.md](export/MISSING.md) |
| 18:45 local executor registry and hardware profile | [Registry](export/REGISTRY/GG-PATCH-REGISTRY-R1.md) · [Hardware](export/REGISTRY/GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md) |
| Attribution and licenses | [LICENSES](export/LICENSES/) |

## Active interventions

| Recipe | Revision | Source | Evidence / publication limit |
|---|---|---|---|
| `GG-CORE-XCRUN-MAIN` | r1 | [Source](export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) | [Receipt](export/R3-active/00-hao-core/build/R3-Build-20261207-130414.txt) · Recovered source and reported scoped evidence. |
| `GG-CORE-DYLD-IMAGE-VERSIONS` | r2 | [Source](export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) | [Receipt](export/R3-active/00-hao-core/build/R3-Build-20261207-130414.txt) · Recovered source and reported scoped evidence. |
| `GG-CORE-ROUTED-DYLD` | r2 | [Source](export/R3-active/00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch) | [Receipt](export/R3-active/00-hao-core/probes/MODA/MODA-R2-20261206-220319.txt) · Original series; retained identity rebuild not repeated. |
| `GG-CORE-AGGSPI-ORDER` | r1 | [Source](export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) | [Receipt](export/R3-active/00-hao-core/probes/AGGSPI/AGGSPI-R1c-20261207-093723.txt) · Recovered source and reported scoped evidence. |
| `GG-CORE-UNRESOLVED-DATA` | r1 | [Source](export/R3-active/00-hao-core/series/04-UNRESOLVED-DATA-r1.patch) | [Receipt](export/R3-active/00-hao-core/probes/UNRESOLVED-DATA/NSURL-R2e-20261207-144001.txt) · Original series; physical observation provisional. |
| `GG-CORE-SPAWN-ARMPREF` | r1 | [Source](export/R3-active/00-hao-core/series/05-SPAWN-ARMPREF-r1.patch) | [Receipt](export/R3-active/00-hao-core/probes/SPAWN-ARMPREF/PYSPAWN-R2t-20261207-151323.txt) · Recovered source and reported scoped evidence. |
| `GG-CORE-IF-SWIFTUI-CC` | r1 | [Source](export/R3-active/02-swift-if/units/) | [Receipt](export/R3-active/08-integration-GG-I07-R3/Dupa-R3-complet-20261207-160907.txt) · Installed units and selection scripts; full generator set separate. |
| `GG-CORE-IF-WEATHERKIT-STACKPACK` | r1 | [Source](export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) | [Receipt](export/R3-active/04-gfx-kepler-weather/probes/GG-E-Bon-VREME-R1-20261206.md) · Generator and reported functional evidence. |
| `GG-I01-HAO-DEFINITIONS` | r3 | [Source](export/R3-active/03-definitions-dock/defs/) | [Receipt](export/R3-active/03-definitions-dock/probes/R3-Dock-20261207-151520.txt) · Recovered source and reported scoped evidence. |
| `GG-LEGACY-METAL-ARCHIVE-GUARD` | r3 | [Source](export/R3-active/01-libhao_identity/archive-guard-r3/) | [Receipt](export/R3-active/01-libhao_identity/archive-guard-r3/doc/GG-E-Bon-General-METAL-ARCHIVE-R3-20261204.md) · Source recovered; native Safari and G5 open. |
| `GG-METAL-ABI-INGRESS` | scheduler/ingress | [Source](export/R3-active/06-gfx-metal-abi-ingress/Scheduler-HAO-src/) | [Receipt](export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/Proba-WSG-R2-20261207-031621.txt) · Recovered source and reported scoped evidence. |
| `GG-WS-CA-DISPLAY-GUARD` | r2 | [Source](export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/source/ws_display_guard.c) | [Receipt](export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/Proba-WSG-R2-20261207-031621.txt) · Recovered source and reported scoped evidence. |
| `GG-KEPLER-ACTIVATION` | r1 | [Source](export/R3-active/01-libhao_identity/kepler-activation-K1/) | [Receipt](export/R3-active/04-gfx-kepler-weather/probes/Proba-K1-20261205-021103.txt) · Source recovered; exact identity rebuild pending. |
| `GG-GFX-FB-LOWERER` | r1 | [Source](export/R3-active/05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/) | [Receipt](export/R3-active/04-gfx-kepler-weather/probes/Aplicare--apply-20261205-015306.txt) · Candidate only; exact installed lowerer not reproduced. |
| `GG-LEGACY-METAL-WEATHER` | r2 | [Source](export/R3-active/04-gfx-kepler-weather/K1e-active-src/) | [Receipt](export/R3-active/04-gfx-kepler-weather/probes/Raport-VREME-K1e-20261206-221639.txt) · Recovered source and reported scoped evidence. |
| `GG-TOOLCHAIN-DATA` | r1 | [Source](export/R3-active/07-toolchain-data/) | [Receipt](export/R3-active/07-toolchain-data/GG-TOOLCHAIN-E-Validare-R3.sh) · Adaptation scripts; full Swift Build tree not included. |

## Verify and reconstruct the two source archives

The public copy contains **314 logical files** (313 manifest entries plus SHA256SUMS). GitHub stores 312 files individually and the two large source archives as 20 ordered binary segments, giving 332 export blobs. Their original SHA-256 values and Git object IDs are recorded in [PUBLICATION-INTEGRITY.json](PUBLICATION-INTEGRITY.json). This representation does not change archive bytes.

From a checkout, with Python 3.9 or later:

```sh
python3 golden-gate/build-e/r3-source/verify-export.py
python3 golden-gate/build-e/r3-source/verify-export.py --restore-archives
```

The optional second command only restores the two source tar.gz files without overwriting existing files. It does not extract archives, run build scripts or touch macOS system volumes. Verify the source and build contracts before adapting any historical scripts: anonymized values are placeholders, and three historical embedded-payload wrappers are deliberately disabled. The original `SERIES` and patches remain unchanged.

## Physical scope and next work

The 16:35 physical checkpoint remains the authority for R3: 51 PASS / 2 explained script FAIL / 4 INFO, corrected rerun and second boot/recovery still pending. The 18:45 local register lists 39 local issues and five uninstalled R4 candidates ([U, X97, G5, RTL, K1f-tg](export/R4-CANDIDATES-NOT-INSTALLED.md)). These are not R3 repairs, and their source candidates are not admitted here. The canonical issue register counts different scopes. Read [MISSING.md](export/MISSING.md) before claiming complete reproducibility, especially the lowerer 50d01dad, the retained identity rebuild, the complete Swift Build source tree, and full install/recovery qualification.

No Apple binaries, macOS images, personal EFI, credentials or private original disk logs are included in this publication. Preserve upstream and third-party rights, GG-ARCH-2.3/E0 and the owner-controlled EFI boundary. Historical identifiers and hashes are evidence, not fixed eligibility rules.

## Source collection closure

The [source recovery and pinned dependency register](../../source-closure/README.md) inventories project-owned gaps and third-party provenance. The complete upstream FAT/exFAT recipe and its original tests are preserved with the MIT notice. The adapter and archive-guard sources have been located in the existing export; the later R5ID receipt reports reproducing the installed identity. Exact lowerer build and local dependency gaps remain explicit.
