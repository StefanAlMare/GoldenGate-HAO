# R4 — source code, build references and evidence

[Română](README.ro.md) · [Physical checkpoint](../CHECKPOINT-20261208-R4.md) · [R3 foundation](../r3-source/README.md) · [Project homepage](../../../README.md)

**8 December 2026 · MacBookPro9,1 · 26B131 · reported snapshot `0EAC206B`.** This is a reviewed research source export, **not an installer or a ready-to-deploy binary package**. The original source delta is retained; the original R3 series and modules remain the foundation, rather than duplicated here.

## Start here

From the repository root, with Python 3.12 or later:

```sh
python3 tools/upstream/prepare.py hao-runtime-e0422273 hao-runtime-f3abab48 fat-exfat
python3 golden-gate/build-e/r3-source/verify-export.py
python3 golden-gate/build-e/r4-source/verify-export.py
```

The verifiers read the local source files, compare size and SHA-256, and make no system changes. The upstream inputs are prepared separately. The [historical macFUSE XML fragment](source/storage/ntfs/GG-OC-KernelAdd-macfuse.plist) was recovered with its recorded SHA-256. It is an archival example. The [R4 inventory](SOURCE-INVENTORY.json) identifies the original and public-copy hashes, exact source paths, origin and status. Original code/configuration files are byte-identical to the reviewed inputs; public historical scripts and logs are separately identified as redacted copies where applicable. Original evidence and code comments retain their recorded language; English and Romanian explanatory pages are separate.

## Source-to-result map

| Repair or adaptation | Source / build contract | Evidence |
|---|---|---|
| NVIDIA buffer coherence | [BufCoherence.m](source/graphics/K1f-bc/BufCoherence.m), [Kepler activation](source/graphics/K1f-bc/KeplerHAO.m), [buffer test](source/graphics/K1f-bc/p12.m), [lifetime test](source/graphics/NV-Dupa/bclife.m) | [P10](evidence/Raport-NVFLICKER-P10-20261207-230153.txt), [P12](evidence/Raport-NVFLICKER-P12-20261207-232720.txt), [installed-binary test](evidence/Raport-R4-NV-Dupa-20261208-013149.txt) |
| WindowServer ingress integration | [ws_bufcoh.c](source/graphics/K1f-bc/ingress/ws_bufcoh.c), [header](source/graphics/K1f-bc/ingress/bc_ingress.h), shared buffer module and R3 WSG source | [Build](evidence/Raport-R4-K1f-bc-20261207-234953.txt), [physical](evidence/Dupa-R4-complet-20261208-010057.txt) |
| Legacy texture guard | [TexGuard.m](source/graphics/K1f-tg/TexGuard.m), [integration](source/graphics/K1f-tg/KeplerHAO.m), [test](source/graphics/K1f-tg/tgtest.m), [split test](source/graphics/NV-Dupa/tgsplit.m) | [Qualification](evidence/Raport-R4-K1f-tg-P13b-20261207-183739.txt), [installed test](evidence/Raport-R4-NV-Dupa-20261208-013149.txt); Weather layer switch remains open |
| Interface orientation | [Active definitions](source/definitions/26B131-4.haodefs), [R3 preimage](source/definitions/26B131-3.haodefs.predecesor), [definition comparison and integration](historical/scripts/GG-SNAPSHOT-R4.command.txt) | [Second boot](evidence/Dupa-R4-scurt-20261208-021247.txt); generator pending |
| FAT32/exFAT/EFI | [Upstream MIT recipe seeds](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), [Data reconciliation reference](historical/scripts/GG-FSKIT-F-R1.command.txt) | [Physical receipt](evidence/F-R1--verifica-20261207-204338.txt) |
| NTFS through macFUSE | Startup-layer configuration withheld, [daemon source — candidate correction](source/storage/ntfs/gg-ntfsd.c), [integration reference](historical/scripts/GG-NTFS-AUTO-R2.command.txt) | [macFUSE probe](evidence/NTFS-MF-P1-20261207-205921.txt), [retained BOOTCAMP mount](evidence/Dupa-R4-complet-20261208-010057.txt); exact installed daemon preimage missing |
| Xcode Command-B | [Offline launch environment](historical/scripts/GG-XCODE-SWBENV-Offline-R1.command.txt), [diagnostic](historical/scripts/GG-XCODE-CmdB-Diag.command.txt) | [Application receipt](evidence/Xcode-SWBENV-Offline-R1-aplicare-20261208-002639.txt), [Build Succeeded](evidence/Dupa-R4-complet-20261208-010057.txt) |
| Physical transaction | [Historical transaction reference](historical/scripts/GG-SNAPSHOT-R4.command.txt), [acceptance reference](historical/scripts/GG-SNAPSHOT-R4-Dupa.command.txt) | [Preflight](evidence/Snap-R4--preflight-20261208-004356.txt), [apply](evidence/Snap-R4--apply-20261208-004832.txt), [first](evidence/Dupa-R4-complet-20261208-010057.txt) and [second boot](evidence/Dupa-R4-scurt-20261208-021247.txt), [correction](evidence/Dupa-R4-complet-20261208-010057-CORECTIE.txt) |

## Rebuild on a development host, not on a system volume

The published R3 export contains the exact Kepler encoder/headers, Weather texture sources and WSG source tree required by the recorded R4 build. The 15 referenced file digests match the R4 builder's original expected input SHA-256 values. The [build guide](BUILD.md) and [isolated build reference](build-graphics-reference.sh) describe the two library build paths. A developer must provide their own authorized macOS SDK and required local link-only artifacts. The new isolated reference is syntax checked; compilation and bit-identical reproduction using it have not been independently demonstrated. The original build receipt and redacted historical build script are retained separately.

Do **not** execute the historical `.command.txt` files against a live disk. They contain prior transaction assumptions, historical target paths and local dependencies. Study them, then implement a dynamically discovered target and verified preconditions in the common lifecycle engine. The export does not distribute Apple software, donor cache images, personal EFI, third-party binaries or raw private crash archives.

## Active state and known gaps

The R4 transaction changed two HAO System libraries and Data definitions; the existing R3 core and AOT were reused. The exported daemon source is the prepared logging-race correction, not a proven byte-identical reconstruction of the installed NTFS daemon. Third-party macFUSE and ntfs-3g must be sourced under their own licenses. The complete definitions generator, exact installed lowerer source and Swift Build tree still need recovery. The R4 physical checkpoint documents the verification scope; rollback was not exercised end-to-end. Safari, Weather depth/stencil and AirDrop are research in progress, not accepted active R4 fixes. Source-only reproduction does not prove a general installer or OTA.

## Rights and provenance

The FAT/exFAT seed plists are the exact upstream files from [lythka's MIT-licensed recipe](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), with [MIT notice](../../source-closure/vendor/hao-fat-exfat/LICENSE). Golden Gate code and tests retain project attribution and applicable repository notices. macFUSE, NTFS-3G, MacPorts, Swift Build, OpenCore and OCLP are independent dependencies; no claim to their code or binaries. Consult [project notices](../../LEGAL.md) and [external research](../../governance/EXTERNAL-RESEARCH.md).

## Source collection closure

The [source recovery and pinned dependency register](../../source-closure/README.md) inventories project-owned gaps and third-party provenance. The complete upstream FAT/exFAT recipe and its original tests are preserved with the MIT notice. The adapter and archive-guard sources have been located in the existing export; the later R5ID receipt reports reproducing the installed identity. Exact lowerer build and local dependency gaps remain explicit.
