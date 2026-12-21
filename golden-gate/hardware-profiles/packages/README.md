# Hardware source packages for the common Golden Gate engine

[MacBookPro9,1 · S26 · investigation complete](../../build-e/s26-source/README.md) · [Full history](../../build-e/s26-source/HISTORY.md) · [69 patches](../../build-e/s26-source/PATCHES.md) · [Build and verify](../../build-e/s26-source/BUILD.md) · [Evidence](../../build-e/s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

**History through S24**

[MBP9,1 S24 · internal SATA](../../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../../build-e/s23-source/BUILD.md)

[Română](README.ro.md) · [Hardware catalog](../README.md) · [Universal installer](../../installer/README.md)

These **source packages and manifests** organize published code and evidence without duplicating the runtime or donor files. They are not installable kits. Each descriptor records Git source identities, hardware predicates, dependencies and limits. Historical identities establish provenance, not permanent eligibility. GG-I01/GG-I07 must reconcile capabilities, ABI, dependencies and conflicts, generate artifacts and qualify recovery before owner authorization. No automatic activation or EFI writes.

## Physical platform profiles

| Profile | Manifest | Runtime |
|---|---|---|
| MacBookPro9,1 | [Source bundle](platforms/GG-APPLE-MBP91.json) | `cpu/ivy-bridge-avx` |
| ASUS P5Q / Q9300 / GTX780Ti | [Source bundle](platforms/GG-PC-P5Q-Q9300-GTX780Ti.json) | `cpu/penryn-nonavx` |

## Component modules

| Component | Manifest | Scope and limitations |
|---|---|---|
| Original HAO foundation | [JSON](foundation/hao-original/PACKAGE.json) | Shared upstream base; preserve MIT notices and actual ABI. Select exactly one compatible runtime variant below. |
| Intel Ivy Bridge / AVX runtime | [JSON](cpu/ivy-bridge-avx/PACKAGE.json) | MBP9,1 S24. L17 source reproduced. Full binary needs the matching SDK. Keep Ivy Bridge AOT separate from Penryn. |
| Intel Penryn / non-AVX runtime | [JSON](cpu/penryn-nonavx/PACKAGE.json) | 36 changed-file pre/postimages verified; ordered deltas, no cumulative P1–P3 stacking. Runtime qualified under Tahoe, Golden boot observed; R6F JSC JIT re-enabled as reported, DFG/FTL tier proof and complete rebuild open. |
| Intel HD 4000 / Ivy Bridge | [JSON](graphics/intel-hd4000/PACKAGE.json) | Five historical lowerer sources verified 5/5 against embedded ZIP; source-only guarded rebuild provided. Exact installed binary rebuild reported, independent verification and raw build receipt pending. |
| NVIDIA Kepler — shared Metal repair sources | [JSON](graphics/kepler-common/PACKAGE.json) | Reusable source families, not a single combined binary. Select a topology-specific coherent provider and runtime revision; R6E and Core 2 versions differ. |
| Kepler GT 650M / dual-GPU GMUX | [JSON](graphics/kepler-gmux/PACKAGE.json) | Preserve verified Intel/GMUX behaviour. K1f-ds4 bit-identical reproduction reported; seven A1 checksum manifests verified. K1g installed but not accepted: dynamic Weather background missing, reported compiler metadata blocker. R1 source payload pending. |
| Kepler GTX 780 Ti / single GPU | [JSON](graphics/kepler-single-gpu/PACKAGE.json) | Classic scheduler and ingress/carrier integration reported; R6 PCQ/Kepler r3 Safari navigation, 96/96 pipelines reported. No GMUX import. Raw receipts and generalized cache reuse open; historical carrier adaptation requires explicit owner exception. |
| P45 / ICH10R without VT-d — USB 2 | [JSON](platform/p45-ich10-ehci/PACKAGE.json) | Owner-confirmed USB 2 on Darwin 27.2.0. Build-specific EFI proposal, never automatic EFI writes or blind patch reuse. |
| FL1100 USB 3 controller | [JSON](usb/fl1100/PACKAGE.json) | Runtime USB 3 reported. Preboot controller and boot-media path remain independently unqualified. |
| Broadcom Wi-Fi family | [JSON](network/broadcom-wifi/PACKAGE.json) | Core 2 BCM94360 Wi-Fi recovered with SimpleBCM (owner confirmed); implementation and startup configuration withheld. MBP9,1 evidence retained; no public reproduction claim for withheld implementation. MBP9,1 only: x86_64 method helper reproduced. Auto-join and wake remain separate. |
| Wired network controllers | [JSON](network/ethernet/PACKAGE.json) | Core 2 Ethernet and SSH reported; exact controller/driver must be discovered. External X550/RTL8168 references remain separate. |
| Bluetooth controller modules | [JSON](bluetooth/controllers/PACKAGE.json) | Discover actual controller and separate Wi-Fi, pairing, sleep and firmware evidence. No untested driver selection. |
| Audio codec modules | [JSON](audio/codecs/PACKAGE.json) | Exact codec/layout and original provider required; no copied AppleHDA or automatic SimpleHDA selection. |
| Native FAT32/exFAT mounting | [JSON](storage/fat-exfat/PACKAGE.json) | Complete upstream MIT recipe and tests. MBP scoped physical evidence; Core 2 application remains untested. Do not run historical script against a disk. |
| NTFS through macFUSE and NTFS-3G | [JSON](storage/ntfs-macfuse/PACKAGE.json) | BOOTCAMP RW reported on MBP; NTFS read-write witnessed on Core 2 before port update, active Portfile recovered. Post-update RW witness pending. Startup-layer configuration withheld; no unsafe RW. |
| Intel development tools integration | [JSON](toolchain/native-intel/PACKAGE.json) | MBP Command+B owner-confirmed after Data relocation; historical native Swift Build receipt identifies pinned upstream commit and seven dependency revisions. Core2 tracked source matches official upstream (1310/1310), same commit; observed swift-system checkout differs. Actual platform locks, build/link contract, raw receipts and SwiftPM xcodebuild remain open. Historical migration/LD sources recovered; 78bee270 is the native service SHA-256 prefix, not a commit. |
| AMD graphics families — research reference | [JSON](graphics/amd-reference/PACKAGE.json) | External Radeon/GCN results are distinct; no local admission or imported executable code. Add separate GPU module after independent qualification. |
| Intel Iris Xe — research reference | [JSON](graphics/iris-xe-reference/PACKAGE.json) | External research only; no local qualification or driver import. |

[Structured index and checks](PACKAGES.json). Shared sources stay in their original archives and are not combined automatically. A missing or unqualified component blocks its relevant selection; it is not a PASS.
