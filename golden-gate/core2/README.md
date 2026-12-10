# Golden Gate — Core 2 / Penryn / Kepler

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

| Working in the reported scope (R4) | Still open |
|---|---|
| Boot, login, desktop, reported graphics acceleration, USB 2, Ethernet/SSH | Full graphics, cold boot and recovery qualification |
| Wi-Fi, NTFS read-write reported recovered | FAT/exFAT/EFI, USB camera |
| xcrun/clang and Xcode launcher reported recovered; port/Python/pip/Git documented | Full Xcode qualification, remaining ARM64 integration |
| Safari Settings crash reported removed | Safari navigation, native non-AVX JavaScriptCore JIT (workaround), Terminal and performance |

**10 December, R4:** [sources, evidence and exact recovery inventory](CHECKPOINT-20261210-R4.md). No new recipe is admitted to automatic activation; executor/owner confirmations are distinct from independent reproduction.

**Not production-ready.** The original R3 registry contains stale historical top-level fields; [PROFILE.json](PROFILE.json) and the chronology are a reconciled editorial snapshot, not an installer manifest. Original evidence and source identity must be kept separately.

Credits: lythka (original HAO), StefanAlMare (project and physical validation), ChatGPT (architecture and coordination), Claude (implementation). OpenCore/OCLP and other third-party contributions remain subject to their own attribution and licenses.

[Original R3 handover (Romanian historical record)](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md) · [Source verification](SOURCE-STATUS.md) · [Original R32 register](archive/source-review/R3/GG-C2-PATCH-REGISTRY.json) · [Publication inventory](PUBLICATION-INTEGRITY.json).

**R85 update — 10 December:** [Recovered sources and receipts](archive/source-review/R4-closure-r2/README.md) detail scoped results including post-restart NTFS read-write, XCRUN, FirstLaunch and partial LS-SLICE (7+2 apps, four protected apps untouched). Safari navigation remains open. Received manifest is not installable; the inventory identifies each remaining gap.
