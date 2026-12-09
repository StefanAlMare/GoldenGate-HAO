# Hardware source packages for the common Golden Gate engine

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
| Intel Ivy Bridge / AVX runtime | [JSON](cpu/ivy-bridge-avx/PACKAGE.json) | MBP9,1 R6E source chain; installed output not independently rebuilt. Do not copy AOT to other CPU profiles. |
| Intel Penryn / non-AVX runtime | [JSON](cpu/penryn-nonavx/PACKAGE.json) | 36 changed-file pre/postimages verified; ordered deltas, no cumulative P1–P3 stacking. Runtime qualified under Tahoe, Golden boot observed; native JSC JIT and complete rebuild open. |
| Intel HD 4000 / Ivy Bridge | [JSON](graphics/intel-hd4000/PACKAGE.json) | Historical lowerer source available; exact installed lowerer not reproduced. |
| NVIDIA Kepler — shared Metal repair sources | [JSON](graphics/kepler-common/PACKAGE.json) | Reusable source families, not a single combined binary. Select a topology-specific coherent provider and runtime revision; R6E and Core 2 versions differ. |
| Kepler GT 650M / dual-GPU GMUX | [JSON](graphics/kepler-gmux/PACKAGE.json) | Keep verified Intel initialization and GMUX behaviour; exact current K1f-ds4 source/build closure remains open. |
| Kepler GTX 780 Ti / single GPU | [JSON](graphics/kepler-single-gpu/PACKAGE.json) | Classic scheduler and ingress/carrier integration reported. No GMUX import. Historical carrier adaptation requires explicit owner exception; no Apple binary distributed. |
| P45 / ICH10R without VT-d — USB 2 | [JSON](platform/p45-ich10-ehci/PACKAGE.json) | Owner-confirmed USB 2 on Darwin 27.2.0. Build-specific EFI proposal, never automatic EFI writes or blind patch reuse. |
| FL1100 USB 3 controller | [JSON](usb/fl1100/PACKAGE.json) | Runtime USB 3 reported. Preboot controller and boot-media path remain independently unqualified. |
| Broadcom Wi-Fi family | [JSON](network/broadcom-wifi/PACKAGE.json) | Do not infer exact driver from family. MBP9,1 evidence retained; Core 2 BCM94360 remains open. Link original SimpleBCM only after exact release and licence review. |
| Wired network controllers | [JSON](network/ethernet/PACKAGE.json) | Core 2 Ethernet and SSH reported; exact controller/driver must be discovered. External X550/RTL8168 references remain separate. |
| Bluetooth controller modules | [JSON](bluetooth/controllers/PACKAGE.json) | Discover actual controller and separate Wi-Fi, pairing, sleep and firmware evidence. No untested driver selection. |
| Audio codec modules | [JSON](audio/codecs/PACKAGE.json) | Exact codec/layout and original provider required; no copied AppleHDA or automatic SimpleHDA selection. |
| Native FAT32/exFAT mounting | [JSON](storage/fat-exfat/PACKAGE.json) | Complete upstream MIT recipe and tests. MBP scoped physical evidence; Core 2 application remains untested. Do not run historical script against a disk. |
| NTFS through macFUSE and NTFS-3G | [JSON](storage/ntfs-macfuse/PACKAGE.json) | Current guard source; separate macFUSE/NTFS-3G dependencies. BOOTCAMP RW reported on MBP; Core 2 not qualified. Never force unsafe RW. |
| Intel development tools integration | [JSON](toolchain/native-intel/PACKAGE.json) | MBP Command+B historical PASS, current Xcode unresolved. Core 2 port runs, xcrun/clang open. Reconcile toolchain source closure. |
| AMD graphics families — research reference | [JSON](graphics/amd-reference/PACKAGE.json) | External Radeon/GCN results are distinct; no local admission or imported executable code. Add separate GPU module after independent qualification. |
| Intel Iris Xe — research reference | [JSON](graphics/iris-xe-reference/PACKAGE.json) | External research only; no local qualification or driver import. |

[Structured index and checks](PACKAGES.json). Shared sources stay in their original archives and are not combined automatically. A missing or unqualified component blocks its relevant selection; it is not a PASS.
