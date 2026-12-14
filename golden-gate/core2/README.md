# Golden Gate — Core 2 / Penryn / Kepler

**Current installed reference — R348 / R6.28.** C2N-B + R2 with UPSTREAM-R1 and applied C2X, snapshot `C57D92A6`. Full acceptance remains open. [R10 status](r10-source/STATUS.md) · [Current build and recovery](r10-source/BUILD.md).

[Historical build contracts](BUILD.md) · [R9 historical checkpoint](r9-source/STATUS.md).


**Physical boot milestone — 2026-12-09.** Experimental research, not a release or a universal compatibility claim.

[Română](README.ro.md) · [Chronology](CHRONOLOGY.md) · [Runtime evidence](evidence/README.md) · [Hardware profile](PROFILE.json) · [Source and publication status](SOURCE-STATUS.md)

## Target

| Component | Hardware |
|---|---|
| Motherboard | ASUS P5Q, Intel P45 / ICH10R, no VT-d |
| CPU | Intel Core 2 Quad Q9300 (Penryn/Yorkfield), 4 cores, SSE4.1 and CMPXCHG16B; no native SSE4.2, POPCNT or AVX |
| Memory | 8 GB DDR2 |
| Graphics | NVIDIA GeForce GTX 780 Ti, Kepler GK110B |
| USB | ICH10 USB 2 and FL1100 USB 3 controller |
| Network | BCM94360 Wi-Fi, Atheros/Attansic Ethernet |
| System | Golden 26B131, Darwin 27.2.0; Tahoe donor/KDK 25G342, separate APFS container beside existing systems |
| Runtime | Shared HAO, Penryn profile `hao-x86_64-penryn-cx16-v1`; local Golden runtime commit `951851083a0c52d66b7d6a276ff25f599c45caaa` |

## Installation on a shared physical drive

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed on the dedicated former Backup partition, creating its own APFS container alongside the existing macOS Tahoe installation on the same physical drive — not by erasing or restoring the whole drive. The existing partitions were reported preserved by the installation checks. The owner confirms that both macOS installations boot through the same OpenCore. This is a physical partition-scoped milestone; installing a separate System/Data group inside an already shared APFS container is still a distinct installer objective.

[Layout and evidence](INSTALLATION-LAYOUT.md)

<div align="center">
<a href="../images/core2/core2-first-desktop-20261209-185259.webp"><img src="../images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Golden Gate 27.2.1 on Q9300 and GTX 780 Ti — authentic physical desktop" /></a>
<sub>First authentic Core 2 desktop capture, 9 December 2026, 18:52:59 EET. MacCPUID, Hackintool, AppleMonitorCenter and About This Hack show the actual Q9300/Penryn, GTX 780 Ti, macOS 27.2.1 (26B131) and declared MacPro7,1 SMBIOS. The hostname alone is masked. This is not a performance benchmark.</sub>
</div>

## What changed

- An authentic Penryn CPU profile in HAO: interpreter, guarded JIT emission, SSE2 implementation of signed 64-bit comparisons, 16-byte atomics through CMPXCHG16B, and CPU-specific AOT caches. No false CPUID capability claims.
- Build E integration: R13 foundation, generic x86_64 Cryptex, R4 HAO layer with the Penryn runtime. The live system subsequently received targeted fixes; the initial E0 image is not the final repaired state.
- Physical boot recovery: corrected HAO directory permissions, WindowServer Metal ingress/carrier integration and the classic Metal scheduler for a single-GPU system.
- USB 2 recovered on the P45/ICH10R platform without VT-d: a Darwin 27.2.0-specific OpenCore low-DMA allocation patch. The owner applied EFI changes; the patch is not a general kernel-generation recipe.

## Evidence and limits

P8: 52/52; P9: 58/58. These tests were performed on the physical Q9300 **under Tahoe 25G429**, not on the Golden desktop. Selected results and their original log hashes are in the evidence directory. P9 includes interpreter/JIT/AOT, Swift/Objective-C, atomics and native boundary checks, plus cleanup confirmation. The owner confirmed physical Golden boot; Claude R3 reports desktop, login, graphics acceleration, USB 2 and Ethernet/SSH. Full graphics acceptance, sustained workloads, cold-boot/recovery and reproducible fresh install remain unqualified. The separate private Golden diagnostic archive is not included in this publication transfer.

| Working in the reported scope (R7/R163) | Still to qualify |
|:--|:--|
| Boot, login, desktop, reported graphics acceleration; USB 2, Ethernet/SSH | Full graphics and recovery qualification |
| Wi-Fi recovered with SimpleBCM; earlier NTFS read-write witness | FAT/exFAT, USB camera; post-upgrade RW witness |
| Scoped Safari navigation recovery; R6.2 receipts recovered; JIT re-enabled | One GPU-unresponsive event; DFG/FTL proof and general Metal reuse |
| CoreWiFi/CoreSpotlight restored; Swift Xcode build after login reported in R163 | Raw toolchain receipts; SwiftPM xcodebuild, remaining ARM64 and Find My |
| R6G/C2-L1 reported installed; R163: 23 active/integrated IDs of 30 historical | R6H/C2-L3 candidate; camera, AirDrop, dynamic Weather and recovery |

**10 December — Core 2 R6/R6.1 (R122).** [Source and evidence dossier](archive/source-review/R6-R122/README.md) · [Claim-to-file matrix](archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Historical checkpoint, supplemented by R6.2 recovery and R7/R163. No EFI or SimpleBCM implementation is distributed.

**Historical checkpoint — Core 2 R6H.** C2-L6 is installed, with 29 PASS / 0 FAIL / 2 INFO in isolated Swift qualification. AIR-I16 passed the Core 2 probe. K1k-d4 is a temporary diagnostic and the Weather mini-map remains unresolved. Native Penryn compilation, Xcode 27.2, native Intel Swift Build and AWDL recovery are documented in the R255/R6.6 projection. [Status and evidence](r6h-source/STATUS.md)

**Not production-ready.** The original R3 registry contains stale historical top-level fields; [PROFILE.json](PROFILE.json) and the chronology are a reconciled editorial snapshot, not an installer manifest. Original evidence and source identity must be kept separately.

Credits: lythka (original HAO), StefanAlMare (project and physical validation), ChatGPT (architecture and coordination), Claude (implementation). OpenCore/OCLP and other third-party contributions remain subject to their own attribution and licenses.

[Original R3 handover (Romanian historical record)](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md) · [Source verification](SOURCE-STATUS.md) · [Original R32 register](archive/source-review/R3/GG-C2-PATCH-REGISTRY.json) · [Publication inventory](PUBLICATION-INTEGRITY.json).

**R85 remains a historical checkpoint.** Its Safari status is superseded by R122.

**11 December — Core 2 R4 recovered original receipts:** [Source and receipt audit](archive/source-review/R4-recovery-20261211/README.md) · [Inventory](archive/source-review/R4-recovery-20261211/INTAKE.json). GG-C2-70 PASS; GG-C2-71 14/0; C2-L1 exact ordered 14-patch series and build log; PCQ/Xgc original link flags; Swift Build original lock and successful build log. GG-C2-81 final 3/0 AppKit scope (SwiftPM xcodebuild rc74 still open); Xcode relocation 11/0. R163 counts unchanged. GG-C2-68 produced no results; physical rollback not executed. No new physical qualification.
