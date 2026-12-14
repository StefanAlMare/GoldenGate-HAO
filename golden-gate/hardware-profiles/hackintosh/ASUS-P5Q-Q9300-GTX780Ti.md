# ASUS P5Q — Core 2 Quad and Kepler

**R348 / R6.28 installed.** C2N-B + R2 with UPSTREAM-R1 and applied C2X, snapshot `C57D92A6`. [R10 technical status](../../core2/r10-source/STATUS.md).

**R9 installed reference — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 records scoped physical results. Full R2 acceptance remains open. [R9 status, evidence and build](../../core2/r9-source/STATUS.md).

[Română](ASUS-P5Q-Q9300-GTX780Ti.ro.md) · [Catalog](../README.md)

**ASUS P5Q / Core 2 Quad Q9300 / GTX 780 Ti · 8 GB DDR2 · 26B131**

Reported Golden desktop, login, graphics acceleration, USB 2, Ethernet/SSH. Authentic Penryn HAO profile; source patch tree verified offline. 58/58 runtime checks under Tahoe, not full Golden acceptance.

R4 reports recovered Wi-Fi, NTFS read-write, xcrun/clang and Xcode launcher, and removal of the Safari Settings crash. At R4, Safari navigation and native non-AVX JavaScriptCore JIT remained open (workaround applied); camera, performance, remaining ARM64 integration and full filesystem/toolchain acceptance were also open. See R122 below for superseding scoped results. Terminal status is not closed in R4. See the exact source and receipt recovery requests. [R4 checkpoint and recovery inventory](../../core2/CHECKPOINT-20261210-R4.md).

[Core 2 dossier](../../core2/README.md) · [Chronology](../../core2/CHRONOLOGY.md) · [Sources](../../core2/SOURCE-STATUS.md) · [JSON](ASUS-P5Q-Q9300-GTX780Ti.json).

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed exclusively on the former Backup partition in its own APFS container, beside existing macOS Tahoe on the same physical drive. The R3 installation checks report that the other partitions were retained; the owner confirms the shared OpenCore boot environment. This is not a full-disk restore. A separate volume group inside an existing shared APFS container is still a distinct, unqualified installer target.

[Physical desktop screenshot](../../core2/evidence/README.md) · [Installation layout](../../core2/INSTALLATION-LAYOUT.md).

**R122 status:** Wi-Fi recovered with SimpleBCM, implementation withheld; Safari navigation and JIT recovered in the reported scope; CoreWiFi/CoreSpotlight restored, C/C++/Objective-C reported working for three output types. Actual JIT tier proof and post-update NTFS write remain open. Camera USB, Weather/Metal compiler, Find My, native Intel Swift toolchain, remaining ARM64 apps, full filesystem/recovery acceptance and reproducible fresh install remain open. R6G/C2-L1 prepared, not installed. Raw R6 receipts remain to be recovered; no independent rerun. [Dossier](../../core2/archive/source-review/R6-R122/README.md).

**Historical checkpoint — Core 2 R6H.** Live Golden 26B131 readback confirms C2-L6 and K1k. The transaction records r5h and selection of `F4193AEB`; this snapshot was not certified by the live readback. C2-L6 has 29 PASS / 0 FAIL / 2 INFO in Swift qualification. R6G/C2-L1/r5g and its 14/0 receipt remain the prior broader qualified reference. Camera, AirDrop, dynamic Weather and physical rollback remain open. [R6H](../../core2/r6h-source/STATUS.md)

[Current functional baseline](../../source-closure/ACTIVE-BASELINES.md) · [Recovered R6G evidence](../../core2/archive/source-review/R4-recovery-20261211/README.md).
